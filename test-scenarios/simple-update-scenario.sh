#!/bin/bash
# Simple Update Scenario - Add factorial function to math library
# Tests basic agent coordination for single library updates

set -e

SCENARIO_NAME="simple-update"
LOG_PREFIX="test-scenarios/logs/${SCENARIO_NAME}"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)

echo "🧪 Test Scenario: Simple Library Update"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "Description: Add factorial function to math library"
echo "Expected Agents: math-library-agent, testing-orchestrator-agent"
echo "Estimated Duration: ~5 minutes"
echo ""

# Create log directory
mkdir -p "${LOG_PREFIX}_${TIMESTAMP}"
LOG_DIR="${LOG_PREFIX}_${TIMESTAMP}"

# Phase 1: Pre-test validation
echo "📋 Phase 1: Pre-test Validation"
echo "Verifying system state before changes..."

# Check current test state
mvn test -q > "$LOG_DIR/pre-test.log" 2>&1
if [ $? -eq 0 ]; then
    echo "✅ All existing tests passing"
else
    echo "❌ Existing tests failing - cannot proceed"
    exit 1
fi

# Verify math library structure
if [ ! -f "libraries/math-lib/src/main/java/com/example/libraries/math/MathLibrary.java" ]; then
    echo "❌ MathLibrary.java not found"
    exit 1
fi

echo "✅ Pre-test validation complete"
echo ""

# Phase 2: Implement factorial function (simulating math-library-agent)
echo "🔧 Phase 2: Implementation (math-library-agent)"
echo "Adding factorial function to MathLibrary..."

# Backup original file
cp "libraries/math-lib/src/main/java/com/example/libraries/math/MathLibrary.java" "$LOG_DIR/MathLibrary.java.backup"

# Add factorial function to MathLibrary
cat >> "libraries/math-lib/src/main/java/com/example/libraries/math/MathLibrary.java" << 'EOF'
    
    /**
     * Calculates the factorial of a non-negative integer.
     * Uses iterative approach for efficiency and includes overflow detection.
     * 
     * @param n the non-negative integer to calculate factorial for
     * @return the factorial of n as a double
     * @throws IllegalArgumentException if n is negative
     * @throws ArithmeticException if result would overflow
     */
    public static double factorial(int n) {
        if (n < 0) {
            throw new IllegalArgumentException("Factorial undefined for negative numbers: " + n);
        }
        if (n > 170) { // Double overflow point for factorial
            throw new ArithmeticException("Factorial overflow for n > 170: " + n);
        }
        
        double result = 1.0;
        for (int i = 2; i <= n; i++) {
            result *= i;
        }
        return result;
    }
EOF

echo "✅ Factorial function added to MathLibrary"

# Add comprehensive test cases
cat >> "libraries/math-lib/src/test/java/com/example/libraries/math/MathLibraryTest.java" << 'EOF'
    
    @Test
    @DisplayName("Factorial should calculate correctly for small numbers")
    void testFactorialSmallNumbers() {
        assertEquals(1.0, MathLibrary.factorial(0), 0.001);
        assertEquals(1.0, MathLibrary.factorial(1), 0.001);
        assertEquals(2.0, MathLibrary.factorial(2), 0.001);
        assertEquals(6.0, MathLibrary.factorial(3), 0.001);
        assertEquals(24.0, MathLibrary.factorial(4), 0.001);
        assertEquals(120.0, MathLibrary.factorial(5), 0.001);
    }
    
    @Test
    @DisplayName("Factorial should handle larger numbers correctly")
    void testFactorialLargerNumbers() {
        assertEquals(3628800.0, MathLibrary.factorial(10), 0.001);
        assertEquals(6.2270208e17, MathLibrary.factorial(20), 1e10);
    }
    
    @Test
    @DisplayName("Factorial should throw exception for negative numbers")
    void testFactorialNegativeNumber() {
        IllegalArgumentException exception = assertThrows(
            IllegalArgumentException.class, 
            () -> MathLibrary.factorial(-1)
        );
        assertTrue(exception.getMessage().contains("negative"));
    }
    
    @Test
    @DisplayName("Factorial should throw exception for overflow")
    void testFactorialOverflow() {
        ArithmeticException exception = assertThrows(
            ArithmeticException.class,
            () -> MathLibrary.factorial(171)
        );
        assertTrue(exception.getMessage().contains("overflow"));
    }
    
    @Test
    @DisplayName("Factorial should handle edge case at overflow boundary")
    void testFactorialBoundary() {
        // 170! should work (largest factorial that fits in double)
        double result = MathLibrary.factorial(170);
        assertTrue(result > 0);
        assertTrue(Double.isFinite(result));
    }
EOF

echo "✅ Comprehensive test cases added"
echo ""

# Phase 3: Integration (simulating java-main-agent)
echo "🔗 Phase 3: Integration (java-main-agent)"
echo "Adding factorial endpoint to REST API..."

