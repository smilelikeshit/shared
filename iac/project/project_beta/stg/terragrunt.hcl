locals {
    region        = yamldecode(file("${get_repo_root()}/common/region.yaml")).aws.environments.sg.region
}