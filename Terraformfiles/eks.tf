
module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "20.37.0"

  # EKS Cluster Configuration
  cluster_name    = var.cluster_name
  cluster_version = var.kubernetes_version

  # EKS API Access
  cluster_endpoint_private_access = true
  cluster_endpoint_public_access  = true

  cluster_endpoint_public_access_cidrs = var.cluster_endpoint_public_access_cidrs

  # Control Plane Logging
  cluster_enabled_log_types = [
    "api",
    "audit",
    "authenticator",
    "controllerManager",
    "scheduler"
  ]

  # VPC Configuration
  vpc_id     = module.vpc.vpc_id
  subnet_ids = module.vpc.private_subnets

  # Cluster Creator Admin Permissions
  enable_cluster_creator_admin_permissions = true

  # Managed Worker Node Groups
  eks_managed_node_groups = {
    learning = {
      name                     = "murali-workers"
      iam_role_use_name_prefix = false
      iam_role_name            = "murali-eks-workers-role"

      # EC2 Instance Configuration
      instance_types = [var.node_instance_type]

      # Autoscaling Configuration
      min_size     = 3
      max_size     = 5
      desired_size = 4

      # Worker Node Subnets
      subnet_ids = module.vpc.private_subnets

      # Kubernetes Node Labels
      labels = {
        role        = "worker"
        environment = var.environment
      }
    }
  }

  # EKS Add-ons
  cluster_addons = {
    coredns = {
      most_recent = true
    }

    kube-proxy = {
      most_recent = true
    }

    vpc-cni = {
      most_recent = true
    }

    eks-pod-identity-agent = {
      most_recent = true
    }
  }

  # Resource Tags
  tags = {
    Project     = "Murali-EKS-DevOps"
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}
