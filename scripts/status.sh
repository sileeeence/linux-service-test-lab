#!/usr/bin/env bash

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

PID_FILE="$ROOT_DIR/run/server.pid"

PORT=8000
BASE_URL="http://127.0.0.1:$PORT"

echo "=============================="
echo " Linux Service Status"
echo "=============================="

# 1. 检查PID文件
if [[ ! -f "$PID_FILE" ]]; then
    echo "状态：STOPPED"
    echo "原因：没有找到PID文件"
    exit 1
fi

# 2. 读取PID
pid="$(cat "$PID_FILE")"

echo "PID：$pid"
echo "端口：$PORT"
echo "地址：$BASE_URL"

# 3. 检查进程
if kill -0 "$pid" 2>/dev/null; then
    echo "进程状态：RUNNING"
else
    echo "进程状态：STOPPED"
    echo "原因：PID=$pid 对应进程不存在"
    exit 1
fi

echo
echo "---------- 进程信息 ----------"

ps -p "$pid" -o pid,ppid,user,%cpu,%mem,etime,cmd

echo
echo "---------- 端口信息 ----------"

if ss -lntp 2>/dev/null | grep -q ":$PORT"; then
    echo "端口状态：LISTENING"
    ss -lntp 2>/dev/null | grep ":$PORT"
else
    echo "端口状态：NOT LISTENING"
fi

echo
echo "---------- 健康检查 ----------"

http_code="$(
    curl \
        -s \
        --max-time 2 \
        -o /dev/null \
        -w '%{http_code}' \
        "$BASE_URL/health"
)"

if [[ "$http_code" == "200" ]]; then
    echo "服务状态：HEALTHY"
    echo "HTTP状态码：$http_code"
    exit 0
else
    echo "服务状态：UNHEALTHY"
    echo "HTTP状态码：$http_code"
    exit 2
fi
