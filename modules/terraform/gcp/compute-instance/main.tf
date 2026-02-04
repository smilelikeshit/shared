variable "project_id" {
    description = "The GCP project ID"
    type        = string
}

variable "disk_image" {
    description = "The disk image for the boot disk"
    type        = string
    default     = "debian-cloud/debian-11"
}

variable "startup_script" {
    description = "Startup script to run on instance creation"
    type        = string
    default     = "echo 'Hello World' > /tmp/hello.txt"
}

resource "google_compute_instance" "default" {
    project      = var.project_id
    name         = "example-instance"
    machine_type = "e2-medium"
    zone         = "us-central1-a"

    boot_disk {
        initialize_params {
            image = var.disk_image
        }
    }

    network_interface {
        network = "default"

        access_config {
            // Ephemeral public IP
        }
    }

    tags = ["web", "dev"]

    metadata = {
        startup-script = var.startup_script
    }
}