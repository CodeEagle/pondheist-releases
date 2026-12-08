#!/usr/bin/env bash
# 一键将 App Store Connect API Key (ASC_KEY_ID / ASC_ISSUER_ID / AuthKey_*.p8) 与可选分发证书写入
# CodeEagle/pondheist-releases 的 GitHub Actions Secrets，并可选择立即触发云端 TestFlight 工作流。
#
# 自动探测优先级（绝不回显任何私钥内容）：
#   1. 显式环境变量 ASC_KEY_ID + ASC_ISSUER_ID + (ASC_PRIVATE_KEY_PATH | ASC_PRIVATE_KEY_BASE64)
#   2. APP_STORE_KEY JSON 环境变量
#   3. 本机 ~/.config/nix-darwin/flake.nix (APP_STORE_KEY='...') + ~/.config/nix-darwin/Apple/Lve_AuthKey.p8
set -euo pipefail
export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"

PUBLIC_CI_REPO="CodeEagle/pondheist-releases"
TRIGGER_MODE="0"
TRIGGER_PLATFORMS="both"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --trigger)
      TRIGGER_MODE="1"
      if [[ $# -gt 1 && "${2}" != -* ]]; then
        TRIGGER_PLATFORMS="$2"
        shift 2
      else
        shift
      fi
      ;;
    -h|--help)
      cat <<'EOF'
用法:
  bash scripts/setup-asc-secrets.sh [--trigger [both|all|ios|macos|tvos|visionos]]

可选环境变量（省略时自动从 APP_STORE_KEY 或 ~/.config/nix-darwin 读取）:
  ASC_KEY_ID, ASC_ISSUER_ID, ASC_PRIVATE_KEY_PATH (或 ASC_PRIVATE_KEY_BASE64)
  IOS_CERT_P12_PATH, IOS_P12_PASSWORD, IOS_PROVISION_PROFILE_PATH
EOF
      exit 0
      ;;
    *)
      echo "❌ 未知参数: $1" >&2
      exit 1
      ;;
  esac
done

KEY_ID="${ASC_KEY_ID:-}"
ISSUER_ID="${ASC_ISSUER_ID:-}"
KEY_PATH="${ASC_PRIVATE_KEY_PATH:-}"
KEY_B64="${ASC_PRIVATE_KEY_BASE64:-}"
CRED_SOURCE=""

TMP_DIR="$(mktemp -d "${TMPDIR:-/tmp}/pondheist-asc-sync.XXXXXX")"
cleanup() { rm -rf "$TMP_DIR"; }
trap cleanup EXIT

if [[ -n "$KEY_ID" && -n "$ISSUER_ID" && ( -n "$KEY_B64" || ( -n "$KEY_PATH" && -f "$KEY_PATH" ) ) ]]; then
  CRED_SOURCE="explicit_env"
  if [[ -z "$KEY_B64" ]]; then
    KEY_B64="$(base64 -i "$KEY_PATH" | tr -d '\n')"
  fi
elif [[ -n "${APP_STORE_KEY:-}" ]]; then
  CRED_SOURCE="APP_STORE_KEY"
  TMP_P8="${TMP_DIR}/asc.p8"
  PARSED_META="$(python3 - "$TMP_P8" <<'PY'
import json, os, sys
data = json.loads(os.environ["APP_STORE_KEY"])
kid = str(data.get("key_id", "")).strip()
iss = str(data.get("issuer_id", "")).strip()
pem = str(data.get("key", "")).replace("\\n", "\n").strip() + "\n"
if not kid or not iss or "BEGIN" not in pem:
    raise SystemExit("Invalid APP_STORE_KEY JSON")
with open(sys.argv[1], "w", encoding="utf-8") as fh:
    fh.write(pem)
os.chmod(sys.argv[1], 0o600)
print(f"{kid}\t{iss}")
PY
)"
  KEY_ID="${PARSED_META%%$'\t'*}"
  ISSUER_ID="${PARSED_META#*$'\t'}"
  KEY_B64="$(base64 -i "$TMP_P8" | tr -d '\n')"
