CREATE TABLE transactions (
    transaction_id UInt32,
    user_id UInt32,
    product_id UInt32,
    quantity UInt8,
    price Float32,
    transaction_date Date
) ENGINE = MergeTree()
ORDER BY (transaction_id);

--немного тестовых данных, чтобы удобнее проверять
INSERT INTO transactions (transaction_id, user_id, product_id, quantity, price, transaction_date) VALUES
(1, 101, 1001, 2, 49.99, '2024-01-15'),
(2, 102, 1002, 1, 129.50, '2024-01-16'),
(3, 101, 1003, 3, 24.00, '2024-01-17'),
(4, 103, 1001, 1, 49.99, '2024-02-01'),
(5, 102, 1004, 5, 19.99, '2024-02-02'),
(6, 104, 1002, 2, 129.50, '2024-02-10'),
(7, 101, 1005, 1, 199.00, '2024-03-05'),
(8, 105, 1003, 4, 24.00, '2024-03-06'),
(9, 103, 1004, 2, 19.99, '2024-03-15'),
(10, 102, 1001, 3, 49.99, '2024-03-20');

select * from default.transactions

--Агрегатные функции
--ВЕЗДЕ ДАЛЬШЕ ИСХОЖУ ЧТО "PRICE"это цена за штуку!!!

-- 1.1 Общий доход от всех операций
SELECT sum(quantity * price) AS sum_revenue
FROM default.transactions;

--1.2 Средний доход с одной сделки
SELECT avg(quantity * price) AS average
FROM transactions;

-- 1.3 Общее количество проданной продукции
SELECT sum(quantity) AS amount_quntity
FROM transactions;

-- 1.4 Количество уникальных пользователей, совершивших покупку
SELECT count(DISTINCT user_id) AS uniq_user FROM transactions;

-- Альтернатива 
SELECT uniqExact(user_id) AS uniq_user
FROM transactions;

-- 2.1 Преобразовать transaction_date в строку формата YYYY-MM-DD

SELECT
    transaction_id,
    transaction_date,
    toString(transaction_date) AS datestring
FROM transactions
ORDER BY transaction_id
LIMIT 5;

-- 2.2 Извлечь год и месяц из transaction_date

SELECT
    transaction_id,
    transaction_date,
    toYear(transaction_date) AS year,
    toMonth(transaction_date) AS month
FROM transactions
ORDER BY transaction_id
LIMIT 5;

-- 2.3 Округлить price до ближайшего целого

SELECT
    transaction_id,
    price,
    round(price) AS roundprice
FROM transactions
ORDER BY transaction_id
LIMIT 5;

-- 2.4 Преобразовать transaction_id в строку

SELECT
    transaction_id,
    toString(transaction_id) AS id_string
FROM transactions
ORDER BY transaction_id
LIMIT 5;


-- 3. User-Defined Functions (UDF)

-- 3.1 Создать простую UDF для расчёта общей стоимости транзакции

DROP FUNCTION IF EXISTS total_transaction_price;

CREATE FUNCTION total_transaction_price AS (quantity, price) -> quantity * price;
-- 3.2 Использовать UDF для расчёта общей цены по каждой транзакции

SELECT
    transaction_id,
    quantity,
    price,
    total_transaction_price(quantity, price) AS total_price
FROM transactions
ORDER BY transaction_id;

-- 3.3 Создать UDF для классификации: «высокоценная» / «малоценная»
-- ------------------------------------------------------------
-- Порог возьмём 100: если total_price > 100 — «высокоценная», иначе «малоценная».
-- Функция принимает сумму (total_price) и опционально порог (по умолчанию 100).

DROP FUNCTION IF EXISTS transaction_value_category;

CREATE FUNCTION transaction_value_category AS (total_price, threshold) ->
    if(total_price > threshold, 'высокоценная', 'малоценная');


-- 3.4 Применить UDF для категоризации каждой транзакции

SELECT
    transaction_id,
    total_transaction_price(quantity, price) AS totalPrice,
    transaction_value_category(total_transaction_price(quantity, price), 100) AS transaction_category
FROM transactions
ORDER BY transaction_id;
