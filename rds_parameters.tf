resource "aws_db_parameter_group" "db_tls" {
  name        = "project2-db-mariadb1011-tls"
  family      = "mariadb10.11"
  description = "SafeTravel MariaDB TLS enforcement"

  parameter {
    name         = "require_secure_transport"
    value        = "1"
    apply_method = "pending-reboot"
  }

  tags = {
    Name    = "Project2-DB-TLS"
    Project = "SafeTravel"
  }
}