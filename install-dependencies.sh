#!/bin/bash
# Dependency installer for BMI Calculator Agent

set -e

echo "📦 BMI Calculator Agent — Dependency Installer"
echo "=============================================="

# Detect OS
if [[ "$OSTYPE" == "linux-gnu"* ]]; then
  OS="linux"
elif [[ "$OSTYPE" == "darwin"* ]]; then
  OS="macos"
else
  echo "❌ Unsupported OS: $OSTYPE"
  exit 1
fi

echo "Detected OS: $OS"
echo ""

# Check if running as root (for package managers)
if [ "$EUID" -eq 0 ]; then
  SUDO=""
else
  SUDO="sudo"
fi

# Install based on OS
if [ "$OS" = "linux" ]; then
  if command -v apt-get &> /dev/null; then
    echo "Using apt-get (Debian/Ubuntu)..."
    $SUDO apt-get update
    $SUDO apt-get install -y curl jq python3
  elif command -v yum &> /dev/null; then
    echo "Using yum (RHEL/CentOS)..."
    $SUDO yum install -y curl jq python3
  elif command -v apk &> /dev/null; then
    echo "Using apk (Alpine)..."
    $SUDO apk add --no-cache curl jq python3
  else
    echo "❌ No supported package manager found"
    exit 1
  fi
elif [ "$OS" = "macos" ]; then
  if ! command -v brew &> /dev/null; then
    echo "❌ Homebrew not found. Install from https://brew.sh"
    exit 1
  fi
  echo "Using Homebrew..."
  brew install curl jq python3
fi

echo ""
echo "✅ Dependencies installed!"
echo ""
echo "Next steps:"
echo "  1. Copy .env.example to .env: cp .env.example .env"
echo "  2. Edit .env with your values"
echo "  3. Run environment check: ./check-environment.sh"
