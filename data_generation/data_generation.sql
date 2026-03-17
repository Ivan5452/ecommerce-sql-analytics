SELECT
	setseed(0.3);

DO $$ 
BEGIN
    PERFORM set_config('analysis.date', '2026-03-10', FALSE);
END $$;

INSERT
	INTO
	users (registration_date,
	country,
	device_type,
	email)

SELECT
	date '2026-03-10' - (random() * 365)::int,
	(ARRAY['USA',
	'Germany',
	'France',
	'Poland',
	'Ukraine'])
    [floor(random()* 5 + 1)],
	(ARRAY['mobile',
	'desktop',
	'tablet'])
    [floor(random()* 3 + 1)],
	'user_' || gs || '@example.com'
FROM
	generate_series(1, 5000) AS gs;

INSERT
	INTO
	products (category,
	price,
	product_name)

SELECT
	(ARRAY['Electronics',
	'Clothing',
	'Home',
	'Sports',
	'Books'])
    [floor(random()* 5 + 1)],
	round((random()* 500 + 10)::NUMERIC, 2),
	'Product_' || gs
FROM
	generate_series(1, 100) AS gs;

INSERT
	INTO
	orders (user_id,
	order_date,
	status)

SELECT
	u.user_id,
	LEAST(
        u.registration_date + (random()* 120)::int * INTERVAL '1 day',
        date '2026-03-10'
    ),
	(ARRAY['pending',
	'completed',
	'cancelled',
	'refunded'])
    [floor(random()* 4 + 1)]
FROM
	users u
JOIN generate_series(1, 10) g
ON
	random() < 0.4;

INSERT
	INTO
	order_items (order_id,
	product_id,
	quantity,
	unit_price)
SELECT
	o.order_id,
	p.product_id,
	(random() * 3 + 1)::int,
	p.price
FROM
	orders o
JOIN LATERAL (
	SELECT
		product_id,
		price
	FROM
		products
	ORDER BY
		random() + (o.order_id * 0)
	LIMIT (random() * 3 + 1 + (o.order_id * 0))::int 
) p ON
	TRUE;

INSERT
	INTO
	payments (order_id,
	payment_date,
	amount,
	payment_method)

SELECT
	o.order_id,
	o.order_date + INTERVAL '1 hour',
	(
	SELECT
		sum(quantity * unit_price)
	FROM
		order_items oi
	WHERE
		oi.order_id = o.order_id
    ),
	(ARRAY['card',
	'paypal',
	'apple_pay',
	'google_pay'])
    [floor(random()* 4 + 1)]
FROM
	orders o
WHERE
	o.status = 'completed';
