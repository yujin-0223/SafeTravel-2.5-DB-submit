# 초안(.disabled라 자동 실행되지 않음). example_api 부분은 was_app_secret_api.tf로 옮겼다.
# 활성화 전: (1) example-was-sync-role이 AWS에 생성되어 ARN 확인, (2) was_app_secret.tf의 KMS 키 정책
# SecretARN 목록에 example_sync 패턴과 이 역할 추가, (3) terraform plan 검토. 값(비밀번호)은 Terraform에 넣지 않는다.
locals {
  was_sync_secret_name = "safetravel/was/example_sync" # 예시 값입니다. 실제로는 Secrets Manager에 만든 동기화용 Secret 이름을 넣습니다.
  was_sync_role_arn    = "arn:aws:iam::333333333333:role/example-was-sync-role" # 예시 값입니다. 실제로는 WAS 계정의 동기화용 IAM 역할 ARN을 넣습니다.
}

resource "aws_secretsmanager_secret" "was_sync" {
  name       = local.was_sync_secret_name
  kms_key_id = aws_kms_key.was_app_secret.arn
  tags       = { Project = "SafeTravel" }
}

resource "aws_secretsmanager_secret_policy" "was_sync" {
  secret_arn          = aws_secretsmanager_secret.was_sync.arn
  block_public_policy = true
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid       = "AllowSyncRoleToRead"
      Effect    = "Allow"
      Principal = { AWS = local.was_sync_role_arn }
      Action    = ["secretsmanager:GetSecretValue", "secretsmanager:DescribeSecret"]
      Resource  = aws_secretsmanager_secret.was_sync.arn
    }]
  })
}

# # 접속 허용 범위 축소 (Lambda 연결 확인 후 활성화). 기존 10.30.0.0/16 규칙은 그 뒤에 제거.
resource "aws_vpc_security_group_ingress_rule" "db_from_was_lambda" {
  for_each          = toset(["10.30.30.0/27", "10.30.30.32/27"]) # WAS 회신(11/13) 기준 운영 Lambda 서브넷
  security_group_id = aws_security_group.db_sg.id
  cidr_ipv4         = each.value
  from_port         = 3306
  to_port           = 3306
  ip_protocol       = "tcp"
  description       = "MariaDB from WAS Lambda subnet"
}
