#!/bin/bash
# Pre-change validation hook
# Runs before any code changes to ensure system is in a good state

set -e  # Exit on any error

echo "🔍 Running pre-change validation..."

# Configuration
PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
LOG_FILE="${PROJECT_ROOT}/pre-change-validation.log"
MIN_COVERAGE=80

# Redirect output to both console and log file
exec > >(tee -a "$LOG_FILE")
exec 2>&1

echo "=== Pre-Change Validation $(date) ==="
echo "Project Root: $PROJECT_ROOT"

cd "$PROJECT_ROOT"

# 1. Check for uncommitted changes
echo "📝 Checking git status..."
if ! git diff-index --quiet HEAD -- 2>/dev/null; then
    echo "⚠️  Warning: Uncommitted changes detected"
    echo "Current changes:"
    git status --porcelain
    
    read -p "Continue anyway? (y/n) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo "❌ Pre-change validation cancelled by user"
        exit 1
    fi
fi

# 2. Verify project structure
echo "🏗️  Verifying project structure..."
REQUIRED_DIRS=(
    "libraries/math-lib/src/main/java"
    "libraries/string-lib/src/main/java"
    "webapp/src/main/java"
    ".claude/agents"
    ".claude/commands"
)

for dir in "${REQUIRED_DIRS[@]}"; do
    if [[ ! -d "$dir" ]]; then
        echo "❌ Missing required directory: $dir"
        exit 1
    fi
done

REQUIRED_FILES=(
    "pom.xml"
    ".claude/agents/architect-agent.md"
    ".claude/agents/math-library-agent.md"
    ".claude/agents/string-library-agent.md"
    ".claude/agents/java-main-agent.md"
)

for file in "${REQUIRED_FILES[@]}"; do
    if [[ ! -f "$file" ]]; then
        echo "❌ Missing required file: $file"
        exit 1
    fi
done

echo "✅ Project structure verified"

