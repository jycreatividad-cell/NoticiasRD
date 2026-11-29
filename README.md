# Estudio Noticias RD

App web para crear clips de noticias con la plantilla y el logo de **Noticias RD**, lista para descargar y subir a Facebook.

## Qué hace
- Plantillas **Noticiero** y **Última hora** (etiqueta, titular, resumen, lugar, crédito, cintillo animado, "EN VIVO" con la hora de RD).
- Formatos **Reel 9:16**, **Cuadrado 1:1** y **Horizontal 16:9**, en 720p o 1080p.
- Usa tu **video** (con su audio) o **varias fotos** en secuencia; sin archivo, usa un fondo animado del estudio.
- **Intro** con el logo y **cierre** "Síguenos en Facebook".
- **Música** de fondo opcional con volumen.
- Exporta **MP4** (Chrome/Edge recientes y Safari) o WebM, descarga la **portada** en PNG, y genera el **texto para la publicación**.
- En el teléfono, el botón **Compartir** abre el menú del sistema para mandarlo directo a la app de Facebook.

Todo corre en el navegador: los videos no se suben a ningún servidor.

## Usarla
Abre `index.html` desde cualquier hosting estático (GitHub Pages, Vercel, Netlify o una carpeta de `noticias-rd.com`, por ejemplo `noticias-rd.com/estudio`). Archivos necesarios: `index.html` y `assets/logo.webp`.

Prueba local:
```
python3 -m http.server 8000
# abre http://localhost:8000
```

## Próxima fase: publicar directo en la página de Facebook
Para que un botón publique el video en la página sin pasar por la app de Facebook hace falta un pequeño servidor:
1. Crear una app en developers.facebook.com y conectar la página Noticias RD.
2. Pedir los permisos `pages_manage_posts` y `pages_read_engagement` (requiere revisión de Meta).
3. Un servidor (por ejemplo una función en Vercel) guarda el token de la página y sube el video con la Graph API (`POST /{page-id}/videos` o el flujo de Reels `/{page-id}/video_reels`).
4. La app envía el clip a ese servidor y recibe el enlace de la publicación.
