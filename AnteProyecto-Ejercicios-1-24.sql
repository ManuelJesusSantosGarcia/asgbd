-- UT8 Programación de bases de datos
-- Ejercicios 1 al 24
-- Base de datos: VIDEOJUEGOS
-- Perfil GitHub: https://github.com/ManuelJesusSantosGarcia
--
-- Columnas de relación comprobadas en el esquema del temario:
-- plataforma_juego.id_desarrollador_juego -> desarrollador_juego.id_des_juego
-- plataforma_juego.anio_lanzamiento
-- El ejercicio 17 añade edad_recomendada a juego; ejecutar el ALTER una sola vez.

USE videojuegos;

-- =========================================================
-- EJERCICIO 1: Videojuegos del género MOBA
-- =========================================================
DROP PROCEDURE IF EXISTS ejercicio1;
DELIMITER $
CREATE PROCEDURE ejercicio1()
BEGIN
    SELECT j.nombre_juego
    FROM juego j
    INNER JOIN genero g ON j.id_genero = g.id_genero
    WHERE g.nombre_genero = 'MOBA';
END $
DELIMITER ;
CALL ejercicio1();

-- =========================================================
-- EJERCICIO 2: Videojuegos desarrollados por Supercell
-- =========================================================
DROP PROCEDURE IF EXISTS ejercicio2;
DELIMITER $
CREATE PROCEDURE ejercicio2()
BEGIN
    SELECT j.nombre_juego
    FROM juego j
    INNER JOIN desarrollador_juego dj ON dj.id_juego = j.id_juego
    INNER JOIN desarrollador d ON d.id_desarrollador = dj.id_desarrollador
    WHERE d.nombre_desarrollador = 'Supercell';
END $
DELIMITER ;
CALL ejercicio2();

-- =========================================================
-- EJERCICIO 3: Nombre y género de juegos publicados en PlayStation
-- =========================================================
DROP PROCEDURE IF EXISTS ejercicio3;
DELIMITER $
CREATE PROCEDURE ejercicio3()
BEGIN
    SELECT DISTINCT j.nombre_juego, g.nombre_genero
    FROM juego j
    INNER JOIN genero g ON g.id_genero = j.id_genero
    INNER JOIN desarrollador_juego dj ON dj.id_juego = j.id_juego
    INNER JOIN plataforma_juego pj ON pj.id_desarrollador_juego = dj.id_des_juego
    INNER JOIN plataforma p ON p.id_plataforma = pj.id_plataforma
    WHERE p.nombre_plataforma LIKE '%PlayStation%';
END $
DELIMITER ;
CALL ejercicio3();

-- =========================================================
-- EJERCICIO 4: Número de videojuegos lanzados en 2022
-- =========================================================
DROP PROCEDURE IF EXISTS ejercicio4;
DELIMITER $
CREATE PROCEDURE ejercicio4(OUT num_juegos INT)
BEGIN
    SELECT COUNT(DISTINCT j.id_juego)
    INTO num_juegos
    FROM juego j
    INNER JOIN desarrollador_juego dj ON dj.id_juego = j.id_juego
    INNER JOIN plataforma_juego pj ON pj.id_desarrollador_juego = dj.id_des_juego
    WHERE pj.anio_lanzamiento = 2022;
END $
DELIMITER ;
CALL ejercicio4(@num_2022);
SELECT @num_2022 AS juegos_lanzados_2022;

-- =========================================================
-- EJERCICIO 5: Porcentaje de videojuegos lanzados en 2022
-- Llama al ejercicio 4 y cuenta videojuegos únicos.
-- =========================================================
DROP PROCEDURE IF EXISTS ejercicio5;
DELIMITER $
CREATE PROCEDURE ejercicio5(OUT porcentaje DECIMAL(6,2))
BEGIN
    DECLARE num_2022 INT DEFAULT 0;
    DECLARE num_total INT DEFAULT 0;

    CALL ejercicio4(num_2022);

    SELECT COUNT(*)
    INTO num_total
    FROM juego;

    SET porcentaje = IF(num_total = 0, 0, (num_2022 * 100) / num_total);
