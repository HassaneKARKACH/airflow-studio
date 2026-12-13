import logging

import yaml
from airflow.api_fastapi.common.types import UIAlert

log = logging.getLogger(__name__)


class Alerts(list):
    def __iter__(self):
        try:
            with open("/opt/airflow/alerts/alerts.yaml", encoding="utf-8") as f:
                alerts = yaml.safe_load(f) or []
        except (OSError, yaml.YAMLError) as e:
            log.warning("alerts.yaml not read: %s", e)
            return
        if not isinstance(alerts, list):
            log.warning("alerts.yaml is not a list")
            return
        # A bad entry is skipped: the home page needs this endpoint to load.
        for alert in alerts:
            try:
                yield UIAlert(text=alert["message"], category=alert["category"])
            except (KeyError, TypeError, ValueError) as e:
                log.warning("alert skipped: %r (%s)", alert, e)


DASHBOARD_UIALERTS = Alerts()
