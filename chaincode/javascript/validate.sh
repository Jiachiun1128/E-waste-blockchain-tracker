#!/bin/bash

# E-waste Chaincode Validation Script
# This script validates that the chaincode structure is correct for deployment

echo "====================================="
echo "E-waste Chaincode Validation Script"
echo "====================================="
echo ""

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CHAINCODE_DIR="$SCRIPT_DIR"
cd "$CHAINCODE_DIR" || exit 1

echo "1. Checking directory structure..."
if [ -d "lib" ]; then
    echo "   ✓ lib/ directory exists"
else
    echo "   ✗ lib/ directory missing"
    exit 1
fi

echo ""
echo "2. Checking required files..."

required_files=("package.json" "index.js" "lib/ewasteContract.js")
for file in "${required_files[@]}"; do
    if [ -f "$file" ]; then
        echo "   ✓ $file exists"
    else
        echo "   ✗ $file missing"
        exit 1
    fi
done

echo ""
echo "3. Validating package.json..."
if node -e "JSON.parse(require('fs').readFileSync('package.json', 'utf8'))" 2>/dev/null; then
    echo "   ✓ package.json is valid JSON"
else
    echo "   ✗ package.json is invalid JSON"
    exit 1
fi

# Check required fields in package.json
if grep -q '"name"' package.json && \
   grep -q '"version"' package.json && \
   grep -q '"main"' package.json && \
   grep -q '"fabric-contract-api"' package.json && \
   grep -q '"fabric-shim"' package.json; then
    echo "   ✓ package.json has required fields and dependencies"
else
    echo "   ✗ package.json missing required fields"
    exit 1
fi

echo ""
echo "4. Validating JavaScript syntax..."
if node -c index.js 2>/dev/null; then
    echo "   ✓ index.js syntax is valid"
else
    echo "   ✗ index.js has syntax errors"
    exit 1
fi

if node -c lib/ewasteContract.js 2>/dev/null; then
    echo "   ✓ lib/ewasteContract.js syntax is valid"
else
    echo "   ✗ lib/ewasteContract.js has syntax errors"
    exit 1
fi

echo ""
echo "5. Checking contract structure..."
if grep -q "class EWasteContract extends Contract" lib/ewasteContract.js; then
    echo "   ✓ EWasteContract class properly extends Contract"
else
    echo "   ✗ EWasteContract class structure incorrect"
    exit 1
fi

# Check for essential chaincode methods
methods=("initLedger" "registerDevice" "queryDevice" "queryAllDevices" "transferDevice" "getDeviceHistory")
for method in "${methods[@]}"; do
    if grep -q "async $method" lib/ewasteContract.js; then
        echo "   ✓ $method() method exists"
    else
        echo "   ✗ $method() method missing"
        exit 1
    fi
done

echo ""
echo "6. Checking exports in index.js..."
if grep -q "EWasteContract" index.js && \
   grep -q "module.exports" index.js; then
    echo "   ✓ index.js properly exports contract"
else
    echo "   ✗ index.js exports are incorrect"
    exit 1
fi

echo ""
echo "====================================="
echo "✓ All validation checks passed!"
echo "====================================="
echo ""
echo "Chaincode is ready for deployment to Hyperledger Fabric."
echo ""
echo "To deploy, run from fabric-samples/test-network:"
echo "  ./network.sh deployCC -ccn ewaste -ccp $CHAINCODE_DIR -ccl javascript"
echo ""

exit 0
