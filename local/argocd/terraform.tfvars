chart_version      = "10.20.14"
apps_chart_version = "2.0.10"
node_port          = 30100
gitops_repo_url    = "https://github.com/chanwit-devops-lab/gitops.git"

remote_clusters = {
  app-nonprod   = { labels = { env = "nonprod" } }
  app-prod      = { labels = { env = "prod" } }
  devsecops     = { labels = { env = "platform" } }
  observability = { labels = { env = "platform" } }
}
