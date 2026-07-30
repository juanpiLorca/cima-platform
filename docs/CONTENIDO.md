# Inventario de contenido y datos — verificar antes de publicar

Este sitio es de un negocio real. Antes de subirlo, confirmar cada dato. Los
marcados con ⚠️ son **supuestos míos** que hay que validar.

## Datos de contacto (fuente: `docs/reference/cima-spa-web_6.html`)

| Dato | Valor usado | Aparece en | Estado |
|---|---|---|---|
| Teléfono / WhatsApp | +56 9 9826 8730 → `wa.me/56998268730` | header, hero, contacto | ✅ de la referencia |
| Correo | gerencia@cimaadministraciones.cl | hero, contacto, JSON-LD | ✅ de la referencia |
| Representante legal | Álvaro Lorca M. | contacto, JSON-LD | ✅ de la referencia |
| Domicilio comercial | Arturo Prat 812, San Bernardo | contacto, JSON-LD | ✅ de la referencia (decisión: se mantiene) |
| Horario de atención | Lun–Vie 9:00–18:00 | contacto, JSON-LD | ⚠️ supuesto — confirmar |
| Dominio del sitio | https://cimaadministraciones.cl | canonical, OG, sitemap, robots, JSON-LD | ⚠️ supuesto (derivado del correo) — confirmar y registrar en NIC Chile |

> Si el dominio final es otro (p. ej. con `www` o `.cl` distinto), reemplazar en:
> `index.html` (canonical, og:url, og:image, JSON-LD url/image),
> `sitemap.xml`, `robots.txt`, `_redirects`.

## Zona de servicio (decisión del usuario)

Base operativa **Algarrobo** + borde costero, **sin llegar a Valparaíso–Viña**.
Comunas nombradas en el sitio y en JSON-LD `areaServed`:

Algarrobo · El Quisco · El Tabo · Isla Negra · Punta de Tralca · Quintay ·
Cartagena · Las Cruces · Santo Domingo.

- Nota geográfica: "Punta de Tralca" e "Isla Negra" son localidades de El Quisco;
  se listan aparte por reconocimiento local. Ajustar si se prefiere sólo comunas.

## WhatsApp

Mensaje pre-cargado (URL-encoded en los enlaces `wa.me`):
> "Hola, quisiera una cotización para la administración de nuestra comunidad en el litoral central."

Editar el texto cambiando el parámetro `?text=` en los 3 enlaces de `index.html`.

## Textos de credibilidad (sección "Por qué CIMA")

Provienen de la referencia. Verificar que sigan siendo exactos:
- Representante legal fue **gerente de operaciones en una constructora** de la zona.
- Estructura acotada: **una secretaria y un coadministrador**.
- Miembro del **Colegio de Gestión y Administración Inmobiliaria (CGAI)** y de su
  comité de ética.

Si alguno cambió, editar los 3 párrafos de `#enfoque` en `index.html`.

## Activos gráficos

| Archivo | Origen | Nota |
|---|---|---|
| `assets/img/logo-cima.png` | Extraído del base64 de la referencia (1316×532) | Logo oficial, fondo blanco |
| `assets/img/og-cover.png` | Generado (1200×630) | Vista previa al compartir; regenerable |
| `favicon.svg` | Creado (isotipo edificios en latón) | Reemplazar si hay favicon oficial |

## Diseño (heredado de la referencia, no tocar sin motivo)

- Paleta: tinta `#1C2321`, papel `#F2EFE7`, panel `#E8E3D6`, latón `#8E6A3A`.
- Tipografías: Newsreader (títulos), Inter (texto), IBM Plex Mono (etiquetas).
