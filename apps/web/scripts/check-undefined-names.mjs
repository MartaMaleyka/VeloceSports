// Falla si TypeScript encuentra nombres no definidos en la web (TS2304 / TS2552).
// El proyecto web aún no pasa un typecheck completo, pero un identificador
// inexistente compila igual con Astro/esbuild y rompe la página en ejecución
// (p. ej. `openCreate` en TenantMatchesPage). Este chequeo cubre esa clase de error.
import { spawnSync } from 'node:child_process';

const result = spawnSync('tsc', ['--noEmit', '-p', '.'], { encoding: 'utf8', shell: process.platform === 'win32' });
if (result.error) {
  console.error('No se pudo ejecutar tsc:', result.error.message);
  process.exit(2);
}

const output = `${result.stdout ?? ''}${result.stderr ?? ''}`;
const undefinedNames = output.split('\n').filter((line) => /error TS(2304|2552):/.test(line));

if (undefinedNames.length > 0) {
  console.error(`Nombres no definidos (${undefinedNames.length}):\n${undefinedNames.join('\n')}`);
  process.exit(1);
}
console.log('OK: sin nombres no definidos (TS2304/TS2552).');
