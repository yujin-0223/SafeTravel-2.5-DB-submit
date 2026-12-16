# Private Subnet A - 서울 2a
resource "aws_subnet" "db_private_a" {
  vpc_id            = aws_vpc.db_vpc.id
  cidr_block        = "10.20.10.0/24"
  availability_zone = "ap-northeast-2a"

  tags = {
    Name    = "Project2-DB-Private-A"
    Project = "SafeTravel"
  }
}

# Private Subnet C - 서울 2c
resource "aws_subnet" "db_private_c" {
  vpc_id            = aws_vpc.db_vpc.id
  cidr_block        = "10.20.20.0/24"
  availability_zone = "ap-northeast-2c"

  tags = {
    Name    = "Project2-DB-Private-C"
    Project = "SafeTravel"
  }
}

# ==========================================
# CloudShell 전용 Private Subnet - 서울 2c
# ==========================================

resource "aws_subnet" "cloudshell_private" {
  vpc_id            = aws_vpc.db_vpc.id
  cidr_block        = "10.20.30.0/28"
  availability_zone = "ap-northeast-2c"

  map_public_ip_on_launch = false

  tags = {
    Name    = "Project2-CloudShell-Private"
    Project = "SafeTravel"
  }
}