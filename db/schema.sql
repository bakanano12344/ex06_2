-- Run in an empty Oracle schema.
CREATE TABLE tbl_member (
  user_id VARCHAR2(64 CHAR) PRIMARY KEY,
  user_pw VARCHAR2(100 CHAR) NOT NULL,
  user_name VARCHAR2(80 CHAR) NOT NULL,
  user_email VARCHAR2(254 CHAR) NOT NULL,
  reg_date DATE DEFAULT SYSDATE NOT NULL
);
CREATE TABLE tbl_member_auth (
  user_id VARCHAR2(64 CHAR) REFERENCES tbl_member(user_id),
  auth VARCHAR2(40 CHAR) NOT NULL,
  PRIMARY KEY(user_id, auth)
);
CREATE TABLE tbl_word (
  word_id NUMBER PRIMARY KEY,
  word_spell VARCHAR2(128 CHAR) NOT NULL,
  word_mean VARCHAR2(256 CHAR) NOT NULL,
  word_level NUMBER(2) NOT NULL,
  word_day NUMBER(5) NOT NULL,
  UNIQUE(word_level, word_day, word_spell)
);
CREATE TABLE tbl_my_score (
  user_id VARCHAR2(64 CHAR) REFERENCES tbl_member(user_id),
  word_level NUMBER(2) NOT NULL,
  word_day NUMBER(5) NOT NULL,
  score NUMBER(3) NOT NULL CHECK(score BETWEEN 0 AND 100),
  update_date DATE DEFAULT SYSDATE NOT NULL,
  PRIMARY KEY(user_id, word_level, word_day)
);
INSERT ALL
  INTO tbl_word VALUES (1,'apple','사과',1,1)
  INTO tbl_word VALUES (2,'rain','비',1,1)
  INTO tbl_word VALUES (3,'window','창문',1,1)
  INTO tbl_word VALUES (4,'river','강',1,1)
  INTO tbl_word VALUES (5,'predict','예측하다',2,1)
  INTO tbl_word VALUES (6,'compare','비교하다',2,1)
  INTO tbl_word VALUES (7,'coherent','일관성 있는',3,1)
  INTO tbl_word VALUES (8,'ambiguous','모호한',3,1)
SELECT 1 FROM dual;
COMMIT;
