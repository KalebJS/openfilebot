#!/usr/bin/env bash
set -euo pipefail

# Build a self-contained macOS application bundle and release artifacts.
#
# Prerequisites:
#   ant -lib <ivy.jar> resolve fatjar
#
# Usage:
#   installer/mac/package.sh
#
# Environment:
#   VERSION            Override the version derived from git/Settings.properties
#   FATJAR             Override the fat JAR path
#   ARCH               Override the target architecture (default: host architecture)
#   MACOS_MIN_VERSION  Minimum supported macOS version (default: 11.0)

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$ROOT"

usage() {
	echo "Usage: $0" >&2
	echo "Build the OpenFileBot macOS app bundle, DMG, and portable archive." >&2
	exit "${1:-1}"
}

if [ "${1:-}" = "--help" ] || [ "${1:-}" = "-h" ]; then
	usage 0
fi

# Derive the release version the same way build.xml does: latest git tag first,
# then the fallback in Settings.properties.
VERSION="${VERSION:-$(git describe --tags --abbrev=0 2>/dev/null || true)}"
VERSION="${VERSION#v}"
if [ -z "$VERSION" ]; then
	VERSION="$(sed -n 's/^application\.version: *//p' source/org/openfilebot/Settings.properties | head -n 1)"
fi
if [ -z "$VERSION" ]; then
	echo "Unable to determine application version" >&2
	exit 1
fi

# jpackage accepts only a numeric CFBundleVersion (for example 0.9.9), and it
# rejects versions whose first component is zero. Use a valid placeholder for
# jpackage and write the real Apple-compatible version into Info.plist below.
APP_VERSION="$(printf '%s' "$VERSION" | sed -E 's/^([0-9]+(\.[0-9]+){0,2}).*/\1/')"
if ! printf '%s' "$APP_VERSION" | grep -Eq '^[0-9]+(\.[0-9]+){0,2}$'; then
	APP_VERSION="1.0.0"
fi
JPACKAGE_APP_VERSION="$APP_VERSION"
case "$APP_VERSION" in
	0|0.*)
		JPACKAGE_APP_VERSION="1.0.0"
		;;
esac

MACOS_MIN_VERSION="${MACOS_MIN_VERSION:-11.0}"

ARCH="${ARCH:-$(uname -m)}"
case "$ARCH" in
	arm64|aarch64)
		ARCH="arm64"
		NATIVE_DIR="lib/native/mac-arm64"
		;;
	x86_64)
		NATIVE_DIR="lib/native/mac-x86_64"
		;;
	*)
		echo "Unsupported architecture: $ARCH" >&2
		exit 1
		;;
esac

FATJAR="${FATJAR:-$ROOT/dist/openfilebot_${VERSION}.jar}"
if [ ! -f "$FATJAR" ]; then
	FATJAR="$(ls -t "$ROOT"/dist/openfilebot_*.jar 2>/dev/null | head -n 1 || true)"
fi
if [ -z "${FATJAR:-}" ] || [ ! -f "$FATJAR" ]; then
	echo "Fat JAR not found. Run 'ant resolve fatjar' first." >&2
	exit 1
fi

NATIVE_LIBS=(
	libmediainfo.dylib
	lib7-Zip-JBinding.dylib
	libjnidispatch.dylib
	fpcalc
)
for lib in "${NATIVE_LIBS[@]}"; do
	if [ ! -f "$NATIVE_DIR/$lib" ]; then
		echo "Missing native library: $NATIVE_DIR/$lib" >&2
		exit 1
	fi
done

WORK_DIR="$ROOT/dist/mac"
INPUT_DIR="$WORK_DIR/input"
APP_IMAGE_DIR="$WORK_DIR/app-image"

rm -rf "$WORK_DIR"
mkdir -p "$INPUT_DIR" "$APP_IMAGE_DIR"

# Fail early if the fat JAR was resolved with the wrong JavaFX classifier.
unzip -p "$FATJAR" libglass.dylib > "$WORK_DIR/libglass.dylib" 2>/dev/null || true
if [ ! -s "$WORK_DIR/libglass.dylib" ] || ! file "$WORK_DIR/libglass.dylib" | grep -q "$ARCH"; then
	echo "The fat JAR does not contain $ARCH macOS JavaFX natives: $FATJAR" >&2
	if [ "$ARCH" = "arm64" ]; then
		echo "Rebuild with: ant -Djavafx.classifier=mac-aarch64 ... clean resolve fatjar" >&2
	else
		echo "Rebuild with: ant -Djavafx.classifier=mac ... clean resolve fatjar" >&2
	fi
	exit 1