END $
DELIMITER ;
CALL ejercicio5(@porcentaje_2022);
SELECT @porcentaje_2022 AS porcentaje_juegos_2022;

-- =========================================================
-- EJERCICIO 6: Concatenar dos cadenas (dos IN y un OUT)
-- =========================================================
DROP PROCEDURE IF EXISTS ejercicio6;
DELIMITER $
CREATE PROCEDURE ejercicio6(IN cadena1 VARCHAR(100), IN cadena2 VARCHAR(100), OUT resultado VARCHAR(201))
BEGIN
    SET resultado = CONCAT(cadena1, cadena2);
END $
DELIMITER ;
CALL ejercicio6('Hola ', 'mundo', @resultado6);
SELECT @resultado6 AS resultado;

-- =========================================================
-- EJERCICIO 7: Número de juegos de un género (OUT)
-- =========================================================
DROP PROCEDURE IF EXISTS ejercicio7;
DELIMITER $
CREATE PROCEDURE ejercicio7(IN genero_param VARCHAR(50), OUT num_juegos INT)
BEGIN
    SELECT COUNT(*)
    INTO num_juegos
    FROM juego j
    INNER JOIN genero g ON g.id_genero = j.id_genero
    WHERE g.nombre_genero = genero_param;
END $
DELIMITER ;
CALL ejercicio7('MOBA', @num_genero);
SELECT @num_genero AS numero_juegos;

-- =========================================================
-- EJERCICIO 8: INOUT, nombre del juego concatenado con género
-- =========================================================
DROP PROCEDURE IF EXISTS ejercicio8;
DELIMITER $
CREATE PROCEDURE ejercicio8(INOUT nombre_param VARCHAR(200))
BEGIN
    DECLARE genero_param VARCHAR(50);

    SELECT g.nombre_genero
    INTO genero_param
    FROM juego j
    INNER JOIN genero g ON g.id_genero = j.id_genero
    WHERE j.nombre_juego = nombre_param
    LIMIT 1;

    SET nombre_param = CONCAT(nombre_param, ' - ', IFNULL(genero_param, ''));
END $
DELIMITER ;
SET @nombre8 = 'Clash Royale';
CALL ejercicio8(@nombre8);
SELECT @nombre8 AS juego_y_genero;

-- =========================================================
-- EJERCICIO 9: Juegos de una plataforma entre dos años
-- =========================================================
DROP PROCEDURE IF EXISTS ejercicio9;
DELIMITER $
CREATE PROCEDURE ejercicio9(IN plataforma_param VARCHAR(50), IN anio_inicio INT, IN anio_fin INT, OUT num_juegos INT)
BEGIN
    SELECT COUNT(DISTINCT dj.id_juego)
    INTO num_juegos
    FROM plataforma p
    INNER JOIN plataforma_juego pj ON pj.id_plataforma = p.id_plataforma
    INNER JOIN desarrollador_juego dj ON dj.id_des_juego = pj.id_desarrollador_juego
    WHERE p.nombre_plataforma = plataforma_param
      AND pj.anio_lanzamiento BETWEEN anio_inicio AND anio_fin;
END $
DELIMITER ;
CALL ejercicio9('PlayStation', 2015, 2022, @num9);
SELECT @num9 AS numero_juegos;

-- =========================================================
-- EJERCICIO 10: Número de juegos de un desarrollador
-- =========================================================
DROP PROCEDURE IF EXISTS ejercicio10;
DELIMITER $
CREATE PROCEDURE ejercicio10(IN desarrollador_param VARCHAR(100), OUT num_juegos INT)
BEGIN
    SELECT COUNT(DISTINCT dj.id_juego)
    INTO num_juegos
    FROM desarrollador d
    INNER JOIN desarrollador_juego dj ON dj.id_desarrollador = d.id_desarrollador
    WHERE d.nombre_desarrollador = desarrollador_param;
