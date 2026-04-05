-- ============================================================
-- DELGADO & DELGADO - FIRMA DE ABOGADOS
-- Script de Base de Datos - Parcial 2
-- Aplicando Normalización hasta 3FN
-- ============================================================

PRAGMA foreign_keys = ON;

-- ============================================================
-- TABLA: usuarios
-- Almacena los abogados/usuarios del sistema
-- ============================================================
CREATE TABLE IF NOT EXISTS usuarios (
    id_usuario   INTEGER PRIMARY KEY AUTOINCREMENT,
    nombre       TEXT NOT NULL,
    apellido     TEXT NOT NULL,
    email        TEXT NOT NULL UNIQUE,
    password_hash TEXT NOT NULL,
    rol          TEXT NOT NULL DEFAULT 'abogado' CHECK(rol IN ('admin','abogado')),
    activo       INTEGER NOT NULL DEFAULT 1,
    created_at   TEXT NOT NULL DEFAULT (datetime('now'))
);

-- ============================================================
-- TABLA: aseguradoras
-- Catálogo de aseguradoras (ASSA, ANCON, CONANCE, etc.)
-- ============================================================
CREATE TABLE IF NOT EXISTS aseguradoras (
    id_aseguradora INTEGER PRIMARY KEY AUTOINCREMENT,
    nombre         TEXT NOT NULL UNIQUE,
    descripcion    TEXT,
    activo         INTEGER NOT NULL DEFAULT 1
);

-- ============================================================
-- TABLA: juzgados
-- Catálogo de juzgados disponibles
-- ============================================================
CREATE TABLE IF NOT EXISTS juzgados (
    id_juzgado  INTEGER PRIMARY KEY AUTOINCREMENT,
    nombre      TEXT NOT NULL UNIQUE,
    ubicacion   TEXT,
    activo      INTEGER NOT NULL DEFAULT 1
);

-- ============================================================
-- TABLA: tipos_caso
-- Catálogo de tipos de proceso legal (Tránsito, Penal, etc.)
-- ============================================================
CREATE TABLE IF NOT EXISTS tipos_caso (
    id_tipo_caso INTEGER PRIMARY KEY AUTOINCREMENT,
    nombre       TEXT NOT NULL UNIQUE,
    descripcion  TEXT
);

-- ============================================================
-- TABLA: expedientes
-- Tabla central que une todos los módulos
-- Cumple 1FN, 2FN y 3FN:
--   1FN: todos los atributos son atómicos
--   2FN: no hay dependencias parciales (PK simple)
--   3FN: no hay dependencias transitivas (FK en vez de texto)
-- ============================================================
CREATE TABLE IF NOT EXISTS expedientes (
    id_expediente      INTEGER PRIMARY KEY AUTOINCREMENT,
    codigo_expediente  TEXT NOT NULL UNIQUE,          -- ej: "24314560"
    conductor          TEXT NOT NULL,
    numero_caso        TEXT,
    fecha_inicio       TEXT NOT NULL,                 -- ISO: YYYY-MM-DD
    fecha_finalizacion TEXT,
    formato            TEXT,
    estado             TEXT NOT NULL DEFAULT 'pendiente'
                       CHECK(estado IN ('pendiente','en_curso','cerrado')),
    id_aseguradora     INTEGER NOT NULL,
    id_juzgado         INTEGER,
    id_tipo_caso       INTEGER NOT NULL,
    id_abogado         INTEGER NOT NULL,
    created_at         TEXT NOT NULL DEFAULT (datetime('now')),
    updated_at         TEXT NOT NULL DEFAULT (datetime('now')),
    FOREIGN KEY (id_aseguradora) REFERENCES aseguradoras(id_aseguradora),
    FOREIGN KEY (id_juzgado)     REFERENCES juzgados(id_juzgado),
    FOREIGN KEY (id_tipo_caso)   REFERENCES tipos_caso(id_tipo_caso),
    FOREIGN KEY (id_abogado)     REFERENCES usuarios(id_usuario)
);

-- ============================================================
-- VISTAS SQL
-- ============================================================

-- Vista 1: Expedientes con todos los datos relacionados (desnormalizado para lectura)
CREATE VIEW IF NOT EXISTS v_expedientes_detalle AS
SELECT
    e.id_expediente,
    e.codigo_expediente,
    e.conductor,
    e.numero_caso,
    e.fecha_inicio,
    e.fecha_finalizacion,
    e.estado,
    e.formato,
    a.nombre  AS aseguradora,
    j.nombre  AS juzgado,
    tc.nombre AS tipo_caso,
    u.nombre || ' ' || u.apellido AS abogado,
    e.created_at
FROM expedientes e
JOIN aseguradoras a  ON e.id_aseguradora = a.id_aseguradora
LEFT JOIN juzgados j ON e.id_juzgado     = j.id_juzgado
JOIN tipos_caso tc   ON e.id_tipo_caso   = tc.id_tipo_caso
JOIN usuarios u      ON e.id_abogado     = u.id_usuario;

-- Vista 2: Resumen de expedientes por estado (para el dashboard)
CREATE VIEW IF NOT EXISTS v_resumen_estados AS
SELECT
    estado,
    COUNT(*) AS total
FROM expedientes
GROUP BY estado;

-- Vista 3: Expedientes por abogado con conteo
CREATE VIEW IF NOT EXISTS v_expedientes_por_abogado AS
SELECT
    u.id_usuario,
    u.nombre || ' ' || u.apellido AS abogado,
    COUNT(e.id_expediente)        AS total_expedientes,
    SUM(CASE WHEN e.estado = 'pendiente'  THEN 1 ELSE 0 END) AS pendientes,
    SUM(CASE WHEN e.estado = 'en_curso'   THEN 1 ELSE 0 END) AS en_curso,
    SUM(CASE WHEN e.estado = 'cerrado'    THEN 1 ELSE 0 END) AS cerrados
