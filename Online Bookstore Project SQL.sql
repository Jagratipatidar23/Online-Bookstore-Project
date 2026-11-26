--CREATE DATABASE ONLINE_BOOKSTORE 
CREATE DATABASE online_bookstore;

--CREATE TABLE CUSTOMER
CREATE TABLE customer (
    customer_id VARCHAR(10) PRIMARY KEY,
    customer_name VARCHAR(100),
    email VARCHAR(100),
    phone VARCHAR(15),
    city VARCHAR(50),
    state VARCHAR(50),
    registration_date DATE
);

--CREATE TABLE BOOK
CREATE TABLE book (
    book_id VARCHAR(10) PRIMARY KEY,
    book_title VARCHAR(200),
    author VARCHAR(100),
    category VARCHAR(50),
    price DECIMAL(10,2),
    stock_quantity INT,
    publisher VARCHAR(100)
);

--CREATE TABLE ORDERS
CREATE TABLE orders (
    order_id VARCHAR(10) PRIMARY KEY,
    customer_id VARCHAR(10) REFERENCES customer(customer_id),
    book_id VARCHAR(10) REFERENCES book(book_id),
    order_date DATE,
    quantity INT,
    unit_price DECIMAL(10,2),
    discount_percent INT,
    total_amount DECIMAL(10,2),
    payment_method VARCHAR(50),
    order_status VARCHAR(30)
);

SELECT * FROM customer;
SELECT * FROM book;
SELECT * FROM orders;

--IMPORT DATA INTO BOOKS TABLE
COPY book(  book_id, book_title, author, category, price, stock_quantity, publisher)
FROM 'C:/Users/janvi/Downloads/book'
CSV HEADER;

SELECT * FROM book;

--IMPORT DATA INTO CUSTOMERS TABLE
COPY customer (customer_id, customer_name, email, phone, city, state, registration_date)
FROM 'C:/Users/janvi/Downloads/customer'
CSV HEADER;

SELECT * FROM customer;

--IMPORT DATA INTO ORDERS TABLE
COPY orders (order_id, customer_id, book_id, order_date, quantity, unit_price, discount_percent, total_amount, payment_method, order_status)
FROM 'C:/Users/janvi/Downloads/orders'
CSV HEADER;

SELECT * FROM orders;


----- BASIC DATA ANALYSIS
-- 1. Find total number of customers
SELECT COUNT(*) AS total_customers
FROM customer;

-- 2. Find total number of books
SELECT COUNT(*) AS total_books
FROM book;

-- 3. Find total number of orders
SELECT COUNT(*) AS total_orders
FROM orders;

-- 4. Calculate total revenue from delivered orders
SELECT SUM(total_amount) AS total_revenue
FROM orders
WHERE order_status = 'Delivered';


-----BOOK ANALYSIS
-- 5. Display all books with their prices
SELECT book_title, author, price
FROM book;

-- 6. Find the top 5 most expensive books
SELECT book_title, author, price
FROM book
ORDER BY price DESC
LIMIT 5;

-- 7. Find books belonging to the Technology category
SELECT *
FROM book
WHERE category = 'Technology';

-- 8. Find books with low stock (less than 10)
SELECT book_title, stock_quantity
FROM book
WHERE stock_quantity < 10;


-----CUSTOMER ANALYSIS
-- 9. Display customers from Madhya Pradesh
SELECT customer_name, city, state
FROM customer
WHERE state = 'Madhya Pradesh';

-- 10. Count customers in each state
SELECT state, COUNT(*) AS total_customers
FROM customer
GROUP BY state
ORDER BY total_customers DESC;


-----ORDER ANALYSIS
-- 11. Find total orders by order status
SELECT order_status, COUNT(*) AS total_orders
FROM orders
GROUP BY order_status;

-- 12. Find total sales by payment method
SELECT payment_method,
       SUM(total_amount) AS total_sales
FROM orders
GROUP BY payment_method
ORDER BY total_sales DESC;


-----JOIN ANALYSIS
-- 13. Display order details with customer names and book titles
SELECT
    o.order_id,
    c.customer_name,
    b.book_title,
    o.quantity,
    o.total_amount,
    o.order_status
FROM orders o
INNER JOIN customer c
ON o.customer_id = c.customer_id
INNER JOIN book b
ON o.book_id = b.book_id;


-----ADVNACED BUSINESS ANALYSIS
-- 14. Find top 5 best-selling books
SELECT b.book_title,
       SUM(o.quantity) AS total_sold
FROM book b
JOIN orders o ON b.book_id = o.book_id
GROUP BY b.book_title
ORDER BY total_sold DESC
LIMIT 5;

-- 15.Find top 5 customers by spending
SELECT c.customer_name,
       SUM(o.total_amount) AS spending
FROM customer c
JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_status = 'Delivered'
GROUP BY c.customer_id, c.customer_name
ORDER BY spending DESC
LIMIT 5;

-- 16.Calculate monthly revenue
SELECT
    DATE_TRUNC('month', order_date)::DATE AS month,
    SUM(total_amount) AS revenue
FROM orders
WHERE order_status = 'Delivered'
GROUP BY month
ORDER BY month;


-----Create a new table to store multiple books in one order
CREATE TABLE order_items (
    order_item_id SERIAL PRIMARY KEY,
    order_id VARCHAR(10),
    book_id VARCHAR(10),
    quantity INT NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (order_id)
    REFERENCES orders(order_id),
    FOREIGN KEY (book_id)
    REFERENCES book(book_id),
    CHECK (quantity > 0),
    CHECK (unit_price >= 0)
);

