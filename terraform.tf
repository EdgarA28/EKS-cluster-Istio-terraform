# PROVIDERS
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.15"
    }
    # Add the TLS provider for key generation
    tls = {
      source  = "hashicorp/tls"
      version = "~> 4.0"
    }
    # Add the local provider to write the private key file
    local = {
      source  = "hashicorp/local"
      version = "~> 2.4"
    }
    # NEW: Kubernetes provider for interacting with the cluster
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.23"
    }
    # NEW: Helm provider for deploying applications (like Istio)
    helm = {
      source  = "hashicorp/helm"
      version = "~> 2.11"
    }
  }
}

