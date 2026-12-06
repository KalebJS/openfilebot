# OpenFileBot

GPL media renamer and organizer for Windows, Linux, and macOS (Apple Silicon).

OpenFileBot is based on the latest FileBot source with GPLv3 license.

OpenFileBot helps you batch-rename movies, series episodes, and anime files using online metadata.
It can match files to common naming schemes, move them into clean folder structures, and keep your media library consistent.
For everyday workflows, it also includes subtitle and verification tools available in the interface.

Thanks to the original author and his community, FileBot is a great tool for renaming and organizing media files.

This version does not have the same development power and support as the commercial FileBot.

If you wish good support and a strongly maintained project please use the original FileBot project instead.

[FileBot](https://www.filebot.net/)

If you are fine with basic fixes and updates you are on the right place.

But still if you discover an issue, feel free to open an issue. Attach everything you can find, logs, screenshots what you did and what you expected. If I find some time, i will try to fix it.

Functions and design are currently being revised.

I don't want donations, if somebody tells you you need to pay for OpenFileBot, it's a scam. Not do it!

## Releases

[![Github All Releases](https://img.shields.io/github/downloads/masterxq/openfilebot/total.svg)](https://github.com/masterxq/openfilebot/releases)
[![Github Releases](https://img.shields.io/github/downloads/masterxq/openfilebot/latest/total.svg)](https://github.com/masterxq/openfilebot/releases/latest)

## Build and Signing

- Local build (unsigned): see [COMPILING.md](COMPILING.md)
- Signing setup (local + CI): see [SIGNING.md](SIGNING.md)

## Installation

### Debian / Ubuntu (`.deb`)

Install local release packages with `apt` so dependencies are resolved automatically:

```bash
sudo apt install ./openfilebot_<version>_<arch>.deb
```

Notes:

- Use `./` (or full path) so `apt` treats it as a local file.
- `apt install ./...deb` resolves and installs missing dependencies from configured repositories.
- `dpkg -i ...deb` alone does not resolve dependencies automatically.

### Debian / Ubuntu (APT Repository)

Signed APT repository:

- `https://masterxq.github.io/openfilebot-repo/apt`

Add key + source (`stable` channel):

```bash
sudo mkdir -p /etc/apt/keyrings
curl -fsSL https://masterxq.github.io/openfilebot-repo/apt/keyrings/openfilebot-archive-keyring.gpg \
	| sudo tee /etc/apt/keyrings/openfilebot-archive-keyring.gpg >/dev/null

echo "deb [signed-by=/etc/apt/keyrings/openfilebot-archive-keyring.gpg] https://masterxq.github.io/openfilebot-repo/apt stable main" \
	| sudo tee /etc/apt/sources.list.d/openfilebot.list >/dev/null

sudo apt update
sudo apt install openfilebot
```

Testing channel:

```bash
echo "deb [signed-by=/etc/apt/keyrings/openfilebot-archive-keyring.gpg] https://masterxq.github.io/openfilebot-repo/apt testing main" \
	| sudo tee /etc/apt/sources.list.d/openfilebot.list >/dev/null
```

### macOS (Apple Silicon)

Download the latest `openfilebot_<version>-macos-arm64.dmg` from [GitHub Releases](https://github.com/masterxq/openfilebot/releases), open the DMG, drag OpenFileBot to Applications, and launch it.

The macOS build is currently unsigned. On first launch, macOS Gatekeeper may block it:

- Right-click OpenFileBot in Applications and choose **Open**, then confirm.
- Or, if macOS reports that the app is damaged, remove the quarantine flag:

  ```bash
  xattr -dr com.apple.quarantine /Applications/OpenFileBot.app
  ```

- On recent macOS versions, you can also allow the app under **System Settings → Privacy & Security → Open Anyway**.

A portable `openfilebot_<version>-portable-macos-arm64.tar.gz` is also available. Extract it and run `OpenFileBot.app` from anywhere. It includes its own Java runtime, so no system Java installation is required.

macOS builds are Apple Silicon only for now. Intel Macs, signed builds, and notarized builds are not yet available.


## Screenshots

![OpenFileBot New Design](docs/filebot_new_design.png)
![Previews with Details](docs/previews_with_details.png)

## Pipeline Platform Support

Portable packages:

- Linux `aarch64`: `*-portable-linux-aarch64.tar.gz` (requires an installed Java 21 runtime)
- Linux `x86_64`: `*-portable-linux-x86_64.tar.gz` (requires an installed Java 21 runtime)
- Windows `x64`: `*-portable-win64.zip` (jpackage app-image with bundled Java runtime, no Java installation required; extract and run `OpenFileBot.exe`, all settings and caches are kept in the `data` folder next to it)
- macOS `arm64`: `*-portable-macos-arm64.tar.gz` (jpackage app-image with bundled Java runtime, no Java installation required)

Installer packages (from current pipeline):

- Debian package (`.deb`) is built on `ubuntu-latest`.
- Windows installer (`.msi`) is built on `windows-latest` in the manual release workflow.
- macOS disk image (`.dmg`) is built on `macos-15` in the manual release workflow.
- Based on the current workflow runners, the practical installer targets are:

- Debian `amd64`, `i386`, `armhf`
- Windows `x64`
- macOS `arm64` (Apple Silicon)

## AI-Assisted Development

OpenFileBot is developed with the help of AI tools.
