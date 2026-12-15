resource "aws_cloudwatch_log_group" "containers" {
  name              = "/pixelq-demo/containers"
  retention_in_days = 7
}

resource "aws_sns_topic" "alerts" {
  name = "pixelq-demo-alerts"
}

resource "aws_sns_topic_subscription" "email" {
  topic_arn = aws_sns_topic.alerts.arn
  protocol  = "email"
  endpoint  = var.alert_email
}