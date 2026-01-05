#!/bin/bash

# Docker Socket Troubleshooting Script
# Helps diagnose and fix Docker socket permission issues

echo "================================================"
echo "Docker Socket Troubleshooting for Fabric"
echo "================================================"
echo ""

# Color codes
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check 1: Docker installation
echo "1. Checking Docker installation..."
if command -v docker &> /dev/null; then
    DOCKER_VERSION=$(docker --version)
    echo -e "   ${GREEN}✓${NC} Docker is installed: $DOCKER_VERSION"
else
    echo -e "   ${RED}✗${NC} Docker is not installed"
    echo "   Install Docker: https://docs.docker.com/engine/install/"
    exit 1
fi
echo ""

# Check 2: Docker daemon status
echo "2. Checking Docker daemon status..."
if systemctl is-active --quiet docker; then
    echo -e "   ${GREEN}✓${NC} Docker daemon is running"
elif sudo systemctl is-active --quiet docker; then
    echo -e "   ${GREEN}✓${NC} Docker daemon is running (verified with sudo)"
else
    echo -e "   ${RED}✗${NC} Docker daemon is not running"
    echo "   Start Docker with: sudo systemctl start docker"
    exit 1
fi
echo ""

# Check 3: Docker socket permissions
echo "3. Checking Docker socket permissions..."
if [ -S /var/run/docker.sock ]; then
    echo -e "   ${GREEN}✓${NC} Docker socket exists"
    SOCKET_PERMS=$(ls -l /var/run/docker.sock)
    echo "   Permissions: $SOCKET_PERMS"
    
    # Check if socket is accessible
    if [ -r /var/run/docker.sock ] && [ -w /var/run/docker.sock ]; then
        echo -e "   ${GREEN}✓${NC} Socket is readable and writable by current user"
    else
        echo -e "   ${YELLOW}⚠${NC} Socket may not be accessible by current user"
        echo "   You may need to add your user to the docker group"
    fi
else
    echo -e "   ${RED}✗${NC} Docker socket not found at /var/run/docker.sock"
    exit 1
fi
echo ""

# Check 4: User in docker group
echo "4. Checking docker group membership..."
if groups | grep -q docker; then
    echo -e "   ${GREEN}✓${NC} Current user is in docker group"
else
    echo -e "   ${YELLOW}⚠${NC} Current user is NOT in docker group"
    echo "   Add user to docker group with:"
    echo "   sudo usermod -aG docker $USER"
    echo "   Then log out and log back in (or run: newgrp docker)"
fi
echo ""

# Check 5: Docker connectivity test
echo "5. Testing Docker connectivity..."
if docker ps &>/dev/null; then
    echo -e "   ${GREEN}✓${NC} Can communicate with Docker daemon"
    RUNNING_CONTAINERS=$(docker ps --format "{{.Names}}" | wc -l)
    echo "   Running containers: $RUNNING_CONTAINERS"
else
    echo -e "   ${RED}✗${NC} Cannot communicate with Docker daemon"
    echo "   This is the likely cause of 'broken pipe' errors"
    echo ""
    echo "   Possible fixes:"
    echo "   1. Restart Docker: sudo systemctl restart docker"
    echo "   2. Fix socket permissions: sudo chmod 666 /var/run/docker.sock"
    echo "   3. Add user to docker group and re-login"
fi
echo ""

# Check 6: Docker info
echo "6. Checking Docker system info..."
if docker info &>/dev/null; then
    echo -e "   ${GREEN}✓${NC} Docker system info accessible"
    DOCKER_ROOT=$(docker info 2>/dev/null | grep "Docker Root Dir" | cut -d: -f2 | xargs)
    echo "   Docker Root Dir: $DOCKER_ROOT"
else
    echo -e "   ${RED}✗${NC} Cannot access Docker system info"
fi
echo ""

# Check 7: Fabric network containers
echo "7. Checking for existing Fabric containers..."
FABRIC_CONTAINERS=$(docker ps -a --filter "name=hyperledger" --format "{{.Names}}" | wc -l)
if [ "$FABRIC_CONTAINERS" -gt 0 ]; then
    echo -e "   ${YELLOW}⚠${NC} Found $FABRIC_CONTAINERS Hyperledger containers"
    echo "   Existing containers:"
    docker ps -a --filter "name=hyperledger" --format "   - {{.Names}} ({{.Status}})"
    echo ""
    echo "   Consider cleaning up with:"
    echo "   cd ~/fabric-samples/test-network && ./network.sh down"
else
    echo -e "   ${GREEN}✓${NC} No existing Fabric containers found"
fi
echo ""

# Check 8: Disk space
echo "8. Checking disk space..."
DISK_USAGE=$(df -h /var/lib/docker 2>/dev/null | awk 'NR==2 {print $5}' | sed 's/%//')
if [ -z "$DISK_USAGE" ]; then
    DISK_USAGE=$(df -h / | awk 'NR==2 {print $5}' | sed 's/%//')
fi

if [ "$DISK_USAGE" -lt 80 ]; then
    echo -e "   ${GREEN}✓${NC} Sufficient disk space (${DISK_USAGE}% used)"
else
    echo -e "   ${YELLOW}⚠${NC} High disk usage (${DISK_USAGE}% used)"
    echo "   Consider cleaning up Docker:"
    echo "   docker system prune -f"
    echo "   docker volume prune -f"
fi
echo ""

# Summary and recommendations
echo "================================================"
echo "Summary and Recommendations"
echo "================================================"
echo ""

ALL_CHECKS_PASSED=true

# Check if user is not in docker group
if ! groups | grep -q docker; then
    ALL_CHECKS_PASSED=false
    echo -e "${YELLOW}Action Required:${NC} Add user to docker group"
    echo "  sudo usermod -aG docker $USER"
    echo "  newgrp docker  # or log out and back in"
    echo ""
fi

# Check if docker ps fails
if ! docker ps &>/dev/null; then
    ALL_CHECKS_PASSED=false
    echo -e "${RED}Action Required:${NC} Fix Docker connectivity"
    echo "  1. Restart Docker daemon:"
    echo "     sudo systemctl restart docker"
    echo "  2. If issue persists, fix socket permissions:"
    echo "     sudo chmod 666 /var/run/docker.sock"
    echo ""
fi

# Check if there are many containers
if [ "$FABRIC_CONTAINERS" -gt 5 ]; then
    echo -e "${YELLOW}Recommended:${NC} Clean up existing Fabric network"
    echo "  cd ~/fabric-samples/test-network"
    echo "  ./network.sh down"
    echo ""
fi

if [ "$ALL_CHECKS_PASSED" = true ]; then
    echo -e "${GREEN}✓ All checks passed!${NC}"
    echo ""
    echo "Your Docker environment appears to be properly configured."
    echo "If you still encounter issues, try:"
    echo "  1. sudo systemctl restart docker"
    echo "  2. docker system prune -f"
    echo "  3. Redeploy the network"
else
    echo -e "${YELLOW}⚠ Some issues detected${NC}"
    echo ""
    echo "Please address the issues above before deploying chaincode."
fi
echo ""

echo "For more help, see:"
echo "  - DEPLOYMENT.md in the repository"
echo "  - https://hyperledger-fabric.readthedocs.io/"
echo ""

exit 0
