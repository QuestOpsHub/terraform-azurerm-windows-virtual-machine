#-----------
# Public IP
#-----------
variable "enable_public_ip_address" {
  default = false
}

variable "allocation_method" {}

variable "public_ip_sku" {
  default = "Basic"
}

variable "public_ip_sku_tier" {
  default = "Regional"
}

#-------------------
# Network Interface
#-------------------
variable "ip_configuration" {
  default = null
}

variable "subnet_id" {
  default = null
}

#-------------------------
# Windows Virtual Machine
#-------------------------
variable "windows_virtual_machine_name" {}

variable "resource_group_name" {}

variable "location" {}

variable "admin_username" {}

variable "admin_password" {}

variable "size" {}

variable "license_type" {
  default = null
}

variable "os_disk" {
  default = {}
}

variable "allow_extension_operations" {
  default = true
}

variable "custom_data" {
  default = null
}

variable "edge_zone" {
  default = null
}

variable "identity" {
  default = null
}

variable "provision_vm_agent" {
  default = true
}

variable "source_image_id" {
  default = null
}

variable "source_image_reference" {
  default = null
}

variable "user_data" {
  default = null
}

variable "zone" {
  default = null
}

variable "tags" {
  default = null
}

#---------------
# Managed Disks
#---------------
variable "managed_disk" {}