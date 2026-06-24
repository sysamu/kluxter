terraform {
  required_providers {
    powerdns = {
      source  = "pan-net/powerdns"
      version = ">= 1.5"
    }
    http = {
      source  = "hashicorp/http"
      version = ">= 3.0"
    }
    null = {
      source  = "hashicorp/null"
      version = ">= 3.0"
    }
  }
}
