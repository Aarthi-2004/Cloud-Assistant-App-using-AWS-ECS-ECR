# CloudSphere — AWS Cloud Assistant

A responsive Node.js chat app for AWS and DevOps learning. It includes built-in explanations for EC2, S3, VPC, IAM, ECS, ECR, RDS, Lambda, CloudWatch, ALB, Docker, Jenkins, Terraform, Kubernetes and Linux. Optional generative answers use Amazon Bedrock Converse API.

## Local run
Requires Node.js 20+.
```bash
cp .env.example .env
npm install
npm test
npm start
```
Open http://localhost:3000. Without `BEDROCK_MODEL_ID`, built-in topic answers work without AWS credentials.

## Docker
```bash
docker build -t cloudsphere .
docker run --rm -p 3000:3000 cloudsphere
```

## ECR/ECS deployment
1. Create an ECR repository named `cloudsphere` (or use the Terraform module below).
2. Authenticate Docker: `aws ecr get-login-password --region ap-south-1 | docker login --username AWS --password-stdin ACCOUNT_ID.dkr.ecr.ap-south-1.amazonaws.com`
3. Build, tag and push: `docker build -t cloudsphere .`; `docker tag cloudsphere:latest ACCOUNT_ID.dkr.ecr.ap-south-1.amazonaws.com/cloudsphere:latest`; `docker push ACCOUNT_ID.dkr.ecr.ap-south-1.amazonaws.com/cloudsphere:latest`.
4. Create an ECS Fargate task definition and service behind an ALB, port 3000, health path `/health`; then update the service after each push.

The included `terraform/` provisions ECR, VPC subnets, ALB, ECS cluster, task/execution roles, Fargate service and CloudWatch logs. Run `terraform init`, `terraform validate`, `terraform plan`, then `terraform apply` from that directory. Push the image after creating ECR, then force a new ECS deployment. The sample uses public subnets with public task IPs to avoid NAT Gateway charges; for production, use private task subnets, NAT or VPC endpoints, HTTPS/ACM, WAF, autoscaling, alarms and remote state.

## Bedrock mode
Set `BEDROCK_MODEL_ID` to a model available to your account and region. Grant the ECS task role `bedrock:InvokeModel`. The app uses the task role automatically; do not hardcode AWS keys. Bedrock model access and usage charges may apply.

## Endpoints
`GET /health`, `GET /api/status`, `POST /api/chat` with JSON `{ "question": "What is Amazon VPC?" }`.

Never commit credentials, `.env`, Terraform state or secret tfvars. Review AWS charges and security settings before production deployment.