fi

cp "$FATJAR" "$INPUT_DIR/openfilebot.jar"
cp installer/mac/logging.properties "$INPUT_DIR/logging.properties"
for lib in "${NATIVE_LIBS[@]}"; do
	cp "$NATIVE_DIR/$lib" "$INPUT_DIR/$lib"
done
chmod +x "$INPUT_DIR/fpcalc"

jpackage \
	--type app-image \
	--name OpenFileBot \
	--dest "$APP_IMAGE_DIR" \
	--input "$INPUT_DIR" \
	--main-jar openfilebot.jar \
	--main-class org.openfilebot.Main \
	--icon "$ROOT/installer/mac/openfilebot.icns" \
	--app-version "$JPACKAGE_APP_VERSION" \
	--vendor "MasterxQ" \
	--description "OpenFileBot media renamer" \
	--copyright "MasterxQ" \
	--mac-package-identifier org.openfilebot.OpenFileBot \
	--mac-package-name OpenFileBot \
	--mac-app-category utilities \
	--java-options '-Dapplication.deployment=app' \
	--java-options "-Djpackage.app-version=$VERSION" \
	--java-options '-Dapplication.update=skip' \
	--java-options '-Dunixfs=false' \
	--java-options '-DuseExtendedFileAttributes=true' \
	--java-options '-DuseCreationDate=false' \
	--java-options '-Djava.net.useSystemProxies=true' \
	--java-options '-Dfile.encoding=UTF-8' \
	--java-options '-Djna.nosys=true' \
	--java-options '-Djna.nounpack=true' \
	--java-options '-Djna.boot.library.path=$APPDIR' \
	--java-options '-Djna.library.path=$APPDIR' \
	--java-options '-Djava.library.path=$APPDIR' \
	--java-options '-Dorg.openfilebot.AcoustID.fpcalc=$APPDIR/fpcalc' \
	--java-options '-Dorg.openfilebot.UserFiles.fileChooser=Swing' \
	--java-options '-Djava.util.logging.config.file=$APPDIR/logging.properties' \
	--java-options '-Dapple.laf.useScreenMenuBar=true' \
	--java-options '-Dapple.awt.application.name=OpenFileBot'

APP="$APP_IMAGE_DIR/OpenFileBot.app"
if [ ! -d "$APP" ]; then
	echo "jpackage did not create $APP" >&2
	exit 1
fi

# jpackage rejects app versions starting with zero, so write the real
# Apple-compatible version into the generated Info.plist.
plutil -replace CFBundleShortVersionString -string "$VERSION" "$APP/Contents/Info.plist"
plutil -replace CFBundleVersion -string "$APP_VERSION" "$APP/Contents/Info.plist"
plutil -replace LSMinimumSystemVersion -string "$MACOS_MIN_VERSION" "$APP/Contents/Info.plist"

# Changing Info.plist invalidates the ad-hoc signature created by jpackage.
codesign --force --sign - "$APP"

DMG_STAGE="$WORK_DIR/dmg-stage"
rm -rf "$DMG_STAGE"
mkdir -p "$DMG_STAGE"
ditto "$APP" "$DMG_STAGE/OpenFileBot.app"
ln -s /Applications "$DMG_STAGE/Applications"

DMG_OUT="$ROOT/dist/openfilebot_${VERSION}-macos-${ARCH}.dmg"
PORTABLE_OUT="$ROOT/dist/openfilebot_${VERSION}-portable-macos-${ARCH}.tar.gz"

hdiutil create -volname "OpenFileBot" -srcfolder "$DMG_STAGE" -ov -format UDZO "$DMG_OUT"
echo
COPYFILE_DISABLE=1 tar --no-xattrs -czf "$PORTABLE_OUT" -C "$APP_IMAGE_DIR" OpenFileBot.app

echo
echo "Created:"
echo "  $APP"
echo "  $DMG_OUT"
echo "  $PORTABLE_OUT"
