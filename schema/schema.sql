CREATE TABLE users (
user_id bigserial PRIMARY KEY,
registration_date date NOT NULL DEFAULT current_date,
country varchar(50) NOT NULL,
device_type varchar(20) CHECK (device_type IN ('mobile', 'desktop', 'tablet')),
email varchar(255) UNIQUE 
);

CREATE TABLE products (
product_id bigserial PRIMARY KEY,
category varchar(50) NOT NULL,
price NUMERIC(10, 2) NOT NULL CHECK (price >= 0),
product_name varchar(255)
);

CREATE TABLE orders(
order_id bigserial PRIMARY KEY,
user_id bigint NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
order_date timestamptz NOT NULL DEFAULT now(),
status varchar(20) DEFAULT 'pending' CHECK (status IN ('pending', 'completed', 'cancelled', 'refunded'))
);

CREATE TABLE order_items (
order_item_id bigserial PRIMARY KEY,
order_id bigint NOT NULL REFERENCES orders(order_id) ON
DELETE
	CASCADE,
	product_id bigint NOT NULL REFERENCES products(product_id),
	quantity int NOT NULL CHECK (quantity > 0),
	unit_price NUMERIC(10, 2) NOT NULL 
);

CREATE TABLE payments (
payment_id bigserial PRIMARY KEY,
order_id bigint NOT NULL REFERENCES orders(order_id) ON
DELETE
	CASCADE,
	payment_date timestamptz NOT NULL DEFAULT now(),
	amount NUMERIC (10,
	2) NOT NULL CHECK (amount >= 0),
	payment_method varchar(20)
);

CREATE INDEX idx_orders_users_id ON
orders(user_id);

CREATE INDEX idx_orders_date ON
orders(order_date);

CREATE INDEX idx_payments_order_id ON
payments(order_id);