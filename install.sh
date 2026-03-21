#!/usr/bin/env bash
# install.sh - Install Flox on a fresh Ubuntu system
# Flox is not in the standard Ubuntu apt repos, so this script
# downloads the official .deb from downloads.flox.dev and installs it.
# Uses curl if available, otherwise wget; installs curl via apt if neither is present.
#
# Supported architectures: x86_64, aarch64 (arm64)
# Tested on: Ubuntu 20.04, 22.04, 24.04

set -euo pipefail

# ── Colours ──────────────────────────────────────────────────────────────────
RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; NC='\033[0m'
info()  { echo -e "${GREEN}[INFO]${NC}  $*"; }
warn()  { echo -e "${YELLOW}[WARN]${NC}  $*"; }
error() { echo -e "${RED}[ERROR]${NC} $*" >&2; exit 1; }

# ── Root check ────────────────────────────────────────────────────────────────
if [[ $EUID -ne 0 ]]; then
  error "This script must be run as root (use: sudo bash install.sh)"
fi

# ── OS check ─────────────────────────────────────────────────────────────────
if [[ ! -f /etc/debian_version ]]; then
  error "This script is for Debian/Ubuntu systems only."
fi

# ── Architecture detection ────────────────────────────────────────────────────
ARCH=$(uname -m)
case "$ARCH" in
  x86_64)           DEB_ARCH="x86_64-linux" ;;
  aarch64|arm64)    DEB_ARCH="aarch64-linux" ;;
  *)                error "Unsupported architecture: $ARCH (supported: x86_64, aarch64)" ;;
esac
info "Detected architecture: $ARCH -> $DEB_ARCH"

# ── Ensure a downloader (curl or wget) is available ──────────────────────────
info "Updating apt package lists..."
apt-get update -qq

if command -v curl &>/dev/null; then
  DOWNLOADER="curl"
elif command -v wget &>/dev/null; then
  DOWNLOADER="wget"
else
  info "Neither curl nor wget found – installing curl via apt..."
  apt-get install -y -qq curl
  DOWNLOADER="curl"
fi
info "Using downloader: $DOWNLOADER"

# Unified fetch helpers
fetch_stdout() { # fetch_stdout <url>
  if [[ $DOWNLOADER == "curl" ]]; then
    curl -fsSL "$1"
  else
    wget -qO- "$1"
  fi
}
fetch_file() { # fetch_file <url> <dest>
  if [[ $DOWNLOADER == "curl" ]]; then
    curl -fsSL -o "$2" "$1"
  else
    wget -q --show-progress -O "$2" "$1"
  fi
}

# ── Determine latest Flox version ────────────────────────────────────────────
info "Fetching latest Flox version from GitHub..."
FLOX_VERSION=$(fetch_stdout "https://api.github.com/repos/flox/flox/releases/latest" \
  | grep -o '"tag_name":"[^"]*"' | grep -o '[0-9][^"]*') \
  || { FLOX_VERSION="1.10.0"; warn "Could not fetch version – using fallback: $FLOX_VERSION"; }
info "Flox version: $FLOX_VERSION"

# ── Download .deb ─────────────────────────────────────────────────────────────
DEB_URL="https://downloads.flox.dev/by-env/stable/deb/flox-${FLOX_VERSION}.${DEB_ARCH}.deb"
TMP_DEB="/tmp/flox-${FLOX_VERSION}.${DEB_ARCH}.deb"

info "Downloading Flox $FLOX_VERSION ($DEB_ARCH)..."
info "URL: $DEB_URL"
fetch_file "$DEB_URL" "$TMP_DEB" \
  || error "Download failed. Check your internet connection and try again."

# ── Install .deb ──────────────────────────────────────────────────────────────
# Using 'apt install' instead of 'dpkg -i' so dependencies are resolved
# automatically and the apt repository is registered for future upgrades.
info "Installing Flox..."
apt-get install -y "$TMP_DEB"

# ── Clean up ──────────────────────────────────────────────────────────────────
rm -f "$TMP_DEB"

# ── Verify ────────────────────────────────────────────────────────────────────
if command -v flox &>/dev/null; then
  INSTALLED_VERSION=$(flox --version 2>/dev/null | head -1)
  info "Flox installed successfully: $INSTALLED_VERSION"
  echo ""
  echo "  Get started:"
  echo "    flox init       # create a new environment"
  echo "    flox search <pkg>   # search for packages"
  echo "    flox install <pkg>  # install a package"
  echo "    flox activate   # enter the environment"
  echo ""
  info "Future upgrades: sudo apt update && sudo apt upgrade flox"
else
  error "Installation appears to have failed – 'flox' command not found."
fi
