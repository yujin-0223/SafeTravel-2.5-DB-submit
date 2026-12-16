
# ==========================================
# SafeTravel - RDS MariaDB 보안그룹
# ==========================================

# 1. RDS 전용 보안그룹 생성
resource "aws_security_group" "db_sg" {
  name        = "Project2-DB-RDS-SG"
  description = "SafeTravel MariaDB security group"
  vpc_id      = aws_vpc.db_vpc.id

  tags = {
    Name    = "Project2-DB-RDS-SG"
    Project = "SafeTravel"
  }
}

# ==========================================
# 2. WAS → DB 접속 허용
# ==========================================
# resource "aws_vpc_security_group_ingress_rule" "db_from_was" {
#   security_group_id = aws_security_group.db_sg.id
# 
#   cidr_ipv4   = "10.30.0.0/16"
#   from_port   = 3306
#   to_port     = 3306
#   ip_protocol = "tcp"
# 
#   description = "MariaDB access from WAS"
# }

# ==========================================
# 3. SOC → DB 가동 확인 허용
# ==========================================
resource "aws_vpc_security_group_ingress_rule" "db_from_soc" {
  security_group_id = aws_security_group.db_sg.id

  cidr_ipv4   = "172.31.0.10/32"
  from_port   = 3306
  to_port     = 3306
  ip_protocol = "tcp"

  description = "MariaDB health check from SOC"
}

# ==========================================
# CloudShell 전용 보안그룹
# ==========================================

resource "aws_security_group" "cloudshell_sg" {
  name        = "Project2-CloudShell-SG"
  description = "CloudShell access to RDS"
  vpc_id      = aws_vpc.db_vpc.id

  tags = {
    Name    = "Project2-CloudShell-SG"
    Project = "SafeTravel"
  }
}

# CloudShell → RDS 3306 허용
resource "aws_vpc_security_group_egress_rule" "cloudshell_to_db" {
  security_group_id            = aws_security_group.cloudshell_sg.id
  referenced_security_group_id = aws_security_group.db_sg.id

  from_port   = 3306
  to_port     = 3306
  ip_protocol = "tcp"
}

# RDS ← CloudShell 3306 허용
resource "aws_vpc_security_group_ingress_rule" "db_from_cloudshell" {
  security_group_id            = aws_security_group.db_sg.id
  referenced_security_group_id = aws_security_group.cloudshell_sg.id

  from_port   = 3306
  to_port     = 3306
  ip_protocol = "tcp"
}