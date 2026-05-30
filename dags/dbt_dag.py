from datetime import datetime
from pathlib import Path

from cosmos import DbtDag, ProjectConfig, ProfileConfig, ExecutionConfig, ExecutionMode, RenderConfig, LoadMode

DBT_PROJECT_PATH = Path("/home/airflow/gcs/dags/fleet_domain")

profile_config = ProfileConfig(
    profile_name="fleet_domain",
    target_name="dev",
    profiles_yml_filepath=DBT_PROJECT_PATH / "profiles.yml",
)

dbt_dag = DbtDag(
    project_config=ProjectConfig(
        DBT_PROJECT_PATH,
        manifest_path=DBT_PROJECT_PATH / "target" / "manifest.json",
    ),
    profile_config=profile_config,
    execution_config=ExecutionConfig(
        execution_mode=ExecutionMode.VIRTUALENV,
        virtualenv_dir=Path("/home/airflow/dbt_venv"),
    ),
    render_config=RenderConfig(load_method=LoadMode.DBT_MANIFEST),
    operator_args={
        "py_system_site_packages": False,
        "py_requirements": ["dbt-bigquery==1.11.1"],
        "install_deps": True,
    },
    schedule=None,
    start_date=datetime(2026, 1, 1),
    catchup=False,
    dag_id="fleet_domain_dbt",
)