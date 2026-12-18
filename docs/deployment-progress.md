# PixelQ V2.0: temporary AWS demo (progress)

Goal: deploy the existing PixelQ images to one EC2 server with Terraform, run it for about 3 days, watch it in CloudWatch, then destroy everything. This is not a permanent service.

Rule: no `terraform apply` or `terraform destroy` without the owner's approval.

## Decisions

- Region us-east-1 (N. Virginia). Terraform code lives in `infra/terraform/`.
- One EC2 instance, Ubuntu 24.04 x86, 30 GB encrypted gp3. Size: t3.medium, kept as a variable.
- New small VPC with one public subnet and an internet gateway. No NAT, ALB, ECS, RDS, SQS or CloudFront.
- Access: port 80 from my IP only, plus an SSM Session Manager tunnel. No SSH.
- Monitoring: CloudWatch only (awslogs driver for container logs, agent for memory and disk).
- Images come from ECR Public, pinned by full commit SHA.
- Remote state in an S3 bucket made by hand, with a lockfile.
- Tags: Project=PixelQ, Environment=demo, ManagedBy=Terraform.

## Day 1 checklist

- [x] .gitignore rules for Terraform (commit ee6e490)
- [x] docs/deployment-progress.md
- [x] AWS budget alerts (two budgets, email only)
- [x] IAM user for Terraform with a limited policy
- [x] CLI profile for that user
- [x] S3 state bucket (us-east-1, versioning on)
- [x] session-manager-plugin installed
- [x] versions.tf, providers.tf, backend.tf, then init, validate and plan ("No changes")

## Command log

- 2026-12-10, WSL: `git switch -c infra/aws-demo` (branch created)
- 2026-12-10, WSL: `git push -u origin infra/aws-demo` (first push)
- 2026-12-10, console: budgets pixelq-demo-monthly (10 USD, Credit excluded) and pixelq-real-money (1 USD, credits counted), email alerts only
- 2026-12-13, console: created IAM user pixelq-terraform (no console access) with pixelq-terraform-policy, limited to us-east-1 and names pixelq-demo-*
- 2026-12-13, WSL: `aws configure --profile pixelq-terraform` (region us-east-1). Checks passed: sts works, no EC2 servers in us-east-1, DynamoDB access denied as expected
- 2026-12-13, console: S3 state bucket in us-east-1 (versioning on, public access blocked, SSE-S3)
- 2026-12-13, WSL: installed session-manager-plugin 1.2.896.0
- 2026-12-13, WSL, infra/terraform: terraform fmt, init, validate, plan. Backend and lock work, plan says "No changes"
- 2026-12-14, infra/terraform: variables.tf, network.tf, security.tf, outputs.tf written; plan 7 to add; applied with a saved plan (day2.tfplan). VPC, public subnet, internet gateway, route table, security group (no inbound, all outbound).
- 2026-12-15, infra/terraform: data.tf, iam.tf, monitoring.tf, terraform.tfvars.example; plan 7 to add, 0 to change, 0 to destroy; applied with a saved plan (day3.tfplan). Ubuntu 24.04 AMI lookup, IAM role + instance profile, CloudWatch log group, SNS topic + email subscription.

## Problems and open questions

- Memory is tight: the README asks for about 2 GB free. Check the memory graph in CloudWatch.
- Port 80 needs a new `docker-compose.aws.yml` (image: instead of build:).
- Budget check: pixelq-demo-monthly should show real (pre-credit) spend once the server runs, and pixelq-real-money should stay near 0.
- Naming rule: everything Terraform creates must be named pixelq-demo-* (log groups /pixelq-demo/*), because the IAM policy only allows those names.
- terraform init took about 6 minutes (provider download). Later runs should be faster.

## Day 2 checklist

- [x] Network files (VPC, public subnet, internet gateway, route table, security group) — spec, plan, and apply (day2.tfplan)


## Day 3 checklist

- [x] Ubuntu 24.04 AMI lookup, IAM role + instance profile, CloudWatch log group, SNS topic + email subscription — plan and apply (day3.tfplan)

- Server (pixelq-demo-app, t3.medium, us-east-1) started: 2026-12-18 11:51 UTC (16:51 PKT).
- Planned destroy: 2026-12-21 around 11:51 UTC (16:51 PKT).
- Images pinned to commit 4de47dbb5b365c5e9353b280ceb9cfb3a765cfd7. All 5 containers healthy; app tested through the SSM tunnel (local port 8081); container logs in CloudWatch; three alarms (status check, memory, disk) are OK.

## Cleanup at the end (by hand, Terraform does not remove these)
- terraform destroy (server, alarms, role, log group, topic, network)
- IAM policy pixelq-demo-ssm-access
- IAM user pixelq-terraform: access key, policy pixelq-terraform-policy, then the user; remove the local CLI profile
- S3 state bucket (empty it first, versioning is on)