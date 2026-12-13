# ---------- GuardDuty (opt-in) ----------
# The toggle and its wiring live together so GuardDuty can be switched on in one place.
variable "enable_guardduty" {
  description = "Deploy the GuardDuty module (threat detection with S3, Kubernetes and malware protection)"
  type        = bool
  default     = false
}

module "guardduty" {
  source = "./modules/guardduty"
  count  = var.enable_guardduty ? 1 : 0

  tags = { Name = "${var.name}-guardduty" }
}
