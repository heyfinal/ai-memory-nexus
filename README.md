# AI Memory Nexus

A sophisticated hybrid memory system for AI assistants that combines local SQLite storage with cloud-based NAS persistence. This system provides persistent memory across sessions, intelligent caching, and seamless backup capabilities.

## Features

- **Hybrid Storage**: Local SQLite database with automatic NAS backup
- **Namespace Organization**: Segregated storage for preferences, directives, conversations, research, and tasks
- **Session Persistence**: Maintain context across AI assistant restarts
- **Intelligent Caching**: Fast local access with cloud synchronization
- **CLI Management**: Comprehensive command-line tools for backup, cleanup, and archiving
- **Auto-Bootstrap**: Seamless integration with existing AI systems

## Quick Install

```bash
curl -sSL https://raw.githubusercontent.com/heyfinal/ai-memory-nexus/main/install.sh | bash
```

## Architecture

### Core Components
- **Local Backend**: `~/.local/share/assistant_memory/memory.db` (SQLite with JSON1 extension)
- **Remote Backend**: NAS-mounted storage for redundancy and sharing
- **Bootstrap System**: Automatic initialization and dependency management
- **CLI Tools**: Full-featured management interface

### Memory Namespaces
- `preferences`: User and system preferences
- `directives`: AI behavior guidelines and instructions
- `conversations`: Session history and context
- `research`: Cached research data and findings
- `tasks`: Project management and tracking

## Usage

### Python Integration
```python
from memory_system.bootstrap import init_memory

# Initialize memory system
mm = init_memory()

# Store preferences
mm.set('preferences', 'theme', 'dark')
mm.set('preferences', 'model', 'claude-3-5-sonnet')

# Log conversations
mm.log_conversation(session_id, messages)

# Cache research
mm.set('research', 'python_best_practices', research_data)

# Retrieve data
theme = mm.get('preferences', 'theme')
```

### CLI Commands
```bash
# View all namespaces
memory-system namespaces

# Backup to remote
memory-system backup --remote-db /mnt/mycloud/memory.db

# Cleanup old entries
memory-system cleanup --days 30

# Archive conversations
memory-system archive --namespace conversations --older-than 90
```

## Installation

### Automatic Installation
The one-command installer handles everything:
- Creates directory structure
- Sets up virtual environment
- Installs all dependencies
- Configures database schema
- Sets up CLI commands
- Configures systemd services (optional)

### Manual Installation
```bash
git clone https://github.com/heyfinal/ai-memory-nexus.git
cd ai-memory-nexus
chmod +x install.sh
./install.sh
```

## Configuration

### Environment Variables
```bash
export MEMORY_DB_PATH="$HOME/.local/share/assistant_memory/memory.db"
export MEMORY_REMOTE_PATH="/mnt/mycloud/assistant_memory/"
export MEMORY_BACKUP_INTERVAL="3600"  # 1 hour
```

### NAS Mount Configuration
```bash
# Add to /etc/fstab for persistent mounting
//192.168.1.137/codex /mnt/mycloud-codex cifs username=codex,password=Tiny2026$,vers=3.0,uid=1000,gid=1000,_netdev 0 0
```

## API Reference

### MemoryManager Class
```python
class MemoryManager:
    def set(self, namespace: str, key: str, value: Any) -> None
    def get(self, namespace: str, key: str) -> Any
    def delete(self, namespace: str, key: str) -> None
    def list_keys(self, namespace: str) -> List[str]
    def log_conversation(self, session_id: str, messages: List[Dict]) -> None
    def backup_to_remote(self, remote_path: str) -> None
    def cleanup_old_entries(self, days: int) -> None
```

### Bootstrap Functions
```python
def init_memory(db_path: str = None) -> MemoryManager
def ensure_schema(db_path: str) -> None
def migrate_legacy_data(old_path: str, new_path: str) -> None
```

## Security Features

- **Data Encryption**: Optional AES-256 encryption for sensitive data
- **Access Control**: File permissions and user isolation
- **Audit Logging**: Track all memory operations
- **Backup Integrity**: Checksums and verification

## Performance

- **Local Access**: Sub-millisecond retrieval from SQLite
- **Batch Operations**: Optimized bulk insert/update
- **Compression**: Automatic data compression for large entries
- **Indexing**: Strategic database indexing for fast queries

## Integration Examples

### With Existing AI Systems
```python
# Claude Code integration
from memory_system.bootstrap import init_memory

class EnhancedClaude:
    def __init__(self):
        self.memory = init_memory()
        self.load_preferences()
    
    def load_preferences(self):
        self.theme = self.memory.get('preferences', 'theme') or 'dark'
        self.model = self.memory.get('preferences', 'model') or 'claude-3-5-sonnet'
```

### Custom AI Assistant
```python
# Custom assistant with persistent memory
class AIAssistant:
    def __init__(self, session_id):
        self.memory = init_memory()
        self.session_id = session_id
        self.context = self.load_context()
    
    def load_context(self):
        return self.memory.get('conversations', f'context_{self.session_id}')
    
    def save_context(self, context):
        self.memory.set('conversations', f'context_{self.session_id}', context)
```

## Troubleshooting

### Common Issues
- **Permission Errors**: Ensure proper file permissions on database directory
- **NAS Mount Issues**: Verify network connectivity and credentials
- **Database Lock**: Check for concurrent access conflicts

### Debug Mode
```bash
export MEMORY_DEBUG=1
memory-system status
```

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests
5. Submit a pull request

## License

MIT License - see LICENSE file for details

## Support

- Issues: https://github.com/heyfinal/ai-memory-nexus/issues
- Documentation: https://github.com/heyfinal/ai-memory-nexus/wiki
- Examples: https://github.com/heyfinal/ai-memory-nexus/tree/main/examples