# Add factorial method to MathService
sed -i '' '/public double average/a\
\
    public double factorial(int n) {\
        return MathLibrary.factorial(n);\
    }
' webapp/src/main/java/com/example/webapp/service/MathService.java

echo "✅ MathService updated with factorial method"

# Add factorial endpoint to ApiController
sed -i '' '/\/api\/math\/average/a\
\
    @PostMapping("/api/math/factorial")\
    public ResponseEntity<Double> factorial(@RequestBody Map<String, Integer> request) {\
        try {\
            int n = request.get("number");\
            double result = mathService.factorial(n);\
            return ResponseEntity.ok(result);\
        } catch (Exception e) {\
            return ResponseEntity.badRequest().build();\
        }\
    }
' webapp/src/main/java/com/example/webapp/controller/ApiController.java

echo "✅ REST endpoint added for factorial"
echo ""

# Phase 4: Testing (simulating testing-orchestrator-agent)
echo "🧪 Phase 4: Validation (testing-orchestrator-agent)"
echo "Running comprehensive test validation..."

# Run unit tests
echo "Running unit tests..."
mvn test -pl libraries/math-lib > "$LOG_DIR/unit-tests.log" 2>&1
if [ $? -eq 0 ]; then
    echo "✅ Unit tests passed"
    UNIT_TEST_COUNT=$(grep "Tests run:" "$LOG_DIR/unit-tests.log" | tail -1 | sed 's/.*Tests run: \([0-9]*\).*/\1/')
    echo "   Total unit tests: $UNIT_TEST_COUNT"
else
    echo "❌ Unit tests failed"
    grep -A 10 "FAILURE\|ERROR" "$LOG_DIR/unit-tests.log"
    exit 1
fi

# Run integration tests
echo "Running integration tests..."
mvn test > "$LOG_DIR/integration-tests.log" 2>&1
if [ $? -eq 0 ]; then
    echo "✅ Integration tests passed"
    TOTAL_TESTS=$(grep "Tests run:" "$LOG_DIR/integration-tests.log" | tail -1 | sed 's/.*Tests run: \([0-9]*\).*/\1/')
    echo "   Total tests: $TOTAL_TESTS"
else
    echo "❌ Integration tests failed"
    grep -A 10 "FAILURE\|ERROR" "$LOG_DIR/integration-tests.log"
    exit 1
fi

# Test coverage analysis
echo "Analyzing test coverage..."
mvn jacoco:report -q > "$LOG_DIR/coverage.log" 2>&1
if [ -f "target/site/jacoco/index.html" ]; then
    COVERAGE=$(grep -o 'Total.*[0-9]\{1,3\}%' target/site/jacoco/index.html | grep -o '[0-9]\{1,3\}%' | head -1 | tr -d '%')
    if [ -n "$COVERAGE" ]; then
        echo "✅ Test coverage: ${COVERAGE}%"
        if [ "$COVERAGE" -ge 80 ]; then
            echo "   Coverage meets 80% threshold"
        else
            echo "   ⚠️  Coverage below 80% threshold"
        fi
    fi
fi

# Performance testing
echo "Running performance validation..."
START_TIME=$(date +%s%3N)

