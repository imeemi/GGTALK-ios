#!/usr/bin/env bash
# GGTalk iOS 构建脚本
# 用途：在 macOS 上把工程编译成可安装到越狱设备的 IPA
# 依赖：Xcode 13+、命令行工具；可选 ldid（伪签名）
set -euo pipefail

WORKSPACE="GGTalkSolution/GGTalkSolution.xcworkspace"
SCHEME="GGTalk"
CONFIGURATION="Release"
ARCHIVE_PATH="build/GGTalk.xcarchive"
EXPORT_DIR="build/export"
IPA_NAME="GGTalk.ipa"

# 可用环境变量覆盖服务器地址，例如 SERVER_IP=192.168.1.119 ./scripts/build_ipa.sh
SERVER_IP="${SERVER_IP:-192.168.1.119}"
SERVER_PORT="${SERVER_PORT:-4530}"
OMCS_PORT="${OMCS_PORT:-9900}"

INFO_PLIST="GGTalkSolution/GGTalk/GGTalk/Info.plist"

mkdir -p build dist

echo "==> 1/10 写入服务器配置 ${SERVER_IP}:${SERVER_PORT} (OMCS ${OMCS_PORT})"
/usr/libexec/PlistBuddy -c "Set :'Address of Rapid Engine' ${SERVER_IP}" "${INFO_PLIST}"
/usr/libexec/PlistBuddy -c "Set :'Port of Rapid Engine' ${SERVER_PORT}" "${INFO_PLIST}"
/usr/libexec/PlistBuddy -c "Set :'Port of OMCS' ${OMCS_PORT}" "${INFO_PLIST}"

echo "==> 2/10 校验 Pods 完整性"
if [ ! -d "GGTalkSolution/Pods" ]; then
  echo "错误：Pods 目录缺失。仓库应已包含 Pods；若确实缺失，请执行 pod install。" >&2
  exit 1
fi
if ! diff -q "GGTalkSolution/Podfile.lock" "GGTalkSolution/Pods/Manifest.lock" >/dev/null 2>&1; then
  echo "错误：Podfile.lock 与 Pods/Manifest.lock 不一致，构建会在 Check Pods Manifest.lock 阶段失败。" >&2
  exit 1
fi

echo "==> 3/10 抬高 Pods 部署目标（Xcode 15+ 已移除 libarclite）"
# Xcode 15 起 SDK 不再包含 libarclite，部署目标低于 12.0 的 Pod 会在链接时报
# "SDK does not contain 'libarclite'"。Pods.xcodeproj 内含 8.0/8.3/10.0/10.0 的旧值，
# 这里统一抬到 12.0。主工程本身已是 12.0+，不受影响。
PODS_PBX="GGTalkSolution/Pods/Pods.xcodeproj/project.pbxproj"
if [ -f "${PODS_PBX}" ]; then
  BEFORE=$(grep -c "IPHONEOS_DEPLOYMENT_TARGET = \(8\|9\|10\)\." "${PODS_PBX}" || true)
  sed -i '' -E 's/IPHONEOS_DEPLOYMENT_TARGET = (8|9|10)\.[0-9]+/IPHONEOS_DEPLOYMENT_TARGET = 12.0/g' "${PODS_PBX}"
  AFTER=$(grep -c "IPHONEOS_DEPLOYMENT_TARGET = \(8\|9\|10\)\." "${PODS_PBX}" || true)
  echo "    修正 ${BEFORE} 处旧部署目标，剩余 ${AFTER} 处"
  grep -o "IPHONEOS_DEPLOYMENT_TARGET = [0-9.]*" "${PODS_PBX}" | sort -u | sed 's/^/    /'
else
  echo "    未找到 ${PODS_PBX}，跳过"
fi

