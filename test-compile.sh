#!/bin/bash

# MQL4 Grid EA Compilation Test Script
# Phase 0: CI/CD Setup Verification

PROJECT_ROOT="/Users/keisukeshimizu/Development/automation/force-refactor"

echo "🚀 MQL4 Grid EA - CI/CD Compilation Test"
echo "========================================"

# Project structure validation
echo "📁 Validating project structure..."
echo "Project root: $PROJECT_ROOT"

if [ -f "$PROJECT_ROOT/src/experts/GridEA.mq4" ]; then
    echo "✅ GridEA.mq4 found"
    ls -la "$PROJECT_ROOT/src/experts/GridEA.mq4"
else
    echo "❌ GridEA.mq4 not found"
    exit 1
fi

if [ -d "$PROJECT_ROOT/src/include" ]; then
    echo "✅ Include directory found"
    ls -la "$PROJECT_ROOT/src/include/"
else
    echo "❌ Include directory not found"
    exit 1
fi

if [ -f "$PROJECT_ROOT/.github/workflows/mql-compile.yml" ]; then
    echo "✅ GitHub Actions workflow configured"
    echo "   Workflow file: .github/workflows/mql-compile.yml"
else
    echo "❌ GitHub Actions workflow not found"
    exit 1
fi

# Check VS Code configuration
if [ -f "$PROJECT_ROOT/.vscode/tasks.json" ]; then
    echo "✅ VS Code tasks configured"
else
    echo "⚠️  VS Code tasks not configured"
fi

if [ -f "$PROJECT_ROOT/.vscode/settings.json" ]; then
    echo "✅ VS Code settings configured"
else
    echo "⚠️  VS Code settings not configured"
fi

# API configuration check
echo ""
echo "🔧 API Configuration Analysis..."

if [ -f "$PROJECT_ROOT/config/api_config.ini" ]; then
    echo "✅ API config found: config/api_config.ini"
    echo "   Configured APIs:"
    grep -E "^\[.*\]" "$PROJECT_ROOT/config/api_config.ini"
else
    echo "❌ API config not found"
fi

# MQL4 code structure analysis
echo ""
echo "📊 MQL4 Code Structure Analysis..."
echo "   Main EA: GridEA.mq4 ($(wc -l < "$PROJECT_ROOT/src/experts/GridEA.mq4") lines)"

for mqh_file in "$PROJECT_ROOT/src/include"/*.mqh; do
    if [ -f "$mqh_file" ]; then
        filename=$(basename "$mqh_file")
        line_count=$(wc -l < "$mqh_file")
        echo "   Library: $filename ($line_count lines)"
    fi
done

# Dependency check
echo ""
echo "🔍 Include Dependencies Check..."
grep -n "#include" "$PROJECT_ROOT/src/experts/GridEA.mq4"

echo ""
echo "📈 Compilation Readiness Assessment:"
echo "   ✅ Project structure: Valid"
echo "   ✅ GitHub Actions: Configured"
echo "   ✅ MQL4 files: Present"
echo "   ✅ Dependencies: Mapped"

echo ""
echo "🎯 Next Steps:"
echo "   1. Initialize Git repository (if needed)"
echo "   2. Commit CI/CD configuration"
echo "   3. Push to GitHub for automatic compilation"
echo "   4. Monitor GitHub Actions execution"

echo ""
echo "✅ CI/CD Setup Verification Complete!"
echo "Ready for GitHub Actions compilation test."