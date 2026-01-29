# Docker Instructions

## Overview
This document provides instructions for building and running the containerized Node.js application.

## Application Details
- **Application Type:** Simple Node.js HTTP Server
- **Port:** 3000
- **Response:** Returns "Hello World!" to all HTTP requests

## Prerequisites
- Docker installed on your system
- Docker daemon running

## Building the Docker Image

To build the Docker image, run the following command from the repository root:

```bash
docker build -t simple-nodejs-app:latest .
```

## Running the Container

### Basic Run Command
To start the container and expose port 3000:

```bash
docker run -d -p 3000:3000 --name simple-nodejs-app simple-nodejs-app:latest
```

### Command Explanation
- `-d`: Run container in detached mode (background)
- `-p 3000:3000`: Map port 3000 from container to host port 3000
- `--name simple-nodejs-app`: Assign a name to the container
- `simple-nodejs-app:latest`: The image name and tag

### Alternative: Run with Different Host Port
If port 3000 is already in use on your host, you can map to a different port:

```bash
docker run -d -p 8080:3000 --name simple-nodejs-app simple-nodejs-app:latest
```

This maps container port 3000 to host port 8080.

## Testing the Application

Once the container is running, test it using one of these methods:

### Using curl
```bash
curl http://localhost:3000
```

### Using a Web Browser
Open your browser and navigate to:
```
http://localhost:3000
```

### Expected Response
```
Hello World!
```

## Container Management

### View Running Containers
```bash
docker ps
```

### View Container Logs
```bash
docker logs simple-nodejs-app
```

### Follow Container Logs (real-time)
```bash
docker logs -f simple-nodejs-app
```

### Stop the Container
```bash
docker stop simple-nodejs-app
```

### Start a Stopped Container
```bash
docker start simple-nodejs-app
```

### Remove the Container
```bash
docker rm simple-nodejs-app
```

### Remove the Container (force stop and remove)
```bash
docker rm -f simple-nodejs-app
```

## Image Management

### List Docker Images
```bash
docker images
```

### Remove the Image
```bash
docker rmi simple-nodejs-app:latest
```

## Dockerfile Details

The Dockerfile includes the following optimizations:
- **Base Image:** Amazon Linux 2023 (`public.ecr.aws/amazonlinux/amazonlinux:2023`)
- **Node.js Version:** 18.x (installed via DNF package manager)
- **Security:** Runs as non-root user (`appuser`)
- **Port:** Exposes port 3000
- **Working Directory:** `/app`

## Troubleshooting

### Port Already in Use
If you see an error like "port is already allocated":
1. Check what's using the port: `lsof -i :3000` (on Linux/Mac) or `netstat -ano | findstr :3000` (on Windows)
2. Stop the conflicting service or use a different host port

### Container Exits Immediately
Check the logs to see why:
```bash
docker logs simple-nodejs-app
```

### Cannot Connect to Application
1. Verify the container is running: `docker ps`
2. Check the logs: `docker logs simple-nodejs-app`
3. Ensure port mapping is correct: `docker port simple-nodejs-app`

## Additional Information

### Modified Files
The following change was made to support containerization:
- **index.js**: Changed hostname from `127.0.0.1` to `0.0.0.0` to allow external connections to the container

### Security Features
- Application runs as non-root user (`appuser`)
- Minimal base image (Amazon Linux 2023)
- Only necessary dependencies installed
- No sensitive data in the image

## Deployment to AWS ECS

Deployment templates have been generated for both CloudFormation and Terraform. Choose the Infrastructure as Code (IaC) tool that best fits your needs.

### CloudFormation Deployment

CloudFormation templates are located in the `cloudformation-templates/` directory.

#### Prerequisites
1. AWS CLI configured with appropriate credentials
2. Existing VPC with private subnets (and public subnets if enabling public access)
3. Container image pushed to Amazon ECR
4. Route table IDs for your private subnets (required for ECR access)

#### Quick Start

1. **Review and customize parameters** in `cloudformation-templates/parameters.json`