END $
DELIMITER ;
CALL ejercicio10('Supercell', @num10);
SELECT @num10 AS numero_juegos;

-- =========================================================
-- EJERCICIO 11: Cambiar el nombre de un desarrollador
-- =========================================================
DROP PROCEDURE IF EXISTS ejercicio11;
DELIMITER $
CREATE PROCEDURE ejercicio11(IN id_param INT, IN nombre_nuevo VARCHAR(100))
BEGIN
    UPDATE desarrollador
    SET nombre_desarrollador = nombre_nuevo
    WHERE id_desarrollador = id_param;
END $
DELIMITER ;
-- Ejemplo de invocación (usar un ID válido; no ejecutar con datos de ejemplo sin revisar):
-- CALL ejercicio11(1, 'Nombre nuevo');

-- =========================================================
-- EJERCICIO 12: Mes a trimestre (IN y OUT)
-- =========================================================
DROP PROCEDURE IF EXISTS ejercicio12;
DELIMITER $
CREATE PROCEDURE ejercicio12(IN mes INT, OUT trimestre VARCHAR(30))
BEGIN
    IF mes BETWEEN 1 AND 3 THEN
        SET trimestre = 'Primer trimestre';
    ELSEIF mes BETWEEN 4 AND 6 THEN
        SET trimestre = 'Segundo trimestre';
    ELSEIF mes BETWEEN 7 AND 9 THEN
        SET trimestre = 'Tercer trimestre';
    ELSEIF mes BETWEEN 10 AND 12 THEN
        SET trimestre = 'Cuarto trimestre';
    ELSE
        SET trimestre = 'Mes no válido';
    END IF;
END $
DELIMITER ;
CALL ejercicio12(1, @trimestre12);
SELECT @trimestre12 AS trimestre;

-- =========================================================
-- EJERCICIO 13: Juegos de desarrollador en una plataforma
-- =========================================================
DROP PROCEDURE IF EXISTS ejercicio13;
DELIMITER $
CREATE PROCEDURE ejercicio13(IN desarrollador_param VARCHAR(100), IN plataforma_param VARCHAR(50), OUT resultado VARCHAR(200))
BEGIN
    DECLARE num_juegos INT DEFAULT 0;

    SELECT COUNT(DISTINCT dj.id_juego)
    INTO num_juegos
    FROM desarrollador d
    INNER JOIN desarrollador_juego dj ON dj.id_desarrollador = d.id_desarrollador
    INNER JOIN plataforma_juego pj ON pj.id_desarrollador_juego = dj.id_des_juego
    INNER JOIN plataforma p ON p.id_plataforma = pj.id_plataforma
    WHERE d.nombre_desarrollador = desarrollador_param
      AND p.nombre_plataforma = plataforma_param;

    IF num_juegos = 0 THEN
        SET resultado = 'No ha desarrollado ninguno';
    ELSE
        SET resultado = CONCAT('Número de juegos: ', num_juegos);
    END IF;
END $
DELIMITER ;
CALL ejercicio13('Supercell', 'Android', @resultado13);
SELECT @resultado13 AS resultado;

-- =========================================================
-- EJERCICIO 14: Edad recomendada por género (IF y CASE, equivalente al SWITCH del enunciado)
-- =========================================================
DROP PROCEDURE IF EXISTS ejercicio14_if;
DELIMITER $
CREATE PROCEDURE ejercicio14_if(IN juego_param VARCHAR(200), OUT edad INT)
BEGIN
    DECLARE genero_param VARCHAR(50);

    SELECT g.nombre_genero
    INTO genero_param
    FROM juego j
    INNER JOIN genero g ON g.id_genero = j.id_genero
    WHERE j.nombre_juego = juego_param
    LIMIT 1;

    IF genero_param = 'Estrategia' THEN
        SET edad = 7;
    ELSEIF genero_param = 'MOBA' THEN
        SET edad = 13;
    ELSEIF genero_param = 'ARPG' THEN
        SET edad = 16;
    ELSEIF genero_param = 'Mundo abierto' THEN
        SET edad = 18;
    ELSE
        SET edad = NULL;
    END IF;
