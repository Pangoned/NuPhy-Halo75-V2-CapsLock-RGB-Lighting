#!/usr/bin/env bash
# ============================================================================
# NuPhy Halo75 V2 - Caps 左侧灯条变白 固件编译脚本（最终版）
#
# 功能（已确认的最终规格）：
#   Caps 锁定 -> 左上角 5 颗氛围灯条白色常亮（RGB 255,255,255）
#   Caps 解锁 -> 自动恢复，侧灯动画照常
#   CAPS 键自身灯光：完全不动，保持原厂行为
#   其余所有灯效：完全不动
#
# 改动位置（本脚本会校验，不会重复修改）：
#   keyboards/nuphy/halo75_v2/ansi/side.c  第 388/393 行
#   set_left_rgb(colour_lib[4]...) -> set_left_rgb(0xff, 0xff, 0xff)
#
# 运行（QMK MSYS 终端）：
#   bash "/c/Users/nuoyun111/WorkBuddy/瞎搞/NuPhy-Halo75V2/01_固件源码/build_caps_white.sh"
# ============================================================================
set -euo pipefail

FLASH_DIR="/c/Users/nuoyun111/WorkBuddy/瞎搞/NuPhy-Halo75V2"
QMK_HOME="${QMK_HOME:-$FLASH_DIR/01_固件源码/qmk_firmware-nuphy-keyboards}"
OUT_DIR="$FLASH_DIR/02_固件成品"
TOOL_DIR="$FLASH_DIR/03_烧录工具"
KB="nuphy/halo75_v2/ansi"
KM="via"
OUT_NAME="halo75v2_caps_white_side.bin"

# ---- 环境兜底：在 QMK MSYS 里跑则原样；从别的 shell 调则补 PATH/HOME ----
if [ -z "${HOME:-}" ] || [ ! -d "$HOME" ]; then
    export HOME=/c/Users/nuoyun111
fi
export USERPROFILE="${USERPROFILE:-C:\\Users\\nuoyun111}"
if ! command -v make >/dev/null 2>&1; then
    export PATH="/usr/local/bin:/usr/bin:/opt/qmk/bin:/mingw64/bin:$PATH"
fi
if ! command -v arm-none-eabi-gcc >/dev/null 2>&1 && [ -d "/d/QMK_MSYS/opt/qmk/bin" ]; then
    export PATH="/d/QMK_MSYS/usr/bin:/d/QMK_MSYS/opt/qmk/bin:/d/QMK_MSYS/mingw64/bin:$PATH"
fi

echo "== 1/4  检查源码目录"
if [ ! -f "$QMK_HOME/keyboards/nuphy/halo75_v2/ansi/keyboard.json" ]; then
    echo "ERROR: 找不到 $QMK_HOME/keyboards/nuphy/halo75_v2/ansi/keyboard.json"
    exit 1
fi
echo "   OK   $QMK_HOME"

echo "== 2/4  校验子模块"
for f in lib/chibios/os/common/startup/ARMCMx/compilers/GCC/ld/STM32F072xB.ld \
         lib/printf/src/printf/printf.h \
         lib/lufa/LUFA/Drivers/USB/Class/Common/HIDClassCommon.h; do
    if [ -f "$QMK_HOME/$f" ]; then
        echo "   OK   $f"
    else
        echo "   MISS $f   <-- 缺这个，编译会失败"
        MISSING=1
    fi
done
if [ "${MISSING:-0}" = "1" ]; then
    echo "ERROR: 子模块没放齐，请先按清单补齐再编译。"
    exit 1
fi

echo "== 3/4  校验补丁（Caps 白色侧灯条）"
SIDE="$QMK_HOME/keyboards/nuphy/halo75_v2/ansi/side.c"
WHITE_N=$(grep -c "set_left_rgb(0xff, 0xff, 0xff)" "$SIDE" || true)
OLD_N=$(grep -c "set_left_rgb(colour_lib\[4\]" "$SIDE" || true)
if [ "$WHITE_N" -ge 2 ] && [ "$OLD_N" = "0" ]; then
    echo "   OK   补丁已在位（白色 x$WHITE_N，旧颜色 x0）"
elif [ "$WHITE_N" -ge 2 ] && [ "$OLD_N" -gt 0 ]; then
    echo "   WARN side.c 里新旧两种写法并存（白色 x$WHITE_N，旧 x$OLD_N），请检查"
else
    echo "   MISS side.c 补丁不在位（白色 x$WHITE_N，旧 x$OLD_N）"
    echo "        需要 sys_led_show() 两处 set_left_rgb 改成 set_left_rgb(0xff, 0xff, 0xff)"
    exit 1
fi

echo "== 4/4  编译 $KB:$KM"
cd "$QMK_HOME"
rm -rf .build/obj_${KB//[\/]/_}_${KM} 2>/dev/null || true
make "$KB:$KM" -j4

BIN=".build/${KB//[\/]/_}_${KM}.bin"
if [ ! -f "$BIN" ]; then
    BIN=$(find .build -maxdepth 1 -name "*.bin" -type f | head -1)
fi
if [ -z "${BIN:-}" ] || [ ! -f "$BIN" ]; then
    echo "ERROR: 编译结束但没找到 .bin，请看上面的 make 输出"
    exit 1
fi

mkdir -p "$OUT_DIR"
cp "$BIN" "$OUT_DIR/$OUT_NAME"
echo ""
echo "============================================================"
echo " 编译成功"
echo " 产物:   $OUT_DIR/$OUT_NAME"
echo " 大小:   $(stat -c %s "$OUT_DIR/$OUT_NAME") 字节"
echo " SHA1:   $(sha1sum "$OUT_DIR/$OUT_NAME" | cut -d' ' -f1)"
echo "============================================================"
echo " 自检:  python \"$TOOL_DIR/check_firmware.py\" \\"
echo "        \"$OUT_DIR/原厂回滚_v2.1.5.bin\" \\"
echo "        \"$OUT_DIR/$OUT_NAME\""
echo " 刷机:  拨有线 -> 拔线 -> 按住 ESC 插线 -> QMK Toolbox 出现 DFU -> Flash"
echo " 详见:  $FLASH_DIR/04_文档/完整流程.md"
