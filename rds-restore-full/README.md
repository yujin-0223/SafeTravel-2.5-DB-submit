# 전체 복구 및 기존 DB 정리

PITR 복원본으로 운영 대상을 전환한 뒤 기존 보관 인스턴스 db-rds-old를 Terraform으로 삭제했습니다.

- 운영 DB db-rds는 상위 폴더의 Terraform state에서 관리합니다.
- 이 폴더는 별도 local backend full-restore.tfstate를 유지하며, 활성 main.tf에는 DB 생성 리소스가 없습니다.
- 삭제 전 구성은 retired-old-db.tf.disabled, PITR 생성 템플릿은 pitr-template.tf.disabled에 보관합니다. 검토 없이 활성화하지 않습니다.
- 최종 스냅샷 db-rds-old-final을 남겼으며 자동 백업도 삭제 요청에서 보존하도록 설정했습니다.
- 최종 스냅샷은 별도 RDS 복원에 사용할 수 있으며 스냅샷 저장 비용이 발생할 수 있습니다.
- 같은 폴더에서 terraform plan을 실행해도 보관 DB가 다시 생성되지 않도록 활성 리소스 정의를 제거했습니다.
- state와 plan 파일은 민감정보가 포함될 수 있어 Git 업로드 대상에서 제외합니다.
