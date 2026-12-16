# example_api용 Secret (API Lambda 전용). 비밀번호 값은 Terraform에 넣지 않는다(수동 입력).
# 실행 역할은 example_app과 같은 example-was-app-role. KMS 키 정책은 was_app_secret.tf에서 함께 관리한다.
resource "aws_secretsmanager_secret" "was_api" {
  name        = local.was_api_secret_name
  description = "SafeTravel WAS API Lambda credentials for example_api"
  kms_key_id  = aws_kms_key.was_app_secret.arn

  tags = {
    Project = "SafeTravel"
  }
}

resource "aws_secretsmanager_secret_policy" "was_api" {
  secret_arn          = aws_secretsmanager_secret.was_api.arn
  block_public_policy = true

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid       = "AllowProductionWASRoleToReadAPISecret"
      Effect    = "Allow"
      Principal = { AWS = local.was_app_role_arn }
      Action = [
        "secretsmanager:GetSecretValue",
        "secretsmanager:DescribeSecret"
      ]
      Resource = aws_secretsmanager_secret.was_api.arn
    }]
  })
}

output "was_api_secret_arn" {
  value = aws_secretsmanager_secret.was_api.arn
}
