pipeline {
 agent any
 environment { AWS_DEFAULT_REGION='ap-south-1'; ECR_REPOSITORY='cloudsphere'; ECS_CLUSTER='cloudsphere-cluster'; ECS_SERVICE='cloudsphere-service'; IMAGE_TAG="${BUILD_NUMBER}" }
 stages {
  stage('Checkout'){steps{checkout scm}}
  stage('Test'){steps{sh 'npm install && npm test'}}
  stage('Build'){steps{sh 'docker build -t $ECR_REPOSITORY:$IMAGE_TAG .'}}
  stage('Push and Deploy'){steps{withCredentials([[$class:'AmazonWebServicesCredentialsBinding',credentialsId:'aws-jenkins-credentials']]){sh 'ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text); REGISTRY=$ACCOUNT_ID.dkr.ecr.$AWS_DEFAULT_REGION.amazonaws.com; aws ecr get-login-password --region $AWS_DEFAULT_REGION | docker login --username AWS --password-stdin $REGISTRY; docker tag $ECR_REPOSITORY:$IMAGE_TAG $REGISTRY/$ECR_REPOSITORY:$IMAGE_TAG; docker push $REGISTRY/$ECR_REPOSITORY:$IMAGE_TAG; aws ecs update-service --cluster $ECS_CLUSTER --service $ECS_SERVICE --force-new-deployment --region $AWS_DEFAULT_REGION'}}}
 }
 post {always{sh 'docker image prune -f || true'}}
}
