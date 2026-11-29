English | [简体中文](README_zh.md)

# NuPhy Halo75 V2 — Caps Lock Lighting Mod

> When Caps Lock is on, the side ambient light bar stays solid white; turn it off and the original lighting automatically returns. Everything else behaves exactly like stock. The firmware has been flashed and verified on real hardware.

**Keywords:** NuPhy Halo75 V2, QMK firmware, Caps Lock, RGB light bar, side lighting, custom firmware, VIA, STM32F072, DFU, keyboard mod

## Quick start — flash the firmware

1. Download [QMK Toolbox](https://github.com/qmk/qmk_toolbox/releases/latest). On Windows pick `qmk_toolbox.exe` (portable) or `qmk_toolbox_install.exe` (installer).
2. Put the keyboard into DFU mode: hold `ESC` while plugging in a wired USB cable.
3. Open `02_固件成品_Firmware Builds/halo75v2_caps_white_side.bin` in QMK Toolbox and click **Flash**.
4. To go back to stock, flash `02_固件成品_Firmware Builds/原厂回滚_v2.1.5.bin` instead.

For step-by-step instructions, a printable checklist, and troubleshooting, see `04_文档_Documentation/使用说明.txt`, `04_文档_Documentation/刷机步骤清单.html`, and `04_文档_Documentation/完整流程.md`.

## Repository layout

| Folder | Contents |
|---|---|
| `01_固件源码_Firmware Source/` | QMK source tree (3 submodules included, patch applied) + one-click build script `build_caps_white.sh`. No executables. |
| `02_固件成品_Firmware Builds/` | Custom firmware + stock rollback firmware. |
| `03_烧录工具_Flashing Tools/` | DFU detection and firmware self-check scripts. QMK Toolbox is available from the official link above. |
| `04_文档_Documentation/` | Full walkthrough (10 chapters), quick guide, flashing checklist, build log. |
| `05_VIA配置_VIA Config/` | Original VIA keymap and lighting configuration backup. |
| `06_原厂资料_Stock Materials/` | Stock firmware dumps (MCU / RF / dongle), NuPhy manuals and videos, clean source zip. |
| `目录说明.md` | Detailed Chinese overview with background and checksums. |

## How it works

There is exactly one code change: lines 388 / 393 of `01_固件源码_Firmware Source/qmk_firmware-nuphy-keyboards/keyboards/nuphy/halo75_v2/ansi/side.c`. When Caps Lock is locked, the side light bar is set to solid white; unlocking restores the original effect.

To rebuild, run `01_固件源码_Firmware Source/build_caps_white.sh`. Note: the original QMK MSYS installation on the author's machine was removed, so rebuilding requires reinstalling QMK MSYS (~4.7 GB); reflashing alone does not — QMK Toolbox is enough. The build script resolves all paths relative to itself, so it works from any clone location.

## Firmware checksums

| File | Size | SHA1 |
|---|---|---|
| `halo75v2_caps_white_side.bin` | 67,192 B | `009ab30fadafc0015d654cbb0932872a80bc81ea` |
| `原厂回滚_v2.1.5.bin` | 73,276 B | `ae4e30576b6f669400a660b64613e7c3f73fbf6a` |

Both images share the same vector table: SP `0x20000400`, Reset `0x08000191`.

## Large files

The QMK Toolbox installer (~153.6 MiB) exceeds GitHub's 100 MB per-file limit and is **not** included in this repository. Download it from the official [QMK Toolbox Releases](https://github.com/qmk/qmk_toolbox/releases/latest) page.

The VIA 3.0 Windows installer (`via-3.0.0-win.exe`, ~67 MB) is also **not** included. Get it from the official [VIA Releases](https://github.com/the-via/releases/releases) page, or use the web configurator at [usevia.app](https://usevia.app/). The VIA configuration JSON backups in `05_VIA配置_VIA Config/` are all you need to restore keymaps and lighting.
