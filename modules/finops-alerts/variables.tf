variable "project_name" {
  description = "Name of the project, used in resource naming and tagging"
  type        = string
}

variable "environment" {
  description = "Deployment environment (e.g. production, staging, development)"
  type        = string
  default     = "production"
}

variable "monthly_budget_amount" {
  description = "Monthly budget limit in the specified currency"
  type        = number
}

variable "budget_currency" {
  description = "Currency for budget amounts (e.g. USD, EUR)"
  type        = string
  default     = "USD"
}

variable "budget_alert_thresholds" {
  description = "List of percentage thresholds that trigger budget alerts"
  type        = list(number)
  default     = [50, 80, 100, 120]
}

variable "notification_emails" {
  description = "Email addresses to receive cost alert notifications"
  type        = list(string)
}

variable "service_budgets" {
  description = "Per-service budget limits (map of service key to config)"
  type = map(object({
    service_name = string
    limit        = number
  }))
  default = {}
}

variable "enable_anomaly_detection" {
  description = "Enable CloudWatch anomaly detection for billing metrics"
  type        = bool
  default     = true
}

variable "anomaly_detection_band" {
  description = "Width of the anomaly detection band (standard deviations)"
  type        = number
  default     = 2
}

variable "tags" {
  description = "Additional tags to apply to all resources"
  type        = map(string)
  default     = {}
}
