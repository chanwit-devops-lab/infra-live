data "aws_vpc" "this" {
  tags = { Name = var.network }
}

data "aws_subnets" "private" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.this.id]
  }

  tags = { tier = "private" }
}
