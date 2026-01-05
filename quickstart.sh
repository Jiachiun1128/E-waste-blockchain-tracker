#!/bin/bash

# Quick Start Script for E-waste Blockchain Tracker
# This script helps users deploy the chaincode to Hyperledger Fabric test-network

set -e

echo "============================================="
echo "E-waste Blockchain Tracker - Quick Start"
echo "============================================="
echo ""

# Get the absolute path to the chaincode
REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CHAINCODE_PATH="$REPO_DIR/chaincode/javascript"

echo "Repository: $REPO_DIR"
echo "Chaincode: $CHAINCODE_PATH"
echo ""

# Check if fabric-samples exists
FABRIC_SAMPLES_DIR="$HOME/fabric-samples"
if [ ! -d "$FABRIC_SAMPLES_DIR" ]; then
    echo "❌ Hyperledger Fabric samples not found at $FABRIC_SAMPLES_DIR"
    echo ""
    echo "Please install Fabric samples first:"
    echo "  cd ~"
    echo "  curl -sSL https://bit.ly/2ysbOFE | bash -s -- 2.5.4 1.5.5"
    echo ""
    exit 1
fi

echo "✓ Found fabric-samples at $FABRIC_SAMPLES_DIR"
echo ""

# Check if Docker is running
if ! docker ps &>/dev/null; then
    echo "❌ Docker is not running or you don't have permission"
    echo ""
    echo "Please ensure Docker is running:"
    echo "  sudo systemctl start docker"
    echo ""
    echo "And that your user is in the docker group:"
    echo "  sudo usermod -aG docker \$USER"
    echo "  newgrp docker"
    echo ""
    exit 1
fi

echo "✓ Docker is running"
echo ""

# Navigate to test-network
cd "$FABRIC_SAMPLES_DIR/test-network"

echo "Step 1: Stopping any existing network..."
./network.sh down
echo ""

echo "Step 2: Starting Fabric test network..."
./network.sh up createChannel -ca
echo ""

echo "Step 3: Deploying e-waste chaincode..."
echo "Command: ./network.sh deployCC -ccn ewaste -ccp $CHAINCODE_PATH -ccl javascript"
echo ""
./network.sh deployCC -ccn ewaste -ccp "$CHAINCODE_PATH" -ccl javascript
echo ""

echo "============================================="
echo "✓ Deployment Complete!"
echo "============================================="
echo ""
echo "Next steps:"
echo "1. Test the chaincode with peer commands (see DEPLOYMENT.md)"
echo "2. Build a web application to interact with the chaincode"
echo "3. Integrate with QR code/NFC scanning"
echo ""
echo "Example test commands:"
echo ""
echo "# Set environment for Org1"
echo "export PATH=\${PWD}/../bin:\$PATH"
echo "export FABRIC_CFG_PATH=\$PWD/../config/"
echo "export CORE_PEER_TLS_ENABLED=true"
echo "export CORE_PEER_LOCALMSPID=\"Org1MSP\""
echo "export CORE_PEER_TLS_ROOTCERT_FILE=\${PWD}/organizations/peerOrganizations/org1.example.com/peers/peer0.org1.example.com/tls/ca.crt"
echo "export CORE_PEER_MSPCONFIGPATH=\${PWD}/organizations/peerOrganizations/org1.example.com/users/Admin@org1.example.com/msp"
echo "export CORE_PEER_ADDRESS=localhost:7051"
echo ""
echo "# Initialize ledger"
echo "peer chaincode invoke -o localhost:7050 --ordererTLSHostnameOverride orderer.example.com --tls --cafile \${PWD}/organizations/ordererOrganizations/example.com/orderers/orderer.example.com/msp/tlscacerts/tlsca.example.com-cert.pem -C mychannel -n ewaste --peerAddresses localhost:7051 --tlsRootCertFiles \${PWD}/organizations/peerOrganizations/org1.example.com/peers/peer0.org1.example.com/tls/ca.crt --peerAddresses localhost:9051 --tlsRootCertFiles \${PWD}/organizations/peerOrganizations/org2.example.com/peers/peer0.org2.example.com/tls/ca.crt -c '{\"function\":\"initLedger\",\"Args\":[]}'"
echo ""
echo "# Query all devices"
echo "peer chaincode query -C mychannel -n ewaste -c '{\"Args\":[\"queryAllDevices\"]}'"
echo ""
