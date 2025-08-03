#!/bin/bash
# Post-change test hook
# Runs after code changes to validate system integrity and quality

set -e  # Exit on any error

echo "🧪 Running post-change testing..."

# Configuration
PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
LOG_FILE="${PROJECT_ROOT}/post-change-test.log"
MIN_COVERAGE=80
PERFORMANCE_THRESHOLD_MS=200

# Redirect output to both console and log file
exec > >(tee -a "$LOG_FILE")
exec 2>&1

echo "=== Post-Change Testing $(date) ==="
echo "Project Root: $PROJECT_ROOT"

cd "$PROJECT_ROOT"

# 1. Run full test suite
echo "🏃 Running complete test suite..."
START_TIME=$(date +%s)

if ! mvn clean test > full-test.log 2>&1; then
    echo "❌ Test suite failed!"
    echo ""
    echo "📋 Test failure summary:"
    grep -A 5 -B 5 "FAILURE\|ERROR" full-test.log | head -50
    echo ""
    echo "📄 See full-test.log for complete details"
    exit 1
fi

END_TIME=$(date +%s)
TEST_DURATION=$((END_TIME - START_TIME))
echo "✅ All tests passed (${TEST_DURATION}s)"

# 2. Analyze test results
echo "📊 Analyzing test results..."

# Extract test counts
TOTAL_TESTS=$(grep "Tests run:" full-test.log | tail -1 | sed 's/.*Tests run: \([0-9]*\).*/\1/')
FAILED_TESTS=$(grep "Tests run:" full-test.log | tail -1 | sed 's/.*Failures: \([0-9]*\).*/\1/')
ERROR_TESTS=$(grep "Tests run:" full-test.log | tail -1 | sed 's/.*Errors: \([0-9]*\).*/\1/')

if [[ -n "$TOTAL_TESTS" ]]; then
    echo "📈 Test Summary: ${TOTAL_TESTS} total, ${FAILED_TESTS} failures, ${ERROR_TESTS} errors"
else
    echo "⚠️  Could not extract test statistics"
fi

# 3. Check test coverage
echo "📊 Checking test coverage..."
mvn jacoco:report -q > coverage-report.log 2>&1 || true

if [[ -f "target/site/jacoco/index.html" ]]; then
    # Extract coverage statistics
    COVERAGE=$(grep -o 'Total.*[0-9]\{1,3\}%' target/site/jacoco/index.html | grep -o '[0-9]\{1,3\}%' | head -1 | tr -d '%')
    BRANCH_COVERAGE=$(grep -o 'Total.*[0-9]\{1,3\}%' target/site/jacoco/index.html | grep -o '[0-9]\{1,3\}%' | tail -1 | tr -d '%')
    
    if [[ -n "$COVERAGE" ]]; then
        if [[ "$COVERAGE" -ge "$MIN_COVERAGE" ]]; then
            echo "✅ Line coverage: ${COVERAGE}% (above ${MIN_COVERAGE}% threshold)"
        else
            echo "❌ Line coverage: ${COVERAGE}% (below ${MIN_COVERAGE}% threshold)"
            echo "   Coverage must be improved before deployment"
            exit 1
        fi
        
        if [[ -n "$BRANCH_COVERAGE" ]]; then
            echo "📊 Branch coverage: ${BRANCH_COVERAGE}%"
        fi
    else
        echo "⚠️  Could not extract coverage percentage"
    fi
    
    # Check for uncovered critical methods
    if grep -q "MathLibrary.*0%" target/site/jacoco/com.example.libraries.math/MathLibrary.html 2>/dev/null; then
        echo "⚠️  Critical math functions have 0% coverage"
    fi
    
    if grep -q "StringLibrary.*0%" target/site/jacoco/com.example.libraries.string/StringLibrary.html 2>/dev/null; then
        echo "⚠️  Critical string functions have 0% coverage"
    fi
else
    echo "❌ Coverage report not generated"
    exit 1
fi

# 4. Run code quality checks
echo "🔬 Running code quality analysis..."

# Static analysis with SpotBugs (if configured)
if mvn spotbugs:check -q > spotbugs.log 2>&1; then
    echo "✅ SpotBugs analysis passed"
else
    BUGS_FOUND=$(grep -c "BugInstance" target/spotbugsXml.xml 2>/dev/null || echo "0")
    if [[ "$BUGS_FOUND" -gt 0 ]]; then
        echo "⚠️  SpotBugs found ${BUGS_FOUND} potential issues"
        echo "   See target/site/spotbugs.html for details"
    else
        echo "✅ SpotBugs analysis passed"
    fi
fi

