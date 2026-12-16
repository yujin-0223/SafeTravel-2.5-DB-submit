
# ==========================================
# SOC - MariaDB Audit Plugin
# ==========================================

resource "aws_db_option_group" "db_audit" {
  name                     = "project2-db-audit-options"
  option_group_description = "SafeTravel MariaDB audit logging"
  engine_name              = "mariadb"
  major_engine_version     = "10.11"

  option {
    option_name = "MARIADB_AUDIT_PLUGIN"

    option_settings {
      name  = "SERVER_AUDIT_EVENTS"
      value = "CONNECT,QUERY_DDL,QUERY_DCL,QUERY_DML_NO_SELECT"
    }

    option_settings {
      name  = "SERVER_AUDIT_EXCL_USERS"
      value = "rdsadmin"
    }
  }

  tags = {
    Name    = "Project2-DB-Audit"
    Project = "SafeTravel"
  }
}
