---
name: test-system
description: Execute comprehensive system tests including multi-agent coordination scenarios. Validates agent interaction patterns and system integrity.
---

# Test System Command

Runs predefined test scenarios to validate multi-agent coordination, system integrity, and cross-component functionality.

## Usage
```bash
/test-system <scenario-name|all>
```

## Available Scenarios

### Core Scenarios

#### `simple-update`
**Purpose**: Test single library modification with minimal coordination
```bash
/test-system simple-update
```
**Agents Involved**: `math-library-agent`, `testing-orchestrator-agent`
**Validation**: Unit tests, no regression, documentation complete

#### `cross-library`
**Purpose**: Test multi-library coordination for integrated features
```bash
/test-system cross-library
```
**Agents Involved**: `architect-agent`, `math-library-agent`, `string-library-agent`, `java-main-agent`, `testing-orchestrator-agent`
**Validation**: End-to-end integration, performance within limits

#### `breaking-change`
**Purpose**: Test breaking change management with migration paths
```bash
/test-system breaking-change
```
**Agents Involved**: All agents with `architect-agent` coordination
**Validation**: Backward compatibility, migration documentation, deprecation warnings

#### `external-integration`
**Purpose**: Test external AI agent integration (Gemini/Aider)
```bash
/test-system external-integration
```
**Agents Involved**: `integration-bridge-agent`, `code-quality-agent`, target library agents
**Validation**: External agent responses, integration quality, error handling

#### `performance-optimization`
**Purpose**: Test system-wide performance improvements
```bash
/test-system performance-optimization
```
**Agents Involved**: All agents with performance focus
**Validation**: Performance benchmarks, regression analysis, optimization effectiveness

#### `quality-enforcement`
**Purpose**: Test code quality standards and enforcement
```bash
/test-system quality-enforcement
```
**Agents Involved**: `code-quality-agent`, all development agents
**Validation**: Static analysis, documentation standards, architecture compliance

### Advanced Scenarios

#### `disaster-recovery`
**Purpose**: Test system recovery from failures and rollbacks
```bash
/test-system disaster-recovery
```
**Validation**: Rollback mechanisms, state consistency, error reporting

#### `scale-testing`
**Purpose**: Test agent coordination under load
```bash
/test-system scale-testing
```
**Validation**: Concurrent agent execution, resource management, performance under load

## Scenario Definitions

### Simple Update Scenario
```yaml
name: Simple Library Update
description: Add factorial function to math library
duration: ~5 minutes
complexity: low

execution_steps:
  1. math-library-agent implements factorial function
  2. math-library-agent adds comprehensive unit tests
  3. math-library-agent updates documentation
  4. testing-orchestrator-agent validates implementation
  5. code-quality-agent reviews code standards

success_criteria:
  - factorial(5) returns 120.0
  - factorial(0) returns 1.0
  - factorial(-1) throws IllegalArgumentException
  - Test coverage maintained above 80%
  - JavaDoc complete for new function
  - No existing functionality affected

expected_output:
  - New function: MathLibrary.factorial(int n)
  - New tests: 5 test cases covering edge cases
  - Updated documentation with examples
  - Performance benchmark for large values
```

### Cross-Library Scenario
```yaml
name: Cross-Library Feature Implementation  
description: Add formatted calculation history functionality
duration: ~15 minutes
complexity: medium

execution_steps:
  1. architect-agent designs feature architecture
  2. math-library-agent adds calculation history tracking
  3. string-library-agent adds history formatting templates
  4. java-main-agent implements REST endpoints
  5. testing-orchestrator-agent validates integration
  6. code-quality-agent ensures standards compliance

success_criteria:
  - Calculation history persists across requests
  - Multiple format options (JSON, plain text, formatted)
  - REST endpoints handle history retrieval
  - Performance impact < 5% on calculation speed
  - Memory usage remains bounded
  - All existing functionality preserved

expected_output:
  - New endpoint: GET /api/history
  - New endpoint: GET /api/history/formatted
  - History storage mechanism (in-memory for demo)
  - Template system for formatting
  - Comprehensive integration tests
```