elif [[ -f "${HOME}/.config/nix-darwin/flake.nix" ]]; then
  CRED_SOURCE="nix-darwin"
  TMP_P8="${TMP_DIR}/asc.p8"
  PARSED_META="$(python3 - "${HOME}/.config/nix-darwin/flake.nix" "${HOME}/.config/nix-darwin/Apple/Lve_AuthKey.p8" "$TMP_P8" <<'PY'
import json, os, re, shutil, sys
flake_path, nix_p8_path, out_p8 = sys.argv[1:]
raw = open(flake_path, "r", encoding="utf-8").read()
m = re.search(r"APP_STORE_KEY='(\{.*?\})'", raw)
if not m:
    raise SystemExit("No APP_STORE_KEY found in flake.nix")
data = json.loads(m.group(1))
kid = str(data.get("key_id", "")).strip()
iss = str(data.get("issuer_id", "")).strip()
if not kid or not iss:
    raise SystemExit("Missing key_id or issuer_id in nix-darwin")
if os.path.isfile(nix_p8_path):
    shutil.copyfile(nix_p8_path, out_p8)
else:
    pem = str(data.get("key", "")).replace("\\n", "\n").strip() + "\n"
    with open(out_p8, "w", encoding="utf-8") as fh:
        fh.write(pem)
os.chmod(out_p8, 0o600)
print(f"{kid}\t{iss}")
PY
)"
  KEY_ID="${PARSED_META%%$'\t'*}"
  ISSUER_ID="${PARSED_META#*$'\t'}"
  KEY_B64="$(base64 -i "$TMP_P8" | tr -d '\n')"
fi

if [[ -z "$KEY_ID" || -z "$ISSUER_ID" || -z "$KEY_B64" ]]; then
  echo "❌ 未检测到 App Store Connect API Key。请设置 ASC_KEY_ID / ASC_ISSUER_ID / ASC_PRIVATE_KEY_PATH，或 APP_STORE_KEY。" >&2
  exit 1
fi

echo "==> Writing ASC_KEY_ID, ASC_ISSUER_ID & ASC_PRIVATE_KEY_BASE64 to ${PUBLIC_CI_REPO} (source=${CRED_SOURCE})..."
printf '%s' "$KEY_ID" | gh secret set ASC_KEY_ID --repo "$PUBLIC_CI_REPO"
printf '%s' "$ISSUER_ID" | gh secret set ASC_ISSUER_ID --repo "$PUBLIC_CI_REPO"
printf '%s' "$KEY_B64" | gh secret set ASC_PRIVATE_KEY_BASE64 --repo "$PUBLIC_CI_REPO"

if [[ -n "${IOS_CERT_P12_PATH:-}" && -f "${IOS_CERT_P12_PATH}" ]]; then
  echo "==> Writing IOS_BUILD_CERTIFICATE_BASE64 & IOS_P12_PASSWORD..."
  base64 -i "$IOS_CERT_P12_PATH" | tr -d '\n' | gh secret set IOS_BUILD_CERTIFICATE_BASE64 --repo "$PUBLIC_CI_REPO"
  printf '%s' "${IOS_P12_PASSWORD:-}" | gh secret set IOS_P12_PASSWORD --repo "$PUBLIC_CI_REPO"
fi

if [[ -n "${IOS_PROVISION_PROFILE_PATH:-}" && -f "${IOS_PROVISION_PROFILE_PATH}" ]]; then
  echo "==> Writing IOS_PROVISION_PROFILE_BASE64..."
  base64 -i "$IOS_PROVISION_PROFILE_PATH" | tr -d '\n' | gh secret set IOS_PROVISION_PROFILE_BASE64 --repo "$PUBLIC_CI_REPO"
fi

echo "==> Verified repository secrets:"
gh secret list --repo "$PUBLIC_CI_REPO"

if [[ "${TRIGGER_MODE}" == "1" ]]; then
  gh workflow run pondheist-testflight.yml --repo "$PUBLIC_CI_REPO" -f "platforms=${TRIGGER_PLATFORMS}"
  echo "🚀 已触发云端 TestFlight 归档上传流水线 (platforms=${TRIGGER_PLATFORMS})！"
fi
