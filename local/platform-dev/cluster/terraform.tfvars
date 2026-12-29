name               = "platform-dev"
kubernetes_version = "1.35"

port_mappings = [
  { host_port = 7120, node_port = 30100 }, # unused; removing it would recreate the cluster
  { host_port = 7121, node_port = 30101 }, # Kibana
  { host_port = 7122, node_port = 30102 }, # Grafana
]
