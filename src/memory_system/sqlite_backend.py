"""
SQLite3 backend implementation using JSON1 extension.
"""
import json
import os
import sqlite3
import threading

from .backend import Backend

class SqliteBackend(Backend):
    """SQLite-based implementation of the memory Backend interface."""

    def __init__(self, db_path: str):
        self.db_path = os.path.expanduser(db_path)
        self._lock = threading.RLock()
        self._conn = None

    def init(self):
        """Initialize the SQLite database and tables."""
        with self._lock:
            os.makedirs(os.path.dirname(self.db_path), exist_ok=True)
            self._conn = sqlite3.connect(self.db_path, check_same_thread=False)
            self._conn.execute("PRAGMA journal_mode=WAL;")
            self._conn.execute("PRAGMA foreign_keys=ON;")
            self._conn.execute(
                """
                CREATE TABLE IF NOT EXISTS kv_store (
                    namespace TEXT,
                    key TEXT,
                    value JSON,
                    PRIMARY KEY(namespace, key)
                ) WITHOUT ROWID;
                """
            )
            self._conn.commit()

        # Create tables for session logs
        with self._lock:
            self._conn.execute(
                '''
                CREATE TABLE IF NOT EXISTS conversation_logs (
                    session TEXT,
                    ts     DATETIME DEFAULT CURRENT_TIMESTAMP,
                    data   JSON
                );
                '''
            )
            self._conn.execute(
                '''
                CREATE TABLE IF NOT EXISTS research_logs (
                    session TEXT,
                    ts     DATETIME DEFAULT CURRENT_TIMESTAMP,
                    data   JSON
                );
                '''
            )
            self._conn.execute(
                '''
                CREATE TABLE IF NOT EXISTS task_logs (
                    session TEXT,
                    ts     DATETIME DEFAULT CURRENT_TIMESTAMP,
                    data   JSON
                );
                '''
            )
            self._conn.commit()

    def set(self, namespace: str, key: str, value):
        payload = json.dumps(value)
        with self._lock:
            cursor = self._conn.cursor()
            cursor.execute(
                "INSERT INTO kv_store(namespace, key, value) VALUES(?, ?, json(?)) \
                 ON CONFLICT(namespace, key) DO UPDATE SET value=json(?)",
                (namespace, key, payload, payload),
            )
            self._conn.commit()

    def get(self, namespace: str, key: str):
        with self._lock:
            cursor = self._conn.cursor()
            cursor.execute(
                "SELECT json_extract(value, '$') FROM kv_store WHERE namespace=? AND key=?",
                (namespace, key),
            )
            row = cursor.fetchone()
            # json_extract returns native types, so return directly
            return row[0] if row else None

    def delete(self, namespace: str, key: str):
        with self._lock:
            self._conn.execute(
                "DELETE FROM kv_store WHERE namespace=? AND key=?",
                (namespace, key),
            )
            self._conn.commit()

    def scan(self, namespace: str):
        with self._lock:
            cursor = self._conn.cursor()
            cursor.execute(
                "SELECT key, json_extract(value, '$') FROM kv_store WHERE namespace=?",
                (namespace,),
            )
            for key, raw in cursor.fetchall():
                # raw is native JSON type from SQLite (TEXT/INTEGER/etc)
                yield key, raw

    # Session logging methods
    def log_conversation(self, session: str, messages):
        payload = json.dumps(messages)
        with self._lock:
            self._conn.execute(
                'INSERT INTO conversation_logs(session,data) VALUES(?, json(?));',
                (session, payload),
            )
            self._conn.commit()

    def log_research(self, session: str, data):
        payload = json.dumps(data)
        with self._lock:
            self._conn.execute(
                'INSERT INTO research_logs(session,data) VALUES(?, json(?));',
                (session, payload),
            )
            self._conn.commit()

    def log_task(self, session: str, data):
        payload = json.dumps(data)
        with self._lock:
            self._conn.execute(
                'INSERT INTO task_logs(session,data) VALUES(?, json(?));',
                (session, payload),
            )
            self._conn.commit()

    def purge_logs(self, older_than_days: int):
        """Delete log entries older than given number of days."""
        cutoff = f"datetime('now', '-{older_than_days} days')"
        with self._lock:
            for tbl in ('conversation_logs', 'research_logs', 'task_logs'):
                self._conn.execute(
                    f"DELETE FROM {tbl} WHERE ts < {cutoff};"
                )
            self._conn.commit()
