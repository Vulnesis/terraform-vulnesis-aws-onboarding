variable "external_id" {
  description = "Your Vulnesis tenant (organisation) uuid. The role only accepts a token from the Vulnesis OIDC issuer (https://sts.vulnes.is) whose subject is this uuid, so a third party who learns the role ARN still cannot use it."
  type        = string

  validation {
    condition     = can(regex("^[A-Za-z0-9-]{8,64}$", var.external_id))
    error_message = "The external_id must be your Vulnesis tenant uuid: 8 to 64 letters, digits and hyphens."
  }
}

variable "tags" {
  description = "Tags for the CloudFormation stack. CloudFormation copies them onto every resource the stack creates."
  type        = map(string)
  default     = {}
}

variable "timeout_minutes" {
  description = "How long to wait for the stack to create, update or delete, in minutes."
  type        = number
  default     = 30
}