END $
DELIMITER ;
CALL ejercicio14_if('Clash Royale', @edad14);
SELECT @edad14 AS edad_recomendada;

DROP PROCEDURE IF EXISTS ejercicio14_case;
DELIMITER $
CREATE PROCEDURE ejercicio14_case(IN juego_param VARCHAR(200), OUT edad INT)
BEGIN
    DECLARE genero_param VARCHAR(50);

    SELECT g.nombre_genero
    INTO genero_param
    FROM juego j
    INNER JOIN genero g ON g.id_genero = j.id_genero
    WHERE j.nombre_juego = juego_param
    LIMIT 1;

    CASE genero_param
        WHEN 'Estrategia' THEN SET edad = 7;
        WHEN 'MOBA' THEN SET edad = 13;
        WHEN 'ARPG' THEN SET edad = 16;
        WHEN 'Mundo abierto' THEN SET edad = 18;
        ELSE SET edad = NULL;
    END CASE;
END $
DELIMITER ;
CALL ejercicio14_case('Clash Royale', @edad14_case);
SELECT @edad14_case AS edad_recomendada;

-- =========================================================
-- EJERCICIO 15: Juegos de una plataforma hasta un año
DROP PROCEDURE IF EXISTS ejercicio15;
DELIMITER $
CREATE PROCEDURE ejercicio15(IN plataforma_param VARCHAR(50), IN anio_param INT, OUT resultado VARCHAR(250))
BEGIN
    DECLARE num_juegos INT DEFAULT 0;

    SELECT COUNT(DISTINCT dj.id_juego)
    INTO num_juegos
    FROM plataforma p
    INNER JOIN plataforma_juego pj ON pj.id_plataforma = p.id_plataforma
    INNER JOIN desarrollador_juego dj ON dj.id_des_juego = pj.id_desarrollador_juego
    WHERE p.nombre_plataforma = plataforma_param
      AND pj.anio_lanzamiento <= anio_param;

    IF num_juegos = 0 THEN
        SET resultado = CONCAT('No hay juegos para la plataforma ', plataforma_param, ' antes del año ', anio_param);
    ELSE
        SET resultado = CONCAT('Número de juegos: ', num_juegos);
    END IF;
END $
DELIMITER ;
CALL ejercicio15('PlayStation', 2020, @resultado15);
SELECT @resultado15 AS resultado;

-- EJERCICIO 16: Número de plataformas por juego (IF y CASE, equivalente al SWITCH del enunciado)
-- =========================================================
DROP PROCEDURE IF EXISTS ejercicio16_if;
DELIMITER $
CREATE PROCEDURE ejercicio16_if(IN juego_param VARCHAR(200), OUT resultado VARCHAR(20))
BEGIN
    DECLARE num_plataformas INT DEFAULT 0;

    SELECT COUNT(DISTINCT pj.id_plataforma)
    INTO num_plataformas
    FROM juego j
    INNER JOIN desarrollador_juego dj ON dj.id_juego = j.id_juego
    INNER JOIN plataforma_juego pj ON pj.id_desarrollador_juego = dj.id_des_juego
    WHERE j.nombre_juego = juego_param;

    IF num_plataformas <= 1 THEN
        SET resultado = 'Pocas';
    ELSEIF num_plataformas = 2 THEN
        SET resultado = 'Algunas';
    ELSE
        SET resultado = 'Muchas';
    END IF;
END $
DELIMITER ;
CALL ejercicio16_if('Clash Royale', @resultado16_if);
SELECT @resultado16_if AS plataformas;

