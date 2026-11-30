# Validación de rendimiento de Numifica

Secciones 5.5 (tabla 12) y 6.6 (tabla 23) de `T1_Tesis_BecerraCarrilloJair.docx`. La prueba técnica utiliza 30 usuarios virtuales (VU) durante cinco minutos de carga estable y un límite de p95 de 2.000 ms. Los 850 ms, 320 ms de promedio y 0 % de solicitudes fallidas que figuran en la tabla 23 son valores reportados de una ejecución previa.

## Reproducción en Windows

Requisitos observados en [entorno.md](entorno.md). Ejecutar en la rama `feature/primer-grado`, desde la raíz de Numifica. Los ejemplos crean un clúster desechable que escucha solo en loopback. Usar una base nueva por cada repetición que requiera el mismo estado inicial. Elegir puertos libres o detener únicamente los procesos de la prueba anterior antes de reutilizar los puertos indicados.

### 1. PostgreSQL separado

```powershell
$pgTestDir = Join-Path $env:TEMP ('numifica-rendimiento-' + [guid]::NewGuid().ToString('N'))
initdb -D $pgTestDir -U postgres --auth=trust --encoding=UTF8 --locale=C
pg_ctl -D $pgTestDir -l (Join-Path $pgTestDir 'server.log') -o '-p 55487 -h 127.0.0.1' -w start
$env:PGCLIENTENCODING = 'UTF8'
psql -X -h 127.0.0.1 -p 55487 -U postgres -d postgres -v ON_ERROR_STOP=1 -c 'CREATE DATABASE numifica_rendimiento'
psql -X -h 127.0.0.1 -p 55487 -U postgres -d numifica_rendimiento -v ON_ERROR_STOP=1 -f db/schema.sql -f db/seed.sql
```

### 2. Cuentas ficticias y API

En la misma terminal, definir una contraseña exclusiva para las pruebas. Introducir el mismo valor en la segunda terminal. Mantener FastAPI activo mientras se ejecuta k6.

```powershell
$env:DATABASE_URL = 'postgresql+psycopg://postgres@127.0.0.1:55487/numifica_rendimiento'
$env:NUMIFICA_K6_PASSWORD = Read-Host 'Clave ficticia para las cuentas de carga'
$env:PYTHONDONTWRITEBYTECODE = '1'
cd backend
$env:PYTHONPATH = (Get-Location).Path
uv sync --locked
uv run --locked python ../evidencias/rendimiento/preparar_cuentas.py
uv run --locked uvicorn app.main:app --host 127.0.0.1 --port 8016 --workers 1 --no-access-log
```

### 3. k6

En otra terminal, desde la raíz de Numifica. La comprobación preliminar de un VU reproduce el calentamiento ejecutado antes de la corrida registrada y realiza tres intentos en la misma base. Cada invocación produce su propio directorio con resultado JSON, terminal y metadatos, incluso si k6 devuelve un error.

```powershell
k6 version
$env:NUMIFICA_K6_PASSWORD = Read-Host 'La misma clave ficticia utilizada para crear las cuentas'
$env:NUMIFICA_K6_URL = 'http://127.0.0.1:8016'
powershell.exe -NoProfile -ExecutionPolicy Bypass -File evidencias/rendimiento/ejecutar.ps1 -Humo
powershell.exe -NoProfile -ExecutionPolicy Bypass -File evidencias/rendimiento/ejecutar.ps1
```

Si el instalador no dejó k6 en el PATH de la sesión, pasar `-K6 'C:/Program Files/k6/k6.exe'` a ambos comandos. Al terminar, detener el Uvicorn de prueba con Ctrl+C y el clúster desechable con `pg_ctl -D $pgTestDir -w stop` desde la terminal que conserva la ruta.

Para regenerar el CSV de una corrida completa a partir de los archivos originales:

```powershell
python evidencias/rendimiento/consolidar.py evidencias/rendimiento/carga-AAAAMMDD-HHMMSSfff-utc
```

Para comprobar la persistencia de los intentos y la unicidad de sus identificadores después de la corrida, ejecutar:

```powershell
psql -X -h 127.0.0.1 -p 55487 -U postgres -d numifica_rendimiento -v ON_ERROR_STOP=1 -f evidencias/rendimiento/verificar_base.sql
```

## Perfil utilizado

- 60 s de subida de 0 a 30 VU, 300 s a 30 VU y 30 s de bajada a 0. Los tiempos de las rampas se definieron para esta prueba.
- Un usuario ficticio distinto por VU (`carga-01` a `carga-30`). Cada VU inicia sesión por HTTP y reutiliza su cookie. Cada envío recibe un UUID nuevo.
- Cada ciclo consulta temas, selecciona uno de forma rotativa, pide un ejercicio, envía hasta tres respuestas y consulta el ranking. Los segundos de espera simulan el tiempo de respuesta de una persona. Las alternativas se eligen al azar para ejercitar aciertos y errores.
- Se mide la API mediante HTTP directo a FastAPI. La validación de navegación, renderizado y activos del frontend corresponde a los casos funcionales.
- El p95 de la meseta usa solicitudes iniciadas entre los segundos 60 y 360. k6 mide también el p95 global de las tres fases con el mismo umbral.
- Los VU incluyen los intervalos de espera. El número de VU indica sesiones de usuario concurrentes, mientras que el número de solicitudes en vuelo varía. La selección aleatoria y el entorno local pueden producir valores distintos en cada repetición.

Documentación técnica de referencia de Grafana: [escenarios y ejecutores](https://grafana.com/docs/k6/latest/using-k6/scenarios/), [métricas incorporadas](https://grafana.com/docs/k6/latest/using-k6/metrics/reference/).
