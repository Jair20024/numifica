-- Banco de primer grado. Ejecutar después de schema.sql o en una base existente.
BEGIN;

-- Serializa la carga para evitar alternativas duplicadas por ejecuciones simultáneas.
LOCK TABLE opcion_ejercicio IN SHARE ROW EXCLUSIVE MODE;

INSERT INTO competencia (nombre) VALUES
  ('Resuelve problemas de cantidad'),
  ('Resuelve problemas de regularidad, equivalencia y cambio')
ON CONFLICT (nombre) DO NOTHING;

-- Conserva los identificadores y las referencias del banco anterior.
UPDATE ejercicio e
SET activo = FALSE
FROM tema t
WHERE e.tema_id = t.id AND e.activo
  AND t.nombre IN ('Fracciones y operaciones', 'Patrones y secuencias');

INSERT INTO tema (nombre, competencia_id)
SELECT datos.tema, c.id
FROM (VALUES
  ('Secuencias ascendentes y descendentes', 'Resuelve problemas de regularidad, equivalencia y cambio'),
  ('Sumas con y sin llevada', 'Resuelve problemas de cantidad'),
  ('Números faltantes', 'Resuelve problemas de regularidad, equivalencia y cambio'),
  ('Problemas de suma', 'Resuelve problemas de cantidad')
) AS datos(tema, competencia)
JOIN competencia c ON c.nombre = datos.competencia
ON CONFLICT (nombre) DO NOTHING;

CREATE TEMP TABLE banco_primer_grado (
  tema TEXT NOT NULL,
  enunciado TEXT PRIMARY KEY,
  dificultad SMALLINT NOT NULL CHECK (dificultad BETWEEN 1 AND 3),
  explicacion TEXT NOT NULL,
  respuesta INTEGER NOT NULL,
  alternativas INTEGER[] NOT NULL CHECK (
    cardinality(alternativas) = 4 AND respuesta = ANY(alternativas)
  )
) ON COMMIT DROP;

