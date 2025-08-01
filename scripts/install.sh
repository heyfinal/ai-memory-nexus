#!/bin/bash
# AiM Nexus Installation Script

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

   AI Memory Nexus - Installation Script
   Where AI memory meets persistent intelligence
EOF

echo ""
echo "🚀 Installing AiM Nexus..."
echo ""

# Check Python version
if ! command -v python3 &> /dev/null; then
    echo "❌ Python 3 is required but not installed."
    exit 1
fi

PYTHON_VERSION=$(python3 -c 'import sys; print(f"{sys.version_info.major}.{sys.version_info.minor}")')
echo "✅ Python ${PYTHON_VERSION} detected"

# Create directories
echo "📁 Creating directory structure..."
mkdir -p ~/.local/share/assistant_memory
mkdir -p ~/ai-memory-nexus/logs

# Install package
echo "📦 Installing AiM Nexus package..."
pip install -e .

# Set up CLI
echo "🔧 Setting up CLI commands..."
if [ -f "src/memory_system/cli.py" ]; then
    chmod +x src/memory_system/cli.py
fi

# Set up wrappers
echo "🔗 Installing AI assistant wrappers..."
if [ -d "src/wrappers" ]; then
    for wrapper in src/wrappers/*; do
        if [ -f "$wrapper" ]; then
            chmod +x "$wrapper"
            echo "  ✓ $(basename "$wrapper") ready"
        fi
    done
fi

# Test installation
echo "🧪 Testing installation..."
if python3 -c "from memory_system.bootstrap import init_memory; mm = init_memory(); print('✅ AiM Nexus initialized successfully')"; then
    echo ""
    echo "🎉 Installation completed successfully!"
    echo ""
    echo "📋 Next steps:"
    echo "   • Run 'memory-system namespaces' to test CLI"
    echo "   • Check README.md for usage examples"
    echo "   • Configure NAS backup if needed"
    echo ""
    echo "💡 Quick test: python3 -c \"from memory_system.bootstrap import init_memory; print('AiM Nexus ready!')\""
else
    echo "❌ Installation test failed. Check the error messages above."
    exit 1
fi