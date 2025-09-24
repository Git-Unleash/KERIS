#!/bin/bash

# KERIS Healthcare Blockchain - Complete Startup Script
# ===================================================

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
MAGENTA='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Paths
KERIS_ROOT="/home/pranaav/programming/trial/KERIS"
TEST_NETWORK_PATH="${KERIS_ROOT}/blockchain/fabric-samples/test-network"
APP_PATH="${KERIS_ROOT}/blockchain/keris-healthcare-app"
# Add right after the Paths block
FABRIC_BIN="${KERIS_ROOT}/blockchain/fabric-samples/bin"
export PATH="${FABRIC_BIN}:$PATH"
export FABRIC_CFG_PATH="${KERIS_ROOT}/blockchain/fabric-samples/config"

# Optional: verify binaries exist
if [ ! -x "${FABRIC_BIN}/peer" ]; then
  echo -e "${RED}❌ Fabric peer binary not found at ${FABRIC_BIN}/peer${NC}"
  echo -e "${YELLOW}Run:${NC}  cd ${KERIS_ROOT}/blockchain/fabric-samples && curl -sSL https://bit.ly/2ysbOFE | bash -s -- 2.5.4 1.5.5"
  exit 1
fi


# Functions
print_header() {
    echo -e "\n${MAGENTA}🏥 KERIS Healthcare Blockchain System${NC}"
    echo -e "${MAGENTA}=====================================${NC}"
    echo -e "${CYAN}$(date)${NC}"
    echo ""
}

print_step() {
    echo -e "\n${BLUE}🔄 $1${NC}"
}

print_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠️ $1${NC}"
}

# Check if system is already running
check_running() {
    print_step "Checking if system is already running..."
    
    # Check Docker containers
    RUNNING_CONTAINERS=$(docker ps | grep -E "(peer|orderer|ca)" | wc -l)
    
    # Check Node.js app
    NODE_RUNNING=$(ps aux | grep "working-keris-app.js" | grep -v grep | wc -l)
    
    if [ $RUNNING_CONTAINERS -gt 0 ]; then
        print_warning "Fabric network is already running ($RUNNING_CONTAINERS containers)"
        NETWORK_RUNNING=true
    else
        NETWORK_RUNNING=false
    fi
    
    if [ $NODE_RUNNING -gt 0 ]; then
        print_warning "KERIS app is already running"
        APP_RUNNING=true
    else
        APP_RUNNING=false
    fi
}

# Start Fabric Network
start_network() {
    if [ "$NETWORK_RUNNING" = true ]; then
        print_warning "Network already running, skipping network startup"
        return
    fi
    
    print_step "Starting Hyperledger Fabric Network..."
    
    cd "$TEST_NETWORK_PATH" || exit 1
    
    # Clean any existing network
    ./network.sh down > /dev/null 2>&1
    
    # Start new network
    print_step "Creating network with channel and CA..."
    if ./network.sh up createChannel -c healthchannel -ca; then
        print_success "Fabric network started successfully"
    else
        print_error "Failed to start Fabric network"
        exit 1
    fi
    
    # Deploy chaincode
    print_step "Deploying Healthcare chaincode..."
    if ./network.sh deployCC -ccn healthcare -ccp ../chaincode/healthcare-records/go -ccl go -c healthchannel -ccv 3.0 -ccs 1; then
        print_success "Healthcare chaincode deployed successfully"
    else
        print_error "Failed to deploy chaincode"
        exit 1
    fi
    
    # Initialize ledger
    print_step "Initializing healthcare ledger with sample data..."
    export FABRIC_CFG_PATH="$TEST_NETWORK_PATH/../config/"
    export CORE_PEER_TLS_ENABLED=true
    export CORE_PEER_LOCALMSPID="Org1MSP"
    export CORE_PEER_TLS_ROOTCERT_FILE="$TEST_NETWORK_PATH/organizations/peerOrganizations/org1.example.com/peers/peer0.org1.example.com/tls/ca.crt"
    export CORE_PEER_MSPCONFIGPATH="$TEST_NETWORK_PATH/organizations/peerOrganizations/org1.example.com/users/Admin@org1.example.com/msp"
    export CORE_PEER_ADDRESS=localhost:7051


    # Initialize ledger (replace `peer` with absolute path)
if "${FABRIC_BIN}/peer" chaincode invoke -o localhost:7050 --ordererTLSHostnameOverride orderer.example.com --tls \
  --cafile "${TEST_NETWORK_PATH}/organizations/ordererOrganizations/example.com/orderers/orderer.example.com/msp/tlscacerts/tlsca.example.com-cert.pem" \
  -C healthchannel -n healthcare \
  --peerAddresses localhost:7051 --tlsRootCertFiles "${TEST_NETWORK_PATH}/organizations/peerOrganizations/org1.example.com/peers/peer0.org1.example.com/tls/ca.crt" \
  --peerAddresses localhost:9051 --tlsRootCertFiles "${TEST_NETWORK_PATH}/organizations/peerOrganizations/org2.example.com/peers/peer0.org2.example.com/tls/ca.crt" \
  -c '{"function":"InitLedger","Args":[]}' > /dev/null 2>&1; then
  print_success "Healthcare ledger initialized with sample data"
else
  print_warning "Ledger initialization may have failed (this is OK if already initialized)"
fi

# Start the application with PATH prefixed so 'peer' is resolvable if code uses it
PATH="${FABRIC_BIN}:$PATH" node working-keris-app.js

    
    if peer chaincode invoke -o localhost:7050 --ordererTLSHostnameOverride orderer.example.com --tls --cafile "${TEST_NETWORK_PATH}/organizations/ordererOrganizations/example.com/orderers/orderer.example.com/msp/tlscacerts/tlsca.example.com-cert.pem" -C healthchannel -n healthcare --peerAddresses localhost:7051 --tlsRootCertFiles "${TEST_NETWORK_PATH}/organizations/peerOrganizations/org1.example.com/peers/peer0.org1.example.com/tls/ca.crt" --peerAddresses localhost:9051 --tlsRootCertFiles "${TEST_NETWORK_PATH}/organizations/peerOrganizations/org2.example.com/peers/peer0.org2.example.com/tls/ca.crt" -c '{"function":"InitLedger","Args":[]}' > /dev/null 2>&1; then
        print_success "Healthcare ledger initialized with sample data"
    else
        print_warning "Ledger initialization may have failed (this is OK if already initialized)"
    fi
}

