output "auditor_role_arn" {
  description = "The role Vulnesis assumes."
  value       = module.vulnesis_onboarding.auditor_role_arn
}

output "log_bucket_name" {
  description = "Where CloudTrail delivers."
  value       = module.vulnesis_onboarding.log_bucket_name
}

output "stack_id" {
  description = "The bootstrap stack."
  value       = module.vulnesis_onboarding.stack_id
}
