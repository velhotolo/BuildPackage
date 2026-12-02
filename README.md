# ⚡ BPACKAGE ⚡

![Status: Unstoppable](https://img.shields.io/badge/STATUS-UNSTOPPABLE-ff2e63?style=for-the-badge)
![Lua: Pure & Ruthless](https://img.shields.io/badge/LUA-PURE%20%26%20RUTHLESS-2c2d72?style=for-the-badge&logo=lua&logoColor=white)
![LÖVE: 11.5](https://img.shields.io/badge/LOVE-11.5-00b4d8?style=for-the-badge)
![Targets: Win64 + macOS](https://img.shields.io/badge/TARGETS-WIN64%20%2B%20MACOS-06d6a0?style=for-the-badge)
![Linux AppImage: Yeeted](https://img.shields.io/badge/LINUX%20APPIMAGE-YEETED%20INTO%20ORBIT-ffb703?style=for-the-badge)
![Balls: Ezergonal](https://img.shields.io/badge/BALLS-INCOMMENSURABLE%20EZERGONAL-9b5de5?style=for-the-badge)

> *"One configuration block to rule them all, one `.love` archive to bind them, and zero patience for tiny fonts."*
> — **Lucas Barbosa aka The Old Fool** (`old fool coding`)

---

## 🧠 What Is BPACKAGE?

**BPackage** is a no-nonsense release packaging script for **LÖVE (Love2D)** games and desktop tools. Instead of manually downloading runtimes, fusing `.love` files by hand, editing `Info.plist` XMLs with squinting eyes, and zipping folders every single time you ship a build, **BPackage** automates the whole pipeline in one command.

Why did I drop the Linux AppImage stage? Because **Arch Linux** users already run `love .` straight from the terminal with native power, and fractional scaling / XWayland quirks on AppImage runtimes tried to shrink my UI down to microscopic ant-sized pixels. So I **yeeted** the AppImage step straight out of `BPackage.sh` and focused on shipping clean **Universal `.love`**, **Windows 64-bit `.zip`**, and **macOS `.app.zip`** releases. I'll perform more tests, though. It's just that time isn't on my side right now. 

---

## 🚀 Quick Start

1. Drop `BPackage.sh` into the root of your LÖVE project.
2. Edit the **Software Configuration** block at the top of `BPackage.sh` (`APP_TITLE`, `APP_NAME`, `IDENTIFIER`, `AUTHOR`, `VERSION`, `LOVE_VERSION`, `ICON_ICO`, `ICON_ICNS`).
3. Put `icon.ico` and/or `icon.icns` in your project root if you want custom application icons.
4. Make it executable and run it:

```bash
chmod +x bpackage.sh
./bpackage.sh

```
P.S: "build.sh" was the first name I have to it while coding, and wrote doc + readme with it. Just edited to the final name.
