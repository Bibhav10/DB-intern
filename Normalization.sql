-- Create 1NF Table

CREATE TABLE sales_data_1nf (
    row_id INT PRIMARY KEY,
    order_id INT,
    order_date DATE,
    customer_id INT,
    customer_name VARCHAR(100),
    customer_email VARCHAR(100),
    customer_phone VARCHAR(20),
    customer_city VARCHAR(50),
    customer_state VARCHAR(50),
    customer_country VARCHAR(100),
    product_id INT,
    product_name VARCHAR(100),
    product_category VARCHAR(50),
    unit_price DECIMAL(10,2),
    supplier_id INT,
    supplier_name VARCHAR(100),
    supplier_country VARCHAR(50),
    employee_id INT,
    employee_name VARCHAR(100),
    employee_dept VARCHAR(50),
    quantity INT,
    discount_pct DECIMAL(5,2),
    total_amount DECIMAL(10,2),
    payment_method VARCHAR(30),
    order_status VARCHAR(20),
    shipping_date DATE NULL
);

-- Insert data into the 1NF table
INSERT INTO sales_data_1nf
SELECT *
FROM sales_data;

-- Create 2NF tables
-- Orders table:
CREATE TABLE orders_2NF (
    order_id         INT PRIMARY KEY,
    order_date       DATE,
    customer_id      INT,
    customer_name    VARCHAR(100),
    customer_email   VARCHAR(100),
    customer_phone   VARCHAR(20),
    customer_city    VARCHAR(50),
    customer_state   VARCHAR(50),
    customer_country VARCHAR(100),
    employee_id      INT,
    employee_name    VARCHAR(100),
    employee_dept    VARCHAR(50),
    payment_method   VARCHAR(30),
    order_status     VARCHAR(20),
    shipping_date    DATE NULL
);

-- products table:
CREATE TABLE products_2NF (
    product_id       INT PRIMARY KEY,
    product_name     VARCHAR(100),
    product_category VARCHAR(50),
    unit_price       DECIMAL(10,2),
    supplier_id      INT,
    supplier_name    VARCHAR(100),
    supplier_country VARCHAR(50)
);

-- order products
CREATE TABLE order_products_2NF (
    order_id     INT REFERENCES orders_2NF(order_id),
    product_id   INT REFERENCES products_2NF(product_id),
    quantity     INT,
    discount_pct DECIMAL(5,2),
    total_amount DECIMAL(10,2),
    PRIMARY KEY (order_id, product_id)
);

-- Inserting into tables 
 -- order 2NF:
INSERT INTO orders_2NF
SELECT
    order_id,
    MIN(order_date),
    MIN(customer_id),
    MIN(customer_name),
    MIN(customer_email),
    MIN(customer_phone),
    MIN(customer_city),
    MIN(customer_state),
    MIN(customer_country),
    MIN(employee_id),
    MIN(employee_name),
    MIN(employee_dept),
    MIN(payment_method),
    MIN(order_status),
    MAX(shipping_date)
FROM sales_data_1nf
GROUP BY order_id;

-- products 2NF:
INSERT INTO products_2NF
SELECT DISTINCT
    product_id, 
    product_name, 
    product_category, 
    unit_price,
    supplier_id, 
    supplier_name, 
    supplier_country
FROM sales_data_1nf;

-- order_products 2NF
INSERT INTO order_products_2NF
SELECT
    order_id,
    product_id,
    SUM(quantity),
    ROUND(SUM(discount_pct * quantity) / SUM(quantity), 2),   -- see note 2
    SUM(total_amount)
FROM sales_data_1nf
GROUP BY order_id, product_id;


-- Create 3NF tables
-- Customer 3NF
CREATE TABLE customers_3NF (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100),
    customer_email VARCHAR(150),
    customer_phone VARCHAR(20),
    customer_city VARCHAR(50),
    customer_state VARCHAR(50),
    customer_country VARCHAR(100)
);

-- Employee 3NF
CREATE TABLE employees_3NF (
    employee_id INT PRIMARY KEY,
    employee_name VARCHAR(100),
    employee_dept VARCHAR(50)
);

-- Suppliers 3NF
CREATE TABLE suppliers_3NF (
    supplier_id INT PRIMARY KEY,
    supplier_name VARCHAR(100),
    supplier_country VARCHAR(100)
);

-- products 3NF
CREATE TABLE products_3NF (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100),
    product_category VARCHAR(50),
    supplier_id INT,

    FOREIGN KEY (supplier_id) REFERENCES suppliers_3NF(supplier_id)
);

-- order 3NF
CREATE TABLE orders_3NF (
    order_id INT PRIMARY KEY,
    order_date DATE,
    customer_id INT,
    employee_id INT,
    payment_method VARCHAR(30),
    order_status VARCHAR(20),

    FOREIGN KEY (customer_id) REFERENCES customers_3NF(customer_id),

    FOREIGN KEY (employee_id) REFERENCES employees_3NF(employee_id)
);

-- order products
CREATE TABLE order_products_3NF (
    row_id INT PRIMARY KEY,
    order_id INT,
    product_id INT,
    unit_price DECIMAL(10,2),
    quantity INT,
    discount_pct DECIMAL(5,2),
    total_amount DECIMAL(10,2),
    shipping_date DATE NULL,

    FOREIGN KEY (order_id) REFERENCES orders_3NF(order_id),

    FOREIGN KEY (product_id) REFERENCES products_3NF(product_id)
);

-- Insert into 3NF:
-- Customers 3NF
INSERT INTO customers_3NF
SELECT DISTINCT
    customer_id,
    customer_name,
    customer_email,
    customer_phone,
    customer_city,
    customer_state,
    customer_country
FROM sales_data_1nf ;

-- employees 3NF
INSERT INTO employees_3NF
SELECT DISTINCT
    employee_id,
    employee_name,
    employee_dept
FROM sales_data_1nf;

-- Suppliers 3NF
INSERT INTO suppliers_3NF
SELECT DISTINCT
    supplier_id,
    supplier_name,
    supplier_country
FROM sales_data_1nf;

-- products 3NF
INSERT INTO products_3NF
SELECT DISTINCT
    product_id,
    product_name,
    product_category,
    supplier_id
FROM sales_data_1nf;

-- order_3NF
INSERT INTO orders_3NF
SELECT DISTINCT
    order_id,
    order_date,
    customer_id,
    employee_id,
    payment_method,
    order_status
FROM sales_data_1nf;

-- order_products_3NF
INSERT INTO order_products_3NF
SELECT
    row_id,
    order_id,
    product_id,
    unit_price,
    quantity,
    discount_pct,
    total_amount,
    shipping_date
FROM sales_data_1nf;