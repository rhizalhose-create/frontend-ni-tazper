#!/bin/bash
# Quick launcher for Flutter app with localhost backend
# Usage: ./run-dev.sh [device]
# Example: ./run-dev.sh chrome

DEVICE=${1:-chrome}

echo ""
echo "=========================================="
echo "   Flutter Attendance System - Dev Mode"
echo "=========================================="
echo ""
echo "Environment: Development"
echo "Backend URL: http://localhost:3000"
echo "Device: $DEVICE"
echo ""
echo "Starting app..."
echo ""

# Run flutter with development environment
flutter run -d $DEVICE --dart-define=ENVIRONMENT=development
