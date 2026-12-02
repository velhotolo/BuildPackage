---

### 3. `DOCUMENTATION.md` — Ezergonal Technical Documentation

```markdown
# 🌌 BPACKAGE — EZERGONAL DOCUMENTATION

**Version:** 1.0.0\
**Runtime Target:** LÖVE `11.5` (LuaJIT / Lua)\
**Author:** Lucas Barbosa aka _The Old Fool_ (`old fool coding`)

---

## 1. Overview & Architecture

**BPackage** is a deterministic, fail-fast Bash release builder
designed for **LÖVE** projects. It runs with `set -euo pipefail`, meaning any
undefined variable, failed download, or broken command halts execution
immediately instead of producing half-baked release archives.

### Build Pipeline Stages

1. **Universal `.love` Packaging (`[1/3]`)**: Compresses project files at
   maximum deflate (`-9`) into `dist/<APP_NAME>.love` and creates a versioned
   copy `dist/<APP_NAME>-v<VERSION>-universal.love`. Build scripts, caches,
   temporary folders, VCS metadata, and archives are excluded so recursive
   packaging never happens.
2. **Windows 64-bit Packaging (`[2/3]`)**: Downloads or reuses the cached
   `love-<LOVE_VERSION>-win64.zip` runtime, fuses `love.exe` + `<APP_NAME>.love`
   into `<APP_NAME>.exe`, injects `icon.ico` if `wrestool` is available, removes
   unneeded runtime launchers/readmes, writes a clean `README.txt`, and outputs
   `<APP_NAME>-v<VERSION>-win64.zip`.
3. **macOS Bundle Packaging (`[3/3]`)**: Downloads or reuses the cached
   `love-<LOVE_VERSION>-macos.zip` runtime, renames `love.app` to
   `<APP_TITLE>.app`, embeds `<APP_NAME>.love` into `Contents/Resources/`,
   copies `icon.icns` if present, updates `CFBundleIdentifier` and
   `CFBundleName` in `Info.plist`, and preserves symlinks (`-y`) when creating
   `<APP_NAME>-v<VERSION>-macos.zip`.

---

## 2. Configuration Reference

All user-editable settings live in the **Software Configuration** block near the
top of `BPackage.sh`:

| Variable       | Type               | Example                            | Purpose                                                                                            |
| :------------- | :----------------- | :--------------------------------- | :------------------------------------------------------------------------------------------------- |
| `APP_TITLE`    | String             | `"My Awesome Software"`            | Human-readable title used in the `.app` bundle name, `Info.plist`, `README.txt`, and build banner. |
| `APP_NAME`     | String (no spaces) | `"MyAwesomeSoftware"`              | Safe filename token for `.love`, `.exe`, `.zip`, and internal bundle resources.                    |
| `IDENTIFIER`   | Reverse-DNS        | `"com.oldfool.myawesomesoftware"`  | Replaces `org.love2d.love` inside macOS `Info.plist`.                                              |
| `AUTHOR`       | String             | `"Lucas Barbosa aka The Old Fool"` | Written to build logs, `README.txt`, and macOS bundle metadata.                                    |
| `VERSION`      | SemVer / String    | `"1.0.0"`                          | Appended to output release filenames in `dist/`.                                                   |
| `LOVE_VERSION` | String             | `"11.5"`                           | Selects the LÖVE release tag and runtime download URLs.                                            |
| `ICON_ICO`     | Filename           | `"icon.ico"`                       | Optional Windows icon injected via `wrestool` when installed.                                      |
| `ICON_ICNS`    | Filename           | `"icon.icns"`                      | Optional macOS icon copied into `Contents/Resources/`.                                             |

---

## 3. Workspace Directories & Cache Behavior

| Path               | Managed By | Persistence | Description                                                                              |
| :----------------- | :--------- | :---------- | :--------------------------------------------------------------------------------------- |
| `dist/`            | `BPackage.sh` | Persistent  | Final distributable artifacts (`.love`, Windows `.zip`, macOS `.zip`).                   |
| `.bpackage_cache/` | `BPackage.sh` | Persistent  | Downloaded LÖVE runtime `.zip` archives so repeat builds don't re-download every time.   |
| `.bpackage_tmp/`   | `BPackage.sh` | Ephemeral   | Temporary extraction and assembly folder; automatically deleted at the end of every run. |

To force fresh downloads of the LÖVE runtimes, delete `.bpackage_cache/` before
running `./BPackage.sh`.

---

## 4. Icon Handling Rules

- **Windows (`icon.ico`)**: Place `icon.ico` in the project root. If `wrestool`
  is installed (`icoutils`), BPackage attempts to replace icon group `14` before
  fusing `love.exe` with the `.love` archive. If `wrestool` is missing, it logs
  a warning and continues without failing.
- **macOS (`icon.icns`)**: Place `icon.icns` in the project root. When present,
  BPackage copies it into `<APP_TITLE>.app/Contents/Resources/` as
  `OS X AppIcon.icns` (and `GameIcon.icns` if applicable).

---

## 5. Why Linux AppImage Was Removed

Linux AppImage packaging was intentionally removed from **BPackage**:

- On Linux desktops (especially Wayland/XWayland setups), AppImage runtimes can
  suffer from DPI / scaling mismatches that shrink windows or UI text to
  microscopic sizes.
- Developers and Linux users can run `.love` archives or project directories
  directly with `love` (`love dist/MyAwesomeSoftware.love` or `love .`) using
  their native system runtime and display configuration.

---

## 6. Troubleshooting

- **`[ERROR] Missing required dependency: curl|zip|unzip`**: Install the missing
  utility using your system package manager (`sudo pacman -S curl zip unzip` on
  Arch Linux).
- **Windows icon did not change**: Install `icoutils` so `wrestool` is available
  in `PATH`, then re-run `./BPackage.sh`.
- **Stale files inside build**: Ensure temporary test builds or unwanted local
  files aren't sitting in the root directory, and inspect the `-x` exclusion
  list in stage `[1/3]` if you need extra ignore patterns.
```