DROP PROCEDURE IF EXISTS ejercicio16_case;
DELIMITER $
CREATE PROCEDURE ejercicio16_case(IN juego_param VARCHAR(200), OUT resultado VARCHAR(20))
BEGIN
    DECLARE num_plataformas INT DEFAULT 0;

    SELECT COUNT(DISTINCT pj.id_plataforma)
    INTO num_plataformas
    FROM juego j
    INNER JOIN desarrollador_juego dj ON dj.id_juego = j.id_juego
    INNER JOIN plataforma_juego pj ON pj.id_desarrollador_juego = dj.id_des_juego
    WHERE j.nombre_juego = juego_param;

    CASE
        WHEN num_plataformas <= 1 THEN SET resultado = 'Pocas';
        WHEN num_plataformas = 2 THEN SET resultado = 'Algunas';
        ELSE SET resultado = 'Muchas';
    END CASE;
END $
DELIMITER ;
CALL ejercicio16_case('Clash Royale', @resultado16_case);
SELECT @resultado16_case AS plataformas;

-- =========================================================
-- EJERCICIO 17: Añadir edad recomendada y actualizar por género
-- =========================================================
-- Si la columna ya existe, omitir el ALTER TABLE.
ALTER TABLE juego ADD COLUMN edad_recomendada INT;

DROP PROCEDURE IF EXISTS ejercicio17;
DELIMITER $
CREATE PROCEDURE ejercicio17(IN juego_param VARCHAR(200))
BEGIN
    UPDATE juego j
    INNER JOIN genero g ON g.id_genero = j.id_genero
    SET j.edad_recomendada = CASE
        WHEN g.nombre_genero = 'Estrategia' THEN 7
        WHEN g.nombre_genero = 'MOBA' THEN 13
        WHEN g.nombre_genero = 'ARPG' THEN 16
        WHEN g.nombre_genero = 'Mundo abierto' THEN 18
        ELSE j.edad_recomendada
    END
    WHERE j.nombre_juego = juego_param;
END $
DELIMITER ;
-- CALL ejercicio17('Clash Royale');

-- =========================================================
-- EJERCICIO 18: Nombre, edad y mensaje Adultos/Otros
-- =========================================================
DROP PROCEDURE IF EXISTS ejercicio18;
DELIMITER $
CREATE PROCEDURE ejercicio18()
BEGIN
    SELECT nombre_juego, edad_recomendada,
           IF(edad_recomendada > 18, 'Adultos', 'Otros') AS mensaje
    FROM juego;
END $
DELIMITER ;
CALL ejercicio18();

-- =========================================================
-- EJERCICIO 19: Juegos, desarrollador, plataforma y antigüedad
-- =========================================================
DROP PROCEDURE IF EXISTS ejercicio19;
DELIMITER $
CREATE PROCEDURE ejercicio19()
BEGIN
    SELECT j.nombre_juego, d.nombre_desarrollador, p.nombre_plataforma,
           pj.anio_lanzamiento,
           CASE
               WHEN pj.anio_lanzamiento <= 2015 THEN 'Antiguo'
               WHEN pj.anio_lanzamiento BETWEEN 2016 AND 2020 THEN 'Moderno'
               ELSE 'Nuevo'
           END AS antiguedad
    FROM juego j
    INNER JOIN desarrollador_juego dj ON dj.id_juego = j.id_juego
    INNER JOIN desarrollador d ON d.id_desarrollador = dj.id_desarrollador
    INNER JOIN plataforma_juego pj ON pj.id_desarrollador_juego = dj.id_des_juego
    INNER JOIN plataforma p ON p.id_plataforma = pj.id_plataforma;
END $
DELIMITER ;
CALL ejercicio19();

