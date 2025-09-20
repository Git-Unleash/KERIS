#!/bin/bash

echo "📊 KERIS Healthcare System Status"
echo "================================="

# Check Docker containers
echo -e "\n🐳 Docker Containers:"
if [ $(docker ps | grep -E "(peer|orderer|ca)" | wc -l) -gt 0 ]; then
    docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}" | grep -E "(NAMES|peer|orderer|ca)"
else
    echo "❌ No Fabric containers running"
fi

# Check Node.js processes
echo -e "\n🟢 Node.js Processes:"
if ps aux | grep -E "(working-keris-app|npm run dev)" | grep -v grep > /dev/null; then
    ps aux | grep -E "(working-keris-app|npm run dev)" | grep -v grep | awk '{print "✅ Process:", $11, $12, $13}'
else
    echo "❌ No KERIS application running"
fi

# Check API endpoint
echo -e "\n🌐 API Status:"
if curl -s http://localhost:3001/health > /dev/null; then
    echo "✅ KERIS API responding on http://localhost:3001"
    curl -s http://localhost:3001/health | grep -o '"status":"[^"]*"' | cut -d':' -f2 | tr -d '"'
else
    echo "❌ KERIS API not responding"
fi

# Check ports
echo -e "\n🔌 Active Ports:"
ss -tlnp | grep -E "(7050|7051|7054|9051|3001)" | awk '{print "✅ Port", $4, "active"}' | sort

echo -e "\n📋 Quick Access URLs:"
echo "🏥 Web Interface: http://localhost:3001/"
echo "📡 Health Check: http://localhost:3001/health"
echo "📖 API Docs: http://localhost:3001/api"
