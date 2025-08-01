"""
Abstract backend interface for AI assistant memory.
"""
from abc import ABC, abstractmethod

class Backend(ABC):
    @abstractmethod
    def init(self):
        """Initialize the backend (e.g., create tables or files)."""
        pass

    @abstractmethod
    def set(self, namespace: str, key: str, value):
        """Store a JSON-serializable value under a namespace and key."""
        pass

    @abstractmethod
    def get(self, namespace: str, key: str):
        """Retrieve a value by namespace and key."""
        pass

    @abstractmethod
    def delete(self, namespace: str, key: str):
        """Remove a stored value."""
        pass

    @abstractmethod
    def scan(self, namespace: str):
        """Yield all (key, value) pairs in a namespace."""
        pass
