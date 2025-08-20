
-- =======================================================
--  Esquema PostgreSQL para "Informes de Líderes"
--  Compatible con tu frontend y las APIs (Vercel/Express)
--  Crea tablas + funciones auxiliares.
-- =======================================================

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- =========================
-- Tablas base
-- =========================

CREATE TABLE IF NOT EXISTS lideres (
  id                BIGSERIAL PRIMARY KEY,
  nombre            TEXT NOT NULL,
  diacono_coordinador TEXT,
  activo            BOOLEAN NOT NULL DEFAULT TRUE,
  creado_en         TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS superior (
  id          BIGSERIAL PRIMARY KEY,
  nombre      TEXT NOT NULL,
  creado_en   TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS subordinados (
  id           BIGSERIAL PRIMARY KEY,
  nombre       TEXT NOT NULL,
  superior_id  BIGINT REFERENCES superior(id) ON DELETE SET NULL,
  creado_en    TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- =========================
-- Tabla de informes
-- =========================

CREATE TABLE IF NOT EXISTS informes (
  id                         BIGSERIAL PRIMARY KEY,
  lider_id                   BIGINT REFERENCES lideres(id) ON DELETE SET NULL,
  diacono_coordinador        TEXT,
  fecha                      TIMESTAMPTZ NOT NULL DEFAULT NOW(),

  asistencia_miercoles       INTEGER NOT NULL DEFAULT 0,
  asistencia_viernes         INTEGER NOT NULL DEFAULT 0,
  asistencia_sabado          INTEGER NOT NULL DEFAULT 0,
  asistencia_domingo         INTEGER NOT NULL DEFAULT 0,
  asistencia_santa_cena      INTEGER NOT NULL DEFAULT 0,
  asistencia_doulos          INTEGER NOT NULL DEFAULT 0,
  contactado                 INTEGER NOT NULL DEFAULT 0,

  red_discipulos             INTEGER NOT NULL DEFAULT 0,
  nuevos_discipulos          INTEGER NOT NULL DEFAULT 0,
  ofrenda                    NUMERIC(12,2) NOT NULL DEFAULT 0,

  nombre_nuevos_discipulos   TEXT[] NOT NULL DEFAULT ARRAY[]::TEXT[],

  total_miercoles            INTEGER NOT NULL DEFAULT 0,
  total_viernes              INTEGER NOT NULL DEFAULT 0,
  total_sabado               INTEGER NOT NULL DEFAULT 0,
  total_domingo              INTEGER NOT NULL DEFAULT 0,

  creado_en                  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_informes_fecha ON informes(fecha DESC);
CREATE INDEX IF NOT EXISTS idx_informes_lider_id ON informes(lider_id);

-- =========================
-- Funciones auxiliares (opcionales pero útiles)
-- =========================

-- Devuelve informes entre fechas (si ambas NULL, últimos 500)
CREATE OR REPLACE FUNCTION obtener_informes_desde(p_desde TIMESTAMPTZ, p_hasta TIMESTAMPTZ)
RETURNS SETOF informes
LANGUAGE sql
AS $$
  SELECT *
  FROM informes
  WHERE (p_desde IS NULL OR fecha >= p_desde)
    AND (p_hasta IS NULL OR fecha <  p_hasta)
  ORDER BY fecha DESC
  LIMIT 500;
$$;

-- Totales (últimos 30 días). Ajusta a tu necesidad.
CREATE OR REPLACE FUNCTION resumen_totales_informes_reciente()
RETURNS TABLE (
  total_miercoles        BIGINT,
  total_viernes          BIGINT,
  total_sabado           BIGINT,
  total_domingo          BIGINT,
  total_santa_cena       BIGINT,
  total_doulos           BIGINT,
  total_contactado       BIGINT,
  total_red_discipulos   BIGINT,
  total_nuevos_discipulos BIGINT,
  total_ofrenda          NUMERIC
)
LANGUAGE sql
AS $$
  SELECT
    COALESCE(SUM(asistencia_miercoles),0),
    COALESCE(SUM(asistencia_viernes),0),
    COALESCE(SUM(asistencia_sabado),0),
    COALESCE(SUM(asistencia_domingo),0),
    COALESCE(SUM(asistencia_santa_cena),0),
    COALESCE(SUM(asistencia_doulos),0),
    COALESCE(SUM(contactado),0),
    COALESCE(SUM(red_discipulos),0),
    COALESCE(SUM(nuevos_discipulos),0),
    COALESCE(SUM(ofrenda),0)
  FROM informes
  WHERE fecha >= NOW() - INTERVAL '30 days';
$$;

-- Lista coordinadores/líderes
CREATE OR REPLACE FUNCTION obtener_coordinadores_lideres()
RETURNS SETOF lideres
LANGUAGE sql
AS $$
  SELECT * FROM lideres WHERE activo = TRUE ORDER BY nombre;
$$;

-- Superior por ID
CREATE OR REPLACE FUNCTION obtener_superior(p_id BIGINT)
RETURNS SETOF superior
LANGUAGE sql
AS $$
  SELECT * FROM superior WHERE id = p_id;
$$;

-- Subordinados por superior
CREATE OR REPLACE FUNCTION obtener_subordinados(p_superior_id BIGINT)
RETURNS SETOF subordinados
LANGUAGE sql
AS $$
  SELECT * FROM subordinados WHERE superior_id = p_superior_id ORDER BY nombre;
$$;

-- =========================
-- Seeds mínimos (opcional)
-- =========================

INSERT INTO superior (nombre)
SELECT 'Coordinación General' WHERE NOT EXISTS (SELECT 1 FROM superior);

INSERT INTO lideres (nombre, diacono_coordinador)
SELECT 'Líder Demo', 'Coordinación General'
WHERE NOT EXISTS (SELECT 1 FROM lideres);

INSERT INTO subordinados (nombre, superior_id)
SELECT 'Discípulo Demo', (SELECT id FROM superior LIMIT 1)
WHERE NOT EXISTS (SELECT 1 FROM subordinados);

-- Inserta un informe demo
INSERT INTO informes (
  lider_id, diacono_coordinador, fecha,
  asistencia_miercoles, asistencia_viernes, asistencia_sabado, asistencia_domingo,
  asistencia_santa_cena, asistencia_doulos, contactado,
  red_discipulos, nuevos_discipulos, ofrenda, nombre_nuevos_discipulos,
  total_miercoles, total_viernes, total_sabado, total_domingo
) SELECT
  (SELECT id FROM lideres LIMIT 1), 'Coordinación General', NOW(),
  10, 12, 15, 30, 5, 7, 20,
  40, 3, 50.00, ARRAY['Juan', 'María'],
  10, 12, 15, 30
WHERE NOT EXISTS (SELECT 1 FROM informes);
