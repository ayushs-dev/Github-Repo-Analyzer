variable "tenancy_ocid" {
  type = string
}

variable "compartment_ocid" {
  type        = string
  description = "Compartment to create everything in. The tenancy OCID works for a personal account."
}

variable "region" {
  type        = string
  description = "Your home region. Always Free resources only exist there."
}

variable "ssh_public_key" {
  type        = string
  description = "Public key allowed to log in to the server."
}

variable "ocpus" {
  type    = number
  default = 1
}

variable "memory_gb" {
  type    = number
  default = 6
}
