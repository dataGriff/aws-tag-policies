# Valid values are read from tag-values.yaml, so editing the lists doesn't break these tests.
variables {
  organisation = yamldecode(file("./tag-values.yaml")).organisation[0]
  domain       = yamldecode(file("./tag-values.yaml")).domain[0]
  team         = yamldecode(file("./tag-values.yaml")).team[0]
  service      = "payments-api"
  repo         = "${yamldecode(file("./tag-values.yaml")).repo_prefixes[0]}payments"
}

run "accepts_valid_tags" {
  command = plan

  module {
    source = "./modules/tags"
  }

  assert {
    condition     = toset(keys(output.tags)) == toset(["organisation", "domain", "team", "service", "repo"])
    error_message = "The module must output the five standard tags."
  }
}

run "rejects_unlisted_values" {
  command = plan

  module {
    source = "./modules/tags"
  }

  variables {
    organisation = "not-listed"
    domain       = "not-listed"
    team         = "not-listed"
    repo         = "https://example.com/not-listed"
  }

  expect_failures = [var.organisation, var.domain, var.team, var.repo]
}

run "rejects_uppercase" {
  command = plan

  module {
    source = "./modules/tags"
  }

  variables {
    organisation = upper(var.organisation)
    domain       = upper(var.domain)
    team         = upper(var.team)
    service      = "Payments-API"
    repo         = "${var.repo}-API"
  }

  expect_failures = [var.organisation, var.domain, var.team, var.service, var.repo]
}
