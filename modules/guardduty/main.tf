# ---------- Configuration ----------
variable "finding_publishing_frequency" {
  description = "How often GuardDuty publishes findings: FIFTEEN_MINUTES, ONE_HOUR or SIX_HOURS"
  type        = string
  default     = "FIFTEEN_MINUTES"

  validation {
    condition     = contains(["FIFTEEN_MINUTES", "ONE_HOUR", "SIX_HOURS"], var.finding_publishing_frequency)
    error_message = "finding_publishing_frequency must be FIFTEEN_MINUTES, ONE_HOUR or SIX_HOURS."
  }
}

variable "enable_s3_protection" {
  description = "Turn on GuardDuty S3 Protection (data event monitoring for S3 buckets)"
  type        = bool
  default     = true
}

variable "enable_kubernetes_audit_logs" {
  description = "Turn on GuardDuty Kubernetes audit log monitoring"
  type        = bool
  default     = true
}

variable "enable_malware_protection" {
  description = "Turn on GuardDuty malware protection (EBS volume scan on findings)"
  type        = bool
  default     = true
}

variable "tags" {
  description = "Tags applied to the GuardDuty detector"
  type        = map(string)
  default     = {}
}

# ---------- Detector ----------
resource "aws_guardduty_detector" "this" {
  #checkov:skip=CKV2_AWS_3:This module enables GuardDuty in one account; organization-wide delegated administration is an AWS Organizations concern and needs an org account to configure.
  enable                       = true
  finding_publishing_frequency = var.finding_publishing_frequency
  tags                         = var.tags

  datasources {
    s3_logs {
      enable = var.enable_s3_protection
    }

    kubernetes {
      audit_logs {
        enable = var.enable_kubernetes_audit_logs
      }
    }

    malware_protection {
      scan_ec2_instance_with_findings {
        ebs_volumes {
          enable = var.enable_malware_protection
        }
      }
    }
  }
}
