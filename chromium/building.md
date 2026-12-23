# Building the local Chromium checkout

How to rebuild the checkout at `/Users/Shared/code/chromium` on this machine.
Paths below are relative to that folder. The build's settings live in
`src/out/Default/args.gn`, whose comments explain each one. The settings file
and this document are really stored in the dotfiles repo's `chromium/` folder
and only linked into `src/`, so deleting `src/` doesn't lose them.

- **Freeing the disk space**: first save any edits, commits, and branches made
  in `src/`. Then delete everything in the checkout except `depot_tools/` and
  the `CLAUDE.md` link.
- **Restoring the deleted checkout**: run

  ```shell
  /Users/Shared/code/dotfiles/chromium/restore_checkout.sh
  ```

  It downloads the latest Chromium, relinks these notes and the build settings,
  and builds the browser. Expect it to take over six hours, about one of them
  for the download, and to use nearly 50 GB of disk space, build output
  included. Both figures come from the first download and build, in
  October 2026.
  - The script has never restored the real Chromium. Its dry run downloaded a
    tiny test repository and skipped the build. Delete this note once a restore
    succeeds.

- **Rebuild command**: from `src/`, run

  ```shell
  autoninja -C out/Default chrome
  ```

  `autoninja` keeps the Mac awake while it runs.

- **Full-build cost**: the first full build, finished 2026-10-16 at
  `symbol_level` 1, took 5 hours 16 minutes and left `src/out/Default` at 12
  GiB.
- **Changing `is_debug` or `symbol_level`** recompiles everything, at roughly
  the full-build cost above.
- **Variable values for one target**: at `symbol_level` 1 or below, the build
  omits variable values. To get them in one target without a full recompile, add
  these lines to that target's definition in its `BUILD.gn`:

  ```gn
  configs -= [ "//build/config/compiler:default_symbols" ]
  configs += [ "//build/config/compiler:symbols" ]
  ```

- **"Missing Metal Toolchain" errors**: run these two commands, then rebuild:

  ```shell
  xcodebuild -showComponent MetalToolchain
  xcrun -f metal
  ```

  The first full build failed this way at a shader step in ANGLE, Chromium's
  graphics layer, even though the first command reported the toolchain
  installed; after both commands, the step passed. Presumably the toolchain
  mounts on demand.
