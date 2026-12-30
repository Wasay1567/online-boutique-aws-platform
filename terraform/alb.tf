module "alb_pod_identity" {
  source                          = "terraform-aws-modules/eks-pod-identity/aws"
  version                         = "~> 1.7"
  name                            = "aws-lbc"
  attach_aws_lb_controller_policy = true
  depends_on = [
    module.eks
  ]
}

resource "aws_eks_pod_identity_association" "lbc" {
  cluster_name    = module.eks.cluster_name
  namespace       = "kube-system"
  service_account = "aws-load-balancer-controller"
  role_arn        = module.alb_pod_identity.iam_role_arn
  depends_on = [
    module.eks,
    module.alb_pod_identity
  ]
}

resource "kubernetes_service_account_v1" "service-account" {
  metadata {
    name      = "aws-load-balancer-controller"
    namespace = "kube-system"
    labels = {
      "app.kubernetes.io/name"      = "aws-load-balancer-controller"
      "app.kubernetes.io/component" = "controller"
    }
  }
  depends_on = [
    module.eks
  ]
}

resource "helm_release" "lb" {
  name       = "aws-load-balancer-controller"
  repository = "https://aws.github.io/eks-charts"
  chart      = "aws-load-balancer-controller"
  namespace  = "kube-system"
  depends_on = [
    kubernetes_service_account_v1.service-account,
    aws_eks_pod_identity_association.lbc
  ]

  set = [
    {
      name  = "region"
      value = "us-east-1"
    },
    {
      name  = "vpcId"
      value = module.vpc.vpc_id
    },
    {
      name  = "image.repository"
      value = "602401143452.dkr.ecr.us-east-1.amazonaws.com/amazon/aws-load-balancer-controller"
    },
    {
      name  = "serviceAccount.create"
      value = "false"
    },
    {
      name  = "serviceAccount.name"
      value = "aws-load-balancer-controller"
    },
    {
      name  = "clusterName"
      value = module.eks.cluster_name
    }
  ]
}

resource "kubernetes_ingress_v1" "frontend-ingress" {
  depends_on = [
    kubernetes_manifest.bundle,
    helm_release.lb,
    terraform_data.cleanup_k8s_lbs
  ]
  wait_for_load_balancer = true
  metadata {
    name = "frontend-ingress"
    annotations = {
      "alb.ingress.kubernetes.io/scheme"          = "internet-facing"
      "alb.ingress.kubernetes.io/target-type"     = "ip"
      "alb.ingress.kubernetes.io/listen-ports"    = "[{\"HTTP\": 80}, {\"HTTPS\": 443}]"
      "alb.ingress.kubernetes.io/ssl-redirect"    = "443"
      "alb.ingress.kubernetes.io/certificate-arn" = aws_acm_certificate_validation.cert.certificate_arn

    }
  }
  spec {
    ingress_class_name = "alb"

    rule {
      host = local.full_domain
      http {
        path {
          backend {
            service {
              name = "frontend"
              port {
                number = 80
              }
            }
          }

          path      = "/"
          path_type = "Prefix"
        }
      }
    }
  }
}