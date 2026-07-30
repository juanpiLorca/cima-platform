# Plan de escalamiento — Sitio web CIMA SpA

Documento vivo. Describe cómo crece el sitio desde una página estática hasta,
si el negocio lo pide, una plataforma con área privada para comités. Cada fase
es opcional y no bloquea a la siguiente: se avanza sólo cuando la anterior
rinde. Todo el camino se mantiene dentro de Cloudflare para no cambiar de
proveedor ni de flujo de despliegue.

> **Objetivo de la Fase 0 (hoy):** darse a conocer, mostrar el servicio,
> transmitir credibilidad y facilitar el contacto por WhatsApp y correo.
> Todo lo demás es crecimiento posterior.

---

## Principios que se mantienen en todas las fases

1. **Sin servidor que mantener mientras se pueda.** HTML estático + Cloudflare.
   Cero parches, cero base de datos que respaldar.
2. **Un solo proveedor (Cloudflare).** Pages → Functions → Workers/D1/R2. Se
   sube de nivel sin migrar.
3. **El contenido manda.** El diseño ya está resuelto; lo que mueve la aguja es
   contenido real (casos, reseñas, comunas, preguntas frecuentes).
4. **Medir antes de agregar.** No se construye una función nueva sin un número
   que la justifique (ver KPIs).
5. **Privacidad por defecto.** Analítica sin cookies, formularios con anti-spam.

---

## Fase 0 — Presencia (AHORA)

**Meta:** que una comunidad del litoral central encuentre a CIMA, entienda el
servicio, confíe y escriba por WhatsApp o correo.

Ya está construido en este repo:

- Sitio de una página (`index.html`): hero, plan de trabajo (8 áreas),
  enfoque/credibilidad, modelo de outsourcing, contacto.
- CTA principal a **WhatsApp** con mensaje pre-cargado + correo + teléfono.
- Franja de **zona de servicio** (Algarrobo → Santo Domingo) para SEO local.
- SEO local: `<title>`, meta description, `canonical`, Open Graph + imagen de
  vista previa (`og-cover.png`) para que el enlace se vea bien al compartirlo
  por WhatsApp, ficha JSON-LD `ProfessionalService` con `areaServed`.
- Favicon, `robots.txt`, `sitemap.xml`, `_headers` (seguridad + caché),
  `404.html`.

**Pendientes de puesta en marcha (fuera del código):**

| Tarea | Dónde | Costo aprox. |
|---|---|---|
| Registrar dominio `cimaadministraciones.cl` | NIC Chile | ~$10.000 CLP/año |
| Desplegar en Cloudflare Pages | dash.cloudflare.com | $0 |
| Conectar dominio + HTTPS | Cloudflare + NIC Chile | $0 |
| Correo `gerencia@cimaadministraciones.cl` | Zoho Mail / Google Workspace | $0–$3.000 CLP/mes |
| **Google Business Profile** (ficha en Maps/Búsqueda) | google.com/business | $0 |
| **WhatsApp Business** (perfil, catálogo, horario, respuestas rápidas) | app | $0 |

> El **Google Business Profile** es, junto al sitio, la palanca más grande para
> "darse a conocer" localmente: aparece en el mapa cuando alguien busca
> "administración de edificios Algarrobo". Es gratis y de alto impacto.

**Definición de "listo":** el sitio abre en el dominio con HTTPS, el botón de
WhatsApp abre el chat con el mensaje pre-cargado, y la ficha de Google está
verificada.

---

## Fase 1 — Ser encontrado (SEO local + prueba social)

Se activa cuando el sitio ya está en línea y se quiere aparecer más arriba en
Google y generar confianza.

- **Reseñas en Google Business.** Pedir a comités actuales 3–5 reseñas. Es el
  factor de credibilidad y de ranking local más potente y no cuesta nada.
- **Sección de testimonios / comunidades administradas** en el sitio (con
  permiso: "Condominio X, El Quisco — N unidades"). Refuerza credibilidad.
- **Preguntas frecuentes (FAQ)** — cómo se cambia de administrador, qué pasa
  con el fondo de reserva, plazos de rendición. Responde dudas reales y suma
  palabras clave. Se puede marcar con JSON-LD `FAQPage`.
- **Página por comuna** (opcional): `/algarrobo`, `/el-quisco`… con contenido
  propio. Sólo si hay contenido genuino, no relleno; si no, mantener la franja
  de zona de servicio.
- Enviar `sitemap.xml` a **Google Search Console** y vigilar impresiones/clics.

