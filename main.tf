locals {
  values = yamldecode(file("${path.module}/tag-values.yaml"))

  # null means any value: a tag policy has no way to say "any lowercase text".
  allowed_values = {
    organisation = local.values.organisation
    domain       = local.values.domain
    team         = local.values.team
    service      = null
    repo         = [for prefix in local.values.repo_prefixes : "${prefix}*"]
  }

  policy = {
    tags = {
      for key, values in local.allowed_values : key => merge(
        { tag_key = { "@@assign" = key } },
        values == null ? {} : { tag_value = { "@@assign" = values } },
        length(var.enforced_for) == 0 ? {} : { enforced_for = { "@@assign" = var.enforced_for } },
      )
    }
  }
}

resource "aws_organizations_policy" "tags" {
  name        = var.policy_name
  description = "Lowercase organisation, domain, team, service and repo tags."
  type        = "TAG_POLICY"
  content     = jsonencode(local.policy)

  lifecycle {
    precondition {
      condition     = alltrue([for values in values(local.values) : length(values) > 0])
      error_message = "Every list in tag-values.yaml needs at least one value."
    }
    precondition {
      condition     = alltrue([for value in flatten(values(local.values)) : value == lower(value)])
      error_message = "Every value in tag-values.yaml must be lowercase."
    }
  }
}

resource "aws_organizations_policy_attachment" "tags" {
  policy_id = aws_organizations_policy.tags.id
  target_id = var.target_id
}
