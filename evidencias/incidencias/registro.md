# Registro de incidencias

## INC-01 · El ranking de primer grado mostraba «6to B»

- **Fecha:** 30 de noviembre de 2026, America/Lima.
- **Detección:** control automatizado previo vinculado a CP-09. Con una cuenta ficticia, se abrió Ranking en Edge y se observó el encabezado «Tabla de clasificación - 6to B».
- **Estado inicial:** falló la comprobación complementaria de adecuación del rótulo. El criterio original CP-09 de orden por XP se evaluó en la corrida final.
- **Causa:** encabezado de sexto grado codificado como texto fijo en `frontend/src/pages/Ranking.tsx`.
- **Corrección:** el encabezado indica «Primer grado».
- **Reprueba:** CP-09 aprobado. Edge mostró el nuevo encabezado y las tres filas en orden descendente (720, 120 y 20 XP).
- **Evidencia:** [captura antes de la corrección](INC-01-antes.png) y [captura de la reprueba](../casos/CP-09.png).

## Advertencia del análisis estático

`npm run lint` terminó con código 0 y una advertencia de pureza existente por `Date.now()` durante el render en `Practicar.tsx:86`. La compilación pasó y la advertencia no produjo un fallo observable en los casos ejecutados.
