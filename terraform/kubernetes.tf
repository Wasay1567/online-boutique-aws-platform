data "http" "manifest_yaml" {
  url = "https://raw.githubusercontent.com/GoogleCloudPlatform/microservices-demo/refs/heads/main/release/kubernetes-manifests.yaml"
}

locals {
  manifests = provider::kubernetes::manifest_decode_multi(data.http.manifest_yaml.response_body)
}

resource "kubernetes_manifest" "bundle" {
  for_each = {
    for m in local.manifests :
    "${m.kind}/${try(m.metadata.namespace, "cluster")}/${m.metadata.name}" => merge(m, {
      metadata = merge(m.metadata, {
        namespace = try(m.metadata.namespace, "default")
      })
    })
    if m.metadata.name != "frontend-external"
  }
  manifest   = each.value
  depends_on = [helm_release.lb]
}

