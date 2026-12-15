output "auditor_role_arn" {
  description = "The role Vulnesis assumes."
  value       = module.vulnesis_onboarding.auditor_role_arn
}
