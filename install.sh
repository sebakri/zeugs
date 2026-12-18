#!/bin/sh
# Installs zeugs apps from their GitHub releases into /Applications/zeugs.
# Usage: curl -fsSL https://sebakri.github.io/zeugs/install.sh | sh -s -- draw
#        curl -fsSL https://sebakri.github.io/zeugs/install.sh | sh -s -- all
# Check installed versions without changing them:
#        curl -fsSL https://sebakri.github.io/zeugs/install.sh | sh -s -- check note
# Set ZEUGS_VERSION to install a specific version of one app.
# Set ZEUGS_DEST to change the target folder.
set -eu

REPO="sebakri/zeugs"
APPS="draw note pdf sweep table"
DEST="${ZEUGS_DEST:-/Applications/zeugs}"
MODE=install

case "${1:-}" in
  check)
    MODE=check
    shift
    ARG="${1:-all}"
    ;;
  *) ARG="${1:-}" ;;
esac

[ "$(uname -s)" = Darwin ] || { echo "The zeugs apps are for macOS." >&2; exit 1; }

app_name() {
  case "$1" in
    draw) echo Draw ;;
    note) echo Note ;;
    pdf) echo Pdf ;;
    table) echo Table ;;
    sweep) echo Sweep ;;
  esac
}

latest_version() {
  curl -fsSL "https://api.github.com/repos/$REPO/releases?per_page=100" \
    | grep -o "\"tag_name\": *\"$1-v[0-9][0-9.]*\"" | head -n 1 \
    | sed "s/.*$1-v//; s/\"//"
}

installed_version() {
  plist="$DEST/$1.app/Contents/Info.plist"
  [ -f "$plist" ] || return 0
  /usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$plist" 2>/dev/null || true
}

# True when version $1 is newer than version $2.
version_gt() {
  awk -v a="$1" -v b="$2" 'BEGIN {
    n = split(a, x, "."); m = split(b, y, "."); if (n < m) n = m
    for (i = 1; i <= n; i++) {
      if ((x[i] + 0) > (y[i] + 0)) exit 0
      if ((x[i] + 0) < (y[i] + 0)) exit 1
    }
    exit 1
  }'
}

check_app() {
  app="$1"
  name="$(app_name "$app")"
  version="$(latest_version "$app")"
  if [ -z "$version" ]; then
    echo "$name: no release yet."
    [ "$ARG" = all ] && return 0
    return 1
  fi
  installed="$(installed_version "$app")"
  if [ -z "$installed" ]; then
    echo "$name: not installed (latest $version)"
  elif [ "$installed" = "$version" ]; then
    echo "$name: $installed (up to date)"
  elif version_gt "$installed" "$version"; then
    echo "$name: $installed installed (newer than latest $version)"
  else
    echo "$name: $installed installed ($version available)"
  fi
}

install_app() {
  app="$1"
  name="$(app_name "$app")"

  pinned=false
  version="${ZEUGS_VERSION:-}"
  if [ -n "$version" ]; then
    pinned=true
  else
    # The API lists releases newest first.
    version="$(latest_version "$app")"
  fi
  if [ -z "$version" ]; then
    echo "No release for $app yet."
    [ "$ARG" = all ] && return 0
    return 1
  fi

  installed="$(installed_version "$app")"
  if [ "$pinned" = false ] && [ -n "$installed" ]; then
    if [ "$installed" = "$version" ]; then
      echo "$name is up to date ($version)."
      return 0
    fi
    if version_gt "$installed" "$version"; then
      echo "$name $installed is newer than the latest release ($version)."
      return 0
    fi
    echo "Updating $name $installed -> $version"
  fi

  file="${name}_${version}_universal.dmg"
  base="https://github.com/$REPO/releases/download/$app-v$version"
  work="$(mktemp -d)"
  mount="$work/mount"
  trap 'hdiutil detach -quiet "$mount" 2>/dev/null || true; rm -rf "$work"' EXIT INT TERM

  echo "Downloading $file"
  curl -fSL --progress-bar -o "$work/$file" "$base/$file"
  curl -fsSL -o "$work/$file.sha256" "$base/$file.sha256"

  expected="$(awk '{print $1}' "$work/$file.sha256")"
  actual="$(shasum -a 256 "$work/$file" | awk '{print $1}')"
  if [ -z "$expected" ] || [ "$expected" != "$actual" ]; then
    echo "The checksum of $file does not match. Nothing was installed." >&2
    return 1
  fi

  mkdir -p "$mount" "$DEST"
  hdiutil attach -readonly -nobrowse -quiet -mountpoint "$mount" "$work/$file"
  bundle="$(find "$mount" -maxdepth 1 -name '*.app' | head -n 1)"
  [ -n "$bundle" ] || { echo "The disk image has no app." >&2; return 1; }

  target="$DEST/$(basename "$bundle")"
  rm -rf "$target"
  cp -R "$bundle" "$target"
  # The apps are signed ad hoc and not notarized. Without the quarantine flag macOS opens them.
  xattr -cr "$target"
  echo "Installed $target"
}

case "$ARG" in
  all) LIST="$APPS" ;;
  draw|note|pdf|sweep|table) LIST="$ARG" ;;
  *) echo "Usage: install.sh [check] <all|draw|note|pdf|sweep|table>" >&2; exit 2 ;;
esac

# Give the folder the zeugs icon. This is cosmetic, so a failure is ignored.
set_folder_icon() {
  tmp="$(mktemp -d)"
  if curl -fsSL -o "$tmp/zeugs.png" "https://sebakri.github.io/zeugs/assets/zeugs.png"; then
    ICON="$tmp/zeugs.png" FOLDER="$DEST" osascript -l JavaScript -e 'ObjC.import("AppKit"); const e = $.NSProcessInfo.processInfo.environment; const img = $.NSImage.alloc.initWithContentsOfFile(e.objectForKey("ICON")); $.NSWorkspace.sharedWorkspace.setIconForFileOptions(img, e.objectForKey("FOLDER"), 0)' >/dev/null 2>&1 || true
  fi
  rm -rf "$tmp"
}

status=0
if [ "$MODE" = check ]; then
  for app in $LIST; do
    ( check_app "$app" ) || status=1
  done
  exit $status
fi

for app in $LIST; do
  # A subshell keeps the cleanup trap of each app separate.
  ( install_app "$app" ) || status=1
done
[ -d "$DEST" ] && set_folder_icon
exit $status
