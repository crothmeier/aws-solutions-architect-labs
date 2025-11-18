#!/bin/bash
echo "Testing EventBridge integration..."
aws events put-events --entries '[{"Source":"custom.app","DetailType":"Test","Detail":"{}"}]'
echo "Test event sent!"
