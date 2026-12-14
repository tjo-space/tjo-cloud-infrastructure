locals {
  pod_cidr = {
    ipv6 = "fd9b:7c3d:7f6a::/52"
  }
  load_balancer_cidr = {
    ipv6 = "fd9b:7c3d:7f6a:1000::/52"
  }
  service_cidr = {
    ipv6 = "fd9b:7c3d:7f6a:3e80::/108"
  }
}

import {
  to = module.cluster-core.helm_release.talos-ccm
  id = "kube-system/talos-cloud-controller-manager"
}

module "cluster" {
  source = "./modules/cluster"

  talos = {
    version    = "v1.14.6"
    kubernetes = "v1.37.1"
  }

  cluster = {
    name = "k8s-tjo-cloud"
    oidc = {
      client_id  = var.oidc_client_id
      issuer_url = var.oidc_issuer_url
    }
    pod_cidr     = local.pod_cidr
    service_cidr = local.service_cidr
  }

  proxmox = {
    name     = "tjo-cloud"
    url      = "https://proxmox.cloud.internal:8006/api2/json"
    insecure = true
  }

  nodes = {
    ##
    # CONTROL PLANE
    ##
    nevaroo-c1 = {
      id      = 6020
      type    = "controlplane"
      host    = "nevaroo"
      storage = "local-nvme-lvm"
      cores   = 4
      memory  = 6144
    }
    batuu-c1 = {
      id      = 6022
      type    = "controlplane"
      host    = "batuu"
      storage = "local-nvme"
      cores   = 4
      memory  = 6144
    }
    endor-c1 = {
      id      = 6023
      type    = "controlplane"
      host    = "endor"
      storage = "local-nvme"
      cores   = 4
      memory  = 6144
    }
    ##
    # WORKERS
    ##
    nevaroo-w1 = {
      id        = 6061
      type      = "worker"
      host      = "nevaroo"
      storage   = "local-nvme-lvm"
      boot_size = 64
      cores     = 6
      memory    = 24576
    }
    endor-w1 = {
      id        = 6062
      type      = "worker"
      host      = "endor"
      storage   = "local-nvme"
      boot_size = 64
      cores     = 4
      memory    = 12288
    }
    batuu-w1 = {
      id        = 6063
      type      = "worker"
      host      = "batuu"
      storage   = "local-nvme"
      boot_size = 64
      cores     = 6
      memory    = 24576
    }
    #kenari-w1 = {
    #  id        = 6064
    #  type      = "worker"
    #  host      = "kenari"
    #  storage   = "local-hdd"
    #  boot_size = 64
    #  cores     = 6
    #  memory    = 6144
    #}
  }
}

resource "local_file" "kubeconfig" {
  content = templatefile("${path.module}/kubeconfig.tftpl", {
    cluster = {
      name     = module.cluster.name,
      endpoint = module.cluster.api.public.endpoint,
      ca       = module.cluster.api.ca,
    }
    oidc = {
      issuer = var.oidc_issuer_url,
      id     = var.oidc_client_id,
    }
  })
  filename = "${path.module}/kubeconfig"
}

resource "local_file" "kubeconfig-internal" {
  content = templatefile("${path.module}/kubeconfig.tftpl", {
    cluster = {
      name     = module.cluster.name,
      endpoint = module.cluster.api.internal.endpoint,
      ca       = module.cluster.api.ca,
    }
    oidc = {
      issuer = var.oidc_issuer_url,
      id     = var.oidc_client_id,
    }
  })
  filename = "${path.module}/kubeconfig-internal"
}

module "cluster-core" {
  source = "./modules/cluster-core"

  cluster = {
    name               = module.cluster.name,
    load_balancer_cidr = local.load_balancer_cidr
    pod_cidr           = local.pod_cidr
  }
  hosts = {
    nevaroo = {
      storage = {
        common = "local-nvme-lvm"
        nvme   = "local-nvme-lvm"
      }
    }
    endor = {
      storage = {
        common = "local-nvme"
        nvme   = "local-nvme"
      }
    }
    kenari = {
      storage = {
        common = "local-hdd"
        hdd    = "local-hdd"
      }
    }
    batuu = {
      storage = {
        common = "local-nvme"
        nvme   = "local-nvme"
        ssd    = "local-ssd"
      }
    }
    jakku = {
      storage = {
        common = "local-nvme"
        nvme   = "local-nvme"
        hdd    = "local-hdd"
      }
    }
  }
  proxmox = module.cluster.proxmox
}

module "cluster-components" {
  source = "./modules/cluster-components"

  oidc_issuer_url = var.oidc_issuer_url
  oidc_client_id  = var.oidc_client_id

  backup = {
    password             = var.backup.password
    s3_bucket            = "backups-tjo-cloud"
    s3_endpoint          = "https://hel1.your-objectstorage.com"
    s3_access_key_id     = var.backup.s3_access_key_id
    s3_secret_access_key = var.backup.s3_secret_access_key
  }
}
