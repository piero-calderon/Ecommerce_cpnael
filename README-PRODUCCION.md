# Despliegue en Producción — Integridad Democrática

Guía maestra para publicar la tienda completa en **hosting compartido cPanel
sin Node.js**.

| Componente | Tecnología | Dominio | Ubicación en el hosting |
|---|---|---|---|
| Frontend | Next.js 16 (export estático) | `https://integridaddemocratica.com.pe` | `public_html/` |
| Backend | Laravel 12 (API REST) | `https://api.integridaddemocratica.com.pe` | `laravel_api/` + docroot a `public/` |
| Base de datos | MySQL | — | cPanel → MySQL Databases |

> **Frontend:** archivos estáticos (HTML/CSS/JS). **No** requiere Node en el
> servidor. **Backend:** requiere PHP 8.2+ y MySQL (incluidos en cPanel).

---

## 0. Estado del paquete (verificado)

El frontend ya está compilado y verificado en `out/`:

- ✅ `.htaccess` incluido.
- ✅ API apuntando a `https://api.integridaddemocratica.com.pe/api`.
- ✅ Sin referencias activas a `localhost` / `127.0.0.1` (el fallback de
  desarrollo fue eliminado por el compilador).
- ✅ 100 % estático — sin dependencias de Node.js en producción.
- ✅ Empaquetado en `deploy.zip` (rutas con `/`, compatibles con cPanel).

---

## 1. Estructura final de carpetas en el hosting

```
/home/USUARIO_CPANEL/
│
├── public_html/                     ← FRONTEND (dominio principal)
│   ├── .htaccess                    ← HTTPS, URLs limpias, fallback productos
│   ├── index.html                   ← home
│   ├── 404.html
│   ├── favicon.ico
│   ├── integridadlogoh.webp
│   ├── _next/                       ← JS/CSS/fuentes con hash (cacheables)
│   ├── productos/
│   │   ├── index.html               ← catálogo
│   │   └── __fallback__/index.html  ← shell para productos nuevos
│   ├── carrito/index.html
│   ├── checkout/index.html
│   ├── confirmacion/index.html
│   └── mis-pedidos/index.html
│
└── laravel_api/                     ← BACKEND (FUERA del web root)
    ├── app/
    ├── bootstrap/
    ├── config/
    ├── database/
    ├── public/                      ← DOCUMENT ROOT del subdominio api.*
    │   ├── index.php
    │   └── .htaccess
    ├── routes/
    ├── storage/
    ├── vendor/
    ├── .env                         ← credenciales de producción
    └── artisan
```

> **Importante (seguridad):** el código Laravel va **fuera** de `public_html`.
> El subdominio `api.integridaddemocratica.com.pe` debe tener su *Document Root*
> apuntando a `laravel_api/public`, nunca a la raíz del proyecto.

---

## 2. Lista exacta de archivos a subir

### 2.1 Frontend → `public_html/`

Sube **todo el contenido de `out/`** (no la carpeta, su interior). Inventario
de primer nivel (carpetas se suben completas y recursivas):

| Tipo | Elemento |
|---|---|
| Archivo | `.htaccess` *(oculto — actívalo en el gestor de archivos)* |
| Archivo | `index.html`, `404.html`, `index.txt` |
| Archivo | `favicon.ico`, `integridadlogoh.webp`, `Logo-1.jpeg`, `Logo-2.png` |
| Archivo | `file.svg`, `globe.svg`, `next.svg`, `vercel.svg`, `window.svg` |
| Archivo | `__next._full.txt`, `__next._head.txt`, `__next._index.txt`, `__next._tree.txt`, `__next.__PAGE__.txt` |
| Carpeta | `_next/` *(completa)* |
| Carpeta | `_not-found/`, `404/` |
| Carpeta | `productos/` *(incluye `__fallback__/`)* |
| Carpeta | `carrito/`, `checkout/`, `confirmacion/`, `mis-pedidos/` |

> Forma recomendada: subir **`deploy.zip`** y usar **Extraer** (ver §6). Son
> 104 archivos / ~2.8 MB; el zip evita errores y conserva las rutas.

### 2.2 Backend → `laravel_api/`

Sube **todo el proyecto Laravel** salvo lo regenerable:

- ✅ Subir: `app/`, `bootstrap/`, `config/`, `database/`, `public/`, `resources/`,
  `routes/`, `storage/`, `vendor/`, `artisan`, `composer.json`, `composer.lock`.
- ❌ No subir: `node_modules/` (no aplica), `.git/`, tests locales.
- ⚠️ `.env` se crea/edita directamente en el servidor (§5), no se sube el local.
- ⚠️ `vendor/` súbelo si el hosting no tiene Composer; si lo tiene, ejecútalo allí.

---

## 3. Procedimiento paso a paso

### Paso 1 — Crear la base de datos MySQL

