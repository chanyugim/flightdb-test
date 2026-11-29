-- 제출용 데이터 시드
-- 실행 순서 (MySQL 8.0, backend 폴더에서 mysql --default-character-set=utf8mb4 -u root -p 실행)
--   SOURCE database/schema.sql;
--   SOURCE database/seed_reference.sql;
--   SOURCE database/seed_submission.sql;
-- 초기 DB에 각 파일을 한 번씩 실행하고, 성공을 확인한 뒤 다음 파일을 실행.
-- 다른 시드나 회원·항공편 등 예시 데이터가 있는 DB에는 적용하지 않음.
-- 시연용 계정은 로컬 제출·시연 환경에서 사용.
USE airline_reservation;
SET NAMES utf8mb4;
SET time_zone = '+09:00';
START TRANSACTION;

INSERT INTO promotion (promotion_name, discount_rate, start_at, end_at) VALUES
('겨울 회원 할인',10.00,'2026-11-24 00:00:00','2027-01-15 23:59:59'),
('연말 항공권 할인',15.00,'2026-11-24 00:00:00','2026-12-31 23:59:59'),
('새해 준비 회원 할인',5.00,'2026-11-24 00:00:00','2027-01-31 23:59:59');

-- 프로모션은 예약 시점의 유효 기간을 확인하며, 로그인한 회원만 적용 가능함.
-- 국가·노선·항공사별 제한은 없으며, 항공편 출발일에 따른 할인도 아님.
-- 일반 회원 계정은 모두 Test1234! 비밀번호를 사용함. 관리자 계정은 Admin1234!임.
-- 비회원 예약은 예약번호·이메일·전화번호로 조회함. 비회원 문의 조회 비밀번호는 Guest1234!임.
-- 시연용 계정이므로 실제 개인정보가 아닌 예시 연락처와 생년월일을 사용함.
INSERT INTO member_account (member_id,grade_code,password_hash,name,birth_date,gender,phone,point_balance,role_type) VALUES
('honggildong','BASIC','$argon2id$v=19$m=65536,t=3,p=4$Z1oY/3LqOCeNpOyYqE3u4A$V+wDtLGFNhZm/7cuqraJEOSw6eJbMZrtPkK6X0i42u4','홍길동','2000-01-01','M','010-2345-6789',3100,'일반'),
('leeyounghee','BASIC','$argon2id$v=19$m=65536,t=3,p=4$Z1oY/3LqOCeNpOyYqE3u4A$V+wDtLGFNhZm/7cuqraJEOSw6eJbMZrtPkK6X0i42u4','이영희','2001-03-15','F','010-3456-7890',5290,'일반'),
('kimminsu','BASIC','$argon2id$v=19$m=65536,t=3,p=4$Z1oY/3LqOCeNpOyYqE3u4A$V+wDtLGFNhZm/7cuqraJEOSw6eJbMZrtPkK6X0i42u4','김민수','2000-08-22','M','010-4567-8901',807,'일반'),
('admin','BASIC','$argon2id$v=19$m=65536,t=3,p=4$mw8DTpe3pXYGmkwxPLto5Q$u56nTOUHV4n3kZxT0MTl/DgJvL18uSFOFkihZiQrm1g','항공서비스 관리자','1990-01-01','M','010-0000-0000',0,'관리자');

