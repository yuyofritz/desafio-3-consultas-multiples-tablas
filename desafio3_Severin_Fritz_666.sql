-- ============================================================
-- DESAFÍO 3 - CONSULTAS EN MÚLTIPLES TABLAS
-- Nombre de la base de datos: desafio3_Severin_Fritz_666
-- ============================================================

-- 1. SETUP: Crear la base de datos
CREATE DATABASE desafio3_Severin_Fritz_666;

-- Conectarse a la base de datos (en psql: \c desafio3_Severin_Fritz_666)

-- ============================================================
-- CREACIÓN DE TABLAS
-- ============================================================

-- Tabla USUARIOS
CREATE TABLE usuarios (
    id          SERIAL PRIMARY KEY,
    email       VARCHAR(100) NOT NULL,
    nombre      VARCHAR(50)  NOT NULL,
    apellido    VARCHAR(50)  NOT NULL,
    rol         VARCHAR(20)  NOT NULL
);

-- Tabla POSTS
CREATE TABLE posts (
    id                  SERIAL PRIMARY KEY,
    titulo              VARCHAR(200) NOT NULL,
    contenido           TEXT NOT NULL,
    fecha_creacion      TIMESTAMP NOT NULL,
    fecha_actualizacion TIMESTAMP NOT NULL,
    destacado           BOOLEAN DEFAULT FALSE,
    usuario_id          BIGINT  -- puede ser NULL
);

-- Tabla COMENTARIOS
CREATE TABLE comentarios (
    id              SERIAL PRIMARY KEY,
    contenido       TEXT NOT NULL,
    fecha_creacion  TIMESTAMP NOT NULL,
    usuario_id      BIGINT NOT NULL,
    post_id         BIGINT NOT NULL
);

-- ============================================================
-- INSERCIÓN DE DATOS
-- ============================================================

-- 5 Usuarios (al menos 1 administrador)
INSERT INTO usuarios (email, nombre, apellido, rol) VALUES
('admin@desafiolatam.com',     'Carlos',  'Méndez',   'administrador'),  -- id 1
('maria.lopez@email.com',      'María',   'López',    'usuario'),        -- id 2
('juan.perez@email.com',       'Juan',    'Pérez',    'usuario'),        -- id 3
('ana.garcia@email.com',       'Ana',     'García',   'usuario'),        -- id 4
('pedro.silva@email.com',      'Pedro',   'Silva',    'usuario');        -- id 5

-- 5 Posts
-- Posts 1 y 2 → administrador (usuario_id = 1)
-- Posts 3 y 4 → usuario 2
-- Post 5 → sin usuario_id (NULL)
INSERT INTO posts (titulo, contenido, fecha_creacion, fecha_actualizacion, destacado, usuario_id) VALUES
('Introducción a SQL',           'SQL es un lenguaje de consulta estructurado...',          '2024-01-10 10:00:00', '2024-01-12 15:30:00', TRUE,  1),
('Joins en profundidad',         'Los joins permiten combinar datos de varias tablas...',  '2024-01-15 09:20:00', '2024-01-16 11:00:00', TRUE,  1),
('Funciones de agregado',        'COUNT, SUM, AVG, MAX y MIN son fundamentales...',        '2024-02-01 14:00:00', '2024-02-02 10:45:00', FALSE, 2),
('Subconsultas útiles',          'Las subconsultas nos permiten anidar consultas...',     '2024-02-10 16:30:00', '2024-02-11 09:15:00', FALSE, 2),
('Post huérfano sin autor',      'Este post no tiene un usuario asignado...',              '2024-03-01 08:00:00', '2024-03-01 08:00:00', FALSE, NULL);

