-- Top 10 Products: units sold, order count, revenue and avg revenue per order
SELECT
	p.product_name ,
	p.category ,
	sum(oi.quantity) AS units_sold,
	count(DISTINCT oi.order_id ) AS order_count,
	sum(oi.quantity * oi.unit_price ) AS revenue,
	round(sum(oi.quantity * oi.unit_price) / count(DISTINCT oi.order_id), 2) 
AS avg_product_revenue_per_order
FROM
	order_items oi
JOIN products p
		USING(product_id)
JOIN orders o
		USING(order_id)
WHERE
	o.status = 'completed'
GROUP BY
	1,
	2
ORDER BY
	revenue DESC
LIMIT 10;
-- Category Performance: revenue, avg unit price and revenue share per category
SELECT
	p.category ,
	sum(oi.quantity * oi.unit_price ) AS total_category_revenue,
	sum(oi.quantity * oi.unit_price ) / sum(oi.quantity) AS avg_unit_price_per_category,
	round(sum(oi.quantity * oi.unit_price ) / sum(sum(oi.quantity * oi.unit_price )) OVER() * 100, 1) AS revenue_share_pct
FROM
	products p
JOIN order_items oi
		USING (product_id)
JOIN orders o
		USING(order_id)
WHERE
	o.status = 'completed'
GROUP BY
	1
ORDER BY
	2 DESC ;
-- ABC Analysis: products ranked by cumulative revenue contribution (A=top 80%, B=next 15%, C=rest)
WITH product_revenue AS (
SELECT
	p.product_name,
	sum(oi.quantity * oi.unit_price ) AS revenue
FROM
	products p
JOIN order_items oi
		USING(product_id)
JOIN orders o
		USING(order_id)
WHERE
	o.status = 'completed'
GROUP BY
	1 
), 
cumulative_metrics AS (
SELECT
	*,
	sum(revenue) OVER(ORDER BY revenue DESC) AS running_total,
	sum(revenue) OVER() total_revenue
FROM
	product_revenue 
)
SELECT
	product_name,
	revenue,
	round(running_total / total_revenue * 100, 1) AS cumulative_share_pct,
	CASE
		WHEN running_total / total_revenue * 100 <= 80 THEN 'A'
		WHEN running_total / total_revenue * 100 <= 95 THEN 'B'
		ELSE 'C'
	END AS abc_category
FROM
	cumulative_metrics
ORDER BY
	revenue DESC;
