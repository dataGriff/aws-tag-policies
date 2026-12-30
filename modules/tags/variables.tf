variable "organisation" {
  description = "Organisation that owns the resource. Must be listed in tag-values.yaml."
  type        = string

  validation {
    condition     = contains(local.values.organisation, var.organisation)
    error_message = "organisation must be one of: ${join(", ", local.values.organisation)}."
  }
}

variable "domain" {
  description = "Business domain. Must be listed in tag-values.yaml."
  type        = string

  validation {
    condition     = contains(local.values.domain, var.domain)
    error_message = "domain must be one of: ${join(", ", local.values.domain)}."
  }
}

variable "team" {
  description = "Owning team. Must be listed in tag-values.yaml."
  type        = string

  validation {
    condition     = contains(local.values.team, var.team)
    error_message = "team must be one of: ${join(", ", local.values.team)}."
  }
}

variable "service" {
  description = "Service name: lowercase letters, digits and hyphens."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]+(-[a-z0-9]+)*$", var.service))
    error_message = "service must be lowercase letters, digits and single hyphens, such as \"payments-api\"."
  }
}

variable "repo" {
  description = "Lowercase URL of the repository that manages the resource."
  type        = string

  validation {
    condition = anytrue([
      for prefix in local.values.repo_prefixes :
      startswith(var.repo, prefix) && can(regex("^[a-z0-9._-]+$", trimprefix(var.repo, prefix)))
    ])
    error_message = "repo must be a lowercase repository URL starting with one of: ${join(", ", local.values.repo_prefixes)}."
  }
}
