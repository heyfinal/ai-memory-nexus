                        ,,                         
              db        db  `7MMM.     ,MMF'       
             ;MM:             MMMb    dPMM         
            ,V^MM.    `7MM    M YM   ,M MM         
           ,M  `MM      MM    M  Mb  M' MM         
           AbmmmqMA     MM    M  YM.P'  MM         
          A'     VML    MM    M  `YM'   MM         
        .AMA.   .AMMA..JMML..JML. `'  .JMML.     
                                                
 :::.    :::..,::::::    .,::      .:...    ::: .::::::. 
 `;;;;,  `;;;;;;;''''    `;;;,  .,;; ;;     ;;;;;;`    ` 
   [[[[[. '[[ [[cccc       '[[,,[[' [['     [[['[==/[[[[,
   $$$ "Y$c$$ $$""""        Y$$$P   $$      $$$  '''    $
   888    Y88 888oo,__    oP"``"Yo, 88    .d888 88b    dP
   MMM     YM """"YUMMM,m"       "Mm,"YmmMMMM""  "YMmMY"

# AI Memory Nexus (AiM Nexus)

> **A sophisticated hybrid local/cloud memory system for AI assistants with persistent session management**

## 🧠 Overview

AiM Nexus is a production-ready memory management framework that provides AI assistants with persistent, write-through memory capabilities. It combines fast local SQLite storage with optional cloud backup, enabling true conversational continuity and learning across sessions.

## 🚀 Key Features

### 🎯 **Core Memory System**
- **Hybrid Storage**: Local SQLite + optional NAS/cloud backup
- **Write-Through Architecture**: All operations persist to both backends simultaneously  
- **Namespace Organization**: Structured storage for preferences, directives, conversations, research, and tasks
- **Session Logging**: Automatic conversation history and research note persistence
- **Bootstrap Integration**: Single `init_memory()` call initializes the complete system

### 🔧 **Advanced Capabilities**
- **Auto-Discovery**: Finds local/remote database paths automatically
- **Fallback Reads**: Local-first with remote fallback for missing data
- **JSON Support**: Native JSON1 extension for complex value storage
- **CLI Management**: Full command-line interface for memory operations
- **AI Assistant Wrappers**: Ready-to-use integration for Claude Code and CodexCLI

### 🛡️ **Enterprise Ready**
- **Multi-Backend Support**: SQLite, cloud storage, NAS integration
- **Error Handling**: Comprehensive exception handling and recovery
- **Performance Optimized**: Efficient indexing and query patterns
- **Cross-Platform**: Linux, macOS, Windows compatible

## 📋 Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                    AiM Nexus Architecture                       │
├─────────────────────────────────────────────────────────────────┤
│                                                                 │
│  🧠 Memory Manager (memory_manager.py)                         │
│     ├── Dual Backend Coordination                              │
│     ├── Write-Through Operations                               │
│     ├── Session Logging Methods                                │
│     └── Namespace Management                                   │
│                                                                 │
│  ⚡ Bootstrap System (bootstrap.py)                            │
│     ├── Auto-Detection & Initialization                        │
│     ├── NAS Integration Discovery                              │
│     └── Simple init_memory() Interface                         │
│                                                                 │
│  💾 Storage Backends                                           │
│     ├── SQLite Backend (sqlite_backend.py)                     │
│     │   ├── JSON1 Extension Support                            │
│     │   ├── Namespace Tables                                   │
│     │   └── Auto-Schema Creation                               │
│     └── Remote Backend (NAS/Cloud)                             │
│                                                                 │
│  🛠️ Management Tools                                           │
│     ├── CLI Interface (cli.py)                                 │
│     ├── AI Assistant Wrappers                                  │
│     └── Backup & Archive Tools                                 │
│                                                                 │
└─────────────────────────────────────────────────────────────────┘
```

## 🚀 Quick Start

### Installation

```bash
git clone https://github.com/heyfinal/ai-memory-nexus
cd ai-memory-nexus
pip install -e .
```

### Basic Usage

```python
from memory_system.bootstrap import init_memory

# Initialize memory system (auto-detects local/remote paths)
mm = init_memory()

# Store preferences and directives
mm.set('preferences', 'theme', 'dark')
mm.set('directives', 'last_command', 'build --verbose')

# Log session data
mm.log_conversation(session_id, messages)
mm.log_research(session_id, research_data)
mm.log_task(session_id, task_data)

# Retrieve data
theme = mm.get('preferences', 'theme')
conversations = mm.scan('conversations')
```

### CLI Operations

```bash
# List all namespaces
memory-system namespaces

# Inspect specific namespace
memory-system inspect preferences

# Backup to remote location
memory-system backup --remote-db /path/to/remote/memory.db

# Archive session data
memory-system archive-session --session-dir ./session1 --out-dir /remote/archives

# Cleanup old logs
memory-system cleanup --days 30
```

## 🔧 Integration Examples

### AI Assistant Wrapper Pattern

```bash
#!/usr/bin/env bash
# Example: Claude Code wrapper with memory integration

export PYTHONPATH="/path/to/memory_system:${PYTHONPATH:-}"

# Bootstrap memory and log command
python3 -c "
from memory_system.bootstrap import init_memory
mm = init_memory()
mm.set('directives', 'last_command', '$*')
"

# Execute AI assistant with memory context
exec claude-code "$@"
```

### Advanced Memory Operations

```python
# Custom namespace management
mm.create_namespace('custom_data')
mm.set('custom_data', 'api_keys', {'openai': 'sk-...', 'anthropic': 'sk-...'})

# Bulk operations
for key, value in mm.scan('conversations'):
    if 'error' in str(value):
        mm.delete('conversations', key)

# Session archiving
session_data = {
    'timestamp': datetime.now().isoformat(),
    'messages': conversation_history,
    'outcome': 'success'
}
mm.log_conversation('session_001', session_data)
```

## 🗂️ Directory Structure

```
ai-memory-nexus/
├── src/
│   ├── memory_system/
│   │   ├── __init__.py
│   │   ├── bootstrap.py          # Auto-initialization
│   │   ├── memory_manager.py     # Core memory management
│   │   ├── sqlite_backend.py     # SQLite storage backend
│   │   ├── backend.py            # Backend interface
│   │   └── cli.py               # Command-line interface
│   └── wrappers/
│       ├── claude-code-wrapper   # Claude Code integration
│       └── codex-wrapper        # CodexCLI integration
├── scripts/
│   ├── install.sh               # Installation script
│   ├── setup-nas.sh            # NAS configuration
│   └── migrate-data.sh         # Data migration tools
├── examples/
│   ├── basic_usage.py          # Basic integration example
│   ├── advanced_features.py   # Advanced feature demonstration
│   └── ai_assistant_wrapper.sh # Shell wrapper example
├── docs/
│   ├── ARCHITECTURE.md         # Detailed architecture documentation
│   ├── API_REFERENCE.md        # Complete API reference
│   └── DEPLOYMENT.md          # Production deployment guide
├── tests/
│   ├── test_memory_manager.py  # Core functionality tests
│   ├── test_backends.py        # Backend testing
│   └── test_integration.py     # Integration tests
├── setup.py                    # Package installation
├── requirements.txt            # Dependencies
├── LICENSE                     # MIT License
└── README.md                   # This file
```

## 🛠️ Configuration

### Default Paths
- **Local DB**: `~/.local/share/assistant_memory/memory.db`
- **Remote DB**: `/mnt/mycloud-codex/assistant_memory/memory.db` (if available)

### Environment Variables
```bash
export MEMORY_LOCAL_PATH="/custom/local/path/memory.db"
export MEMORY_REMOTE_PATH="/custom/remote/path/memory.db"
export MEMORY_NAMESPACE_PREFIX="custom_"
```

### NAS Integration
```bash
# Mount NAS for remote backup
sudo mkdir -p /mnt/mycloud-codex
sudo mount -t cifs //192.168.1.137/codex /mnt/mycloud-codex \
  -o username=user,password=pass,vers=3.0
```

## 📊 Performance & Scalability

- **Local Operations**: Sub-millisecond read/write performance
- **Remote Sync**: Async write-through for non-blocking operations
- **Storage Efficiency**: JSON compression and indexing optimization
- **Memory Usage**: Minimal footprint with lazy loading
- **Concurrent Access**: Thread-safe operations with proper locking

## 🤝 Contributing

We welcome contributions! Please see our [Contributing Guidelines](CONTRIBUTING.md) for details.

### Development Setup
```bash
git clone https://github.com/heyfinal/ai-memory-nexus
cd ai-memory-nexus
python -m venv venv
source venv/bin/activate
pip install -e ".[dev]"
pytest tests/
```

## 📄 License

MIT License - see [LICENSE](LICENSE) for details.

## 🔗 Links

- **GitHub**: https://github.com/heyfinal/ai-memory-nexus
- **Documentation**: https://heyfinal.github.io/ai-memory-nexus
- **Issues**: https://github.com/heyfinal/ai-memory-nexus/issues

---

**Built with ❤️ for the AI community by heyfinal**

*AiM Nexus: Where AI memory meets persistent intelligence*