terraform {
    source = "../../../../../modules/terraform/${local.cloud_provider}/compute-instance"
}

inputs = {
    project_id      = "project-alpha-stg"
    disk_image      = "debian-cloud/debian-11"
    startup_script  = "echo 'Hello World' > /tmp/hello.txt"
}