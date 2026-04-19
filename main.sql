CREATE TABLE customer (
  id INT,
  name VARCHAR(255),
  email VARCHAR(255)
);

CREATE TABLE order_table (
  id INT,
  customer_id INT,
  order_date DATE
);

CREATE TABLE product (
  id INT,
  name VARCHAR(255),
  price DECIMAL(10, 2)
);

CREATE TABLE order_item (
  id INT,
  order_id INT,
  product_id INT,
  quantity INT
);

INSERT INTO customer (id, name, email) VALUES
(1, 'John Doe', 'john@example.com'),
(2, 'Jane Doe', 'jane@example.com'),
(3, 'Bob Smith', 'bob@example.com');

INSERT INTO order_table (id, customer_id, order_date) VALUES
(1, 1, '2022-01-01'),
(2, 1, '2022-01-15'),
(3, 2, '2022-02-01'),
(4, 3, '2022-03-01');

INSERT INTO product (id, name, price) VALUES
(1, 'Product A', 10.99),
(2, 'Product B', 9.99),
(3, 'Product C', 12.99);

INSERT INTO order_item (id, order_id, product_id, quantity) VALUES
(1, 1, 1, 2),
(2, 1, 2, 1),
(3, 2, 3, 3),
(4, 3, 1, 1),
(5, 4, 2, 2);

CREATE TABLE shard_1 (
  id INT,
  customer_id INT,
  order_date DATE,
  product_id INT,
  quantity INT
);

CREATE TABLE shard_2 (
  id INT,
  customer_id INT,
  order_date DATE,
  product_id INT,
  quantity INT
);

INSERT INTO shard_1 (id, customer_id, order_date, product_id, quantity)
SELECT o.id, c.id, o.order_date, oi.product_id, oi.quantity
FROM order_table o
JOIN customer c ON o.customer_id = c.id
JOIN order_item oi ON o.id = oi.order_id
WHERE o.order_date BETWEEN '2022-01-01' AND '2022-02-28';

INSERT INTO shard_2 (id, customer_id, order_date, product_id, quantity)
SELECT o.id, c.id, o.order_date, oi.product_id, oi.quantity
FROM order_table o
JOIN customer c ON o.customer_id = c.id
JOIN order_item oi ON o.id = oi.order_id
WHERE o.order_date BETWEEN '2022-03-01' AND '2022-12-31';

CREATE VIEW shard_view AS
SELECT * FROM shard_1
UNION ALL
SELECT * FROM shard_2;

SELECT * FROM shard_view
WHERE customer_id = 1 AND order_date BETWEEN '2022-01-01' AND '2022-02-28';

SELECT SUM(quantity) AS total_quantity
FROM shard_view
WHERE product_id = 1 AND order_date BETWEEN '2022-01-01' AND '2022-02-28';

SELECT c.name, SUM(oi.quantity) AS total_quantity
FROM customer c
JOIN order_table o ON c.id = o.customer_id
JOIN order_item oi ON o.id = oi.order_id
JOIN product p ON oi.product_id = p.id
WHERE p.id = 1 AND o.order_date BETWEEN '2022-01-01' AND '2022-02-28'
GROUP BY c.name;

SELECT p.name, AVG(oi.quantity) AS avg_quantity
FROM product p
JOIN order_item oi ON p.id = oi.product_id
JOIN order_table o ON oi.order_id = o.id
WHERE o.order_date BETWEEN '2022-01-01' AND '2022-02-28'
GROUP BY p.name;