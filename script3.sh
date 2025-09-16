#!/usr/bin/env bash
set -euo pipefail

REGION="us-west-2"
VPC_CIDR="10.0.0.0/16"
SUBNET_CIDR="10.0.1.0/24"
AZ="us-west-2a"

# Create VPC
VPC_ID=$(aws ec2 create-vpc \
    --region $REGION \
    --cidr-block $VPC_CIDR \
    --query 'Vpc.VpcId' \
    --output text)

# Enable DNS support + hostnames
aws ec2 modify-vpc-attribute --region $REGION --vpc-id $VPC_ID --enable-dns-support "{\"Value\":true}"
aws ec2 modify-vpc-attribute --region $REGION --vpc-id $VPC_ID --enable-dns-hostnames "{\"Value\":true}"

# Create Subnet
SUBNET_ID=$(aws ec2 create-subnet \
    --region $REGION \
    --vpc-id $VPC_ID \
    --cidr-block $SUBNET_CIDR \
    --availability-zone $AZ \
    --query 'Subnet.SubnetId' \
    --output text)

# Map public IPs automatically
aws ec2 modify-subnet-attribute --region $REGION --subnet-id $SUBNET_ID --map-public-ip-on-launch

# Create Internet Gateway
IGW_ID=$(aws ec2 create-internet-gateway \
    --region $REGION \
    --query 'InternetGateway.InternetGatewayId' \
    --output text)

aws ec2 attach-internet-gateway --region $REGION --vpc-id $VPC_ID --internet-gateway-id $IGW_ID

# Create Route Table
ROUTE_TABLE_ID=$(aws ec2 create-route-table \
    --region $REGION \
    --vpc-id $VPC_ID \
    --query 'RouteTable.RouteTableId' \
    --output text)

aws ec2 create-route \
    --region $REGION \
    --route-table-id $ROUTE_TABLE_ID \
    --destination-cidr-block 0.0.0.0/0 \
    --gateway-id $IGW_ID

aws ec2 associate-route-table --region $REGION --subnet-id $SUBNET_ID --route-table-id $ROUTE_TABLE_ID

# Save data for Script 4
cat > infrastructure_data <<EOF
VPC_ID=$VPC_ID
SUBNET_ID=$SUBNET_ID
IGW_ID=$IGW_ID
ROUTE_TABLE_ID=$ROUTE_TABLE_ID
REGION=$REGION
EOF