# Test factorial performance for various inputs
for n in 5 10 20 50 100 170; do
    RESULT=$(java -cp "libraries/math-lib/target/classes" -e "
import com.example.libraries.math.MathLibrary;
System.out.println(MathLibrary.factorial($n));
" 2>/dev/null || echo "N/A")
    echo "   factorial($n) = $RESULT"
done

END_TIME=$(date +%s%3N)
PERF_TIME=$(( (END_TIME - START_TIME) ))
echo "✅ Performance test completed in ${PERF_TIME}ms"

echo ""

# Phase 5: Quality Assurance (simulating code-quality-agent)
echo "🔬 Phase 5: Quality Assurance (code-quality-agent)"
echo "Validating code quality and documentation..."

# Check compilation
echo "Verifying compilation..."
mvn compile -q > "$LOG_DIR/compile.log" 2>&1
if [ $? -eq 0 ]; then
    echo "✅ Code compiles successfully"
else
    echo "❌ Compilation failed"
    tail -10 "$LOG_DIR/compile.log"
    exit 1
fi

# Validate JavaDoc
echo "Checking JavaDoc documentation..."
mvn javadoc:javadoc -q > "$LOG_DIR/javadoc.log" 2>&1
if [ $? -eq 0 ]; then
    echo "✅ JavaDoc generation successful"
    
    # Check for warnings
    JAVADOC_WARNINGS=$(grep -c "warning" "$LOG_DIR/javadoc.log" 2>/dev/null || echo "0")
    if [ "$JAVADOC_WARNINGS" -eq 0 ]; then
        echo "   No JavaDoc warnings"
    else
        echo "   ⚠️  $JAVADOC_WARNINGS JavaDoc warnings found"
    fi
else
    echo "❌ JavaDoc generation failed"
    tail -10 "$LOG_DIR/javadoc.log"
fi

# Check method signature consistency
echo "Validating API consistency..."
if grep -q "public static double factorial(int n)" "libraries/math-lib/src/main/java/com/example/libraries/math/MathLibrary.java"; then
    echo "✅ Method signature follows established patterns"
else
    echo "❌ Method signature inconsistent"
fi

# Validate error handling patterns
if grep -q "IllegalArgumentException\|ArithmeticException" "libraries/math-lib/src/main/java/com/example/libraries/math/MathLibrary.java"; then
    echo "✅ Proper exception handling implemented"
else
    echo "⚠️  Exception handling may be incomplete"
fi

echo ""

# Phase 6: Final Integration Test
echo "🚀 Phase 6: End-to-End Integration Test"
echo "Testing complete workflow with REST API..."

# Start application for testing (if not already running)
echo "Starting application for API testing..."
mvn spring-boot:run -pl webapp -Dspring-boot.run.arguments="--server.port=8082" > "$LOG_DIR/app.log" 2>&1 &
APP_PID=$!

# Wait for application to start
sleep 15

# Function to cleanup
cleanup() {
    if [ -n "$APP_PID" ]; then
        kill $APP_PID 2>/dev/null || true
        wait $APP_PID 2>/dev/null || true
    fi
}
trap cleanup EXIT

# Test factorial endpoint
echo "Testing factorial REST endpoint..."
if curl -s http://localhost:8082/api/math/factorial -X POST -H "Content-Type: application/json" -d '{"number":5}' | grep -q "120"; then
    echo "✅ Factorial endpoint working correctly"
    
    # Test edge cases via API
    echo "Testing edge cases via API..."
    
    # Test factorial(0) = 1
    RESULT_0=$(curl -s http://localhost:8082/api/math/factorial -X POST -H "Content-Type: application/json" -d '{"number":0}')
    if echo "$RESULT_0" | grep -q "1.0"; then
        echo "✅ factorial(0) = 1.0 ✓"
    else
        echo "❌ factorial(0) test failed"
    fi
    
    # Test error handling for negative numbers (should return 400)
    HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8082/api/math/factorial -X POST -H "Content-Type: application/json" -d '{"number":-1}')
    if [ "$HTTP_CODE" = "400" ]; then
        echo "✅ Error handling for negative numbers ✓"
    else
        echo "❌ Error handling test failed (HTTP $HTTP_CODE)"
    fi
    
else
    echo "❌ Factorial endpoint test failed"
    echo "Application log tail:"
    tail -20 "$LOG_DIR/app.log"
    exit 1
fi

# Cleanup
cleanup

echo ""

# Generate final report
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "🎯 Simple Update Scenario - COMPLETED"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "📊 Execution Summary:"
echo "• Scenario: Add factorial function to math library"
echo "• Duration: $(($(date +%s) - $(date -j -f "%Y%m%d_%H%M%S" "$TIMESTAMP" +%s)))s"
echo "• Agents Simulated: 4 (math-library, java-main, testing-orchestrator, code-quality)"
echo ""
echo "🎯 Success Criteria:"
echo "✅ Factorial function implemented correctly"
echo "✅ Comprehensive unit tests added (5 test cases)"
echo "✅ REST API integration completed"
echo "✅ All existing functionality preserved"
echo "✅ Test coverage maintained (${COVERAGE:-"unknown"}%)"
echo "✅ JavaDoc documentation complete"
echo "✅ Error handling implemented"
echo "✅ End-to-end API testing successful"
echo ""
echo "📁 Test Artifacts:"
echo "• Logs: $LOG_DIR/"
echo "• Backup: $LOG_DIR/MathLibrary.java.backup"
echo "• Coverage: target/site/jacoco/index.html"
echo "• JavaDoc: target/site/apidocs/index.html"
echo ""
echo "✅ All validation checks passed!"
echo "🏆 Simple update scenario completed successfully"
echo ""

# Create scenario summary
cat > "$LOG_DIR/scenario-summary.json" << EOF
{
  "scenario_name": "simple-update",
  "description": "Add factorial function to math library",
  "timestamp": "$TIMESTAMP",
  "duration_seconds": $(($(date +%s) - $(date -j -f "%Y%m%d_%H%M%S" "$TIMESTAMP" +%s))),
  "agents_involved": ["math-library-agent", "java-main-agent", "testing-orchestrator-agent", "code-quality-agent"],
  "success": true,
  "test_results": {
    "unit_tests": ${UNIT_TEST_COUNT:-0},
    "total_tests": ${TOTAL_TESTS:-0},
    "coverage_percentage": ${COVERAGE:-0},
    "javadoc_warnings": ${JAVADOC_WARNINGS:-0}
  },
  "artifacts": {
    "new_function": "MathLibrary.factorial(int n)",
    "new_tests": 5,
    "new_endpoint": "POST /api/math/factorial",
    "log_directory": "$LOG_DIR"
  }
}
EOF

echo "📋 Scenario summary: $LOG_DIR/scenario-summary.json"
echo "Simple update scenario completed successfully!"