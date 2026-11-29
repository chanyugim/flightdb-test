-- 제출 시드 전용 읽기 검증. schema.sql → seed_reference.sql → seed_submission.sql 적용 후 실행.
-- 예매·취소 등으로 데이터를 바꾸기 전에 실행하고, actual=expected 및 issue_count=0을 확인할 것.
USE airline_reservation;
SET NAMES utf8mb4;
SET time_zone = '+09:00';

SELECT 'flight' AS table_name, COUNT(*) AS actual, 21 AS expected FROM flight
UNION ALL SELECT 'seat', COUNT(*), 3696 FROM seat
UNION ALL SELECT 'member_account', COUNT(*), 4 FROM member_account
UNION ALL SELECT 'promotion', COUNT(*), 3 FROM promotion
UNION ALL SELECT 'reservation', COUNT(*), 9 FROM reservation
UNION ALL SELECT 'reservation_detail', COUNT(*), 10 FROM reservation_detail
UNION ALL SELECT 'point_history', COUNT(*), 8 FROM point_history
UNION ALL SELECT 'inquiry', COUNT(*), 7 FROM inquiry;

SELECT '비회원 할인 또는 포인트' AS check_name, COUNT(*) AS issue_count
FROM reservation WHERE member_id IS NULL AND (promotion_id IS NOT NULL OR used_points <> 0);

SELECT '예약 금액 불일치' AS check_name, COUNT(*) AS issue_count
FROM (
 SELECT r.reservation_no
 FROM reservation r JOIN reservation_detail d ON d.reservation_no=r.reservation_no
 JOIN seat s ON s.seat_id=d.seat_id JOIN flight f ON f.flight_id=s.flight_id
 LEFT JOIN promotion p ON p.promotion_id=r.promotion_id
 GROUP BY r.reservation_no, r.final_amount, r.used_points, p.discount_rate
 HAVING r.final_amount <> SUM(f.base_price) - FLOOR(SUM(f.base_price)*COALESCE(p.discount_rate,0)/100) - r.used_points
) x;

SELECT '프로모션 예약일 범위 위반' AS check_name, COUNT(*) AS issue_count
FROM reservation r JOIN promotion p ON p.promotion_id=r.promotion_id
WHERE r.reserved_at < p.start_at OR r.reserved_at > p.end_at;

SELECT '좌석 중복 확정' AS check_name, COUNT(*) AS issue_count
FROM (SELECT d.seat_id FROM reservation_detail d JOIN reservation r ON r.reservation_no=d.reservation_no
WHERE r.reservation_status='확정' GROUP BY d.seat_id HAVING COUNT(*)>1) x;

SELECT '좌석 상태 불일치' AS check_name, COUNT(*) AS issue_count
FROM seat s WHERE s.is_available = EXISTS (
 SELECT 1 FROM reservation_detail d JOIN reservation r ON r.reservation_no=d.reservation_no
 WHERE d.seat_id=s.seat_id AND r.reservation_status='확정'
);

SELECT '잔여석 불일치' AS check_name, COUNT(*) AS issue_count
FROM flight f WHERE f.remaining_seats <> (SELECT COUNT(*) FROM seat s WHERE s.flight_id=f.flight_id AND s.is_available=TRUE);

SELECT '포인트 최종 잔액 불일치' AS check_name, COUNT(*) AS issue_count
FROM member_account m WHERE m.point_balance <> COALESCE((
 SELECT SUM(CASE WHEN h.change_type IN ('적립','반환') THEN h.change_amount ELSE -h.change_amount END)
 FROM point_history h JOIN reservation r ON r.reservation_no=h.reservation_no WHERE r.member_id=m.member_id
),0);

SELECT '포인트 중간 잔액 불일치' AS check_name, COUNT(*) AS issue_count
FROM (
 SELECT h.balance_after, SUM(CASE WHEN h.change_type IN ('적립','반환') THEN h.change_amount ELSE -h.change_amount END)
 OVER (PARTITION BY r.member_id ORDER BY h.occurred_at,h.point_history_id ROWS UNBOUNDED PRECEDING) AS expected_balance
 FROM point_history h JOIN reservation r ON r.reservation_no=h.reservation_no
) x WHERE balance_after <> expected_balance;

SELECT '등급 적립액 불일치' AS check_name, COUNT(*) AS issue_count
FROM point_history h JOIN reservation r ON r.reservation_no=h.reservation_no
JOIN member_account m ON m.member_id=r.member_id JOIN member_grade g ON g.grade_code=m.grade_code
WHERE h.change_type='적립' AND h.change_amount <> FLOOR(r.final_amount*g.point_rate/100);

SELECT '왕복 시연 조합' AS check_name, COUNT(*) AS actual, 2 AS expected
FROM flight a JOIN flight b ON b.departure_airport_id=a.arrival_airport_id AND b.arrival_airport_id=a.departure_airport_id
JOIN airport d ON d.airport_id=a.departure_airport_id JOIN airport r ON r.airport_id=a.arrival_airport_id
WHERE d.iata_code='ICN' AND r.iata_code='NRT' AND DATE(a.departure_at)='2026-12-03'
AND DATE(b.departure_at)='2026-12-07' AND a.arrival_at < b.departure_at;

-- 2026-11-29 기준 회원 이용 완료 노선은 honggildong의 GMP→CJU 1건.
SELECT r.member_id, dep.iata_code AS departure, arr.iata_code AS arrival, COUNT(DISTINCT r.reservation_no) AS bookings
FROM reservation r JOIN reservation_detail d ON d.reservation_no=r.reservation_no
JOIN seat s ON s.seat_id=d.seat_id JOIN flight f ON f.flight_id=s.flight_id
JOIN airport dep ON dep.airport_id=f.departure_airport_id JOIN airport arr ON arr.airport_id=f.arrival_airport_id
WHERE r.member_id IS NOT NULL AND r.reservation_status='확정' AND f.flight_status<>'결항'
AND f.arrival_at<='2026-11-29 23:59:59' AND r.reserved_at<='2026-11-29 23:59:59'
GROUP BY r.member_id, dep.iata_code, arr.iata_code;
