variable "http_allowed_cidr" {

  description = "Optional single IPv4 address in /32 CIDR notation. And empty keeps port 80 closed."
  type        = string
  default     = ""
  validation {
    condition = (
      var.http_allowed_cidr == "" ||
      (can(cidrhost(var.http_allowed_cidr, 0)) && endswith(var.http_allowed_cidr, "/32"))
    )
    error_message = "Target IP must be empty or a valid /32 CIDR address."

  }
}

variable "alert_email" {
  description = "email address where all the alerts are going to be"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance size for the demo server"
  default     = "t3.medium"
  type        = string

  validation {
    condition     = contains(["t3.small", "t3.medium"], var.instance_type)
    error_message = "Use t3.small or t3.medium."
  }
}

variable "image_sha" {
  description = "Full commit SHA of the images to deploy "
  type        = string
  # no default on purpose: the value comes from terraform.tfvars

  validation {
    condition     = can(regex("^[0-9a-f]{40}$", var.image_sha))
    error_message = "Use the full 40-character lowercase commit SHA."
  }
}