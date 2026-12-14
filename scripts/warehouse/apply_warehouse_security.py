#!/usr/bin/env python3
"""Apply warehouse security baseline (roles, grants, RLS, masking views)."""

from __future__ import annotations

import os
from pathlib import Path



def _required_env(name: str) -> str:
    value = os.getenv(name, "").strip()
    if not value:
        raise RuntimeError("Missing required environment variable: {}".format(name))
    return value


def main() -> int:
    sql_path = Path(__file__).resolve().parent / "init_warehouse_security.sql"
    sql = sql_path.read_text(encoding="utf-8")

    user = _required_env("WAREHOUSE_USER")
    password = _required_env("WAREHOUSE_PASSWORD")
    import psycopg2

    conn = psycopg2.connect(
        host=os.getenv("WAREHOUSE_HOST", "localhost"),
        port=int(os.getenv("WAREHOUSE_PORT", "5433")),
        dbname=os.getenv("WAREHOUSE_DB", "open_data_platform_dw"),
        user=user,
        password=password,
        connect_timeout=10,
    )

    try:
        conn.autocommit = True
        with conn.cursor() as cur:
            cur.execute(sql)
            cur.execute(
                """
                SELECT rolname
                FROM pg_roles
                WHERE rolname IN ('odp_etl_writer', 'odp_analyst_reader')
                ORDER BY rolname
                """
            )
            roles = [row[0] for row in cur.fetchall()]
        print("Applied warehouse security baseline")
        print("Roles present: {}".format(roles))
    finally:
        conn.close()

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
