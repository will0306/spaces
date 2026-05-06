from __future__ import annotations

import os
import sys
import tarfile
from pathlib import Path

from huggingface_hub import HfApi, hf_hub_download

api = HfApi()
repo_id = os.getenv("HF_DATASET")
token = os.getenv("HF_TOKEN")
filename = os.getenv("HF_BACKUP_FILENAME", "latest_backup.tar.gz")

PATHS_TO_SYNC = [
    "/root/.hermes",
    "/root/.pm2/dump.pm2",
    "/root/hermes-web-ui",
]
EXTRACT_ROOT = Path("/")


def iter_existing_paths():
    for raw_path in PATHS_TO_SYNC:
        path = Path(raw_path)
        if path.exists():
            yield path
        else:
            print(f"Skip Missing Path: {path}")

def is_within_directory(directory: Path, target: Path) -> bool:
    try:
        target.relative_to(directory)
        return True
    except ValueError:
        return False


def safe_extract(tar: tarfile.TarFile, destination: Path) -> None:
    destination = destination.resolve()
    for member in tar.getmembers():
        member_path = destination / member.name
        if not is_within_directory(destination, member_path.resolve()):
            raise ValueError(f"Unsafe archive member: {member.name}")
    tar.extractall(path=destination)

def backup():
    try:
        if not repo_id or not token:
            print("Skip Backup: HF_DATASET or HF_TOKEN not set")
            return

        print(f"Creating archive {filename}...")
        with tarfile.open(filename, "w:gz") as tar:
            for path in iter_existing_paths():
                arcname = str(path).lstrip("/")
                print(f"Adding {path} -> {arcname}")
                tar.add(path, arcname=arcname)

        print(f"Uploading {filename} to {repo_id}...")
        api.upload_file(
            path_or_fileobj=filename,
            path_in_repo=filename,
            repo_id=repo_id,
            repo_type="dataset",
            token=token,
        )
        print(f"Backup {filename} Success (Overwritten).")
    except Exception as e:
        print(f"Backup Error: {e}")


def restore():
    try:
        if not repo_id or not token:
            print("Skip Restore: HF_DATASET or HF_TOKEN not set")
            return

        print(f"Downloading {filename} from {repo_id}...")
        archive_path = hf_hub_download(
            repo_id=repo_id,
            filename=filename,
            repo_type="dataset",
            token=token,
        )

        print(f"Extracting {archive_path} to {EXTRACT_ROOT} ...")
        with tarfile.open(archive_path, "r:gz") as tar:
            safe_extract(tar, EXTRACT_ROOT)
        print(f"Success: Restored from {filename}")
        return True
    except Exception as e:
        print(f"Restore Note: No existing backup found or error: {e}")


if __name__ == "__main__":
    if len(sys.argv) > 1 and sys.argv[1] == "backup":
        backup()
    else:
        restore()
