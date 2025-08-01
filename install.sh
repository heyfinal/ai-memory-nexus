#!/bin/bash

# ASCII Banner
cat << 'EOF'
        _____.___.                   __________            __  .__  
        \__  |   | ____  __ _______  \______   \__ __   __| _/|  | 
         /   |   |/  _ \|  |  \_  _ \  |    |  _/  |  \ / __ | |  | 
         \____   (  <_> )  |  /|  | \/ |    |   \  |  // /_/ | |__|  
         / ______|\_____/__/|_|__|    |______  /____/ \_____ |_____| 
         \/                                  \/              \/  
    ____________________________  ___.___.___ ___    ______  ___   ___  
   |    |   |__| \   ___.--------|__|  |  |   |   \ |/   __| |   |  |   |   
   |     \  |  |  \  \___)______/|  |   __|   |    |/__ \__  |  \| /|   |   
   |     \  |  |   \______       |  |    \    |         ____/ \ /  |    \___
   \____|\___\___|               |___\___|___|____\____/______/_/   \____\___|
                                                                        
                              AI Memory Nexus                                                       
                          Hybrid AI Memory System
EOF

echo ""
echo "🚀 Installing AI Memory Nexus..."
echo ""

# Set variables
PROJECT_NAME="ai_memory_nexus"
INSTALL_DIR="$HOME/$PROJECT_NAME"
VENV_DIR="$INSTALL_DIR/venv"
SERVICE_NAME="ai-memory-nexus"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Functions
log_info() {
    echo -e "${BLUE}ℹ️  $1${NC}"
}

log_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

log_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

log_error() {
    echo -e "${RED}❌ $1${NC}"
}

# Check if running as root
if [[ $EUID -eq 0 ]]; then
   log_error "This script should not be run as root"
   exit 1
fi