### External Integration Scenario
```yaml
name: External Agent Integration Test
description: Use Gemini for code review and Aider for optimization
duration: ~20 minutes (including external API calls)
complexity: high

execution_steps:
  1. integration-bridge-agent analyzes current code
  2. Gemini performs comprehensive code review
  3. integration-bridge-agent processes Gemini feedback
  4. Aider implements suggested optimizations
  5. All library agents validate external changes
  6. testing-orchestrator-agent ensures no regression

success_criteria:
  - External agents respond successfully
  - Code review provides actionable insights
  - Optimizations improve performance measurably
  - No functionality broken by external changes
  - External recommendations properly integrated
  - Audit trail of external interactions maintained

expected_output:
  - Gemini code review report
  - Aider optimization implementations
  - Performance improvement measurements
  - Integration audit log
  - Updated code with external improvements
```

## Test Execution Framework

### Pre-Test Validation
```bash
#!/bin/bash
# Pre-test system validation

echo "🔍 Pre-test validation..."

# 1. Verify all agents are accessible
echo "📋 Checking agent availability..."
test -f .claude/agents/architect-agent.md || exit 1
test -f .claude/agents/math-library-agent.md || exit 1
test -f .claude/agents/string-library-agent.md || exit 1

# 2. Verify system is in clean state
echo "🧹 Checking system state..."
mvn clean test > /dev/null || exit 1

# 3. Verify external integrations (if testing)
if [[ "$1" == "external-integration" ]]; then
    echo "🌐 Checking external agent connectivity..."
    python ai-integration/external-agent-bridge.py --test || exit 1
fi

echo "✅ Pre-test validation complete"
```

### Test Execution Engine
```bash
#!/bin/bash
# test-system-runner.sh

SCENARIO="$1"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
LOG_DIR="test-scenarios/logs/${TIMESTAMP}_${SCENARIO}"

mkdir -p "$LOG_DIR"

echo "🚀 Starting test scenario: $SCENARIO"
echo "📝 Logs will be written to: $LOG_DIR"

# Execute scenario based on type
case "$SCENARIO" in
    "simple-update")
        source test-scenarios/simple-update-scenario.sh
        ;;
    "cross-library")
        source test-scenarios/cross-library-scenario.sh
        ;;
    "external-integration")
        source test-scenarios/external-integration-scenario.sh
        ;;
    "all")
        for scenario in simple-update cross-library external-integration; do
            echo "🔄 Running scenario: $scenario"
            ./test-system-runner.sh "$scenario"
        done
        ;;
    *)
        echo "❌ Unknown scenario: $SCENARIO"
        echo "Available scenarios: simple-update, cross-library, external-integration, all"
        exit 1
        ;;
esac

echo "✅ Test scenario completed: $SCENARIO"
```

### Result Validation
```bash
#!/bin/bash
# validate-test-results.sh

SCENARIO="$1"
LOG_DIR="$2"

echo "🔍 Validating test results for: $SCENARIO"

# 1. Check all tests passed
echo "📊 Checking test execution..."
if grep -q "BUILD SUCCESS" "$LOG_DIR/maven.log"; then
    echo "✅ All tests passed"
else
    echo "❌ Test failures detected"
    grep "FAILURE" "$LOG_DIR/maven.log"
    exit 1
fi

# 2. Validate coverage maintained
echo "📈 Checking test coverage..."
COVERAGE=$(grep -o 'Line coverage: [0-9]*%' "$LOG_DIR/coverage.log" | grep -o '[0-9]*')
if [[ "$COVERAGE" -ge 80 ]]; then
    echo "✅ Coverage: ${COVERAGE}% (above 80% threshold)"
else
    echo "❌ Coverage: ${COVERAGE}% (below 80% threshold)"
    exit 1
fi

# 3. Performance regression check
echo "⚡ Checking performance..."
if [[ -f "$LOG_DIR/performance.log" ]]; then
    # Check if response times are within acceptable limits
    AVG_RESPONSE=$(grep "Average response time" "$LOG_DIR/performance.log" | grep -o '[0-9]*ms')
    if [[ ${AVG_RESPONSE%ms} -le 200 ]]; then
        echo "✅ Performance: ${AVG_RESPONSE} (within limits)"
    else
        echo "⚠️  Performance: ${AVG_RESPONSE} (slower than expected)"
    fi
fi

# 4. Agent coordination validation
echo "🤝 Checking agent coordination..."
if grep -q "Agent coordination successful" "$LOG_DIR/coordination.log"; then
    echo "✅ Agent coordination successful"
else
    echo "❌ Agent coordination issues detected"
    exit 1
fi

echo "✅ All validations passed for scenario: $SCENARIO"
```

