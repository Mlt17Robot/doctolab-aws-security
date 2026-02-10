resource "aws_vpc" "this" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "${var.project_name}-vpc"
  }
}

# 1) On récupère 2 zones de disponibilité (AZ) dans ta région
data "aws_availability_zones" "available" {
  state = "available"
}

locals {
  az_a = data.aws_availability_zones.available.names[0]
  az_b = data.aws_availability_zones.available.names[1]

  # CIDR des subnets (simple et lisible)
  public_a_cidr      = "10.10.0.0/24"
  public_b_cidr      = "10.10.1.0/24"
  private_app_a_cidr = "10.10.10.0/24"
  private_app_b_cidr = "10.10.11.0/24"
  private_db_a_cidr  = "10.10.20.0/24"
  private_db_b_cidr  = "10.10.21.0/24"
}

# 2) Subnets PUBLICS (plus tard: ALB + NAT)
resource "aws_subnet" "public_a" {
  vpc_id                  = aws_vpc.this.id
  cidr_block              = local.public_a_cidr
  availability_zone       = local.az_a
  map_public_ip_on_launch = true

  tags = {
    Name = "${var.project_name}-public-a"
    Tier = "public"
  }
}

resource "aws_subnet" "public_b" {
  vpc_id                  = aws_vpc.this.id
  cidr_block              = local.public_b_cidr
  availability_zone       = local.az_b
  map_public_ip_on_launch = true

  tags = {
    Name = "${var.project_name}-public-b"
    Tier = "public"
  }
}

# 3) Subnets PRIVÉS APP (plus tard: ECS)
resource "aws_subnet" "private_app_a" {
  vpc_id            = aws_vpc.this.id
  cidr_block        = local.private_app_a_cidr
  availability_zone = local.az_a

  tags = {
    Name = "${var.project_name}-private-app-a"
    Tier = "private-app"
  }
}

resource "aws_subnet" "private_app_b" {
  vpc_id            = aws_vpc.this.id
  cidr_block        = local.private_app_b_cidr
  availability_zone = local.az_b

  tags = {
    Name = "${var.project_name}-private-app-b"
    Tier = "private-app"
  }
}

# 4) Subnets PRIVÉS DB (plus tard: RDS)
resource "aws_subnet" "private_db_a" {
  vpc_id            = aws_vpc.this.id
  cidr_block        = local.private_db_a_cidr
  availability_zone = local.az_a

  tags = {
    Name = "${var.project_name}-private-db-a"
    Tier = "private-db"
  }
}

resource "aws_subnet" "private_db_b" {
  vpc_id            = aws_vpc.this.id
  cidr_block        = local.private_db_b_cidr
  availability_zone = local.az_b

  tags = {
    Name = "${var.project_name}-private-db-b"
    Tier = "private-db"
  }
}

# Internet Gateway = porte vers Internet (pour les subnets publics)
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.this.id

  tags = {
    Name = "${var.project_name}-igw"
  }
}

# Route table PUBLIC = circulation des subnets publics
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.this.id

  tags = {
    Name = "${var.project_name}-rt-public"
  }
}

# Route vers Internet pour les subnets publics
resource "aws_route" "public_internet" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.igw.id
}

