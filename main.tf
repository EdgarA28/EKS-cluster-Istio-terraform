


# 1. Generate a new private key
resource "tls_private_key" "eks_ssh" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

# 2. Register the public key with AWS EC2
resource "aws_key_pair" "eks_ssh_key_pair" {
  key_name   = "eks-demo-key"
  public_key = tls_private_key.eks_ssh.public_key_openssh
}

# 3. Save the private key locally (required for SSH access later)
resource "local_file" "eks_private_key_pem" {
  content  = tls_private_key.eks_ssh.private_key_pem
  filename = "eks-demo-key.pem"
  # Set permissions so only the owner can read it
  file_permission = "0400"
}


# VPC MODULE (creates VPC, subnets, NAT, etc.)
module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "~> 6.1"

  name = "eks-from-terraform-vpc"
  cidr = "10.0.0.0/16"

  azs             = ["us-east-1a", "us-east-1b"]
  public_subnets  = ["10.0.1.0/24", "10.0.2.0/24"]
  private_subnets = ["10.0.3.0/24", "10.0.4.0/24"]

     enable_nat_gateway     = true
     single_nat_gateway     = true
     enable_dns_hostnames   = true
    enable_dns_support     = true

    #map_public_ip_on_launch = true
  public_subnet_tags = {
    "kubernetes.io/role/elb" = 1
  }
tags = {
  "kubernetes.io/cluster/eks-from-eksctl" = "owned"
  "kubernetes.io/role/elb"                 = "1"
  "kubernetes.io/role/internal-elb"        = "1"
}
  private_subnet_tags = {
      "kubernetes.io/cluster/eks-from-eksctl" = "owned"
      "kubernetes.io/role/internal-elb"       = "1"
    }

}

module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~>21.0"

  name               = "eks-from-eksctl"
  kubernetes_version = "1.33"

    addons = {
    coredns = {}
    eks-pod-identity-agent = {
      before_compute = true
    }
    kube-proxy = {}
    vpc-cni = {
      before_compute = true
    }
  }


  # Reference the VPC and private subnets created above
  vpc_id                   = module.vpc.vpc_id
  subnet_ids               = module.vpc.private_subnets
  control_plane_subnet_ids = module.vpc.public_subnets
  # EKS Managed Node Group (workers)
  eks_managed_node_groups = {
    workers = {
      name           = "workers"
      instance_types = ["t3.small"]

      min_size     = 1
      max_size     = 2
      desired_size = 1

      # The key name must match the key imported into AWS 
      key_name     = "eks-demo-key"
      #ssh_key_name = aws_key_pair.eks_ssh_key_pair.key_name

   
      enable_monitoring = true
    }
  }

  tags = {
    Environment = "Dev"
    Project     = "EKS-Demo"
  }
}