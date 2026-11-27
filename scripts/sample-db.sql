-- Reconstructed example for the portfolio; descriptions are illustrative.
-- Run only in a dedicated lab database. Re-running INSERT adds duplicate rows.
CREATE DATABASE IF NOT EXISTS unir_lab
  CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE unir_lab;
CREATE TABLE IF NOT EXISTS servicios_aws (
    id INT AUTO_INCREMENT PRIMARY KEY,
    servicio VARCHAR(50) NOT NULL,
    descripcion VARCHAR(255) NOT NULL,
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
INSERT INTO servicios_aws (servicio, descripcion) VALUES
    ('EC2', 'Virtual machine and Docker deployment'),
    ('RDS', 'Managed MySQL database'),
    ('S3', 'Static website hosting');
SELECT * FROM servicios_aws ORDER BY id;
