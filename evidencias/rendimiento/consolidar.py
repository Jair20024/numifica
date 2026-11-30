"""Convierte el resultado original de k6 en un CSV de métricas."""

import argparse
import csv
import json
from pathlib import Path


def read_json(path):
    return json.loads(path.read_text(encoding="utf-8-sig"))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("corrida", type=Path, help="Carpeta carga-...-utc")
    args = parser.parse_args()
    metrics = read_json(args.corrida / "resultados.json")["metrics"]
    metadata = read_json(args.corrida / "ejecucion.json")
    global_time = metrics["http_req_duration"]
    plateau_time = metrics["numifica_duracion_estable"]
    reqs = metrics["http_reqs"]
    errors = metrics["http_req_failed"]
    checks = metrics["checks"]
    vu = metrics["numifica_vus_estables"]

    rows = []

    def add(scope, name, unit, value, criterion="", verdict=""):
        rows.append([scope, name, unit, value, criterion, verdict])

    def threshold(metric, limit=2000):
        return "cumple" if metric["p(95)"] <= limit else "no cumple"

    for scope, metric in (("global", global_time), ("meseta", plateau_time)):
        for key, name in (
            ("avg", "promedio"), ("med", "mediana"), ("min", "minimo"),
            ("max", "maximo"), ("p(90)", "p90"), ("p(95)", "p95"), ("p(99)", "p99"),
        ):
            criterion = "<=2000 ms" if key == "p(95)" else ""
            verdict = threshold(metric) if criterion else ""
            add(scope, name, "ms", metric[key], criterion, verdict)

    add("global", "solicitudes", "solicitudes", reqs["count"])
    add("global", "tasa_solicitudes", "solicitudes/s", reqs["rate"])
    add("global", "tasa_errores_http", "%", errors["value"] * 100)
    # Para un Rate, passes cuenta muestras cuyo valor booleano es verdadero.
    add("global", "solicitudes_fallidas", "solicitudes", errors["passes"])
    add("global", "comprobaciones_exitosas", "comprobaciones", checks["passes"])
    add("global", "comprobaciones_fallidas", "comprobaciones", checks["fails"])
    add("global", "iteraciones_completas", "iteraciones", metrics["iterations"]["count"])
    add("global", "duracion_efectiva_k6", "s", reqs["count"] / reqs["rate"])
    add("global", "duracion_proceso", "s", metadata["duracion_proceso_segundos"])
    add("global", "codigo_salida_k6", "codigo", metadata["codigo_salida"])
    add("meseta", "duracion_programada", "s", 300, "300 s")
    add("meseta", "muestras_vu", "muestras", metrics["numifica_muestras_vus_estables"]["count"])
    add("meseta", "solicitudes", "solicitudes", plateau_time["count"])
    add("meseta", "tasa_solicitudes", "solicitudes/s", plateau_time["count"] / 300)
    concurrent_verdict = "cumple" if vu["min"] == vu["max"] == 30 else "revisar"
    for key, name in (("min", "vu_minimos"), ("max", "vu_maximos")):
        add("meseta", name, "VU", vu[key], "30 VU", concurrent_verdict)

    output = args.corrida / "metricas.csv"
    with output.open("w", newline="", encoding="utf-8-sig") as file:
        writer = csv.writer(file)
        writer.writerow(["alcance", "metrica", "unidad", "valor", "criterio", "resultado"])
        writer.writerows(rows)
    print(output)


if __name__ == "__main__":
    main()
