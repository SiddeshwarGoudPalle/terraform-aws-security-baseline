# GuardDuty module

Enables Amazon GuardDuty in the account with the protections a cloud security
baseline should not run without:

- S3 Protection: monitors S3 data events for suspicious access
- Kubernetes audit log monitoring
- Malware protection: EBS volume scan on findings
- Findings published every 15 minutes by default

## Usage

```hcl
module "guardduty" {
  source = "./modules/guardduty"

  finding_publishing_frequency = "FIFTEEN_MINUTES"
  enable_s3_protection         = true
  enable_kubernetes_audit_logs = true
  enable_malware_protection    = true

  tags = { Name = "sec-baseline-guardduty" }
}
```

The root module wires this behind `enable_guardduty` (default `false`, because
GuardDuty is billed per GB of analysed events):

```hcl
module "guardduty" {
  source = "./modules/guardduty"
  count  = var.enable_guardduty ? 1 : 0
}
```

## Inputs

| Name | Description | Type | Default |
| --- | --- | --- | --- |
| finding_publishing_frequency | FIFTEEN_MINUTES, ONE_HOUR or SIX_HOURS | string | FIFTEEN_MINUTES |
| enable_s3_protection | S3 data event monitoring | bool | true |
| enable_kubernetes_audit_logs | Kubernetes audit log monitoring | bool | true |
| enable_malware_protection | EBS volume malware scan | bool | true |
| tags | Tags applied to the detector | map(string) | {} |

## Outputs

| Name | Description |
| --- | --- |
| detector_id | ID of the GuardDuty detector |
| detector_arn | ARN of the GuardDuty detector |

## Notes

GuardDuty has a 30-day free trial per account. After that it is billed on the
volume of events analysed, so the root module keeps it opt-in.

Organization-wide delegated administration (`aws_guardduty_organization_configuration`)
is deliberately not handled here; that belongs to the AWS Organizations layer.
