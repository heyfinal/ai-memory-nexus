"""
MemoryManager orchestrates local and optional remote backends.
"""
from .backend import Backend

class MemoryManager:
    """High-level memory interface combining multiple backends."""

    def __init__(
        self,
        local_backend: Backend,
        remote_backend: Backend = None,
    ):
        self.local = local_backend
        self.remote = remote_backend
        self.local.init()
        if self.remote:
            self.remote.init()

    def set(self, namespace: str, key: str, value):
        """Write to local and optionally replicate to remote."""
        self.local.set(namespace, key, value)
        if self.remote:
            self.remote.set(namespace, key, value)

    def get(self, namespace: str, key: str):
        """Read from local or fallback to remote."""
        val = self.local.get(namespace, key)
        if val is None and self.remote:
            val = self.remote.get(namespace, key)
        return val

    def delete(self, namespace: str, key: str):
        """Remove a key from both local and remote."""
        self.local.delete(namespace, key)
        if self.remote:
            self.remote.delete(namespace, key)

    def scan(self, namespace: str):
        """Iterate all key/value pairs in a namespace (deduplicated)."""
        seen = set()
        for key, val in self.local.scan(namespace):
            seen.add(key)
            yield key, val
        if self.remote:
            for key, val in self.remote.scan(namespace):
                if key not in seen:
                    yield key, val

    def log_conversation(self, session: str, messages):
        """Log conversation messages for a session."""
        self.local.log_conversation(session, messages)
        if self.remote:
            self.remote.log_conversation(session, messages)

    def log_research(self, session: str, data):
        """Log research data for a session."""
        self.local.log_research(session, data)
        if self.remote:
            self.remote.log_research(session, data)

    def log_task(self, session: str, data):
        """Log a task entry for a session."""
        self.local.log_task(session, data)
        if self.remote:
            self.remote.log_task(session, data)

    def cleanup(self, days: int = 30):
        """Purge session logs older than the given number of days."""
        self.local.purge_logs(days)
        if self.remote:
            self.remote.purge_logs(days)
