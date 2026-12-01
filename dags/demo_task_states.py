"""Demo DAG that shows four task states side by side in the grid view."""

import time

from airflow.sdk import DAG, task
from airflow.sdk.exceptions import AirflowSkipException

with DAG(
    "demo_task_states",
    schedule=None,
    is_paused_upon_creation=False,
    # A retry would show "up for retry" instead of "failed".
    default_args={"retries": 0},
):

    @task
    def succeeds():
        print("Done.")

    @task
    def fails():
        raise RuntimeError("Failing on purpose.")

    @task
    def skips():
        raise AirflowSkipException("Skipping on purpose.")

    @task
    def runs():
        # Long enough to take screenshots while the task is still running.
        time.sleep(15 * 60)

    succeeds()
    fails()
    skips()
    runs()
