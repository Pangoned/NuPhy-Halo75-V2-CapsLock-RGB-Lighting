#!/usr/bin/env python3
"""
刷机前后的固件格式自检。

用法（任意 Python 3 环境，不需要 QMK）：
    python check_firmware.py original_v2.1.5_rollback.bin
    python check_firmware.py original_v2.1.5_rollback.bin halo75v2_caps_ambient_off.bin

检查项：
  - 大小 / SHA1
  - Cortex-M 向量表：栈指针是否落在 STM32F072 的 SRAM (0x20000000~0x20008000)
  - 复位向量是否落在 flash (0x08000000~0x08020000) 且 Thumb 位为 1
  - 后续中断向量是否都在 flash 区间
  - 熵（判断是否是真代码，而不是空片 / 压缩包 / 加密数据）

判断标准只针对 Halo75 V2 主固件（STM32F072 + stm32-dfu）。
它不验证固件功能，只验证「这份 .bin 长得像不像能刷的应用镜像」。
"""
import hashlib
import math
import struct
import sys
from collections import Counter

FLASH_LO, FLASH_HI = 0x08000000, 0x08020000   # STM32F072: 128 KB flash
SRAM_LO, SRAM_HI = 0x20000000, 0x20008000     # 32 KB SRAM
ORIGINAL_SHA1 = "ae4e30576b6f669400a660b64613e7c3f73fbf6a"


def inspect(path):
    with open(path, "rb") as f:
        d = f.read()
    print("=" * 68)
    print("文件:", path)
    print("  大小     : %d 字节 (0x%X)" % (len(d), len(d)))
    sha1 = hashlib.sha1(d).hexdigest()
    print("  SHA1     : %s" % sha1)
    if sha1 == ORIGINAL_SHA1:
        print("             -> 与 NuPhy 官网 v2.1.5 标注值一致（原厂固件）")
    if len(d) < 64:
        print("  [!] 文件太短，不像固件")
        return None

    vec = struct.unpack("<16I", d[:64])
    sp, reset = vec[0], vec[1]
    in_flash = [x for x in vec[2:] if FLASH_LO <= x < FLASH_HI]
    print("  栈指针   : 0x%08X  %s" % (sp, "OK" if SRAM_LO <= sp < SRAM_HI else "[!] 不在 SRAM"))
    print("  复位向量 : 0x%08X  %s" % (
        reset, "OK" if (FLASH_LO <= (reset & ~1) < FLASH_HI and reset & 1) else "[!] 异常"))
    print("  中断向量 : %d / %d 落在 flash 区间" % (len(in_flash), len(vec) - 2))

    c = Counter(d)
    ent = -sum(n / len(d) * math.log2(n / len(d)) for n in c.values())
    print("  熵       : %.3f  (原厂 6.843；低于 5 可能是空片或压缩数据)" % ent)
    print("  0xFF占比 : %.2f%%" % (d.count(0xFF) / len(d) * 100))

    ok = (SRAM_LO <= sp < SRAM_HI
          and FLASH_LO <= (reset & ~1) < FLASH_HI and (reset & 1)
          and len(in_flash) >= 10
          and 5.5 < ent < 7.9)
    print("  结论     : %s" % ("看起来是可刷的 STM32F072 应用镜像" if ok else "[!] 格式存疑，先别刷"))
    return {"size": len(d), "sha1": sha1, "sp": sp, "reset": reset, "ok": ok}


def main():
    files = sys.argv[1:]
    if not files:
        print(__doc__)
        return 1
    results = [inspect(p) for p in files]
    if len(files) == 2 and all(results):
        a, b = results
        print("=" * 68)
        print("两文件对比：")
        print("  大小差异   : %+d 字节" % (b["size"] - a["size"]))
        print("  内容相同   : %s" % ("是（完全同一份）" if a["sha1"] == b["sha1"] else "否（符合预期，改过代码就该不同）"))
        if a["sha1"] == b["sha1"]:
            print("  [!] 若这是编译产物，说明 make 用了缓存，试试 make clean 再编译")
    print("=" * 68)
    return 0


if __name__ == "__main__":
    sys.exit(main())
