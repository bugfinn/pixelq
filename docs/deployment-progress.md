# PixelQ V2.0: temporary AWS demo (finished)

Goal: deploy the existing PixelQ images to one EC2 server with Terraform, run it for about 3 days, watch it in CloudWatch, then destroy everything.

Status: finished. Server started 2026-12-18 11:51 UTC, destroyed 2026-12-21 15:05:57 UTC (18 Terraform resources).

## What was built

- Region us-east-1. Terraform code in `infra/terraform/`, remote state in S3 with a lockfile.
- One EC2 t3.medium, Ubuntu 24.04, 30 GB encrypted gp3, IMDSv2, standard CPU credits.
- New VPC, one public subnet, internet gateway. No NAT, ALB, ECS, RDS, SQS or CloudFront.
- No inbound ports. Access through an SSM Session Manager tunnel. No SSH.
- Images from ECR Public, pinned to commit 4de47dbb5b365c5e9353b280ceb9cfb3a765cfd7.
- CloudWatch: container logs, memory and disk from the agent, 3 alarms with SNS email.

## Steps

- [x] Day 1: Git rules, budgets, limited IAM user, state bucket, backend and provider files
- [x] Day 2: network and security group
- [x] Day 3: AMI lookup, IAM role, log group, SNS topic
- [x] Day 4: compose override, EC2 server, first-boot script, alarms
- [x] Observation, small usage test, destroy, manual cleanup

## Results

- Alarms: all 3 OK at every daily check.
- Idle: CPU about 4 %, memory about 14 % at the start (highest read about 17 %), disk 14.65 % rising to 14.79 %.
- Highest CPU: 51.3 % on 2026-12-19 around 06:30 UTC with no users, very likely automatic package updates (apt history matches the time).
- CPU credits: from 0 at launch to the 576 cap in about 30 hours, no visible dip.
- Small usage test with friends: 17 uploads, 66 requests, no real 429 responses, CPU about 10 %, memory about 16 %. Slowest response 49.6 s.
- Cost: $3.51 USD before credits, $0.00 USD paid.

## Problems and fixes

- CI failed on new CVEs: upgraded OS packages in the Dockerfiles, moved to nginx/nginx-unprivileged, builds are now fresh, added a weekly run and Dependabot.
- The admin user had no SSM rights: added a small temporary policy for the tunnel.
- Disk alarm: the metric is named `disk_used_percent`, not `used_percent`.
- Terraform must be run inside `infra/terraform/`.

## Open items

- The budget that excludes credits still showed 0.00. Cause not determined (filter or data delay).
- Upload expiry behaviour not verified.
- Cause of the slow responses not verified (probably the long network path).

## Left in place on purpose

- Two AWS budgets, the images in ECR Public, the weekly CI run and Dependabot.