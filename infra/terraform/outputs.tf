output "vpc_id" {
  value = aws_vpc.main.id
}

output "public_subnet_id" {
  value = aws_subnet.public.id
}

output "security_group_id" {
  value = aws_security_group.app.id
}
output "instance_profile_name" {
  value = aws_iam_instance_profile.ec2.name
}
output "log_group_name" {
  value = aws_cloudwatch_log_group.containers.name
}
output "ubuntu_ami_id" {
  value = data.aws_ssm_parameter.ubuntu_ami.insecure_value
}
output "instance_id" {
  value = aws_instance.app.id
}