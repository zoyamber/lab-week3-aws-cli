#!/usr/bin/env bash
set -euo pipefail


# Check if a bucket name argument was provided
if [ "$#" -ne 1 ]; then
  echo "Usage: $0 <unique-bucket-name>"
  exit 1
fi

# Positional parameter: the unique name for the S3 bucket
bucket_name="$1"
region="us-west-2"

echo "Checking if bucket '$bucket_name' exists..."

# Check if the bucket already exists using head-bucket
# head-bucket returns 0 if bucket exists, non-zero otherwise
if aws s3api head-bucket --bucket "$bucket_name" 2>/dev/null; then
  echo "Bucket already exists: $bucket_name"
else
  echo "Creating bucket $bucket_name in $region..."
  
  # Create the S3 bucket in the specified region
  aws s3api create-bucket \
    --bucket "$bucket_name" \
    --region "$region" \
    --create-bucket-configuration LocationConstraint="$region"
  
  echo "Bucket created: s3://$bucket_name"
fi
