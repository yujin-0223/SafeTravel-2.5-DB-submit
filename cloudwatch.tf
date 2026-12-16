
# ==========================================
# SOC - CloudWatch RDS Logs
# ==========================================

resource "aws_cloudwatch_log_group" "rds_error" {
  name              = "/aws/rds/instance/db-rds/error"
  retention_in_days = 7

  tags = {
    Name    = "Project2-RDS-Error-Logs"
    Project = "SafeTravel"
  }
}

resource "aws_cloudwatch_log_group" "rds_audit" {
  name              = "/aws/rds/instance/db-rds/audit"
  retention_in_days = 7

  tags = {
    Name    = "Project2-RDS-Audit-Logs"
    Project = "SafeTravel"
  }
}
