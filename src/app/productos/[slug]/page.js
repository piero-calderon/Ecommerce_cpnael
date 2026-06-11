import ProductoDetalle from './ProductoDetalle';

/**
 * Página de detalle de producto — /productos/[slug]
 *
 * Este archivo es un Server Component MÍNIMO cuyo único trabajo es
 * exportar generateStaticParams() para que `output: 'export'` sepa
 * qué páginas HTML pre-generar en build. NO obtiene datos del servidor:
 * el render real (y el fetch a Laravel) ocurre 100% en el cliente,
 * dentro de <ProductoDetalle />, por lo que NO requiere Node en producción.
 */

// URL base de la API de Laravel (la misma que usa el cliente).
const API_URL = process.env.NEXT_PUBLIC_API_URL || 'http://127.0.0.1:8000/api';

/**
 * generateStaticParams se ejecuta UNA sola vez, durante `next build`.
 * Consulta la lista de productos a la API de Laravel y devuelve un slug
 * por cada uno, generando un HTML estático por producto.
 *
 * Siempre se incluye un slug centinela "__fallback__". Esto garantiza que
 * SIEMPRE exista el archivo productos/__fallback__/index.html, al que .htaccess
 * redirige (internamente) cualquier producto que no tenga HTML pre-generado
 * (ej. productos creados después del build). Ese shell resuelve el slug real
 * desde la URL del navegador y carga los datos client-side.
 *
 * Si la API no está disponible durante el build, devuelve sólo el centinela
 * y el build NO falla: todas las páginas de producto se resolverán client-side.
 */
export async function generateStaticParams() {
    const fallback = { slug: '__fallback__' };

    try {
        const res = await fetch(`${API_URL}/products?per_page=1000`, {
            headers: { Accept: 'application/json' },
        });
        if (!res.ok) throw new Error(`API respondió ${res.status}`);

        const json = await res.json();
        // La API de Laravel pagina: los productos vienen en `data`.
        const products = Array.isArray(json) ? json : (json.data || []);

        const params = products
            .filter(p => p?.slug)
            .map(p => ({ slug: String(p.slug) }));

        return [...params, fallback];
    } catch (err) {
        console.warn(
            `[generateStaticParams] No se pudieron obtener los slugs de productos: ${err.message}. ` +
            `Las páginas de producto se resolverán client-side vía fallback.`
        );
        return [fallback];
    }
}

export default function ProductoDetallePage() {
    return <ProductoDetalle />;
}
