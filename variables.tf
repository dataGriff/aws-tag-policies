variable "target_id" {
  description = "What to attach the policy to: an account ID, an OU ID (ou-...) or the root ID (r-...)."
  type        = string

  validation {
    condition     = can(regex("^([0-9]{12}|ou-[a-z0-9]{4,32}-[a-z0-9]{8,32}|r-[a-z0-9]{4,32})$", var.target_id))
    error_message = "target_id must be a 12-digit account ID, an OU ID (ou-...) or a root ID (r-...)."
  }
}

variable "policy_name" {
  description = "Name of the tag policy."
  type        = string
  default     = "standard-tags"
}

variable "enforced_for" {
  description = "Resource types on which noncompliant tagging is blocked, such as \"s3:bucket\". Empty means report only."
  type        = list(string)
  default     = []
}

variable "region" {
  description = "Region for the AWS provider. Organizations is global, so this rarely matters."
  type        = string
  default     = "eu-west-1"
}
