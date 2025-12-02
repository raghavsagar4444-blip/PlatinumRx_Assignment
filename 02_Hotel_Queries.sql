--------------------------------------------------------
-- 1. For every user, get user_id and last booked room_no
--------------------------------------------------------
SELECT u.user_id, b.room_no
FROM users u
JOIN bookings b ON u.user_id = b.user_id
WHERE b.booking_date = (
    SELECT MAX(b2.booking_date)
    FROM bookings b2
    WHERE b2.user_id = u.user_id
);


--------------------------------------------------------
-- 2. Get booking_id and total billing amount
--    of bookings created in November 2021
--------------------------------------------------------
SELECT
    bc.booking_id,
    SUM(bc.item_quantity * i.item_rate) AS total_bill_amount
FROM booking_commercials bc
JOIN items i ON bc.item_id = i.item_id
JOIN bookings b ON bc.booking_id = b.booking_id
WHERE MONTH(b.booking_date) = 11
  AND YEAR(b.booking_date) = 2021
GROUP BY bc.booking_id;


--------------------------------------------------------
-- 3. Get bill_id and bill amount of all bills
--    raised in October 2021 having bill amount > 1000
--------------------------------------------------------
SELECT
    bc.bill_id,
    SUM(bc.item_quantity * i.item_rate) AS bill_amount
FROM booking_commercials bc
JOIN items i ON bc.item_id = i.item_id
WHERE MONTH(bc.bill_date) = 10
  AND YEAR(bc.bill_date) = 2021
GROUP BY bc.bill_id
HAVING bill_amount > 1000;


--------------------------------------------------------
-- 4. Most ordered and least ordered item each month of 2021
--------------------------------------------------------
WITH item_monthly AS (
    SELECT
        i.item_id,
        i.item_name,
        MONTH(bc.bill_date) AS month_no,
        SUM(bc.item_quantity) AS total_qty
    FROM booking_commercials bc
    JOIN items i ON bc.item_id = i.item_id
    WHERE YEAR(bc.bill_date) = 2021
    GROUP BY i.item_id, i.item_name, MONTH(bc.bill_date)
),
ranked_items AS (
    SELECT
        *,
        RANK() OVER (PARTITION BY month_no ORDER BY total_qty DESC) AS rn_max,
        RANK() OVER (PARTITION BY month_no ORDER BY total_qty ASC) AS rn_min
    FROM item_monthly
)
SELECT
    month_no,
    item_name,
    total_qty,
    CASE
        WHEN rn_max = 1 THEN 'Most Ordered'
        WHEN rn_min = 1 THEN 'Least Ordered'
    END AS order_status
FROM ranked_items
WHERE rn_max = 1 OR rn_min = 1
ORDER BY month_no, order_status;


--------------------------------------------------------
-- 5. Customers with the second highest bill value
--    of each month of 2021
--------------------------------------------------------
WITH bill_monthly AS (
    SELECT
        b.user_id,
        MONTH(bc.bill_date) AS month_no,
        bc.bill_id,
        SUM(bc.item_quantity * i.item_rate) AS bill_amount
    FROM booking_commercials bc
    JOIN items i ON bc.item_id = i.item_id
    JOIN bookings b ON bc.booking_id = b.booking_id
    WHERE YEAR(bc.bill_date) = 2021
    GROUP BY b.user_id, bc.bill_id, MONTH(bc.bill_date)
),
ranked_bills AS (
    SELECT
        *,
        DENSE_RANK() OVER (PARTITION BY month_no ORDER BY bill_amount DESC) AS bill_rank
    FROM bill_monthly
)
SELECT
    rb.month_no,
    u.name AS customer_name,
    rb.bill_id,
    rb.bill_amount
FROM ranked_bills rb
JOIN users u ON rb.user_id = u.user_id
WHERE bill_rank = 2
ORDER BY rb.month_no;
