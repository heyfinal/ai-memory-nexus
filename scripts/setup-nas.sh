#!/bin/bash
# AiM Nexus NAS Setup Script

cat << 'EOF'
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

   AiM Nexus - NAS Configuration Script
   Setting up hybrid cloud/local memory storage
EOF

echo ""
echo "🔧 Configuring NAS for AiM Nexus remote storage..."
echo ""

# Configuration
NAS_IP="192.168.1.137"
NAS_SHARE="codex"
MOUNT_POINT="/mnt/mycloud-codex"
USERNAME="codex"

echo "📡 NAS Configuration:"
echo "  • Server: $NAS_IP"
echo "  • Share: $NAS_SHARE"
echo "  • Mount Point: $MOUNT_POINT"
echo ""

# Create mount point
echo "📁 Creating mount point..."
sudo mkdir -p "$MOUNT_POINT"

# Mount NAS
echo "🔗 Mounting NAS share..."
echo "Enter NAS password:"
read -s PASSWORD

sudo mount -t cifs "//$NAS_IP/$NAS_SHARE" "$MOUNT_POINT" \
  -o username="$USERNAME",password="$PASSWORD",vers=3.0,uid=$(id -u),gid=$(id -g),_netdev

if [ $? -eq 0 ]; then
    echo "✅ NAS mounted successfully at $MOUNT_POINT"
    
    # Create AiM Nexus directory structure
    echo "📂 Creating AiM Nexus directory structure..."
    mkdir -p "$MOUNT_POINT/assistant_memory"
    mkdir -p "$MOUNT_POINT/assistant_memory/archives"
    mkdir -p "$MOUNT_POINT/assistant_memory/backups"
    
    echo "🧪 Testing memory system with NAS..."
    if python3 -c "
from memory_system.bootstrap import init_memory
mm = init_memory()
print('✅ AiM Nexus memory system initialized with NAS support')
"; then
        echo ""
        echo "🎉 NAS setup completed successfully!"
        echo ""
        echo "📋 NAS is ready for AiM Nexus remote storage"
    else
        echo "⚠️  NAS mounted but memory system test failed"
    fi
else
    echo "❌ Failed to mount NAS share"
    exit 1
fi