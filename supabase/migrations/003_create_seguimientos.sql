CREATE TABLE public.seguimientos (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    usuario_id UUID NOT NULL DEFAULT auth.uid(),
    alojamiento_id BIGINT NOT NULL,
    sector_id BIGINT NOT NULL,

    estado TEXT NOT NULL DEFAULT 'PENDIENTE'
        CHECK (estado IN (
            'PENDIENTE',
            'CONTACTADO',
            'PENDIENTE_VISITA',
            'DESCARTADO'
        )),

    notas TEXT NOT NULL DEFAULT '',
    es_favorito BOOLEAN NOT NULL DEFAULT FALSE,
    fecha_cita TIMESTAMPTZ,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT fk_seguimiento_usuario
        FOREIGN KEY (usuario_id)
        REFERENCES auth.users(id)
        ON DELETE CASCADE,

    CONSTRAINT fk_seguimiento_sector
        FOREIGN KEY (sector_id)
        REFERENCES public.sectores(id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_seguimiento_alojamiento
        FOREIGN KEY (alojamiento_id, sector_id)
        REFERENCES public.alojamientos(id, sector_id)
        ON DELETE CASCADE,

    CONSTRAINT uq_usuario_alojamiento
        UNIQUE (usuario_id, alojamiento_id)
);

CREATE INDEX idx_seguimientos_alojamiento
ON public.seguimientos(alojamiento_id);

CREATE INDEX idx_seguimientos_sector
ON public.seguimientos(sector_id);

ALTER TABLE public.seguimientos
ENABLE ROW LEVEL SECURITY;