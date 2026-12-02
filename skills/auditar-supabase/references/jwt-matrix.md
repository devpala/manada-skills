# JWT Matrix — Validación con sesiones reales

Referencia para la Fase 5 de `/auditar-supabase`. Contiene el snippet para mintear tokens JWT y la matriz completa de casos de prueba.

---

## Snippet: Mintear tokens JWT

```bash
# Variables de entorno (setear antes de correr la matriz)
PROJECT_URL="<obtener de mcp__supabase__get_project_url>"
ANON_KEY="<obtener de mcp__supabase__get_publishable_keys>"

# Mintear token de CLIENTE de prueba
CLIENT_TOKEN=$(curl -s -X POST \
  "$PROJECT_URL/auth/v1/token?grant_type=password" \
  -H "apikey: $ANON_KEY" \
  -H "Content-Type: application/json" \
  -d '{"email":"<email_cliente_test>","password":"<pass_cliente_test>"}' \
  | python -c "import sys,json; d=json.load(sys.stdin); print(d.get('access_token','ERROR_AUTH'))")

echo "CLIENT_TOKEN: ${CLIENT_TOKEN:0:20}..."

# Mintear token de PROFESIONAL de prueba
PRO_TOKEN=$(curl -s -X POST \
  "$PROJECT_URL/auth/v1/token?grant_type=password" \
  -H "apikey: $ANON_KEY" \
  -H "Content-Type: application/json" \
  -d '{"email":"<email_pro_test>","password":"<pass_pro_test>"}' \
  | python -c "import sys,json; d=json.load(sys.stdin); print(d.get('access_token','ERROR_AUTH'))")

echo "PRO_TOKEN: ${PRO_TOKEN:0:20}..."
```

---

## Función helper: contar filas con un token dado

```bash
count_rows() {
  local tabla=$1
  local token=$2
  local label=$3
  local resultado=$(curl -s \
    -H "apikey: $ANON_KEY" \
    -H "Authorization: Bearer $token" \
    "$PROJECT_URL/rest/v1/$tabla?select=count" \
    | python -c "import sys,json; d=json.load(sys.stdin); print(d[0].get('count','?') if isinstance(d,list) and d else 'ERROR')")
  echo "[$label] $tabla → $resultado filas"
}

# Alias para anon (sin token de usuario)
count_anon() {
  local tabla=$1
  local resultado=$(curl -s \
    -H "apikey: $ANON_KEY" \
    -H "Authorization: Bearer $ANON_KEY" \
    "$PROJECT_URL/rest/v1/$tabla?select=count" \
    | python -c "import sys,json; d=json.load(sys.stdin); print(d[0].get('count','?') if isinstance(d,list) and d else 'ERROR')")
  echo "[anon] $tabla → $resultado filas"
}
```

---

## Matriz de casos de prueba

Adaptar los nombres de tabla a los reales de tu schema. Resultado esperado entre paréntesis.

### Tablas de catálogo (deben ser legibles por todos)

| Tabla | anon | cliente | profesional | Esperado |
|-------|------|---------|-------------|----------|
| categories | ? | ? | ? | todos ven N filas |
| service_types | ? | ? | ? | todos ven N filas |

```bash
# Correr:
count_anon "categories"
count_rows "categories" "$CLIENT_TOKEN" "cliente"
count_rows "categories" "$PRO_TOKEN" "profesional"
```

### Tablas por dueño (solo el dueño ve sus filas)

| Tabla | anon | cliente (propias) | cliente (ajenas) | profesional (propias) | Esperado |
|-------|------|-------------------|------------------|----------------------|----------|
| bookings | ? | ? | ? | ? | anon=0, otros=solo propias |
| notifications | ? | ? | ? | ? | anon=0, otros=solo propias |

```bash
# Para bookings — el cliente debe ver solo sus reservas:
count_anon "bookings"
count_rows "bookings" "$CLIENT_TOKEN" "cliente"
count_rows "bookings" "$PRO_TOKEN" "profesional"

# Verificar aislamiento entre usuarios (cliente no ve bookings del pro):
# Buscar una reserva del profesional y pedir el ID, luego consultar con token del cliente:
curl -s \
  -H "apikey: $ANON_KEY" \
  -H "Authorization: Bearer $CLIENT_TOKEN" \
  "$PROJECT_URL/rest/v1/bookings?professional_id=eq.<uuid_del_pro>&select=id,count" \
  | python -c "import sys,json; d=json.load(sys.stdin); print('AISLAMIENTO OK: 0 filas' if d==[] or d[0].get('count','1')=='0' else 'FALLA: cliente ve datos del pro')"
```

### Tablas sensibles (nadie excepto service_role debe leer)

| Tabla | anon | cliente | profesional | Esperado |
|-------|------|---------|-------------|----------|
| audit_log | ? | ? | ? | todos=0 filas |
| payments | ? | ? | ? | todos=0 filas |

```bash
count_anon "audit_log"
count_rows "audit_log" "$CLIENT_TOKEN" "cliente"
count_rows "audit_log" "$PRO_TOKEN" "profesional"

count_anon "payments"
count_rows "payments" "$CLIENT_TOKEN" "cliente"
count_rows "payments" "$PRO_TOKEN" "profesional"
```

---

## Checklist de validación post-migración

Marcar cada item al verificar:

- [ ] anon no puede leer ninguna tabla sensible (0 filas en todas)
- [ ] anon puede leer tablas de catálogo (N filas)
- [ ] cliente ve sus propias bookings (>= 0 filas propias)
- [ ] cliente NO ve bookings de otro usuario (0 filas ajenas)
- [ ] profesional ve sus propias bookings (>= 0 filas propias)
- [ ] profesional NO ve bookings de otro usuario (0 filas ajenas)
- [ ] audit_log inaccesible para anon, cliente y profesional (0 filas cada uno)
- [ ] categories legible para todos (mismas N filas)

---

## Test de realtime en vivo (solo con OK explícito del usuario)

```bash
# 1. Insertar fila de test via MCP (execute_sql):
# INSERT INTO public.notifications (user_id, message, type, created_at)
# VALUES ('<uuid_usuario_test>', 'TEST NOTIF - borrar', 'test', NOW())
# RETURNING id;

# Anotar el ID retornado: <id_fila_test>

# 2. Verificar que llegó al device (el usuario confirma manualmente)

# 3. LIMPIAR obligatoriamente:
# DELETE FROM public.notifications WHERE id = '<id_fila_test>';

# 4. Verificar 0 filas de test:
# SELECT COUNT(*) FROM public.notifications WHERE message LIKE 'TEST NOTIF%';
# Esperado: 0
```