# Check for required commands
check_dependencies() {
    log_info "Checking dependencies..."
    
    local deps=("python3" "pip3" "git" "curl")
    local missing_deps=()
    
    for dep in "${deps[@]}"; do
        if ! command -v "$dep" &> /dev/null; then
            missing_deps+=("$dep")
        fi
    done
    
    if [ ${#missing_deps[@]} -ne 0 ]; then
        log_error "Missing dependencies: ${missing_deps[*]}"
        log_info "Please install them and run this script again"
        exit 1
    fi
    
    log_success "All dependencies found"
}

# Create directory structure
create_directories() {
    log_info "Creating directory structure..."
    
    mkdir -p "$INSTALL_DIR"/{src,tests,docs,examples,scripts}
    mkdir -p "$HOME/.local/share/assistant_memory"
    mkdir -p "$HOME/.config/$PROJECT_NAME"
    
    log_success "Directory structure created"
}

# Setup Python virtual environment
setup_venv() {
    log_info "Setting up Python virtual environment..."
    
    python3 -m venv "$VENV_DIR"
    source "$VENV_DIR/bin/activate"
    
    # Upgrade pip
    pip install --upgrade pip
    
    log_success "Virtual environment created"
}

# Install Python dependencies
install_python_deps() {
    log_info "Installing Python dependencies..."
    
    source "$VENV_DIR/bin/activate"
    
    # Core dependencies
    pip install sqlite-utils click rich pathlib2 python-dotenv
    
    # Optional dependencies
    pip install cryptography schedule psutil
    
    log_success "Python dependencies installed"
}

# Copy memory system files
copy_memory_system() {
    log_info "Setting up memory system..."
    
    # Copy existing memory system if available
    if [ -d "$HOME/memory_system" ]; then
        cp -r "$HOME/memory_system" "$INSTALL_DIR/src/"
        log_success "Existing memory system copied"
    else
        # Create basic memory system structure
        mkdir -p "$INSTALL_DIR/src/memory_system"
        
        # Create __init__.py
        cat > "$INSTALL_DIR/src/memory_system/__init__.py" << 'INIT_EOF'
"""AI Memory Nexus - Hybrid Memory System for AI Assistants"""

__version__ = "1.0.0"
__author__ = "AI Memory Nexus Project"

from .memory_manager import MemoryManager
from .bootstrap import init_memory

__all__ = ['MemoryManager', 'init_memory']
INIT_EOF

        log_success "Memory system structure created"
    fi
}

# Create CLI script
create_cli() {
    log_info "Creating CLI interface..."
    
    cat > "$INSTALL_DIR/scripts/memory-nexus" << 'CLI_EOF'
#!/bin/bash

# ASCII Banner for CLI
cat << 'BANNER'
        _____.___.                   __________            __  .__  
        \__  |   | ____  __ _______  \______   \__ __   __| _/|  | 
         /   |   |/  _ \|  |  \_  _ \  |    |  _/  |  \ / __ | |  | 
         \____   (  <_> )  |  /|  | \/ |    |   \  |  // /_/ | |__|  
         / ______|\_____/__/|_|__|    |______  /____/ \_____ |_____| 
         \/                                  \/              \/      
                              Memory Nexus CLI                       
BANNER

# Source virtual environment
source "$HOME/ai_memory_nexus/venv/bin/activate"

# Execute Python CLI
python "$HOME/ai_memory_nexus/src/memory_system/cli.py" "$@"
CLI_EOF

    chmod +x "$INSTALL_DIR/scripts/memory-nexus"
    
    # Create symlink in user's bin
    mkdir -p "$HOME/.local/bin"
    ln -sf "$INSTALL_DIR/scripts/memory-nexus" "$HOME/.local/bin/memory-nexus"
    
    log_success "CLI interface created"
}

# Create configuration files
create_config() {
    log_info "Creating configuration files..."
    
    cat > "$HOME/.config/$PROJECT_NAME/config.yaml" << 'CONFIG_EOF'
# AI Memory Nexus Configuration
database:
  local_path: "~/.local/share/assistant_memory/memory.db"
  remote_path: "/mnt/mycloud-codex/assistant_memory/"
  backup_interval: 3600

security:
  encrypt_sensitive: true
  backup_encryption: true

performance:
  cache_size: 1000
  batch_size: 100
  vacuum_interval: 86400

logging:
  level: INFO
  file: "~/.local/share/assistant_memory/nexus.log"
CONFIG_EOF

    cat > "$INSTALL_DIR/.env" << 'ENV_EOF'
# Environment variables for AI Memory Nexus
MEMORY_DB_PATH="$HOME/.local/share/assistant_memory/memory.db"
MEMORY_REMOTE_PATH="/mnt/mycloud-codex/assistant_memory/"
MEMORY_BACKUP_INTERVAL=3600
MEMORY_DEBUG=0
ENV_EOF

    log_success "Configuration files created"
}

# Setup systemd service (optional)
setup_service() {
    if command -v systemctl &> /dev/null; then
        log_info "Setting up systemd service..."
        
        mkdir -p "$HOME/.config/systemd/user"
        
        cat > "$HOME/.config/systemd/user/$SERVICE_NAME.service" << SERVICE_EOF
[Unit]
Description=AI Memory Nexus Background Service
After=network.target

[Service]
Type=simple
ExecStart=$INSTALL_DIR/venv/bin/python $INSTALL_DIR/src/memory_system/daemon.py
Restart=always
RestartSec=10
Environment=HOME=$HOME
Environment=PATH=$PATH

[Install]
WantedBy=default.target
SERVICE_EOF

        systemctl --user daemon-reload
        systemctl --user enable "$SERVICE_NAME"
        
        log_success "Systemd service configured"
    else
        log_warning "Systemctl not available, skipping service setup"
    fi
}

# Initialize database
init_database() {
    log_info "Initializing database..."
    
    source "$VENV_DIR/bin/activate"
    
    python << 'PYTHON_EOF'
import sqlite3
import os
import json
from pathlib import Path

# Create database directory
db_dir = Path.home() / ".local/share/assistant_memory"
db_dir.mkdir(parents=True, exist_ok=True)

# Create database
db_path = db_dir / "memory.db"
conn = sqlite3.connect(str(db_path))

# Create schema
conn.executescript('''
CREATE TABLE IF NOT EXISTS memory_store (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    namespace TEXT NOT NULL,
    key TEXT NOT NULL,
    value TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(namespace, key)
);

CREATE INDEX IF NOT EXISTS idx_namespace_key ON memory_store(namespace, key);
CREATE INDEX IF NOT EXISTS idx_created_at ON memory_store(created_at);

CREATE TABLE IF NOT EXISTS conversation_log (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    session_id TEXT NOT NULL,
    messages TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_session_id ON conversation_log(session_id);

-- Insert default preferences
INSERT OR IGNORE INTO memory_store (namespace, key, value) VALUES 
    ('preferences', 'theme', '"dark"'),
    ('preferences', 'auto_backup', 'true'),
    ('directives', 'no_advertising', 'true'),
    ('directives', 'one_curl_install', 'true');
''')

conn.commit()
conn.close()

print("Database initialized successfully")
PYTHON_EOF

    log_success "Database initialized"
}

# Add to PATH
update_path() {
    log_info "Updating PATH..."
    
    # Add to bashrc if not already present
    if ! grep -q "$HOME/.local/bin" "$HOME/.bashrc" 2>/dev/null; then
        echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.bashrc"
        log_success "Added to PATH in ~/.bashrc"
    fi
    
    # Add to current session
    export PATH="$HOME/.local/bin:$PATH"
}

# Main installation process
main() {
    echo "Starting AI Memory Nexus installation..."
    echo ""
    
    check_dependencies
    create_directories
    setup_venv
    install_python_deps
    copy_memory_system
    create_cli
    create_config
    setup_service
    init_database
    update_path
    
    echo ""
    log_success "🎉 AI Memory Nexus installation completed successfully!"
    echo ""
    echo "📋 What's been installed:"
    echo "  • Memory system in $INSTALL_DIR"
    echo "  • CLI command: memory-nexus"
    echo "  • Database: ~/.local/share/assistant_memory/memory.db"
    echo "  • Config: ~/.config/$PROJECT_NAME/config.yaml"
    echo ""
    echo "🚀 Quick start:"
    echo "  source ~/.bashrc  # or restart terminal"
    echo "  memory-nexus --help"
    echo ""
    echo "📖 Documentation: https://github.com/heyfinal/ai-memory-nexus"
    echo ""
}

# Run installation
main "$@"