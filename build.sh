#!/usr/bin/env bash
set -euo pipefail

REPO_NAME="prime-wine-custom"
TARGET_VERSION="${TARGET_VERSION:?TARGET_VERSION is required (e.g. 0.1.1)}"
PKGREL=$(sed -n 's/^pkgrel=//p' /work/PKGBUILD | head -n 1)

if [[ -z "${PKGREL}" ]]; then
  echo "Failed to parse pkgrel from /work/PKGBUILD" >&2
  exit 1
fi

echo "==> Updating Arch container and installing build prerequisites..."
pacman -Syu --noconfirm --needed base-devel sudo squashfs-tools

# Create unprivileged builder user for makepkg
if ! id -u builder &>/dev/null; then
  useradd -m builder
  echo "builder ALL=(ALL) NOPASSWD: ALL" >> /etc/sudoers
fi

# Speed up package compression in CI
sed -i 's/^COMPRESSZST=.*/COMPRESSZST=(zstd -c -T0 --fast -)/' /etc/makepkg.conf

BUILD_DIR="/tmp/build/prime-wine-bin"
rm -rf "${BUILD_DIR}"
mkdir -p "${BUILD_DIR}"

cp /work/PKGBUILD /work/prime-wine.desktop "${BUILD_DIR}/"
sed -i "s/^pkgver=.*/pkgver=${TARGET_VERSION}/" "${BUILD_DIR}/PKGBUILD"
chown -R builder:builder "${BUILD_DIR}"

echo "==> Building prime-wine-bin ${TARGET_VERSION}..."
su - builder -c "cd ${BUILD_DIR} && makepkg -s --noconfirm"

echo "==> Collecting packages and generating pacman repository database..."
OUT_DIR="/work/out"
rm -rf "${OUT_DIR}"
mkdir -p "${OUT_DIR}"

cp "${BUILD_DIR}/"*.pkg.tar.zst "${OUT_DIR}/"

cd "${OUT_DIR}"
repo-add "${REPO_NAME}.db.tar.zst" *.pkg.tar.zst

# GitHub Releases does not preserve symlinks; replace with real copies
rm -f "${REPO_NAME}.db" "${REPO_NAME}.files"
cp "${REPO_NAME}.db.tar.zst" "${REPO_NAME}.db"
cp "${REPO_NAME}.files.tar.zst" "${REPO_NAME}.files"

echo "${TARGET_VERSION}" > "${OUT_DIR}/version.txt"
echo "${TARGET_VERSION}-${PKGREL}" > "${OUT_DIR}/package-version.txt"

ls -lh "${OUT_DIR}"
echo "==> Build completed: $(cat "${OUT_DIR}/version.txt")"
