----------------------------------------------------------
-- 1. Revenue from each sales channel in a given year
----------------------------------------------------------
SELECT
    sales_channel,
    SUM(amount) AS total_revenue
FROM clinic_sales
WHERE YEAR(datetime) = 2021
GROUP BY sales_channel;


----------------------------------------------------------
-- 2. Top 10 most valuable customers for a given year
----------------------------------------------------------
SELECT
    cs.uid,
    cu.name,
    SUM(cs.amount) AS total_spent
FROM clinic_sales cs
JOIN customer cu ON cs.uid = cu.uid
WHERE YEAR(cs.datetime) = 2021
GROUP BY cs.uid, cu.name
ORDER BY total_spent DESC
LIMIT 10;


----------------------------------------------------------
-- 3. Month-wise revenue, expense, profit & status
----------------------------------------------------------
WITH revenue AS (
    SELECT
        cid,
        MONTH(datetime) AS month_no,
        SUM(amount) AS total_revenue
    FROM clinic_sales
    WHERE YEAR(datetime) = 2021
    GROUP BY cid, MONTH(datetime)
),
expense AS (
    SELECT
        cid,
        MONTH(datetime) AS month_no,
        SUM(amount) AS total_expense
    FROM expenses
    WHERE YEAR(datetime) = 2021
    GROUP BY cid, MONTH(datetime)
)
SELECT
    COALESCE(r.cid, e.cid) AS cid,
    COALESCE(r.month_no, e.month_no) AS month_no,
    COALESCE(total_revenue, 0) AS total_revenue,
    COALESCE(total_expense, 0) AS total_expense,
    (COALESCE(total_revenue, 0) - COALESCE(total_expense, 0)) AS profit,
    CASE
        WHEN COALESCE(total_revenue, 0) - COALESCE(total_expense, 0) > 0 THEN 'Profitable'
        ELSE 'Not Profitable'
    END AS status
FROM revenue r
FULL JOIN expense e
ON r.cid = e.cid AND r.month_no = e.month_no
ORDER BY cid, month_no;


----------------------------------------------------------
-- 4. For each city find the most profitable clinic for a given month
----------------------------------------------------------
WITH profit_per_clinic AS (
    SELECT
        c.cid,
        c.city,
        MONTH(cs.datetime) AS month_no,
        SUM(cs.amount) AS revenue,
        (SELECT COALESCE(SUM(amount), 0)
         FROM expenses e
         WHERE e.cid = c.cid AND MONTH(e.datetime) = MONTH(cs.datetime)) AS expense
    FROM clinics c
    JOIN clinic_sales cs ON c.cid = cs.cid
    WHERE YEAR(cs.datetime) = 2021
    GROUP BY c.cid, c.city, MONTH(cs.datetime)
)
SELECT *
FROM (
    SELECT
        cid,
        city,
        month_no,
        (revenue - expense) AS profit,
        RANK() OVER (PARTITION BY city, month_no ORDER BY (revenue - expense) DESC) AS rn
    FROM profit_per_clinic
) t
WHERE rn = 1
ORDER BY city, month_no;


----------------------------------------------------------
-- 5. For each state find the second least profitable clinic for a given month
----------------------------------------------------------
WITH profit_per_clinic AS (
    SELECT
        c.cid,
        c.state,
        MONTH(cs.datetime) AS month_no,
        SUM(cs.amount) AS revenue,
        (SELECT COALESCE(SUM(amount), 0)
         FROM expenses e
         WHERE e.cid = c.cid AND MONTH(e.datetime) = MONTH(cs.datetime)) AS expense
    FROM clinics c
    JOIN clinic_sales cs ON c.cid = cs.cid
    WHERE YEAR(cs.datetime) = 2021
    GROUP BY c.cid, c.state, MONTH(cs.datetime)
)
SELECT *
FROM (
    SELECT
        cid,
        state,
        month_no,
        (revenue - expense) AS profit,
        DENSE_RANK() OVER (PARTITION BY state, month_no ORDER BY (revenue - expense) ASC) AS rn
    FROM profit_per_clinic
) t
WHERE rn = 2
ORDER BY state, month_no;
