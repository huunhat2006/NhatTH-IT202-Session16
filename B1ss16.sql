-- Câu 2 - Tạo bảng
-- 2.1 Viết câu lệnh tạo cơ sở dữ liệu tên quanlybanhang
DROP DATABASE IF EXISTS quanlybanhang;
CREATE DATABASE quanlybanhang;
USE quanlybanhang;

-- 2.2 Viết câu lệnh tạo 5 bảng theo mô tả
CREATE TABLE Customers (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_name VARCHAR(100) NOT NULL,
    phone VARCHAR(20) NOT NULL UNIQUE,
    address VARCHAR(255) NULL
);

CREATE TABLE Products (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    product_name VARCHAR(100) NOT NULL UNIQUE,
    price DECIMAL(10,2) NOT NULL,
    quantity INT NOT NULL CHECK (quantity >= 0),
    category VARCHAR(50) NOT NULL
);

CREATE TABLE Employees (
    employee_id INT PRIMARY KEY AUTO_INCREMENT,
    employee_name VARCHAR(100) NOT NULL,
    birthday DATE NULL,
    position VARCHAR(50) NOT NULL,
    salary DECIMAL(10,2) NOT NULL,
    revenue DECIMAL(10,2) DEFAULT 0
);

CREATE TABLE Orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT,
    employee_id INT,
    order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    total_amount DECIMAL(10,2) DEFAULT 0,
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id),
    FOREIGN KEY (employee_id) REFERENCES Employees(employee_id)
);

CREATE TABLE OrderDetails (
    order_detail_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT,
    product_id INT,
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES Orders(order_id),
    FOREIGN KEY (product_id) REFERENCES Products(product_id)
);

-- Câu 3 - Chỉnh sửa cấu trúc bảng
-- 3.1 Thêm cột email vào bảng Customers
ALTER TABLE Customers
ADD COLUMN email VARCHAR(100) NOT NULL UNIQUE;

-- 3.2 Xóa cột ngày sinh ra khỏi bảng Employees
ALTER TABLE Employees
DROP COLUMN birthday;

-- PHẦN 2: TRUY VẤN DỮ LIỆU

-- Câu 4 - Chèn dữ liệu (Mỗi bảng ít nhất 5 bản ghi)
INSERT INTO Customers (customer_name, phone, address, email) VALUES
('Nguyen Van A', '0901234567', 'Ha Noi', 'nguyenvana@example.com'),
('Tran Thi B', '0912345678', 'Ho Chi Minh', 'tranthib@example.com'),
('Le Van C', '0923456789', 'Da Nang', 'levanc@example.com'),
('Pham Thi D', '0934567890', 'Hai Phong', 'phamthid@example.com'),
('Hoang Van E', '0945678901', 'Can Tho', 'hoangvane@example.com');

INSERT INTO Products (product_name, price, quantity, category) VALUES
('Laptop Dell Inspiron', 15000000, 50, 'Laptop'),
('Iphone 14', 22000000, 30, 'Phone'),
('Samsung Galaxy S23', 20000000, 40, 'Phone'),
('Mouse Logitech', 500000, 200, 'Accessories'),
('Keyboard Mechanical', 1200000, 150, 'Accessories');

INSERT INTO Employees (employee_name, position, salary, revenue) VALUES
('Nhan Vien 1', 'Sales', 10000000, 0),
('Nhan Vien 2', 'Sales', 10000000, 0),
('Nhan Vien 3', 'Manager', 20000000, 0),
('Nhan Vien 4', 'Marketing', 12000000, 0),
('Nhan Vien 5', 'Support', 9000000, 0);

-- Chèn dữ liệu Orders (Lưu ý: Năm và Tháng cần phù hợp với thời điểm hiện tại để test câu 6)
INSERT INTO Orders (customer_id, employee_id, order_date, total_amount) VALUES
(1, 1, NOW(), 30000000),
(1, 2, NOW(), 500000),
(2, 1, DATE_SUB(NOW(), INTERVAL 1 MONTH), 22000000),
(3, 2, NOW(), 20000000),
(4, 1, NOW(), 1200000);

INSERT INTO OrderDetails (order_id, product_id, quantity, unit_price) VALUES
(1, 1, 2, 15000000), -- Order 1: 2 Laptop
(2, 4, 1, 500000),   -- Order 2: 1 Mouse
(3, 2, 1, 22000000), -- Order 3: 1 Iphone
(4, 3, 1, 20000000), -- Order 4: 1 Samsung
(5, 5, 1, 1200000);  -- Order 5: 1 Keyboard

-- Câu 5 - Truy vấn cơ bản
-- 5.1 Lấy danh sách tất cả khách hàng
SELECT customer_id, customer_name, email, phone, address 
FROM Customers;

-- 5.2 Sửa thông tin sản phẩm product_id = 1
UPDATE Products
SET product_name = 'Laptop Dell XPS', price = 99.99
WHERE product_id = 1;

-- 5.3 Lấy thông tin đơn đặt hàng
SELECT o.order_id, c.customer_name, e.employee_name, o.total_amount, o.order_date
FROM Orders o
JOIN Customers c ON o.customer_id = c.customer_id
JOIN Employees e ON o.employee_id = e.employee_id;

-- Câu 6 - Truy vấn đầy đủ
-- 6.1 Đếm số lượng đơn hàng của mỗi khách hàng
SELECT c.customer_id, c.customer_name, COUNT(o.order_id) AS total_orders
FROM Customers c
LEFT JOIN Orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name;