2. **Deploy the stack:**
```bash
aws cloudformation deploy \
  --template-file cloudformation-templates/simple-nodejs-app-ecs-infrastructure.json \
  --stack-name simple-nodejs-app-ecs \
  --capabilities CAPABILITY_NAMED_IAM \
  --parameter-overrides \
    ImageUri=<YOUR_ECR_REPOSITORY_URI> \
    ImageTag=aws_transform_647f4 \
    VpcId=<YOUR_VPC_ID> \
    PrivateSubnetIds=<SUBNET_1>,<SUBNET_2> \
    RouteTableIds=<ROUTE_TABLE_1>,<ROUTE_TABLE_2> \
    TaskCpu=256 \
    TaskMemory=512
```

#### Parameter Selection Guide

**Required Parameters:**
- `ImageUri`: Your ECR repository URI (e.g., `891235375530.dkr.ecr.us-east-1.amazonaws.com/atx-container-repo`)
- `ImageTag`: Docker image tag (use `aws_transform_647f4` for the built image)
- `VpcId`: Your VPC ID (e.g., `vpc-12345678`)
- `PrivateSubnetIds`: Comma-separated list of private subnet IDs (e.g., `subnet-123,subnet-456`)
- `RouteTableIds`: Comma-separated list of route table IDs for your private subnets

**Recommended Settings for This Application:**
- `TaskCpu`: `256` (0.25 vCPU) - Sufficient for this lightweight Node.js app
- `TaskMemory`: `512` (512 MB) - Adequate memory for the simple HTTP server
- `ContainerPort`: `3000` (default) - Matches the application's listening port
- `DesiredCount`: `1` (default) - Start with one task, scale as needed

**Optional Parameters:**
- `CreateALB`: Set to `true` to create an Application Load Balancer
- `EnableALBPublicAccess`: Set to `true` to make the ALB internet-facing (requires `CreateALB=true`)
- `PublicSubnetIds`: Required if `EnableALBPublicAccess=true`
- `SSLCertificateArn`: ARN of ACM certificate for HTTPS (required if `CreateALB=true`)

3. **Monitor deployment:**
```bash
aws cloudformation describe-stacks --stack-name simple-nodejs-app-ecs
```

4. **Access your application:**
   - **Private deployment (default)**: Access via VPC resources
   - **Public deployment**: Get the Load Balancer DNS:
   ```bash
   aws cloudformation describe-stacks \
     --stack-name simple-nodejs-app-ecs \
     --query 'Stacks[0].Outputs[?OutputKey==`LoadBalancerDNS`].OutputValue' \
     --output text
   ```

For detailed CloudFormation instructions, see `cloudformation-templates/README.md`

### Terraform Deployment

Terraform configuration files are located in the `terraform/` directory.

#### Prerequisites
1. Terraform installed (version 1.0 or higher)
2. AWS CLI configured with appropriate credentials
3. Existing VPC with private subnets
4. Container image pushed to Amazon ECR

#### Quick Start

1. **Navigate to the terraform directory:**
```bash
cd terraform
```

2. **Copy and customize the variables file:**
```bash
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your values
```

3. **Initialize Terraform:**
```bash
terraform init
```

4. **Review the execution plan:**
```bash
terraform plan
```

5. **Apply the configuration:**
```bash
terraform apply
```

6. **Access outputs:**
```bash
terraform output
```

For detailed Terraform instructions, see `terraform/README.md`

### Architecture Overview

Both deployment options create a **secure-by-default** ECS infrastructure with:
- ECS Service running on AWS Fargate
- Security Groups with least-privilege access
- CloudWatch Log Group with KMS encryption
- VPC Endpoints for secure AWS service access (ECR, CloudWatch Logs, S3)
- Optional Application Load Balancer (public or internal)
- S3 bucket for ALB access logs (if public access enabled)

### Next Steps After Deployment

1. **Monitor your application:**
   - View logs in CloudWatch Logs
   - Monitor ECS service health in the ECS console
   - Check ALB target health (if using ALB)

2. **Scale your application:**
   - Update `DesiredCount` parameter to run multiple tasks
   - Configure auto-scaling based on CPU/memory metrics

3. **Set up CI/CD:**
   - Integrate with AWS CodePipeline for automated deployments
   - Use the generated templates as part of your deployment pipeline
