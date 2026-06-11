# Despliegue en cPanel — Tienda Integridad Democrática

Guía para publicar el frontend **Next.js 16** como **sitio estático** en un
hosting compartido cPanel **sin soporte para Node.js**.

- **Frontend (este repo):** `https://integridaddemocratica.com.pe`
- **API Laravel:** `https://api.integridaddemocratica.com.pe`

> El sitio se compila a HTML/CSS/JS plano. En producción **no corre Node**:
> el navegador pide los datos directamente a la API de Laravel.

---

## 1. Requisitos (solo en tu PC, no en el hosting)

- Node.js 18+ y npm instalados localmente.
- Acceso a cPanel → *Administrador de archivos*.

---

## 2. Configuración de la API

La URL de la API se inyecta en el build desde **`.env.production`**:

```env
NEXT_PUBLIC_API_URL=https://api.integridaddemocratica.com.pe/api
NEXT_PUBLIC_CLOUDINARY_CLOUD_NAME=dnzq3zzau
```

> Si cambias el dominio de la API, edita este archivo **antes** de compilar.
> Las variables `NEXT_PUBLIC_*` se incrustan en el bundle durante el build.

---

## 3. Compilar (generar la carpeta exportable)

Desde la carpeta del proyecto:

```bash
npm install      # solo la primera vez
npm run build    # genera la carpeta  out/
```

El resultado queda en **`out/`** (HTML estático listo para subir).

> 💡 **Recomendado:** ejecuta el build desde un equipo/red que **sí alcance**
> `api.integridaddemocratica.com.pe`. Así `generateStaticParams()` pre-genera
> un HTML por producto (mejor SEO). Si la API no responde durante el build,
> el sitio igual funciona: los productos se resuelven en el navegador.

---

## 4. Empaquetar para subir (`.zip` automático)

En lugar de comprimir a mano, usa el script incluido. **Compila y genera
`deploy.zip`** con el contenido de `out/` (incluido el `.htaccess`) y con
separadores `/` compatibles con el extractor de cPanel:

```bash
npm run zip         # compila (build) + genera deploy.zip
npm run zip:fast    # solo empaqueta out/ existente, sin recompilar
```

> ⚠️ No uses "Comprimir → zip" del Explorador de Windows ni `Compress-Archive`
> directamente: escriben las rutas con `\` y cPanel (Linux) las extrae mal
> (crea archivos como `carrito\index.html` en vez de carpetas). El script
> `zip-deploy.ps1` ya resuelve esto.

---

## 5. Subir a cPanel

1. cPanel → **Administrador de archivos** → entra a **`public_html/`**.
2. Sube **`deploy.zip`** y usa **Extraer**.
3. Borra el `deploy.zip` del servidor tras extraer (opcional).
4. Verifica que **`.htaccess` quedó dentro de `public_html/`**.
   Si no lo ves: *Configuración* → activa **"Mostrar archivos ocultos (dotfiles)"**.

> Si prefieres no usar el script, también puedes entrar a `out/`, seleccionar
> **todo su contenido** (no la carpeta) y subirlo — pero el `.zip` del script
> es más rápido y evita el problema de los separadores.

Estructura final esperada en `public_html/`:

```
public_html/
├── .htaccess
├── index.html
├── 404.html
├── _next/
├── productos/
│   ├── index.html              ← catálogo
│   ├── __fallback__/           ← shell para productos nuevos
│   └── <slug>/index.html       ← una carpeta por producto (si API estaba activa)
├── carrito/
├── checkout/
├── confirmacion/
└── mis-pedidos/
```

No se necesita `npm start`, PM2, ni "Setup Node.js App". Es 100% estático.

---

## 6. Verificación post-despliegue

- [ ] `https://integridaddemocratica.com.pe` carga el home.
- [ ] El catálogo lista productos (datos vienen de la API).
- [ ] Abrir un producto desde el catálogo muestra su detalle.
- [ ] Carrito, checkout y confirmación funcionan.
- [ ] Redirección a HTTPS activa.

Si el catálogo aparece vacío, casi siempre es **CORS**: la API Laravel debe
permitir el origen `https://integridaddemocratica.com.pe`
(`config/cors.php` → `allowed_origins`).

---

## 7. Actualizar el sitio más adelante

Cada vez que cambies código del frontend:

```bash
npm run zip
```

…y vuelve a subir `deploy.zip` a `public_html/` (paso 5).

### ¿Y si agrego productos nuevos en el admin?

**Funcionan automáticamente, sin reconstruir.** El `.htaccess` redirige
internamente cualquier `/productos/<slug-nuevo>/` al shell `__fallback__`,
que detecta el slug desde la URL y pide los datos a la API en vivo.

Solo necesitas re-compilar y re-subir si quieres que esos productos nuevos
tengan su propio HTML pre-generado para que Google los indexe individualmente.

---

## 8. Notas técnicas

| Tema | Detalle |
|---|---|
| Modo de export | `output: 'export'` en `next.config.mjs` |
| Imágenes | `images.unoptimized: true` (sin optimizador Node; `<img>` directo) |
| Rutas | `trailingSlash: true` → cada ruta es una carpeta con `index.html` |
| Datos | 100% client-side vía `axios` (`src/app/lib/api.js`) |
| Ruta dinámica | `productos/[slug]` con `generateStaticParams()` + fallback `.htaccess` |
| Servidor en prod | Ninguno — solo Apache sirviendo archivos estáticos |
