# SafeTravel 2.5차 - DB 계정 Terraform

SafeTravel 3조 2.5차 프로젝트에서 DB 담당이 관리하는 AWS 인프라 코드입니다. (RDS MariaDB Multi-AZ, 네트워크, 보안그룹, 감사 로그, SOC 읽기 역할)

## 이 저장소의 범위
이 저장소는 2.5차 프로젝트의 **DB 계정 Terraform 코드**입니다. DB 안의 테이블, DB 계정, 컬럼 단위 권한은 Terraform이 아니라 **SQL로 직접 생성했고, 이 저장소에는 포함하지 않았습니다.** (`.gitignore`에서 `*.sql`도 제외합니다.) 그래서 이 코드만으로는 DB 내부 구조와 권한이 보이지 않습니다.

## 주의
- 이 저장소의 계정 ID, 보안그룹·VPC ID, 역할 이름 등은 **예시 값**입니다. 실제 값은 올리지 않았습니다.
- 상태 파일(`*.tfstate`), 계획 파일(`*.tfplan`), `*.tfvars`, 비밀번호·키는 올리지 않습니다. (`.gitignore` 참고)
- `terraform destroy` 전체 실행은 하지 않습니다. 삭제는 대상을 하나씩 지정하고, 백업과 되돌리기 계획을 먼저 만듭니다.

## 구성
| 파일/폴더 | 내용 |
|---|---|
| `provider.tf`, `main.tf` | 공급자 설정 |
| `vpc.tf`, `subnet.tf`, `route.tf`, `peering.tf` | DB 네트워크 |
| `security_group.tf` | RDS 보안그룹 |
| `rds.tf`, `rds_parameters.tf`, `rds_audit.tf` | RDS, TLS 파라미터, 감사 로그 옵션 |
| `cloudwatch.tf` | 로그 그룹 |
| `iam_soc.tf` | SOC 읽기 전용 역할 |
| `was_app_secret*.tf` | WAS용 Secret 관리 |
| `rds-restore-full/`, `rds-restore-partial/` | PITR 복구 시험·교체용 별도 폴더(상태 파일 분리) |
