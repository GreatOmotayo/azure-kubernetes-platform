
#!/bin/sh

# Usage:
# ./simulate-latency.sh <endpoint> <request_count> [method] [body]

ENDPOINT="$1"
REQUEST_COUNT="$2"
METHOD="${3:-GET}"
BODY="${4:-}"

if [ -z "$ENDPOINT" ] || [ -z "$REQUEST_COUNT" ]; then
    echo "Usage: $0 <endpoint> <request_count> [method] [body]"
    exit 1
fi

case "$REQUEST_COUNT" in
    ''|*[!0-9]*|0)
        echo "Error: request_count must be a positive integer."
        exit 1
        ;;
esac

TOTAL=0
SUCCESS=0
FAILED=0
TOTAL_TIME=0

echo "Starting latency simulation"
echo "Endpoint: $ENDPOINT"
echo "Method: $METHOD"
echo "Requests: $REQUEST_COUNT"
echo "--------------------------------"

i=1

while [ "$i" -le "$REQUEST_COUNT" ]; do

    if [ -n "$BODY" ]; then
        RESULT=$(curl -sS -o /dev/null \
            -w "%{http_code} %{time_total}" \
            -X "$METHOD" \
            -H "Content-Type: application/json" \
            -d "$BODY" \
            "$ENDPOINT")
    else
        RESULT=$(curl -sS -o /dev/null \
            -w "%{http_code} %{time_total}" \
            -X "$METHOD" \
            "$ENDPOINT")
    fi

    CURL_STATUS=$?

    if [ "$CURL_STATUS" -ne 0 ]; then
        echo "Request $i: Connection/transport error"
        FAILED=$((FAILED + 1))
    else
        STATUS=$(echo "$RESULT" | awk '{print $1}')
        DURATION=$(echo "$RESULT" | awk '{print $2}')

        echo "Request $i: HTTP $STATUS | Duration: ${DURATION}s"

        case "$STATUS" in
            2[0-9][0-9])
                SUCCESS=$((SUCCESS + 1))
                ;;
            *)
                FAILED=$((FAILED + 1))
                ;;
        esac
    fi

    TOTAL=$((TOTAL + 1))
    i=$((i + 1))
done

echo "--------------------------------"
echo "Latency simulation completed"
echo "Total requests: $TOTAL"
echo "Successful responses: $SUCCESS"
echo "Failed responses: $FAILED"


# ./scripts/simulate-latency.sh http://4.249.215.161.nip.io/products/simulate/latency 10 GET