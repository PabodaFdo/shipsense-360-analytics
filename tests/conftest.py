
"""Provision empty, isolated PostgreSQL databases for opt-in ETL tests."""

import re
from contextlib import closing
from pathlib import Path
from uuid import uuid4

import psycopg
import pytest
from psycopg import sql
from psycopg.pq import TransactionStatus

from config.etl_config import load_database_settings
from src.etl.pipeline import ensure_initial_warehouse_state


PROJECT_ROOT = Path(__file__).resolve().parents[1]

SCHEMA_FILES = (
    "sql/schemas/01_create_schemas.sql",
    "sql/staging/02_create_staging_tables.sql",
    "sql/dimensions/03_create_dimensions.sql",
    "sql/dimensions/04_insert_unknown_members.sql",
    "sql/facts/05_create_fact_tables.sql",
    "sql/facts/06_create_indexes.sql",
)

TEST_DATABASE_PREFIX = "shipsense360_etl_test_"

TEST_DATABASE_PATTERN = r"shipsense360_etl_test_[0-9a-f]{12}"


@pytest.fixture(scope="module")
def isolated_database():
    """Create an unknown-only warehouse without cloning the live database."""

    settings = load_database_settings()

    if settings.database != "shipsense360":
        raise RuntimeError("Unexpected project configuration.")

    if settings.host not in {"localhost", "127.0.0.1", "::1"}:
        raise RuntimeError(
            "Integration tests require a local PostgreSQL server."
        )

    # Read all initialization scripts before making database changes.
    scripts = [
        (
            name,
            (PROJECT_ROOT / name).read_text(encoding="utf-8-sig"),
        )
        for name in SCHEMA_FILES
    ]

    for name, script in scripts:
        if any(
            line.lstrip().startswith("\\")
            for line in script.splitlines()
        ):
            raise RuntimeError(
                f"Unsupported psql command in {name}."
            )

    # Generate and validate a disposable database name.
    test_database = TEST_DATABASE_PREFIX + uuid4().hex[:12]

    if not re.fullmatch(TEST_DATABASE_PATTERN, test_database):
        raise RuntimeError("Invalid isolated database name.")

    connection_args = {
        "host": settings.host,
        "port": settings.port,
        "user": settings.user,
        "password": settings.password,
        "connect_timeout": 10,
    }

    def connect_test(*, autocommit=False):
        """Connect exclusively to the isolated test database."""

        connection = psycopg.connect(
            **connection_args,
            dbname=test_database,
            autocommit=autocommit,
            application_name="shipsense360_isolated_test",
        )

        if connection.info.dbname != test_database:
            connection.close()
            raise RuntimeError(
                "Unexpected test database connection."
            )

        return connection

    # Use the maintenance database to provision the test database.
    with closing(
        psycopg.connect(
            **connection_args,
            dbname="postgres",
            autocommit=True,
        )
    ) as admin:

        if admin.info.dbname != "postgres":
            raise RuntimeError(
                "Unexpected maintenance database connection."
            )

        admin.execute(
            sql.SQL(
                "CREATE DATABASE {} TEMPLATE template0"
            ).format(
                sql.Identifier(test_database)
            )
        )

        print(f"\nIsolated database created: {test_database}")

        try:

            # Initialize the isolated warehouse.
            with closing(
                connect_test(autocommit=True)
            ) as setup:

                if setup.info.dbname != test_database:
                    raise RuntimeError(
                        "Unsafe schema initialization target."
                    )

                for name, script in scripts:

                    # Adapt database guards only in memory.
                    # Original SQL files remain unchanged.
                    test_script, guard_count = re.subn(
                        r"(\bcurrent_database\s*\(\s*\)\s*"
                        r"(?:<>|!=|IS\s+DISTINCT\s+FROM)\s*)"
                        r"'shipsense360'",
                        lambda match: (
                            match.group(1)
                            + f"'{test_database}'"
                        ),
                        script,
                        flags=re.IGNORECASE,
                    )

                    if (
                        name == SCHEMA_FILES[0]
                        and guard_count == 0
                    ):
                        raise RuntimeError(
                            "Expected database guard was not found."
                        )

                    print(
                        f"Initializing {name}: "
                        f"{guard_count} database guard(s) adapted."
                    )

                    setup.execute(test_script)

                    if (
                        setup.info.transaction_status
                        != TransactionStatus.IDLE
                    ):
                        raise RuntimeError(
                            f"Unfinished transaction in {name}."
                        )

            # Validate the warehouse after all scripts have finished.
            with closing(connect_test()) as connection:

                ensure_initial_warehouse_state(connection)

                for table in (
                    "audit.etl_batch",
                    "staging.dataco_raw",
                    "warehouse.fact_order_fulfillment",
                    "warehouse.fact_order_item",
                ):
                    schema, relation = table.split(".")

                    count = connection.execute(
                        sql.SQL(
                            "SELECT COUNT(*) FROM {}.{}"
                        ).format(
                            sql.Identifier(schema),
                            sql.Identifier(relation),
                        )
                    ).fetchone()[0]

                    if count != 0:
                        raise RuntimeError(
                            f"Expected empty test table: {table}"
                        )

                connection.rollback()

            print("Isolated warehouse initialization: PASS")

            # Provide the connection factory to the test functions.
            yield connect_test

        finally:

            # Never remove the original project database.
            if not re.fullmatch(
                TEST_DATABASE_PATTERN,
                test_database,
            ):
                raise RuntimeError(
                    "Unsafe test database cleanup rejected."
                )

            admin.execute(
                sql.SQL("DROP DATABASE {}").format(
                    sql.Identifier(test_database)
                )
            )

            print(
                f"\nIsolated database removed: {test_database}"
            )
