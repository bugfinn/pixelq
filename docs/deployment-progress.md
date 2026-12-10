# PixelQ V2.0: temporary AWS demo (progress)

Goal: deploy the existing PixelQ images to one EC2 server with Terraform, run it for about 3 days, watch it in CloudWatch, then destroy everything. This is not a permanent service.

Rule: no `terraform apply` or `terraform destroy` without the owner's approval.

## Decisions

- Region ap-south-1 (Mumbai). Terraform code lives in `infra/terraform/`.
- One EC2 instance, Ubuntu 24.04 x86, 30 GB encrypted gp3. Size: t3.medium (proposed), kept as a variable.
- New small VPC with one public subnet and an internet gateway. No NAT, ALB, ECS, RDS, SQS or CloudFront.
- Access: port 80 from my IP only, plus an SSM Session Manager tunnel. No SSH.
- Monitoring: CloudWatch only (awslogs driver for container logs, agent for memory and disk).
- Images come from ECR Public, pinned by full commit SHA.
- Remote state in an S3 bucket made by hand, with a lockfile.
- Tags: Project=PixelQ, Environment=demo, ManagedBy=Terraform.

## Day 1 checklist

- [x] .gitignore rules for Terraform (commit ee6e490)
- [ ] docs/deployment-progress.md
- [ ] AWS budget alerts
- [ ] IAM user for Terraform with a limited policy
- [ ] CLI profile for that user
- [ ] S3 state bucket
- [ ] session-manager-plugin installed
- [ ] versions.tf, providers.tf, backend.tf, then init and validate

## Command log

- 2026-12-10, WSL: `git switch -c infra/aws-demo` (branch created)
- 2026-12-10, WSL: `git push -u origin infra/aws-demo` (first push)

## Problems and open questions

- Memory is tight: the README asks for about 2 GB free. Check the memory graph in CloudWatch.
- Port 80 needs a new `docker-compose.aws.yml` (image: instead of build:).