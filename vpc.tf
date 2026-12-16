# DB 전용 VPC 생성
resource "aws_vpc" "db_vpc" {
  cidr_block           = "10.20.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name    = "Project2-DB-VPC"
    Project = "SafeTravel"
  }
}