-- 시연용 항공편 21편: 예정 18편, 지연 1편, 결항 1편, 완료 1편
-- 왕복 검색: ICN→NRT 2026-12-03 / NRT→ICN 2026-12-07 (모든 시각은 한국 시간)
INSERT INTO flight (airline_id,departure_airport_id,arrival_airport_id,flight_status,departure_at,arrival_at,base_price,remaining_seats)
SELECT a.airline_id,d.airport_id,r.airport_id,x.status,x.departure_at,x.arrival_at,x.price,0
FROM (
 SELECT 'KE' airline,'ICN' dep,'NRT' arr,'예정' status,'2026-12-03 09:00:00' departure_at,'2026-12-03 11:30:00' arrival_at,250000 price
 UNION ALL SELECT 'OZ','ICN','NRT','예정','2026-12-03 10:30:00','2026-12-03 13:00:00',230000
 UNION ALL SELECT '7C','ICN','NRT','예정','2026-12-04 13:20:00','2026-12-04 15:50:00',180000
 UNION ALL SELECT 'LJ','ICN','NRT','지연','2026-12-05 17:00:00','2026-12-05 19:30:00',170000
 UNION ALL SELECT 'KE','ICN','HND','예정','2026-12-06 08:00:00','2026-12-06 10:20:00',280000
 UNION ALL SELECT 'OZ','ICN','HND','예정','2026-12-07 18:00:00','2026-12-07 20:20:00',260000
 UNION ALL SELECT 'KE','ICN','KIX','예정','2026-12-08 09:30:00','2026-12-08 11:20:00',220000
 UNION ALL SELECT '7C','ICN','KIX','예정','2026-12-09 14:00:00','2026-12-09 15:50:00',160000
 UNION ALL SELECT 'KE','ICN','FUK','예정','2026-12-10 08:30:00','2026-12-10 10:00:00',180000
 UNION ALL SELECT 'LJ','ICN','FUK','예정','2026-12-11 16:30:00','2026-12-11 18:00:00',140000
 UNION ALL SELECT 'KE','GMP','CJU','예정','2026-12-12 08:00:00','2026-12-12 09:10:00',90000
 UNION ALL SELECT 'OZ','GMP','CJU','예정','2026-12-13 10:00:00','2026-12-13 11:10:00',85000
 UNION ALL SELECT '7C','GMP','CJU','예정','2026-12-14 13:00:00','2026-12-14 14:10:00',70000
 UNION ALL SELECT 'BX','PUS','CJU','예정','2026-12-15 09:00:00','2026-12-15 10:00:00',65000
 UNION ALL SELECT 'KE','ICN','BKK','예정','2026-12-18 09:00:00','2026-12-18 13:00:00',420000
 UNION ALL SELECT 'KE','ICN','TPE','예정','2026-12-20 11:00:00','2026-12-20 13:00:00',210000
 UNION ALL SELECT 'OZ','ICN','TPE','예정','2026-12-24 15:00:00','2026-12-24 17:00:00',195000
 UNION ALL SELECT 'KE','ICN','SIN','예정','2026-12-30 08:00:00','2026-12-30 14:20:00',480000
 UNION ALL SELECT '7C','ICN','NRT','결항','2026-12-16 09:00:00','2026-12-16 11:30:00',175000
 UNION ALL SELECT 'KE','NRT','ICN','예정','2026-12-07 14:00:00','2026-12-07 16:30:00',240000
 UNION ALL SELECT 'OZ','GMP','CJU','완료','2026-11-20 10:00:00','2026-11-20 11:10:00',85000
) x
JOIN airline a ON a.iata_code=x.airline
JOIN airport d ON d.iata_code=x.dep
JOIN airport r ON r.iata_code=x.arr;

-- 편당 176석: 퍼스트 8석, 비즈니스 24석, 이코노미 144석
INSERT INTO seat (flight_id,seat_no,seat_class,is_available)
SELECT f.flight_id,CONCAT(n.row_no,c.letter),CASE WHEN n.row_no<=2 THEN '퍼스트' WHEN n.row_no<=8 THEN '비즈니스' ELSE '이코노미' END,TRUE
FROM flight f
CROSS JOIN (
 SELECT 1 row_no UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4
 UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8
 UNION ALL SELECT 10 UNION ALL SELECT 11 UNION ALL SELECT 12 UNION ALL SELECT 13
 UNION ALL SELECT 14 UNION ALL SELECT 15 UNION ALL SELECT 16 UNION ALL SELECT 17
 UNION ALL SELECT 18 UNION ALL SELECT 19 UNION ALL SELECT 20 UNION ALL SELECT 21
 UNION ALL SELECT 22 UNION ALL SELECT 23 UNION ALL SELECT 24 UNION ALL SELECT 25
 UNION ALL SELECT 26 UNION ALL SELECT 27 UNION ALL SELECT 28 UNION ALL SELECT 29
 UNION ALL SELECT 30 UNION ALL SELECT 31 UNION ALL SELECT 32 UNION ALL SELECT 33
) n
CROSS JOIN (SELECT 'A' letter UNION ALL SELECT 'B' UNION ALL SELECT 'C' UNION ALL SELECT 'D' UNION ALL SELECT 'E' UNION ALL SELECT 'F') c
WHERE n.row_no>=10 OR c.letter IN ('A','B','C','D');