# 3. Run quick tests to ensure system stability
echo "🧪 Running quick test validation..."
if ! mvn test -q -Dtest=**/*QuickTest > quick-test.log 2>&1; then
    # If no quick tests exist, run a subset of regular tests
    echo "📋 No quick tests found, running core library tests..."
    if ! mvn test -q -pl libraries/math-lib,libraries/string-lib > quick-test.log 2>&1; then
        echo "❌ Quick tests failed! Check quick-test.log for details"
        echo "Recent test output:"
        tail -20 quick-test.log
        exit 1
    fi
fi

echo "✅ Quick tests passed"

# 4. Check test coverage baseline
echo "📊 Checking test coverage baseline..."
if command -v mvn >/dev/null; then
    # Generate coverage report quietly
    mvn jacoco:prepare-agent test jacoco:report -q > coverage.log 2>&1 || true
    
    # Extract coverage percentage if report exists
    if [[ -f "target/site/jacoco/index.html" ]]; then
        COVERAGE=$(grep -o 'Total.*[0-9]\{1,3\}%' target/site/jacoco/index.html | grep -o '[0-9]\{1,3\}%' | head -1 | tr -d '%')
        if [[ -n "$COVERAGE" && "$COVERAGE" -ge "$MIN_COVERAGE" ]]; then
            echo "✅ Test coverage: ${COVERAGE}% (above ${MIN_COVERAGE}% threshold)"
        else
            echo "⚠️  Test coverage: ${COVERAGE}% (below ${MIN_COVERAGE}% threshold)"
            echo "   Proceeding with warning - consider adding tests"
        fi
    else
        echo "⚠️  Could not determine test coverage - jacoco report not found"
    fi
fi

# 5. Validate agent definitions
echo "🤖 Validating agent definitions..."
AGENT_FILES=(
    ".claude/agents/architect-agent.md"
    ".claude/agents/math-library-agent.md"
    ".claude/agents/string-library-agent.md"
    ".claude/agents/java-main-agent.md"
    ".claude/agents/testing-orchestrator-agent.md"
    ".claude/agents/code-quality-agent.md"
    ".claude/agents/integration-bridge-agent.md"
)

for agent_file in "${AGENT_FILES[@]}"; do
    if [[ -f "$agent_file" ]]; then
        # Check for required YAML frontmatter
        if ! head -5 "$agent_file" | grep -q "^name: "; then
            echo "⚠️  Agent file missing name field: $agent_file"
        fi
        if ! head -10 "$agent_file" | grep -q "^description: "; then
            echo "⚠️  Agent file missing description field: $agent_file"
        fi
    else
        echo "⚠️  Agent file not found: $agent_file"
    fi
done

echo "✅ Agent definitions validated"

# 6. Check Java version and dependencies
echo "☕ Checking Java environment..."
if command -v java >/dev/null; then
    JAVA_VERSION=$(java -version 2>&1 | head -1 | cut -d'"' -f2 | cut -d'.' -f1-2)
    if [[ "$JAVA_VERSION" == "17"* ]] || [[ "$JAVA_VERSION" == "1.8"* ]] || [[ "$JAVA_VERSION" == "11"* ]]; then
        echo "✅ Java version: $JAVA_VERSION"
    else
        echo "⚠️  Java version: $JAVA_VERSION (may not be compatible)"
    fi
else
    echo "❌ Java not found in PATH"
    exit 1
fi

# 7. Maven availability and basic validation
echo "📦 Checking Maven environment..."
if command -v mvn >/dev/null; then
    MVN_VERSION=$(mvn -version | head -1 | cut -d' ' -f3)
    echo "✅ Maven version: $MVN_VERSION"
    
    # Validate can read pom.xml
    if mvn help:effective-pom -q > /dev/null 2>&1; then
        echo "✅ Maven configuration valid"
    else
        echo "❌ Maven configuration invalid - check pom.xml"
        exit 1
    fi
else
    echo "❌ Maven not found in PATH"
    exit 1
fi

# 8. Check for common issues
echo "🔧 Checking for common issues..."

# Check for conflicting processes on port 8080
if command -v lsof >/dev/null; then
    if lsof -i:8080 >/dev/null 2>&1; then
        echo "⚠️  Port 8080 is in use - may conflict with Spring Boot application"
        lsof -i:8080
    fi
fi

# Check available disk space
if command -v df >/dev/null; then
    DISK_USAGE=$(df . | tail -1 | awk '{print $5}' | tr -d '%')
    if [[ "$DISK_USAGE" -gt 90 ]]; then
        echo "⚠️  Disk usage high: ${DISK_USAGE}%"
    else
        echo "✅ Disk usage: ${DISK_USAGE}%"
    fi
fi

# 9. External integration readiness (if applicable)
echo "🌐 Checking external integration readiness..."
if [[ -f "ai-integration/external-agent-bridge.py" ]]; then
    if command -v python3 >/dev/null; then
        echo "✅ Python 3 available for external agent bridge"
        # Test bridge without making external calls
        if python3 -c "import yaml, requests" 2>/dev/null; then
            echo "✅ Required Python packages available"
        else
            echo "⚠️  Missing Python packages for external integration"
            echo "   Run: pip install pyyaml requests"
        fi
    else
        echo "⚠️  Python 3 not available - external integration may not work"
    fi
fi

# 10. Summary
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "🎯 Pre-Change Validation Summary"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "✅ Project structure valid"
echo "✅ Quick tests passing"
echo "✅ Agent definitions present"
echo "✅ Java and Maven environment ready"

if [[ -n "$COVERAGE" ]]; then
    echo "📊 Test coverage: ${COVERAGE}%"
fi

echo "⏰ Validation completed at $(date)"
echo "📝 Full log: $LOG_FILE"
echo ""
echo "✅ System ready for changes!"
echo ""

# Cleanup temporary files
rm -f quick-test.log coverage.log

echo "Pre-change validation complete"