## Monitoring and Reporting

### Real-time Progress Display
```
🧪 Test Scenario: cross-library
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Phase 1: Architecture Design
✅ architect-agent        │ Feature design complete (2.3s)

Phase 2: Implementation  
✅ math-library-agent     │ History tracking implemented (5.7s)
🔄 string-library-agent   │ Formatting templates... (3.2s elapsed)
⏳ java-main-agent        │ Waiting for string-lib completion

Phase 3: Integration (pending)
Phase 4: Validation (pending)

Overall Progress: ████████░░ 60%
Estimated Time Remaining: 7 minutes
```

### Test Completion Report
```
✅ Test Scenario Complete: cross-library
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

📊 Execution Summary:
• Total Duration: 12.4 minutes
• Agents Involved: 5
• Test Cases Added: 18
• Code Changes: 247 lines added, 12 modified

🎯 Success Criteria:
✅ Calculation history persists across requests
✅ Multiple format options implemented
✅ REST endpoints handle history retrieval  
✅ Performance impact: +3.2ms (within 5% limit)
✅ Memory usage bounded (in-memory cache with LRU eviction)
✅ All existing functionality preserved

📈 Quality Metrics:
• Test Coverage: 89% (maintained above 80%)
• Code Quality Score: 96/100
• Performance Regression: +2.1% (acceptable)
• Documentation: 100% complete

🔗 Agent Coordination:
• architect-agent: Design phase (2.3s)
• math-library-agent: Implementation (5.7s)  
• string-library-agent: Templates (4.1s)
• java-main-agent: REST integration (3.8s)
• testing-orchestrator-agent: Validation (2.1s)

📂 Artifacts Generated:
• Test logs: test-scenarios/logs/20250802_231547_cross-library/
• Coverage report: target/site/jacoco/index.html
• Performance benchmarks: target/performance-report.json
• Code quality report: target/site/spotbugs.html
```

## Integration with Development Workflow

### Continuous Integration
```yaml
# .github/workflows/multi-agent-tests.yml
name: Multi-Agent System Tests

on: [push, pull_request]

jobs:
  test-agent-coordination:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v2
      - name: Setup Java
        uses: actions/setup-java@v2
        with:
          java-version: '17'
      - name: Run Simple Update Test
        run: /test-system simple-update
      - name: Run Cross-Library Test  
        run: /test-system cross-library
      - name: Upload Test Results
        uses: actions/upload-artifact@v2
        with:
          name: test-results
          path: test-scenarios/logs/
```

### Daily System Health Check
```bash
#!/bin/bash
# daily-system-test.sh

echo "🌅 Daily Multi-Agent System Health Check"
date

# Run all core scenarios
/test-system simple-update
/test-system cross-library

# Generate health report
echo "📊 System Health Report" > daily-health-report.md
echo "Date: $(date)" >> daily-health-report.md
echo "" >> daily-health-report.md

# Add metrics and status to report
grep "✅" test-scenarios/logs/latest/summary.log >> daily-health-report.md

echo "📧 Daily health check complete"
```

The test-system command provides comprehensive validation of multi-agent coordination and ensures system reliability across all components.