-- 6.2 Thống kê tổng doanh thu của từng nhân viên trong năm hiện tại
SELECT e.employee_id, e.employee_name, SUM(o.total_amount) AS total_revenue
FROM Employees e
JOIN Orders o ON e.employee_id = o.employee_id
WHERE YEAR(o.order_date) = YEAR(CURRENT_DATE)
GROUP BY e.employee_id, e.employee_name;

-- 6.3 Thống kê những sản phẩm có số lượng đặt hàng lớn hơn 100 trong tháng hiện tại
SELECT p.product_id, p.product_name, SUM(od.quantity) AS total_ordered
FROM Products p
JOIN OrderDetails od ON p.product_id = od.product_id
JOIN Orders o ON od.order_id = o.order_id
WHERE MONTH(o.order_date) = MONTH(CURRENT_DATE) 
  AND YEAR(o.order_date) = YEAR(CURRENT_DATE)
GROUP BY p.product_id, p.product_name
HAVING total_ordered > 100
ORDER BY total_ordered DESC;

-- Câu 7 - Truy vấn nâng cao
-- 7.1 Lấy danh sách khách hàng chưa từng đặt hàng
SELECT customer_id, customer_name
FROM Customers
WHERE customer_id NOT IN (SELECT DISTINCT customer_id FROM Orders);

-- 7.2 Lấy danh sách sản phẩm có giá cao hơn giá trung bình
SELECT * FROM Products
WHERE price > (SELECT AVG(price) FROM Products);

-- 7.3 Tìm những khách hàng có mức chi tiêu cao nhất
SELECT c.customer_id, c.customer_name, SUM(o.total_amount) AS total_spending
FROM Customers c
JOIN Orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING total_spending = (
    SELECT SUM(total_amount) 
    FROM Orders 
    GROUP BY customer_id 
    ORDER BY SUM(total_amount) DESC 
    LIMIT 1
);

-- Câu 8 - Tạo view
-- 8.1 View view_order_list
CREATE VIEW view_order_list AS
SELECT o.order_id, c.customer_name, e.employee_name, o.total_amount, o.order_date
FROM Orders o
JOIN Customers c ON o.customer_id = c.customer_id
JOIN Employees e ON o.employee_id = e.employee_id
ORDER BY o.order_date DESC;

-- 8.2 View view_order_detail_product
CREATE VIEW view_order_detail_product AS
SELECT od.order_detail_id, p.product_name, od.quantity, od.unit_price
FROM OrderDetails od
JOIN Products p ON od.product_id = p.product_id
ORDER BY od.quantity DESC;

-- Câu 9 - Tạo thủ tục lưu trữ
DELIMITER //

-- 9.1 proc_insert_employee
CREATE PROCEDURE proc_insert_employee(
    IN p_name VARCHAR(100),
    IN p_position VARCHAR(50),
    IN p_salary DECIMAL(10,2),
    OUT p_new_id INT
)
BEGIN
    INSERT INTO Employees (employee_name, position, salary, revenue)
    VALUES (p_name, p_position, p_salary, 0);
    SET p_new_id = LAST_INSERT_ID();
END //

-- 9.2 proc_get_orderdetails
CREATE PROCEDURE proc_get_orderdetails(IN p_order_id INT)
BEGIN
    SELECT * FROM OrderDetails WHERE order_id = p_order_id;
END //

-- 9.3 proc_cal_total_amount_by_order
CREATE PROCEDURE proc_cal_total_amount_by_order(IN p_order_id INT)
BEGIN
    SELECT COUNT(DISTINCT product_id) AS product_type_count
    FROM OrderDetails
    WHERE order_id = p_order_id;
END //

DELIMITER ;

-- Câu 10 - Tạo trigger
DELIMITER //
CREATE TRIGGER trigger_after_insert_order_details
BEFORE INSERT ON OrderDetails
FOR EACH ROW
BEGIN
    DECLARE stock_quantity INT;
    
    -- Lấy số lượng tồn kho hiện tại
    SELECT quantity INTO stock_quantity FROM Products WHERE product_id = NEW.product_id;
    
    -- Kiểm tra số lượng
    IF stock_quantity < NEW.quantity THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Số lượng sản phẩm trong kho không đủ';
    ELSE
        -- Cập nhật kho (Trừ đi số lượng mua)
        UPDATE Products
        SET quantity = quantity - NEW.quantity
        WHERE product_id = NEW.product_id;
    END IF;
END //
DELIMITER ;

-- Câu 11 - Quản lý transaction
DELIMITER //
CREATE PROCEDURE proc_insert_order_details(
    IN p_order_id INT,
    IN p_product_id INT,
    IN p_quantity INT,
    IN p_unit_price DECIMAL(10,2)
)
BEGIN
    -- Khai báo biến để xử lý lỗi
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    -- 1. Kiểm tra mã hóa đơn tồn tại
    IF NOT EXISTS (SELECT 1 FROM Orders WHERE order_id = p_order_id) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Không tồn tại mã hóa đơn';
    END IF;

    -- 2. Chèn dữ liệu vào order_details
    INSERT INTO OrderDetails (order_id, product_id, quantity, unit_price)
    VALUES (p_order_id, p_product_id, p_quantity, p_unit_price);

    -- 3. Cập nhật tổng tiền đơn hàng
    UPDATE Orders
    SET total_amount = total_amount + (p_quantity * p_unit_price)
    WHERE order_id = p_order_id;

    COMMIT;
END //
DELIMITER ;