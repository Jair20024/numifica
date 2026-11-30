from datetime import datetime, timezone
from getpass import getpass

from sqlalchemy import select

from app.db import SessionLocal
from app.models import Usuario
from app.security import hash_password

USUARIOS = [
    # usuario, nombre, alias, rol, xp
    ("rayo",      "Rayo de prueba",     "Rayo",     "ESTUDIANTE", 340),
    ("luna",      "Luna de prueba",     "Luna",     "ESTUDIANTE", 720),
    ("zorro",     "Zorro de prueba",    "Zorro",    "ESTUDIANTE", 650),
    ("estrella",  "Estrella de prueba", "Estrella", "ESTUDIANTE", 510),
    ("trueno",    "Trueno de prueba",   "Trueno",   "ESTUDIANTE", 180),
    ("nube",      "Nube de prueba",     "Nube",     "ESTUDIANTE", 90),
    ("profesor1", "Profesor de Prueba", None,       "PROFESOR",   0),
    ("admin",     "Administrador",    None,         "ADMINISTRADOR", 0),
]

contrasena = getpass("Clave para las cuentas locales de demostración: ")
if len(contrasena) < 12:
    raise SystemExit("Usa una clave de al menos 12 caracteres.")

with SessionLocal() as db:
    creados = 0
    for usuario, nombre, alias, rol, xp in USUARIOS:
        if db.scalar(select(Usuario).where(Usuario.usuario == usuario)):
            continue
        db.add(Usuario(
            usuario=usuario,
            contrasena_hash=hash_password(contrasena),
            nombre=nombre,
            alias=alias,
            rol=rol,
            xp_total=xp,
            xp_actualizado_en=datetime.now(timezone.utc),
        ))
        creados += 1
    db.commit()
    print(f"Usuarios creados: {creados}")
