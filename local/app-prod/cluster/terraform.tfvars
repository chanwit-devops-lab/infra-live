name               = "app-prod"
kubernetes_version = "1.35"

workers = [
  { labels = { pool = "general" } },
  { labels = { pool = "general" } },
  { labels = { pool = "general" } },
]

port_mappings = [
  { host_port = 7111, node_port = 30080 }, # Vote app
]
