# ==========================================
# SOC - Cross Account Log Reader
# ==========================================

# [추가] SOC가 1:1로 전달한 External ID (값은 파일에 쓰지 않고 터미널 임시 변수로만 넣는다)
variable "soc_external_id" {
  type      = string
  sensitive = true
}

# 1. SOC EC2 역할만 신뢰 (+ External ID 조건)
data "aws_iam_policy_document" "soc_trust" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type = "AWS"

      identifiers = [
        "arn:aws:iam::555555555555:role/soc-ec2-example"
      ]
    }

    # [추가] External ID 조건
    condition {
      test     = "StringEquals"
      variable = "sts:ExternalId"
      values   = [var.soc_external_id]
    }
  }
}

# 2. DB 계정에서 SOC용 역할 생성
resource "aws_iam_role" "soc_rds_log_reader" {
  name               = "example-soc-log-reader" # 예시 값입니다. 실제로는 DB 계정에 만든 SOC 읽기 전용 역할 이름을 넣습니다.
  assume_role_policy = data.aws_iam_policy_document.soc_trust.json

  tags = {
    Name    = "SOC-RDS-Log-Reader"
    Project = "SafeTravel"
  }
}


# SOC 로그 및 RDS 지표 읽기 권한
data "aws_iam_policy_document" "soc_log_read" {

  # 1. 기존 CloudWatch 로그 읽기 권한
  statement {
    effect = "Allow"

    actions = [
      "logs:FilterLogEvents",
      "logs:GetLogEvents",
      "logs:DescribeLogStreams"
    ]

    resources = [
      aws_cloudwatch_log_group.rds_error.arn,
      "${aws_cloudwatch_log_group.rds_error.arn}:*",
      aws_cloudwatch_log_group.rds_audit.arn,
      "${aws_cloudwatch_log_group.rds_audit.arn}:*"
    ]
  }

  # 2. CloudWatch 성능 지표 읽기 권한
  statement {
    sid    = "ReadCloudWatchMetrics"
    effect = "Allow"

    actions = [
      "cloudwatch:GetMetricData"
    ]

    resources = ["*"]
  }

  # 3. RDS 인스턴스 정보 조회 권한
  statement {
    sid    = "DescribeRDSInstance"
    effect = "Allow"

    actions = [
      "rds:DescribeDBInstances"
    ]

    resources = [
      "arn:aws:rds:ap-northeast-2:111111111111:db:db-rds"
    ]
  }

  # 4. RDS 자동 스냅샷 조회
  statement {
    sid    = "DescribeRDSSnapshots"
    effect = "Allow"

    actions = [
      "rds:DescribeDBSnapshots"
    ]

    resources = [
      "arn:aws:rds:ap-northeast-2:111111111111:snapshot:rds:db-rds-*"
    ]
  }

  # [추가] 5. GuardDuty 결과 읽기 (읽기 전용 3개)
  statement {
    sid    = "ReadGuardDuty"
    effect = "Allow"

    actions = [
      "guardduty:ListDetectors",
      "guardduty:ListFindings",
      "guardduty:GetFindings"
    ]

    resources = ["*"]
  }

  # [추가] 6. CloudTrail 관리 이벤트 조회 (읽기 전용, SOC 요청 11/12)
  #  - LookupEvents는 리소스 단위 제한을 지원하지 않아 resources = "*"
  #  - 리전 조건(aws:RequestedRegion)은 걸지 않음 -> Route 53 변경 이력(us-east-1)도 조회 가능
  statement {
    sid    = "ReadCloudTrailEvents"
    effect = "Allow"

    actions = [
      "cloudtrail:LookupEvents"
    ]

    resources = ["*"]
  }
}


resource "aws_iam_role_policy" "soc_log_read" {
  name   = "soc-rds-log-read-policy"
  role   = aws_iam_role.soc_rds_log_reader.id
  policy = data.aws_iam_policy_document.soc_log_read.json
}

# 4. SOC에 전달할 역할 ARN
output "soc_rds_log_reader_arn" {
  value = aws_iam_role.soc_rds_log_reader.arn
}