#!/usr/bin/env bash

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

REPORT_DIR="$ROOT_DIR/reports"
BASE_URL="http://127.0.0.1:8000"

mkdir -p "$REPORT_DIR"

TIMESTAMP="$(date '+%Y%m%d_%H%M%S')"

REPORT_FILE="$REPORT_DIR/test_report_$TIMESTAMP.txt"

TOTAL=0
PASS=0
FAIL=0

echo "========================================" | tee "$REPORT_FILE"
echo " Linux Service API Test" | tee -a "$REPORT_FILE"
echo "========================================" | tee -a "$REPORT_FILE"

echo "测试时间：$(date '+%Y-%m-%d %H:%M:%S')" | tee -a "$REPORT_FILE"
echo "测试地址：$BASE_URL" | tee -a "$REPORT_FILE"
echo | tee -a "$REPORT_FILE"


run_test() {

    NAME="$1"
    PATH_URL="$2"
    EXPECTED_CODE="$3"
    EXPECTED_TEXT="$4"

    TOTAL=$((TOTAL + 1))

    TMP_FILE="$(mktemp)"

    ACTUAL_CODE=$(
        curl \
            -s \
            --max-time 5 \
            -o "$TMP_FILE" \
            -w "%{http_code}" \
            "$BASE_URL$PATH_URL"
    )

    RESPONSE_BODY="$(cat "$TMP_FILE")"

    rm -f "$TMP_FILE"

    echo "----------------------------------------" | tee -a "$REPORT_FILE"
    echo "测试用例：$NAME" | tee -a "$REPORT_FILE"
    echo "请求地址：$BASE_URL$PATH_URL" | tee -a "$REPORT_FILE"

    echo "预期状态码：$EXPECTED_CODE" | tee -a "$REPORT_FILE"
    echo "实际状态码：$ACTUAL_CODE" | tee -a "$REPORT_FILE"

    echo "响应内容：$RESPONSE_BODY" | tee -a "$REPORT_FILE"

    if [[ "$ACTUAL_CODE" == "$EXPECTED_CODE" ]] &&
       [[ "$RESPONSE_BODY" == *"$EXPECTED_TEXT"* ]]; then

        echo "[PASS] $NAME" | tee -a "$REPORT_FILE"

        PASS=$((PASS + 1))

    else

        echo "[FAIL] $NAME" | tee -a "$REPORT_FILE"

        FAIL=$((FAIL + 1))

    fi
}


run_test \
"健康检查接口" \
"/health" \
"201" \
'"status": "ok"'


run_test \
"Hello参数接口" \
"/hello?name=lily" \
"200" \
'Hello, lily!'


run_test \
"不存在接口" \
"/not-found" \
"404" \
'"error": "not found"'


run_test \
"模拟服务异常" \
"/error" \
"500" \
'"error": "simulated server error"'


echo | tee -a "$REPORT_FILE"

echo "========================================" | tee -a "$REPORT_FILE"
echo " 测试结果统计" | tee -a "$REPORT_FILE"
echo "========================================" | tee -a "$REPORT_FILE"

echo "测试总数：$TOTAL" | tee -a "$REPORT_FILE"
echo "通过数量：$PASS" | tee -a "$REPORT_FILE"
echo "失败数量：$FAIL" | tee -a "$REPORT_FILE"

PASS_RATE=$((PASS * 100 / TOTAL))

echo "通过率：$PASS_RATE%" | tee -a "$REPORT_FILE"

echo "测试报告：$REPORT_FILE" | tee -a "$REPORT_FILE"


if [[ "$FAIL" -eq 0 ]]; then

    echo
    echo "[SUCCESS] 所有测试通过"

    exit 0

else

    echo
    echo "[FAILED] 存在测试失败"

    exit 1

fi

