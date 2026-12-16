
# ==========================================
# SafeTravel - RDS DB 서브넷 그룹
# ==========================================

resource "aws_db_subnet_group" "db_subnet_group" {
  name        = "project2-db-subnet-group"
  description = "SafeTravel RDS private subnet group"

  subnet_ids = [
    aws_subnet.db_private_a.id,
    aws_subnet.db_private_c.id
  ]

  tags = {
    Name    = "Project2-DB-Subnet-Group"
    Project = "SafeTravel"
  }
}


# ==========================================
# SafeTravel - RDS MariaDB Multi-AZ
# ==========================================

resource "aws_db_instance" "db_rds" {

  # 1. DB 기본 설정
  identifier     = "db-rds"
  engine         = "mariadb"
  engine_version = "10.11.19"

  # 2. 최소 비용 인스턴스
  instance_class    = "db.t4g.micro"
  allocated_storage = 20
  storage_type      = "gp2"

  # 3. Multi-AZ 이중화 (활성화)
  multi_az = true

  # 4. DB 관리자 계정
  username                    = "dbadmin"
  manage_master_user_password = true

  # 5. 기존 DB 네트워크 사용
  db_subnet_group_name = aws_db_subnet_group.db_subnet_group.name

  vpc_security_group_ids = [
    aws_security_group.db_sg.id
  ]

  publicly_accessible = false
  port                = 3306

  # SOC 감사 로그 옵션 그룹 연결
  option_group_name    = aws_db_option_group.db_audit.name
  parameter_group_name = aws_db_parameter_group.db_tls.name

  # CloudWatch Logs 내보내기
  enabled_cloudwatch_logs_exports = [
    "error",
    "audit"
  ]

  # 6. 데이터 암호화
  storage_encrypted = true

  # 7. 자동 백업 설정
  backup_retention_period = 7

  # 한국 시간 오후 1:00 ~ 1:30
  # AWS에서는 UTC 기준으로 입력
  backup_window = "04:00-04:30"

  copy_tags_to_snapshot = true


  # 8. 추가 모니터링 비활성화
  monitoring_interval          = 0
  performance_insights_enabled = false

  # 9. DB 버전 및 변경 적용 설정
  auto_minor_version_upgrade = false
  apply_immediately          = false

  # 10. 실수로 DB 삭제하는 것 방지
  deletion_protection       = true
  skip_final_snapshot       = false
  final_snapshot_identifier = "db-rds-restore-full-final"
  delete_automated_backups  = false

  # CloudWatch 로그 그룹 생성 후 RDS에 적용
  depends_on = [
    aws_cloudwatch_log_group.rds_error,
    aws_cloudwatch_log_group.rds_audit
  ]

  lifecycle {
    prevent_destroy = true

    # PITR 생성 이력은 유지하고, 일반 운영 설정 변경 대상으로 취급하지 않습니다.
    ignore_changes = [restore_to_point_in_time]
  }

  tags = {
    Name    = "DB-RDS"
    Project = "SafeTravel"
    Role    = "Database"
  }
}

