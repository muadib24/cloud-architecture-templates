output "sns_topic_arn" {
  description = "ARN of the SNS topic for cost alerts"
  value       = aws_sns_topic.cost_alerts.arn
}

output "sns_topic_name" {
  description = "Name of the SNS topic for cost alerts"
  value       = aws_sns_topic.cost_alerts.name
}

output "monthly_budget_id" {
  description = "ID of the monthly cost budget"
  value       = aws_budgets_budget.monthly.id
}

output "billing_alarm_arn" {
  description = "ARN of the billing threshold CloudWatch alarm"
  value       = aws_cloudwatch_metric_alarm.billing_threshold.arn
}

output "anomaly_alarm_arn" {
  description = "ARN of the billing anomaly detection CloudWatch alarm"
  value       = var.enable_anomaly_detection ? aws_cloudwatch_metric_alarm.billing_anomaly[0].arn : null
}