1. cPanel → **MySQL® Databases**.
2. *Create New Database*: nombre, ej. `usuario_integridad` → **Create**.
3. *Add New User*: usuario `usuario_iddbuser` + contraseña fuerte → **Create**.
4. *Add User To Database*: asigna el usuario a la base con **ALL PRIVILEGES**.
5. Anota los 3 datos (cPanel antepone el prefijo de tu cuenta):
   - Base: `usuario_integridad`
   - Usuario: `usuario_iddbuser`
   - Contraseña: `••••••••`

### Paso 2 — Subir e instalar Laravel

1. Sube el proyecto a `/home/USUARIO/laravel_api/` (vía *Administrador de
   archivos* o FTP). Si lo comprimiste, **Extraer**.
2. Crea el **subdominio** `api.integridaddemocratica.com.pe`:
   cPanel → **Domains / Subdomains** → en *Document Root* pon
   `/home/USUARIO/laravel_api/public`.
3. Si el hosting tiene Composer (cPanel → *Terminal* o vía SSH):
   ```bash
   cd ~/laravel_api
   composer install --no-dev --optimize-autoloader
   ```
   Si **no** tienes Composer, sube la carpeta `vendor/` ya generada localmente.
4. Selecciona **PHP 8.2+** en cPanel → *MultiPHP Manager* para el subdominio.

### Paso 3 — Configurar el `.env` de Laravel

En `~/laravel_api/.env` (créalo desde `.env.example` si no existe):

```env
APP_NAME="Integridad Democratica API"
APP_ENV=production
APP_DEBUG=false
APP_URL=https://api.integridaddemocratica.com.pe

# Base de datos (Paso 1)
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=usuario_integridad
DB_USERNAME=usuario_iddbuser
DB_PASSWORD=tu_password_seguro

# CORS / Frontend autorizado
SANCTUM_STATEFUL_DOMAINS=integridaddemocratica.com.pe
SESSION_DOMAIN=.integridaddemocratica.com.pe
FRONTEND_URL=https://integridaddemocratica.com.pe
```

Luego genera la clave y limpia cachés:

```bash
cd ~/laravel_api
php artisan key:generate
php artisan config:clear
php artisan config:cache
```

> **CORS (crítico):** en `config/cors.php`, `allowed_origins` debe incluir
> `https://integridaddemocratica.com.pe`. Si el catálogo carga vacío, casi
> siempre es esto.

### Paso 4 — Ejecutar migraciones

```bash
cd ~/laravel_api
php artisan migrate --force
# Opcional: datos de ejemplo / catálogo inicial
php artisan db:seed --force
```

> `--force` es obligatorio en `APP_ENV=production` para confirmar la ejecución.

Si no tienes Terminal/SSH, importa el `.sql` exportado de tu base local vía
**phpMyAdmin** (cPanel → phpMyAdmin → *Importar*).

### Paso 5 — Enlazar el storage (imágenes)

```bash
cd ~/laravel_api
php artisan storage:link
```

> Si usas **Cloudinary** (configurado en el frontend), este paso es opcional:
> las imágenes vienen como URLs completas desde Cloudinary.

### Paso 6 — Subir el frontend a `public_html/`

1. cPanel → **Administrador de archivos** → entra a `public_html/`.
2. (Si hay archivos previos, haz copia o vacíala.)
3. Sube **`deploy.zip`** → botón **Extraer**.
4. Borra `deploy.zip` del servidor tras extraer.
5. *Configuración* → activa **"Mostrar archivos ocultos (dotfiles)"** y confirma
   que **`.htaccess`** está en `public_html/`.

### Paso 7 — Verificar el funcionamiento final

Ver checklist completo en **`CHECKLIST-DESPLIEGUE.md`**. Resumen:

1. `https://api.integridaddemocratica.com.pe/api/products` → devuelve JSON.
2. `https://integridaddemocratica.com.pe` → carga el home.
3. El catálogo lista productos (datos reales de la API).
4. Abrir un producto muestra su detalle.
5. Carrito → checkout → confirmación funcionan de extremo a extremo.
6. Redirección automática a HTTPS activa.

---

## 4. Actualizaciones futuras

- **Frontend:** `npm run zip` en local → re-subir `deploy.zip` a `public_html/`.
- **Backend:** subir cambios + `php artisan migrate --force && php artisan config:cache`.
- **Productos nuevos:** funcionan automáticamente (fallback `.htaccess`); solo
  re-compila el frontend si quieres HTML pre-generado por producto (SEO).

---

## 5. Solución de problemas

| Síntoma | Causa probable | Solución |
|---|---|---|
| Catálogo vacío | CORS bloqueando el origen | `config/cors.php` → añadir el dominio frontend |
| 500 en la API | `.env` mal configurado / sin `APP_KEY` | `php artisan key:generate`, revisar credenciales DB |
| Producto nuevo da 404 | `.htaccess` ausente o `mod_rewrite` off | Confirmar `.htaccess` en `public_html/`; activar mod_rewrite |
| Imágenes rotas | `storage:link` o Cloudinary | Ejecutar `php artisan storage:link` o revisar Cloudinary |
| CSS/JS no carga | `_next/` incompleto | Re-extraer `deploy.zip` completo |
| Mixed content | API por HTTP | Forzar HTTPS (ya en `.htaccess` y `APP_URL`) |
