BEGIN;

-- Política de lectura de sectores
CREATE POLICY "sectores_select_authenticated"
ON public.sectores
FOR SELECT
TO authenticated
USING (true);

-- Política de lectura de alojamientos
CREATE POLICY "alojamientos_select_authenticated"
ON public.alojamientos
FOR SELECT
TO authenticated
USING (true);

-- Consultar seguimientos propios
CREATE POLICY "seguimientos_select_own"
ON public.seguimientos
FOR SELECT
TO authenticated
USING ((SELECT auth.uid()) = usuario_id);

-- Insertar seguimientos propios
CREATE POLICY "seguimientos_insert_own"
ON public.seguimientos
FOR INSERT
TO authenticated
WITH CHECK ((SELECT auth.uid()) = usuario_id);

-- Actualizar seguimientos propios
CREATE POLICY "seguimientos_update_own"
ON public.seguimientos
FOR UPDATE
TO authenticated
USING ((SELECT auth.uid()) = usuario_id)
WITH CHECK ((SELECT auth.uid()) = usuario_id);

-- Eliminar seguimientos propios
CREATE POLICY "seguimientos_delete_own"
ON public.seguimientos
FOR DELETE
TO authenticated
USING ((SELECT auth.uid()) = usuario_id);

COMMIT;