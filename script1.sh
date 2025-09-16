#!/bin/bash
# Script 1: Import SSH Key Pair

set -euo pipefail

# Variables
KEY_NAME="bcitkey"
PUBLIC_KEY_FILE="$HOME/.ssh/bcitkey.pub"  

# Import the key
aws ec2 import-key-pair \
    --region us-west-2 \
    --key-name $KEY_NAME \
    --public-key-material fileb://$PUBLIC_KEY_FILE

echo "Key pair $KEY_NAME imported successfully."
