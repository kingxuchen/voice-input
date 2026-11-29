#!/usr/bin/env bash
# ==============================================================================
# scripts/release.sh — 打包可分发产物，并打印发布命令（不自动上传）
# ==============================================================================
# 用法：
#   scripts/release.sh
#
# 产物：
#   dist/VoiceInput-<version>.zip         （ditto 打包，保留签名与扩展属性）
#   dist/VoiceInput-<version>.zip.sha256  （install.sh 校验用）
#
# 刻意不自动 tag / push / 上传：发布是外部可见动作，交由人确认后执行脚本打印的命令。
# ==============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
APP_NAME="VoiceInput"
REPO="kingxuchen/voice-input"

# 版本唯一来源：bundle-app.sh 里的 VERSION（helper 的 version 输出同源）
VERSION="$(grep -m1 '^VERSION=' "${SCRIPT_DIR}/bundle-app.sh" | cut -d'"' -f2 || true)"
[[ -n "${VERSION}" ]] || { echo "发布失败: 无法从 bundle-app.sh 读到 VERSION" >&2; exit 1; }

TAG="v${VERSION}"
DIST_DIR="${PROJECT_ROOT}/dist"
ZIP_PATH="${DIST_DIR}/${APP_NAME}-${VERSION}.zip"

# 签名身份：默认自动检测本机 Developer ID Application，找不到则回退 ad-hoc（-）。
# 若指定 NOTARY_PROFILE=<keychain-profile>，将在打包后自动提交 Apple 公证并 staple 重打包。
if [[ -z "${SIGN_IDENTITY+x}" ]]; then
    SIGN_IDENTITY="$(security find-identity -v -p codesigning 2>/dev/null \
        | grep -m1 '"Developer ID Application:' \
        | sed -n 's/.*"\(Developer ID Application: [^"]*\)".*/\1/p' || true)"
    SIGN_IDENTITY="${SIGN_IDENTITY:--}"
fi

echo "==> 构建 ${TAG}（签名: ${SIGN_IDENTITY}）..."
SIGN_IDENTITY="${SIGN_IDENTITY}" "${SCRIPT_DIR}/bundle-app.sh"

APP_PATH="${PROJECT_ROOT}/build/${APP_NAME}.app"
[[ -d "${APP_PATH}" ]] || { echo "发布失败: 未找到 ${APP_PATH}" >&2; exit 1; }

pack_zip() {
    mkdir -p "${DIST_DIR}"
    rm -f "${ZIP_PATH}" "${ZIP_PATH}.sha256"
    # 必须用 ditto：保留符号链接、扩展属性与代码签名封印（普通 zip 会破坏签名）
    ditto -c -k --keepParent "${APP_PATH}" "${ZIP_PATH}"
}

echo "==> 打包 ${ZIP_PATH} ..."
pack_zip

if [[ -n "${NOTARY_PROFILE:-}" ]]; then
    if [[ "${SIGN_IDENTITY}" == "-" ]]; then
        echo "发布失败: ad-hoc 签名无法提交 Apple 公证（需要 Developer ID Application 证书）" >&2
        exit 1
    fi
    echo "==> 提交 Apple 公证（profile: ${NOTARY_PROFILE}）..."
    xcrun notarytool submit "${ZIP_PATH}" --keychain-profile "${NOTARY_PROFILE}" --wait
    echo "==> 装订公证票据（staple）..."
    xcrun stapler staple "${APP_PATH}"
    xcrun stapler validate "${APP_PATH}"
    echo "==> 使用已装订票据的 .app 重新打包 ${ZIP_PATH} ..."
    pack_zip
fi

echo "==> 计算校验和 ..."
( cd "${DIST_DIR}" && shasum -a 256 "${APP_NAME}-${VERSION}.zip" > "${APP_NAME}-${VERSION}.zip.sha256" )

echo ""
echo "==> 产物就绪："
ls -l "${ZIP_PATH}" "${ZIP_PATH}.sha256" | sed 's/^/    /'
echo ""
echo "==> 发布步骤（手动执行）："
echo "    git tag ${TAG} && git push origin ${TAG}"
echo "    gh release create ${TAG} \\"
echo "        '${ZIP_PATH}' \\"
echo "        '${ZIP_PATH}.sha256' \\"
echo "        --repo ${REPO} --title '${APP_NAME} ${VERSION}' --notes '见 CHANGELOG'"
echo ""
echo "==> 发布后自检："
echo "    VERSION=${TAG} bash \"${SCRIPT_DIR}/install.sh\""
