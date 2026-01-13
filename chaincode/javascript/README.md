# E-waste Blockchain Tracker - Chaincode

This directory contains the Hyperledger Fabric chaincode (smart contract) for the E-waste tracking platform.

## Overview

The chaincode implements a complete e-waste device lifecycle tracking system with the following features:
- Device registration
- Ownership transfer tracking
- Status updates
- Complete device history retrieval
- Query capabilities for devices

## Chaincode Functions

### `initLedger()`
Initializes the ledger with sample data.

### `registerDevice(deviceId, type, brand, model, serialNumber, owner, location, weight, materials)`
Registers a new e-waste device in the system.

**Parameters:**
- `deviceId`: Unique identifier for the device
- `type`: Device type (e.g., Smartphone, Laptop)
- `brand`: Manufacturer brand
- `model`: Device model
- `serialNumber`: Serial number
- `owner`: Current owner organization
- `location`: Current location
- `weight`: Device weight
- `materials`: Materials composition

### `queryDevice(deviceId)`
Retrieves information about a specific device.

### `queryAllDevices()`
Retrieves all devices from the ledger.

### `transferDevice(deviceId, newOwner, location)`
Transfers device ownership to a new organization.

**Parameters:**
- `deviceId`: Device to transfer
- `newOwner`: New owner organization
- `location`: Transfer location

### `updateDeviceStatus(deviceId, status)`
Updates the status of a device (e.g., registered, collected, recycled).

### `getDeviceHistory(deviceId)`
Retrieves the complete transaction history for a device.

### `deleteDevice(deviceId)`
Removes a device from the ledger (soft delete).

## Deployment

### Prerequisites
- Hyperledger Fabric test-network running
- Docker installed and running
- Node.js v14 or higher

### Deploy Chaincode

From the fabric-samples/test-network directory:

```bash
# Navigate to test-network
cd ~/fabric-samples/test-network

# Start the network
./network.sh down
./network.sh up createChannel -ca

# Deploy the chaincode
./network.sh deployCC -ccn ewaste -ccp ~/E-waste-blockchain-tracker/chaincode/javascript -ccl javascript

# Or if using relative path from the repository root:
./network.sh deployCC -ccn ewaste -ccp /path/to/E-waste-blockchain-tracker/chaincode/javascript -ccl javascript
```

### Troubleshooting Docker Issues

If you encounter Docker socket errors during deployment:

1. **Verify Docker is running:**
   ```bash
   sudo systemctl status docker
   sudo systemctl start docker
   ```

2. **Check Docker permissions:**
   ```bash
   # Add your user to docker group
   sudo usermod -aG docker $USER
   # Log out and log back in for changes to take effect
   ```

3. **Verify Docker socket permissions:**
   ```bash
   ls -la /var/run/docker.sock
   # Should show: srw-rw---- 1 root docker
   ```

4. **If Docker daemon is not responding:**
   ```bash
   sudo systemctl restart docker
   # Wait a few seconds, then try deployment again
   ```

5. **Clean up Docker resources:**
   ```bash
   docker system prune -f
   docker volume prune -f
   ```

6. **For chaincode build issues:**
   - Ensure package.json is valid
   - Check that all required dependencies are specified
   - Verify Node.js version compatibility (>=14)

### Test the Chaincode

After deployment, you can test the chaincode using peer commands:

```bash
# Set environment variables for peer commands
export PATH=${PWD}/../bin:$PATH
export FABRIC_CFG_PATH=$PWD/../config/
export CORE_PEER_TLS_ENABLED=true
export CORE_PEER_LOCALMSPID="Org1MSP"
export CORE_PEER_TLS_ROOTCERT_FILE=${PWD}/organizations/peerOrganizations/org1.example.com/peers/peer0.org1.example.com/tls/ca.crt
export CORE_PEER_MSPCONFIGPATH=${PWD}/organizations/peerOrganizations/org1.example.com/users/Admin@org1.example.com/msp
export CORE_PEER_ADDRESS=localhost:7051

# Initialize ledger
peer chaincode invoke -o localhost:7050 --ordererTLSHostnameOverride orderer.example.com --tls --cafile ${PWD}/organizations/ordererOrganizations/example.com/orderers/orderer.example.com/msp/tlscacerts/tlsca.example.com-cert.pem -C mychannel -n ewaste --peerAddresses localhost:7051 --tlsRootCertFiles ${PWD}/organizations/peerOrganizations/org1.example.com/peers/peer0.org1.example.com/tls/ca.crt --peerAddresses localhost:9051 --tlsRootCertFiles ${PWD}/organizations/peerOrganizations/org2.example.com/peers/peer0.org2.example.com/tls/ca.crt -c '{"function":"initLedger","Args":[]}'

# Query all devices
peer chaincode query -C mychannel -n ewaste -c '{"Args":["queryAllDevices"]}'

# Register a new device
peer chaincode invoke -o localhost:7050 --ordererTLSHostnameOverride orderer.example.com --tls --cafile ${PWD}/organizations/ordererOrganizations/example.com/orderers/orderer.example.com/msp/tlscacerts/tlsca.example.com-cert.pem -C mychannel -n ewaste --peerAddresses localhost:7051 --tlsRootCertFiles ${PWD}/organizations/peerOrganizations/org1.example.com/peers/peer0.org1.example.com/tls/ca.crt --peerAddresses localhost:9051 --tlsRootCertFiles ${PWD}/organizations/peerOrganizations/org2.example.com/peers/peer0.org2.example.com/tls/ca.crt -c '{"function":"registerDevice","Args":["DEVICE002","Laptop","Dell","XPS15","SN987654321","Producer","Factory A","2kg","Aluminum, Plastic, Copper"]}'

# Transfer device
peer chaincode invoke -o localhost:7050 --ordererTLSHostnameOverride orderer.example.com --tls --cafile ${PWD}/organizations/ordererOrganizations/example.com/orderers/orderer.example.com/msp/tlscacerts/tlsca.example.com-cert.pem -C mychannel -n ewaste --peerAddresses localhost:7051 --tlsRootCertFiles ${PWD}/organizations/peerOrganizations/org1.example.com/peers/peer0.org1.example.com/tls/ca.crt --peerAddresses localhost:9051 --tlsRootCertFiles ${PWD}/organizations/peerOrganizations/org2.example.com/peers/peer0.org2.example.com/tls/ca.crt -c '{"function":"transferDevice","Args":["DEVICE002","Collector","Collection Center B"]}'

# Query device
peer chaincode query -C mychannel -n ewaste -c '{"Args":["queryDevice","DEVICE002"]}'

# Get device history
peer chaincode query -C mychannel -n ewaste -c '{"Args":["getDeviceHistory","DEVICE002"]}'
```

## Data Model

### Device Object
```javascript
{
  deviceId: string,           // Unique identifier
  type: string,              // Device type
  brand: string,             // Manufacturer
  model: string,             // Model number
  serialNumber: string,      // Serial number
  status: string,            // Current status
  currentOwner: string,      // Current owner organization
  ownershipHistory: [        // Transfer history
    {
      owner: string,
      timestamp: string,
      location: string
    }
  ],
  metadata: {
    weight: string,
    materials: string,
    registrationDate: string
  },
  docType: 'device'
}
```

## License

Apache-2.0
