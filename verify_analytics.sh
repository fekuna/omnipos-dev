#!/bin/bash
API_URL="http://localhost:8081"
PHONE="08123456789"
PIN="123456"

# Login
echo "Logging in..."
LOGIN_RESP=$(curl -s -X POST "$API_URL/v1/merchant/login" -H "Content-Type: application/json" -d "{\"phone\":\"$PHONE\", \"pin\":\"$PIN\"}")
TOKEN=$(echo $LOGIN_RESP | jq -r .data.access_token)

if [ "$TOKEN" == "null" ]; then
    echo "Login failed"
    echo $LOGIN_RESP
    exit 1
fi

echo "Login Success. Getting Stats..."

# Get Stats
curl -s -X GET "$API_URL/v1/dashboard/stats" \
  -H "Authorization: Bearer $TOKEN" | jq .
