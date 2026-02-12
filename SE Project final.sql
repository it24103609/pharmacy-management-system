-- Create database if not exists
IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = 'PharmacyDB1')
    CREATE DATABASE PharmacyDB1;
GO

-- Use the database
USE PharmacyDB1;
GO

-- 1. Users Table
CREATE TABLE users (
    id BIGINT IDENTITY(1,1) PRIMARY KEY,
    first_name NVARCHAR(100) NOT NULL,
    last_name NVARCHAR(100) NOT NULL,
    email NVARCHAR(255) UNIQUE NOT NULL,
    password NVARCHAR(255) NOT NULL,
    role NVARCHAR(50) NOT NULL,
    phone_number NVARCHAR(20),
    address NVARCHAR(MAX),
    enabled BIT NOT NULL DEFAULT 1,
    created_at DATETIME NOT NULL DEFAULT GETDATE(),
    updated_at DATETIME NOT NULL DEFAULT GETDATE()
);

-- Drop the trigger if it already exists (optional, avoids duplicates)
IF OBJECT_ID('trg_UpdateUserTimestamp', 'TR') IS NOT NULL
    DROP TRIGGER trg_UpdateUserTimestamp;
GO

-- Create trigger
CREATE TRIGGER trg_UpdateUserTimestamp
ON users
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    -- Update the updated_at column for modified rows
    UPDATE users
    SET updated_at = GETDATE()
    FROM users u
    INNER JOIN inserted i ON u.id = i.id;
END
GO


-- 2. Medicines Table
CREATE TABLE medicine (
    id BIGINT IDENTITY(1,1) PRIMARY KEY,
    name NVARCHAR(255) NOT NULL,
    description NVARCHAR(MAX),
    price DECIMAL(10, 2) NOT NULL,
    quantity INT NOT NULL,
    manufacturer NVARCHAR(255),
    expiry_date DATE,
    category NVARCHAR(100),
    low_stock_threshold INT
);

-- 3. Prescriptions Table
CREATE TABLE prescriptions (
    id BIGINT IDENTITY(1,1) PRIMARY KEY,
    customer_id BIGINT NOT NULL,
    file_path NVARCHAR(500) NOT NULL,
    status NVARCHAR(20) NOT NULL DEFAULT 'PENDING',
    uploaded_at DATETIME NOT NULL DEFAULT GETDATE(),
    reviewed_at DATETIME,
    rejection_reason NVARCHAR(MAX),
    FOREIGN KEY (customer_id) REFERENCES users(id) ON DELETE CASCADE
);

-- 4. Orders Table
CREATE TABLE orders (
    id BIGINT IDENTITY(1,1) PRIMARY KEY,
    customer_id BIGINT NOT NULL,
    total_amount DECIMAL(10, 2) NOT NULL,
    status NVARCHAR(20) NOT NULL DEFAULT 'PENDING',
    approved BIT NOT NULL DEFAULT 0,
    created_at DATETIME NOT NULL DEFAULT GETDATE(),
    paid_at DATETIME,
    FOREIGN KEY (customer_id) REFERENCES users(id) ON DELETE CASCADE
);

-- 5. Order Items Table
CREATE TABLE order_items (
    id BIGINT IDENTITY(1,1) PRIMARY KEY,
    order_id BIGINT NOT NULL,
    medicine_id BIGINT NOT NULL,
    quantity INT NOT NULL,
    price_per_unit DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
    FOREIGN KEY (medicine_id) REFERENCES medicines(id) ON DELETE CASCADE
);

-- 6. Feedback Table
CREATE TABLE feedback (
    id BIGINT IDENTITY(1,1) PRIMARY KEY,
    customer_id BIGINT NOT NULL,
    medicine_id BIGINT,
    rating INT NOT NULL CHECK (rating BETWEEN 1 AND 5),
    comment NVARCHAR(MAX),
    created_at DATETIME NOT NULL DEFAULT GETDATE(),
    FOREIGN KEY (customer_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (medicine_id) REFERENCES medicines(id) ON DELETE SET NULL
);

INSERT INTO users (first_name, last_name, email, password, role, enabled) VALUES
('System', 'Administrator', 'admin@pharmacy.com', 'admin123', 'ADMIN', 1),
('John', 'Pharmacist', 'pharmacist@pharmacy.com', 'pharma123', 'PHARMACIST', 1),
('Sarah', 'Manager', 'manager@pharmacy.com', 'manager123', 'MANAGER', 1),
('Mike', 'Customer', 'customer@pharmacy.com', 'customer123', 'CUSTOMER', 1),
('David', 'Delivery', 'delivery@pharmacy.com', 'delivery123', 'DELIVERY_STAFF', 1),
('Imasha', 'Perera', 'imasha@gmail.com', 'hi123', 'CUSTOMER', 1);

INSERT INTO medicines (name, description, price, quantity, manufacturer, expiry_date, category, low_stock_threshold) VALUES
('Paracetamol 500mg', 'Pain and fever relief', 25.50, 150, 'ABC Pharma', '2026-12-31', 'Pain Relief', 20),
('Amoxicillin 250mg', 'Antibiotic for bacterial infections', 85.00, 80, 'MediCare Labs', '2025-10-15', 'Antibiotics', 15),
('Vitamin C 1000mg', 'Immune system support', 45.75, 200, 'HealthPlus', '2027-03-20', 'Vitamins', 30),
('Loratadine 10mg', 'Allergy relief', 60.25, 5, 'AllerGone Inc.', '2025-08-10', 'Allergy', 10),
('Insulin Pen', 'For diabetes management', 1200.00, 12, 'Diabetix', '2025-07-01', 'Diabetes', 5);

SELECT 'Users' AS Table_Name, COUNT(*) AS Record_Count FROM users
UNION ALL
SELECT 'Medicines', COUNT(*) FROM medicines
UNION ALL
SELECT 'Prescriptions', COUNT(*) FROM prescriptions
UNION ALL
SELECT 'Orders', COUNT(*) FROM orders
UNION ALL
SELECT 'Order Items', COUNT(*) FROM order_items
UNION ALL
SELECT 'Feedback', COUNT(*) FROM feedback;


SELECT id, first_name, email, discount_type 
FROM users 
WHERE email = 'imasha@gmail.com';


SELECT * FROM users
SELECT * FROM medicine
SELECT * FROM prescriptions
SELECT * FROM orders
SELECT * FROM order_items
SELECT * FROM feedback