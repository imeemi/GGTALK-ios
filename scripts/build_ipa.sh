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

echo "==> 1/8 写入服务器配置 ${SERVER_IP}:${SERVER_PORT} (OMCS ${OMCS_PORT})"
/usr/libexec/PlistBuddy -c "Set :'Address of Rapid Engine' ${SERVER_IP}" "${INFO_PLIST}"
/usr/libexec/PlistBuddy -c "Set :'Port of Rapid Engine' ${SERVER_PORT}" "${INFO_PLIST}"
/usr/libexec/PlistBuddy -c "Set :'Port of OMCS' ${OMCS_PORT}" "${INFO_PLIST}"

echo "==> 2/8 校验 Pods 完整性"
if [ ! -d "GGTalkSolution/Pods" ]; then
  echo "错误：Pods 目录缺失。仓库应已包含 Pods；若确实缺失，请执行 pod install。" >&2
  exit 1
fi
if ! diff -q "GGTalkSolution/Podfile.lock" "GGTalkSolution/Pods/Manifest.lock" >/dev/null 2>&1; then
  echo "错误：Podfile.lock 与 Pods/Manifest.lock 不一致，构建会在 Check Pods Manifest.lock 阶段失败。" >&2
  exit 1
fi

echo "==> 3/8 抬高 Pods 部署目标（Xcode 15+ 已移除 libarclite）"
# Xcode 15 起 SDK 不再包含 libarclite，部署目标低于 12.0 的 Pod 会在链接时报
# "SDK does not contain 'libarclite'"。Pods.xcodeproj 内含 8.0/8.3/9.0/10.0 的旧值，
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

echo "==> 4/8 列出可用 scheme（诊断用）"
xcodebuild -workspace "${WORKSPACE}" -list || true

echo "==> 5/8 预构建依赖框架（GGTalk target 未声明显式依赖，需先产出 BUILT_PRODUCTS_DIR 中的框架）"
DERIVED_DATA="build/DerivedData"
rm -rf "${ARCHIVE_PATH}" "${DERIVED_DATA}"
: > build/xcodebuild.log
for dep_scheme in TalkBase TalkCommon GGTalkGUI; do
  echo "    -> ${dep_scheme}"
  xcodebuild build \
    -workspace "${WORKSPACE}" \
    -scheme "${dep_scheme}" \
    -configuration "${CONFIGURATION}" \
    -destination 'generic/platform=iOS' \
    -derivedDataPath "${DERIVED_DATA}" \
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

echo "==> 6/8 编译归档（禁用代码签名）"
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

echo "==> 7/8 伪签名（越狱设备 + AppSync Unified 场景）"
if command -v ldid >/dev/null 2>&1; then
  ldid -S "${APP_PATH}/GGTalk"
  while IFS= read -r fw; do
    name="$(basename "${fw}" .framework)"
    [ -f "${fw}/${name}" ] && ldid -S "${fw}/${name}"
  done < <(find "${APP_PATH}" -name "*.framework" -type d)
  while IFS= read -r dylib; do
    ldid -S "${dylib}"
  done < <(find "${APP_PATH}" -name "*.dylib" -type f)
  echo "    已用 ldid 完成伪签名"
else
  echo "    未安装 ldid，改用 codesign ad-hoc 签名"
  codesign --force --sign - --deep "${APP_PATH}" || true
fi

echo "==> 8/8 打包 IPA"
rm -rf "${EXPORT_DIR}"
mkdir -p "${EXPORT_DIR}/Payload"
cp -R "${APP_PATH}" "${EXPORT_DIR}/Payload/"
( cd "${EXPORT_DIR}" && zip -qry "${IPA_NAME}" Payload )
mkdir -p dist
mv "${EXPORT_DIR}/${IPA_NAME}" "dist/${IPA_NAME}"

echo "==> 完成：dist/${IPA_NAME}"
ls -lh "dist/${IPA_NAME}"
