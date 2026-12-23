variable "environment" {
  default = "dev"
  type    = string
}

variable "vpc_name" {
  default = "online-boutique-vpc"
}

variable "vpc_cidr_block" {
  default = "10.0.0.0/16"
}

variable "eks_cluster_name" {
  default = "online-boutique-eks"
}

variable "alb_name" {
  default = "online-boutique-alb"
}

variable "domain_name" {
  default = "kineticworkflows.co"
}

variable "subdomain" {
  default = "shop"
}

variable "frontend-ingress-name" {
  default = "frontend-ingress"
}