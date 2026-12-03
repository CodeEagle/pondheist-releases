#!/usr/bin/env bash
# 一键推送私有源码仓 CodeEagle/PondHeist 并同步更新公开 CI 仓 CodeEagle/pondheist-releases（本地零编译）
set -euo pipefail
export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"

SOURCE_DIR="/Users/lincoln/Develop/GitHub/AppStore/PondHeist"
CI_DIR="/Users/lincoln/Develop/GitHub/AppStore/pondheist-releases"
NOTE="${1:-PondHeist TCA full architecture, 38+ unit tests & 7-screen Celadon-Jade UI}"

git -C "$SOURCE_DIR" push origin main
SHA="$(git -C "$SOURCE_DIR" rev-parse HEAD)"
NOW_UTC="$(date -u +"%Y-%m-%dT%H:%M:%SZ")"

cat > "${CI_DIR}/source-target.json" <<EOF
{
  "repository": "CodeEagle/PondHeist",
  "branch": "main",
  "source_sha": "${SHA}",
  "note": "${NOTE}",
  "updated_at": "${NOW_UTC}"
}
EOF

git -C "$CI_DIR" add source-target.json
git -C "$CI_DIR" commit -m "ci: target PondHeist@${SHA:0:7} — ${NOTE}" || true
git -C "$CI_DIR" push origin main
echo "[ok] Triggered CodeEagle/pondheist-releases CI for source_sha=${SHA}"
