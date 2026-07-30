# CIMA SpA — Sitio web

Sitio de marketing de **CIMA SpA**, administración de edificios y condominios
con base en **Algarrobo** y servicio en el **borde costero / litoral central**
(hasta Santo Domingo, sin llegar a Valparaíso–Viña).

Sitio estático de una sola página. Sin build, sin dependencias ni backend,
salvo las tipografías de Google Fonts. La página que se publica es
`index.html`.

## Estructura del proyecto

```
cima-platform/
├── index.html              ← página publicada (editar aquí)
├── 404.html                ← página de error
├── favicon.svg             ← ícono del sitio
├── site.webmanifest        ← metadatos PWA básicos
├── robots.txt              ← indexación
├── sitemap.xml             ← mapa para buscadores
├── _headers                ← cabeceras HTTP (Cloudflare Pages)
├── _redirects              ← redirecciones (Cloudflare Pages)
├── assets/
│   ├── img/
│   │   ├── logo-cima.png    ← logo oficial (extraído de la referencia)
│   │   └── og-cover.png     ← imagen de vista previa al compartir
│   ├── css/                 ← (vacío; el CSS va embebido en index.html por ahora)
│   └── fonts/               ← (vacío; para autoalojar fuentes en el futuro)
├── docs/
│   ├── PLAN-ESCALAMIENTO.md ← cómo crece el sitio, por fases
│   ├── CONTENIDO.md         ← inventario de datos a verificar antes de publicar
│   └── reference/
│       └── cima-spa-web_6.html  ← diseño de referencia (origen del actual)
└── .studio/                ← archivos de trabajo generados (uso interno)
    ├── backups/index.old.html   ← versión anterior de index.html
    └── reference/               ← copia de la referencia
```

## Antes de publicar

Revisar `docs/CONTENIDO.md`. Confirma los datos reales y marca los supuestos
(⚠️): principalmente el **dominio** (`cimaadministraciones.cl`) y el **horario
de atención**. Los datos de contacto vienen de la referencia y ya están puestos.

Datos que se editan directamente en `index.html`:

| Qué | Valor actual |
|---|---|
| WhatsApp / teléfono | `56998268730` (`wa.me`) / `+56 9 9826 8730` |
| Correo | `gerencia@cimaadministraciones.cl` |
| Dominio | `https://cimaadministraciones.cl` |
| Domicilio comercial | Arturo Prat 812, San Bernardo |
| Representante legal | Álvaro Lorca M. |

Si cambia el dominio, reemplazarlo también en `sitemap.xml` y `robots.txt`.

> **Dominio único (www → apex):** no se configura en `_redirects` (el pipeline
> de Cloudflare sólo acepta URLs relativas ahí). Se hace con una **Redirect
> Rule** en el panel: Cloudflare → dominio → **Rules → Redirect Rules → Create**
> → si `Hostname = www.cimaadministraciones.cl` entonces redirigir 301 a
> `https://cimaadministraciones.cl/${...path}`.

## Desplegar en Cloudflare Pages

Sin git, la vía más corta:

1. Crear cuenta en dash.cloudflare.com
2. **Workers & Pages → Create → Pages → Upload assets**
3. Arrastrar la carpeta `cima-platform` (la que contiene `index.html`)
4. **Custom domains → Set up a custom domain** → escribir el dominio

Cloudflare entrega los nameservers a configurar en NIC Chile
(nic.cl → Mis dominios → Cambiar servidores de nombre). La propagación tarda
entre 15 minutos y algunas horas. El certificado HTTPS se emite y renueva solo.

Con git es mejor a la larga: repo en GitHub → **Pages → Connect to Git**,
build command vacío, output directory `/`. Cada `git push` publica.

> Los archivos `_headers`, `_redirects`, `robots.txt`, `sitemap.xml`,
> `favicon.svg` y `404.html` deben quedar en la **raíz** del sitio publicado
> (junto a `index.html`) para que Cloudflare los reconozca.

## Costo

| Ítem | Costo |
|---|---|
| Cloudflare Pages | $0 |
| HTTPS | $0 |
| Dominio `.cl` | ~$10.000 CLP/año (NIC Chile) |
| Correo `@…cl` | $0–$3.000 CLP/mes (Zoho Mail o Google Workspace) |

## Cómo crece el sitio

Ver **`docs/PLAN-ESCALAMIENTO.md`**: desde la página estática de hoy (darse a
conocer, servicio, credibilidad, contacto) hasta —si el negocio lo pide— un
formulario con anti-spam, blog y un área privada para comités, todo dentro de
Cloudflare.

## Mantención

Casi nula. No hay servidor ni base de datos. Revisar una vez al año que el
dominio esté pagado en NIC Chile y mantener actualizada la ficha de Google
Business.
