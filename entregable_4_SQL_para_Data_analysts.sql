-- Utilizo la base de datos nuclio para trabajar en ella
USE nuclio;

-- Creo la tabla ALOJAMIENTO con los campos del fichero 1
CREATE TABLE ALOJAMIENTO (
    CODIGO_ALOJAMIENTO VARCHAR(7) PRIMARY KEY, -- Código único del alojamiento, no puede repetirse ni estar vacío
    NOMBRE VARCHAR(50), -- Nombre del alojamiento
    CANT_BANYOS INT, -- Cantidad de baños que tiene
    CANT_HAB INT, -- Cantidad de habitaciones que tiene
    SALON ENUM('SI','NO'), -- Indica si tiene salón de estar
    TERRAZA ENUM('SI','NO'), -- Indica si tiene terraza
    AIREC_ACOND ENUM('SI','NO'), -- Indica si tiene aire acondicionado
    PISCINA ENUM('SI','NO'), -- Indica si tiene piscina
    SUPERFICIE DECIMAL(6,2) -- Superficie del alojamiento en metros cuadrados
);

-- Creo la tabla UBICACION con los campos del fichero 2
CREATE TABLE UBICACION (
    CODIGO_ALOJAMIENTO VARCHAR(7) PRIMARY KEY, -- Código único del alojamiento, no puede repetirse ni estar vacío
    PAIS VARCHAR(50), -- País donde se encuentra el alojamiento
    CIUDAD VARCHAR(50), -- Ciudad donde se encuentra el alojamiento
    DIST_METRO DECIMAL(5,2), -- Distancia al metro más cercano, en kilómetros
    DIST_CENTRO DECIMAL(5,2), -- Distancia al centro de la ciudad, en kilómetros
    FOREIGN KEY (CODIGO_ALOJAMIENTO) REFERENCES ALOJAMIENTO(CODIGO_ALOJAMIENTO) -- Relaciono cada ubicación con su alojamiento correspondiente
);

-- Creo la tabla PRECIO con los campos del fichero 3
CREATE TABLE PRECIO (
    CODIGO_ALOJAMIENTO VARCHAR(7) PRIMARY KEY, -- Código único del alojamiento, no puede repetirse ni estar vacío
    PRECIO_ALQUILER DECIMAL(8,2), -- Precio del alquiler por noche, en euros
    RESERVA ENUM('SI','NO'), -- Indica si es obligatorio pagar una reserva
    `%_RESERVA` DECIMAL(5,2), -- Indica el porcentaje de reserva que debe pagar el cliente
    FOREIGN KEY (CODIGO_ALOJAMIENTO) REFERENCES ALOJAMIENTO(CODIGO_ALOJAMIENTO) -- Relaciono cada precio con su alojamiento correspondiente
);

-- Creo la tabla PUNTUACION con los campos del fichero 4
CREATE TABLE PUNTUACION (
    CODIGO_ALOJAMIENTO VARCHAR(7) PRIMARY KEY, -- Código único del alojamiento, no puede repetirse ni estar vacío
    PUNTOS DECIMAL(3,1), -- Puntuación de confianza que los inquilinos le otorgan al alojamiento
    AGENCIA VARCHAR(50), -- Nombre de la agencia inmobiliaria que gestiona el alojamiento
    PUNTOS_AGENCIA DECIMAL(3,1), -- Puntuación que los inquilinos otorgan a la agencia
    FOREIGN KEY (CODIGO_ALOJAMIENTO) REFERENCES ALOJAMIENTO(CODIGO_ALOJAMIENTO) -- Relaciono cada puntuación con su alojamiento correspondiente
);

-- PRIMERA PARTE
-- Primer paso: crear la query de cada uno de las exigencias del cliente. Se debe crear una query para cada punto. (7 queries en total)

-- Selecciono los alojamientos que tienen terraza y aire acondicionado, pero no tienen piscina
SELECT 
    *
FROM
    ALOJAMIENTO
WHERE
    TERRAZA = 'SI' AND AIREC_ACOND = 'SI'
        AND PISCINA = 'NO';

-- Selecciono los alojamientos, excluyendo estudios sin salón y propiedades con un solo baño
SELECT 
    *
FROM
    ALOJAMIENTO
WHERE
    NOT (CANT_HAB = 0 AND SALON = 'NO')
        AND CANT_BANYOS > 1;

-- Selecciono los alojamientos con una superficie mínima de 80 metros cuadrados
SELECT 
    *
FROM
    ALOJAMIENTO
WHERE
    SUPERFICIE >= 80;

-- Selecciono las ubicaciones a 1km o más del metro y a 2km o más del centro
SELECT 
    *
FROM
    UBICACION
WHERE
    DIST_METRO >= 1 AND DIST_CENTRO >= 2;

-- Selecciono los precios que están dentro del rango permitido por el cliente
SELECT 
    *
FROM
    PRECIO
WHERE
    PRECIO_ALQUILER BETWEEN 1500 AND 2000;

-- Selecciono los precios cuyo porcentaje de reserva es del 25%
SELECT 
    *
FROM
    PRECIO
WHERE
    `%_RESERVA` = 25;

-- Selecciono las puntuaciones de confianza superiores a 4,5 y de agencia superiores a 4
SELECT 
    *
FROM
    PUNTUACION
WHERE
    PUNTOS > 4.5 AND PUNTOS_AGENCIA > 4;
    
-- Segundo paso: crear en una única query la combinación de los filtros anteriores para hallar las propiedades que finalmente cumplen con todas las exigencias del cliente.
-- Combino los 4 JOIN con USING para no duplicar la columna de unión
SELECT 
    *
