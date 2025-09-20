#!/bin/bash

echo "🛑 Stopping KERIS Healthcare Blockchain System..."

# Navigate to test network directory
cd /home/pranaav/programming/trial/KERIS/blockchain/fabric-samples/test-network

# Stop the Fabric network
echo "🔄 Stopping Fabric network..."
./network.sh down

# Stop the Node.js application
echo "🔄 Stopping KERIS application..."
pkill -f "working-keris-app.js" 2>/dev/null || echo "No KERIS app running"
pkill -f "npm run dev" 2>/dev/null || echo "No npm dev server running"

# Check if everything is stopped
echo "🔍 Checking system status..."
if [ $(docker ps | grep -E "(peer|orderer|ca)" | wc -l) -eq 0 ]; then
    echo "✅ Fabric network stopped"
else
    echo "⚠️ Some containers may still be running"
    docker ps --format "table {{.Names}}\t{{.Status}}"
fi

if [ $(ps aux | grep -E "(working-keris-app|npm run dev)" | grep -v grep | wc -l) -eq 0 ]; then
    echo "✅ KERIS application stopped"
else
    echo "⚠️ Some Node.js processes may still be running"
fi

echo "🎯 KERIS Healthcare system stopped successfully!"
