import { check, sleep } from 'k6';
import exec from 'k6/execution';
import http from 'k6/http';
import { Counter, Trend } from 'k6/metrics';

const base = __ENV.NUMIFICA_K6_URL || 'http://127.0.0.1:8016';
const password = __ENV.NUMIFICA_K6_PASSWORD;
const smoke = __ENV.NUMIFICA_K6_SMOKE === '1';
if (!/^http:\/\/(127\.0\.0\.1|localhost):\d+$/.test(base) || !password) {
  throw new Error('Configura una URL HTTP local y NUMIFICA_K6_PASSWORD.');
}

const rampUpSeconds = 60;
const plateauSeconds = 300;
const rampDownSeconds = 30;
const plateauVus = new Trend('numifica_vus_estables');
const plateauSamples = new Counter('numifica_muestras_vus_estables');
const duration = new Trend('numifica_duracion_estable', true);
const summaries = ['avg', 'med', 'min', 'max', 'p(90)', 'p(95)', 'p(99)', 'count'];

export const options = {
  noCookiesReset: true,
  maxRedirects: 0,
  summaryTrendStats: summaries,
  scenarios: {
    estudiantes: smoke
      ? { executor: 'per-vu-iterations', vus: 1, iterations: 1, maxDuration: '30s' }
      : {
          executor: 'ramping-vus',
          startVUs: 0,
          stages: [
            { duration: rampUpSeconds + 's', target: 30 },
            { duration: plateauSeconds + 's', target: 30 },
            { duration: rampDownSeconds + 's', target: 0 },
          ],
          gracefulRampDown: '0s',
          gracefulStop: '0s',
        },
  },
  thresholds: smoke ? {} : {
    'http_req_duration': ['p(95)<=2000'],
    'numifica_duracion_estable': ['p(95)<=2000'],
  },
};

let signedIn = false;
let rounds = 0;

function phase() {
  const elapsed = (Date.now() - exec.scenario.startTime) / 1000;
  if (smoke) return 'humo';
  if (elapsed < rampUpSeconds) return 'ascenso';
  return elapsed < rampUpSeconds + plateauSeconds ? 'estable' : 'descenso';
}

function request(method, path, operation, data) {
  const stage = phase();
  if (stage === 'estable') {
    plateauVus.add(exec.instance.vusActive);
    plateauSamples.add(1);
  }
  const response = http.request(method, base + '/api' + path, data ? JSON.stringify(data) : null, {
    headers: data ? { 'Content-Type': 'application/json' } : {},
    tags: { name: operation, fase: stage },
    timeout: '10s',
  });
  if (stage === 'estable') duration.add(response.timings.duration);
  let body;
  try {
    body = response.json();
  } catch (_) {
    body = null;
  }
  return { status: response.status, body };
}

function isOK(result, name, bodyIsValid) {
  return check(result, { [name]: r => r.status === 200 && bodyIsValid(r.body) });
}

function isExercise(e) {
  return e && Number.isInteger(e.id) && e.opciones?.length === 4;
}

export default function () {
  if (!signedIn) {
    const user = 'carga-' + String(exec.vu.idInTest).padStart(2, '0');
    const login = request('POST', '/auth/login', 'POST /api/auth/login', {
      usuario: user, contrasena: password,
    });
    signedIn = isOK(login, 'autenticación aceptada', b => b?.alias === user && b.rol === 'ESTUDIANTE');
    if (!signedIn) { sleep(2); return; }
  }

  const topics = request('GET', '/temas', 'GET /api/temas');
  if (!isOK(topics, 'cuatro temas disponibles', b => Array.isArray(b) && b.length === 4)) {
    sleep(2);
    return;
  }
  const topic = topics.body[(exec.vu.idInTest + rounds++) % topics.body.length];
  const first = request('GET', `/temas/${topic.id}/siguiente`, 'GET /api/temas/:id/siguiente');
  if (!isOK(first, 'ejercicio con cuatro opciones', isExercise)) { sleep(2); return; }

  let exercise = first.body;
  for (let i = 0; i < 3; i++) {
    const think = smoke ? 0.1 : 2 + Math.random() * 2;
    sleep(think);
    const option = exercise.opciones[Math.floor(Math.random() * exercise.opciones.length)];
    const attempt = request('POST', '/intentos', 'POST /api/intentos', {
      token_envio: crypto.randomUUID(),
      ejercicio_id: exercise.id,
      opcion_id: option.id,
      tiempo_seg: Math.round(think),
    });
    if (!isOK(attempt, 'intento corregido y ejercicio siguiente', b =>
      b && typeof b.es_correcto === 'boolean' && Number.isInteger(b.xp_ganado) &&
      (b.es_correcto ? [10, 15, 20].includes(b.xp_ganado) : b.xp_ganado === 0) &&
      isExercise(b.siguiente))) {
      sleep(2);
      return;
    }
    exercise = attempt.body.siguiente;
  }

  const ranking = request('GET', '/ranking', 'GET /api/ranking');
  isOK(ranking, 'ranking con 30 cuentas en orden por XP', b =>
    Array.isArray(b) && b.length === 30 && b.every((row, i) => i === 0 || b[i - 1].xp >= row.xp));
  sleep(smoke ? 0.1 : 1 + Math.random() * 2);
}
