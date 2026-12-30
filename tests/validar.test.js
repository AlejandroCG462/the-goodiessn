const test = require('node:test'), assert = require('node:assert');
const { validar } = require('../public/validar.js');
const ok = { nombre: 'Ana', telefono: '+52 712 142 5747', tipo: 'otro', fecha: '2027-01-10', mensaje: 'Quiero un kit' };
const errores = c => validar({ ...ok, ...c }, '2027-01-01').errores.length;
test('acepta datos buenos y normaliza teléfono', () => { assert.equal(errores({}), 0); assert.equal(validar(ok, '2027-01-01').datos.telefono, '7121425747'); });
test('rechaza entradas malas', () => {
  for (const malo of [{ nombre: ' ' }, { nombre: 'x'.repeat(61) }, { telefono: "1' OR '1'='1" }, { tipo: 'hack' }, { fecha: '2026-01-01' }, { fecha: '2028-01-01' }, { mensaje: 'a' }, { mensaje: 'x'.repeat(501) }])
    assert.ok(errores(malo) > 0, JSON.stringify(malo));
});
test('rosca: mínimo un día antes y hasta el 9 de enero', () => {
  const r = fecha => validar({ ...ok, tipo: 'rosca_reyes', fecha }, '2027-01-01').errores.length;
  assert.equal(r('2027-01-02'), 0); assert.ok(r('2027-01-01')); assert.ok(r('2027-01-10'));
});
