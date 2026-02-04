locals {
    cloud_provider = yamldecode(file("${get_repo_root()}/common/region.yaml")).gcp.cloud_provider
    region        = yamldecode(file("${get_repo_root()}/common/region.yaml")).gcp.environments.id.region
}
