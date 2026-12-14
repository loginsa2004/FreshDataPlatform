"""Optional Airbyte sync task for the unified data platform.

The DAG is deliberately unscheduled. Configure the Airbyte endpoint, application
credentials, and a real connection ID before triggering it manually.
"""
from datetime import datetime, timezone
import logging
import os
import time

import requests
from airflow import DAG
from airflow.exceptions import AirflowException
from airflow.operators.python import PythonOperator


log = logging.getLogger(__name__)


def trigger_and_wait_for_sync():
    base_url = os.getenv("AIRBYTE_API_BASE_URL", "").strip().rstrip("/")
    connection_id = os.getenv("AIRBYTE_CONNECTION_ID", "").strip()
    client_id = os.getenv("AIRBYTE_CLIENT_ID", "").strip()
    client_secret = os.getenv("AIRBYTE_CLIENT_SECRET", "")
    if not all((base_url, connection_id, client_id, client_secret)):
        raise AirflowException(
            "Airbyte is not configured. Set AIRBYTE_API_BASE_URL, "
            "AIRBYTE_CONNECTION_ID, AIRBYTE_CLIENT_ID and AIRBYTE_CLIENT_SECRET."
        )

    poll_interval = max(5, int(os.getenv("AIRBYTE_POLL_INTERVAL_SECONDS", "15")))
    timeout_seconds = max(60, int(os.getenv("AIRBYTE_SYNC_TIMEOUT_SECONDS", "10800")))
    session = requests.Session()
    token = None

    def refresh_token():
        response = session.post(
            base_url + "/applications/token",
            json={
                "client_id": client_id,
                "client_secret": client_secret,
                "grant-type": "client_credentials",
            },
            headers={"Accept": "application/json"},
            timeout=(10, 30),
        )
        response.raise_for_status()
        payload = response.json()
        access_token = payload.get("access_token")
        if not access_token:
            raise AirflowException("Airbyte token endpoint returned no access_token.")
        return access_token

    def api_request(method, path, **kwargs):
        nonlocal token
        if not token:
            token = refresh_token()
        headers = dict(kwargs.pop("headers", {}))
        headers["Authorization"] = "Bearer " + token
        headers["Accept"] = "application/json"
        response = session.request(
            method, base_url + path, headers=headers, timeout=(10, 60), **kwargs
        )
        if response.status_code == 401:
            token = refresh_token()
            headers["Authorization"] = "Bearer " + token
            response = session.request(
                method, base_url + path, headers=headers, timeout=(10, 60), **kwargs
            )
        response.raise_for_status()
        return response.json()

    def cancel_job(job_id):
        if not token:
            return
        headers = {"Authorization": "Bearer " + token, "Accept": "application/json"}
        response = session.delete(
            base_url + "/jobs/" + str(job_id),
            headers=headers,
            timeout=(10, 30),
        )
        if response.status_code == 401:
            refreshed = refresh_token()
            headers["Authorization"] = "Bearer " + refreshed
            response = session.delete(
                base_url + "/jobs/" + str(job_id),
                headers=headers,
                timeout=(10, 30),
            )
        response.raise_for_status()

    job = api_request(
        "POST",
        "/jobs",
        json={"connectionId": connection_id, "jobType": "sync"},
    )
    job_id = job.get("jobId", job.get("id"))
    if job_id is None:
        raise AirflowException("Airbyte did not return a jobId/id for the sync.")
    started = time.monotonic()

    while time.monotonic() - started < timeout_seconds:
        state = api_request("GET", "/jobs/" + str(job_id))
        status = str(state.get("status", "")).lower()
        if status == "succeeded":
            return {"airbyte_job_id": str(job_id), "status": status}
        if status in ("failed", "error", "cancelled"):
            raise AirflowException(
                "Airbyte sync job {} finished with status {}.".format(job_id, status)
            )
        if status not in ("pending", "queued", "running", "incomplete"):
            raise AirflowException(
                "Airbyte sync job {} returned unknown status {!r}.".format(job_id, status)
            )
        time.sleep(poll_interval)

    try:
        cancel_job(job_id)
    except requests.RequestException as exc:
        log.warning(
            "Could not cancel timed-out Airbyte job %s (%s).",
            job_id,
            type(exc).__name__,
        )
    raise AirflowException(
        "Airbyte sync job {} exceeded timeout of {} seconds.".format(job_id, timeout_seconds)
    )


with DAG(
    dag_id="airbyte_sync_on_demand",
    description="Trigger and monitor one configured Airbyte connection; disabled until configured.",
    start_date=datetime(2024, 1, 1, tzinfo=timezone.utc),
    schedule_interval=None,
    catchup=False,
    max_active_runs=1,
    tags=["airbyte", "ingestion", "integration"],
) as dag:
    PythonOperator(
        task_id="trigger_and_wait_for_airbyte_sync",
        python_callable=trigger_and_wait_for_sync,
        retries=0,
    )