-- 완료된 11월 20일 탑승 기록을 포함해 회원별 이용 노선 조회도 확인할 수 있음.
-- 비회원 예약 3건은 프로모션·포인트 없이 기본 운임으로 저장함.
INSERT INTO reservation (reservation_no,member_id,promotion_id,booker_name,booker_phone,booker_email,booker_birth_date,used_points,final_amount,reserved_at,reservation_status) VALUES
('R202611240001','honggildong',(SELECT promotion_id FROM promotion WHERE promotion_name='겨울 회원 할인' ORDER BY promotion_id DESC LIMIT 1),'홍길동','010-2345-6789','honggildong@example.com','2000-01-01',0,225000,'2026-11-24 10:00:00','확정'),
('R202611240002',NULL,NULL,'김비회원','010-5555-1234','guest@example.com','1998-05-12',0,180000,'2026-11-24 11:00:00','확정'),
('R202611240003','honggildong',NULL,'홍길동','010-2345-6789','honggildong@example.com','2000-01-01',0,90000,'2026-11-23 09:00:00','취소'),
('R202611240004',NULL,NULL,'이서연','010-5678-9012','seoyeon@example.com','1999-04-11',0,280000,'2026-11-24 11:30:00','확정'),
('R202611240005',NULL,NULL,'최민준','010-6789-0123','minjun@example.com','1997-09-03',0,70000,'2026-11-24 12:30:00','확정'),
('R202611240006','leeyounghee',(SELECT promotion_id FROM promotion WHERE promotion_name='겨울 회원 할인' ORDER BY promotion_id DESC LIMIT 1),'이영희','010-3456-7890','leeyounghee@example.com','2001-03-15',0,234000,'2026-11-24 09:00:00','확정'),
('R202611240007','leeyounghee',(SELECT promotion_id FROM promotion WHERE promotion_name='겨울 회원 할인' ORDER BY promotion_id DESC LIMIT 1),'이영희','010-3456-7890','leeyounghee@example.com','2001-03-15',1000,395000,'2026-11-24 13:00:00','확정'),
('R202611240008','kimminsu',(SELECT promotion_id FROM promotion WHERE promotion_name='새해 준비 회원 할인' ORDER BY promotion_id DESC LIMIT 1),'김민수','010-4567-8901','kimminsu@example.com','2000-08-22',0,80750,'2026-11-24 14:00:00','확정'),
('R202611190001','honggildong',NULL,'홍길동','010-2345-6789','honggildong@example.com','2000-01-01',0,85000,'2026-11-19 10:00:00','확정');

INSERT INTO reservation_detail (reservation_no,seat_id,passenger_name,passenger_birth_date)
SELECT x.reservation_no,s.seat_id,x.passenger,x.birth_date
FROM (SELECT 'R202611240001' reservation_no,'홍길동' passenger,'2000-01-01' birth_date,'KE' airline,'ICN' dep,'NRT' arr,'2026-12-03 09:00:00' departure_at,'10A' seat_no
 UNION ALL SELECT 'R202611240002','김비회원','1998-05-12','7C','ICN','NRT','2026-12-04 13:20:00','10B'
 UNION ALL SELECT 'R202611240003','홍길동','2000-01-01','KE','GMP','CJU','2026-12-12 08:00:00','10C'
 UNION ALL SELECT 'R202611240004','이서연','1999-04-11','KE','ICN','HND','2026-12-06 08:00:00','10A'
 UNION ALL SELECT 'R202611240005','최민준','1997-09-03','7C','GMP','CJU','2026-12-14 13:00:00','10A'
 UNION ALL SELECT 'R202611240006','이영희','2001-03-15','OZ','ICN','HND','2026-12-07 18:00:00','10A'
 UNION ALL SELECT 'R202611240007','이영희','2001-03-15','KE','ICN','KIX','2026-12-08 09:30:00','3A'
 UNION ALL SELECT 'R202611240007','오민지','1999-12-05','KE','ICN','KIX','2026-12-08 09:30:00','3B'
 UNION ALL SELECT 'R202611240008','김민수','2000-08-22','OZ','GMP','CJU','2026-12-13 10:00:00','10A'
 UNION ALL SELECT 'R202611190001','홍길동','2000-01-01','OZ','GMP','CJU','2026-11-20 10:00:00','10A') x
