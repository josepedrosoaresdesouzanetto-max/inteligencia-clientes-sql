import argparse
import csv
import sqlite3
from pathlib import Path


ROOT_DIR = Path(__file__).resolve().parent
CSV_PATH = ROOT_DIR / "dados" / "base_inteligencia_clientes_empresarial_1000.csv"
DEFAULT_DB_PATH = ROOT_DIR / "inteligencia_clientes.db"

SETUP_SQL_FILES = [
    ROOT_DIR / "sql" / "01_criacao_tabelas.sql",
    ROOT_DIR / "sql" / "04_regras_de_negocio.sql",
    ROOT_DIR / "sql" / "05_score_e_segmentacao.sql",
    ROOT_DIR / "sql" / "07_views_finais.sql",
]


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Cria o banco SQLite local do projeto de inteligência de clientes."
    )
    parser.add_argument(
        "--db-path",
        default=str(DEFAULT_DB_PATH),
        help="Caminho do arquivo SQLite a ser gerado.",
    )
    return parser.parse_args()


def load_sql_script(connection: sqlite3.Connection, path: Path) -> None:
    connection.executescript(path.read_text(encoding="utf-8"))


def import_csv(connection: sqlite3.Connection, csv_path: Path) -> None:
    with csv_path.open("r", encoding="utf-8-sig", newline="") as file:
        reader = csv.DictReader(file)
        columns = reader.fieldnames
        if not columns:
            raise ValueError("CSV sem cabeçalho ou vazio.")

        placeholders = ",".join("?" for _ in columns)
        insert_sql = (
            f"INSERT INTO clientes ({', '.join(columns)}) "
            f"VALUES ({placeholders})"
        )

        connection.executemany(
            insert_sql,
            ([row[column] for column in columns] for row in reader),
        )


def print_summary(connection: sqlite3.Connection, db_path: Path) -> None:
    connection.row_factory = sqlite3.Row
    cursor = connection.cursor()

    total_clientes = cursor.execute(
        "SELECT COUNT(*) AS total FROM clientes"
    ).fetchone()["total"]

    coerencia_pct = cursor.execute(
        """
        SELECT ROUND(
            100.0 * SUM(CASE WHEN status_coerencia_segmentacao = 'coerente' THEN 1 ELSE 0 END)
            / COUNT(*),
            2
        ) AS coerencia_pct
        FROM vw_clientes_score_segmentacao
        """
    ).fetchone()["coerencia_pct"]

    segmentos = cursor.execute(
        """
        SELECT
            segmento_cliente_final,
            COUNT(*) AS total_clientes,
            ROUND(AVG(score_prioridade_geral), 2) AS prioridade_media
        FROM vw_clientes_score_segmentacao
        GROUP BY segmento_cliente_final
        ORDER BY prioridade_media DESC
        """
    ).fetchall()

    print(f"Banco gerado em: {db_path}")
    print(f"Total de clientes carregados: {total_clientes}")
    print(f"Coerência em relação a segmento_base_simulado: {coerencia_pct}%")
    print("Distribuição final por segmento:")
    for row in segmentos:
        print(
            f"- {row['segmento_cliente_final']}: "
            f"{row['total_clientes']} clientes | prioridade média {row['prioridade_media']}"
        )


def main() -> None:
    args = parse_args()
    db_path = Path(args.db_path).resolve()

    if db_path.exists():
        db_path.unlink()

    db_path.parent.mkdir(parents=True, exist_ok=True)

    connection = sqlite3.connect(db_path)
    try:
        for sql_file in SETUP_SQL_FILES:
            load_sql_script(connection, sql_file)

        import_csv(connection, CSV_PATH)
        connection.commit()
        print_summary(connection, db_path)
    finally:
        connection.close()


if __name__ == "__main__":
    main()
