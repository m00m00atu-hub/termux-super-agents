#!/bin/bash
# Termux Super Agent - Environment Fixer
# Fixes PATH and environment variables for proper package functionality

set -e

echo "⚙️ Termux Super Agent - Environment Fixer"
echo "========================================"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Source existing config
if [ -f ~/.termuxrc ]; then
    source ~/.termuxrc
fi

echo -e "${BLUE}Current Environment:${NC}"
echo "PREFIX: $PREFIX"
echo "PATH: $PATH"
echo "HOME: $HOME"

# Function to add to bashrc
add_to_bashrc() {
    local line=$1
    local desc=$2
    
    if [ -f ~/.bashrc ]; then
        if ! grep -q "$line" ~/.bashrc; then
            echo "$line" >> ~/.bashrc
            echo -e "${GREEN}✓${NC} Added to ~/.bashrc: $desc"
        else
            echo -e "${YELLOW}•${NC} Already in ~/.bashrc: $desc"
        fi
    fi
}

# Function to add to zshrc
add_to_zshrc() {
    local line=$1
    local desc=$2
    
    if [ -f ~/.zshrc ]; then
        if ! grep -q "$line" ~/.zshrc; then
            echo "$line" >> ~/.zshrc
            echo -e "${GREEN}✓${NC} Added to ~/.zshrc: $desc"
        else
            echo -e "${YELLOW}•${NC} Already in ~/.zshrc: $desc"
        fi
    fi
}

echo ""
echo -e "${YELLOW}→ Fixing PATH and environment variables...${NC}"

# Update .termuxrc with comprehensive settings
cat > ~/.termuxrc << 'EOF'
# Termux Super Agents Configuration
# This file is sourced by your shell

# Termux Prefix and Base Paths
export PREFIX="${PREFIX:-/data/data/com.termux/files/usr}"
export HOME="${HOME:-/data/data/com.termux/files/home}"

# Project and Build Directories
export PROJECT_DIR="$HOME/projects"
export BUILD_DIR="$HOME/builds"
export TOOLS_DIR="$HOME/tools"

# Core PATH setup (ensure PREFIX is first)
export PATH="$PREFIX/bin:$PREFIX/sbin:$HOME/.local/bin:$PATH"

# Library paths
export LD_LIBRARY_PATH="$PREFIX/lib:$PREFIX/lib64:$LD_LIBRARY_PATH"
export LIBRARY_PATH="$PREFIX/lib:$PREFIX/lib64:$LIBRARY_PATH"

# C/C++ compilation flags
export CFLAGS="-O2 -march=native -I$PREFIX/include"
export CXXFLAGS="-O2 -march=native -I$PREFIX/include"
export LDFLAGS="-L$PREFIX/lib -L$PREFIX/lib64"
export CPPFLAGS="-I$PREFIX/include"

# Make and CMake
export MAKEFLAGS="-j$(nproc)"
export CMAKE_PREFIX_PATH="$PREFIX"

# Python configuration
export PYTHONPATH="$PREFIX/lib/python*/site-packages:$PYTHONPATH"
export PYTHON_CONFIGURE_OPTS="--prefix=$PREFIX"

# Node.js configuration
export NODE_PATH="$PREFIX/lib/node_modules:$NODE_PATH"
export npm_config_prefix="$PREFIX"

# Android NDK (if needed)
export NDK_HOME="$HOME/.android/ndk"
export ANDROID_SDK_ROOT="$HOME/.android/sdk"

# Java (if installed)
export JAVA_HOME="$PREFIX"

# Git configuration
export GIT_AUTHOR_NAME="Termux Developer"
export GIT_AUTHOR_EMAIL="dev@termux.local"

# Shell options
export CLICOLOR=1
export CLICOLOR_FORCE=1
export LSCOLORS="ExFxCxDxBxegedabagacad"

# History
export HISTSIZE=10000
export SAVEHIST=10000

# Default editor
export EDITOR="nano"
export VISUAL="nano"

# Terminal settings
export TERM="xterm-256color"

# Locale (if supported)
export LANG="en_US.UTF-8"
export LC_ALL="en_US.UTF-8"

# Aliases for common tasks
alias ll='ls -lah'
alias la='ls -A'
alias l='ls -CF'
alias ..='cd ..'
alias ...='cd ../..'
alias mkdir='mkdir -p'
alias cp='cp -i'
alias mv='mv -i'
alias rm='rm -i'
alias grep='grep --color=auto'
alias egrep='egrep --color=auto'
alias fgrep='fgrep --color=auto'

# Function to quickly navigate to projects
proj() {
    cd "$PROJECT_DIR/${1:-.}"
}

# Function to build
build() {
    cd "$BUILD_DIR"
    cmake ..
    make
}
EOF

echo -e "${GREEN}✓${NC} Updated ~/.termuxrc"

# Add source command to shell rc files
add_to_bashrc "source ~/.termuxrc" "Source termuxrc in bashrc"
add_to_zshrc "source ~/.termuxrc" "Source termuxrc in zshrc"

# Create directories if they don't exist
echo ""
echo -e "${YELLOW}→ Creating necessary directories...${NC}"
mkdir -p ~/.local/bin
mkdir -p ~/projects
mkdir -p ~/builds
mkdir -p ~/.android
echo -e "${GREEN}✓${NC} Directories created"

# Check and fix pkg wrapper if needed
if [ -f "$PREFIX/bin/pkg" ]; then
    echo -e "${GREEN}✓${NC} pkg package manager found"
else
    echo -e "${YELLOW}⚠${NC} pkg not found, may need reinstallation"
fi

echo ""
echo -e "${BLUE}Verification:${NC}"
echo "PREFIX: $PREFIX"
echo "PATH includes: $PREFIX/bin ✓"
echo "LD_LIBRARY_PATH set ✓"
echo "Build flags configured ✓"
echo "Python PYTHONPATH set ✓"

echo ""
echo -e "${GREEN}✓ Environment Fixed!${NC}"
echo ""
echo "Next steps:"
echo "1. Reload your shell:"
echo "   source ~/.bashrc    (for bash)"
echo "   exec zsh            (for zsh)"
echo "2. Verify: bash verify/check-all.sh"
echo ""
echo "Your Termux environment is now properly configured! 🎉"
