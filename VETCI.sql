
CREATE DATABASE IF NOT EXISTS smart_tariff_system;
USE smart_tariff_system;


CREATE TABLE districts (
    district_id INT AUTO_INCREMENT PRIMARY KEY,
    district_name VARCHAR(100) NOT NULL,
    provider_name VARCHAR(100) NOT NULL,
    region_code VARCHAR(20),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


INSERT INTO districts (district_name, provider_name, region_code)
VALUES 
('Udupi', 'MESCOM', 'UD001'),
('Bangalore', 'BESCOM', 'BLR001'),
('Mangalore', 'MESCOM', 'MNG001');


CREATE TABLE tariff_settings (
    tariff_id INT AUTO_INCREMENT PRIMARY KEY,
    district_id INT NOT NULL,
    low_limit DECIMAL(10,2) NOT NULL,
    medium_limit DECIMAL(10,2) NOT NULL,
    high_limit DECIMAL(10,2) NOT NULL,
    last_updated TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (district_id) REFERENCES districts(district_id) ON DELETE CASCADE
);


INSERT INTO tariff_settings (district_id, low_limit, medium_limit, high_limit)
VALUES
(1, 2.00, 4.00, 6.00),
(2, 3.00, 5.00, 7.00),
(3, 2.50, 4.50, 6.50);


CREATE TABLE usage_data (
    usage_id INT AUTO_INCREMENT PRIMARY KEY,
    district_id INT NOT NULL,
    timestamp DATETIME DEFAULT CURRENT_TIMESTAMP,
    power_usage DECIMAL(10,2) NOT NULL,
    cost DECIMAL(10,2) NOT NULL,               
    tariff_level ENUM('Low', 'Medium', 'High') NOT NULL,
    FOREIGN KEY (district_id) REFERENCES districts(district_id) ON DELETE CASCADE
);


INSERT INTO usage_data (district_id, power_usage, cost, tariff_level)
VALUES
(1, 1.8, 3.60, 'Low'),
(1, 3.5, 7.00, 'Medium'),
(1, 6.2, 12.40, 'High'),
(2, 4.2, 8.40, 'Medium'),
(3, 2.1, 4.20, 'Low');


CREATE TABLE admin_users (
    admin_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    email VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


INSERT INTO admin_users (username, password_hash, email)
VALUES ('admin', 'hashed_password_here', 'admin@example.com');


CREATE VIEW district_summary AS
SELECT 
    d.district_name,
    d.provider_name,
    ROUND(AVG(u.power_usage), 2) AS avg_usage,
    ROUND(AVG(u.cost), 2) AS avg_cost,
    (SELECT tariff_level FROM usage_data WHERE district_id = d.district_id ORDER BY timestamp DESC LIMIT 1) AS current_level
FROM districts d
LEFT JOIN usage_data u ON d.district_id = u.district_id
GROUP BY d.district_id;
