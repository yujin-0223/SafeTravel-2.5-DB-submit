resource "aws_route_table" "db_private_rt" {
  vpc_id = aws_vpc.db_vpc.id

  tags = {
    Name    = "Project2-DB-Private-RT"
    Project = "SafeTravel"
  }
}

# Private Subnet A에 라우팅 테이블 연결
resource "aws_route_table_association" "db_private_a" {
  subnet_id      = aws_subnet.db_private_a.id
  route_table_id = aws_route_table.db_private_rt.id
}

# Private Subnet C에 라우팅 테이블 연결
resource "aws_route_table_association" "db_private_c" {
  subnet_id      = aws_subnet.db_private_c.id
  route_table_id = aws_route_table.db_private_rt.id
}


# # ===============================================================================
# # ===============================================================================
# DB → WAS VPC Peering 라우팅
resource "aws_route" "db_to_was" {
  route_table_id            = aws_route_table.db_private_rt.id
  destination_cidr_block    = "10.30.0.0/16"
  vpc_peering_connection_id = aws_vpc_peering_connection_accepter.was_db.id
}

# DB → SOC VPC Peering 라우팅
resource "aws_route" "db_to_soc" {
  route_table_id            = aws_route_table.db_private_rt.id
  destination_cidr_block    = "172.31.0.0/16"
  vpc_peering_connection_id = aws_vpc_peering_connection.db_soc.id
}
