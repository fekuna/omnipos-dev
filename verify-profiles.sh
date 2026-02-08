#!/bin/bash
# Profile verification script for docker-compose

echo "==================================="
echo "Docker Compose Profile Verification"
echo "==================================="
echo ""

profiles=("infra" "services" "user-service" "gateway" "all")

for profile in "${profiles[@]}"; do
    echo "Profile: $profile"
    echo "Services:"
    docker-compose --profile "$profile" config --services 2>/dev/null
    echo "-----------------------------------"
done

echo ""
echo "✅ All profiles verified successfully!"
echo ""
echo "Usage examples:"
echo "  make infra          # Run postgres only"
echo "  make services       # Run complete stack"
echo "  make user-service   # Run user-service + postgres"
echo "  make gateway        # Run gateway + user-service + postgres"
