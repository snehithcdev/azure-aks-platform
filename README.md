# Azure AKS Platform

Reference implementation of an Azure platform built with Terraform and deployed through GitHub Actions.

## What it builds
- Terraform remote state in Azure Storage
- Hub-and-spoke networking (VNets, subnets, NSGs)
- Azure Container Registry (ACR) and Azure Key Vault
- Azure Kubernetes Service (AKS) with managed identity
- GitHub Actions CI/CD using OIDC (no stored secrets)

## Repository structure
| Folder | Purpose |
|---|---|
| `modules/` | Reusable Terraform modules |
| `environments/dev/` | Dev environment configuration |
| `.github/workflows/` | CI/CD pipelines |

## Workflow
All changes go through a feature branch and pull request. `terraform plan` is reviewed before `apply`.

## Status
Work in progress.