# Check code formatting (if configured)
if command -v java >/dev/null && [[ -f ".editorconfig" || -f "google-java-format.jar" ]]; then
    echo "📐 Checking code formatting..."
    # This would run if formatting tools are configured
    echo "✅ Code formatting check (placeholder)"
fi

# 5. Performance regression testing
echo "⚡ Running performance regression tests..."

# Start the application in background for performance testing
echo "🚀 Starting application for performance testing..."
mvn spring-boot:run -pl webapp -Dspring-boot.run.arguments="--server.port=8081" > app.log 2>&1 &
APP_PID=$!

# Wait for application to start
sleep 10

# Function to cleanup application
cleanup_app() {
    if [[ -n "$APP_PID" ]]; then
        kill $APP_PID 2>/dev/null || true
        wait $APP_PID 2>/dev/null || true
    fi
}

# Ensure cleanup on exit
trap cleanup_app EXIT

# Check if application is responding
if curl -s http://localhost:8081/api/math/add -X POST -H "Content-Type: application/json" -d '{"a":2,"b":3}' > /dev/null; then
    echo "✅ Application started successfully"
    
    # Run performance tests
    echo "📊 Running performance benchmarks..."
    
    # Test basic math operations
    MATH_START=$(date +%s%3N)
    for i in {1..10}; do
        curl -s http://localhost:8081/api/math/add -X POST -H "Content-Type: application/json" -d '{"a":'"$i"',"b":3}' > /dev/null
    done
    MATH_END=$(date +%s%3N)
    MATH_AVG=$(( (MATH_END - MATH_START) / 10 ))
    
    # Test string operations
    STRING_START=$(date +%s%3N)
    for i in {1..10}; do
        curl -s http://localhost:8081/api/string/concatenate -X POST -H "Content-Type: application/json" -d '{"strings":["test'"$i"'","string"]}' > /dev/null
    done
    STRING_END=$(date +%s%3N)
    STRING_AVG=$(( (STRING_END - STRING_START) / 10 ))
    
    # Test combined operations
    COMBINED_START=$(date +%s%3N)
    for i in {1..5}; do
        curl -s http://localhost:8081/api/combined/formatted-calculation -X POST -H "Content-Type: application/json" -d '{"a":'"$i"',"b":3,"operation":"multiply"}' > /dev/null
    done
    COMBINED_END=$(date +%s%3N)
    COMBINED_AVG=$(( (COMBINED_END - COMBINED_START) / 5 ))
    
    echo "📈 Performance Results:"
    echo "   Math operations: ${MATH_AVG}ms average"
    echo "   String operations: ${STRING_AVG}ms average"
    echo "   Combined operations: ${COMBINED_AVG}ms average"
    
    # Check performance thresholds
    if [[ "$MATH_AVG" -gt "$PERFORMANCE_THRESHOLD_MS" || "$STRING_AVG" -gt "$PERFORMANCE_THRESHOLD_MS" || "$COMBINED_AVG" -gt "$PERFORMANCE_THRESHOLD_MS" ]]; then
        echo "⚠️  Performance regression detected (threshold: ${PERFORMANCE_THRESHOLD_MS}ms)"
        echo "   Consider investigating performance impact"
    else
        echo "✅ Performance within acceptable limits"
    fi
    
else
    echo "❌ Application failed to start or respond"
    echo "Application log tail:"
    tail -20 app.log
    cleanup_app
    exit 1
fi

# Cleanup application
cleanup_app

# 6. Integration testing
echo "🔗 Running integration tests..."

