"""
Agent bootstrap utilities for memory_system.
"""
import os

from .sqlite_backend import SqliteBackend
from .memory_manager import MemoryManager


def init_memory(local_db_path: str = None, remote_db_path: str = None) -> MemoryManager:
    """
    Initialize and return a MemoryManager with local and optional remote backends.

    - local_db_path: path to the local SQLite DB (default: ~/.local/share/assistant_memory/memory.db)
    - remote_db_path: path to the remote SQLite DB (default: /mnt/mycloud-codex/assistant_memory/memory.db)
    """
    if local_db_path is None:
        local_db_path = os.path.expanduser("~/.local/share/assistant_memory/memory.db")
    if remote_db_path is None:
        candidate = os.path.expanduser("/mnt/mycloud-codex/assistant_memory/memory.db")
        remote_db_path = candidate if os.path.exists(candidate) else None

    local_backend = SqliteBackend(local_db_path)
    remote_backend = SqliteBackend(remote_db_path) if remote_db_path else None

    return MemoryManager(local_backend=local_backend, remote_backend=remote_backend)
