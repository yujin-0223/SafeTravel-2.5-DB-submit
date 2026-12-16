terraform {
  required_version = "= 1.16.5"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "= 6.69.1"
    }
  }

  # 운영 Terraform과 별도 state 사용
  backend "local" {
    path = "restore-only.tfstate"
  }
}

provider "aws" {
  region              = "ap-northeast-2"
  profile             = "project2_login"
  allowed_account_ids = ["111111111111"]
}

variable "restore_time" {
  description = "AWS에서 확인한 복구 가능 구간 내의 UTC 시각"
  type        = string
}

# 운영 DB는 조회만 합니다.
data "aws_db_instance" "source" {
  db_instance_identifier = "db-rds"
}

resource "aws_db_instance" "restore" {
  identifier     = "db-rds-restore-test"
  instance_class = "db.t4g.micro"

  allocated_storage     = 20
  storage_type          = "gp2"
  max_allocated_storage = 0
  multi_az              = false

  db_subnet_group_name   = "project2-db-subnet-group"
  vpc_security_group_ids = ["sg-0123456789abcdef0"]
  publicly_accessible    = false
  port                   = 3306

  parameter_group_name = one(
    data.aws_db_instance.source.db_parameter_groups
  )
  option_group_name = one(
    data.aws_db_instance.source.option_group_memberships
  )

  storage_encrypted = true
  kms_key_id        = data.aws_db_instance.source.kms_key_id

  restore_to_point_in_time {
    source_db_instance_identifier = data.aws_db_instance.source.id
    restore_time                  = var.restore_time
  }

  backup_retention_period = 7
  backup_window           = "04:00-04:30"
  copy_tags_to_snapshot   = true

  enabled_cloudwatch_logs_exports = ["error", "audit"]
  monitoring_interval             = 0
  performance_insights_enabled    = false
  auto_minor_version_upgrade      = false
  apply_immediately               = false

  deletion_protection       = false
  skip_final_snapshot       = true
  # final_snapshot_identifier = "db-rds-restore-test-final"
  delete_automated_backups  = true

lifecycle {
  prevent_destroy = false

  precondition {
    condition = (
      data.aws_db_instance.source.allocated_storage == 20 &&
      data.aws_db_instance.source.backup_retention_period > 0 &&
      data.aws_db_instance.source.kms_key_id != ""
    )
    error_message = "운영 DB의 스토리지·백업·KMS 설정이 달라졌습니다. 중단하고 확인하세요."
  }
}

  tags = {
    Name    = "db-rds-restore-test"
    Project = "SafeTravel"
    Purpose = "PITR-Restore-Test"
  }
}

output "restore_endpoint" {
  value = aws_db_instance.restore.endpoint
}
