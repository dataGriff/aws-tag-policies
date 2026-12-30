output "tags" {
  description = "The validated tags, ready for a provider's default_tags or a resource's tags."
  value = {
    organisation = var.organisation
    domain       = var.domain
    team         = var.team
    service      = var.service
    repo         = var.repo
  }
}
