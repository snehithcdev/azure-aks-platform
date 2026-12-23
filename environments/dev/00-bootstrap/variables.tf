variable "location" {
  description = "Azure region for the state resources"
  type        = string
  default     = "eastus"
}

variable "environment" {
  description = "Environment name, used in resource names and tags"
  type        = string
  default     = "dev"
}

variable "project" {
  description = "Short project name, used in resource names"
  type        = string
  default     = "aksplat"
}

variable "tags" {
  description = "Tags applied to every resource"
  type        = map(string)
  default = {
    project    = "azure-aks-platform"
    managed_by = "terraform"
    layer      = "00-bootstrap"
  }
}

variable "github_repository" {
  description = "GitHub repository as it appears in OIDC token subjects: owner@owner_id/repo@repo_id (immutable IDs prevent name-reuse attacks)."
  type        = string
  default     = "snehithcdev@370956905/azure-aks-platform@1502854669"
}

variable "brightstar_repository" {
  description = "brightstar repo in OIDC subject format: owner@owner_id/repo@repo_id."
  type        = string
  default     = "snehithcdev@370956905/brightstar@1507965254"
}
