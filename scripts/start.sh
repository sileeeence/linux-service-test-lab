#!/usr/bin/env bash

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

APP_FILE="$ROOT_DIR/app/server.py"
PID_FILE="$ROOT_DIR/run/server.pid"
OUT_FILE="$ROOT_DIR/logs/server.out"

PORT=8000

mkdir -p "$ROOT_DIR/run"
mkdir -p "$ROOT_DIR/logs"

echo "=============================="
echo " Linux Service Lab"
echo "=============================="
echo "项目目录：$ROOT_DIR"
echo "服务端口：$PORT"

if [[ -f "$PID_FILE" ]]; then
    pid="$(cat "$PID_FILE")"

    if kill -0 "$pid" 2>/dev/null; then
        echo "[INFO] 服务已经运行"
        echo "PID：$pid"
        exit 0
    fi

    echo "[WARN] PID文件已经失效，正在删除"
    rm -f "$PID_FILE"
fi

if ss -lnt | grep -q ":$PORT "; then
    echo "[ERROR] 端口 $PORT 已被占用"
    exit 1
fi

echo "[INFO] 正在启动服务..."

nohup python3 "$APP_FILE" \
    >> "$OUT_FILE" 2>&1 &

pid=$!

echo "$pid" > "$PID_FILE"

sleep 1

if kill -0 "$pid" 2>/dev/null; then
    echo "[SUCCESS] 服务启动成功"
    echo "PID：$pid"
    echo "地址：http://127.0.0.1:$PORT"
else
    echo "[ERROR] 服务启动失败"
    rm -f "$PID_FILE"
    exit 1
fi
