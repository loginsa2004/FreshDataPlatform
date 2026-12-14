from __future__ import annotations

import pytest

from scripts.platform.clean_data import clean_local_data, clean_minio
from scripts.warehouse.apply_warehouse_security import _required_env


def test_local_cleanup_is_disabled_by_default(monkeypatch):
    monkeypatch.delenv("ALLOW_LOCAL_DATA_CLEANUP", raising=False)
    # Must return without touching the repository data directory.
    clean_local_data()


def test_minio_cleanup_is_disabled_by_default(monkeypatch):
    monkeypatch.delenv("ALLOW_MINIO_BUCKET_CLEANUP", raising=False)
    monkeypatch.delenv("MINIO_ACCESS_KEY", raising=False)
    monkeypatch.delenv("MINIO_SECRET_KEY", raising=False)
    monkeypatch.delenv("MINIO_CLEANUP_BUCKETS", raising=False)
    # Must not connect to MinIO or delete any bucket.
    clean_minio()


def test_minio_cleanup_requires_explicit_bucket_allowlist(monkeypatch):
    monkeypatch.setenv("ALLOW_MINIO_BUCKET_CLEANUP", "true")
    monkeypatch.delenv("MINIO_CLEANUP_BUCKETS", raising=False)
    with pytest.raises(RuntimeError, match="MINIO_CLEANUP_BUCKETS"):
        clean_minio()


def test_warehouse_security_requires_explicit_user(monkeypatch):
    monkeypatch.delenv("WAREHOUSE_USER", raising=False)
    with pytest.raises(RuntimeError, match="WAREHOUSE_USER"):
        _required_env("WAREHOUSE_USER")


def test_warehouse_security_requires_explicit_password(monkeypatch):
    monkeypatch.delenv("WAREHOUSE_PASSWORD", raising=False)
    with pytest.raises(RuntimeError, match="WAREHOUSE_PASSWORD"):
        _required_env("WAREHOUSE_PASSWORD")
