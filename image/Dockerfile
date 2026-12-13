FROM apache/airflow:3.4.0
COPY --chown=airflow:0 image/ui/ /home/airflow/.local/lib/python3.13/site-packages/airflow/ui/dist/
COPY --chown=airflow:0 image/airflow_local_settings.py /opt/airflow/config/
COPY --chown=airflow:0 dags/ /opt/airflow/dags/
