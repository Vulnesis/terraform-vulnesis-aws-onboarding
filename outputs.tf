output "auditor_role_arn" {
  description = "The VulnesisSecurityAuditor role Vulnesis assumes. The Vulnesis console finds it through the stack."
  value       = aws_cloudformation_stack.bootstrap.outputs["AuditorRoleArn"]
}

output "log_bucket_name" {
  description = "The bucket CloudTrail delivers into and the Vulnesis probe bundle is staged in."
  value       = aws_cloudformation_stack.bootstrap.outputs["LogBucketName"]
}

output "external_id" {
  description = "The token subject the role requires: your tenant uuid."
  value       = var.external_id
}

output "stack_id" {
  description = "The bootstrap CloudFormation stack's id."
  value       = aws_cloudformation_stack.bootstrap.id
}
