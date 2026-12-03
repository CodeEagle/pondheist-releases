#!/usr/bin/env bash
# 一键推送私有源码仓 CodeEagle/PondHeist 并同步更新公开 CI 仓 CodeEagle/pondheist-releases（本地零编译）
set -euo pipefail
export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"

SOURCE_DIR="/Users/lincoln/Develop/GitHub/AppStore/PondHeist"
CI_DIR="/Users/lincoln/Develop/GitHub/AppStore/pondheist-releases"
PUBLIC_CI_REPO="CodeEagle/pondheist-releases"
NOTE="${1:-PondHeist v1.0 cloud CI fix: track App/Package.swift, clean XcodeGen multi-platform settings & Swift 6.0 strict concurrency}"

echo "==> [1/3] Pushing Private Source Repo (CodeEagle/PondHeist)..."
git -C "$SOURCE_DIR" push origin main
SHA="$(git -C "$SOURCE_DIR" rev-parse HEAD)"
NOW_UTC="$(date -u +"%Y-%m-%dT%H:%M:%SZ")"

echo "==> [2/3] Updating source-target.json -> ${SHA:0:7} & Pushing Public CI Repo (${PUBLIC_CI_REPO})..."
cat > "${CI_DIR}/source-target.json" <<EOF
{
  "repository": "CodeEagle/PondHeist",
  "branch": "main",
  "source_sha": "${SHA}",
  "note": "${NOTE}",
  "updated_at": "${NOW_UTC}"
}
EOF

git -C "$CI_DIR" add -A
git -C "$CI_DIR" commit -m "ci: target PondHeist@${SHA:0:7} — ${NOTE}" || true
git -C "$CI_DIR" push origin main
echo "[ok] Triggered ${PUBLIC_CI_REPO} CI for source_sha=${SHA}"

if command -v gh >/dev/null 2>&1; then
  echo "==> [3/3] Watching Cloud GitHub Actions Run..."
  sleep 4
  RUN_ID="$(gh run list --repo "$PUBLIC_CI_REPO" --limit 1 --json databaseId --jq '.[0].databaseId' || true)"
  if [[ -n "$RUN_ID" ]]; then
    gh run watch "$RUN_ID" --repo "$PUBLIC_CI_REPO" --exit-status || {
      echo "[!] Run ${RUN_ID} failed — fetching ci-status branch into local repo for inspection..."
      git -C "$CI_DIR" fetch origin refs/heads/ci-status:refs/remotes/origin/ci-status --force || true
      git -C "$CI_DIR" show origin/ci-status:latest.json || true
      exit 1
    }
    git -C "$CI_DIR" fetch origin refs/heads/ci-status:refs/remotes/origin/ci-status --tags --force || true
    echo "==> Latest Cloud Release:"
    gh release list --repo "$PUBLIC_CI_REPO" --limit 1
  fi
fi
