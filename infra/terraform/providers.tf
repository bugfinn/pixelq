# Configure the AWS Provider
provider "aws" {


  region  = "us-east-1"
  profile = "pixelq-terraform"

  default_tags {
    tags = {
      Project     = "PixelQ"
      Environment = "demo"
      ManagedBy   = "Terraform"
    }
  }
}
