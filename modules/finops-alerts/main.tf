terraform {
  required_version = ">= 1.5"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

locals {
  common_tags = merge(var.tags, {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "terraform"
    Module      = "finops-alerts"
  })
}

# ------------------------------------------------------------------------------
# SNS Topic for Cost Notifications
# ------------------------------------------------------------------------------

resource "aws_sns_topic" "cost_alerts" {
  name = "${var.project_name}-${var.environment}-cost-alerts"
  tags = local.common_tags
}

resource "aws_sns_topic_subscription" "email" {
  count = length(var.notification_emails)

  topic_arn = aws_sns_topic.cost_alerts.arn
  protocol  = "email"
  endpoint  = var.notification_emails[count.index]
}

resource "aws_sns_topic_policy" "cost_alerts" {
  arn = aws_sns_topic.cost_alerts.arn

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowBudgetPublish"
        Effect = "Allow"
        Principal = {
          Service = "budgets.amazonaws.com"
        }
        Action   = "SNS:Publish"
        Resource = aws_sns_topic.cost_alerts.arn
      },
      {
        Sid    = "AllowCloudWatchPublish"
        Effect = "Allow"
        Principal = {
          Service = "cloudwatch.amazonaws.com"
        }
        Action   = "SNS:Publish"
        Resource = aws_sns_topic.cost_alerts.arn
      }
    ]
  })
}

# ------------------------------------------------------------------------------
# AWS Budget — Monthly Spend Limit
# ------------------------------------------------------------------------------

resource "aws_budgets_budget" "monthly" {
  name         = "${var.project_name}-${var.environment}-monthly-budget"
  budget_type  = "COST"
  limit_amount = tostring(var.monthly_budget_amount)
  limit_unit   = var.budget_currency
  time_unit    = "MONTHLY"

  dynamic "notification" {
    for_each = var.budget_alert_thresholds
    content {
      comparison_operator        = "GREATER_THAN"
      threshold                  = notification.value
      threshold_type             = "PERCENTAGE"
      notification_type          = notification.value >= 100 ? "ACTUAL" : "FORECASTED"
      subscriber_sns_topic_arns  = [aws_sns_topic.cost_alerts.arn]
    }
  }

  cost_filter {
    name   = "TagKeyValue"
    values = ["user:Project$${var.project_name}"]
  }

  tags = local.common_tags
}

# ------------------------------------------------------------------------------
# AWS Budget — Per-Service Budget (optional)
# ------------------------------------------------------------------------------

resource "aws_budgets_budget" "per_service" {
  for_each = var.service_budgets

  name         = "${var.project_name}-${var.environment}-${each.key}-budget"
  budget_type  = "COST"
  limit_amount = tostring(each.value.limit)
  limit_unit   = var.budget_currency
  time_unit    = "MONTHLY"

  notification {
    comparison_operator        = "GREATER_THAN"
    threshold                  = 80
    threshold_type             = "PERCENTAGE"
    notification_type          = "FORECASTED"
    subscriber_sns_topic_arns  = [aws_sns_topic.cost_alerts.arn]
  }

  notification {
    comparison_operator        = "GREATER_THAN"
    threshold                  = 100
    threshold_type             = "PERCENTAGE"
    notification_type          = "ACTUAL"
    subscriber_sns_topic_arns  = [aws_sns_topic.cost_alerts.arn]
  }

  cost_filter {
    name   = "Service"
    values = [each.value.service_name]
  }

  tags = local.common_tags
}

# ------------------------------------------------------------------------------
# CloudWatch Anomaly Detection — Billing
# ------------------------------------------------------------------------------

resource "aws_cloudwatch_metric_alarm" "billing_anomaly" {
  count = var.enable_anomaly_detection ? 1 : 0

  alarm_name          = "${var.project_name}-${var.environment}-billing-anomaly"
  alarm_description   = "Alert when estimated charges exceed the anomaly detection band"
  comparison_operator = "GreaterThanUpperThreshold"
  evaluation_periods  = 1
  threshold_metric_id = "ad1"
  treat_missing_data  = "notBreaching"

  metric_query {
    id          = "m1"
    return_data = true

    metric {
      metric_name = "EstimatedCharges"
      namespace   = "AWS/Billing"
      period      = 21600
      stat        = "Maximum"

      dimensions = {
        Currency = var.budget_currency
      }
    }
  }

  metric_query {
    id          = "ad1"
    expression  = "ANOMALY_DETECTION_BAND(m1, ${var.anomaly_detection_band})"
    label       = "EstimatedCharges (expected)"
    return_data = true
  }

  alarm_actions = [aws_sns_topic.cost_alerts.arn]
  ok_actions    = [aws_sns_topic.cost_alerts.arn]

  tags = local.common_tags
}

# ------------------------------------------------------------------------------
# CloudWatch Alarm — Absolute Spend Threshold
# ------------------------------------------------------------------------------

resource "aws_cloudwatch_metric_alarm" "billing_threshold" {
  alarm_name          = "${var.project_name}-${var.environment}-billing-threshold"
  alarm_description   = "Alert when estimated charges exceed ${var.monthly_budget_amount} ${var.budget_currency}"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "EstimatedCharges"
  namespace           = "AWS/Billing"
  period              = 21600
  statistic           = "Maximum"
  threshold           = var.monthly_budget_amount
  treat_missing_data  = "notBreaching"

  dimensions = {
    Currency = var.budget_currency
  }

  alarm_actions = [aws_sns_topic.cost_alerts.arn]
  ok_actions    = [aws_sns_topic.cost_alerts.arn]

  tags = local.common_tags
}
