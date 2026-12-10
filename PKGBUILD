# Maintainer: lqvp
pkgname=prime-wine-bin
pkgver=0.1.1
pkgrel=1
pkgdesc="Alternative approach to enable Amazon Prime Video HD playback on Linux (Wine + Brave AppImage)"
arch=('x86_64')
url="https://github.com/NelloKudo/prime-wine"
license=('AGPL-3.0-only')
depends=('fuse2' 'hicolor-icon-theme')
makedepends=('squashfs-tools')
provides=('prime-wine')
conflicts=('prime-wine')
options=('!strip' '!debug')
noextract=("PrimeWine-x86_64-${pkgver}.AppImage")
source=(
  "PrimeWine-x86_64-${pkgver}.AppImage::https://github.com/NelloKudo/prime-wine/releases/download/v${pkgver}/PrimeWine-x86_64.AppImage"
  "prime-wine.desktop"
)
sha256sums=('SKIP' 'SKIP')

package() {
  local appimage_src="${srcdir}/PrimeWine-x86_64-${pkgver}.AppImage"
  local appimage_dst="${pkgdir}/opt/prime-wine/PrimeWine-x86_64.AppImage"

  install -Dm755 "${appimage_src}" "${appimage_dst}"

  install -dm755 "${pkgdir}/usr/bin"
  ln -s /opt/prime-wine/PrimeWine-x86_64.AppImage "${pkgdir}/usr/bin/prime-wine"

  # Extract bundled icon without requiring FUSE inside CI containers
  local offset
  offset=$("${appimage_dst}" --appimage-offset)
  rm -rf "${srcdir}/extracted"
  unsquashfs -q -o "${offset}" -d "${srcdir}/extracted" "${appimage_dst}" prime-wine.png
  install -Dm644 "${srcdir}/extracted/prime-wine.png" \
    "${pkgdir}/usr/share/icons/hicolor/256x256/apps/prime-wine.png"

  install -Dm644 "${srcdir}/prime-wine.desktop" \
    "${pkgdir}/usr/share/applications/prime-wine.desktop"
}
