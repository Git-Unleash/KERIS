#!/bin/bash

echo "🔧 Fixing KERIS Healthcare Access Denied Error..."

# 1. Check and restart network if needed
cd /home/pranaav/programming/trial/KERIS/blockchain/fabric-samples/test-network
if [ $(docker ps | grep peer | wc -l) -eq 0 ]; then
    echo "🔄 Restarting Fabric network..."
    ./network.sh down
    ./network.sh up createChannel -c healthchannel -ca
    ./network.sh deployCC -ccn healthcare -ccp ../chaincode/healthcare-records/go -ccl golang -c healthchannel -ccv 3.0 -ccs 1
fi

# 2. Clear wallet
cd ../keris-healthcare-app
rm -rf wallet/

# 3. Try the app again
echo "✅ Network restarted, wallet cleared. Try running 'npm run dev' again."
