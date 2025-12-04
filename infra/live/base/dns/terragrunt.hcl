include {
  path = find_in_parent_folders()
}

inputs = {
  zone_name = "devops-knowmadmood.com"
}

terraform {
  source = "../../../modules/dns"
}
