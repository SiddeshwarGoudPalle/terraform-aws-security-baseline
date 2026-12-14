# terraform-aws-security-baseline

[![Terraform CI](https://github.com/SiddeshwarGoudPalle/terraform-aws-security-baseline/actions/workflows/terraform.yml/badge.svg)](https://github.com/SiddeshwarGoudPalle/terraform-aws-security-baseline/actions/workflows/terraform.yml)

A small Terraform configuration that applies a basic security baseline to an AWS account: logging you can trust, encryption by default, and no public access by accident.

## What it creates

- **VPC** with an empty default security group (deny all) and VPC flow logs to CloudWatch (365-day retention)
- **Customer managed KMS key** (rotating) that encrypts CloudTrail, both log groups and the trail bucket
- **Multi-region CloudTrail** with log file validation, delivering to a private, versioned, KMS-encrypted S3 bucket that denies non-TLS access and archives to Glacier after 90 days
- **CloudTrail delivery to CloudWatch Logs** through a least-privilege IAM role, and **delivery notifications to an SNS topic**
- **Account-level S3 Block Public Access**
- **IAM account password policy** (14+ chars, upper/lower/number/symbol, reuse prevention 24, 90-day max age)
- **EBS encryption by default**
- **GuardDuty module** (opt-in, see below)

## Use

```bash
terraform init
terraform plan  -var name=acme-sec
terraform apply -var name=acme-sec
```

Requires Terraform >= 1.5 and AWS provider >= 5.0, with credentials that can create the resources above. Applying changes account-wide settings (password policy, S3 and EBS defaults, CloudTrail), so try it in a sandbox account first.

### GuardDuty (opt-in)

`modules/guardduty` enables GuardDuty with S3 Protection, Kubernetes audit log monitoring and malware protection. It is off by default because GuardDuty is billed per GB of analysed events after the 30-day trial:

```bash
terraform apply -var name=acme-sec -var enable_guardduty=true
```

See `modules/guardduty/README.md` for its inputs and outputs.

## Outputs

| Name | Description |
| --- | --- |
| vpc_id | ID of the VPC |
| cloudtrail_bucket | S3 bucket receiving CloudTrail logs |
| flow_log_group | Log group receiving VPC flow logs |
| trail_log_group | Log group receiving CloudTrail events |
| logs_kms_key_arn | KMS key used for logs and the trail bucket |
| cloudtrail_events_topic | SNS topic for CloudTrail delivery notifications |
| guardduty_detector_id | Detector ID when `enable_guardduty` is true |

## Checks on every push

GitHub Actions runs, on each push to `main`:

- `terraform fmt -check -recursive -diff`
- `terraform init -backend=false` and `terraform validate`
- `tflint` with the AWS ruleset (`.tflint.hcl`), including documented variables and outputs
- `checkov` for the AWS security policies: 130 passed, 0 failed, and a few documented skips where a check does not apply (for example cross-region replication for a single-region baseline, or organization-wide GuardDuty administration)

Locally the same four commands are enough:

```bash
terraform fmt -check -recursive && terraform init -backend=false && terraform validate
tflint --init && tflint --recursive
checkov -d . --framework terraform
```

## Notes

- Scope is deliberately small. Check the result with a scanner such as [aws-cspm-scanner](https://github.com/SiddeshwarGoudPalle/aws-cspm-scanner).

## License

MIT, see `LICENSE`.
