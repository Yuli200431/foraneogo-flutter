CREATE TABLE public.alojamientos (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    titulo TEXT NOT NULL,
    tipo TEXT NOT NULL CHECK (
        tipo IN ('Habitación', 'Departamento', 'Estudio', 'Suite')
    ),
    precio_mensual NUMERIC(10,2) NOT NULL
        CHECK (precio_mensual >= 0),
    habitaciones INTEGER NOT NULL
        CHECK (habitaciones >= 1),
    sector_id BIGINT NOT NULL,
    direccion TEXT NOT NULL,
    imagen_url TEXT,
    tiene_wifi BOOLEAN NOT NULL DEFAULT FALSE,
    tiene_agua BOOLEAN NOT NULL DEFAULT FALSE,
    tiene_luz BOOLEAN NOT NULL DEFAULT FALSE,
    lavanderia BOOLEAN NOT NULL DEFAULT FALSE,
    amoblado BOOLEAN NOT NULL DEFAULT FALSE,
    descripcion TEXT NOT NULL,
    telefono_propietario TEXT NOT NULL,
    whatsapp_propietario TEXT NOT NULL,
    calificacion REAL NOT NULL DEFAULT 0
        CHECK (calificacion BETWEEN 0 AND 5),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT fk_alojamiento_sector
        FOREIGN KEY (sector_id)
        REFERENCES public.sectores(id)
        ON DELETE RESTRICT,

    CONSTRAINT uq_alojamiento_sector
        UNIQUE (id, sector_id)
);

CREATE INDEX idx_alojamientos_sector
    ON public.alojamientos(sector_id);

ALTER TABLE public.alojamientos
    ENABLE ROW LEVEL SECURITY;