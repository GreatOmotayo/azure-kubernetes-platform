
#!/bin/bash

set -euo pipefail

# Service endpoints
PRODUCT_URL="${PRODUCT_URL:-http://localhost:3000}"
CART_URL="${CART_URL:-http://localhost:3001}"
CHECKOUT_URL="${CHECKOUT_URL:-http://localhost:3004}"

CUSTOMER_ID="${CUSTOMER_ID:-customer-001}"
PAYMENT_METHOD="${PAYMENT_METHOD:-credit_card}"

TMP_PRODUCTS=$(mktemp)
trap 'rm -f "$TMP_PRODUCTS"' EXIT

# Make an HTTP request and capture response body + status code.
request() {
    local method="$1"
    local url="$2"
    local body="${3:-}"

    if [[ -n "$body" ]]; then
        curl -sS -w '\n%{http_code}' \
            -X "$method" "$url" \
            -H "Content-Type: application/json" \
            -d "$body"
    else
        curl -sS -w '\n%{http_code}' \
            -X "$method" "$url" \
            -H "Content-Type: application/json"
    fi
}

# Separate response body and HTTP status.
parse_response() {
    local response="$1"
    HTTP_STATUS="${response##*$'\n'}"
    RESPONSE_BODY="${response%$'\n'*}"
}

echo "======================================"
echo "       ECOMMERCE CHECKOUT TEST"
echo "======================================"

# STEP 1: Retrieve available products.
echo ""
echo "[1/4] Fetching available products..."

response=$(request GET "$PRODUCT_URL/products")
parse_response "$response"

if [[ "$HTTP_STATUS" != "200" ]]; then
    echo "Failed to retrieve products. HTTP $HTTP_STATUS"
    echo "$RESPONSE_BODY"
    exit 1
fi

# Support either a direct array or common wrapped API responses.
printf '%s' "$RESPONSE_BODY" | jq -e '
    if type == "array" then .
    elif (.data | type) == "array" then .data
    elif (.data.products | type) == "array" then .data.products
    elif (.products | type) == "array" then .products
    else error("Could not find products array in API response")
    end
    | map(select(
        .id != null and
        ((.inStock // .in_stock // true) == true)
    ))
    | unique_by(.id)
' > "$TMP_PRODUCTS"

mapfile -t PRODUCT_IDS < <(jq -r '.[].id' "$TMP_PRODUCTS")

TOTAL_PRODUCTS=${#PRODUCT_IDS[@]}

if (( TOTAL_PRODUCTS < 5 )); then
    echo "Only $TOTAL_PRODUCTS available products found."
    echo "At least 5 products are required."
    exit 1
fi

echo "Available products: $TOTAL_PRODUCTS"

# STEP 2: Randomly select 5–8 unique products.
echo ""
echo "[2/4] Selecting products..."

# Randomly choose between 5 and 8, without exceeding availability.
PRODUCT_COUNT=$(( RANDOM % 4 + 5 ))

if (( PRODUCT_COUNT > TOTAL_PRODUCTS )); then
    PRODUCT_COUNT=$TOTAL_PRODUCTS
fi

# Shuffle product IDs using Fisher-Yates.
for ((i=TOTAL_PRODUCTS-1; i>0; i--)); do
    j=$(( RANDOM % (i + 1) ))
    temp="${PRODUCT_IDS[i]}"
    PRODUCT_IDS[i]="${PRODUCT_IDS[j]}"
    PRODUCT_IDS[j]="$temp"
done

echo "Selected $PRODUCT_COUNT products."

# STEP 3: Create a cart.
echo ""
echo "[3/4] Creating cart..."

cart_body=$(jq -n --arg customerId "$CUSTOMER_ID" \
    '{customerId: $customerId}')

response=$(request POST "$CART_URL/carts" "$cart_body")
parse_response "$response"

if [[ "$HTTP_STATUS" != "201" && "$HTTP_STATUS" != "200" ]]; then
    echo "Cart creation failed. HTTP $HTTP_STATUS"
    echo "$RESPONSE_BODY"
    exit 1
fi

CART_ID=$(echo "$RESPONSE_BODY" | jq -r '.data.id // .id // .cart.id // empty')

if [[ -z "$CART_ID" ]]; then
    echo "Could not extract cart ID from response."
    echo "$RESPONSE_BODY"
    exit 1
fi

echo "Cart created: $CART_ID"

# Add selected products to the cart.
echo ""
echo "Adding products to cart..."

for ((i=0; i<PRODUCT_COUNT; i++)); do
    PRODUCT_ID="${PRODUCT_IDS[i]}"
    QUANTITY=$(( RANDOM % 3 + 1 ))

    item_body=$(jq -n \
        --arg productId "$PRODUCT_ID" \
        --argjson quantity "$QUANTITY" \
        '{productId: $productId, quantity: $quantity}')

    response=$(request POST "$CART_URL/carts/$CART_ID/items" "$item_body")
    parse_response "$response"

    if [[ "$HTTP_STATUS" != "200" && "$HTTP_STATUS" != "201" ]]; then
        echo "Failed to add $PRODUCT_ID. HTTP $HTTP_STATUS"
        echo "$RESPONSE_BODY"
        exit 1
    fi

    echo "Added $PRODUCT_ID (quantity: $QUANTITY)"
done

# STEP 4: Submit checkout.
echo ""
echo "[4/4] Submitting checkout..."

checkout_body=$(jq -n \
    --arg cartId "$CART_ID" \
    --arg paymentMethod "$PAYMENT_METHOD" \
    '{
        cartId: $cartId,
        paymentMethod: $paymentMethod
    }')

response=$(request POST "$CHECKOUT_URL/checkout" "$checkout_body")
parse_response "$response"

if [[ "$HTTP_STATUS" != "201" ]]; then
    echo "Checkout failed. HTTP $HTTP_STATUS"
    echo "$RESPONSE_BODY"
    exit 1
fi

echo ""
echo "======================================"
echo "       CHECKOUT COMPLETED"
echo "======================================"

echo "Customer: $CUSTOMER_ID"
echo "Cart: $CART_ID"
echo "Products added: $PRODUCT_COUNT"
echo ""
echo "Checkout response:"
echo "$RESPONSE_BODY" | jq .


#CUSTOMER_ID=customer-002 ./simulate-checkout.sh