**Sigue siendo estático.** No requiere backend.

---

## Fase 2 — Captar (formulario + analítica)

Se activa cuando WhatsApp/correo se quedan cortos o se quiere medir de dónde
llegan los contactos.

- **Formulario de contacto** con Cloudflare Pages Functions:
  `/functions/contacto.js` que reenvía por **Resend** o **Web3Forms**.
  - Anti-spam con **Cloudflare Turnstile** (gratis).
  - No cambia el hosting: es la evolución natural dentro de Pages.
- **Analítica respetuosa de la privacidad**: **Cloudflare Web Analytics**
  (sin cookies, sin banner de consentimiento). Alternativa: Plausible.
- **Seguimiento de conversiones**: contar clics al botón de WhatsApp y envíos
  de formulario para saber qué funciona.

**Costo:** Resend y Turnstile tienen plan gratis suficiente para este volumen.

---

## Fase 3 — Aportar valor (multi-página + transparencia)

Se activa si el negocio crece y conviene mostrar más o dar autoservicio ligero.

- Pasar de una página a **varias**: Servicios, Nosotros, Comunidades, Contacto,
  Blog. Sigue siendo estático; si el mantenimiento crece, incorporar un
  **generador de sitios estáticos** (Astro o Eleventy) manteniendo despliegue
  en Pages. Ver ADR pendiente antes de elegir.
- **Blog / novedades**: notas sobre normativa (Ley 21.442), mantención, fondo
  de reserva. Alimenta SEO y credibilidad de forma sostenida.
- **Descargables**: modelo de acta, checklist de recepción, guía de cambio de
  administrador (captura correos a cambio del PDF, opcional).

---

## Fase 4 — Plataforma (área privada del comité) — sólo si el negocio lo exige

El nombre del repo (`cima-platform`) deja la puerta abierta. Sólo tiene sentido
con varias comunidades pidiendo autoservicio. Todo sigue en Cloudflare:

- **Autenticación** (Cloudflare Access o un proveedor tipo Clerk/Auth).
- **Datos**: **Cloudflare D1** (SQL) para estados de cuenta, **R2** para
  documentos (rendiciones, actas, comprobantes).
- **API**: **Cloudflare Workers**.
- Funciones típicas: publicación mensual de gasto común, estado de morosidad
  por unidad, repositorio de actas y comprobantes, avisos a la comunidad.

Esto es un producto, no un sitio: requiere su propio diseño, presupuesto y
decisión de negocio. No emprender antes de la Fase 2–3.

---

## Ruta de crecimiento en Cloudflare (sin cambiar de proveedor)

```
Fase 0–1   Pages (estático)
Fase 2     Pages + Pages Functions (formulario, Turnstile) + Web Analytics
Fase 3     Pages + SSG (Astro/Eleventy) o multi-página
Fase 4     Pages + Workers + D1 (SQL) + R2 (archivos) + Access (login)
```

## KPIs por fase

| Fase | Qué mirar | Herramienta |
|---|---|---|
| 0 | Sitio en línea, ficha de Google verificada | — |
| 1 | Impresiones/clics en Google, nº de reseñas, posición en "administración edificios Algarrobo" | Search Console, Business Profile |
| 2 | Contactos/mes por canal (WhatsApp vs. formulario), tasa de spam | Web Analytics, panel del formulario |
| 3 | Páginas más vistas, tiempo en sitio, descargas | Web Analytics |
| 4 | Comités activos en el portal, documentos publicados/mes | Panel propio |

## Costo acumulado estimado (CLP)

| Fase | Costo mensual aprox. |
|---|---|
| 0 | ~$3.000 (correo) + dominio anual |
| 1 | igual que Fase 0 |
| 2 | igual (Resend/Turnstile/Analytics en plan gratis) |
| 3 | igual, salvo tiempo de contenido |
| 4 | variable — recién aquí aparecen costos reales de plataforma |

---

## Riesgos y cómo se controlan

- **Datos inventados en un sitio de un negocio real.** Verificar todo lo
  marcado en `CONTENIDO.md` antes de publicar (dominio, correo, dirección).
- **Dependencia de Google Fonts (host externo).** Si se quiere blindar
  privacidad/carga, autoalojar las fuentes en `assets/fonts/` (la carpeta ya
  existe). Trade-off menor; hoy no es urgente.
- **Sobre-ingeniería.** El mayor riesgo es saltar a la Fase 4 sin demanda. La
  regla de "medir antes de agregar" existe justamente para eso.
