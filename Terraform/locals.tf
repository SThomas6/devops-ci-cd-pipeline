locals {

  user_email_name = "C24053582"         # students to use their student ID
  dtl_name        = "cm6212-ay2526" # this will be different for each module
  dtl_rg_name     = "uks-teachingvms-comsc-dtl-${lower(local.dtl_name)}-001-rg"

  vm_username             = "adminuser"
  vm_password             = null
  vm_ssh_public_key_path  = "cloud.key.pub"
  vm_ssh_private_key_path = "cloud.key"

  project_vm_name = "${local.user_email_name}-project"
  jenkins_vm_name = "${local.user_email_name}-jenkins"
  project_vm_size = "Standard_B2ms"
  jenkins_vm_size = "Standard_B2ms"

  subscription_id = "a918c9db-af94-4ec6-9b90-0302b7669ecc"
  location        = "uksouth"

}
