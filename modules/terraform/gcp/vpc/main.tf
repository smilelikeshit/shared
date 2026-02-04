resource "google_compute_network" "vpc" {
    name                    = "example-vpc"
    auto_create_subnetworks = false
    project                 = var.project_id
}

resource "google_compute_subnetwork" "subnet" {
    name          = "example-subnet"
    ip_cidr_range = var.network_cidr
    region        = var.region
    network       = google_compute_network.vpc.id
    project       = var.project_id
}

variable "project_id" {
    description = "GCP Project ID"
    type        = string
}

variable "region" {
    description = "GCP Region"
    type        = string
    default     = "us-central1"
}

variable "network_cidr" {
    description = "Network CIDR range"
    type        = string
    default     = "10.0.0.0/24"
}