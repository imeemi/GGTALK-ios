#!/usr/bin/env python3
"""修复预编译 framework 里 swift50override_conformsToProtocol 的 library ordinal 错绑。

背景（iOS 启动即闪退的根因）：
  ESFrameworkBoots_M / OMCSBoots 等 2022 年预编译 framework 以
  BUILD_LIBRARY_FOR_DISTRIBUTION（library evolution）编译，把 Swift 5 ABI 符号
  swift50override_conformsToProtocol 的 undefined 引用错误记录为从「第一个 Swift 依赖」
  解析（ESFrameworkBoots_M -> SnapKit ordinal 1；OMCSBoots -> IQKeyboardManagerSwift ordinal 3），
  而不是从 libswiftCore 解析。

  旧版 Xcode（Swift 5.0~5.2）编译的这些 Swift Pod 会 re-export 该兼容符号，所以当年能跑。
  Xcode 16 重编的 Pod 不再导出 → dyld 启动期解析失败：
      Symbol not found: __ZN5swift34swift50override_conformsToProtocol...
      Expected in: SnapKit.framework
      terminated at launch (DYLD / Symbol missing)
  → 启动即闪退。

修复：
  把这些 Mach-O 中该 undefined symbol 的 n_desc library ordinal 改写成该二进制
  自身 LC_LOAD_DYLIB 里 libswiftCore.dylib 的 ordinal。系统 iOS 12.2+ 自带 ABI 稳定
  Swift runtime，含此符号，dyld 即可正常绑定。

  注意：不要叠加 ldid -S（会覆盖 codesign 的 CodeResources）。本脚本只改 Mach-O 字节，
  在 codesign 之前执行。签名后 Mach-O 被改会破坏签名，所以顺序必须是 patch -> codesign。

用法：
  python3 patch_swift_ordinal.py <APP_PATH>
  扫描 <APP_PATH>/Frameworks 下所有 framework 主二进制 + <APP_PATH>/<可执行>。
"""
import struct, sys, os

NEEDLE = b'swift50override_conformsToProtocol'
MH_MAGIC_64  = 0xfeedfacf
FAT_MAGIC    = 0xcafebabe
FAT_MAGIC_64 = 0xcafebabf
FAT_CIGAM    = 0xbebafeca
CPU_ARM64    = 0x0100000c
LC_SYMTAB    = 0x2
LC_LOAD_DYLIBS = (0xc, 0x18, 0x1f, 0x1d, 0x20)

def get_slices(data):
    magic = struct.unpack_from('<I', data, 0)[0]
    if magic in (FAT_MAGIC, FAT_MAGIC_64):
        nfat = struct.unpack_from('>I', data, 4)[0]
        out = []
        for i in range(nfat):
            o = 8 + i * 20
            ct = struct.unpack_from('>I', data, o)[0]
            off = struct.unpack_from('>I', data, o + 8)[0]
            size = struct.unpack_from('>I', data, o + 12)[0]
            out.append((ct, off, size))
        return out
    ct = struct.unpack_from('<I', data, 4)[0]
    return [(ct, 0, len(data))]

def patch_file(path):
    with open(path, 'rb') as f:
        data = bytearray(f.read())
    changed = False
    for ct, base, size in get_slices(data):
        if ct != CPU_ARM64:
            continue
        if struct.unpack_from('<I', data, base)[0] != MH_MAGIC_64:
            continue
        ncmds = struct.unpack_from('<I', data, base + 16)[0]
        p = base + 32
        dylibs = []
        symtab = None
        for _ in range(ncmds):
            cmd = struct.unpack_from('<I', data, p)[0]
            sz = struct.unpack_from('<I', data, p + 4)[0]
            if sz < 8 or p + sz > len(data):
                break
            if cmd in LC_LOAD_DYLIBS:
                no = struct.unpack_from('<I', data, p + 8)[0]
                if no < sz:
                    dylibs.append(bytes(data[p + no:p + sz]).split(b'\x00')[0].decode('utf8', 'replace'))
            elif cmd == LC_SYMTAB:
                symtab = struct.unpack_from('<IIII', data, p + 8)
            p += sz

        swift_ord = next((i for i, d in enumerate(dylibs, 1) if 'libswiftCore' in d), None)
        if swift_ord is None or symtab is None:
            continue
        symoff, nsyms, stroff, strsize = symtab
        if symoff + nsyms * 16 > len(data):
            continue
        for i in range(nsyms):
            e = symoff + i * 16
            nx = struct.unpack_from('<I', data, e)[0]
            pos = stroff + nx
            if pos < stroff or pos >= min(len(data), stroff + strsize + 1):
                continue
            end = data.find(b'\x00', pos, min(len(data), stroff + strsize))
            if end < 0:
                continue
            name = bytes(data[pos:end])
            if NEEDLE not in name:
                continue
            ntype = data[e + 4]
            if (ntype & 0x0e) != 0:      # 仅 undefined 符号
                continue
            ndesc = struct.unpack_from('<H', data, e + 6)[0]
            ordinal = (ndesc >> 8) & 0xff
            if ordinal == swift_ord:
                continue
            old_tgt = dylibs[ordinal - 1] if 1 <= ordinal <= len(dylibs) else '(ord=%d)' % ordinal
            print('    %s' % os.path.basename(path))
            print('      ordinal %d (%s) -> %d (%s)' % (
                ordinal, old_tgt, swift_ord, dylibs[swift_ord - 1]))
            struct.pack_into('<H', data, e + 6, (ndesc & 0x00ff) | (swift_ord << 8))
            changed = True

    if changed:
        with open(path, 'wb') as f:
            f.write(data)
    return changed

def main():
    if len(sys.argv) < 2:
        print('用法: python3 patch_swift_ordinal.py <APP_PATH>')
        sys.exit(2)
    app = sys.argv[1]
    targets = []
    fw_dir = os.path.join(app, 'Frameworks')
    if os.path.isdir(fw_dir):
        for name in os.listdir(fw_dir):
            fw = os.path.join(fw_dir, name)
            if not name.endswith('.framework') or not os.path.isdir(fw):
                continue
            binary = os.path.join(fw, name[:-len('.framework')])
            if os.path.isfile(binary):
                targets.append(binary)
    # 主可执行文件也扫一遍（通常不含该符号，兜底）
    executable = os.environ.get('APP_EXECUTABLE', 'GGTalk')
    main_bin = os.path.join(app, executable)
    if os.path.isfile(main_bin):
        targets.append(main_bin)

    print('  swift50override_conformsToProtocol 符号 ordinal 修复：扫描 %d 个二进制' % len(targets))
    cnt = 0
    for t in targets:
        try:
            if patch_file(t):
                cnt += 1
        except Exception as ex:
            print('    ! 跳过 %s: %s' % (os.path.basename(t), ex))
    if cnt == 0:
        print('    未发现错绑符号（可能已修复或源码未受影响）')
    else:
        print('    已修复 %d 个二进制' % cnt)

if __name__ == '__main__':
    main()
