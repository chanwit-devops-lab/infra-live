name               = "observability"
kubernetes_version = "1.35"

workers = [
  { labels = { pool = "general" } },
  { labels = { pool = "elastic" } },
]

port_mappings = [
  { host_port = 7101, node_port = 30101 }, # Kibana
  { host_port = 7102, node_port = 30102 }, # Grafana
]
