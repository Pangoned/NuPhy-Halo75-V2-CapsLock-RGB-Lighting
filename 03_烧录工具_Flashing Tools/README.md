# 烧录工具

本目录原本包含 `qmk_toolbox_complete.exe`（约 153.6 MiB）。它超过 GitHub 单文件 100 MB 的硬限制，因此**没有收录进仓库**，并已写入 `.gitignore` 防止误提交。请从官方渠道获取。

## 下载 QMK Toolbox

- 官方最新发布：<https://github.com/qmk/qmk_toolbox/releases/latest>
- Windows 用户选 `qmk_toolbox.exe`（便携版）或 `qmk_toolbox_install.exe`（安装版）
- macOS 用户选 `QMK.Toolbox.app.zip` 或 `QMK.Toolbox.pkg`

## 本目录保留的辅助脚本

- `check_dfu_device.bat` —— 检查 Windows 是否识别到 STM32 DFU 引导程序（VID_0483 / PID_DF11），并给出排查提示。
- `check_firmware.py` —— 刷机前后自检固件大小、SHA1、Cortex-M 向量表和熵，判断镜像是否可刷；支持传两个文件做对比。

用法示例：

```bash
python check_firmware.py ../02_固件成品_Firmware Builds/halo75v2_caps_white_side.bin
```