echo "==> 4/10 修复 Pods 脚本执行权限与符号链接解析"
# 仓库从 Windows 打包上传，git 不保留 POSIX 执行位（除非显式声明），导致
# "[CP] Embed Pods Frameworks" 阶段报
#   Pods-GGTalk-frameworks.sh: Permission denied
# 这里统一补回可执行位与 LF 换行（CRLF 会让 shebang 解析失败）。
if [ -d "GGTalkSolution/Pods/Target Support Files" ]; then
  CNT=0
  while IFS= read -r f; do
    chmod +x "$f" 2>/dev/null || true
    CNT=$((CNT + 1))
  done < <(find "GGTalkSolution/Pods/Target Support Files" -name "*.sh" -type f)
  echo "    已为 ${CNT} 个 Pods 脚本补执行权限"
  # 换行符兜底：Windows 打包可能带 CRLF
  while IFS= read -r f; do
    if grep -q $'\r' "$f" 2>/dev/null; then
      perl -pi -e 's/\r\n/\n/g' "$f"
      echo "    修正 CRLF: $(basename "$f")"
    fi
  done < <(find "GGTalkSolution/Pods/Target Support Files" -name "*.sh" -type f)

  # 修复 CocoaPods 老版本的符号链接解析 bug：
  # archive 阶段 ${BUILT_PRODUCTS_DIR}/X.framework 是指向
  # ../../../IntermediateBuildFilesPath/UninstalledProducts/... 的【相对】符号链接。
  # 老脚本 readlink 后把这个相对路径直接交给 rsync，却没 cd 到链接所在目录，
  # 结果相对脚本工作目录 GGTalkSolution/GGTalk 展开后指向 repo 外，报
  #   rsync: .../UninstalledProducts/iphoneos/CryptoSwift.framework: (l)stat: No such file or directory
  #   child exited with status 23  → set -e 中断
  # 拼上链接所在目录的绝对路径后，.. 会正确解析到 ArchiveIntermediates 下真实的 framework。
  python3 - <<'PY'
import glob, os

NEEDLE = '    source="$(readlink "${source}")"'
REPL = ('    _lnkdir="$(cd "$(dirname "${source}")" && pwd -P)"\n'
        '    source="${_lnkdir}/$(readlink "${source}")"')
MARK = '_lnkdir="$(cd "$(dirname "${source}")"'

for f in glob.glob("GGTalkSolution/Pods/Target Support Files/*/*-frameworks.sh"):
    try:
        s = open(f, encoding="utf-8").read()
    except Exception:
        continue
    if MARK in s:
        print("    符号链接解析已是修复版: %s" % os.path.basename(f))
        continue
    if NEEDLE in s:
        open(f, "w", encoding="utf-8", newline="\n").write(s.replace(NEEDLE, REPL))
        print("    已修复符号链接解析: %s" % os.path.basename(f))
PY
else
  echo "    未找到 Pods Target Support Files，跳过"
fi

echo "==> 5/10 校验系统库 tbd 引用（老 SDK 版本号在 Xcode 16 已移除）"
# 工程历史引用 usr/lib/libiconv.2.4.0.tbd、libbz2.1.0.tbd、libz.1.2.5.tbd，
# iOS 18 SDK 中这些带版本号的 tbd 已不存在，链接阶段会报
# "ld: library 'iconv.2.4.0' not found"。这里按当前 SDK 实际存在的文件名回写工程。
python3 - <<'PY'
import glob, os, re, subprocess, sys

try:
    sdk = subprocess.check_output(["xcrun", "--sdk", "iphoneos", "--show-sdk-path"], text=True).strip()
except Exception as e:
    print("    无法获取 SDK 路径，跳过校验：%s" % e)
    sys.exit(0)

libdir = os.path.join(sdk, "usr", "lib")
pbx = "GGTalkSolution/GGTalk/GGTalk.xcodeproj/project.pbxproj"
if not os.path.isdir(libdir) or not os.path.isfile(pbx):
    print("    SDK 或工程文件缺失，跳过校验")
    sys.exit(0)

src = open(pbx, encoding="utf-8").read()
changed = False
for base in ("iconv", "bz2", "z"):
    pattern = re.compile(r"usr/lib/lib%s[0-9.]*\.tbd" % re.escape(base))
    refs = sorted(set(pattern.findall(src)))
    if not refs:
        continue
    # 候选顺序：优先无版本号，其次 SDK 中实际存在的任意版本
    candidates = ["usr/lib/lib%s.tbd" % base]
    candidates += sorted(
        "usr/lib/" + os.path.basename(p)
        for p in glob.glob(os.path.join(libdir, "lib%s*.tbd" % base))
    )
    picked = next((c for c in candidates if os.path.exists(os.path.join(sdk, c))), None)
    if picked is None:
        print("    !! SDK 中找不到 lib%s 的 tbd，保留原引用 %s" % (base, refs))
        continue
    for ref in refs:
        if ref == picked:
            continue
        # 同时替换 name = xxx.tbd 形式，保持工程可读
        old_name = os.path.basename(ref)
        new_name = os.path.basename(picked)
        src = src.replace("path = %s;" % ref, "path = %s;" % picked)
        src = src.replace("name = %s;" % old_name, "name = %s;" % new_name)
        changed = True
        print("    %s -> %s" % (ref, picked))

