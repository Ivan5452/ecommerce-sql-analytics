-- Monthly GMV: total value of completed orders per month
SELECT
	date_trunc('month', o.order_date )::date AS MONTH,
	SUM(oi.quantity * oi.unit_price ) AS gmv
FROM
	order_items oi
JOIN orders o
		USING (order_id)
WHERE
	o.status = 'completed'
GROUP BY
	1
ORDER BY
	1;
-- Monthly Revenue: total payments received per month
SELECT
	date_trunc('month', payment_date)::date AS MONTH,
	sum(amount) AS revenue
FROM
	payments
GROUP BY
	1
ORDER BY
	1;
-- Monthly AOV: average value per completed order
SELECT
	date_trunc('month', o.order_date ):: date AS MONTH,
	round(SUM(oi.quantity * oi.unit_price )/ count(DISTINCT o.order_id), 3) AS aov
FROM
	order_items oi
JOIN orders o
		USING (order_id)
WHERE
	o.status = 'completed'
GROUP BY
	1
ORDER BY
	1;
-- Overall LTV: average revenue per registered user (includes users with 0 purchases)
SELECT
	sum(p.amount) / (count(DISTINCT u.user_id)) AS ltv
FROM
	users u
LEFT JOIN orders o ON
	u.user_id = o.user_id
	AND o.status = 'completed'
LEFT JOIN payments p
		USING (order_id);
-- Conversion Rate: share of registered users who completed at least one order
SELECT
	count(DISTINCT o.user_id)::NUMERIC / count(DISTINCT u.user_id) AS conversion_rate
FROM
	users u
LEFT JOIN orders o
ON
	u.user_id = o.user_id
	AND o.status = 'completed';