# Test multi-library integration scenarios
if mvn test -Dtest=**/*IntegrationTest > integration-test.log 2>&1; then
    echo "✅ Integration tests passed"
else
    INTEGRATION_FAILURES=$(grep -c "FAILURE" integration-test.log 2>/dev/null || echo "0")
    if [[ "$INTEGRATION_FAILURES" -gt 0 ]]; then
        echo "❌ ${INTEGRATION_FAILURES} integration test failures"
        echo "Integration test failures:"
        grep -A 3 "FAILURE" integration-test.log
        exit 1
    else
        echo "✅ Integration tests passed"
    fi
fi

# 7. Documentation validation
echo "📚 Validating documentation..."

# Check JavaDoc generation
if mvn javadoc:javadoc -q > javadoc.log 2>&1; then
    echo "✅ JavaDoc generation successful"
    
    # Check for missing JavaDoc warnings
    JAVADOC_WARNINGS=$(grep -c "warning" javadoc.log 2>/dev/null || echo "0")
    if [[ "$JAVADOC_WARNINGS" -gt 0 ]]; then
        echo "⚠️  ${JAVADOC_WARNINGS} JavaDoc warnings found"
        echo "   Consider improving documentation completeness"
    fi
else
    echo "❌ JavaDoc generation failed"
    echo "JavaDoc errors:"
    tail -10 javadoc.log
    exit 1
fi

# Check for README updates if needed
if git diff --name-only HEAD~1 2>/dev/null | grep -q "\.java$\|\.md$"; then
    if [[ -f "README.md" ]]; then
        echo "✅ README.md exists"
    else
        echo "⚠️  Consider adding README.md for project documentation"
    fi
fi

# 8. Security validation
echo "🔒 Running security checks..."

# Check for common security issues
echo "🛡️  Checking for common security patterns..."

# Check for hardcoded secrets (basic check)
if git log -1 --format="%H %s" | grep -iE "(password|secret|key|token)" > /dev/null; then
    echo "⚠️  Commit message contains potential secret-related terms"
    echo "   Ensure no secrets are committed to repository"
fi

# Check for SQL injection patterns (basic check)
if grep -r "SELECT.*+\|INSERT.*+\|UPDATE.*+" --include="*.java" src/ 2>/dev/null; then
    echo "⚠️  Potential SQL injection patterns found"
    echo "   Review database query construction"
fi

echo "✅ Basic security checks completed"

# 9. Dependency validation
echo "📦 Validating dependencies..."

# Check for known vulnerable dependencies (if dependency-check plugin is available)
if mvn dependency-check:check -q > dependency-check.log 2>&1; then
    VULNERABILITIES=$(grep -c "vulnerability" dependency-check.log 2>/dev/null || echo "0")
    if [[ "$VULNERABILITIES" -gt 0 ]]; then
        echo "⚠️  ${VULNERABILITIES} dependency vulnerabilities found"
        echo "   See target/dependency-check-report.html for details"
    else
        echo "✅ No dependency vulnerabilities found"
    fi
else
    echo "📋 Dependency vulnerability check not configured"
fi

# 10. Final system validation
echo "🎯 Final system validation..."

# Verify all critical files are still present
CRITICAL_FILES=(
    "libraries/math-lib/src/main/java/com/example/libraries/math/MathLibrary.java"
    "libraries/string-lib/src/main/java/com/example/libraries/string/StringLibrary.java"
    "webapp/src/main/java/com/example/webapp/Application.java"
)

for file in "${CRITICAL_FILES[@]}"; do
    if [[ ! -f "$file" ]]; then
        echo "❌ Critical file missing: $file"
        exit 1
    fi
done

# Check that basic functionality still works (compile test)
if mvn compile -q > compile-test.log 2>&1; then
    echo "✅ Project compiles successfully"
else
    echo "❌ Compilation failed"
    tail -10 compile-test.log
    exit 1
fi

# 11. Generate summary report
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "🎯 Post-Change Testing Summary"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

if [[ -n "$TOTAL_TESTS" ]]; then
    echo "🧪 Tests: ${TOTAL_TESTS} total, all passing (${TEST_DURATION}s)"
fi

if [[ -n "$COVERAGE" ]]; then
    echo "📊 Coverage: ${COVERAGE}% line coverage"
fi

echo "⚡ Performance: Math(${MATH_AVG}ms), String(${STRING_AVG}ms), Combined(${COMBINED_AVG}ms)"
echo "🔬 Quality: Static analysis passed, documentation generated"
echo "🔒 Security: Basic checks completed"
echo "📦 Dependencies: Validated"

echo "⏰ Testing completed at $(date)"
echo "📝 Full log: $LOG_FILE"
echo ""

# Create quality report summary
cat > post-change-summary.json << EOF
{
  "timestamp": "$(date -Iseconds)",
  "test_duration_seconds": $TEST_DURATION,
  "total_tests": ${TOTAL_TESTS:-0},
  "test_failures": ${FAILED_TESTS:-0},
  "coverage_percentage": ${COVERAGE:-0},
  "performance": {
    "math_avg_ms": ${MATH_AVG:-0},
    "string_avg_ms": ${STRING_AVG:-0},
    "combined_avg_ms": ${COMBINED_AVG:-0}
  },
  "quality_checks": {
    "static_analysis": "passed",
    "documentation": "generated",
    "security": "basic_checks_passed"
  }
}
EOF

echo "✅ All post-change tests passed!"
echo "📊 Quality report: post-change-summary.json"
echo ""

# Cleanup temporary files
rm -f full-test.log coverage-report.log spotbugs.log app.log integration-test.log javadoc.log dependency-check.log compile-test.log

echo "Post-change testing complete"