name               = "devsecops"
kubernetes_version = "1.35"

port_mappings = [
  { host_port = 7103, node_port = 30080 }, # DefectDojo
]
