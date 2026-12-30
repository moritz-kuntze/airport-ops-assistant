variable "subscription_id" {
  description = "Azure subscription to deploy into."
  type        = string
}

variable "location" {
  description = "Azure region for all resources."
  type        = string
  default     = "germanywestcentral"
}

variable "container_image" {
  description = "Image to run, pinned to an immutable commit tag."
  type        = string

  validation {
    condition     = can(regex("^ghcr\\.io/[a-z0-9-]+/[a-z0-9-]+:sha-[0-9a-f]{40}$", var.container_image))
    error_message = "Use ghcr.io/<owner>/<repo>:sha-<40-character commit ID>, never latest."
  }
}
