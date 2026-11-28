BEGIN;

CREATE TEMP TABLE demo_customers (
    customer_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    email TEXT NOT NULL UNIQUE,
    country TEXT NOT NULL,
    age INTEGER NOT NULL
);

CREATE TEMP TABLE demo_orders (
    order_id INTEGER PRIMARY KEY,
    customer_id INTEGER REFERENCES demo_customers (customer_id),
    status TEXT NOT NULL,
    total NUMERIC(10, 2) NOT NULL CHECK (total >= 0)
);

CREATE TEMP TABLE demo_order_items (
    order_id INTEGER REFERENCES demo_orders (order_id),
    line_number INTEGER,
    product_name TEXT NOT NULL,
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    PRIMARY KEY (order_id, line_number)
);

INSERT INTO demo_customers VALUES
    (1, 'Ana', 'ana@example.com', 'US', 34),
    (2, 'Bo', 'bo@example.com', 'CA', 28),
    (3, 'Cam', 'cam@example.com', 'US', 41);

INSERT INTO demo_orders VALUES
    (101, 1, 'paid', 20.00),
    (102, 1, 'paid', 35.00),
    (103, 1, 'pending', 10.00),
    (104, 2, 'paid', 15.00),
    (105, NULL, 'paid', 12.00)

INSERT INTO demo_order_items VALUES
    (101, 1, 'Notebook', 2),
    (101, 2, 'Pen', 1),
    (102, 1, 'Backpack', 1);


SELECT c.name, o.order_id
FROM demo_customers AS c
INNER JOIN demo_orders AS o ON o.customer_id = c.customer_id;


SELECT c.name, o.order_id
FROM demo_customers AS c
LEFT JOIN demo_orders AS o ON o.customer_id = c.customer_id;


SELECT c.name, o.order_id
FROM demo_customers AS c
RIGHT JOIN demo_orders AS o ON o.customer_id = c.customer_id;


SELECT c.name, o.order_id
FROM demo_customers AS c
FULL OUTER JOIN demo_orders AS o ON o.customer_id = c.customer_id;


SELECT customer_id, COUNT(*) AS paid_orders, SUM(total) AS paid_total
FROM demo_orders
WHERE status = 'paid' AND customer_id IS NOT NULL
GROUP BY customer_id
HAVING COUNT(*) >= 2;


CREATE INDEX demo_customers_country_age_idx ON demo_customers (country, age);


EXPLAIN (ANALYZE, BUFFERS)
SELECT customer_id, name
FROM demo_customers
WHERE country = 'US' AND age >= 30;


SELECT order_id, status FROM demo_orders WHERE customer_id = 1;

SELECT order_id, line_number, product_name, quantity
FROM demo_order_items
WHERE order_id IN (101, 102, 103)
ORDER BY order_id, line_number;


CREATE TEMP TABLE demo_accounts (
    account_id INTEGER PRIMARY KEY,
    balance INTEGER NOT NULL CHECK (balance >= 0),
    version INTEGER NOT NULL DEFAULT 0
);

INSERT INTO demo_accounts (account_id, balance) VALUES (1, 100), (2, 50);

SAVEPOINT before_transfer;
UPDATE demo_accounts SET balance = balance - 25 WHERE account_id = 1;
UPDATE demo_accounts SET balance = balance + 25 WHERE account_id = 2;
SELECT account_id, balance FROM demo_accounts ORDER BY account_id; -- 75, 75
ROLLBACK TO SAVEPOINT before_transfer;
SELECT account_id, balance FROM demo_accounts ORDER BY account_id; -- 100, 50

-- Optimistic locking: use the version observed by the caller.
-- The first update returns a row. Repeating it with version 0 returns no rows.
UPDATE demo_accounts
SET balance = balance + 10, version = version + 1
WHERE account_id = 1 AND version = 0
RETURNING account_id, balance, version;

UPDATE demo_accounts
SET balance = balance + 10, version = version + 1
WHERE account_id = 1 AND version = 0
RETURNING account_id, balance, version;

-- Pessimistic locking: lock before reading a balance used to make a decision.
-- Use a shared table in two sessions to observe one session waiting.
SELECT account_id, balance
FROM demo_accounts
WHERE account_id = 1
FOR UPDATE;

-- A single UPDATE can prevent a lost increment on a shared counter.
UPDATE demo_accounts SET balance = balance + 1 WHERE account_id = 1;

-- DELETE removes selected rows, TRUNCATE clears the table, DROP removes it.
CREATE TEMP TABLE demo_cleanup (id INTEGER);
INSERT INTO demo_cleanup VALUES (1), (2);
DELETE FROM demo_cleanup WHERE id = 1;
SELECT id FROM demo_cleanup; -- One row, id 2
TRUNCATE TABLE demo_cleanup;
SELECT COUNT(*) FROM demo_cleanup; -- 0
DROP TABLE demo_cleanup;

ROLLBACK;

