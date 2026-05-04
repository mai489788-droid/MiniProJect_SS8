CREATE DATABASE shop_management;
USE shop_management;

CREATE TABLE Customer (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    gender TINYINT NOT NULL COMMENT '1: Nam, 0: Nữ',
    email VARCHAR(100) UNIQUE,
    birth_date DATE,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE Category (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE Product (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    category_id INT,
    FOREIGN KEY (category_id) REFERENCES Category(category_id)
);

CREATE TABLE `Order` (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT,
    order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(20) DEFAULT 'COMPLETED',
    FOREIGN KEY (customer_id) REFERENCES Customer(customer_id)
);

CREATE TABLE Order_Detail (
    order_detail_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT,
    product_id INT,
    quantity INT NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES `Order`(order_id),
    FOREIGN KEY (product_id) REFERENCES Product(product_id)
);

INSERT INTO Customer (full_name, gender, email, birth_date) 
VALUES
	('Nguyen Van A', 1, 'a@gmail.com', '2000-01-01'),
	('Tran Thi B', 0, 'b@gmail.com', '1998-05-10'),
	('Le Van C', 1, 'c@gmail.com', '2002-03-15'),
	('Pham Thi D', 0, 'd@gmail.com', '1995-07-20'),
	('Hoang Van E', 1, 'e@gmail.com', '1999-12-25');

INSERT INTO Category (category_name) 
VALUES
	('Điện tử'),
	('Thời trang'),
	('Gia dụng'),
	('Sách'),
	('Thực phẩm');

INSERT INTO Product (product_name, price, category_id) 
VALUES
	('Laptop', 2000, 1),
	('Điện thoại', 1000, 1),
	('Áo sơ mi', 50, 2),
	('Nồi cơm điện', 150, 3),
	('Sách SQL', 30, 4),
	('Bánh kẹo', 10, 5);

INSERT INTO `Order` (customer_id, status) 
VALUES
	(1, 'COMPLETED'),
	(2, 'COMPLETED'),
	(3, 'CANCELLED'),
	(1, 'COMPLETED'),
	(4, 'COMPLETED');

INSERT INTO Order_Detail (order_id, product_id, quantity, price) 
VALUES
	(1, 1, 1, 2000),
	(1, 3, 2, 50),
	(2, 2, 1, 1000),
	(4, 4, 1, 150),
	(5, 5, 3, 30);

UPDATE Product
SET price = 1800
WHERE product_name = 'Laptop';

UPDATE Customer
SET email = 'newemail@gmail.com'
WHERE customer_id = 1;

DELETE FROM Order_Detail
WHERE quantity <= 0;

SELECT 
    full_name AS 'Họ tên',
    email AS 'Email',
    CASE 
        WHEN gender = 1 THEN 'Nam'
        ELSE 'Nữ'
    END AS 'Giới tính'
FROM Customer;

SELECT 
    full_name,
    YEAR(NOW()) - YEAR(birth_date) AS age
FROM Customer
ORDER BY age ASC
LIMIT 3;

SELECT 
    o.order_id,
    c.full_name
FROM `Order` o
INNER JOIN Customer c ON o.customer_id = c.customer_id;

SELECT 
    c.category_name,
    COUNT(p.product_id) AS total_products
FROM Category c
JOIN Product p ON c.category_id = p.category_id
GROUP BY c.category_id
HAVING COUNT(p.product_id) >= 2;

SELECT *
FROM Product
WHERE price > (SELECT AVG(price) FROM Product);

SELECT *
FROM Customer
WHERE customer_id NOT IN (
    SELECT customer_id FROM `Order`
);

SELECT AVG(total_rev) * 1.2
    FROM (
        SELECT SUM(od.quantity * od.price) AS total_rev
        FROM Order_Detail od
        GROUP BY od.order_id
    );
    
SELECT 
    c.category_name,
    SUM(od.quantity * od.price) AS revenue
FROM Category c
JOIN Product p ON c.category_id = p.category_id
JOIN Order_Detail od ON p.product_id = od.product_id
GROUP BY c.category_id
HAVING revenue > (
    SELECT AVG(total_rev) * 1.2
    FROM (
        SELECT SUM(od.quantity * od.price) AS total_rev
        FROM Order_Detail od
        GROUP BY od.order_id
    ) 
);

 SELECT MAX(p2.price)
    FROM Product p2
    WHERE p2.category_id = p1.category_id;
    
SELECT *
FROM Product p1
WHERE price = (
    SELECT MAX(p2.price)
    FROM Product p2
    WHERE p2.category_id = p1.category_id
);

SELECT customer_id
    FROM `Order`
    WHERE order_id IN (
        SELECT order_id
        FROM Order_Detail
        WHERE product_id IN (
            SELECT product_id
            FROM Product
            WHERE category_id = (
                SELECT category_id
                FROM Category
                WHERE category_name = 'Điện tử'
            )
        )
    );
    
SELECT full_name
FROM Customer
WHERE customer_id IN (
    SELECT customer_id
    FROM `Order`
    WHERE order_id IN (
        SELECT order_id
        FROM Order_Detail
        WHERE product_id IN (
            SELECT product_id
            FROM Product
            WHERE category_id = (
                SELECT category_id
                FROM Category
                WHERE category_name = 'Điện tử'
            )
        )
    )
);