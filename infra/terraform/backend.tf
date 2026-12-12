terraform {
  backend "s3" {
    bucket       = "pixelq-demo-tfstate-a27f"
    key          = "pixelq/demo/terraform.tfstate"
    region       = "us-east-1"
    profile      = "pixelq-terraform"
    encrypt      = true
    use_lockfile = true
  }
}