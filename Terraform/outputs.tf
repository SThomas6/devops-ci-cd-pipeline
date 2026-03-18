output "jenkins_server" {
  value = "ssh %{if local.vm_ssh_private_key_path != null}-i ${local.vm_ssh_private_key_path} %{endif}${local.vm_username}@${data.azurerm_virtual_machine.jenkins_vm.private_ip_address}"
}

output "project_server" {
  value = "ssh %{if local.vm_ssh_private_key_path != null}-i ${local.vm_ssh_private_key_path} %{endif}${local.vm_username}@${data.azurerm_virtual_machine.project_vm.private_ip_address}"
}
