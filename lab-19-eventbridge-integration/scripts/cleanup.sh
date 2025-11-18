#!/bin/bash
set -e
STACK_NAME="${STACK_NAME:-lab19-eventbridge}"
aws cloudformation delete-stack --stack-name $STACK_NAME
echo "Cleanup initiated!"
