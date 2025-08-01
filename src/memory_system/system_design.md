# Hybrid Local/Cloud Memory System Design

This document describes a modern, efficient memory system for AI assistants (e.g., ChatGPT and Claude-code)
running on Kali Linux and macOS, with hybrid storage between local disk (for fast access) and a NAS
(Western Digital My Cloud 5) for large/cold storage.

## 1. Goals and Requirements

- **Hybrid storage**: split between fast local access (active working memory)
  and a remote NAS (WD My Cloud 5) for bulk/cold data.
- **Compatibility**: works on Kali Linux and macOS using standard Python and system tools.
- **Backend**: SQLite database with JSON1 support for structured data, full-text search,
  and ACID guarantees.
- **Namespaces**: separate logical stores for preferences, directives, conversations, research,
  tasks, and shared knowledge.
- **Sync strategy**: write-through to local DB, and asynchronous or on-demand backup to NAS mount.

## 2. Storage Layout

### Local (fast access)

```
~/.local/share/assistant_memory/
├── memory.db           # Primary SQLite file (active working memory)
├── backups/            # Timestamped backups of local DB before sync
└── logs/               # Optional plain-text logs or debug output
```

### Remote NAS (bulk/cold storage)

Mounted at `/mnt/mycloud-codex` (share name: `codex`). The NAS holds:

```
/mnt/mycloud-codex/assistant_memory/
├── archives/           # Archived sessions and research JSON blobs
├── shared_knowledge/   # Code libraries, persona definitions, core directives
└── memory.db           # Mirror copy of local DB (optional periodic sync)
```

> **Mounting the NAS share `codex`**
>
> ```bash
> # On Kali or macOS (SMB/CIFS must be enabled on NAS)
> mkdir -p /mnt/mycloud-codex
> sudo mount -t cifs \
>   //192.168.1.137/codex /mnt/mycloud-codex \
>   -o username=codex,password='Tiny2026$',vers=3.0,uid=$(id -u),gid=$(id -g),_netdev
> ```

## 3. Backend Architecture

We provide a Python package `memory_system` with these components:

| Module               | Responsibility                                        |
|----------------------|-------------------------------------------------------|
| `backend.py`         | Abstract `Backend` interface (get/set/scan ops)       |
| `sqlite_backend.py`  | `SqliteBackend` implementing `Backend` via SQLite     |
| `memory_manager.py`  | `MemoryManager` combining local + optional remote     |
| `cli.py`             | CLI for ad-hoc inspect / backup / archive             |

## 4. Data Model and Namespaces

- **Key-Value store**: JSON-serializable values in `preferences` and `directives`.
- **Logs**: append-only tables for `conversations`, `research`, `tasks` with timestamps.
- **Shared Knowledge**: external to DB, under NAS `shared_knowledge/`, version-controlled via git.

## 5. Sync and Archive Workflow

1. All writes go to local DB (`memory.db`).
2. On-demand or scheduled CLI runs:
   ```bash
   memory-system backup --remote-db /mnt/mycloud-codex/assistant_memory/memory.db
   memory-system archive-session --session-id 20250730T201845 \
       --out-dir /mnt/mycloud-codex/assistant_memory/archives/
   ```
3. Long-term assets (persona JSONs, code snippets) live under NAS and are pulled on startup if missing locally.
4. Use `memory-system cleanup --days N` to purge logs older than N days and keep the DB lean.

## 6. Next Steps

1. Scaffold Python package and implement `SqliteBackend` and `MemoryManager` (done).
2. Wire up CLI commands for namespace listing, inspection, backup, archive, and cleanup (done).
3. Integrate into your agent bootstrap via `memory_system.bootstrap.init_memory`:
   ```python
   from memory_system.bootstrap import init_memory

   # at startup:
   mm = init_memory()
   # then use mm.get()/mm.set() in your agent code
   ```
5. Optionally add FastAPI wrapper for remote HTTP access with token auth.
