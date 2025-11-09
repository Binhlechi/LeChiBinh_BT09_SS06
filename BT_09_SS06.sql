CREATE TABLE Product (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100),
    category VARCHAR(50),
    price NUMERIC(10,2)
);

CREATE TABLE OrderDetail (
    id SERIAL PRIMARY KEY,
    order_id INT,
    product_id INT,
    quantity INT
);
-- Thêm sản phẩm
INSERT INTO Product (name, category, price) VALUES
('Laptop Dell XPS 15', 'Electronics', 25000000),
('iPhone 15 Pro', 'Electronics', 30000000),
('Samsung Galaxy S24', 'Electronics', 22000000),
('iPad Pro', 'Electronics', 20000000),
('Áo thun', 'Fashion', 250000),
('Quần jeans', 'Fashion', 450000),
('Giày thể thao', 'Fashion', 1500000),
('Túi xách', 'Fashion', 2000000);

-- Thêm đơn hàng chi tiết
INSERT INTO OrderDetail (order_id, product_id, quantity) VALUES
(1, 1, 2),
(1, 5, 3),
(2, 2, 1),
(2, 6, 2),
(3, 3, 1),
(3, 7, 1),
(4, 1, 1),
(4, 2, 1),
(4, 4, 2),
(5, 8, 3),
(6, 3, 2),
(7, 5, 5),
(8, 6, 4);
--1. Tính tổng doanh thu từng sản phẩm, hiển thị product_name, total_sales (SUM(price * quantity))
SELECT 
    p.name AS product_name,
    SUM(p.price * od.quantity) AS total_sales
FROM Product p
INNER JOIN OrderDetail od ON p.id = od.product_id
GROUP BY p.id, p.name
ORDER BY total_sales DESC;
--2. Tính doanh thu trung bình theo từng loại sản phẩm (GROUP BY category)
SELECT 
    p.category,
    AVG(p.price * od.quantity) AS avg_revenue
FROM Product p
INNER JOIN OrderDetail od ON p.id = od.product_id
GROUP BY p.category
ORDER BY avg_revenue DESC;
--3. Chỉ hiển thị các loại sản phẩm có doanh thu trung bình > 20 triệu (HAVING)
SELECT 
    p.category,
    AVG(p.price * od.quantity) AS avg_revenue
FROM Product p
INNER JOIN OrderDetail od ON p.id = od.product_id
GROUP BY p.category
HAVING AVG(p.price * od.quantity) > 20000000
ORDER BY avg_revenue DESC;
--4. Hiển thị tên sản phẩm có doanh thu cao hơn doanh thu trung bình toàn bộ sản phẩm (dùng Subquery)
SELECT 
    p.name AS product_name,
    SUM(p.price * od.quantity) AS total_sales
FROM Product p
INNER JOIN OrderDetail od ON p.id = od.product_id
GROUP BY p.id, p.name
HAVING SUM(p.price * od.quantity) > (
    SELECT AVG(product_revenue)
    FROM (
        SELECT SUM(p2.price * od2.quantity) AS product_revenue
        FROM Product p2
        INNER JOIN OrderDetail od2 ON p2.id = od2.product_id
        GROUP BY p2.id
    ) AS product_totals
)
ORDER BY total_sales DESC;
--5. Liệt kê toàn bộ sản phẩm và số lượng bán được (nếu có) – kể cả sản phẩm chưa có đơn hàng (LEFT JOIN)
SELECT 
    p.id,
    p.name AS product_name,
    p.category,
    p.price,
    COALESCE(SUM(od.quantity), 0) AS total_quantity_sold
FROM Product p
LEFT JOIN OrderDetail od ON p.id = od.product_id
GROUP BY p.id, p.name, p.category, p.price
ORDER BY total_quantity_sold DESC;