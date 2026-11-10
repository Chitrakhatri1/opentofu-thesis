variable "project_name" {
  description = "Stable prefix used for Docker objects and cleanup labels."
  type        = string
  default     = "opentofu-thesis-hybrid-lite"

  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.project_name))
    error_message = "project_name must contain only lowercase letters, digits, and hyphens."
  }
}

variable "alpine_image" {
  description = "Pinned private-client image."
  type        = string
  default     = "alpine:3.20"
}

variable "nginx_image" {
  description = "Pinned gateway and cloud-service image."
  type        = string
  default     = "nginx:1.27-alpine"
}

