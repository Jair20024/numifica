"""Ejecutar desde backend usando la base temporal de rendimiento."""

import os

from sqlalchemy import func, select, text

from app.db import SessionLocal
from app.models import Usuario
from app.security import hash_password


def main():
    password = os.environ["NUMIFICA_K6_PASSWORD"]
    with SessionLocal() as db:
        database = db.scalar(text("SELECT current_database()"))
        if database != "numifica_rendimiento":
            raise SystemExit(f"Base de datos inesperada: {database}")
        if db.scalar(select(func.count()).select_from(Usuario)):
            raise SystemExit("Usar una base de rendimiento nueva, sin usuarios.")
        for vu in range(1, 31):
            name = f"carga-{vu:02d}"
            db.add(
                Usuario(
                    usuario=name,
                    nombre=name,
                    alias=name,
                    rol="ESTUDIANTE",
                    xp_total=0,
                    contrasena_hash=hash_password(password),
                )
            )
        db.commit()
    print("30 cuentas ficticias creadas en numifica_rendimiento.")


if __name__ == "__main__":
    main()
