
#!/bin/sh

# Usage:
# ./simulate-4xx.sh <endpoint> <request_count> [method] [body]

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
COUNT_4XX=0
COUNT_OTHER=0

echo "Starting HTTP 4xx simulation"
echo "Endpoint: $ENDPOINT"
echo "Method: $METHOD"
echo "Requests: $REQUEST_COUNT"
echo "--------------------------------"

i=1

while [ "$i" -le "$REQUEST_COUNT" ]; do

    if [ -n "$BODY" ]; then
        RESPONSE_CODE=$(curl -sS -o /dev/null \
            -w "%{http_code}" \
            -X "$METHOD" \
            -H "Content-Type: application/json" \
            -d "$BODY" \
            "$ENDPOINT")
    else
        RESPONSE_CODE=$(curl -sS -o /dev/null \
            -w "%{http_code}" \
            -X "$METHOD" \
            "$ENDPOINT")
    fi

    CURL_STATUS=$?

    if [ "$CURL_STATUS" -ne 0 ]; then
        echo "Request $i: Connection/transport error"
        COUNT_OTHER=$((COUNT_OTHER + 1))
    else
        echo "Request $i: HTTP $RESPONSE_CODE"

        case "$RESPONSE_CODE" in
            4[0-9][0-9])
                COUNT_4XX=$((COUNT_4XX + 1))
                ;;
            *)
                COUNT_OTHER=$((COUNT_OTHER + 1))
                ;;
        esac
    fi

    TOTAL=$((TOTAL + 1))
    i=$((i + 1))
done

echo "--------------------------------"
echo "Simulation completed"
echo "Total requests: $TOTAL"
echo "HTTP 4xx responses: $COUNT_4XX"
echo "Other responses/errors: $COUNT_OTHER"





# ./simulate-4xx.sh \
#   http://localhost:3001/carts \
#   20 \
#   POST \
#   '{"customerId":'


# ./simulate-4xx.sh \
#   http://localhost:3001/products/nonexistent \
#   15 \
#   GET