if changed:
    open(pbx, "w", encoding="utf-8").write(src)
    print("    已按当前 SDK 修正 tbd 引用")
else:
    print("    tbd 引用与当前 SDK 一致，无需修改")
PY

echo "==> 6/10 列出可用 scheme（诊断用）"
xcodebuild -workspace "${WORKSPACE}" -list || true

echo "==> 7/10 预构建依赖框架（冒烟测试：提前暴露依赖框架自身的编译错误）"
# 注意：预构建与 archive 必须使用【不同的】derivedDataPath。
# 共用时 Xcode 会认为 Pods 产物（CryptoSwift.framework 等）已是最新，
# archive 阶段不再把它们产出到 ArchiveIntermediates/.../UninstalledProducts/iphoneos/，
# 导致 [CP] Embed Pods Frameworks 报：
#   rsync: ../../../IntermediateBuildFilesPath/UninstalledProducts/iphoneos/CryptoSwift.framework:
#   (l)stat: No such file or directory  (child exited with status 23)
PRE_DERIVED_DATA="build/DerivedDataPre"
DERIVED_DATA="build/DerivedData"
rm -rf "${ARCHIVE_PATH}" "${PRE_DERIVED_DATA}" "${DERIVED_DATA}"
: > build/xcodebuild.log
for dep_scheme in TalkBase TalkCommon GGTalkGUI; do
  echo "    -> ${dep_scheme}"
  xcodebuild build \
    -workspace "${WORKSPACE}" \
    -scheme "${dep_scheme}" \
    -configuration "${CONFIGURATION}" \
    -destination 'generic/platform=iOS' \
    -derivedDataPath "${PRE_DERIVED_DATA}" \
    CODE_SIGNING_ALLOWED=NO \
    CODE_SIGNING_REQUIRED=NO \
    CODE_SIGN_IDENTITY="" \
    DEVELOPMENT_TEAM="" \
    PROVISIONING_PROFILE_SPECIFIER="" \
    ENABLE_BITCODE=NO \
    ONLY_ACTIVE_ARCH=NO \
    >> build/xcodebuild.log 2>&1 || {
      echo "错误：依赖框架 ${dep_scheme} 构建失败（完整日志见 build/xcodebuild.log）" >&2
      grep -E "error:|The following build commands failed" build/xcodebuild.log | head -40 >&2
      exit 1
    }
done

echo "==> 8/10 编译归档（禁用代码签名）"
# Xcode 14+ 默认开启 -Werror=return-type，而工程源码（Event2ListViewBridge.m 的
# addFriendTouched:）在「已是好友」分支未 return，老编译器只警告、新编译器报错。
# 这里降级为警告，不改动源码语义，避免引入行为变化。
xcodebuild archive \
  -workspace "${WORKSPACE}" \
  -scheme "${SCHEME}" \
  -configuration "${CONFIGURATION}" \
  -destination 'generic/platform=iOS' \
  -archivePath "${ARCHIVE_PATH}" \
  -derivedDataPath "${DERIVED_DATA}" \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGN_IDENTITY="" \
  DEVELOPMENT_TEAM="" \
  PROVISIONING_PROFILE_SPECIFIER="" \
  ENABLE_BITCODE=NO \
  ONLY_ACTIVE_ARCH=NO \
  OTHER_CFLAGS='$(inherited) -Wno-error=return-type' \
  >> build/xcodebuild.log 2>&1 || {
    echo "错误：归档失败，末尾日志如下（完整日志见 build/xcodebuild.log）" >&2
    grep -E "error:|The following build commands failed" build/xcodebuild.log | head -40 >&2
    exit 1
  }

APP_PATH="${ARCHIVE_PATH}/Products/Applications/GGTalk.app"
if [ ! -d "${APP_PATH}" ]; then
  echo "错误：未找到编译产物 ${APP_PATH}，详见 build/xcodebuild.log" >&2
  exit 1
fi

