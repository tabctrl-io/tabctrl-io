#!/usr/bin/env bash
# MCP Tab Control Installer (Linux/macOS)

set -euo pipefail

REPO="tabctrl-io/tabctrl-io"
BINARY_NAME="mcp-tab-control"
HOST_NAME="io.tabctrl.mcp"
EXTENSION_ID="ochfjolleklninooknabgohfinenephj"
INSTALL_DIR="/usr/local/bin"

# 1. Detect OS & Architecture
OS="$(uname -s)"
ARCH="$(uname -m)"

case "${OS}" in
    Linux*)     OS_NAME="Linux";;
    Darwin*)    OS_NAME="Darwin";;
    *)          echo "Unsupported OS: ${OS}"; exit 1;;
esac

case "${ARCH}" in
    x86_64|amd64)   ARCH_NAME="x86_64";;
    arm64|aarch64)  ARCH_NAME="arm64";;
    *)              echo "Unsupported architecture: ${ARCH}"; exit 1;;
esac

echo "Detecting latest release for ${OS_NAME} ${ARCH_NAME}..."

# 2. Fetch Latest Release from GitHub API
API_URL="https://api.github.com/repos/${REPO}/releases/latest"
API_RESPONSE=$(curl -sSL -w "\n%{http_code}" "${API_URL}")
HTTP_CODE=$(echo "${API_RESPONSE}" | tail -n1)
LATEST_RELEASE=$(echo "${API_RESPONSE}" | sed '$d')

if [ "${HTTP_CODE}" = "404" ]; then
    echo "Error: No published release found for ${REPO} (HTTP 404)."
    exit 1
elif [ "${HTTP_CODE}" != "200" ]; then
    echo "Error: GitHub API returned HTTP ${HTTP_CODE} while fetching latest release."
    exit 1
fi

VERSION=$(echo "${LATEST_RELEASE}" | grep '"tag_name":' | head -n1 | sed -E 's/.*"([^"]+)".*/\1/')
DOWNLOAD_URL=$(echo "${LATEST_RELEASE}" | grep "browser_download_url.*${OS_NAME}_${ARCH_NAME}.tar.gz" | head -n1 | cut -d '"' -f 4)

if [ -z "${DOWNLOAD_URL}" ]; then
    echo "Error: Could not find a matching binary for ${OS_NAME} ${ARCH_NAME} in release ${VERSION:-unknown}."
    exit 1
fi

echo "Downloading ${VERSION}..."

# 3. Download and Extract
TMP_DIR=$(mktemp -d)
trap 'rm -rf "${TMP_DIR}"' EXIT

curl -fsSL "${DOWNLOAD_URL}" -o "${TMP_DIR}/release.tar.gz"
tar -xzf "${TMP_DIR}/release.tar.gz" -C "${TMP_DIR}" "${BINARY_NAME}"

# 4. Install Binary
if [ ! -d "${INSTALL_DIR}" ]; then
    if mkdir -p "${INSTALL_DIR}" 2>/dev/null; then
        :
    else
        echo "Requires sudo privileges to create ${INSTALL_DIR}"
        sudo mkdir -p "${INSTALL_DIR}"
    fi
fi

if [ ! -w "${INSTALL_DIR}" ]; then
    echo "Requires sudo privileges to install to ${INSTALL_DIR}"
    sudo mv "${TMP_DIR}/${BINARY_NAME}" "${INSTALL_DIR}/${BINARY_NAME}"
    sudo chmod +x "${INSTALL_DIR}/${BINARY_NAME}"
else
    mv "${TMP_DIR}/${BINARY_NAME}" "${INSTALL_DIR}/${BINARY_NAME}"
    chmod +x "${INSTALL_DIR}/${BINARY_NAME}"
fi

# 5. Install Chrome / Edge Native Messaging Host Manifest
MANIFEST_CONTENT=$(cat <<EOF
{
  "name": "${HOST_NAME}",
  "description": "MCP Tab Control Hub",
  "path": "${INSTALL_DIR}/${BINARY_NAME}",
  "type": "stdio",
  "allowed_origins": [
    "chrome-extension://${EXTENSION_ID}/"
  ]
}
EOF
)

install_manifest() {
    local target_dir="$1"
    mkdir -p "${target_dir}"
    printf '%s\n' "${MANIFEST_CONTENT}" > "${target_dir}/${HOST_NAME}.json"
    echo "Installed Native Messaging manifest: ${target_dir}/${HOST_NAME}.json"
}

INSTALLED_MANIFESTS=0
if [ "${OS_NAME}" = "Darwin" ]; then
    BROWSER_DIRS=(
        "${HOME}/Library/Application Support/Google/Chrome"
        "${HOME}/Library/Application Support/Microsoft Edge"
    )
    DEFAULT_CHROME_DIR="${HOME}/Library/Application Support/Google/Chrome"
else
    BROWSER_DIRS=(
        "${HOME}/.config/google-chrome"
        "${HOME}/.config/chromium"
        "${HOME}/.config/microsoft-edge"
    )
    DEFAULT_CHROME_DIR="${HOME}/.config/google-chrome"
fi

for browser_dir in "${BROWSER_DIRS[@]}"; do
    if [ -d "${browser_dir}" ]; then
        install_manifest "${browser_dir}/NativeMessagingHosts"
        INSTALLED_MANIFESTS=$((INSTALLED_MANIFESTS + 1))
    fi
done

if [ "${INSTALLED_MANIFESTS}" -eq 0 ]; then
    install_manifest "${DEFAULT_CHROME_DIR}/NativeMessagingHosts"
fi

echo ""
echo "✅ Successfully installed ${BINARY_NAME} ${VERSION} to ${INSTALL_DIR}/${BINARY_NAME}!"
echo ""
echo "--------------------------------------------------------"
echo "🚀 Getting Started"
echo "--------------------------------------------------------"
echo "1. Start the background daemon:"
echo "   $ ${BINARY_NAME} start"
echo ""
echo "2. Verify local setup:"
echo "   $ ${BINARY_NAME} diagnose"
echo ""
echo "3. Add the following to your AI Agent's MCP config:"
echo "   {"
echo "     \"command\": \"${BINARY_NAME}\","
echo "     \"args\": [\"stdio\"]"
echo "   }"
echo "--------------------------------------------------------"
