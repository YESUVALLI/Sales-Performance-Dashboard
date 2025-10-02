create database project1;

CREATE TABLE Orders (
    order_id INT PRIMARY KEY,
    order_date DATE,
    product_id INT,
    salesperson_id INT,
    quantity INT,
    total_amount DECIMAL(10,2)
);


CREATE TABLE Products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100),
    category VARCHAR(50),
    price DECIMAL(10,2)
);


CREATE TABLE Salespeople (
    salesperson_id INT PRIMARY KEY,
    salesperson_name VARCHAR(100),
    region VARCHAR(50)
);


INSERT INTO Products (product_id, product_name, category, price) VALUES
(1, 'Laptop Pro 15', 'Electronics', 80000),
(2, 'Smartphone X', 'Electronics', 50000),
(3, 'Headphones', 'Accessories', 5000),
(4, 'Office Chair', 'Furniture', 12000),
(5, 'Gaming Console', 'Electronics', 40000),
(6, 'Tablet Air', 'Electronics', 30000),
(7, 'Smartwatch', 'Accessories', 15000),
(8, 'Desk Lamp', 'Furniture', 2000),
(9, 'Printer', 'Electronics', 10000),
(10, 'Monitor 27"', 'Electronics', 18000);


INSERT INTO Salespeople (salesperson_id, salesperson_name, region) VALUES
(1, 'Amit Sharma', 'North'),
(2, 'Priya Mehta', 'South'),
(3, 'Ravi Kumar', 'East'),
(4, 'Sneha Reddy', 'West'),
(5, 'Arjun Verma', 'Central');


INSERT INTO Orders (order_id, order_date, product_id, salesperson_id, quantity, total_amount) VALUES
(101, '2024-01-15', 1, 1, 2, 160000),
(102, '2024-01-20', 2, 2, 1, 50000),
(103, '2024-02-05', 3, 3, 5, 25000),
(104, '2024-02-10', 4, 4, 3, 36000),
(105, '2024-02-18', 5, 1, 1, 40000),
(106, '2024-03-03', 6, 2, 2, 60000),
(107, '2024-03-15', 7, 3, 1, 15000),
(108, '2024-03-20', 8, 4, 10, 20000),
(109, '2024-03-25', 9, 5, 2, 20000),
(110, '2024-04-01', 10, 1, 3, 54000),
(111, '2024-04-07', 2, 2, 2, 100000),
(112, '2024-04-15', 1, 3, 1, 80000),
(113, '2024-04-20', 5, 4, 1, 40000),
(114, '2024-05-02', 6, 5, 2, 60000),
(115, '2024-05-10', 3, 1, 3, 15000),
(116, '2024-05-15', 7, 2, 2, 30000),
(117, '2024-05-20', 10, 3, 1, 18000),
(118, '2024-05-25', 8, 4, 5, 10000),
(119, '2024-06-01', 9, 5, 1, 10000),
(120, '2024-06-05', 4, 1, 2, 24000);


WITH monthly_sales AS (
    SELECT 
        DATE_FORMAT(order_date, '%Y-%m') AS month,
        SUM(total_amount) AS total_sales
    FROM Orders
    GROUP BY DATE_FORMAT(order_date, '%Y-%m')
)
SELECT 
    month,
    total_sales,
    LAG(total_sales, 1) OVER (ORDER BY month) AS prev_month_sales,
    ROUND(((total_sales - LAG(total_sales, 1) OVER (ORDER BY month)) 
           / LAG(total_sales, 1) OVER (ORDER BY month)) * 100, 2) AS monthly_growth_percent
FROM monthly_sales
ORDER BY month;

WITH product_revenue AS (
    SELECT 
        p.product_id,
        p.product_name,
        SUM(o.total_amount) AS revenue
    FROM Orders o
    JOIN Products p ON o.product_id = p.product_id
    GROUP BY p.product_id, p.product_name
),
ranked_revenue AS (
    SELECT 
        product_id,
        product_name,
        revenue,
        SUM(revenue) OVER () AS total_revenue,
        SUM(revenue) OVER (ORDER BY revenue DESC) AS cumulative_revenue
    FROM product_revenue
)
SELECT 
    product_id,
    product_name,
    revenue,
    ROUND((cumulative_revenue / total_revenue) * 100, 2) AS cumulative_percent
FROM ranked_revenue
WHERE (cumulative_revenue / total_revenue) <= 0.80
ORDER BY revenue DESC
LIMIT 10;


WITH salesperson_sales AS (
    SELECT 
        s.salesperson_id,
        s.salesperson_name,
        SUM(o.total_amount) AS total_sales
    FROM Orders o
    JOIN Salespeople s ON o.salesperson_id = s.salesperson_id
    GROUP BY s.salesperson_id, s.salesperson_name
)
SELECT 
    salesperson_id,
    salesperson_name,
    total_sales,
    RANK() OVER (ORDER BY total_sales DESC) AS sales_rank
FROM salesperson_sales
ORDER BY sales_rank;

