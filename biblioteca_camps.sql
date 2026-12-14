
SET NAMES utf8mb4;
SET SQL_SAFE_UPDATES = 0;



DROP DATABASE IF EXISTS biblioteca_campus;
CREATE DATABASE biblioteca_campus;
USE biblioteca_campus;

/*Crea las tablas autor (id, nombre, nacionalidad) y libro (id, titulo, genero, anio,
id_autor) con su FOREIGN KEY hacia autor.*/

CREATE TABLE autor (
    id  INT   NOT NULL,
    nombre  VARCHAR(50) NOT NULL,
    nacionalidad VARCHAR(60),
    PRIMARY KEY (id)
);


CREATE TABLE libro (
    id INT NOT NULL,
    titulo VARCHAR(150) NOT NULL,
    genero  VARCHAR(50),
    anio   INT,
    id_autor INT NOT NULL,
    PRIMARY KEY (id),
    CONSTRAINT fk_libro_autor
        FOREIGN KEY (id_autor) REFERENCES autor (id)
);


/*Crea la tabla socio (id, nombre, programa, telefono VARCHAR(10)) sin llave primaria y
luego agrégala con ALTER TABLE ... ADD PRIMARY KEY.*/

CREATE TABLE socio(  
id INT NOT NULL,
nombre VARCHAR(50) NOT NULL,
programa VARCHAR(50),
telefono VARCHAR (10)
);
ALTER TABLE socio
ADD PRIMARY KEY (id);

/*Con ALTER TABLE ... MODIFY amplía el teléfono a VARCHAR(15) para admitir el
indicativo +57.*/
ALTER TABLE socio
MODIFY telefono VARCHAR(15);

/*Con ALTER TABLE ... ADD COLUMN agrega a libro la columna ejemplares (INT, por
defecto 1).*/

ALTER TABLE libro
ADD COLUMN ejemplares INT NOT NULL DEFAULT 1;

/*Crea la tabla prestamo (id autoincremental, id_libro, id_socio, fecha_prestamo,
fecha_devolucion que admite NULL) con dos FOREIGN KEY.*/
 CREATE TABLE prestamos (
 id INT NOT NULL AUTO_INCREMENT, 
 id_libro INT NOT NULL,
 id_socio INT NOT NULL,
 fecha_prestamo DATE NOT NULL,
 fecha_devolucion DATE NULL,
 PRIMARY KEY (id),
 CONSTRAINT fk_prestamo_libro
 FOREIGN KEY (id_libro)REFERENCES libro (id),
 CONSTRAINT fk_prestamos_socio
 FOREIGN KEY (id_socio)REFERENCES socio (id)
 );

-- Parte 2. DML 
-- Inserta 5 autores, 9 libros, 6 socios y 12 préstamos (ver datos en el script).

INSERT INTO autor (id, nombre, nacionalidad) VALUES
(1, 'Carlos Fuentes',         'Mexicana'),
(2, 'Julio Cortázar',         'Argentina'),
(3, 'Gabriel García Márquez', 'Colombiana'),
(4, 'Isabel Allende',         'Chilena'),
(5, 'Robert C. Martin',       'Estadounidense');

INSERT INTO libro (id, titulo, genero, anio, id_autor, ejemplares) VALUES
(101, 'Aura',                              'Novela',     1962, 1, 1),
(102, 'Rayuela',                           'Novela',     1963, 2, 2),
(103, 'Cien años de soledad',              'Novela',     1967, 3, 3),
(104, 'Crónica de una muerte anunciada',   'Novela',     1981, 3, 1),
(105, 'La casa de los espíritus',          'Novela',     1982, 4, 4),
(106, 'El amor en los tiempos del cólera', 'Novela',     1985, 3, 2),
(107, 'De amor y de sombra',               'Novela',     1984, 4, 1),
(108, 'Clean Code',                        'Tecnología', 2008, 5, 4),
(109, 'Clean Architecture',                'Tecnología', 2017, 5, 2);

INSERT INTO socio (id, nombre, programa, telefono) VALUES
(1, 'María Gómez',    'Ingeniería de Sistemas', '3001112233'),
(2, 'Carlos Pérez',   'Derecho',                '3012223344'),
(3, 'Laura Torres',   'Psicología',             '3023334455'),
(4, 'Jorge Castillo', 'Ingeniería Industrial',  '3034445566'),
(5, 'Sofía Rincón',   'Administración',         '3045556677'),
(6, 'Andrés Molina',  'Ingeniería de Sistemas', '3056667788');

INSERT INTO prestamos (id_libro, id_socio, fecha_prestamo, fecha_devolucion) VALUES
(103, 1, '2026-09-01', '2026-09-20'),  -- 1
(101, 3, '2026-09-05', '2026-09-25'),  -- 2
(105, 1, '2026-10-02', NULL),          -- 3  pendiente
(104, 4, '2026-10-05', '2026-10-18'),  -- 4
(102, 2, '2026-10-10', NULL),          -- 5  Carlos - Rayuela (se devuelve en 2.2)
(108, 6, '2026-10-12', '2026-10-30'),  -- 6  Andrés
(106, 5, '2026-10-15', '2026-11-02'),  -- 7
(109, 4, '2026-11-03', NULL),          -- 8  pendiente
(107, 3, '2026-11-05', NULL),          -- 9  pendiente
(103, 6, '2026-11-01', '2026-11-15'),  -- 10 Andrés
(108, 5, '2026-11-20', NULL),          -- 11 pendiente
(102, 1, '2026-11-25', '2026-12-05');  -- 12

/*Carlos devolvió "Rayuela" el 2026-11-16: actualiza el préstamo 5.*/
UPDATE prestamos
SET    fecha_devolucion = '2026-11-16'
WHERE  id = 5;

-- Jorge registró su teléfono +573186665544: actualízalo.
UPDATE socio
SET    telefono = '+573186665544'
WHERE  id = 4;

/*Se compró un ejemplar más de cada libro de Tecnología: actualiza todos con una sola
sentencia.*/

UPDATE libro
SET    ejemplares = ejemplares + 1
WHERE  genero = 'Tecnología';

/*Andrés (socio 6) se retira: elimina primero sus préstamos y luego el socio. Explica por
qué el orden importa (la FK no deja borrar un socio que tiene préstamos).*/

DELETE FROM prestamos WHERE id_socio = 6;
DELETE FROM socio    WHERE id = 6;

-- PARTE 3. DQL

-- Q1
SELECT titulo, genero, anio
FROM   libro
WHERE  anio < 1980
ORDER BY anio ASC;
-- Q2
SELECT titulo, anio
FROM   libro
WHERE  genero = 'Novela'
  AND  anio >= 1980;
-- Q3
SELECT titulo, genero, ejemplares
FROM   libro
WHERE  NOT (genero = 'Novela')
   OR  ejemplares >= 3;
-- Q4
SELECT id, id_libro, id_socio, fecha_prestamo
FROM   prestamo
WHERE  fecha_devolucion IS NULL;
