output "policy_id" {
  description = "ID of the tag policy."
  value       = aws_organizations_policy.this.id
}

output "policy_arn" {
  description = "ARN of the tag policy."
  value       = aws_organizations_policy.this.arn
}

output "content" {
  description = "The generated tag policy JSON."
  value       = local.content
}
