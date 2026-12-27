# 영단어 훈련 플랫폼

초급·중급·고급 단어를 일차별로 학습하고 객관식 퀴즈에 도전하는 Spring MVC 웹 앱입니다. 같은 일차를 다시 풀면 가장 높은 점수만 남습니다. 랭킹은 레벨별 최고 점수의 합을 비교하고 마이페이지는 일차별 최고 점수의 평균과 만점 일차 수를 보여 줍니다.

## 구현

- [출제와 채점](src/main/java/org/zerock/controller/WordController.java) · 서버 세션에 현재 퀴즈의 정답과 출제 범위를 보관합니다. 브라우저는 응시 ID와 선택한 보기 번호만 보냅니다. 새 퀴즈를 열면 이전 응시는 만료됩니다.
- [점수와 통계](src/main/resources/org/zerock/mapper/WordMapper.xml) · Oracle MERGE로 첫 점수는 등록하고 더 높은 점수만 갱신합니다.
- [회원가입](src/main/java/org/zerock/service/MemberServiceImpl.java) · BCrypt를 사용하고 회원 정보와 권한을 한 트랜잭션에서 등록합니다.

## 로컬 실행

1. JDK 15와 Maven, Tomcat 9 및 Oracle DB를 준비합니다. Java 소스 호환 수준은 8이며 JDBC 드라이버는 JDK 11 이상이 필요합니다.
2. 새 테스트용 스키마에서 [테이블과 예시 단어](db/schema.sql)를 실행합니다. 기존 DB에는 실행하지 마세요.
3. 서버를 실행하는 계정의 홈 디렉터리에 UTF-8 형식의 `.ex06_2-db.properties` 파일을 작성합니다. 아래 예시를 본인 환경에 맞게 바꿉니다.

```properties
DB_URL=jdbc:oracle:thin:@//localhost:1521/XEPDB1
DB_USER=YOUR_DB_USER
DB_PASSWORD=YOUR_DB_PASSWORD
```

4. 프로젝트 루트에서 `mvn clean package`를 실행합니다. 새 Tomcat 인스턴스에 `target/ROOT.war`를 루트 경로로 배포한 후 홈에서 가입하고 로그인합니다.

## 검증

[컨트롤러 테스트](src/test/java/org/zerock/controller/WordControllerTest.java)는 DB 없이 실행됩니다. 점수 반올림과 중복 저장 방지, 빈 퀴즈, 유효하지 않은 선택, 다른 계정 및 만료된 응시를 확인합니다. 실제 DB와 브라우저 연동은 별도 확인이 필요합니다.
