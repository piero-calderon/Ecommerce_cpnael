# ✅ Checklist de Despliegue — Integridad Democrática

Marca cada casilla en orden. Detalle completo en **`README-PRODUCCION.md`**.

---

## A. Preparación del paquete (local) — ya verificado

- [x] Frontend exportado en `out/` (104 archivos, ~2.8 MB)
- [x] `.htaccess` incluido en `out/`
- [x] API apuntando a `https://api.integridaddemocratica.com.pe/api`
- [x] Sin referencias activas a `localhost` / `127.0.0.1`
- [x] Sin dependencias de Node.js en producción (100 % estático)
- [x] Empaquetado en `deploy.zip` con rutas compatibles con cPanel

> Para regenerar: `npm run zip`

---

## B. Base de datos MySQL (cPanel)

- [ ] Crear base de datos (cPanel → MySQL Databases)
- [ ] Crear usuario MySQL con contraseña fuerte
- [ ] Asignar usuario a la base con **ALL PRIVILEGES**
- [ ] Anotar: nombre de base, usuario, contraseña (con prefijo de cuenta)

---

## C. Backend Laravel (subdominio `api.*`)

- [ ] Subir proyecto a `~/laravel_api/` (fuera de `public_html`)
- [ ] Crear subdominio `api.integridaddemocratica.com.pe`
- [ ] Document Root del subdominio → `~/laravel_api/public`
- [ ] Seleccionar PHP **8.2+** (MultiPHP Manager)
- [ ] `composer install --no-dev --optimize-autoloader` (o subir `vendor/`)
- [ ] Crear/editar `.env` (APP_URL, credenciales DB, CORS)
- [ ] `php artisan key:generate`
- [ ] `php artisan migrate --force`
- [ ] `php artisan db:seed --force` *(opcional, datos iniciales)*
- [ ] `php artisan storage:link` *(si no se usa Cloudinary)*
- [ ] `php artisan config:cache`
- [ ] `config/cors.php` incluye `https://integridaddemocratica.com.pe`

---

## D. Frontend (`public_html/`)

- [ ] Subir `deploy.zip` a `public_html/`
- [ ] **Extraer** el zip
- [ ] Borrar `deploy.zip` del servidor
- [ ] Activar "Mostrar archivos ocultos" y confirmar `.htaccess` presente
- [ ] Verificar que existe `public_html/_next/` completo

---

## E. Verificación final (en el navegador)

- [ ] `https://api.integridaddemocratica.com.pe/api/products` → devuelve **JSON**
- [ ] `https://integridaddemocratica.com.pe` → carga el **home**
- [ ] El **catálogo** lista productos reales
- [ ] Un **producto** abre su página de detalle
- [ ] **Buscador** y **filtros por categoría** funcionan
- [ ] **Agregar al carrito** → badge se actualiza
- [ ] **Checkout** → **confirmación** completan un pedido
- [ ] Página de **mis pedidos** carga
- [ ] Acceso por **HTTP redirige a HTTPS**
- [ ] Producto creado en el admin **después** del build se abre (fallback)
- [ ] Consola del navegador **sin errores** de CORS ni *mixed content*

---

## F. Post-despliegue

- [ ] Verificar que `.env` tiene `APP_DEBUG=false`
- [ ] Backup inicial de la base de datos
- [ ] Probar en móvil (responsive)

---

### Errores frecuentes (referencia rápida)

| Síntoma | Revisar |
|---|---|
| Catálogo vacío | CORS en `config/cors.php` |
| 500 en la API | `APP_KEY` y credenciales DB en `.env` |
| Producto nuevo → 404 | `.htaccess` presente + `mod_rewrite` activo |
| Imágenes rotas | `storage:link` o config Cloudinary |
| Mixed content | API debe responder por HTTPS |
