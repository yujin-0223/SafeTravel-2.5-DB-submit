locals {
  was_api_secret_name = "safetravel/was/example_api" # 예시 값입니다. 실제로는 Secrets Manager에 만든 API용 Secret 이름을 넣습니다.
  was_app_role_arn    = "arn:aws:iam::333333333333:role/example-was-app-role" # 예시 값입니다. 실제로는 WAS 계정의 앱 실행 역할 ARN을 넣습니다.
}

# 1. WAS Secret(example_api, example_sync)을 암호화할 고객 관리형 KMS 키
resource "aws_kms_key" "was_app_secret" {
  description         = "SafeTravel WAS application database secret"
  enable_key_rotation = true

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "EnableDBAccountIAMPermissions"
        Effect    = "Allow"
        Principal = { AWS = "arn:aws:iam::111111111111:root" }
        Action    = "kms:*"
        Resource  = "*"
      },
      {
        Sid       = "AllowWASRoleToDecryptAppSecret"
        Effect    = "Allow"
        Principal = { AWS = local.was_app_role_arn }
        Action    = "kms:Decrypt"
        Resource  = "*"
        Condition = {
          StringEquals = {
            "kms:ViaService" = "secretsmanager.ap-northeast-2.amazonaws.com"
          }
          StringLike = {
            "kms:EncryptionContext:SecretARN" = [
              "arn:aws:secretsmanager:ap-northeast-2:111111111111:secret:${local.was_api_secret_name}-??????"
            ]
          }
        }
      },
      {
        Sid       = "AllowWASRoleToDescribeKey"
        Effect    = "Allow"
        Principal = { AWS = local.was_app_role_arn }
        Action    = "kms:DescribeKey"
        Resource  = "*"
      },
      {
        Sid       = "AllowWASSyncRoleToDecryptSyncSecret"
        Effect    = "Allow"
        Principal = { AWS = local.was_sync_role_arn }
        Action    = "kms:Decrypt"
        Resource  = "*"
        Condition = {
          StringEquals = {
            "kms:ViaService" = "secretsmanager.ap-northeast-2.amazonaws.com"
          }
          StringLike = {
            "kms:EncryptionContext:SecretARN" = [
              "arn:aws:secretsmanager:ap-northeast-2:111111111111:secret:${local.was_sync_secret_name}-??????"
            ]
          }
        }
      },
      {
        Sid       = "AllowWASSyncRoleToDescribeKey"
        Effect    = "Allow"
        Principal = { AWS = local.was_sync_role_arn }
        Action    = "kms:DescribeKey"
        Resource  = "*"
      }
    ]
  })

  tags = {
    Project = "SafeTravel"
  }
}

# 2. 적용 후 WAS 담당자에게 전달할 KMS 키 ARN
output "was_app_kms_key_arn" {
  value = aws_kms_key.was_app_secret.arn
}