JOIN flight f ON f.departure_at=x.departure_at JOIN airline a ON a.airline_id=f.airline_id AND a.iata_code=x.airline
JOIN airport d ON d.airport_id=f.departure_airport_id AND d.iata_code=x.dep JOIN airport r ON r.airport_id=f.arrival_airport_id AND r.iata_code=x.arr
JOIN seat s ON s.flight_id=f.flight_id AND s.seat_no=x.seat_no;
UPDATE seat s JOIN reservation_detail d ON d.seat_id=s.seat_id JOIN reservation r ON r.reservation_no=d.reservation_no SET s.is_available=FALSE WHERE r.reservation_status='확정';
UPDATE flight f SET f.remaining_seats=(SELECT COUNT(*) FROM seat s WHERE s.flight_id=f.flight_id AND s.is_available=TRUE);

INSERT INTO point_history (reservation_no,change_type,change_amount,balance_after,occurred_at) VALUES
('R202611190001','적립',850,850,'2026-11-19 10:00:00'),
('R202611240003','적립',900,1750,'2026-11-23 09:05:00'),('R202611240003','회수',900,850,'2026-11-23 09:10:00'),('R202611240001','적립',2250,3100,'2026-11-24 10:05:00'),('R202611240006','적립',2340,2340,'2026-11-24 09:05:00'),('R202611240007','사용',1000,1340,'2026-11-24 13:05:00'),('R202611240007','적립',3950,5290,'2026-11-24 13:06:00'),('R202611240008','적립',807,807,'2026-11-24 14:05:00');
INSERT INTO inquiry (member_id,reservation_no,author_name,author_phone,inquiry_password,subject,content,admin_reply,reply_status,created_at) VALUES
('honggildong','R202611240001','홍길동','010-2345-6789',NULL,'좌석 변경 문의','예약한 좌석을 다른 좌석으로 바꾸고 싶습니다.','현재는 예약 취소 후 다시 예약해 주세요.','답변완료','2026-11-24 13:00:00'),
(NULL,'R202611240002','김비회원','010-5555-1234','$argon2id$v=19$m=65536,t=3,p=4$LJY+HuI2H6GBUbFebEV9uQ$DIjyCUkA7xS7o8rtv7V55YoMVDut+3EhyXY7qRQprQ4','비회원 예약 조회','비회원 예약 내역을 확인하는 방법을 알려주세요.',NULL,'답변대기','2026-11-24 13:30:00'),
('honggildong',NULL,'홍길동','010-2345-6789',NULL,'포인트 사용 문의','적립된 포인트는 예약할 때 어떻게 사용할 수 있나요?','예약 단계에서 보유 포인트를 입력하여 사용할 수 있습니다.','답변완료','2026-11-24 14:00:00'),
(NULL,'R202611240004','이서연','010-5678-9012','$argon2id$v=19$m=65536,t=3,p=4$LJY+HuI2H6GBUbFebEV9uQ$DIjyCUkA7xS7o8rtv7V55YoMVDut+3EhyXY7qRQprQ4','수하물 규정 문의','기내에 반입할 수 있는 수하물의 크기와 무게를 알고 싶습니다.','기내 반입 수하물은 항공사별 규정이 다르므로 탑승 항공사의 안내를 확인해 주세요.','답변완료','2026-11-24 15:00:00'),
(NULL,'R202611240005','최민준','010-6789-0123','$argon2id$v=19$m=65536,t=3,p=4$LJY+HuI2H6GBUbFebEV9uQ$DIjyCUkA7xS7o8rtv7V55YoMVDut+3EhyXY7qRQprQ4','예약 변경 문의','예약한 항공편의 출발 시간을 변경할 수 있나요?',NULL,'답변대기','2026-11-24 15:30:00'),
('leeyounghee','R202611240007','이영희','010-3456-7890',NULL,'포인트 사용 내역 문의','예약할 때 사용한 포인트와 적립된 포인트를 확인하고 싶습니다.','예약에서 1,000P를 사용했고 결제 금액 기준으로 3,950P가 적립되었습니다.','답변완료','2026-11-24 15:45:00'),
('kimminsu','R202611240008','김민수','010-4567-8901',NULL,'제주 항공편 문의','예약한 제주행 항공편의 출발 공항을 확인하고 싶습니다.','GMP(김포공항)에서 출발하는 항공편입니다.','답변완료','2026-11-24 16:00:00');
COMMIT;
-- 적용 후 검증: SOURCE database/verify_submission.sql;
-- 정상 기대값: 항공편 21, 좌석 3696, 예약 9, 예약상세 10, 포인트내역 8, 문의 7.
-- 재실행하지 말 것. 기존 내부 테스트 시드와 혼합하지 않음.

