#!/usr/bin/env bash
# 一键推送私有源码仓 CodeEagle/PondHeist 并同步更新公开 CI 仓 CodeEagle/pondheist-releases（本地零编译）
# 用法:
#   bash scripts/push-source-and-trigger-ci.sh ["更新说明"] [--testflight [both|all|ios|macos|tvos|visionos]]
set -euo pipefail
export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CI_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
SOURCE_DIR="${PONDHEIST_SOURCE_DIR:-$(cd "${CI_DIR}/.." && pwd)/PondHeist}"
PUBLIC_CI_REPO="CodeEagle/pondheist-releases"

NOTE=""
TRIGGER_TF="0"
TF_PLATFORMS="both"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --testflight)
      TRIGGER_TF="1"
      if [[ $# -gt 1 && "${2}" != -* ]]; then
        TF_PLATFORMS="$2"
        shift 2
      else
        shift
      fi
      ;;
    -h|--help)
      echo "用法: bash scripts/push-source-and-trigger-ci.sh [\"note\"] [--testflight [both|all|ios|macos|tvos|visionos]]"
      exit 0
      ;;
    *)
      if [[ -z "$NOTE" ]]; then
        NOTE="$1"
      else
        echo "❌ 未知参数: $1" >&2
        exit 1
      fi
      shift
      ;;
  esac
done

git_push_resilient() {
  local repo_dir="$1"
  if GIT_SSH_COMMAND="ssh -o ConnectTimeout=15 -o ServerAliveInterval=10 -o ServerAliveCountMax=3" \
    git -C "$repo_dir" push origin main; then
    return 0
  fi
  echo "⚠️ SSH 推送受阻，切换 gh auth git-credential HTTPS 通道..."
  git -C "$repo_dir" \
    -c url."https://github.com/".insteadOf="ssh://git@ssh.github.com:443/" \
    -c url."https://github.com/".insteadOf="git@github.com:" \
    -c credential.helper='!gh auth git-credential' \
    push origin main
}

echo "==> [1/3] Pushing Private Source Repo (CodeEagle/PondHeist)..."
git_push_resilient "$SOURCE_DIR"
SHA="$(git -C "$SOURCE_DIR" rev-parse HEAD)"
NOW_UTC="$(date -u +"%Y-%m-%dT%H:%M:%SZ")"
NOTE="${NOTE:-Verify PondHeist@${SHA:0:7} in Cloud CI}"

echo "==> [2/3] Updating source-target.json -> ${SHA:0:7} & Pushing Public CI Repo (${PUBLIC_CI_REPO})..."
python3 - "${CI_DIR}/source-target.json" "${SHA}" "${NOTE}" "${NOW_UTC}" <<'PY'
import json, sys
path, sha, note, updated_at = sys.argv[1:]
payload = {
    "repository": "CodeEagle/PondHeist",
    "branch": "main",
    "source_sha": sha,
    "note": note,
    "updated_at": updated_at,
}
with open(path, "w", encoding="utf-8") as fh:
    json.dump(payload, fh, indent=2, ensure_ascii=False)
    fh.write("\n")
PY

git -C "$CI_DIR" add source-target.json
git -C "$CI_DIR" commit -m "ci(source-target): bump PondHeist to ${SHA:0:7}" || true
git_push_resilient "$CI_DIR"
echo "[ok] Triggered ${PUBLIC_CI_REPO} CI for source_sha=${SHA}"

if [[ "$TRIGGER_TF" == "1" ]] && command -v gh >/dev/null 2>&1; then
  echo "==> [tf] Triggering pondheist-testflight.yml (platforms=${TF_PLATFORMS})..."
  gh workflow run pondheist-testflight.yml --repo "$PUBLIC_CI_REPO" \
    -f "source_sha=${SHA}" -f "platforms=${TF_PLATFORMS}"
fi

if command -v gh >/dev/null 2>&1; then
  echo "==> [3/3] Watching Cloud PondHeist Source CI Run..."
  sleep 4
  RUN_ID="$(gh run list --repo "$PUBLIC_CI_REPO" --workflow pondheist-source-ci.yml --limit 1 --json databaseId --jq '.[0].databaseId // ""' || true)"
  if [[ -n "$RUN_ID" ]]; then
    gh run watch "$RUN_ID" --repo "$PUBLIC_CI_REPO" --interval 15 --exit-status || {
      echo "[!] Run ${RUN_ID} failed — fetching ci-status branch into local repo for inspection..."
      git -C "$CI_DIR" fetch origin refs/heads/ci-status:refs/remotes/origin/ci-status --force || true
      git -C "$CI_DIR" show origin/ci-status:latest.json || true
      exit 1
    }
    git -C "$CI_DIR" fetch origin refs/heads/ci-status:refs/remotes/origin/ci-status --force || true
    echo "==> Latest Cloud CI Summary (ci-status):"
    git -C "$CI_DIR" show origin/ci-status:latest.json || true
  fi
fi
