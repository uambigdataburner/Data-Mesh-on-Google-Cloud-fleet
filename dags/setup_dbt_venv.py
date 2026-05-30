from datetime import datetime
from airflow import DAG
from airflow.operators.bash import BashOperator

with DAG(
    "setup_dbt_venv",
    start_date=datetime(2026, 1, 1),
    schedule=None,
    catchup=False,
) as dag:
    BashOperator(
        task_id="install_dbt",
        bash_command="""
set -e
echo "=== Cleaning old venv ==="
rm -rf /home/airflow/dbt_venv
echo "=== Creating venv ==="
python3 -m venv /home/airflow/dbt_venv
echo "=== Installing dbt-bigquery (this may take 3-5 min) ==="
/home/airflow/dbt_venv/bin/pip install --quiet --upgrade pip
/home/airflow/dbt_venv/bin/pip install --quiet dbt-bigquery==1.11.1
echo "=== Verifying installation ==="
/home/airflow/dbt_venv/bin/dbt --version
echo "=== Done ==="
        """,
        execution_timeout=None,  # nie ograniczaj
    )