# Associer la route table PUBLIC aux subnets publics
resource "aws_route_table_association" "public_a" {
  subnet_id      = aws_subnet.public_a.id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "public_b" {
  subnet_id      = aws_subnet.public_b.id
  route_table_id = aws_route_table.public.id
}

# Route tables PRIVÉES (pour l'app et la DB) - pas d'Internet pour l'instant
resource "aws_route_table" "private_app_a" {
  vpc_id = aws_vpc.this.id
  tags   = { Name = "${var.project_name}-rt-private-app-a" }
}

resource "aws_route_table_association" "private_app_a" {
  subnet_id      = aws_subnet.private_app_a.id
  route_table_id = aws_route_table.private_app_a.id
}

resource "aws_route_table" "private_app_b" {
  vpc_id = aws_vpc.this.id
  tags   = { Name = "${var.project_name}-rt-private-app-b" }
}

resource "aws_route_table_association" "private_app_b" {
  subnet_id      = aws_subnet.private_app_b.id
  route_table_id = aws_route_table.private_app_b.id
}

resource "aws_route_table" "private_db" {
  vpc_id = aws_vpc.this.id
  tags   = { Name = "${var.project_name}-rt-private-db" }
}

resource "aws_route_table_association" "private_db_a" {
  subnet_id      = aws_subnet.private_db_a.id
  route_table_id = aws_route_table.private_db.id
}

resource "aws_route_table_association" "private_db_b" {
  subnet_id      = aws_subnet.private_db_b.id
  route_table_id = aws_route_table.private_db.id
}

resource "aws_eip" "nat_a" {
  domain = "vpc"
  tags   = { Name = "${var.project_name}-eip-nat-a" }
}

resource "aws_eip" "nat_b" {
  domain = "vpc"
  tags   = { Name = "${var.project_name}-eip-nat-b" }
}

resource "aws_nat_gateway" "nat_a" {
  allocation_id = aws_eip.nat_a.id
  subnet_id     = aws_subnet.public_a.id

  tags = { Name = "${var.project_name}-nat-a" }

  depends_on = [aws_internet_gateway.igw]
}

resource "aws_nat_gateway" "nat_b" {
  allocation_id = aws_eip.nat_b.id
  subnet_id     = aws_subnet.public_b.id

  tags = { Name = "${var.project_name}-nat-b" }

  depends_on = [aws_internet_gateway.igw]
}

resource "aws_route" "private_app_a_nat" {
  route_table_id         = aws_route_table.private_app_a.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.nat_a.id
}

resource "aws_route" "private_app_b_nat" {
  route_table_id         = aws_route_table.private_app_b.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.nat_b.id
}

resource "aws_cloudwatch_log_group" "vpc_flow" {
  name              = "/aws/vpc/${var.project_name}/flow-logs"
  retention_in_days = 30
}

data "aws_iam_policy_document" "flow_assume" {
  statement {
    effect = "Allow"
    principals {
      type        = "Service"
      identifiers = ["vpc-flow-logs.amazonaws.com"]
    }
    actions = ["sts:AssumeRole"]
  }
}

resource "aws_iam_role" "flow_logs_role" {
  name               = "${var.project_name}-vpc-flow-logs-role"
  assume_role_policy = data.aws_iam_policy_document.flow_assume.json
}

data "aws_iam_policy_document" "flow_write" {
  statement {
    effect = "Allow"
    actions = [
      "logs:CreateLogStream",
      "logs:PutLogEvents",
      "logs:DescribeLogGroups",
      "logs:DescribeLogStreams"
    ]
    resources = ["${aws_cloudwatch_log_group.vpc_flow.arn}:*"]
  }
}

resource "aws_iam_role_policy" "flow_logs_policy" {
  name   = "${var.project_name}-vpc-flow-logs-policy"
  role   = aws_iam_role.flow_logs_role.id
  policy = data.aws_iam_policy_document.flow_write.json
}

resource "aws_flow_log" "vpc" {
  vpc_id               = aws_vpc.this.id
  traffic_type         = "ALL"
  log_destination_type = "cloud-watch-logs"
  log_destination      = aws_cloudwatch_log_group.vpc_flow.arn
  iam_role_arn         = aws_iam_role.flow_logs_role.arn

  tags = {
    Name = "${var.project_name}-vpc-flow-logs"
  }
}

data "aws_region" "current" {}

resource "aws_vpc_endpoint" "s3" {
  vpc_id            = aws_vpc.this.id
  vpc_endpoint_type = "Gateway"
  service_name      = "com.amazonaws.${data.aws_region.current.name}.s3"

  route_table_ids = [
    aws_route_table.private_app_a.id,
    aws_route_table.private_app_b.id,
    aws_route_table.private_db.id
  ]

  tags = {
    Name = "${var.project_name}-vpce-s3"
  }
}

# 1) SG ALB (entrée)
resource "aws_security_group" "alb" {
  name        = "${var.project_name}-sg-alb"
  description = "ALB security group"
  vpc_id      = aws_vpc.this.id

  ingress {
    description = "HTTPS from Internet"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # optionnel: HTTP pour rediriger vers HTTPS (on activera plus tard côté ALB)
  ingress {
    description = "HTTP from Internet (redirect to HTTPS)"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "All outbound (needed for health checks, etc.)"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "${var.project_name}-sg-alb" }
}

# 2) SG APP (serveurs)
resource "aws_security_group" "app" {
  name        = "${var.project_name}-sg-app"
  description = "App security group"
  vpc_id      = aws_vpc.this.id

  ingress {
    description     = "App port from ALB only"
    from_port       = 3000
    to_port         = 3000
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
  }

  egress {
    description = "All outbound (updates, AWS APIs via NAT/Endpoints)"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "${var.project_name}-sg-app" }
}

# 3) SG DB (données sensibles)
resource "aws_security_group" "db" {
  name        = "${var.project_name}-sg-db"
  description = "DB security group"
  vpc_id      = aws_vpc.this.id

  ingress {
    description     = "PostgreSQL from APP only"
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [aws_security_group.app.id]
  }

  # DB n'a pas besoin de sortir vers Internet en général (strict)
  egress {
    description = "No outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = []
  }

  tags = { Name = "${var.project_name}-sg-db" }
}

resource "aws_network_acl" "public" {
  vpc_id = aws_vpc.this.id
  tags   = { Name = "${var.project_name}-nacl-public" }
}

resource "aws_network_acl_rule" "public_in_http" {
  network_acl_id = aws_network_acl.public.id
  rule_number    = 100
  egress         = false
  protocol       = "tcp"
  rule_action    = "allow"
  cidr_block     = "0.0.0.0/0"
  from_port      = 80
  to_port        = 80
}

resource "aws_network_acl_rule" "public_in_https" {
  network_acl_id = aws_network_acl.public.id
  rule_number    = 110
  egress         = false
  protocol       = "tcp"
  rule_action    = "allow"
  cidr_block     = "0.0.0.0/0"
  from_port      = 443
  to_port        = 443
}

resource "aws_network_acl_rule" "public_out_all" {
  network_acl_id = aws_network_acl.public.id
  rule_number    = 100
  egress         = true
  protocol       = "-1"
  rule_action    = "allow"
  cidr_block     = "0.0.0.0/0"
}

resource "aws_network_acl_association" "public_a" {
  subnet_id      = aws_subnet.public_a.id
  network_acl_id = aws_network_acl.public.id
}

resource "aws_network_acl_association" "public_b" {
  subnet_id      = aws_subnet.public_b.id
  network_acl_id = aws_network_acl.public.id
}

resource "aws_network_acl" "db" {
  vpc_id = aws_vpc.this.id
  tags   = { Name = "${var.project_name}-nacl-db" }
}

resource "aws_network_acl_rule" "db_in_postgres" {
  network_acl_id = aws_network_acl.db.id
  rule_number    = 100
  egress         = false
  protocol       = "tcp"
  rule_action    = "allow"
  cidr_block     = "10.10.10.0/24"
  from_port      = 5432
  to_port        = 5432
}

resource "aws_network_acl_rule" "db_out_all" {
  network_acl_id = aws_network_acl.db.id
  rule_number    = 100
  egress         = true
  protocol       = "-1"
  rule_action    = "allow"
  cidr_block     = "10.10.0.0/16"
}

resource "aws_network_acl_association" "db_a" {
  subnet_id      = aws_subnet.private_db_a.id
  network_acl_id = aws_network_acl.db.id
}

resource "aws_network_acl_association" "db_b" {
  subnet_id      = aws_subnet.private_db_b.id
  network_acl_id = aws_network_acl.db.id
}

resource "aws_network_acl" "app" {
  vpc_id = aws_vpc.this.id
  tags   = { Name = "${var.project_name}-nacl-app" }
}

# Entrée: trafic depuis subnets publics vers l'app (port 3000)
resource "aws_network_acl_rule" "app_in_from_public" {
  network_acl_id = aws_network_acl.app.id
  rule_number    = 100
  egress         = false
  protocol       = "tcp"
  rule_action    = "allow"
  cidr_block     = "10.10.0.0/23" # public-a + public-b (10.10.0.0/24 + 10.10.1.0/24)
  from_port      = 3000
  to_port        = 3000
}

# Retour vers les clients (ports éphémères)
resource "aws_network_acl_rule" "app_out_ephemeral" {
  network_acl_id = aws_network_acl.app.id
  rule_number    = 100
  egress         = true
  protocol       = "tcp"
  rule_action    = "allow"
  cidr_block     = "0.0.0.0/0"
  from_port      = 1024
  to_port        = 65535
}

# Sortie: l'app peut parler à la DB (5432)
resource "aws_network_acl_rule" "app_out_to_db" {
  network_acl_id = aws_network_acl.app.id
  rule_number    = 110
  egress         = true
  protocol       = "tcp"
  rule_action    = "allow"
  cidr_block     = "10.10.20.0/23" # db-a + db-b
  from_port      = 5432
  to_port        = 5432
}

# Entrée: retour DB -> APP (ports éphémères)
resource "aws_network_acl_rule" "app_in_ephemeral_from_db" {
  network_acl_id = aws_network_acl.app.id
  rule_number    = 110
  egress         = false
  protocol       = "tcp"
  rule_action    = "allow"
  cidr_block     = "10.10.20.0/23"
  from_port      = 1024
  to_port        = 65535
}

resource "aws_network_acl_association" "app_a" {
  subnet_id      = aws_subnet.private_app_a.id
  network_acl_id = aws_network_acl.app.id
}

resource "aws_network_acl_association" "app_b" {
  subnet_id      = aws_subnet.private_app_b.id
  network_acl_id = aws_network_acl.app.id
}

