module "mumbai_infra" {
  source = "./modules/infrastructure/"

  providers = {
    aws = aws.mumbai
  }

  vpc_cidr      = "10.0.0.0/16"
  subnet1_cidr  = "10.0.1.0/24"
  subnet2_cidr  = "10.0.2.0/24"
  az1           = "ap-south-1a"
  az2           = "ap-south-1b"
  ami           = "ami-0f559c3642608c138"
  bucket_name   = "project-bucket-mumbai-123"
}


module "virginia_infra" {
  source = "./modules/infrastructure"

  providers = {
    aws = aws.virginia
  }

  vpc_cidr      = "10.1.0.0/16"
  subnet1_cidr  = "10.1.1.0/24"
  subnet2_cidr  = "10.1.2.0/24"
  az1           = "us-east-1a"
  az2           = "us-east-1b"
  ami           = "ami-02dfbd4ff395f2a1b"
  bucket_name   = "project-bucket-virginia-456"
}