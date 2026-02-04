
# Terraform module source reference using a git tag
# In real-world scenarios, it's recommended to use release tags instead of branch names
# This ensures version control and stability when modules are pushed to repositories
# like GitLab or GitHub. Tags provide immutable references to specific versions
# of the module code, preventing unexpected changes from affecting your infrastructure.

modules {
    # AWS Modules
    aws_vpc = "../modules/terraform/aws/vpc"
    aws_ec2 = "../modules/terraform/aws/ec2"

    #  GCP Modules
    gcp_instance = "../modules/terraform/gcp/compute-instance"
    gcp_vpc = "../modules/terraform/gcp/vpc"

    # Miscellaneous modules
    rabbitmq = "../modules/terraform/misc/rabbitmq"
    vault = "../modules/terraform/misc/vault"

    # For other case we can use remote module source references like below
    # Example:
    gcp_gke = "git::https://github.com/terraform-google-modules/terraform-google-kubernetes-engine.git//modules/private-cluster?ref=v43.0.0"
}