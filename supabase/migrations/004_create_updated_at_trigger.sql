CREATE OR REPLACE FUNCTION public.actualizar_fecha_modificacion()
RETURNS TRIGGER
LANGUAGE plpgsql
SET search_path = ''
AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_seguimientos_updated_at
BEFORE UPDATE ON public.seguimientos
FOR EACH ROW
EXECUTE FUNCTION public.actualizar_fecha_modificacion();