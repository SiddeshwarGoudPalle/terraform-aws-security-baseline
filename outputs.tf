output "vpc_id" {
  description = "ID of the VPC created by this module"
  value       = aws_vpc.this.id
}

output "cloudtrail_bucket" {
  description = "Name of the S3 bucket that receives CloudTrail logs"
  value       = aws_s3_bucket.trail.id
}

output "flow_log_group" {
  description = "CloudWatch log group receiving VPC flow logs"
  value       = aws_cloudwatch_log_group.flow.name
}

output "trail_log_group" {
  description = "CloudWatch log group receiving CloudTrail events"
  value       = aws_cloudwatch_log_group.trail.name
}

output "logs_kms_key_arn" {
  description = "ARN of the customer managed key that encrypts the log groups and the trail bucket"
  value       = aws_kms_key.logs.arn
}

output "cloudtrail_events_topic" {
  description = "ARN of the SNS topic CloudTrail publishes log delivery notifications to"
  value       = aws_sns_topic.trail.arn
}

output "guardduty_detector_id" {
  description = "ID of the GuardDuty detector, when enable_guardduty is true"
  value       = one(module.guardduty[*].detector_id)
}
