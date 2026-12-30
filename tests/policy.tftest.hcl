mock_provider "aws" {}

variables {
  target_id = "123456789012"
}

run "policy_covers_every_tag" {
  command = plan

  assert {
    condition = (
      toset(keys(jsondecode(aws_organizations_policy.tags.content).tags)) ==
      toset(["organisation", "domain", "team", "service", "repo"])
    )
    error_message = "The policy must define exactly the five standard tags."
  }

  assert {
    condition = alltrue([
      for key, tag in jsondecode(aws_organizations_policy.tags.content).tags :
      tag.tag_key["@@assign"] == key && key == lower(key)
    ])
    error_message = "Every tag key must be lowercase and match its policy key."
  }

  assert {
    condition = alltrue([
      for key in ["organisation", "domain", "team", "repo"] :
      length(jsondecode(aws_organizations_policy.tags.content).tags[key].tag_value["@@assign"]) > 0
    ])
    error_message = "organisation, domain, team and repo must restrict their values."
  }

  assert {
    condition     = !strcontains(aws_organizations_policy.tags.content, "enforced_for")
    error_message = "The policy must be report only by default."
  }
}

run "enforcement_is_opt_in" {
  command = plan

  variables {
    enforced_for = ["s3:bucket"]
  }

  assert {
    condition = alltrue([
      for tag in values(jsondecode(aws_organizations_policy.tags.content).tags) :
      tag.enforced_for["@@assign"] == ["s3:bucket"]
    ])
    error_message = "enforced_for must apply to every tag."
  }
}

run "rejects_bad_target" {
  command = plan

  variables {
    target_id = "not-an-account"
  }

  expect_failures = [var.target_id]
}
