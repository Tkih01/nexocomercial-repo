CREATE DATABASE IF NOT EXISTS nexocomercial CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE nexocomercial;

CREATE TABLE IF NOT EXISTS departamentos (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL,
    responsable VARCHAR(80) NOT NULL
);

CREATE TABLE IF NOT EXISTS productos (
    id INT AUTO_INCREMENT PRIMARY KEY,
    sku VARCHAR(20) NOT NULL UNIQUE,
    nombre VARCHAR(100) NOT NULL,
    stock INT NOT NULL DEFAULT 0,
    precio DECIMAL(10,2) NOT NULL,
    departamento_id INT,
    FOREIGN KEY (departamento_id) REFERENCES departamentos(id)
);

INSERT IGNORE INTO departamentos (id, nombre, responsable) VALUES
(1, 'Ventas', 'Ana Martinez'),
(2, 'Contabilidad', 'Carlos Lopez'),
(3, 'TI', 'Soporte Nexo');

INSERT IGNORE INTO productos (sku, nombre, stock, precio, departamento_id) VALUES
('NX-101', 'Router Empresarial Dual-WAN', 15, 2450.00, 3),
('NX-102', 'Switch 24 Puertos Gigabit', 8, 3890.00, 3),
('NX-103', 'Terminal Punto de Venta', 22, 4120.00, 1),
('NX-104', 'Lector de Codigo de Barras USB', 40, 680.00, 1);

-- Ejecutar sustituyendo <APP_PASSWORD> y <READ_PASSWORD> por credenciales seguras:
-- CREATE USER 'nexo_app'@'localhost' IDENTIFIED BY '<APP_PASSWORD>';
-- GRANT SELECT, INSERT, UPDATE ON nexocomercial.* TO 'nexo_app'@'localhost';
-- CREATE USER 'nexo_lector'@'localhost' IDENTIFIED BY '<READ_PASSWORD>';
-- GRANT SELECT ON nexocomercial.* TO 'nexo_lector'@'localhost';
-- FLUSH PRIVILEGES;
