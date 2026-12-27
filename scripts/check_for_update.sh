#!/bin/bash

# Check for a published update to the Portsdown 4 NTSC fork.
# Use the same repository owner as update.sh.
GIT_SRC_FILE="/home/pi/.portsdown_gitsrc"
GIT_SRC="Marx1"
if [ -f "$GIT_SRC_FILE" ]; then
  GIT_SRC=$(tr -d '\r' < "$GIT_SRC_FILE")
fi
case "$GIT_SRC" in
  ""|BritishAmateurTelevisionClub|davecrump) GIT_SRC="Marx1" ;;
esac
if [[ ! "$GIT_SRC" =~ ^[A-Za-z0-9][A-Za-z0-9-]*$ ]]; then
  printf 'Invalid GitHub repository owner in %s\n' "$GIT_SRC_FILE" >&2
  exit 1
fi

BASE_URL="https://raw.githubusercontent.com/${GIT_SRC}/portsdown4_NTSC/master"
VERSION_URL="$BASE_URL/scripts/latest_version.txt"
UPDATE_URL="$BASE_URL/update.sh"
INSTALLED_FILE="/home/pi/rpidatv/scripts/installed_version.txt"
UPDATE_FILE="/home/pi/update.sh"

# Use temporary files so a failed download cannot overwrite the installed
# version or an existing updater.
VERSION_TMP=$(mktemp) || exit 1
UPDATE_TMP=""
cleanup() {
  rm -f -- "$VERSION_TMP"
  if [ -n "$UPDATE_TMP" ]; then rm -f -- "$UPDATE_TMP"; fi
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

if ! wget --timeout=10 --tries=2 -q -O "$VERSION_TMP" "$VERSION_URL"; then
  printf 'Unable to download the latest NTSC version from:\n%s\n' "$VERSION_URL" >&2
  printf '\nPress any key to return to the main menu\n'
  read -r -n 1
  exit 1
fi

LATESTVERSION=$(tr -d '\r' < "$VERSION_TMP")
if [[ ! "$LATESTVERSION" =~ ^20[0-9]{7}$ ]]; then
  printf 'Invalid published version (expected 9 digits beginning with 20).\n' >&2
  printf '\nPress any key to return to the main menu\n'
  read -r -n 1
  exit 1
fi

if [ -f "$INSTALLED_FILE" ]; then
  INSTALLEDVERSION=$(tr -d '\r' < "$INSTALLED_FILE")
else
  INSTALLEDVERSION=""
fi

printf 'Repository: %s/portsdown4_NTSC\n' "$GIT_SRC"
printf 'Latest version: %s\n' "$LATESTVERSION"
if [[ ! "$INSTALLEDVERSION" =~ ^20[0-9]{7}$ ]]; then
  printf 'Installed version is missing or invalid. Force an update? (y/n)\n'
elif [ "$LATESTVERSION" -gt "$INSTALLEDVERSION" ]; then
  printf 'Installed version: %s\n' "$INSTALLEDVERSION"
  printf 'An update is available. Upgrade now? (y/n)\n'
elif [ "$LATESTVERSION" -eq "$INSTALLEDVERSION" ]; then
  printf 'The installed version %s is the latest available. Force an update? (y/n)\n' "$INSTALLEDVERSION"
else
  printf 'The installed version %s is newer than the published version. Force an update? (y/n)\n' "$INSTALLEDVERSION"
fi

read -r -n 1
printf '\n'
if [[ "$REPLY" != "y" && "$REPLY" != "Y" ]]; then
  printf 'Not upgrading\n'
  exit 0
fi

UPDATE_TMP=$(mktemp "/home/pi/.portsdown-update.XXXXXXXX") || exit 1
if ! wget --timeout=30 --tries=2 -q -O "$UPDATE_TMP" "$UPDATE_URL"; then
  printf 'Unable to download update script from:\n%s\n' "$UPDATE_URL" >&2
  exit 1
fi
# Check the downloaded script before replacing or executing the existing one.
if [ ! -s "$UPDATE_TMP" ] || ! head -n 1 "$UPDATE_TMP" | grep -q '^#!/bin/bash' || ! bash -n "$UPDATE_TMP"; then
  printf 'Downloaded update script is invalid; no update was started.\n' >&2
  exit 1
fi
chmod +x "$UPDATE_TMP" || exit 1
mv -f -- "$UPDATE_TMP" "$UPDATE_FILE" || exit 1
UPDATE_TMP=""
printf 'Updating from %s/portsdown4_NTSC...\n' "$GIT_SRC"
cd /home/pi || exit 1
bash "$UPDATE_FILE" -p
