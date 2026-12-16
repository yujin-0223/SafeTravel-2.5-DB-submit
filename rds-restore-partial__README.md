# 부분 복구

과거 시점의 임시 RDS에서 필요한 행만 추출해 기존 운영 DB에 반영합니다.
기존 운영 DB와 WAS 접속 주소는 유지합니다.

- main.tf: 임시 RDS 생성 설정. Single-AZ, 삭제 방지 없음.
- restore-only.tfstate: 이 폴더의 자원 추적 파일. 삭제하거나 다른 폴더에 복사하지 않습니다.
- restore.tfplan: 과거 계획 파일입니다. 실행하지 말고 새 계획을 만드세요.

폴더 이름이 바뀌었으므로 처음에는 다음 명령으로 초기화합니다.

```powershell
terraform init -reconfigure
terraform plan -var="restore_time=2026-11-02T01:15:00Z"
```

복구 시각은 예시입니다. 실행할 때 실제 복원 가능 구간과 필요한 데이터를 확인하세요.
임시 RDS 정리는 이 폴더에서 계획을 확인한 뒤 수행합니다.
