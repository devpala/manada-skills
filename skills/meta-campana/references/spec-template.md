# Plantilla — Spec de campaña (YAML)

Bloque ```yaml``` parseable (por un MCP de Meta Ads o por tu propio script). Completá solo lo que aplique; dejá los IDs reales como placeholder (`<...>`) — **nunca** pegues tokens/IDs sensibles en docs o notas.

Ejemplo: un marketplace de servicios a domicilio captando proveedores (lado oferta) en una ciudad.

```yaml
campaign:
  slug: proveedores-ciudad-x                # kebab-case, sin acentos
  estado: borrador                          # borrador | lista | pausada | live
  lado: oferta                              # oferta | demanda
  objetivo_meta: leads                      # leads | engagement | app_promotion | sales | traffic
  conversion_location: click_to_whatsapp    # click_to_whatsapp | messenger | app_install | website
  metrica_nucleo: costo_por_conversacion    # la que define éxito
  geo:
    ciudad: <Ciudad>
    radio_km: 15                            # cobertura realista del proveedor
  ad_account_id: <AD_ACCOUNT_ID>            # placeholder; el real va en .env
  presupuesto:
    moneda: <MONEDA>                        # la moneda de la cuenta publicitaria
    diario: 0                               # piso = (costo_conversion_estimado * 50) / 7
    estructura: ABO                         # ABO (testeo) | CBO (escalar)
    nota_learning: "objetivo ~50 conversiones/semana para salir de learning"
  ad_sets:
    - nombre: META_Leads_Proveedores-CiudadX_Sumate_2026Q2  # [Plataforma]_[Obj]_[Audiencia]_[Oferta]_[Fecha]
      targeting:
        tipo: detailed                      # detailed (cuenta nueva/local) | advantage_plus_audience
        edad: "20-55"
        intereses: [<interés del rubro 1>, <interés del rubro 2>, emprendedores]
        exclusiones: [proveedores ya dados de alta, conversores 14d]
      ads:                                  # 3-5, variando el ÁNGULO (ver /meta-creativos)
        - angulo: outcome                   # pain | outcome | social_proof | curiosity | comparison | urgency | identity
          formato: reel_9x16
          brief: "conseguí más clientes sin pagar local; mostrar el trabajo terminado; UGC"
        - angulo: identity
          formato: reel_9x16
          brief: "para profesionales independientes que quieren llenar su agenda"
  whatsapp:
    qualification_qa:                       # 3-5 preguntas para filtrar leads
      - "¿Qué servicio ofrecés y hace cuánto?"
      - "¿En qué zona trabajás?"
      - "¿Tenés disponibilidad esta semana para una llamada de alta?"
    nota_72h: "ventana gratis de 72hs desde que escriben: calificar y cerrar alta ahí"
  tracking:
    pixel: true
    capi: true                              # server-side desde tu backend
    eventos: [conversacion_iniciada, lead_calificado, alta_proveedor]
  checklist_prelaunch:
    - tracking testeado con conversión real
    - WhatsApp Business + guion de calificación listos
    - 3-5 creativos aprobados (9:16)
    - budget y fechas correctos
    - geo verificada (radio realista)
  notas:
    - "dejar correr 7 días sin tocar antes de evaluar"
    - "escalar ganadores +20% cada 48-72hs"
```

## Convenciones

- **Naming de ad sets**: `[Plataforma]_[Objetivo]_[Audiencia]_[Oferta]_[Fecha]` (ej. `META_Leads_Proveedores_Sumate_2026Q2`).
- **Un objetivo por campaña**. Si querés captar oferta y demanda, son dos campañas (en un marketplace, idealmente dos fases: oferta primero).
- El bloque va dentro del doc de campaña correspondiente (sección "Spec ejecutable"), no en un archivo suelto.
