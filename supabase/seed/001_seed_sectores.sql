INSERT INTO public.sectores (nombre)
VALUES
    ('Barbasquillo'),
    ('Sector UNAM'),
    ('Santa Martha')
ON CONFLICT (nombre) DO NOTHING;