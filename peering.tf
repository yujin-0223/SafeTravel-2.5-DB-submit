# # ===============================================================================
# # =============================================================================
# DB → SOC VPC Peering 요청 및 DNS 설정
resource "aws_vpc_peering_connection" "db_soc" {
  vpc_id        = aws_vpc.db_vpc.id
  peer_owner_id = "555555555555"
  peer_vpc_id   = "vpc-0123456789abcdef1"
  peer_region   = "ap-northeast-2"

  # 다른 AWS 계정이므로 SOC 담당자가 수락
  auto_accept = false

  # SOC VPC의 DNS 이름을 사설 IP로 해석하도록 허용
  requester {
    allow_remote_vpc_dns_resolution = true
  }

  tags = {
    Name    = "Project2-DB-SOC-Peering"
    Project = "SafeTravel"
  }
}


# # ===============================================================================
# # =============================================================================
# WAS → DB VPC Peering 요청 승인
resource "aws_vpc_peering_connection_accepter" "was_db" {
  vpc_peering_connection_id = "pcx-0123456789abcdef0" # 예시 값입니다. 실제로는 WAS 계정이 보낸 Peering 요청의 ID(pcx-...)를 넣습니다.
  auto_accept               = true

  tags = {
    Name    = "Project2-WAS-DB-Peering"
    Project = "SafeTravel"
  }
}
