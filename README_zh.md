[English](README.md) | 简体中文

# NuPhy Halo75 V2 — Caps Lock 氛围灯增强固件

> Caps Lock 锁定时侧边氛围灯条白色常亮，解锁后自动恢复；其余一切保持原厂行为。固件已实际烧录并验证通过。

**关键词：** NuPhy Halo75 V2、QMK 固件、Caps Lock、RGB 灯条、侧边灯效、自制固件、VIA、STM32F072、DFU、键盘改装

## 快速开始：烧录固件

1. 下载 [QMK Toolbox](https://github.com/qmk/qmk_toolbox/releases/latest)，Windows 下选 `qmk_toolbox.exe`（便携版）或 `qmk_toolbox_install.exe`（安装版）。
2. 键盘进入 DFU 模式：按住 `ESC` 插入数据线（有线模式）。
3. 在 QMK Toolbox 中打开 `02_固件成品_Firmware Builds/halo75v2_caps_white_side.bin`，点击 Flash。
4. 想恢复原厂，改刷 `02_固件成品_Firmware Builds/原厂回滚_v2.1.5.bin`。

更细的步骤、逐项勾选清单和常见问题，见 `04_文档_Documentation/使用说明.txt`、`04_文档_Documentation/刷机步骤清单.html` 和 `04_文档_Documentation/完整流程.md`。

## 目录结构

| 目录 | 内容 |
|---|---|
| `01_固件源码_Firmware Source/` | QMK 源码树（含 3 个子模块，补丁已应用）+ 一键编译脚本 `build_caps_white.sh`。不含任何 exe。 |
| `02_固件成品_Firmware Builds/` | 定制版固件 + 原厂回滚固件。 |
| `03_烧录工具_Flashing Tools/` | DFU 检测脚本、固件自检脚本；QMK Toolbox 请从上面的官方链接下载。 |
| `04_文档_Documentation/` | 完整流程（10 章）、使用说明、刷机清单、编译日志。 |
| `05_VIA配置_VIA Config/` | 原 VIA 按键与灯效配置备份。 |
| `06_原厂资料_Stock Materials/` | 原厂固件解包（MCU / RF / Dongle）、NuPhy 官方说明书与视频、干净源码包。 |
| `目录说明.md` | 项目总览，含完整背景与校验值。 |

## 技术实现

改动点只有一处：`01_固件源码_Firmware Source/qmk_firmware-nuphy-keyboards/keyboards/nuphy/halo75_v2/ansi/side.c` 第 388 / 393 行。锁 Caps Lock 时把侧边灯条设为白色常亮，解锁时恢复原灯效。

重新编译运行 `01_固件源码_Firmware Source/build_caps_white.sh`。注意作者本机原来的 QMK MSYS 已卸载，重编译需要先装回 QMK MSYS（约 4.7 GB）；只重新烧录则不需要，用 QMK Toolbox 即可。编译脚本按自身位置解析所有路径，clone 到任何目录都能直接跑。

## 固件校验值

| 文件 | 大小 | SHA1 |
|---|---|---|
| `halo75v2_caps_white_side.bin` | 67,192 B | `009ab30fadafc0015d654cbb0932872a80bc81ea` |
| `原厂回滚_v2.1.5.bin` | 73,276 B | `ae4e30576b6f669400a660b64613e7c3f73fbf6a` |

两份固件的向量表一致：SP `0x20000400`，Reset `0x08000191`。

## 关于大文件

QMK Toolbox 安装包（约 153.6 MiB）超过 GitHub 单文件 100 MB 的限制，因此**不在本仓库内**。请从官方 Releases 下载：[qmk/qmk_toolbox/releases/latest](https://github.com/qmk/qmk_toolbox/releases/latest)。

VIA 3.0 的 Windows 安装包（`via-3.0.0-win.exe`，约 67 MB）同样**未收录**。请从官方 [VIA Releases](https://github.com/the-via/releases/releases) 下载，或者直接用网页版配置器 [usevia.app](https://usevia.app/)。恢复键位和灯效只需要 `05_VIA配置_VIA Config/` 里的 JSON 备份就够。
