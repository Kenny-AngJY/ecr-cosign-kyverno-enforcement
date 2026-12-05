locals {
  name         = "kyverno"
  cluster_name = format("%s-%s", local.name, "eks-cluster")

  # Kubernetes identities bound to IAM roles (Pod Identity association + trust policy / IRSA sub).
  vpc_cni_namespace       = "kube-system"
  vpc_cni_service_account = "aws-node"
  kyverno_namespace       = "kyverno"
  kyverno_service_account = "kyverno-admission-controller"

  default_tags = {
    stack       = local.name
    terraform   = true
    description = "Demo Kyverno on AWS EKS"
  }

  public_subnet_ids  = var.create_vpc ? module.vpc[0].list_of_public_subnet_ids : var.list_of_subnet_ids
  private_subnet_ids = var.create_vpc ? module.vpc[0].list_of_private_subnet_ids : var.list_of_subnet_ids
}

module "vpc" {
  count              = var.create_vpc ? 1 : 0
  source             = "./modules/vpc"
  stack_name         = local.name
  vpc_cidr_block     = "10.1.0.0/16"
  create_nat_gateway = true # Fargate profile needs private subnet

  list_of_azs                = slice(data.aws_availability_zones.available.names, 0, 3)
  list_of_public_cidr_range  = ["10.1.101.0/24", "10.1.102.0/24", "10.1.103.0/24"]
  list_of_private_cidr_range = ["10.1.1.0/24", "10.1.2.0/24", "10.1.3.0/24"]

  cluster_name = local.cluster_name
}