FROM usuarios u
LEFT JOIN expedientes e ON u.id_usuario = e.id_abogado
WHERE u.rol = 'abogado'
GROUP BY u.id_usuario;

-- Vista 4: Agenda del día (expedientes con fecha de inicio = hoy)
CREATE VIEW IF NOT EXISTS v_agenda_hoy AS
SELECT
    e.codigo_expediente,
    e.conductor,
    a.nombre AS aseguradora,
    j.nombre AS juzgado,
    e.estado,
    u.nombre || ' ' || u.apellido AS abogado
FROM expedientes e
JOIN aseguradoras a  ON e.id_aseguradora = a.id_aseguradora
LEFT JOIN juzgados j ON e.id_juzgado     = j.id_juzgado
JOIN usuarios u      ON e.id_abogado     = u.id_usuario
WHERE DATE(e.fecha_inicio) = DATE('now');

-- Vista 5: Expedientes por aseguradora
CREATE VIEW IF NOT EXISTS v_expedientes_por_aseguradora AS
SELECT
    a.nombre AS aseguradora,
    COUNT(e.id_expediente)        AS total,
    SUM(CASE WHEN e.estado = 'pendiente' THEN 1 ELSE 0 END) AS pendientes,
    SUM(CASE WHEN e.estado = 'en_curso'  THEN 1 ELSE 0 END) AS en_curso,
    SUM(CASE WHEN e.estado = 'cerrado'   THEN 1 ELSE 0 END) AS cerrados
FROM aseguradoras a
LEFT JOIN expedientes e ON a.id_aseguradora = e.id_aseguradora
GROUP BY a.id_aseguradora;

-- ============================================================
-- DATOS INICIALES (SEED)
-- ============================================================

INSERT OR IGNORE INTO aseguradoras (nombre, descripcion) VALUES
    ('ASSA',          'Aseguradora de América S.A.'),
    ('ANCON',         'Seguros Ancon S.A.'),
    ('CONANCE',       'Conance Seguros'),
    ('INTEROCEANICA', 'Seguros Interoceánica'),
    ('PARTICULAR',    'Cliente particular sin aseguradora');

INSERT OR IGNORE INTO juzgados (nombre, ubicacion) VALUES
    ('Juzgado 1ro (Pedregal)', 'Pedregal, Panamá'),
    ('Juzgado 2do (Pedregal)', 'Pedregal, Panamá'),
    ('Juzgado 3ro (Pedregal)', 'Pedregal, Panamá'),
    ('Juzgado 4to (Pedregal)', 'Pedregal, Panamá'),
    ('Juzgado 5to (Pedregal)', 'Pedregal, Panamá'),
    ('Alcaldía de Panamá',     'Casco Antiguo, Panamá'),
    ('Chitre',                 'Chitre, Herrera');

INSERT OR IGNORE INTO tipos_caso (nombre, descripcion) VALUES
    ('Tránsito', 'Casos de accidentes de tránsito'),
    ('Penal',    'Casos de naturaleza penal');

INSERT OR IGNORE INTO usuarios (nombre, apellido, email, password_hash, rol) VALUES
    ('Juan',    'Pérez',    'jperez@delgado.com',    'hashed_pw_1', 'admin'),
    ('Diane',   'Campbell', 'dcampbell@delgado.com', 'hashed_pw_2', 'abogado'),
    ('Harold',  'Gray',     'hgray@delgado.com',     'hashed_pw_3', 'abogado'),
    ('William', 'Harris',   'wharris@delgado.com',   'hashed_pw_4', 'abogado'),
    ('Keith',   'Lee',      'klee@delgado.com',      'hashed_pw_5', 'abogado');

INSERT OR IGNORE INTO expedientes
    (codigo_expediente, conductor, numero_caso, fecha_inicio, fecha_finalizacion,
     formato, estado, id_aseguradora, id_juzgado, id_tipo_caso, id_abogado)
VALUES
    ('24314560', 'Anthony Trejo',          '5435435', '2019-01-07', NULL,            NULL,      'en_curso',  1, 5, 1, 2),
    ('24314561', 'Angel Delgado',          '5435436', '2019-01-07', NULL,            NULL,      'pendiente', 2, 4, 1, 3),
    ('24314562', 'Ricardo De Alba',        '5435437', '2019-01-07', NULL,            NULL,      'pendiente', 1, 5, 1, 4),
    ('24314563', 'Martin Amado Martinez',  '5435438', '2017-03-09', '2018-06-15',   '5435438', 'cerrado',   1, 1, 2, 5),
    ('24314564', 'Erick Vega',             '5435439', '2018-02-13', NULL,            NULL,      'en_curso',  2, 3, 1, 3),
    ('24314565', 'Melissa Diaz',           '5435440', '2018-11-02', NULL,            NULL,      'pendiente', 2, 2, 2, 2),
    ('24314566', 'Guillermo Ungo',         '5435441', '2019-07-12', NULL,            NULL,      'pendiente', 2, 6, 1, 4),
    ('24314567', 'Gilda De Goldner',       '5435442', '2019-01-07', '2019-03-15',   '5435442', 'cerrado',   1, 2, 2, 2),
    ('24314568', 'Yolanda Mora de Valdes', '5435443', '2019-02-09', NULL,            NULL,      'en_curso',  1, 1, 1, 3),
    ('24314569', 'Franco Campbell',        '5435435', '2019-01-09', '2019-03-15',   '5435435', 'cerrado',   1, 2, 2, 3);
