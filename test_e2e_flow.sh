#!/bin/bash

# Configuration
API_URL="http://localhost:8081"
PHONE="08123456789"
PIN="123456"

echo "========================================"
echo "Starting End-to-End System Verification"
echo "========================================"

# 1. Login
echo -e "\n[1] Logging in..."
LOGIN_RESP=$(curl -s -X POST "$API_URL/v1/merchant/login" \
  -H "Content-Type: application/json" \
  -d "{\"phone\":\"$PHONE\", \"pin\":\"$PIN\"}")

TOKEN=$(echo $LOGIN_RESP | jq -r .data.access_token)

if [ "$TOKEN" == "null" ] || [ -z "$TOKEN" ]; then
  echo "❌ Login Failed"
  echo $LOGIN_RESP
  exit 1
fi
echo "✅ Login Successful (Token received)"

# 2. Create Store
echo -e "\n[2] Creating Store..."
STORE_NAME="E2E Store $(date +%s)"
STORE_RESP=$(curl -s -X POST "$API_URL/v1/stores" \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d "{\"name\": \"$STORE_NAME\", \"address\": \"Test Addr\", \"phone\": \"080000\"}")
STORE_ID=$(echo $STORE_RESP | jq -r .data.store.id)
echo "✅ Store Created: $STORE_ID"

# 3. Create Category
echo -e "\n[3] Creating Category..."
CAT_NAME="E2E Cat $(date +%s)"
CAT_RESP=$(curl -s -X POST "$API_URL/v1/categories" \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d "{\"name\": \"$CAT_NAME\"}")
echo "  Raw Resp: $CAT_RESP"
CAT_ID=$(echo $CAT_RESP | jq -r .data.category.id)
if [ "$CAT_ID" == "null" ] || [ -z "$CAT_ID" ]; then
  echo "❌ Category Creation Failed"
  exit 1
fi
echo "✅ Category Created: $CAT_ID"

# 4. Create Product
echo -e "\n[4] Creating Product..."
PROD_NAME="E2E Product $(date +%s)"
PROD_RESP=$(curl -s -X POST "$API_URL/v1/products" \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d "{\"name\": \"$PROD_NAME\", \"sku\": \"SKU-$(date +%s)\", \"price\": 10000, \"stock\": 100, \"category_id\": \"$CAT_ID\"}")
echo "  Raw Resp: $PROD_RESP"
PROD_ID=$(echo $PROD_RESP | jq -r .data.product.id)
if [ "$PROD_ID" == "null" ] || [ -z "$PROD_ID" ]; then
  echo "❌ Product Creation Failed"
  exit 1
fi
echo "✅ Product Created: $PROD_ID"

# 5. Create Customer
echo -e "\n[5] Creating Customer..."
CUST_NAME="E2E Customer"
CUST_RESP=$(curl -s -X POST "$API_URL/v1/customers" \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d "{\"name\": \"$CUST_NAME\", \"phone\": \"08$(date +%s)\"}")
echo "  Raw Resp: $CUST_RESP"
CUST_ID=$(echo $CUST_RESP | jq -r .data.id)
if [ "$CUST_ID" == "null" ] || [ -z "$CUST_ID" ]; then
  echo "❌ Customer Creation Failed"
  exit 1
fi
echo "✅ Customer Created: $CUST_ID"

# 6. Create Order
echo -e "\n[6] Creating Order..."
ORDER_RESP=$(curl -s -X POST "$API_URL/v1/orders" \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d "{
    \"customer_id\": \"$CUST_ID\",
    \"items\": [
      {\"product_id\": \"$PROD_ID\", \"quantity\": 2}
    ],
    \"payment_method\": \"CASH\",
    \"paid_amount\": 20000
  }")
ORDER_ID=$(echo $ORDER_RESP | jq -r .data.order.id)

if [ "$ORDER_ID" == "null" ] || [ -z "$ORDER_ID" ]; then
  echo "❌ Order Creation Failed"
  echo $ORDER_RESP
  exit 1
fi
echo "✅ Order Created: $ORDER_ID"

echo -e "\n========================================"
echo "🎉 E2E Verification Completed Successfully"
echo "========================================"
