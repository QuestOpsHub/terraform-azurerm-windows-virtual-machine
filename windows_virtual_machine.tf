#-------------------------
# Windows Virtual Machine
#-------------------------
resource "azurerm_windows_virtual_machine" "windows_virtual_machine" {
  name                  = var.name
  resource_group_name   = var.resource_group_name
  location              = var.location
  admin_username        = try(var.admin_username, null)
  admin_password        = try(var.admin_password, null)
  license_type          = try(var.license_type, null)
  size                  = var.size
  network_interface_ids = [azurerm_network_interface.network_interface.id]

  os_disk {
    caching              = var.os_disk.caching
    storage_account_type = lookup(var.os_disk, "storage_account_type", null)
    dynamic "diff_disk_settings" {
      for_each = lookup(var.os_disk, "diff_disk_settings", {}) != {} && var.os_disk.caching == "ReadOnly" ? [var.os_disk.diff_disk_settings] : []
      content {
        option    = diff_disk_settings.value.option
        placement = lookup(diff_disk_settings.value, "placement", "CacheDisk")
      }
    }
    disk_encryption_set_id           = lookup(var.os_disk, "disk_encryption_set_id", null)
    disk_size_gb                     = lookup(var.os_disk, "disk_size_gb", null)
    name                             = lookup(var.os_disk, "name", null)
    secure_vm_disk_encryption_set_id = lookup(var.os_disk, "security_encryption_type", null) == "DiskWithVMGuestState" ? lookup(var.os_disk, "secure_vm_disk_encryption_set_id", null) : null
    security_encryption_type         = var.vtpm_enabled == true ? lookup(var.os_disk, "security_encryption_type", null) : null
    write_accelerator_enabled        = var.os_disk.storage_account_type == "Premium_LRS" && var.os_disk.caching == "None" ? lookup(var.os_disk, "write_accelerator_enabled", false) : false
  }

  allow_extension_operations = try(var.allow_extension_operations, true)
  computer_name              = try(var.computer_name, null)
  custom_data                = try(var.custom_data, null)
  edge_zone                  = try(var.edge_zone, null)

  dynamic "identity" {
    for_each = try(var.identity.type, null) != null ? [var.identity.type] : []
    content {
      type         = var.identity.type
      identity_ids = var.identity.type == "UserAssigned" || var.identity.type == "SystemAssigned, UserAssigned" ? var.identity.identity_ids : null
    }
  }

  provision_vm_agent = try(var.provision_vm_agent, true)
  source_image_id    = try(var.source_image_id, null)

  dynamic "source_image_reference" {
    for_each = try(var.source_image_reference, {}) != {} ? [var.source_image_reference] : []
    content {
      publisher = source_image_reference.value.publisher
      offer     = source_image_reference.value.offer
      sku       = source_image_reference.value.sku
      version   = source_image_reference.value.version
    }
  }

  user_data    = try(var.user_data, null)
  vtpm_enabled = try(var.vtpm_enabled, null)
  zone         = try(var.zone, null)

  tags = var.tags
  lifecycle {
    ignore_changes = [
      tags["creation_timestamp"],
    ]
  }
}