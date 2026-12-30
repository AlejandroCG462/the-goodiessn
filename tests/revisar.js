// Busca llaves secretas en lo que se publica y dependencias externas.
const fs = require('fs'), path = require('path');
const pub = path.join(__dirname, '..', 'public');
let fallas = 0;
const falla = m => { console.log('✗ ' + m); fallas++; };
for (const f of fs.readdirSync(pub).filter(f => /\.(js|html|css)$/.test(f))) {
  const s = fs.readFileSync(path.join(pub, f), 'utf8');
  if (/sb_secret_[A-Za-z0-9_-]{8,}/.test(s)) falla(f + ': llave secreta');
  for (const jwt of s.match(/eyJ[\w-]+\.[\w-]+\.[\w-]+/g) || [])
    if (Buffer.from(jwt.split('.')[1], 'base64url').toString().includes('service_role')) falla(f + ': llave service_role');
  if (/\b(eval\(|new Function|innerHTML|document\.write)/.test(s)) falla(f + ': función peligrosa (XSS)');
  if (/<script[^>]+src=["']https?:/.test(s)) falla(f + ': script externo');
}
const pkg = require('../package.json');
const deps = Object.keys({ ...pkg.dependencies, ...pkg.devDependencies });
console.log('Dependencias npm: ' + (deps.length || 'ninguna'));
console.log(fallas ? fallas + ' problema(s)' : '✓ Sin llaves secretas, sin XSS obvio, sin scripts externos');
process.exit(fallas ? 1 : 0);
