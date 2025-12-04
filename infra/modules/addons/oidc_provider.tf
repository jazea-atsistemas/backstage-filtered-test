locals {
  oidc_provider_hostpath = replace(
    element(split("oidc-provider/", var.oidc_provider_arn), 1),
    "https://",
    ""
  )
}
