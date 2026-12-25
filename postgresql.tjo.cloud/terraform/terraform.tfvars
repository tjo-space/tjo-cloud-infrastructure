nodes = {
  nevaroo-one = {
    kind = "postgresql"

    host         = "nevaroo"
    boot_storage = "local-nvme-lvm"

    data_storage = "local-nvme-lvm"
    data_size    = 64

    cores  = 2
    memory = 5120

    postgresql_version = "18"
  }

  endor-one = {
    kind = "postgresql"

    host         = "endor"
    boot_storage = "local-nvme"

    data_storage = "local-nvme"
    data_size    = 64

    cores  = 2
    memory = 5120

    postgresql_version = "18"
  }

  barman = {
    kind = "barman"

    host         = "nevaroo"
    boot_storage = "local-nvme-lvm"

    data_storage = "local-nvme-lvm"
    data_size    = 128

    cores  = 2
    memory = 4096

    postgresql_version = "18"
  }
}

users = [
  {
    node      = "endor-one"
    name      = "mealie.tjo.space"
    databases = [{ name = "mealie.tjo.space" }]
  },
  {
    node      = "endor-one"
    name      = "code.tjo.space"
    databases = [{ name = "code.tjo.space" }]
  },
  {
    node             = "endor-one"
    name             = "cloud.tjo.space"
    connection_limit = 100
    databases        = [{ name = "cloud.tjo.space", connection_limit = 100 }]
  },
  {
    node             = "endor-one"
    name             = "paperless.tjo.space"
    connection_limit = 100
    databases        = [{ name = "paperless.tjo.space", connection_limit = 100 }]
  },
  {
    node             = "endor-one"
    name             = "photos.tjo.space"
    connection_limit = 40
    databases        = [{ name = "photos.tjo.space", connection_limit = 40 }]
  },
  {
    node             = "endor-one"
    name             = "rss.tjo.space"
    connection_limit = 20
    databases        = [{ name = "rss.tjo.space", connection_limit = 20 }]
  },
  {
    node             = "nevaroo-one"
    name             = "id.tjo.cloud"
    connection_limit = 1400
    databases        = [{ name = "id.tjo.cloud", connection_limit = 1400 }]
  },
  {
    node      = "endor-one"
    name      = "invoices.mnts.dev"
    databases = [{ name = "invoices.mnts.dev" }]
  },
  {
    node             = "nevaroo-one"
    name             = "mail.tjo.cloud_stalwart"
    connection_limit = 200
    databases        = [{ name = "mail.tjo.cloud_stalwart_v1", connection_limit = 200 }]
  },
  ##
  # LOAF TOWN
  ##
  {
    node             = "nevaroo-one"
    name             = "id.loaf.town"
    connection_limit = 100
    databases        = [{ name = "id.loaf.town", connection_limit = 100 }]
  },
  {
    node             = "nevaroo-one"
    name             = "mastodon.loaf.town"
    connection_limit = 100
    databases        = [{ name = "mastodon.loaf.town", connection_limit = 100 }]
  },
]

administrators = [
  "tine.jozelj",
  "jakob.jozelj",
]
