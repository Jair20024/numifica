const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const { execFileSync } = require("node:child_process");
const { chromium } = require(process.env.NUMIFICA_PLAYWRIGHT || "playwright-core");

const base = "http://localhost:5173";
const usuario = process.env.NUMIFICA_QA_USER || "robot-qa";
const password = process.env.NUMIFICA_QA_PASSWORD;
const version = process.env.NUMIFICA_QA_VERSION;
const results = [];
const objectives = { 1: "OE1", 2: "OE1", 3: "OE1", 4: "OE1", 5: "OE2",
  6: "OE2", 7: "OE1", 8: "OE2", 9: "OE2", 10: "OE1" };

function sql(query) {
  return execFileSync("psql", ["-XAt", "-h", "127.0.0.1", "-p", "55487",
    "-U", "postgres", "-d", "numifica_funcional", "-v", "ON_ERROR_STOP=1", "-c", query],
  { encoding: "utf8", env: { ...process.env, PGCLIENTENCODING: "UTF8" } }).trim();
}

async function main() {
  assert(password && version && /^[a-z0-9-]+$/.test(usuario));
  const browser = await chromium.launch({
    executablePath: process.env.NUMIFICA_EDGE ||
      "C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe",
  });
  const context = await browser.newContext({ viewport: { width: 1280, height: 900 } });
  const page = await context.newPage();
  page.setDefaultTimeout(7000);
  const errors = [];
  page.on("pageerror", error => errors.push(error.message));
  const visible = locator => locator.waitFor({ state: "visible" });
  const response = (suffix, method) => page.waitForResponse(r =>
    new URL(r.url()).pathname.endsWith(suffix) && r.request().method() === method);
  const progress = async () => (await context.request.get(base + "/api/estudiantes/me/progreso")).json();
  const entered = async pass => {
    await page.goto(base + "/login");
    await page.getByLabel("Usuario").fill(usuario);
    await page.getByLabel("Contraseña").fill(pass);
    const pending = response("/auth/login", "POST");
    await page.getByRole("button", { name: "Ingresar" }).click();
    return (await pending).status();
  };
  const screenshot = name => page.screenshot({ path: path.join(__dirname, name), fullPage: true });
  const run = async (number, pre, input, procedure, expected, test) => {
    const code = "CP-" + String(number).padStart(2, "0");
    const start = new Date();
    const date = new Intl.DateTimeFormat("sv-SE", { timeZone: "America/Lima" }).format(start);
    const evidence = [code + ".png"];
    let status = "aprobado";
    let obtained;
    try {
      obtained = await test(evidence);
    } catch (error) {
      status = "fallido";
      obtained = String(error.message);
    }
    await screenshot(evidence[0]);
    results.push({ codigo: code, objetivo: objectives[number], precondiciones: pre, entrada: input,
      procedimiento: procedure, esperado: expected, obtenido: obtained, estado: status,
      fecha: date, instante_utc: start.toISOString(), version,
      modalidad: [4, 7].includes(number) ? "Automatizada, navegador + API + SQL" : "Automatizada, navegador + API",
      evidencia: evidence.join("; ") });
    console.log(code, status, obtained);
  };

  try {
    if (process.argv.includes("--capturar-incidencia-ranking")) {
      assert.equal(await entered(password), 200);
      await page.getByRole("link", { name: "Ranking" }).click();
      await visible(page.getByRole("heading", { name: /6to B/ }));
      await visible(page.getByRole("table"));
      await screenshot("../incidencias/INC-01-antes.png");
      console.log("INC-01: el ranking de primer grado todavía muestra 6to B");
      return;
    }

    await run(1, "Base semilla y usuario ficticio activo, sin sesión.", usuario + " y clave válida.",
      "Ingresar desde el formulario y consultar la sesión.", "Acceso al sistema.", async () => {
        assert.equal(await entered(password), 200);
        await visible(page.getByRole("heading", { name: new RegExp(usuario) }));
        assert.equal((await context.request.get(base + "/api/auth/me")).status(), 200);
        return "HTTP 200, saludo de inicio y sesión autenticada.";
      });
    const savedSession = await context.storageState();
    await run(2, "Usuario ficticio activo y navegador sin cookie de sesión.", usuario + " y clave incorrecta.",
      "Limpiar cookies y enviar el formulario.", "Mensaje de error.", async () => {
        await context.clearCookies();
        assert.equal(await entered("clave-incorrecta"), 401);
        const alert = page.getByRole("alert");
        await visible(alert);
        assert.match(await alert.innerText(), /Usuario o contraseña incorrectos/);
        assert.equal((await context.request.get(base + "/api/auth/me")).status(), 401);
        return "HTTP 401, mensaje de credenciales incorrectas y acceso denegado.";
      });
    let topicId;
    let questions;
    await run(3, "Sesión válida y tema sin diagnóstico.", "Secuencias ascendentes y descendentes.",
      "Abrir la tarjeta del tema y pulsar Realizar diagnóstico.", "Acceso a las actividades matemáticas.", async () => {
        await context.addCookies(savedSession.cookies);
        await page.goto(base);
        const topic = page.getByRole("article").filter({ hasText: "Secuencias ascendentes y descendentes" });
        await visible(topic);
        assert.equal(await page.getByRole("article").count(), 4);
        const pending = response("/diagnostico/preguntas", "GET");
        await topic.getByRole("link", { name: "Realizar diagnóstico" }).click();
        const received = await pending;
        assert.equal(received.status(), 200);
        questions = await received.json();
        topicId = Number(new URL(page.url()).pathname.split("/").at(-1));
        await visible(page.getByRole("heading", { name: "Test diagnóstico" }));
        assert.equal(questions.length, 6);
        return "Cuatro temas visibles en inicio. El tema seleccionado abrió el diagnóstico con seis preguntas.";
      });
    const correctOption = id => Number(sql("SELECT id FROM opcion_ejercicio WHERE es_correcta AND ejercicio_id=" + Number(id)));
    await run(4, "Diagnóstico del tema abierto; seis preguntas asignadas.", "Seis alternativas correctas del banco de prueba.",
      "Marcar las seis respuestas, entregar y consultar el registro persistido.", "Registro del resultado.", async () => {
        assert.deepEqual(questions.map(q => q.dificultad).sort(), [1, 1, 2, 2, 3, 3]);
        for (const q of questions) {
          const answer = q.opciones.find(o => o.id === correctOption(q.id));
          await page.locator(`input[name="pregunta-${q.id}"]`).and(page.getByRole("radio", { name: answer.texto, exact: true })).check();
        }
        const pending = response("/diagnostico/entregar", "POST");
        await page.getByRole("button", { name: "Entregar diagnóstico" }).click();
        const received = await pending;
        assert.equal(received.status(), 200);
        const result = await received.json();
        assert.deepEqual(result, { completado: true, aciertos: 6, nivel: "AVANZADO" });
        await visible(page.getByText("6 / 6", { exact: true }));
        const persisted = sql(`SELECT aciertos || '|' || nivel FROM diagnostico d JOIN usuario u ON u.id=d.estudiante_id WHERE u.usuario='${usuario}' AND tema_id=${topicId}`);
        assert.equal(persisted, "6|AVANZADO");
        return "Resultado visible 6/6, AVANZADO. PostgreSQL confirmó el registro.";
      });
    let exercise;
    let submitted;
    let afterCorrect;
    const attempt = async correct => {
      const optionId = correctOption(exercise.id);
      const option = exercise.opciones.find(o => (o.id === optionId) === correct);
      await page.getByRole("radio", { name: option.texto, exact: true }).check();
      const pending = response("/intentos", "POST");
      await page.getByRole("button", { name: "Responder", exact: true }).click();
      const received = await pending;
      assert.equal(received.status(), 200);
      submitted = received.request().postDataJSON();
      return received.json();
    };
    await run(5, "Diagnóstico completado y práctica disponible.", "Alternativa correcta del primer ejercicio sorteado.",
      "Iniciar la práctica, responder y comparar el XP antes y después.", "Retroalimentación y asignación de XP.", async () => {
        const before = await progress();
        const pending = response("/siguiente", "GET");
        await page.getByRole("link", { name: "Comenzar a practicar" }).click();
        exercise = await (await pending).json();
        afterCorrect = await attempt(true);
        const xp = {1:10, 2:15, 3:20}[exercise.dificultad];
        assert.equal(afterCorrect.es_correcto, true);
        assert.equal(afterCorrect.xp_ganado, xp);
        assert.equal(afterCorrect.xp_total, before.xp_total + xp);
        await visible(page.getByRole("heading", { name: "¡Muy bien!" }));
        await visible(page.getByText(`+${xp} XP`, { exact: true }));
        return `Ejercicio ${exercise.id}, dificultad ${exercise.dificultad}. La pantalla mostró +${xp} XP; total ${afterCorrect.xp_total}.`;
      });
    const firstSubmission = submitted;
    await run(6, "Primera respuesta corregida y siguiente ejercicio disponible.", "Una alternativa incorrecta del segundo ejercicio.",
      "Avanzar, seleccionar la alternativa y comprobar la retroalimentación y el saldo.", "Retroalimentación sin asignación de XP.",
      async () => {
        await page.getByRole("button", { name: "Siguiente" }).click();
        exercise = afterCorrect.siguiente;
        const wrong = await attempt(false);
        assert.equal(wrong.es_correcto, false);
        assert.equal(wrong.xp_ganado, 0);
        assert.equal(wrong.xp_total, afterCorrect.xp_total);
        await visible(page.getByText("Respuesta correcta:", { exact: true }));
        await visible(page.getByText(/Explicación:/));
        return `Ejercicio ${exercise.id}: se mostró la respuesta ${wrong.respuesta_correcta} y su explicación. Ganó 0 XP; saldo ${wrong.xp_total}.`;
      });
    await run(7, "Primer intento correcto registrado y sesión activa.", "Mismo cuerpo y UUID del intento de CP-05.",
      "Reenviar por API y comparar el total de intentos registrados y el saldo XP antes y después.",
      "No se duplican los intentos ni los XP.", async evidence => {
        assert.match(firstSubmission.token_envio, /^[0-9a-f-]{36}$/);
        const count = () => Number(sql(`SELECT count(*) FROM intento i JOIN usuario u ON u.id=i.estudiante_id WHERE u.usuario='${usuario}'`));
        const before = { intentos: count(), xp: (await progress()).xp_total };
        const replay = await context.request.post(base + "/api/intentos", { data: firstSubmission });
        const payload = await replay.json();
        const after = { intentos: count(), xp: (await progress()).xp_total };
        const matching = Number(sql(`SELECT count(*) FROM intento WHERE token_envio='${firstSubmission.token_envio}'`));
        fs.writeFileSync(path.join(__dirname, "CP-07-solicitud-y-verificacion.json"),
          JSON.stringify({ solicitud: firstSubmission, http: replay.status(), respuesta: payload, antes: before, despues: after, filas_con_uuid: matching }, null, 2) + "\n");
        evidence.push("CP-07-solicitud-y-verificacion.json");
        assert.equal(replay.status(), 200);
        assert.deepEqual(after, before);
        assert.equal(matching, 1);
        return `HTTP 200; ${after.intentos} intentos y ${after.xp} XP antes y después. Una fila con el UUID repetido.`;
      });
    await run(8, "Sesión activa con intentos registrados.", "Cuenta ficticia con XP tras CP-05 y CP-06.",
      "Salir de la práctica y comparar el rango y los XP de inicio con la API.", "Visualización de los puntos y rango.", async () => {
        await page.getByRole("button", { name: "Salir" }).click();
        const p = await progress();
        await visible(page.getByText(p.xp_total + " XP", { exact: true }));
        await visible(page.getByText(p.rango, { exact: true }));
        return `Inicio mostró ${p.xp_total} XP y rango ${p.rango}, concordantes con la API.`;
      });
    await run(9, "Sesión activa y tres estudiantes ficticios con puntuaciones distintas.", "Clasificación de la base funcional.",
      "Abrir Ranking y leer la columna XP en orden de presentación.", "Clasificación ordenada por XP.", async () => {
        await page.getByRole("link", { name: "Ranking" }).click();
        const table = page.getByRole("table");
        await visible(table);
        const xp = (await table.locator("tbody tr td:last-child").allTextContents()).map(Number);
        assert.equal(xp.length, 3);
        assert.deepEqual(xp, [...xp].sort((a, b) => b - a));
        await visible(page.getByRole("heading", { name: /primer grado/i }));
        return `Tres filas en orden descendente: ${xp.join(", ")} XP. Encabezado actualizado a primer grado.`;
      });
    await run(10, "Sesión iniciada, con una ruta protegida abierta.", "Botón Salir.",
      "Cerrar sesión, volver a una ruta privada y consultar /api/auth/me.", "Finalización de la sesión.", async () => {
        const pending = response("/auth/logout", "POST");
        await page.getByRole("button", { name: "Salir" }).click();
        assert.equal((await pending).status(), 200);
        await visible(page.getByRole("button", { name: "Ingresar" }));
        await page.goto(base + "/ranking");
        await page.waitForURL("**/login");
        assert.equal((await context.request.get(base + "/api/auth/me")).status(), 401);
        return "Logout HTTP 200, acceso a ranking redirigido a /login y API de sesión HTTP 401.";
      });
  } finally {
    if (results.length) {
      fs.writeFileSync(path.join(__dirname, "resultados-ejecucion.json"), JSON.stringify({
        navegador: "Microsoft Edge " + browser.version(), errores_javascript: errors, casos: results,
      }, null, 2) + "\n");
    }
    await browser.close();
  }
  if (results.length !== 10 || results.some(result => result.estado === "fallido")) process.exitCode = 1;
}

main().catch(error => { console.error(error); process.exitCode = 1; });
