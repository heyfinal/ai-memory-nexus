#!/usr/bin/env python3

# ASCII Banner
BANNER = '''
        _____.___.                   __________            __  .__  
        \__  |   | ____  __ _______  \______   \__ __   __| _/|  | 
         /   |   |/  _ \|  |  \_  _ \  |    |  _/  |  \ / __ | |  | 
         \____   (  <_> )  |  /|  | \/ |    |   \  |  // /_/ | |__|  
         / ______|\_____/__/|_|__|    |______  /____/ \_____ |_____| 
         \/                                  \/              \/      
                              Memory Nexus CLI                       
'''

"""
CLI tools for memory_system: inspect, backup, and archive.
"""
import argparse
import os
import shutil
import sys

def show_banner():
    """Show ASCII banner for CLI commands"""
    if '--help' not in sys.argv and len(sys.argv) > 1:
        print(BANNER)

def parse_args():
    p = argparse.ArgumentParser(
        prog="memory-system", description="Manage AI assistant memory stores"
    )
    p.add_argument(
        "--local-db",
        default="~/.local/share/assistant_memory/memory.db",
        help="Local memory DB file",
    )
    sub = p.add_subparsers(dest="command", required=True)

    ins = sub.add_parser("inspect", help="List keys/values in a namespace")
    ins.add_argument("namespace", help="Namespace to inspect (e.g. preferences)")

    sub.add_parser("namespaces", help="List all existing namespaces")

    bkp = sub.add_parser("backup", help="Backup local DB to remote location")
    bkp.add_argument("--remote-db", required=True, help="Remote DB path (e.g. NAS mount)")

    arc = sub.add_parser(
        "archive-session", help="Archive a session directory to remote storage"
    )
    arc.add_argument(
        "--session-dir", required=True, help="Local session directory to archive"
    )
    arc.add_argument(
        "--out-dir", required=True, help="Remote archive output directory"
    )

    bkp = sub.add_parser("cleanup", help="Purge logs older than a number of days")
    bkp.add_argument("--days", type=int, default=30, help="Number of days to retain logs")
    return p.parse_args()

def main():
    show_banner()
    args = parse_args()
    local_db = os.path.expanduser(args.local_db)
    from .sqlite_backend import SqliteBackend

    backend = SqliteBackend(local_db)
    backend.init()

    # list namespaces
    if args.command == "namespaces":
        # scan table for distinct namespaces
        import sqlite3
        conn = sqlite3.connect(local_db)
        cur = conn.cursor()
        cur.execute("SELECT DISTINCT namespace FROM kv_store ORDER BY namespace")
        for (ns,) in cur.fetchall():
            print(ns)
        return

    if args.command == "inspect":
        for key, val in backend.scan(args.namespace):
            print(f"{key}: {val}")
        return

    if args.command == "backup":
        remote = os.path.expanduser(args.remote_db)
        os.makedirs(os.path.dirname(remote), exist_ok=True)
        print(f"Backing up local DB '{local_db}' to remote '{remote}'")
        shutil.copy2(local_db, remote)
        return

    if args.command == "archive-session":
        src = os.path.abspath(args.session_dir)
        dst_dir = os.path.abspath(args.out_dir)
        os.makedirs(dst_dir, exist_ok=True)
        dst = os.path.join(dst_dir, os.path.basename(src))
        print(f"Archiving session '{src}' to '{dst}'")
        shutil.copytree(src, dst)
        return

    if args.command == "cleanup":
        days = getattr(args, 'days', 30)
        from .bootstrap import init_memory

        mm = init_memory(args.local_db, None)
        print(f"Purging logs older than {days} days...")
        mm.cleanup(days)
        print("Cleanup complete.")
        return

if __name__ == "__main__":
    main()
