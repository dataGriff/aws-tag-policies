output "policy_id" {
  description = "ID of the tag policy."
  value       = aws_organizations_policy.tags.id
}

output "policy_json" {
  description = "The tag policy document."
  value       = aws_organizations_policy.tags.content
}
