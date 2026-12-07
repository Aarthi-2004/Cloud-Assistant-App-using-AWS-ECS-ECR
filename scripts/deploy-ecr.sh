#!/bin/sh
set -eu
REGION=${AWS_REGION:-ap-south-1}; REPO=${ECR_REPOSITORY:-cloudsphere}; CLUSTER=${ECS_CLUSTER:-cloudsphere-cluster}; SERVICE=${ECS_SERVICE:-cloudsphere-service}; ACCOUNT=$(aws sts get-caller-identity --query Account --output text); REGISTRY=$ACCOUNT.dkr.ecr.$REGION.amazonaws.com
aws ecr get-login-password --region $REGION | docker login --username AWS --password-stdin $REGISTRY
docker build -t $REPO:latest .
docker tag $REPO:latest $REGISTRY/$REPO:latest
docker push $REGISTRY/$REPO:latest
aws ecs update-service --cluster $CLUSTER --service $SERVICE --force-new-deployment --region $REGION
