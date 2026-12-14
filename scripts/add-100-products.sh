
#!/bin/sh

# Add 100 products to the Product Service
# Usage: ./add-100-products.sh [endpoint]

ENDPOINT="${1:-http://localhost:3000/products}"

TOTAL=100
SUCCESS=0
FAILED=0

# Unique ID prefix so repeated script executions don't reuse IDs
RUN_ID=$(date +%s)

echo "Starting product creation"
echo "Endpoint: $ENDPOINT"
echo "Products to create: $TOTAL"
echo "--------------------------------"

i=1

while [ "$i" -le "$TOTAL" ]; do

    PRODUCT_ID=$(printf "prod-load-%s-%03d" "$RUN_ID" "$i")
    PRODUCT_NAME="Load Test Product $i"
    DESCRIPTION="Ecommerce test product number $i"
    PRICE=$(printf "%d.99" "$((10 + i))")

    RESPONSE_CODE=$(curl -sS -o /dev/null \
        -w "%{http_code}" \
        --connect-timeout 5 \
        --max-time 30 \
        -X POST "$ENDPOINT" \
        -H "Content-Type: application/json" \
        -d "{
            \"id\": \"$PRODUCT_ID\",
            \"name\": \"$PRODUCT_NAME\",
            \"description\": \"$DESCRIPTION\",
            \"price\": $PRICE,
            \"currency\": \"CAD\",
            \"inStock\": true
        }")

    CURL_STATUS=$?

    if [ "$CURL_STATUS" -ne 0 ]; then
        echo "[$i/$TOTAL] $PRODUCT_ID - Connection error"
        FAILED=$((FAILED + 1))
    else
        case "$RESPONSE_CODE" in
            2[0-9][0-9])
                echo "[$i/$TOTAL] $PRODUCT_ID - HTTP $RESPONSE_CODE - Created"
                SUCCESS=$((SUCCESS + 1))
                ;;
            *)
                echo "[$i/$TOTAL] $PRODUCT_ID - HTTP $RESPONSE_CODE - Failed"
                FAILED=$((FAILED + 1))
                ;;
        esac
    fi

    i=$((i + 1))
done

echo "--------------------------------"
echo "Product creation completed"
echo "Total attempted: $TOTAL"
echo "Successfully created: $SUCCESS"
echo "Failed: $FAILED"