INSERT INTO banco_primer_grado VALUES
  ('Secuencias ascendentes y descendentes', '¿Qué número sigue? 3, 4, 5, ___', 1, 'Suma 1 en cada paso. Sigue el 6.', 6, ARRAY[6, 7, 5, 8]),
  ('Secuencias ascendentes y descendentes', '¿Qué número sigue? 12, 11, 10, ___', 1, 'Resta 1 en cada paso. Sigue el 9.', 9, ARRAY[10, 8, 11, 9]),
  ('Secuencias ascendentes y descendentes', '¿Qué número sigue? 7, 8, 9, ___', 1, 'Suma 1 en cada paso. Sigue el 10.', 10, ARRAY[9, 12, 10, 11]),
  ('Secuencias ascendentes y descendentes', '¿Qué número sigue? 18, 17, 16, ___', 1, 'Resta 1 en cada paso. Sigue el 15.', 15, ARRAY[17, 15, 16, 14]),
  ('Secuencias ascendentes y descendentes', '¿Qué número sigue? 14, 15, 16, ___', 1, 'Suma 1 en cada paso. Sigue el 17.', 17, ARRAY[17, 18, 16, 19]),
  ('Secuencias ascendentes y descendentes', '¿Qué número sigue? 4, 6, 8, ___', 2, 'Suma 2 en cada paso. Sigue el 10.', 10, ARRAY[11, 9, 12, 10]),
  ('Secuencias ascendentes y descendentes', '¿Qué número sigue? 22, 20, 18, ___', 2, 'Resta 2 en cada paso. Sigue el 16.', 16, ARRAY[15, 18, 16, 17]),
  ('Secuencias ascendentes y descendentes', '¿Qué número sigue? 11, 13, 15, ___', 2, 'Suma 2 en cada paso. Sigue el 17.', 17, ARRAY[19, 17, 18, 16]),
  ('Secuencias ascendentes y descendentes', '¿Qué número sigue? 35, 33, 31, ___', 2, 'Resta 2 en cada paso. Sigue el 29.', 29, ARRAY[29, 30, 28, 31]),
  ('Secuencias ascendentes y descendentes', '¿Qué número sigue? 24, 26, 28, ___', 2, 'Suma 2 en cada paso. Sigue el 30.', 30, ARRAY[31, 29, 32, 30]),
  ('Secuencias ascendentes y descendentes', '¿Qué número sigue? 10, 15, 20, ___', 3, 'Suma 5 en cada paso. Sigue el 25.', 25, ARRAY[24, 27, 25, 26]),
  ('Secuencias ascendentes y descendentes', '¿Qué número sigue? 45, 40, 35, ___', 3, 'Resta 5 en cada paso. Sigue el 30.', 30, ARRAY[32, 30, 31, 29]),
  ('Secuencias ascendentes y descendentes', '¿Qué número sigue? 30, 40, 50, ___', 3, 'Suma 10 en cada paso. Sigue el 60.', 60, ARRAY[60, 61, 59, 62]),
  ('Secuencias ascendentes y descendentes', '¿Qué número sigue? 80, 70, 60, ___', 3, 'Resta 10 en cada paso. Sigue el 50.', 50, ARRAY[51, 49, 52, 50]),
  ('Secuencias ascendentes y descendentes', '¿Qué número sigue? 55, 60, 65, ___', 3, 'Suma 5 en cada paso. Sigue el 70.', 70, ARRAY[69, 72, 70, 71]),
  ('Sumas con y sin llevada', '¿Cuánto es 3 + 4?', 1, '3 + 4 = 7.', 7, ARRAY[7, 8, 6, 9]),
  ('Sumas con y sin llevada', '¿Cuánto es 5 + 3?', 1, '5 + 3 = 8.', 8, ARRAY[9, 7, 10, 8]),
  ('Sumas con y sin llevada', '¿Cuánto es 6 + 3?', 1, '6 + 3 = 9.', 9, ARRAY[8, 11, 9, 10]),
  ('Sumas con y sin llevada', '¿Cuánto es 2 + 4?', 1, '2 + 4 = 6.', 6, ARRAY[8, 6, 7, 5]),
  ('Sumas con y sin llevada', '¿Cuánto es 4 + 5?', 1, '4 + 5 = 9.', 9, ARRAY[9, 10, 8, 11]),
  ('Sumas con y sin llevada', '¿Cuánto es 12 + 5?', 2, '12 + 5 = 17.', 17, ARRAY[18, 16, 19, 17]),
  ('Sumas con y sin llevada', '¿Cuánto es 21 + 13?', 2, '21 + 13 = 34.', 34, ARRAY[33, 36, 34, 35]),
  ('Sumas con y sin llevada', '¿Cuánto es 32 + 16?', 2, '32 + 16 = 48.', 48, ARRAY[50, 48, 49, 47]),
  ('Sumas con y sin llevada', '¿Cuánto es 45 + 23?', 2, '45 + 23 = 68.', 68, ARRAY[68, 69, 67, 70]),
  ('Sumas con y sin llevada', '¿Cuánto es 54 + 35?', 2, '54 + 35 = 89.', 89, ARRAY[90, 88, 91, 89]),
  ('Sumas con y sin llevada', '¿Cuánto es 17 + 6?', 3, '17 + 6 = 23.', 23, ARRAY[22, 25, 23, 24]),
  ('Sumas con y sin llevada', '¿Cuánto es 28 + 14?', 3, '28 + 14 = 42.', 42, ARRAY[44, 42, 43, 41]),
  ('Sumas con y sin llevada', '¿Cuánto es 36 + 27?', 3, '36 + 27 = 63.', 63, ARRAY[63, 64, 62, 65]),
  ('Sumas con y sin llevada', '¿Cuánto es 47 + 28?', 3, '47 + 28 = 75.', 75, ARRAY[76, 74, 77, 75]),
  ('Sumas con y sin llevada', '¿Cuánto es 56 + 37?', 3, '56 + 37 = 93.', 93, ARRAY[92, 95, 93, 94]),
  ('Números faltantes', '¿Qué número falta? 4, ___, 6, 7', 1, 'Suma 1 en cada paso. Falta el 5.', 5, ARRAY[5, 6, 4, 7]),
  ('Números faltantes', '¿Qué número falta? 9, 10, ___, 12', 1, 'Suma 1 en cada paso. Falta el 11.', 11, ARRAY[12, 10, 13, 11]),
  ('Números faltantes', '¿Qué número falta? 17, ___, 15, 14', 1, 'Resta 1 en cada paso. Falta el 16.', 16, ARRAY[15, 18, 16, 17]),
  ('Números faltantes', '¿Qué número falta? ___, 14, 15, 16', 1, 'Suma 1 en cada paso. Falta el 13.', 13, ARRAY[15, 13, 14, 12]),
  ('Números faltantes', '¿Qué número falta? 15, 14, ___, 12', 1, 'Resta 1 en cada paso. Falta el 13.', 13, ARRAY[13, 14, 12, 15]),
  ('Números faltantes', '¿Qué número falta? 8, ___, 12, 14', 2, 'Suma 2 en cada paso. Falta el 10.', 10, ARRAY[11, 9, 12, 10]),
  ('Números faltantes', '¿Qué número falta? 26, 24, ___, 20', 2, 'Resta 2 en cada paso. Falta el 22.', 22, ARRAY[21, 24, 22, 23]),
  ('Números faltantes', '¿Qué número falta? ___, 22, 24, 26', 2, 'Suma 2 en cada paso. Falta el 20.', 20, ARRAY[22, 20, 21, 19]),
  ('Números faltantes', '¿Qué número falta? 31, ___, 27, 25', 2, 'Resta 2 en cada paso. Falta el 29.', 29, ARRAY[29, 30, 28, 31]),
  ('Números faltantes', '¿Qué número falta? 36, 38, ___, 42', 2, 'Suma 2 en cada paso. Falta el 40.', 40, ARRAY[41, 39, 42, 40]),
  ('Números faltantes', '¿Qué número falta? 25, ___, 35, 40', 3, 'Suma 5 en cada paso. Falta el 30.', 30, ARRAY[29, 32, 30, 31]),
  ('Números faltantes', '¿Qué número falta? 65, 60, ___, 50', 3, 'Resta 5 en cada paso. Falta el 55.', 55, ARRAY[57, 55, 56, 54]),
  ('Números faltantes', '¿Qué número falta? ___, 30, 40, 50', 3, 'Suma 10 en cada paso. Falta el 20.', 20, ARRAY[20, 21, 19, 22]),
  ('Números faltantes', '¿Qué número falta? 90, ___, 70, 60', 3, 'Resta 10 en cada paso. Falta el 80.', 80, ARRAY[81, 79, 82, 80]),
  ('Números faltantes', '¿Qué número falta? 55, 60, ___, 70', 3, 'Suma 5 en cada paso. Falta el 65.', 65, ARRAY[64, 67, 65, 66]),
  ('Problemas de suma', 'Ana tiene 3 lápices y recibe 2 más. ¿Cuántos tiene ahora?', 1, 'Junta las dos cantidades: 3 + 2 = 5.', 5, ARRAY[5, 6, 4, 7]),
  ('Problemas de suma', 'Luis tiene 4 canicas y gana 3 más. ¿Cuántas tiene ahora?', 1, 'Junta las dos cantidades: 4 + 3 = 7.', 7, ARRAY[8, 6, 9, 7]),
  ('Problemas de suma', 'Hay 2 gatos en el patio y llegan 4 más. ¿Cuántos hay ahora?', 1, 'Junta las dos cantidades: 2 + 4 = 6.', 6, ARRAY[5, 8, 6, 7]),
  ('Problemas de suma', 'Eva pone 5 flores en un vaso y 3 en otro. ¿Cuántas flores puso?', 1, 'Junta las dos cantidades: 5 + 3 = 8.', 8, ARRAY[10, 8, 9, 7]),
  ('Problemas de suma', 'Leo tiene 4 globos rojos y 5 verdes. ¿Cuántos globos tiene?', 1, 'Junta las dos cantidades: 4 + 5 = 9.', 9, ARRAY[9, 10, 8, 11]),
  ('Problemas de suma', 'Hay 12 libros en una mesa y 6 en otra. ¿Cuántos libros hay?', 2, 'Junta las dos cantidades: 12 + 6 = 18.', 18, ARRAY[19, 17, 20, 18]),
  ('Problemas de suma', 'Mía tiene 13 fichas y recibe 4 más. ¿Cuántas tiene ahora?', 2, 'Junta las dos cantidades: 13 + 4 = 17.', 17, ARRAY[16, 19, 17, 18]),
  ('Problemas de suma', 'En una caja hay 21 bloques y en otra hay 12. ¿Cuántos bloques hay?', 2, 'Junta las dos cantidades: 21 + 12 = 33.', 33, ARRAY[35, 33, 34, 32]),
  ('Problemas de suma', 'Sara recoge 24 hojas y Tomás recoge 13. ¿Cuántas hojas juntan?', 2, 'Junta las dos cantidades: 24 + 13 = 37.', 37, ARRAY[37, 38, 36, 39]),
  ('Problemas de suma', 'Un bus lleva 32 niños y suben 15 más. ¿Cuántos niños hay en el bus?', 2, 'Junta las dos cantidades: 32 + 15 = 47.', 47, ARRAY[48, 46, 49, 47]),
  ('Problemas de suma', 'Hay 8 patos en el agua y llegan 7 más. ¿Cuántos patos hay ahora?', 3, 'Junta las dos cantidades: 8 + 7 = 15.', 15, ARRAY[14, 17, 15, 16]),
  ('Problemas de suma', 'Nina tiene 16 cuentas y recibe 8 más. ¿Cuántas tiene ahora?', 3, 'Junta las dos cantidades: 16 + 8 = 24.', 24, ARRAY[26, 24, 25, 23]),
  ('Problemas de suma', 'Hay 18 naranjas en una bolsa y 14 en otra. ¿Cuántas naranjas hay?', 3, 'Junta las dos cantidades: 18 + 14 = 32.', 32, ARRAY[32, 33, 31, 34]),
  ('Problemas de suma', 'Pablo tiene 27 tarjetas y le dan 15 más. ¿Cuántas tiene ahora?', 3, 'Junta las dos cantidades: 27 + 15 = 42.', 42, ARRAY[43, 41, 44, 42]),
  ('Problemas de suma', 'En un cesto hay 35 pelotas y en otro hay 28. ¿Cuántas pelotas hay?', 3, 'Junta las dos cantidades: 35 + 28 = 63.', 63, ARRAY[62, 65, 63, 64]);

INSERT INTO ejercicio (tema_id, enunciado, dificultad, explicacion)
SELECT t.id, b.enunciado, b.dificultad, b.explicacion
FROM banco_primer_grado b JOIN tema t ON t.nombre = b.tema
ON CONFLICT (enunciado) DO NOTHING;

INSERT INTO opcion_ejercicio (ejercicio_id, texto, es_correcta)
SELECT e.id, a.valor::text, a.valor = b.respuesta
FROM banco_primer_grado b
JOIN ejercicio e ON e.enunciado = b.enunciado
JOIN tema t ON t.id = e.tema_id AND t.nombre = b.tema
CROSS JOIN LATERAL unnest(b.alternativas) AS a(valor)
WHERE NOT EXISTS (
  SELECT 1 FROM opcion_ejercicio o
  WHERE o.ejercicio_id = e.id AND o.texto = a.valor::text
);

COMMIT;
