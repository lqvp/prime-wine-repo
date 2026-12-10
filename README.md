# prime-wine-repo

Custom Arch Linux pacman repository for `prime-wine-bin` (packaged from [NelloKudo/prime-wine](https://github.com/NelloKudo/prime-wine)), automatically built via GitHub Actions.

- **Includes**: AppImage (`/opt/prime-wine/`), `/usr/bin/prime-wine`, desktop entry (with `--manage` action), and bundled icon
- **Schedule**: Checks upstream GitHub Releases every 6 hours and rebuilds automatically on update

## `/etc/pacman.conf`

```ini
[prime-wine-custom]
SigLevel = Optional TrustAll
Server = https://github.com/lqvp/prime-wine-repo/releases/download/repo
```

## Install

```bash
paru -Sy prime-wine-bin
```

> Note: Brave inside the Wine prefix does not auto-update. Run `prime-wine --manage` (or right-click the launcher icon) periodically to update Brave.
