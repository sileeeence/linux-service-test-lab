#!/usr/bin/env bash

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PID_FILE="$ROOT_DIR/run/server.pid"

echo "=============================="
echo " Linux Service Stop"
echo "=============================="

if [[ ! -f "$PID_FILE" ]]; then
    echo "[INFO] 服务未运行"
    echo "原因：没有找到 PID 文件"
    exit 0
fi

pid="$(cat "$PID_FILE")"

echo "PID：$pid"

if ! kill -0 "$pid" 2>/dev/null; then
    echo "[WARN] PID=$pid 对应的进程不存在"
    echo "[INFO] 正在清理失效 PID 文件"

    rm -f "$PID_FILE"
    exit 0
fi

echo "[INFO] 正在停止服务..."

kill "$pid"

for i in {1..10}; do
    if ! kill -0 "$pid" 2>/dev/null; then
        rm -f "$PID_FILE"
        echo "[SUCCESS] 服务已经正常停止"
        exit 0
    fi

    sleep 0.5
done

echo "[WARN] 服务未正常退出，正在强制停止..."

kill -9 "$pid" 2>/dev/null || true
rm -f "$PID_FILE"

echo "[SUCCESS] 服务已经被强制停止"


