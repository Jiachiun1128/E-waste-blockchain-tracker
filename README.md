# E-waste Blockchain Tracker

Blockchain-Based Circular Economy Platform for E-Waste Tracking using Hyperledger Fabric.

## Overview

This project implements a transparent and immutable tracking system for electronic waste (e-waste) using Hyperledger Fabric blockchain technology. The platform enables stakeholders (producers, collectors, recyclers, and regulators) to track e-waste devices through their entire lifecycle.

## Features

- **Device Registration**: Register e-waste devices with complete metadata
- **Ownership Transfer**: Track custody changes through the supply chain
- **Immutable History**: Complete audit trail of all device transactions
- **Status Tracking**: Monitor device status (registered, collected, recycled, etc.)
- **Query Capabilities**: Retrieve device information and transaction history

## Repository Structure

```
.
├── chaincode/
│   └── javascript/          # Hyperledger Fabric chaincode (smart contract)
│       ├── lib/
│       │   └── ewasteContract.js  # Main contract implementation
│       ├── index.js         # Contract entry point
│       ├── package.json     # Node.js dependencies
│       └── README.md        # Chaincode documentation
├── DEPLOYMENT.md            # Deployment guide with troubleshooting
└── README.md               # This file
```

## Quick Start

### Prerequisites

- Docker and Docker Compose
- Node.js v14 or higher
- Hyperledger Fabric v2.5.x
- Fabric samples (test-network)

### Option 1: Automated Deployment (Recommended)

Use the provided quick start script:

```bash
cd E-waste-blockchain-tracker
./quickstart.sh
```

This script will:
- Verify prerequisites
- Stop any existing Fabric network
- Start a fresh network
- Deploy the e-waste chaincode automatically

### Option 2: Manual Deployment

1. **Troubleshoot Docker setup (if needed):**
   ```bash
   ./troubleshoot-docker.sh
   ```

2. **Validate chaincode structure:**
   ```bash
   cd chaincode/javascript
   ./validate.sh
   ```

3. **Start Hyperledger Fabric test network:**
   ```bash
   cd ~/fabric-samples/test-network
   ./network.sh down
   ./network.sh up createChannel -ca
   ```

4. **Deploy the e-waste chaincode:**
   ```bash
   ./network.sh deployCC -ccn ewaste \
     -ccp ~/E-waste-blockchain-tracker/chaincode/javascript \
     -ccl javascript
   ```

5. **Test the deployment:**
   ```bash
   # Initialize ledger with sample data
   peer chaincode invoke ... -c '{"function":"initLedger","Args":[]}'
   
   # Query all devices
   peer chaincode query -C mychannel -n ewaste -c '{"Args":["queryAllDevices"]}'
   ```

For detailed deployment instructions and troubleshooting, see [DEPLOYMENT.md](DEPLOYMENT.md).

## Chaincode Functions

- `initLedger()` - Initialize with sample data
- `registerDevice(...)` - Register a new e-waste device
- `queryDevice(deviceId)` - Get device information
- `queryAllDevices()` - Get all devices
- `transferDevice(deviceId, newOwner, location)` - Transfer ownership
- `updateDeviceStatus(deviceId, status)` - Update device status
- `getDeviceHistory(deviceId)` - Get complete transaction history
- `deleteDevice(deviceId)` - Remove device from ledger

See [chaincode/javascript/README.md](chaincode/javascript/README.md) for detailed API documentation.

## Troubleshooting

### Docker Socket Errors

If you encounter Docker socket errors during deployment:

**Quick Fix:**
```bash
# Run the automated troubleshooting script
./troubleshoot-docker.sh
```

**Manual Steps:**
1. Restart Docker: `sudo systemctl restart docker`
2. Verify permissions: `ls -la /var/run/docker.sock`
3. Add user to docker group: `sudo usermod -aG docker $USER`
4. Re-login or run: `newgrp docker`
5. Clean Docker: `docker system prune -f`

### Common Issues

**Issue**: `broken pipe` error during chaincode deployment
**Solution**: Run `./troubleshoot-docker.sh` to diagnose and fix Docker connectivity issues

**Issue**: Chaincode language not recognized  
**Solution**: Use `-ccl javascript` instead of `-ccl node`

**Issue**: Port already in use
**Solution**: 
```bash
cd ~/fabric-samples/test-network
./network.sh down
docker ps -a | grep hyperledger | awk '{print $1}' | xargs -r docker rm -f
```

See [DEPLOYMENT.md](DEPLOYMENT.md) for comprehensive troubleshooting guide.

## Helper Scripts

- **`quickstart.sh`** - Automated deployment script
- **`troubleshoot-docker.sh`** - Docker diagnostics and fixes
- **`chaincode/javascript/validate.sh`** - Validate chaincode structure

## Technology Stack

- **Blockchain**: Hyperledger Fabric 2.5.x
- **Smart Contract**: Node.js (JavaScript)
- **Consensus**: Raft ordering service
- **Database**: CouchDB (state database)

## License

Apache-2.0

## Project Goals

This project aims to:
- Create transparent e-waste tracking across the supply chain
- Enable regulatory compliance through immutable records
- Support circular economy initiatives
- Reduce illegal dumping through accountability
- Facilitate responsible recycling practices

## Contributing

Contributions are welcome! Please ensure all changes maintain compatibility with Hyperledger Fabric v2.5.x.

## Support

For issues and questions:
- Check [DEPLOYMENT.md](DEPLOYMENT.md) for common issues
- Review chaincode documentation in `chaincode/javascript/README.md`
- Consult [Hyperledger Fabric documentation](https://hyperledger-fabric.readthedocs.io/)
