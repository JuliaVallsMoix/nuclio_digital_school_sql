SET GLOBAL local_infile = 1;

-- Cargo el fichero PUNTUACION.csv directamente, convirtiendo las comas decimales a puntos
LOAD DATA LOCAL INFILE 'C:/Users/FDR/Documents/Nuclio Digital School/VisualStudioCode/m5_sql_para_data_analysts/johan/exercicis_entregables_johan/Ficheros-20260910/PUNTUACION.csv'
INTO TABLE nuclio.puntuacion
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ';'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(CODIGO_ALOJAMIENTO, @puntos, AGENCIA, @puntos_agencia)
SET
  PUNTOS = REPLACE(@puntos, ',', '.'),
  PUNTOS_AGENCIA = REPLACE(@puntos_agencia, ',', '.');
  
-- Compruebo que la tabla está vacía antes de insertar
SELECT COUNT(*) FROM nuclio.puntuacion;

-- Vacío la tabla para eliminar las filas mal cargadas anteriormente
TRUNCATE TABLE nuclio.puntuacion;

-- Inserto directamente los 20 registros de PUNTUACION, sin pasar por ningún fichero
INSERT INTO nuclio.puntuacion (CODIGO_ALOJAMIENTO, PUNTOS, AGENCIA, PUNTOS_AGENCIA) VALUES
('ALOJ001', 5.0, 'GlobalHome', 4.4),
('ALOJ002', 4.2, 'AndesRenta', 4.1),
('ALOJ003', 4.1, 'AlquilaFacil', 4.0),
('ALOJ004', 4.6, 'CaribeRent', 4.6),
('ALOJ005', 4.4, 'RentaTop', 3.8),
('ALOJ006', 4.3, 'TerraHouse', 4.9),
('ALOJ007', 4.9, 'SevillaRooms', 4.5),
('ALOJ008', 4.8, 'ChileVive', 4.3),
('ALOJ009', 4.7, 'MexicoRent', 4.8),
('ALOJ010', 4.8, 'UYAlquila', 4.9),
('ALOJ011', 4.0, 'MalagaTurismo', 4.9),
('ALOJ012', 4.2, 'CórdobaStay', 4.6),
('ALOJ013', 3.8, 'AndesElite', 4.3),
('ALOJ014', 4.7, 'BogotaLodge', 4.5),
('ALOJ015', 4.9, 'EasyStay Valencia', 4.7),
('ALOJ016', 4.3, 'PuntaAlquileres', 4.4),
('ALOJ017', 4.9, 'CuscoRenta', 4.4),
('ALOJ018', 4.7, 'MendozaRooms', 4.7),
('ALOJ019', 4.9, 'GDLRent', 4.2),
('ALOJ020', 4.9, 'VivaStay', 4.9);
  
  
