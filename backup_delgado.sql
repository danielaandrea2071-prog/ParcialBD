-- DELGADO & DELGADO - Backup completo
-- Generado automáticamente

BEGIN TRANSACTION;
CREATE TABLE aseguradoras (
    id_aseguradora INTEGER PRIMARY KEY AUTOINCREMENT,
    nombre         TEXT NOT NULL UNIQUE,
    descripcion    TEXT,
    activo         INTEGER NOT NULL DEFAULT 1
);
INSERT INTO "aseguradoras" VALUES(1,'ASSA','Aseguradora de América S.A.',1);
INSERT INTO "aseguradoras" VALUES(2,'ANCON','Seguros Ancon S.A.',1);
INSERT INTO "aseguradoras" VALUES(3,'CONANCE','Conance Seguros',1);
INSERT INTO "aseguradoras" VALUES(4,'INTEROCEANICA','Seguros Interoceánica',1);
INSERT INTO "aseguradoras" VALUES(5,'PARTICULAR','Cliente particular sin aseguradora',1);
CREATE TABLE expedientes (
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
INSERT INTO "expedientes" VALUES(1,'24314560','Anthony Trejo','5435435','2019-01-07',NULL,NULL,'en_curso',1,5,1,2,'2026-04-05 01:14:17','2026-04-05 01:14:17');
INSERT INTO "expedientes" VALUES(2,'24314561','Angel Delgado','5435436','2019-01-07',NULL,NULL,'pendiente',2,4,1,3,'2026-04-05 01:14:17','2026-04-05 01:14:17');
INSERT INTO "expedientes" VALUES(3,'24314562','Ricardo De Alba','5435437','2019-01-07',NULL,NULL,'pendiente',1,5,1,4,'2026-04-05 01:14:17','2026-04-05 01:14:17');
INSERT INTO "expedientes" VALUES(4,'24314563','Martin Amado Martinez','5435438','2017-03-09','2018-06-15','5435438','cerrado',1,1,2,5,'2026-04-05 01:14:17','2026-04-05 01:14:17');
INSERT INTO "expedientes" VALUES(5,'24314564','Erick Vega','5435439','2018-02-13',NULL,NULL,'en_curso',2,3,1,3,'2026-04-05 01:14:17','2026-04-05 01:14:17');
INSERT INTO "expedientes" VALUES(6,'24314565','Melissa Diaz','5435440','2018-11-02',NULL,NULL,'pendiente',2,2,2,2,'2026-04-05 01:14:17','2026-04-05 01:14:17');
INSERT INTO "expedientes" VALUES(7,'24314566','Guillermo Ungo','5435441','2019-07-12',NULL,NULL,'pendiente',2,6,1,4,'2026-04-05 01:14:17','2026-04-05 01:14:17');
INSERT INTO "expedientes" VALUES(8,'24314567','Gilda De Goldner','5435442','2019-01-07','2019-03-15','5435442','cerrado',1,2,2,2,'2026-04-05 01:14:17','2026-04-05 01:14:17');
INSERT INTO "expedientes" VALUES(9,'24314568','Yolanda Mora de Valdes','5435443','2019-02-09',NULL,NULL,'en_curso',1,1,1,3,'2026-04-05 01:14:17','2026-04-05 01:14:17');
INSERT INTO "expedientes" VALUES(10,'24314569','Franco Campbell','5435435','2019-01-09','2019-03-15','5435435','cerrado',1,2,2,3,'2026-04-05 01:14:17','2026-04-05 01:14:17');
INSERT INTO "expedientes" VALUES(11,'TEST001','Jose Rodriguez',NULL,'2024-04-04',NULL,NULL,'pendiente',1,NULL,1,2,'2026-04-05 01:14:26','2026-04-05 01:14:26');
CREATE TABLE juzgados (
    id_juzgado  INTEGER PRIMARY KEY AUTOINCREMENT,
    nombre      TEXT NOT NULL UNIQUE,
    ubicacion   TEXT,
    activo      INTEGER NOT NULL DEFAULT 1
);
INSERT INTO "juzgados" VALUES(1,'Juzgado 1ro (Pedregal)','Pedregal, Panamá',1);
INSERT INTO "juzgados" VALUES(2,'Juzgado 2do (Pedregal)','Pedregal, Panamá',1);
INSERT INTO "juzgados" VALUES(3,'Juzgado 3ro (Pedregal)','Pedregal, Panamá',1);
INSERT INTO "juzgados" VALUES(4,'Juzgado 4to (Pedregal)','Pedregal, Panamá',1);
INSERT INTO "juzgados" VALUES(5,'Juzgado 5to (Pedregal)','Pedregal, Panamá',1);
INSERT INTO "juzgados" VALUES(6,'Alcaldía de Panamá','Casco Antiguo, Panamá',1);
INSERT INTO "juzgados" VALUES(7,'Chitre','Chitre, Herrera',1);
CREATE TABLE tipos_caso (
    id_tipo_caso INTEGER PRIMARY KEY AUTOINCREMENT,
    nombre       TEXT NOT NULL UNIQUE,
    descripcion  TEXT
);
INSERT INTO "tipos_caso" VALUES(1,'Tránsito','Casos de accidentes de tránsito');
INSERT INTO "tipos_caso" VALUES(2,'Penal','Casos de naturaleza penal');
CREATE TABLE usuarios (
    id_usuario   INTEGER PRIMARY KEY AUTOINCREMENT,
    nombre       TEXT NOT NULL,
    apellido     TEXT NOT NULL,
    email        TEXT NOT NULL UNIQUE,
    password_hash TEXT NOT NULL,
    rol          TEXT NOT NULL DEFAULT 'abogado' CHECK(rol IN ('admin','abogado')),
    activo       INTEGER NOT NULL DEFAULT 1,
    created_at   TEXT NOT NULL DEFAULT (datetime('now'))
);
INSERT INTO "usuarios" VALUES(1,'Juan','Pérez','jperez@delgado.com','hashed_pw_1','admin',1,'2026-04-05 01:14:17');
INSERT INTO "usuarios" VALUES(2,'Diane','Campbell','dcampbell@delgado.com','hashed_pw_2','abogado',1,'2026-04-05 01:14:17');
INSERT INTO "usuarios" VALUES(3,'Harold','Gray','hgray@delgado.com','hashed_pw_3','abogado',1,'2026-04-05 01:14:17');
INSERT INTO "usuarios" VALUES(4,'William','Harris','wharris@delgado.com','hashed_pw_4','abogado',1,'2026-04-05 01:14:17');
INSERT INTO "usuarios" VALUES(5,'Keith','Lee','klee@delgado.com','hashed_pw_5','abogado',1,'2026-04-05 01:14:17');
CREATE VIEW v_expedientes_detalle AS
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
CREATE VIEW v_resumen_estados AS
SELECT
    estado,
    COUNT(*) AS total
FROM expedientes
GROUP BY estado;
CREATE VIEW v_expedientes_por_abogado AS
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
CREATE VIEW v_agenda_hoy AS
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
CREATE VIEW v_expedientes_por_aseguradora AS
SELECT
    a.nombre AS aseguradora,
    COUNT(e.id_expediente)        AS total,
    SUM(CASE WHEN e.estado = 'pendiente' THEN 1 ELSE 0 END) AS pendientes,
    SUM(CASE WHEN e.estado = 'en_curso'  THEN 1 ELSE 0 END) AS en_curso,
    SUM(CASE WHEN e.estado = 'cerrado'   THEN 1 ELSE 0 END) AS cerrados
FROM aseguradoras a
LEFT JOIN expedientes e ON a.id_aseguradora = e.id_aseguradora
GROUP BY a.id_aseguradora;
DELETE FROM "sqlite_sequence";
INSERT INTO "sqlite_sequence" VALUES('aseguradoras',5);
INSERT INTO "sqlite_sequence" VALUES('juzgados',7);
INSERT INTO "sqlite_sequence" VALUES('tipos_caso',2);
INSERT INTO "sqlite_sequence" VALUES('usuarios',5);
INSERT INTO "sqlite_sequence" VALUES('expedientes',11);
COMMIT;