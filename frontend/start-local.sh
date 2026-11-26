#!/usr/bin/env bash
set -euo pipefail

case "${1:-}" in
    -h|--help)
        printf '%s\n' '用法：./start-local.sh [Vite 参数]' '例如：./start-local.sh --port 5174'
        exit 0
        ;;
esac

if ! command -v pnpm >/dev/null 2>&1; then
    printf '%s\n' '未找到 pnpm，请先安装项目要求的 pnpm 版本。' >&2
    exit 1
fi

cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
pnpm install --frozen-lockfile
exec pnpm run dev "$@"