FROM
    ALOJAMIENTO
        INNER JOIN
    PRECIO USING (CODIGO_ALOJAMIENTO)
        INNER JOIN
    PUNTUACION USING (CODIGO_ALOJAMIENTO)
        INNER JOIN
    UBICACION USING (CODIGO_ALOJAMIENTO)
WHERE
    NOT (CANT_HAB = 0 AND SALON = 'NO')
        AND CANT_BANYOS > 1
        AND TERRAZA = 'SI'
        AND AIREC_ACOND = 'SI'
        AND PISCINA = 'NO'
        AND SUPERFICIE >= 80
        AND DIST_METRO >= 1
        AND DIST_CENTRO >= 2
        AND PRECIO_ALQUILER BETWEEN 1500 AND 2000
        AND `%_RESERVA` = 25
        AND PUNTOS > 4.5
        AND PUNTOS_AGENCIA > 4;
        
-- Tercer paso: Como habéis visto, tenemos 4 propiedades que cumplen con todas las exigencias de nuestro cliente, ahora bien, desde tu punto de vista, haciendo un análisis de los datos del cliente y de todas sus exigencias ¿Cuál de estos 4 alojamientos le recomendarías y por qué?
/*
TERCER PASO: RECOMENDACIÓN FINAL

De las 4 propiedades que cumplen todos los filtros, se descarta Piso Centro
Histórico (ALOJ004) por estar ubicado en Francia, incumpliendo el requisito
de que las vacaciones deben ser en España.

De las 3 propiedades españolas restantes, se descarta también Ático del Sol
(ALOJ010, Bilbao): aunque presenta el mejor precio y una buena puntuación,
su ubicación en la costa cantábrica no garantiza el sol que el cliente
busca explícitamente para sus vacaciones de verano.

Entre Dúplex Las Rocas (ALOJ015, Málaga) y Piso Parque Central (ALOJ018,
Ibiza), se recomienda Dúplex Las Rocas. Ibiza es en julio uno de los
destinos con mayor afluencia mediática y de paparazzis de España, lo cual
contradice directamente la petición del cliente de alejarse del foco
mediático. Málaga ofrece el mismo clima soleado con mucha menor exposición
pública. Además, Dúplex Las Rocas cuenta con la mayor puntuación de
confianza de las 4 propiedades (4,9), la mayor superficie (120m²) y 4
habitaciones, lo que facilita alojar cómodamente a los 8 miembros de la
familia.

Por tanto, la recomendación final es Dúplex Las Rocas (ALOJ015), en
Málaga: es la única de las 4 propiedades que combina discreción mediática,
clima soleado garantizado, la mayor puntuación de confianza (4,9) y el
espacio suficiente (120m², 4 habitaciones) para alojar cómodamente a los
8 miembros de la familia durante sus vacaciones de verano.
*/

-- SEGUNDA PARTE
-- ¿Cuál es la suma total de metros cuadrados de los alojamientos que tienen piscina?
-- Sumo la superficie total de los alojamientos que tienen piscina
SELECT 
    SUM(SUPERFICIE) AS TOTAL_METROS_CUADRADOS
FROM
    ALOJAMIENTO
WHERE
    PISCINA = 'SI';

-- ¿Cuál es el alojamiento con mayor superficie?
-- Ordeno los alojamientos por superficie de mayor a menor y me quedo con el primero
SELECT 
    CODIGO_ALOJAMIENTO, NOMBRE, SUPERFICIE
FROM
    ALOJAMIENTO
ORDER BY SUPERFICIE DESC
LIMIT 1;

-- ¿Cuál es el alojamiento con menor superficie?
-- Ordeno los alojamientos por superficie de menor a mayor (por defecto) y me quedo con el primero
SELECT 
    CODIGO_ALOJAMIENTO, NOMBRE, SUPERFICIE
FROM
    ALOJAMIENTO
ORDER BY SUPERFICIE
LIMIT 1;

-- ¿Cuántos alojamientos tienen salón y cuántos tienen terraza?
-- Cuento cuántos alojamientos tienen salón y cuántos tienen terraza, en una sola consulta
SELECT 
    SUM(CASE
        WHEN SALON = 'SI' THEN 1
        ELSE 0
    END) AS ALOJAMIENTOS_CON_SALON,
    SUM(CASE
        WHEN TERRAZA = 'SI' THEN 1
        ELSE 0
    END) AS ALOJAMIENTOS_CON_TERRAZA
FROM
    ALOJAMIENTO;

-- ¿Cuántos alojamientos hay por cada país según nuestra tabla de UBICACIÓN?
-- Cuento cuántos alojamientos hay por cada país
SELECT 
    COUNT(CODIGO_ALOJAMIENTO) AS CANTIDAD_ALOJAMIENTOS, PAIS
FROM
    UBICACION
GROUP BY PAIS;

-- ¿Cuál es el promedio de precios de alquiler de todos los alojamientos según la tabla PRECIO?
-- Calculo el promedio de precios de alquiler de todos los alojamientos
SELECT 
    AVG(PRECIO_ALQUILER) AS PROMEDIO_PRECIOS_ALQUILER
FROM
    PRECIO;

-- ¿Cuál o cuáles son las agencias que tienen la mayor puntuación de agencia?
-- Selecciono la(s) agencia(s) que tienen la puntuación de agencia más alta
SELECT 
    AGENCIA, PUNTOS_AGENCIA
FROM
    PUNTUACION
WHERE
    PUNTOS_AGENCIA = (SELECT 
            MAX(PUNTOS_AGENCIA)
        FROM
            PUNTUACION);

