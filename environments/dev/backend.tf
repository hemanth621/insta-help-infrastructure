terraform {
  backend "s3" {
    bucket       = "insta-help-tfstate-125162420103-ap-south-1"
    key          = "dev/terraform.tfstate"
    region       = "ap-south-1"
    use_lockfile = true
  }
}
