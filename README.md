# THE LAST RAID 인프라

`db/schema.sql`은 THE LAST RAID DB 정의서의 MySQL 8.0.16 이상용 스키마입니다. 테이블 18개와 직업, 몬스터, 스테이지, 아이템, 스킬, 드랍 가중치 초기 데이터를 포함합니다.

빈 개발 DB에 최초 적용합니다. 초기 스테이지는 DRAFT로 등록됩니다. 적용 환경의 자격 증명과 SSH 키는 저장소에 포함하지 않습니다.

게임 서버는 [pixel-raid-server](https://github.com/DB-Programming-Project/pixel-raid-server)에 있습니다.
