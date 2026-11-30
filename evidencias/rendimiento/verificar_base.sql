-- Ejecutar antes o después de la corrida contra la base de rendimiento.
SELECT current_database() AS base;

SELECT count(*) AS cuentas_ficticias,
       count(*) FILTER (WHERE xp_total > 0) AS cuentas_con_xp,
       coalesce(sum(xp_total), 0) AS xp_total
FROM usuario
WHERE usuario ~ '^carga-(0[1-9]|[12][0-9]|30)$';

SELECT count(*) AS intentos,
       count(DISTINCT i.token_envio) AS uuid_distintos,
       count(DISTINCT i.estudiante_id) AS cuentas_con_intentos,
       count(*) FILTER (WHERE i.es_correcto) AS aciertos,
       count(*) FILTER (WHERE NOT i.es_correcto) AS errores,
       coalesce(sum(i.xp_ganado), 0) AS xp_de_intentos
FROM intento i
JOIN usuario u ON u.id = i.estudiante_id
WHERE u.usuario ~ '^carga-(0[1-9]|[12][0-9]|30)$';

SELECT count(*) AS sesiones,
       count(DISTINCT s.usuario_id) AS cuentas_con_sesion
FROM sesion_auth s
JOIN usuario u ON u.id = s.usuario_id
WHERE u.usuario ~ '^carga-(0[1-9]|[12][0-9]|30)$';
