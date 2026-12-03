#!/usr/bin/env bash
# 首次一键在 GitHub 创建私有源码仓 CodeEagle/PondHeist 与公开 CI 仓 CodeEagle/pondheist-releases，
# 自动绑定只读 Deploy Key (PONDHEIST_SOURCE_KEY) 并推送触发首个 GitHub Actions 云端构建（本地零编译）
set -euo pipefail
export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"

PRIVATE_REPO="CodeEagle/PondHeist"
PUBLIC_CI_REPO="CodeEagle/pondheist-releases"
SOURCE_DIR="/Users/lincoln/Develop/GitHub/AppStore/PondHeist"
CI_DIR="/Users/lincoln/Develop/GitHub/AppStore/pondheist-releases"

echo "==> [1/4] Checking / Creating GitHub Repositories..."
if ! gh repo view "$PRIVATE_REPO" >/dev/null 2>&1; then
  gh repo create "$PRIVATE_REPO" --private --description "锦池窃鱼记 (PondHeist) — 5-Platform 3D Koi Raising & Sneak-Fishing Game (Private Source)"
fi
if ! gh repo view "$PUBLIC_CI_REPO" >/dev/null 2>&1; then
  gh repo create "$PUBLIC_CI_REPO" --public --description "锦池窃鱼记 (PondHeist) — Public CI, Exhaustive TCA Test Gate & Multi-Platform Releases"
fi

echo "==> [2/4] Provisioning Read-Only Deploy Key -> PONDHEIST_SOURCE_KEY..."
TMP_KEY="$(mktemp -u /tmp/pondheist_ci_key.XXXXXX)"
ssh-keygen -t ed25519 -N "" -C "pondheist-releases-ci-readonly" -f "$TMP_KEY" >/dev/null
EXISTING_IDS="$(gh api "repos/${PRIVATE_REPO}/keys" --jq '.[] | select(.title == "pondheist-releases-ci-readonly") | .id' || true)"
for kid in $EXISTING_IDS; do
  gh api -X DELETE "repos/${PRIVATE_REPO}/keys/${kid}" >/dev/null || true
done
gh repo deploy-key add "${TMP_KEY}.pub" --repo "$PRIVATE_REPO" --title "pondheist-releases-ci-readonly"
gh secret set PONDHEIST_SOURCE_KEY --repo "$PUBLIC_CI_REPO" < "$TMP_KEY"
rm -f "$TMP_KEY" "${TMP_KEY}.pub"

echo "==> [3/4] Pushing Private Source Repo (${PRIVATE_REPO})..."
git -C "$SOURCE_DIR" push -u origin main --force

echo "==> [4/4] Updating source-target.json & Pushing Public CI Repo (${PUBLIC_CI_REPO})..."
SHA="$(git -C "$SOURCE_DIR" rev-parse HEAD)"
NOW_UTC="$(date -u +"%Y-%m-%dT%H:%M:%SZ")"
cat > "${CI_DIR}/source-target.json" <<EOF
{
  "repository": "${PRIVATE_REPO}",
  "branch": "main",
  "source_sha": "${SHA}",
  "note": "PondHeist v1.0: Full Swift 6 TCA state architecture, KoiPondKit (Ponds 01 & 02), exhaustive TestStore suite, and 7-screen 5-platform Celadon-Jade UI",
  "updated_at": "${NOW_UTC}"
}
EOF
git -C "$CI_DIR" add -A
git -C "$CI_DIR" commit -m "ci: target PondHeist@${SHA:0:7} for cloud macOS 15 build & test" || true
git -C "$CI_DIR" push -u origin main --force

echo "[ok] Done! Cloud CI runs:"
sleep 3
gh run list --repo "$PUBLIC_CI_REPO" --limit 3
