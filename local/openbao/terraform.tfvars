address  = "http://127.0.0.1:8200"
clusters = ["devsecops", "observability"]

generated_secrets = {
  "observability/elasticsearch" = {
    values = {
      otel-writer-password = 32
    }
  }
  "observability/elasticsearch-reader" = {
    values = {
      password = 32
    }
  }
  "observability/grafana" = {
    values = {
      admin-password = 24
    }
  }
  "devsecops/defectdojo" = {
    values = {
      admin-password          = 24
      secret-key              = 128
      credential-key          = 128
      metrics-password        = 32
      postgres-admin-password = 32
      postgres-password       = 32
      valkey-password         = 32
    }
  }
}
