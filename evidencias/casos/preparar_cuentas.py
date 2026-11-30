"""Crea las tres cuentas ficticias de la suite funcional en una base nueva."""

import os

from sqlalchemy import func, select, text

from app.db import SessionLocal
from app.models import Usuario
from app.security import hash_password


def main():
    password = os.environ["NUMIFICA_QA_PASSWORD"]
    with SessionLocal() as db:
        if db.scalar(text("SELECT current_database()")) != "numifica_funcional":
            raise SystemExit("Usar la base numifica_funcional de prueba.")
        if db.scalar(select(func.count()).select_from(Usuario)):
            raise SystemExit("Usar una base funcional nueva, sin usuarios.")

        for alias, xp in (("robot-qa", 0), ("cometa-qa", 120), ("planeta-qa", 720)):
            db.add(
                Usuario(
                    usuario=alias,
                    nombre=alias,
                    alias=alias,
                    rol="ESTUDIANTE",
                    xp_total=xp,
                    contrasena_hash=hash_password(password),
                )
            )
        db.commit()
    print("Tres cuentas ficticias creadas en numifica_funcional.")


if __name__ == "__main__":
    main()
