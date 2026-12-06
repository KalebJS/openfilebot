# Compiling on Windows

## Requirements

* JDK 21 (LTS) or newer
* [Apache Ant](https://ant.apache.org/bindownload.cgi)
* [Apache Ivy](https://ant.apache.org/ivy/download.cgi)
* [WiX Toolset](https://github.com/wixtoolset/wix3/releases/latest)

## Compiling

Run the default Windows build:

`build.bat`

This resolves dependencies and builds the fatjar.

Or build manually (no Microsoft Store required):

1. `ant -lib ivy.jar clean resolve fatjar`
2. Build MSI with `jpackage --type msi` from the generated fatjar

Notes:

* The release workflow uses `jpackage` for Windows MSI builds.
* The generated MSI can be installed and run by standard Windows users without Microsoft Store.

# Compiling on macOS (Apple Silicon)

## Requirements

* macOS 11 or newer on Apple Silicon
* JDK 21 (LTS) or newer
* [Apache Ant](https://ant.apache.org/bindownload.cgi)
* [Apache Ivy](https://ant.apache.org/ivy/download.cgi)

## Compiling

1. Resolve dependencies and build the fatjar with the Apple Silicon JavaFX
   classifier:

   ```bash
   ant -Djavafx.classifier=mac-aarch64 -lib /path/to/ivy.jar clean resolve fatjar
   ```

2. Build the app bundle, DMG, and portable archive:

   ```bash
   installer/mac/package.sh
   ```

The packaging script uses the `lib/native/mac-arm64` native libraries and the
JDK that runs `jpackage`, so the resulting app includes its own Java runtime.
Use JDK 21 for release builds to match CI; a newer local JDK also works, but
may require a newer macOS minimum than the default `11.0`. Set
`MACOS_MIN_VERSION` if you need a different minimum supported version.

Outputs:

* `dist/mac/app-image/OpenFileBot.app`
* `dist/openfilebot_<version>-macos-arm64.dmg`
* `dist/openfilebot_<version>-portable-macos-arm64.tar.gz`

Notes:

* The macOS package is currently unsigned. See the installation notes in
  `README.md` for the Gatekeeper workaround.
* Intel Mac builds are not supported yet.
