/** @type {import('next').NextConfig} */
const nextConfig = {
    // ── Exportación 100% estática (HTML/CSS/JS) ──
    // Genera la carpeta `out/` con archivos planos, sin necesidad
    // de un servidor Node.js en producción. Ideal para cPanel compartido.
    output: 'export',

    // En cPanel sin Node no existe el optimizador de imágenes de Next.
    // `unoptimized: true` hace que <Image> se sirva como un <img> normal,
    // apuntando directamente a la imagen original (API Laravel / Cloudinary).
    images: {
        unoptimized: true,
        // Se conservan los patrones por compatibilidad si en el futuro
        // se vuelve a desplegar en un entorno con optimización (Vercel).
        remotePatterns: [
            {
                protocol: 'https',
                hostname: '**.up.railway.app',
            },
            {
                protocol: 'https',
                hostname: 'api.integridaddemocratica.com.pe',
            },
            {
                protocol: 'http',
                hostname: '127.0.0.1',
                port: '8000',
            },
        ],
    },

    // Genera carpetas con index.html (ej: /productos/ -> productos/index.html
    // y /productos/<slug>/ -> productos/<slug>/index.html).
    // Apache las sirve directamente sin reglas de reescritura especiales.
    trailingSlash: true,
};

export default nextConfig;
