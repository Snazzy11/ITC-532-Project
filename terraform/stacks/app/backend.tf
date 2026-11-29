terraform {
  backend "kubernetes" {
    secret_suffix  = "project"
    config_path    = "~/.kube/config"
    config_context = "rancher-desktop"
  }
}
