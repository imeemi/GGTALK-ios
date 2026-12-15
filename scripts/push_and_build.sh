#!/usr/bin/env bash
# 一键推送并触发 GitHub Actions 构建
# 用法：
#   ./scripts/push_and_build.sh                      # 交互式，首次会让你输入仓库地址
#   ./scripts/push_and_build.sh <仓库HTTPS地址>       # 直接指定
#   ./scripts/push_and_build.sh <地址> --watch        # 推送后等待构建完成（需 gh CLI）
set -euo pipefail

cd "$(dirname "$0")/.."
REPO_ROOT="$(pwd)"

WORKFLOW_FILE=".github/workflows/build-ios.yml"
BRANCH="main"
REMOTE="origin"

REMOTE_URL="${1:-}"
WATCH="${2:-}"

echo "=================================================="
echo " GGTalk iOS - 推送并触发构建"
echo "=================================================="
echo "仓库目录: ${REPO_ROOT}"
echo

# ---------- 1. 前置检查 ----------
echo "==> 1/6 前置检查"
if [ ! -d ".git" ]; then
  echo "错误：当前目录不是 git 仓库（${REPO_ROOT}）" >&2
  exit 1
fi
if [ ! -f "${WORKFLOW_FILE}" ]; then
  echo "错误：缺少 ${WORKFLOW_FILE}" >&2
  exit 1
fi
if ! git rev-parse --verify HEAD >/dev/null 2>&1; then
  echo "错误：仓库还没有任何提交" >&2
  exit 1
fi
echo "    git 仓库 OK，工作流文件 OK"

# ---------- 2. 处理未提交的改动 ----------
echo
echo "==> 2/6 检查工作区改动"
if [ -n "$(git status --porcelain)" ]; then
  echo "    发现未提交的改动："
  git status --short | sed 's/^/      /'
  printf "    是否提交这些改动？[Y/n] "
  read -r ans
  ans="${ans:-Y}"
  if [[ "${ans}" =~ ^[Yy]$ ]]; then
    printf "    提交信息（直接回车用默认）: "
    read -r msg
    msg="${msg:-chore: 更新工程文件}"
    git add -A
    git commit -q -m "${msg}"
    echo "    已提交: $(git log --oneline -1)"
  else
    echo "    跳过提交，仅推送已有提交"
  fi
else
  echo "    工作区干净"
fi

# ---------- 3. 分支名对齐到 main ----------
echo
echo "==> 3/6 对齐分支到 ${BRANCH}"
CURRENT_BRANCH="$(git branch --show-current)"
if [ "${CURRENT_BRANCH}" != "${BRANCH}" ]; then
  echo "    当前分支 ${CURRENT_BRANCH} -> 重命名为 ${BRANCH}"
  git branch -M "${BRANCH}"
else
  echo "    已在 ${BRANCH} 分支"
fi

# ---------- 4. 配置 remote ----------
echo
echo "==> 4/6 配置远程仓库"
EXISTING_URL="$(git remote get-url "${REMOTE}" 2>/dev/null || true)"

if [ -z "${REMOTE_URL}" ]; then
  if [ -n "${EXISTING_URL}" ]; then
    echo "    已配置 ${REMOTE}: ${EXISTING_URL}"
  else
    echo "    尚未配置远程仓库。"
    printf "    请输入 GitHub 仓库 HTTPS 地址\n    （形如 https://github.com/用户名/仓库名.git）: "
    read -r REMOTE_URL
  fi
fi

if [ -n "${REMOTE_URL}" ]; then
  # 规范化：允许只输入 用户名/仓库名
  if [[ "${REMOTE_URL}" =~ ^[^/]+/[^/]+$ ]]; then
    REMOTE_URL="https://github.com/${REMOTE_URL}.git"
  fi
  if [ -n "${EXISTING_URL}" ]; then
    git remote set-url "${REMOTE}" "${REMOTE_URL}"
    echo "    已更新 ${REMOTE} -> ${REMOTE_URL}"
  else
    git remote add "${REMOTE}" "${REMOTE_URL}"
    echo "    已添加 ${REMOTE} -> ${REMOTE_URL}"
  fi
fi

FINAL_URL="$(git remote get-url "${REMOTE}" 2>/dev/null || true)"
if [ -z "${FINAL_URL}" ]; then
  echo "错误：未配置远程仓库，无法推送" >&2
  exit 1
fi

# 提取 owner/repo，用于生成 Actions 链接
REPO_SLUG="$(echo "${FINAL_URL}" | sed -E 's#^https?://github\.com/##; s#^git@github\.com:##; s#\.git$##')"

# ---------- 5. 推送 ----------
echo
echo "==> 5/6 推送到 ${REMOTE}/${BRANCH}"
echo "    目标: ${FINAL_URL}"
echo
echo "    提示：首次推送会要求登录 GitHub。"
echo "          用户名填 GitHub 用户名，密码填 Personal Access Token（不是账号密码）。"
echo "          Token 创建入口: https://github.com/settings/tokens"
echo "          勾选 repo 权限即可。"
echo
if git push -u "${REMOTE}" "${BRANCH}"; then
  echo
  echo "    推送成功"
else
  echo
  echo "错误：推送失败。常见原因：" >&2
  echo "  1) 仓库尚未创建 —— 先到 https://github.com/new 建一个公开仓库" >&2
  echo "  2) 认证失败 —— 密码位置要填 Personal Access Token，不是账号密码" >&2
  echo "  3) 仓库非空（已有 README）—— 先执行:" >&2
  echo "       git pull ${REMOTE} ${BRANCH} --allow-unrelated-histories" >&2
  echo "     再重跑本脚本" >&2
  exit 1
fi

# ---------- 6. 触发与查看 ----------
echo
echo "==> 6/6 触发构建"
ACTIONS_URL="https://github.com/${REPO_SLUG}/actions/workflows/build-ios.yml"

if command -v gh >/dev/null 2>&1; then
  echo "    检测到 gh CLI，尝试直接触发..."
  if gh auth status >/dev/null 2>&1; then
    if gh workflow run build-ios.yml --ref "${BRANCH}" 2>/dev/null; then
      echo "    已手动触发 workflow_dispatch"
      if [ "${WATCH}" = "--watch" ]; then
        echo "    等待构建完成（Ctrl+C 可中断，不影响构建）..."
        sleep 5
        gh run watch || true
      fi
    else
      echo "    手动触发失败，但 push 事件本身已触发构建（见下方链接）"
    fi
  else
    echo "    gh 未登录，跳过手动触发。push 事件已自动触发构建。"
  fi
else
  echo "    未安装 gh CLI —— 无需担心，push 到 ${BRANCH} 分支已自动触发构建。"
  echo "    （工作流配置了 on: push → branches: [main]）"
fi

echo
echo "=================================================="
echo " 完成"
echo "=================================================="
echo
echo "查看构建进度："
echo "  ${ACTIONS_URL}"
echo
echo "构建完成后在该页面底部下载产物 GGTalk-IPA（保留 30 天）。"
echo
echo "若构建失败，下载 build-logs 产物，把报错内容发给我来修。"
echo
echo "提醒：仓库必须是公开（Public）才能免费使用 macOS runner。"
echo
