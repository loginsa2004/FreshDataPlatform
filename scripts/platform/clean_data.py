#!/usr/bin/env python3
"""Safely clean explicitly approved local data and MinIO buckets.

Destructive cleanup is disabled by default. Set ALLOW_LOCAL_DATA_CLEANUP=true
to remove the repository data/ directory contents. MinIO cleanup additionally
requires ALLOW_MINIO_BUCKET_CLEANUP=true and an explicit comma-separated
MINIO_CLEANUP_BUCKETS allow-list. The script never empties every bucket.
"""
from __future__ import annotations

import os
import shutil
from pathlib import Path



def _enabled(name: str) -> bool:
    return os.getenv(name, "").strip().lower() in {"1", "true", "yes"}


def clean_minio() -> None:
    """Empty only explicitly allow-listed MinIO buckets."""
    if not _enabled("ALLOW_MINIO_BUCKET_CLEANUP"):
        print("MinIO cleanup skipped; ALLOW_MINIO_BUCKET_CLEANUP is not true.")
        return

    bucket_names = [
        name.strip()
        for name in os.getenv("MINIO_CLEANUP_BUCKETS", "").split(",")
        if name.strip()
    ]
    if not bucket_names:
        raise RuntimeError(
            "MinIO cleanup requires an explicit MINIO_CLEANUP_BUCKETS allow-list."
        )

    endpoint = os.getenv("MINIO_ENDPOINT", "http://localhost:9000")
    access_key = os.getenv("MINIO_ACCESS_KEY", "").strip()
    secret_key = os.getenv("MINIO_SECRET_KEY", "")
    if not access_key or not secret_key:
        raise RuntimeError(
            "MinIO cleanup requires MINIO_ACCESS_KEY and MINIO_SECRET_KEY."
        )

    verify_ssl = not os.getenv("MINIO_VERIFY_SSL", "true").strip().lower() in {
        "0", "false", "no"
    }
    import boto3

    s3 = boto3.resource(
        "s3",
        endpoint_url=endpoint,
        aws_access_key_id=access_key,
        aws_secret_access_key=secret_key,
        verify=verify_ssl,
    )

    available = {bucket.name for bucket in s3.buckets.all()}
    missing = sorted(set(bucket_names) - available)
    if missing:
        raise RuntimeError(
            "Refusing MinIO cleanup; allow-listed buckets do not exist: "
            + ", ".join(missing)
        )

    for bucket_name in bucket_names:
        print("Emptying explicitly approved MinIO bucket: {}".format(bucket_name))
        s3.Bucket(bucket_name).objects.all().delete()
    print("Approved MinIO bucket cleanup completed.")


def clean_local_data() -> None:
    """Remove repository-local data only after explicit opt-in."""
    if not _enabled("ALLOW_LOCAL_DATA_CLEANUP"):
        print("Local data cleanup skipped; ALLOW_LOCAL_DATA_CLEANUP is not true.")
        return

    project_root = Path(__file__).resolve().parents[2]
    data_path = project_root / "data"
    if data_path.is_symlink():
        raise RuntimeError("Refusing to clean data/: the path is a symbolic link.")
    data_dir = data_path.resolve()
    if data_dir != data_path or data_dir == project_root or data_dir.parent != project_root:
        raise RuntimeError("Local cleanup path safety check failed.")

    if not data_dir.exists():
        print("Data directory does not exist: {}".format(data_dir))
        return

    removed = 0
    for item in data_dir.iterdir():
        if item.name == ".gitkeep":
            continue
        if item.is_symlink():
            item.unlink()
        elif item.is_dir():
            shutil.rmtree(item)
        else:
            item.unlink()
        removed += 1
        print("Deleted: {}".format(item.name))
    print("Local cleanup completed. {} top-level items removed.".format(removed))


def clean_data() -> None:
    clean_local_data()
    clean_minio()


if __name__ == "__main__":
    confirmation = input(
        "Run only the destructive cleanup operations explicitly enabled by "
        "environment variables? (y/N): "
    )
    if confirmation.strip().lower() == "y":
        clean_data()
    else:
        print("Operation cancelled.")
