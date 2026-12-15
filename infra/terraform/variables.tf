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