SELECT * FROM order_items;


-----Create payments table
CREATE TABLE payments (
    payment_id SERIAL PRIMARY KEY,
    order_id VARCHAR(10) NOT NULL,
    payment_amount DECIMAL(10,2) NOT NULL,
    payment_method VARCHAR(50),
    payment_date DATE,
    payment_status VARCHAR(30),
    FOREIGN KEY (order_id)
    REFERENCES orders(order_id),
    CHECK (payment_amount >= 0)
);
SELECT * FROM payments;


-----Create reviews table
CREATE TABLE reviews (
    review_id SERIAL PRIMARY KEY,
    customer_id VARCHAR(10) NOT NULL,
    book_id VARCHAR(10) NOT NULL,
    rating INT NOT NULL,
    review_text TEXT,
    review_date DATE,
    FOREIGN KEY (customer_id)
    REFERENCES customer(customer_id),
    FOREIGN KEY (book_id)
    REFERENCES book(book_id),
    CHECK (rating BETWEEN 1 AND 5)
);
SELECT * FROM reviews;


-----Create publishers table
CREATE TABLE publishers (
    publisher_id SERIAL PRIMARY KEY,
    publisher_name VARCHAR(100) NOT NULL,
    email VARCHAR(100),
    city VARCHAR(50),
    country VARCHAR(50)
);
SELECT * FROM publishers;


-----Create delivery table to track order shipments
CREATE TABLE delivery (
    delivery_id SERIAL PRIMARY KEY,
    order_id VARCHAR(10) NOT NULL UNIQUE,
    shipped_date DATE,
    expected_delivery_date DATE,
    actual_delivery_date DATE,
    delivery_status VARCHAR(30),
    delivery_partner VARCHAR(100),
    FOREIGN KEY (order_id)
    REFERENCES orders(order_id)
);
SELECT * FROM delivery;


--Existing order details into order_items
INSERT INTO order_items (order_id, book_id, quantity, unit_price)
SELECT order_id, book_id, quantity, unit_price
FROM orders;

-- Count total order items
SELECT COUNT(*) AS total_order_items
FROM order_items;

-- Display order items with book details
SELECT 
    oi.order_item_id,
    oi.order_id,
    b.book_title,
    oi.quantity,
    oi.unit_price
FROM order_items oi
INNER JOIN book b
ON oi.book_id = b.book_id
LIMIT 10;


-- Insert sample payment records from existing orders
INSERT INTO payments (
    order_id,
    payment_amount,
    payment_method,
    payment_date,
    payment_status
)
SELECT
    order_id,
    total_amount,
    payment_method,
    order_date,
    CASE
        WHEN order_status = 'Delivered' THEN 'Completed'
        WHEN order_status = 'Cancelled' THEN 'Refunded'
        ELSE 'Pending'
    END
FROM orders;

-- Count total payment records
SELECT COUNT(*) AS total_payments
FROM payments;


-- Display payment details with customer order information
SELECT
    p.payment_id,
    p.order_id,
    p.payment_amount,
    p.payment_method,
    p.payment_date,
    p.payment_status
FROM payments p
LIMIT 10;


-- Insert sample reviews for books
INSERT INTO reviews (
    customer_id,
    book_id,
    rating,
    review_text,
    review_date
)
SELECT
    c.customer_id,
    b.book_id,
    (FLOOR(RANDOM() * 5) + 1)::INT,
    'Good book and useful content.',
    CURRENT_DATE - (FLOOR(RANDOM() * 365))::INT
FROM customer c
CROSS JOIN book b
LIMIT 20;

-- Display reviews with customer and book names
SELECT
    r.review_id,
    c.customer_name,
    b.book_title,
    r.rating,
    r.review_text
FROM reviews r
JOIN customer c ON r.customer_id = c.customer_id
JOIN book b ON r.book_id = b.book_id;


-- Insert unique publisher names into publishers table
INSERT INTO publishers (publisher_name)
SELECT DISTINCT publisher
FROM book
WHERE publisher IS NOT NULL;

SELECT * FROM publishers;

-- Find top 5 best-selling books
SELECT
    b.book_title,
    SUM(o.quantity) AS total_sold
FROM orders o
JOIN book b
ON o.book_id = b.book_id
GROUP BY b.book_title
ORDER BY total_sold DESC
LIMIT 5;

-- Find top 5 customers by total spending
SELECT
    c.customer_name,
    SUM(o.total_amount) AS total_spending
FROM customer c
JOIN orders o
ON c.customer_id = o.customer_id
GROUP BY c.customer_name
ORDER BY total_spending DESC
LIMIT 5;

-- Calculate total sales month-wise
SELECT
    EXTRACT(MONTH FROM order_date) AS month_number,
    SUM(total_amount) AS total_sales
FROM orders
GROUP BY EXTRACT(MONTH FROM order_date)
ORDER BY month_number;

-- Calculate total sales category-wise
SELECT
    b.category,
    SUM(o.total_amount) AS total_sales
FROM book b
JOIN orders o
ON b.book_id = o.book_id
GROUP BY b.category
ORDER BY total_sales DESC;

-- Calculate average order value
SELECT
    ROUND(AVG(total_amount), 2) AS average_order_value
FROM orders;

-- Find customers who have not placed any orders
SELECT
    c.customer_id,
    c.customer_name,
    c.email
FROM customer c
LEFT JOIN orders o
ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;

-- Find the second highest book price
SELECT DISTINCT price
FROM book
ORDER BY price DESC
OFFSET 1
LIMIT 1;