# Start KERIS Application
start_app() {
    if [ "$APP_RUNNING" = true ]; then
        print_warning "KERIS app already running, skipping app startup"
        return
    fi
    
    print_step "Starting KERIS Healthcare Application..."
    
    cd "$APP_PATH" || exit 1
    
    # Check if working app exists
    if [ ! -f "working-keris-app.js" ]; then
        print_error "working-keris-app.js not found in $APP_PATH"
        print_error "Please make sure the working app file exists"
        exit 1
    fi
    
    # Check Node.js dependencies
    if [ ! -d "node_modules" ]; then
        print_step "Installing Node.js dependencies..."
        npm install > /dev/null 2>&1
    fi
    
    print_success "KERIS Healthcare Application ready to start"
    echo -e "\n${CYAN}Starting application server...${NC}"
    echo -e "${YELLOW}Keep this terminal open. Press Ctrl+C to stop the server.${NC}\n"
    
    # Start the application (this will keep running)
    node working-keris-app.js
}

# Show system status
show_status() {
    print_step "System Status Check..."
    
    echo -e "\n${CYAN}Docker Containers:${NC}"
    docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}" | grep -E "(NAMES|peer|orderer|ca)" || echo "No Fabric containers running"
    
    echo -e "\n${CYAN}Network Ports:${NC}"
    echo "Checking key ports..."
    ss -tlnp | grep -E "(7050|7051|7054|9051|3001)" | awk '{print $4}' | sort | while read port; do
        echo "✓ Port $port is active"
    done
    
    echo -e "\n${CYAN}KERIS Application:${NC}"
    if curl -s http://localhost:3001/health > /dev/null 2>&1; then
        echo "✅ KERIS API is responding on port 3001"
    else
        echo "❌ KERIS API is not responding"
    fi
}

# Main execution
main() {
    print_header
    
    case "${1:-start}" in
        "start")
            check_running
            start_network
            start_app
            ;;
        "stop")
            print_step "Stopping KERIS Healthcare System..."
            cd "$TEST_NETWORK_PATH"
            ./network.sh down > /dev/null 2>&1
            pkill -f "working-keris-app.js" > /dev/null 2>&1
            print_success "KERIS system stopped"
            ;;
        "restart")
            print_step "Restarting KERIS Healthcare System..."
            cd "$TEST_NETWORK_PATH"
            ./network.sh down > /dev/null 2>&1
            pkill -f "working-keris-app.js" > /dev/null 2>&1
            sleep 2
            check_running
            start_network
            start_app
            ;;
        "status")
            show_status
            ;;
        *)
            echo -e "${CYAN}Usage: $0 {start|stop|restart|status}${NC}"
            echo ""
            echo "Commands:"
            echo "  start   - Start the complete KERIS Healthcare system"
            echo "  stop    - Stop all KERIS components"
            echo "  restart - Restart the entire system"
            echo "  status  - Show system status"
            ;;
    esac
}

# Execute main function
main "$@"