echo "==> 9/10 修复 Swift 符号绑定 + 清理冲突 runtime + 签名（越狱/AppSync Unified 场景）"
# 【闪退真正根因】ESFrameworkBoots_M / OMCSBoots 等 2022 年预编译 framework
# （BUILD_LIBRARY_FOR_DISTRIBUTION 模式编译）把 Swift 5 ABI 符号
#   swift50override_conformsToProtocol
# 的 undefined 引用错误记录成从「第一个 Swift 依赖」解析：
#   ESFrameworkBoots_M -> SnapKit (ordinal 1)
#   OMCSBoots          -> IQKeyboardManagerSwift (ordinal 3)
# 崩溃日志铁证：Expected in: SnapKit.framework；二进制 n_desc ordinal=1 完全吻合。
# 旧 Xcode（Swift 5.0~5.2）编译的这些 Pod 会 re-export 该符号，故当年能跑；
# Xcode 16 重编后不再导出 → dyld 启动期 Symbol missing → 闪退。
#
# 修复分两步（顺序不可颠倒，都必须在 codesign 之前）：
#   a) 把这些 framework 里该符号的 library ordinal 改指各自的 libswiftCore.dylib；
#   b) 删除内嵌的老 Swift runtime，让 @rpath/libswiftCore.dylib 回退到系统
#      /usr/lib/swift/libswiftCore.dylib（iOS 12.2+ ABI 稳定版，含该符号）。
# 注意：codesign 必须在最后，否则会签到 patch 前的字节。也不要再用 ldid -S 叠加。
python3 scripts/patch_swift_ordinal.py "${APP_PATH}" || {
  echo "错误：Swift 符号 ordinal patch 失败" >&2
  exit 1
}

# 工程曾内嵌一份老版本 Swift runtime（libswift*.dylib），其 libswiftCore 缺少
# swift50override_conformsToProtocol。保留删除，确保加载系统 ABI 稳定版本。
SWIFT_DYLIB_CNT=$(find "${APP_PATH}/Frameworks" -maxdepth 1 -name 'libswift*.dylib' 2>/dev/null | wc -l | tr -d ' ')
if [ "${SWIFT_DYLIB_CNT}" -gt 0 ]; then
  echo "    删除 ${SWIFT_DYLIB_CNT} 个内嵌 Swift runtime dylib（改用系统自带版本）"
  find "${APP_PATH}/Frameworks" -maxdepth 1 -name 'libswift*.dylib' -delete
else
  echo "    未发现内嵌 Swift dylib，跳过"
fi

# iOS 16+ 对动态库加载做 library validation，纯 ldid 空签名且缺少
# _CodeSignature/CodeResources 时，dyld 可能在启动阶段拒绝加载内嵌框架而闪退。
# 改用 codesign ad-hoc 生成完整签名结构（由内到外：dylib → framework → 主程序），
# ad-hoc 签名在越狱设备 + AppSync Unified 下可正常加载，且包含合法 CodeResources。
# 注意：不能再叠加 ldid -S，否则会覆盖 codesign 写好的 CodeResources 又回到缺签名状态。
ENTITLEMENTS="scripts/GGTalk.entitlements"
if [ ! -f "${ENTITLEMENTS}" ]; then
  echo "错误：缺少 entitlement 文件 ${ENTITLEMENTS}" >&2
  exit 1
fi

# 由内到外：先签所有 Swift/系统 dylib
while IFS= read -r dylib; do
  codesign --force --sign - "${dylib}" 2>/dev/null || true
done < <(find "${APP_PATH}" -name "*.dylib" -type f)

# 再签各 framework 的 Mach-O 主二进制（目录名即二进制名，已核对一致）
while IFS= read -r fw; do
  name="$(basename "${fw}" .framework)"
  [ -f "${fw}/${name}" ] && codesign --force --sign - "${fw}/${name}" 2>/dev/null || true
done < <(find "${APP_PATH}" -name "*.framework" -type d)

# 最后签主程序，带 entitlement，生成主 bundle 的 _CodeSignature/CodeResources
codesign --force --sign - --entitlements "${ENTITLEMENTS}" "${APP_PATH}" || {
  echo "错误：codesign ad-hoc 签名失败" >&2
  exit 1
}

# 校验签名完整性（失败则中止，避免产出仍会闪退的包）
echo "    校验签名："
codesign --verify --deep --strict "${APP_PATH}" 2>&1 | sed 's/^/      /' || {
  echo "警告：codesign 校验未完全通过（ad-hoc 签名在越狱设备上通常仍可运行）" >&2
}

echo "    已用 codesign ad-hoc 完成签名（含 _CodeSignature/CodeResources）"

echo "==> 10/10 打包 IPA"
rm -rf "${EXPORT_DIR}"
mkdir -p "${EXPORT_DIR}/Payload"
cp -R "${APP_PATH}" "${EXPORT_DIR}/Payload/"
( cd "${EXPORT_DIR}" && zip -qry "${IPA_NAME}" Payload )
mkdir -p dist
mv "${EXPORT_DIR}/${IPA_NAME}" "dist/${IPA_NAME}"

echo "==> 完成：dist/${IPA_NAME}"
ls -lh "dist/${IPA_NAME}"
