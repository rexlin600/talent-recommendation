#!/usr/bin/env bash
set -euo pipefail

usage() {
    printf '%s\n' '用法：./start-local.sh [web|rpc|task]' \
        '无参数时交互选择，也可用 1、2、3 选择。Web 和 RPC 默认开启热重载。'
}

normalize_worker() {
    case "$1" in
        1|web) printf '%s\n' web ;;
        2|rpc) printf '%s\n' rpc ;;
        3|task) printf '%s\n' task ;;
        *) return 1 ;;
    esac
}

choose_worker() {
    local choice worker
    printf '%s\n' '选择要启动的后端进程' '  [1] Web' '  [2] RPC' '  [3] Task' >&2
    while true; do
        printf '请输入 1/2/3 或 web/rpc/task：' >&2
        if ! read -r choice; then
            printf '\n未选择后端进程。\n' >&2
            return 1
        fi
        if worker="$(normalize_worker "$choice")"; then
            printf '%s\n' "$worker"
            return
        fi
        printf '%s\n' '输入无效，请重试。' >&2
    done
}

case "$#" in
    0) worker="$(choose_worker)" ;;
    1)
        case "$1" in
            -h|--help) usage; exit 0 ;;
        esac
        if ! worker="$(normalize_worker "$1")"; then
            usage >&2
            exit 2
        fi
        ;;
    *) usage >&2; exit 2 ;;
esac

if ! command -v uv >/dev/null 2>&1; then
    printf '%s\n' '未找到 uv，请先安装 uv。' >&2
    exit 1
fi

cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
args=("$worker")
if [[ "$worker" == web || "$worker" == rpc ]]; then
    args+=(--reload)
fi
exec uv run --locked python -m app.entrypoints "${args[@]}"