-- 5 Comentarios
-- Comentarios 1, 2 y 3 → post 1 (usuarios 1, 2 y 3)
-- Comentarios 4 y 5 → post 2 (usuarios 1 y 2)
INSERT INTO comentarios (contenido, fecha_creacion, usuario_id, post_id) VALUES
('Excelente introducción, muy clara.',              '2024-01-11 11:00:00', 1, 1),
('Me ayudó mucho a entender lo básico.',            '2024-01-11 14:30:00', 2, 1),
('¿Podrías agregar más ejemplos prácticos?',        '2024-01-12 09:15:00', 3, 1),
('Los joins siempre me costaron, gracias!',         '2024-01-16 10:00:00', 1, 2),
('Muy buen resumen de INNER y LEFT JOIN.',          '2024-01-17 13:45:00', 2, 2);

-- ============================================================
-- REQUERIMIENTO 2
-- Cruza usuarios y posts mostrando: nombre, email, título y contenido
-- ============================================================
SELECT 
    u.nombre,
    u.email,
    p.titulo,
    p.contenido
FROM usuarios u
INNER JOIN posts p ON u.id = p.usuario_id;

-- ============================================================
-- REQUERIMIENTO 3
-- id, título y contenido de los posts de los administradores
-- ============================================================
SELECT 
    p.id,
    p.titulo,
    p.contenido
FROM posts p
INNER JOIN usuarios u ON p.usuario_id = u.id
WHERE u.rol = 'administrador';

-- ============================================================
-- REQUERIMIENTO 4
-- Cantidad de posts de cada usuario (id, email, cantidad)
-- Se usa LEFT JOIN partiendo de usuarios para incluir a quienes no tienen posts
-- ============================================================
SELECT 
    u.id,
    u.email,
    COUNT(p.id) AS cantidad_posts
FROM usuarios u
LEFT JOIN posts p ON u.id = p.usuario_id
GROUP BY u.id, u.email
ORDER BY u.id;

-- ============================================================
-- REQUERIMIENTO 5
-- Email del usuario que ha creado más posts (un solo registro)
-- ============================================================
SELECT 
    u.email
FROM usuarios u
INNER JOIN posts p ON u.id = p.usuario_id
GROUP BY u.email
ORDER BY COUNT(p.id) DESC
LIMIT 1;

-- ============================================================
-- REQUERIMIENTO 6
-- Fecha del último post de cada usuario (usando MAX)
-- ============================================================
SELECT 
    u.id,
    u.email,
    MAX(p.fecha_creacion) AS fecha_ultimo_post
FROM usuarios u
INNER JOIN posts p ON u.id = p.usuario_id
GROUP BY u.id, u.email
ORDER BY u.id;

-- ============================================================
-- REQUERIMIENTO 7
-- Título y contenido del post con más comentarios
-- ============================================================
SELECT 
    p.titulo,
    p.contenido
FROM posts p
INNER JOIN comentarios c ON p.id = c.post_id
GROUP BY p.id, p.titulo, p.contenido
ORDER BY COUNT(c.id) DESC
LIMIT 1;

-- ============================================================
-- REQUERIMIENTO 8
-- Título del post, contenido del post, contenido del comentario
-- y email del usuario que escribió el comentario
-- ============================================================
SELECT 
    p.titulo,
    p.contenido AS contenido_post,
    c.contenido AS contenido_comentario,
    u.email
FROM posts p
INNER JOIN comentarios c ON p.id = c.post_id
INNER JOIN usuarios u ON c.usuario_id = u.id
ORDER BY p.id, c.id;

-- ============================================================
-- REQUERIMIENTO 9
-- Contenido del último comentario de cada usuario
-- ============================================================
SELECT 
    u.email,
    c.contenido AS ultimo_comentario
FROM usuarios u
INNER JOIN comentarios c ON u.id = c.usuario_id
WHERE c.fecha_creacion = (
    SELECT MAX(c2.fecha_creacion)
    FROM comentarios c2
    WHERE c2.usuario_id = u.id
)
ORDER BY u.id;

-- ============================================================
-- REQUERIMIENTO 10
-- Emails de los usuarios que no han escrito ningún comentario
-- ============================================================
SELECT 
    u.email
FROM usuarios u
LEFT JOIN comentarios c ON u.id = c.usuario_id
GROUP BY u.id, u.email
HAVING COUNT(c.id) = 0;