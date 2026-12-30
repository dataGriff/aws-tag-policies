locals {
  values = yamldecode(file("${path.module}/../../tag-values.yaml"))
}
