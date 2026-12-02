-- =============================================================================
-- TEMPLATE: Migración de remediación RLS — Supabase
-- Uso: copiar este archivo, adaptar los nombres de tabla y funciones,
--      y guardar como migrations/<timestamp>_rls_remediation.sql
-- Filosofía: idempotente (se puede correr N veces sin romper nada),
--             read-safe (no borra data), prod-safe (solo cambia permisos).
-- =============================================================================

-- -----------------------------------------------------------------------------
-- BLOQUE 1: Tablas de CATÁLOGO — referencia pública, cualquier user puede leer
-- Ejemplos típicos: categories, service_types, locations, config
-- Patrón: RLS on + policy SELECT USING(true)
-- -----------------------------------------------------------------------------

-- Habilitar RLS (no-op si ya está on)
ALTER TABLE public.categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.service_types ENABLE ROW LEVEL SECURITY;

-- Policy de lectura abierta (DROP IF EXISTS garantiza idempotencia)
DROP POLICY IF EXISTS "allow_anon_select_categories" ON public.categories;
CREATE POLICY "allow_anon_select_categories"
  ON public.categories
  FOR SELECT
  USING (true);

DROP POLICY IF EXISTS "allow_anon_select_service_types" ON public.service_types;
CREATE POLICY "allow_anon_select_service_types"
  ON public.service_types
  FOR SELECT
  USING (true);

-- Nota: USING(true) en tablas de catálogo es correcto e intencional.
--       Solo es peligroso en tablas con data de usuarios.


-- -----------------------------------------------------------------------------
-- BLOQUE 2: Tablas por DUEÑO — usadas en realtime, data por usuario
-- Ejemplos típicos: bookings, notifications, user_profiles, schedules
-- Patrón: RLS on + policy SELECT WHERE auth.uid() = <campo_owner>
-- Ajustar el nombre del campo owner según la tabla (user_id, client_id, etc.)
-- -----------------------------------------------------------------------------

ALTER TABLE public.bookings ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "owner_select_bookings" ON public.bookings;
CREATE POLICY "owner_select_bookings"
  ON public.bookings
  FOR SELECT
  USING (auth.uid() = user_id);  -- cambiar 'user_id' al campo real

-- Si la tabla tiene tanto client_id como professional_id (ej. bookings compartida):
DROP POLICY IF EXISTS "owner_select_bookings_dual" ON public.bookings;
CREATE POLICY "owner_select_bookings_dual"
  ON public.bookings
  FOR SELECT
  USING (
    auth.uid() = client_id
    OR auth.uid() = professional_id
  );

ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "owner_select_notifications" ON public.notifications;
CREATE POLICY "owner_select_notifications"
  ON public.notifications
  FOR SELECT
  USING (auth.uid() = user_id);

-- Para INSERT/UPDATE desde la app (si la app escribe directo, no solo lee):
DROP POLICY IF EXISTS "owner_insert_notifications" ON public.notifications;
CREATE POLICY "owner_insert_notifications"
  ON public.notifications
  FOR INSERT
  WITH CHECK (auth.uid() = user_id);


-- -----------------------------------------------------------------------------
-- BLOQUE 3: Tablas SOLO-BACKEND — el backend usa service_role, que bypassa RLS
-- Ejemplos típicos: audit_log, payments, internal_metrics, jobs
-- Patrón: RLS on SIN policies = cerrado para anon y authenticated.
--         service_role bypassa RLS de todas formas → backend no se rompe.
-- NO crear ninguna policy aquí. Solo habilitar RLS.
-- -----------------------------------------------------------------------------

ALTER TABLE public.audit_log ENABLE ROW LEVEL SECURITY;
-- Sin policies: cerrado para todos excepto service_role. Correcto por diseño.

ALTER TABLE public.payments ENABLE ROW LEVEL SECURITY;
-- Ídem.


-- -----------------------------------------------------------------------------
-- BLOQUE 4: Eliminar policies peligrosas USING(true) en tablas sensibles
-- Si existían policies abiertas en tablas que NO son catálogo, dropearlas.
-- Listar aquí las policies a eliminar (nombres obtenidos en Fase 1/2 de la auditoría).
-- -----------------------------------------------------------------------------

-- Ejemplo: policy abierta que quedó de desarrollo en tabla sensible
DROP POLICY IF EXISTS "allow_all" ON public.audit_log;
DROP POLICY IF EXISTS "temp_open" ON public.payments;
DROP POLICY IF EXISTS "select_all_bookings" ON public.bookings;

-- Reemplazar los nombres de policy con los reales encontrados en la auditoría.


-- -----------------------------------------------------------------------------
-- BLOQUE 5: Revocar EXECUTE en funciones SECURITY DEFINER expuestas a anon
-- Riesgo: estas funciones corren con privilegios elevados aunque las llame anon.
-- Patrón: REVOKE EXECUTE ... FROM anon; (idempotente: no falla si ya estaba revocado)
-- -----------------------------------------------------------------------------

-- Ejemplo genérico — reemplazar con las funciones reales encontradas en Fase 1:
-- REVOKE EXECUTE ON FUNCTION public.get_user_data(uuid) FROM anon;
-- REVOKE EXECUTE ON FUNCTION public.admin_stats() FROM anon;

-- Si se necesita que authenticated pueda llamarla pero no anon:
-- GRANT EXECUTE ON FUNCTION public.get_user_data(uuid) TO authenticated;


-- -----------------------------------------------------------------------------
-- VERIFICACIÓN POST-MIGRACIÓN (correr manualmente o via execute_sql)
-- Confirma que el estado final es el esperado.
-- -----------------------------------------------------------------------------

-- Ver qué tablas tienen RLS on/off:
-- SELECT schemaname, tablename, rowsecurity
-- FROM pg_tables
-- WHERE schemaname = 'public'
-- ORDER BY tablename;

-- Ver policies activas:
-- SELECT schemaname, tablename, policyname, permissive, roles, cmd, qual
-- FROM pg_policies
-- WHERE schemaname = 'public'
-- ORDER BY tablename, policyname;

-- Ver grants de anon:
-- SELECT table_name, privilege_type
-- FROM information_schema.role_table_grants
-- WHERE grantee = 'anon' AND table_schema = 'public'
-- ORDER BY table_name;
