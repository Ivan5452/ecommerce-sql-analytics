-- Cohort Retention: monthly retention rate for each registration cohort
-- month_number calculated via EXTRACT to avoid interval edge cases
WITH user_cohorts AS (
SELECT
	u.user_id ,
	date_trunc('month', u.registration_date)::date AS cohort_month
FROM
	users u 
),
cohort_size AS (
SELECT
	cohort_month ,
	count(user_id) AS total_users
FROM
	user_cohorts
GROUP BY
	1
),
activity AS (
SELECT
	DISTINCT o.user_id ,
	date_trunc('month', o.order_date )::date AS activity_month
FROM
	orders o
WHERE
	o.status = 'completed'
)
SELECT
	uc.cohort_month,
	(EXTRACT(YEAR FROM a.activity_month)- EXTRACT(YEAR FROM uc.cohort_month)) * 12 +
(EXTRACT(MONTH FROM a.activity_month)- EXTRACT(MONTH FROM uc.cohort_month)) AS month_number,
	count(DISTINCT a.user_id ) AS active_users,
	cs.total_users,
	round(count(DISTINCT a.user_id )::NUMERIC / cs.total_users * 100, 2) AS retention_rate
FROM
	user_cohorts uc
JOIN activity a
		USING(user_id)
JOIN cohort_size cs
		USING(cohort_month)
GROUP BY
	1,
	2,
	4
ORDER BY
	1,
	2;
-- Cohort LTV: cumulative revenue and LTV per user for each cohort over time
WITH user_cohorts AS (
SELECT
	u.user_id ,
	date_trunc('month', u.registration_date)::date AS cohort_month
FROM
	users u 
),
cohort_size AS (
SELECT
	cohort_month ,
	count(user_id) AS total_users
FROM
	user_cohorts
GROUP BY
	1
),
payment_data AS (
SELECT
	uc.cohort_month,
	uc.user_id,
	p.amount,
	(EXTRACT(YEAR FROM p.payment_date) - EXTRACT(YEAR FROM uc.cohort_month)) * 12 +
(EXTRACT(MONTH FROM p.payment_date) - EXTRACT(MONTH FROM uc.cohort_month)) AS month_number
FROM
	user_cohorts uc
JOIN orders o
		USING(user_id)
JOIN payments p
		USING(order_id)
WHERE
	o.status = 'completed'
),
monthly_revenue AS (
SELECT
	cohort_month ,
	month_number ,
	sum(amount) AS revenue
FROM
	payment_data
GROUP BY
	1,
	2
)
SELECT
	r.cohort_month,
	r.month_number ,
	cs.total_users ,
	sum(r.revenue) OVER(PARTITION BY r.cohort_month ORDER BY r.month_number) AS cumulative_revenue,
	round(sum(r.revenue) OVER(PARTITION BY r.cohort_month ORDER BY r.month_number)/ cs.total_users, 2) AS cumulative_ltv
FROM
	monthly_revenue r
JOIN cohort_size cs
		USING(cohort_month)
ORDER BY
	1,
	2;
-- LTV by Country: total revenue, user count and avg LTV per country
SELECT
	u.country ,
	sum(p.amount) AS total_revenue,
	count(DISTINCT u.user_id) AS total_users,
	round(sum(p.amount)::NUMERIC / count(DISTINCT u.user_id), 2) AS ltv_by_country
FROM
	users u
LEFT JOIN orders o ON
	u.user_id = o.user_id
	AND o.status = 'completed'
LEFT JOIN payments p
		USING(order_id)
GROUP BY
	1
ORDER BY
	4 DESC,
	2 DESC;
-- LTV by Device: total revenue, user count and avg LTV per device type
SELECT
	u.device_type ,
	sum(p.amount) AS total_revenue,
	count(DISTINCT u.user_id) AS total_users,
	round(sum(p.amount)::NUMERIC / count(DISTINCT u.user_id), 2) AS ltv_by_device
FROM
	users u
LEFT JOIN orders o ON
	u.user_id = o.user_id
	AND o.status = 'completed'
LEFT JOIN payments p
		USING(order_id)
GROUP BY
	1
ORDER BY
	4 DESC,
	2 DESC;
-- RFM Segmentation: score each user 1-5 on Recency, Frequency, Monetary
-- reference date fixed at 2026-03-10 to match data generation cutoff
WITH rfm AS (
SELECT
	o.user_id ,
	DATE '2026-03-10' - max(o.order_date)::date AS r,
	count(o.order_id) AS f,
	sum(p.amount) AS m
FROM
	orders o
JOIN payments p
		USING(order_id)
WHERE
	o.status = 'completed'
GROUP BY
	1
),
rfm_scores AS (
SELECT
	user_id ,
	NTILE(5) OVER(ORDER BY r DESC) AS r_score,
	NTILE(5) OVER(ORDER BY f ) AS f_score,
	NTILE(5) OVER(ORDER BY m ) AS m_score
FROM
	rfm
)
SELECT
	user_id ,
	r_score ,
	f_score ,
	m_score,
	concat(r_score , f_score , m_score ) AS rfm_segment,
	CASE
		WHEN r_score >= 4
		AND f_score >= 4
		AND m_score >= 4 THEN 'VIP'
		WHEN r_score >= 3
		AND f_score >= 3 THEN 'Loyal'
		WHEN r_score <= 2
		AND f_score <= 2 THEN 'Risk'
		ELSE 'Regular'
	END AS segment
FROM
	rfm_scores;
