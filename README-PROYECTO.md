# Integridad Democrática — Tienda Oficial

Plataforma de e-commerce de merchandising, diseñada para desplegarse en
**hosting compartido cPanel sin Node.js**. El proyecto se divide en dos
repositorios independientes: un **frontend** estático y un **backend** API.

```
┌─────────────────────────────┐         ┌─────────────────────────────┐
│  FRONTEND (Next.js 16)      │  HTTPS  │  BACKEND (Laravel 12 API)   │
│  Export estático → HTML     │ ──────► │  REST + Panel admin Filament│
│  integridaddemocratica.com  │  fetch  │  api.integridaddemocratica  │
└─────────────────────────────┘         └──────────────┬──────────────┘
            │                                           │
       public_html/                              MySQL  +  Cloudinary
```

---

## 📦 Repositorios

| Componente | Repositorio | Tecnología | Dominio |
|---|---|---|---|
| **Frontend** | [Ecommerce_cpnael](https://github.com/piero-calderon/Ecommerce_cpnael) | Next.js 16 (App Router, export estático) | https://integridaddemocratica.com.pe |
| **Backend** | [Ecommerce_api_cpnael](https://github.com/piero-calderon/Ecommerce_api_cpnael) | Laravel 12 + Filament + Sanctum | https://api.integridaddemocratica.com.pe |

```bash
# Clonar ambos
git clone https://github.com/piero-calderon/Ecommerce_cpnael.git frontend
git clone https://github.com/piero-calderon/Ecommerce_api_cpnael.git backend
```

---

## 🏗️ Arquitectura

- **Frontend** — Next.js 16 con `output: 'export'`. Genera HTML/CSS/JS plano
  (carpeta `out/`) que se sube a `public_html/`. No necesita Node en el
  servidor: los datos se piden **en el navegador** a la API de Laravel vía
  `axios`. Las rutas dinámicas (`/productos/[slug]`) se pre-generan en build y
  cuentan con un *fallback* por `.htaccess` para productos creados después.

- **Backend** — Laravel 12 expone una API REST (`/api/*`) protegida con
  **Sanctum** (tokens Bearer) y un panel de administración **Filament** en
  `/admin`. Persiste en **MySQL**; las imágenes de producto se almacenan en
  **Cloudinary**. No usa colas ni cron (todo es síncrono).

### Stack

| Capa | Tecnologías |
|---|---|
| Frontend | Next.js 16, React 19, Zustand, Axios |
| Backend | Laravel 12, Filament 5, Sanctum 4, maatwebsite/excel |
| Datos | MySQL, Cloudinary (imágenes) |
| Hosting | cPanel compartido (Apache + PHP 8.2), sin Node.js en producción |

---

## 🚀 Despliegue

Cada repositorio incluye su documentación detallada de despliegue:

### Frontend → `public_html/`
- **`README-PRODUCCION.md`** — guía maestra de producción
- **`README-DESPLIEGUE.md`** — build y empaquetado
- **`CHECKLIST-DESPLIEGUE.md`** — checklist accionable

```bash
npm install
npm run zip          # build + deploy.zip (subir a public_html/ y extraer)
```

### Backend → `api.integridaddemocratica.com.pe`
- **`DESPLIEGUE-LARAVEL-CPANEL.md`** — estructura, comandos artisan, errores cPanel
- **`.env.production`** — plantilla de variables de entorno

```bash
composer install --no-dev --optimize-autoloader
php artisan key:generate
php artisan migrate --force
php artisan db:seed --class=Database\\Seeders\\AdminUserSeeder --force
php artisan storage:link
php artisan filament:assets
php artisan config:cache && php artisan route:cache && php artisan view:cache
```

### Orden recomendado
1. **Backend primero:** crear BD MySQL → subir Laravel → `.env` → migraciones → verificar `api/products`.
2. **Frontend después:** `npm run zip` → subir a `public_html/` → verificar el catálogo.

> El frontend depende de que la API responda en
> `https://api.integridaddemocratica.com.pe/api`. Despliega el backend primero.

---

## ⚙️ Configuración clave compartida

| Variable | Valor |
|---|---|
| API base URL (frontend) | `https://api.integridaddemocratica.com.pe/api` |
| CORS permitido (backend) | `https://integridaddemocratica.com.pe` |
| Cloudinary cloud name | `dnzq3zzau` (idéntico en ambos lados) |

---

## ✅ Verificación de extremo a extremo

1. `https://api.integridaddemocratica.com.pe/api/products` → devuelve JSON
2. `https://integridaddemocratica.com.pe` → carga el home y el catálogo
3. Abrir un producto → detalle correcto
4. Agregar al carrito → checkout → confirmación
5. Crear pedido → llega el correo de confirmación
6. Panel `/admin` → gestión de productos/pedidos; subir imagen → Cloudinary

---

## 📄 Licencia

Proyecto privado — Integridad Democrática © 2026.
