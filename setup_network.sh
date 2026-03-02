#!/bin/bash

# 🚀 Quick Start Script for Multi-Device Chat

echo "════════════════════════════════════════════"
echo "📱 Multi-Device Chat - Quick Setup"
echo "════════════════════════════════════════════"
echo ""

# Find IP address
echo "🔍 Finding your machine's IP address..."
echo ""

if [[ "$OSTYPE" == "darwin"* ]]; then
    # macOS
    echo "macOS detected!"
    IP=$(ifconfig | grep "inet " | grep -v 127.0.0.1 | head -1 | awk '{print $2}')
    echo "Your IP: $IP"
elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
    # Linux
    echo "Linux detected!"
    IP=$(hostname -I | awk '{print $1}')
    echo "Your IP: $IP"
else
    echo "Please find your IP manually using:"
    echo "  macOS: ifconfig"
    echo "  Windows: ipconfig"
fi

echo ""
echo "════════════════════════════════════════════"
echo "✅ Update this IP in lib/config/server_config.dart"
echo "════════════════════════════════════════════"
echo ""
echo "Then run:"
echo "  1. npm start (or 'node my-server/index.js') to start server"
echo "  2. flutter run on both devices"
echo ""
