#!/usr/bin/env bash
set -euo pipefail


# Variables

region="us-west-2"
key_name="bcitkey"
instance_type="t2.micro"
sg_name="LabSecurityGroup"
tag_name="LabDebian"

# Load VPC and subnet from previous script
source ./infrastructure_data  # defines vpc_id and subnet_id

echo "Fetching latest Debian AMI..."
debian_ami=$(aws ec2 describe-images \
  --owners "136693071363" \
  --filters 'Name=name,Values=debian-*-amd64-*' 'Name=architecture,Values=x86_64' 'Name=virtualization-type,Values=hvm' \
  --query 'Images | sort_by(@, &CreationDate) | [-1].ImageId' \
  --output text --region "$region")
echo "Using AMI: $debian_ami"


# Create or get Security Group

existing_sg=$(aws ec2 describe-security-groups \
  --filters "Name=group-name,Values=$sg_name" "Name=vpc-id,Values=$vpc_id" \
  --query 'SecurityGroups[0].GroupId' --output text --region "$region")

if [ "$existing_sg" = "None" ]; then
  echo "Creating security group $sg_name..."
  security_group_id=$(aws ec2 create-security-group \
    --group-name "$sg_name" \
    --description "Allow SSH and HTTP" \
    --vpc-id "$vpc_id" \
    --query 'GroupId' --output text --region "$region")
  
  # Allow SSH and HTTP
  aws ec2 authorize-security-group-ingress --group-id "$security_group_id" --protocol tcp --port 22 --cidr 0.0.0.0/0 --region "$region"
  aws ec2 authorize-security-group-ingress --group-id "$security_group_id" --protocol tcp --port 80 --cidr 0.0.0.0/0 --region "$region"
else
  echo "Using existing security group $sg_name ($existing_sg)"
  security_group_id="$existing_sg"
fi


# Launch EC2 instance
echo "Launching EC2 instance..."
instance_id=$(aws ec2 run-instances \
  --image-id "$debian_ami" \
  --instance-type "$instance_type" \
  --key-name "$key_name" \
  --security-group-ids "$security_group_id" \
  --subnet-id "$subnet_id" \
  --tag-specifications "ResourceType=instance,Tags=[{Key=Name,Value=$tag_name}]" \
  --query 'Instances[0].InstanceId' \
  --output text \
  --region "$region")

echo "Waiting for instance $instance_id to run..."
aws ec2 wait instance-running --in