-- =========================================================
-- EJERCICIO 20: Mensaje con número de juegos de un género
-- =========================================================
DROP PROCEDURE IF EXISTS ejercicio20;
DELIMITER $
CREATE PROCEDURE ejercicio20(IN desarrollador_param VARCHAR(100), IN genero_param VARCHAR(50), OUT resultado VARCHAR(250))
BEGIN
    DECLARE num_juegos INT DEFAULT 0;

    SELECT COUNT(DISTINCT j.id_juego)
    INTO num_juegos
    FROM juego j
    INNER JOIN genero g ON g.id_genero = j.id_genero
    INNER JOIN desarrollador_juego dj ON dj.id_juego = j.id_juego
    INNER JOIN desarrollador d ON d.id_desarrollador = dj.id_desarrollador
    WHERE d.nombre_desarrollador = desarrollador_param
      AND g.nombre_genero = genero_param;

    IF num_juegos > 0 THEN
        SET resultado = CONCAT('El desarrollador ', desarrollador_param, ' ha creado ', num_juegos, ' juegos del género ', genero_param);
    ELSE
        SET resultado = CONCAT('El desarrollador ', desarrollador_param, ' no ha desarrollado ningún juego del género ', genero_param);
    END IF;
END $
DELIMITER ;
CALL ejercicio20('Supercell', 'MOBA', @resultado20);
SELECT @resultado20 AS resultado;

-- =========================================================
-- EJERCICIO 21: Edad recomendada; NULL se muestra como 99
-- =========================================================
DROP PROCEDURE IF EXISTS ejercicio21;
DELIMITER $
CREATE PROCEDURE ejercicio21()
BEGIN
    SELECT nombre_juego, IFNULL(edad_recomendada, 99) AS edad_recomendada
    FROM juego;
END $
DELIMITER ;
CALL ejercicio21();

-- =========================================================
-- EJERCICIO 22: Actualizar edad mediante CASE dentro de UPDATE
-- =========================================================
DROP PROCEDURE IF EXISTS ejercicio22;
DELIMITER $
CREATE PROCEDURE ejercicio22(IN juego_param VARCHAR(200))
BEGIN
    UPDATE juego j
    INNER JOIN genero g ON g.id_genero = j.id_genero
    SET j.edad_recomendada = CASE g.nombre_genero
        WHEN 'Estrategia' THEN 7
        WHEN 'MOBA' THEN 13
        WHEN 'ARPG' THEN 16
        WHEN 'Mundo abierto' THEN 18
        ELSE j.edad_recomendada
    END
    WHERE j.nombre_juego = juego_param;
END $
DELIMITER ;
-- CALL ejercicio22('Clash Royale');

-- =========================================================
-- EJERCICIO 23: Establecer edad solo si actualmente es NULL
-- =========================================================
DROP PROCEDURE IF EXISTS ejercicio23;
DELIMITER $
CREATE PROCEDURE ejercicio23(IN juego_param VARCHAR(200), IN edad_param INT)
BEGIN
    UPDATE juego
    SET edad_recomendada = edad_param
    WHERE nombre_juego = juego_param
      AND edad_recomendada IS NULL;
END $
DELIMITER ;
-- CALL ejercicio23('Nombre de juego', 12);

-- =========================================================
-- EJERCICIO 24: Mostrar NULL en el género que coincide
-- =========================================================
DROP PROCEDURE IF EXISTS ejercicio24;
DELIMITER $
CREATE PROCEDURE ejercicio24(IN genero_param VARCHAR(50))
BEGIN
    SELECT j.nombre_juego,
           NULLIF(g.nombre_genero, genero_param) AS nombre_genero
    FROM juego j
    INNER JOIN genero g ON g.id_genero = j.id_genero;
END $
DELIMITER ;
CALL ejercicio24('MOBA');

-- FIN DE LOS EJERCICIOS 1-24

-- NOTA DE REVISION: El esquema y los enunciados se contrastaron con el PDF.
-- El script no se ha ejecutado contra una instancia real de VIDEOJUEGOS;
-- revisar y probar especialmente el ALTER TABLE del ejercicio 17.
