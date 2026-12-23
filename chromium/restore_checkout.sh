#!/bin/sh
#
# Copyright 2026 Ilya Sherman (ishermandom@)
# SPDX-License-Identifier: MIT
#
# restore_checkout.sh — brings back the Chromium checkout and builds it.
#
# For use after deleting the checkout to free disk space, all but
# `depot_tools/`, which holds Chromium's own download and build tools. This
# script downloads the latest Chromium source, links the notes and build
# settings from this repo back into it, and builds the browser. `building.md`
# says what to delete, and how much time and disk space a restore needs.
#
# Usage: ./restore_checkout.sh
#
# The script stops at the first step that fails. Once the problem is fixed, run
# it again: finished steps are quick to repeat. After a failed or interrupted
# download, delete everything but `depot_tools/` and `CLAUDE.md` before
# retrying.

set -u

CHECKOUT_DIR="/Users/Shared/code/chromium"

# This file sits in the dotfiles repo's `chromium/` folder. realpath finds that
# folder even when a rerun starts the script through its link in `src/`.
DOTFILES_DIR="$(dirname "$(dirname "$(realpath "$0")")")"

# Report the step that failed, then stop the script.
#
# Usage: stop_after_failure <step>
stop_after_failure() {
  echo "restore_checkout.sh: could not $1 (see errors above)" >&2
  exit 1
}

# fetch, gn, and autoninja all live in depot_tools. The slow ones, fetch and
# autoninja, keep the Mac awake while they run.
PATH="$CHECKOUT_DIR/depot_tools:$PATH"
export PATH

cd "$CHECKOUT_DIR" || stop_after_failure "open the checkout folder"

# fetch sets up new checkouts only, so a rerun after a later step failed skips
# the download. `--no-history` fetches a single commit of Chromium, and of each
# library it uses, instead of their full histories.
if [ ! -d src ] && ! fetch --no-history chromium; then
  echo "Before retrying, delete everything in $CHECKOUT_DIR except" >&2
  echo "depot_tools/ and CLAUDE.md." >&2
  stop_after_failure "download the source"
fi

cd src || stop_after_failure "open src/"

# Have git ignore the links that install.sh adds to `src/` below, so that
# `git status` there lists only real changes.
exclude_file=".git/info/exclude"
for linked_path in "$DOTFILES_DIR/chromium"/*; do
  # The leading slash limits the pattern to the top level of `src/`.
  pattern="/$(basename "$linked_path")"
  if ! grep -qxF "$pattern" "$exclude_file"; then
    echo "$pattern" >> "$exclude_file" \
      || stop_after_failure "add $pattern to $exclude_file"
  fi
done

# Link the notes and the build settings, `out/Default/args.gn`, into `src/`.
# install.sh also refreshes this account's other dotfiles links, and fails if
# any of them can't be made.
"$DOTFILES_DIR/install.sh" || stop_after_failure "link the dotfiles"

gn gen out/Default || stop_after_failure "generate the build files"
autoninja -C out/Default chrome || stop_after_failure "build Chromium"
