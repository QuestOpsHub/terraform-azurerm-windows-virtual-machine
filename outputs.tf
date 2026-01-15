#-------------------------
# Windows Virtual Machine
#-------------------------
output "id" {
  value = azurerm_windows_virtual_machine.windows_virtual_machine.id
}

output "identity" {
  description = "An identity block"
  value       = azurerm_windows_virtual_machine.windows_virtual_machine.identity
}

output "private_ip_address" {
  value = azurerm_windows_virtual_machine.windows_virtual_machine.private_ip_address
}

output "private_ip_addresses" {
  value = azurerm_windows_virtual_machine.windows_virtual_machine.private_ip_addresses
}

output "public_ip_address" {
  value = azurerm_windows_virtual_machine.windows_virtual_machine.public_ip_address
}

output "public_ip_addresses" {
  value = azurerm_windows_virtual_machine.windows_virtual_machine.public_ip_addresses
}

output "virtual_machine_id" {
  value = azurerm_windows_virtual_machine.windows_virtual_machine.virtual_machine_id
}