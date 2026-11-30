from fastapi import APIRouter, Depends
from sqlalchemy import select
from sqlalchemy.orm import Session

from app.db import get_db
from app.deps import requiere_rol
from app.models import Ejercicio, Tema, Usuario
from app.schemas import TemaOut

router = APIRouter(prefix="/api", tags=["temas"])


@router.get("/temas", response_model=list[TemaOut])
def listar_temas(
    usuario: Usuario = Depends(requiere_rol("ESTUDIANTE")),
    db: Session = Depends(get_db),
):
    temas = db.scalars(
        select(Tema)
        .where(
            select(Ejercicio.id)
            .where(Ejercicio.tema_id == Tema.id, Ejercicio.activo.is_(True))
            .exists()
        )
        .order_by(Tema.id)
    ).all()

    return [
        TemaOut(
            id=tema.id,
            nombre=tema.nombre,
            competencia=tema.competencia.nombre,
        )
        for tema in temas
    ]
