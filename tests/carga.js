// Prueba de carga sin dependencias. Uso:
//   node --env-file=.env tests/carga.js [usuarios=250] [segundos=30]
// Úsala SOLO contra tu propio sitio. Solo lee (no crea pedidos).
const usuarios = +process.argv[2] || 250, segundos = +process.argv[3] || 30;
const { SITE_URL, SUPABASE_URL, SUPABASE_ANON_KEY: key } = process.env;
if (!SITE_URL) { console.log('Falta SITE_URL en .env'); process.exit(1); }
const urls = ['', 'styles.css', 'app.js', 'menu.js', 'img/logo.webp', 'img/frappe.webp'].map(p => [new URL(p, SITE_URL).href]);
if (SUPABASE_URL) urls.push([SUPABASE_URL + '/rest/v1/platillos?select=categoria,nombre,precio', { headers: { apikey: key } }]);
const tiempos = []; let errores = 0;
const fin = Date.now() + segundos * 1000;
async function usuario() {
  while (Date.now() < fin) {
    for (const [u, o] of urls) {
      const t = performance.now();
      try { const r = await fetch(u, { ...o, signal: AbortSignal.timeout(10000) }); await r.arrayBuffer(); if (!r.ok) errores++; }
      catch { errores++; }
      tiempos.push(performance.now() - t);
    }
    await new Promise(r => setTimeout(r, 500 + Math.random() * 1500));
  }
}
Promise.all(Array.from({ length: usuarios }, usuario)).then(() => {
  tiempos.sort((a, b) => a - b);
  const p = q => Math.round(tiempos[Math.floor(q * (tiempos.length - 1))]);
  console.log({ usuarios, peticiones: tiempos.length, errores, p50_ms: p(.5), p95_ms: p(.95), p99_ms: p(.99) });
  process.exit(errores / tiempos.length > 0.01 || p(.95) > 2000 ? 1 : 0);
});
