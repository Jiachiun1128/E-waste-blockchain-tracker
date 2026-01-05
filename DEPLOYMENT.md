# Deployment Guide for E-waste Blockchain Tracker

This guide helps you deploy the E-waste blockchain tracker chaincode on Hyperledger Fabric.

## Prerequisites

1. **Docker**: Ensure Docker is installed and running
   ```bash
   docker --version
   sudo systemctl status docker
   ```

2. **Hyperledger Fabric Samples**: Clone the fabric-samples repository
   ```bash
   cd ~
   curl -sSL https://bit.ly/2ysbOFE | bash -s -- 2.5.4 1.5.5
   ```

3. **User Permissions**: Ensure your user is in the docker group
   ```bash
   sudo usermod -aG docker $USER
   # Log out and log back in
   groups  # Verify 'docker' is in the list
   ```

## Deployment Steps

### 1. Start the Hyperledger Fabric Test Network

```bash
cd ~/fabric-samples/test-network

# Clean up any existing network
./network.sh down

# Start the network and create a channel
./network.sh up createChannel -ca
```

Expected output: Network should start successfully with orderer and peer containers running.

### 2. Deploy the E-waste Chaincode

```bash
# Deploy chaincode (adjust path as needed)
./network.sh deployCC -ccn ewaste -ccp ~/E-waste-blockchain-tracker/chaincode/javascript -ccl javascript
```

**Note**: Replace `~/E-waste-blockchain-tracker` with the actual path to this repository.

### 3. Verify Deployment

```bash
# Check running containers
docker ps

# You should see:
# - orderer.example.com
# - peer0.org1.example.com
# - peer0.org2.example.com
# - And chaincode containers
```

## Common Issues and Solutions

### Issue 1: Docker Socket Error

**Error Message:**
```
Error: chaincode install failed with status: 500 - failed to invoke backing implementation of 'InstallChaincode': 
could not build chaincode: docker build failed: docker image build failed: write unix @->/run/docker.sock: 
write: broken pipe
```

**Solutions:**

1. **Restart Docker daemon:**
   ```bash
   sudo systemctl restart docker
   # Wait 10 seconds
   sleep 10
   ```

2. **Verify Docker socket permissions:**
   ```bash
   ls -la /var/run/docker.sock
   # Should show: srw-rw---- 1 root docker
   
   # If not correct, fix permissions:
   sudo chmod 666 /var/run/docker.sock
   ```

3. **Check if user is in docker group:**
   ```bash
   groups
   # Should include 'docker'
   
   # If not, add user to docker group:
   sudo usermod -aG docker $USER
   newgrp docker  # Or log out and back in
   ```

4. **Clean Docker resources:**
   ```bash
   docker system prune -f
   docker volume prune -f
   ```

5. **Restart the network:**
   ```bash
   cd ~/fabric-samples/test-network
   ./network.sh down
   ./network.sh up createChannel -ca
   ./network.sh deployCC -ccn ewaste -ccp ~/E-waste-blockchain-tracker/chaincode/javascript -ccl javascript
   ```

### Issue 2: Network Already Running

**Error**: Port already in use or containers already exist

**Solution:**
```bash
cd ~/fabric-samples/test-network
./network.sh down
docker ps -a | grep hyperledger | awk '{print $1}' | xargs -r docker rm -f
docker network prune -f
./network.sh up createChannel -ca
```

### Issue 3: Chaincode Language Not Recognized

**Error**: Language 'node' not supported

**Solution**: Use `-ccl javascript` instead of `-ccl node`:
```bash
./network.sh deployCC -ccn ewaste -ccp ~/E-waste-blockchain-tracker/chaincode/javascript -ccl javascript
```

### Issue 4: Path Not Found

**Error**: Chaincode path does not exist

**Solution**: Verify the absolute path:
```bash
# Find the repository location
cd ~/E-waste-blockchain-tracker && pwd
# Use the full path in deployCC command
./network.sh deployCC -ccn ewaste -ccp /full/path/to/E-waste-blockchain-tracker/chaincode/javascript -ccl javascript
```

### Issue 5: Permission Denied in Container

**Error**: Permission issues when building chaincode

**Solution**: This is often related to Docker socket permissions. Follow solutions in Issue 1.

## Testing the Deployed Chaincode

After successful deployment, test the chaincode:

```bash
cd ~/fabric-samples/test-network

# Set up environment
export PATH=${PWD}/../bin:$PATH
export FABRIC_CFG_PATH=$PWD/../config/
export CORE_PEER_TLS_ENABLED=true
export CORE_PEER_LOCALMSPID="Org1MSP"
export CORE_PEER_TLS_ROOTCERT_FILE=${PWD}/organizations/peerOrganizations/org1.example.com/peers/peer0.org1.example.com/tls/ca.crt
export CORE_PEER_MSPCONFIGPATH=${PWD}/organizations/peerOrganizations/org1.example.com/users/Admin@org1.example.com/msp
export CORE_PEER_ADDRESS=localhost:7051

# Initialize the ledger
peer chaincode invoke -o localhost:7050 \
  --ordererTLSHostnameOverride orderer.example.com \
  --tls \
  --cafile ${PWD}/organizations/ordererOrganizations/example.com/orderers/orderer.example.com/msp/tlscacerts/tlsca.example.com-cert.pem \
  -C mychannel -n ewaste \
  --peerAddresses localhost:7051 \
  --tlsRootCertFiles ${PWD}/organizations/peerOrganizations/org1.example.com/peers/peer0.org1.example.com/tls/ca.crt \
  --peerAddresses localhost:9051 \
  --tlsRootCertFiles ${PWD}/organizations/peerOrganizations/org2.example.com/peers/peer0.org2.example.com/tls/ca.crt \
  -c '{"function":"initLedger","Args":[]}'

# Query all devices
peer chaincode query -C mychannel -n ewaste -c '{"Args":["queryAllDevices"]}'
```

If you see device data returned, the chaincode is working correctly!

## Next Steps

After successful deployment:
1. Build a web application to interact with the chaincode
2. Integrate QR code/NFC scanning for device tracking
3. Create dashboards for different stakeholders
4. Implement additional business logic as needed

## Support

For more information:
- Hyperledger Fabric Documentation: https://hyperledger-fabric.readthedocs.io/
- Chaincode source: `chaincode/javascript/`
- Chaincode README: `chaincode/javascript/README.md`
