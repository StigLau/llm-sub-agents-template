---
name: library-update
description: Targeted library updates with automatic testing and integration. Streamlined workflow for single-library modifications.
---

# Library Update Command

Provides a streamlined workflow for updating specific libraries with automatic validation, testing, and integration.

## Usage
```bash
/library-update <library-name> "<update-description>"
```

## Supported Libraries
- **math** - Mathematical operations library
- **string** - String manipulation and text processing library

## Purpose
- **Focused Updates**: Target specific library changes without full orchestration overhead
- **Automated Validation**: Comprehensive testing and quality checks
- **Integration Assurance**: Automatic webapp integration and endpoint updates
- **Quality Enforcement**: Ensure all changes meet established standards

## Examples

### Math Library Updates
```bash
/library-update math "Add factorial function with overflow protection"
```
**Execution Flow:**
1. **math-library-agent** analyzes request and implements factorial function
2. **math-library-agent** adds comprehensive unit tests (positive, zero, negative, overflow)
3. **java-main-agent** adds factorial endpoint to REST API
4. **testing-orchestrator-agent** validates integration and performance
5. **code-quality-agent** ensures documentation and standards compliance

```bash
/library-update math "Implement statistical functions: median, mode, variance"
```
**Execution Flow:**
1. **math-library-agent** implements three statistical functions
2. **math-library-agent** adds test cases for each function with edge cases
3. **java-main-agent** creates REST endpoints for statistical operations
4. **testing-orchestrator-agent** validates statistical accuracy
5. **code-quality-agent** reviews algorithm efficiency and documentation

```bash
/library-update math "Optimize multiplication performance for large numbers"
```
**Execution Flow:**
1. **math-library-agent** analyzes current multiplication implementation
2. **math-library-agent** implements optimized algorithm (possibly BigInteger for very large numbers)
3. **testing-orchestrator-agent** runs performance benchmarks
4. **code-quality-agent** validates performance improvement and maintains accuracy

### String Library Updates
```bash
/library-update string "Add email validation function"
```
**Execution Flow:**
1. **string-library-agent** implements email validation with regex
2. **string-library-agent** adds comprehensive test cases (valid/invalid emails, edge cases)
3. **java-main-agent** creates validation endpoint
4. **testing-orchestrator-agent** validates regex accuracy
5. **code-quality-agent** ensures security best practices

```bash
/library-update string "Implement advanced template engine with conditionals"
```
**Execution Flow:**
1. **string-library-agent** extends template processing with if/else logic
2. **string-library-agent** adds template compilation caching
3. **java-main-agent** updates template endpoints with new features
4. **testing-orchestrator-agent** validates template complexity scenarios
5. **code-quality-agent** reviews template security (injection prevention)

```bash
/library-update string "Add internationalization support for text formatting"
```
**Execution Flow:**
1. **string-library-agent** implements locale-aware formatting
2. **string-library-agent** adds multi-language test cases
3. **java-main-agent** adds locale parameter to formatting endpoints
4. **testing-orchestrator-agent** validates unicode and locale handling
5. **code-quality-agent** ensures proper character encoding

## Update Process Framework

### Phase 1: Analysis and Planning
```yaml
analysis_phase:
  duration: ~30 seconds
  responsible_agent: <library>-library-agent
  activities:
    - Parse update request and identify scope
    - Analyze existing code for integration points
    - Determine implementation strategy
    - Identify potential breaking changes
    - Plan testing approach
  outputs:
    - Implementation plan
    - Test strategy
    - Integration requirements
```

### Phase 2: Implementation
```yaml
implementation_phase:
  duration: ~2-5 minutes
  responsible_agent: <library>-library-agent
  activities:
    - Implement new functionality
    - Add comprehensive unit tests
    - Update JavaDoc documentation
    - Ensure error handling and edge cases
    - Maintain backward compatibility
  outputs:
    - New/modified library code
    - Unit test suite
    - Updated documentation
```

### Phase 3: Integration
```yaml
integration_phase:
  duration: ~1-2 minutes
  responsible_agent: java-main-agent
  activities:
    - Update service layer to expose new functionality
    - Create REST endpoints for new features
    - Implement proper error handling and validation
    - Add request/response examples
  outputs:
    - Updated service classes
    - New REST endpoints
    - Integration tests
```

### Phase 4: Validation
```yaml
validation_phase:
  duration: ~1-2 minutes
  responsible_agent: testing-orchestrator-agent
  activities:
    - Run complete test suite
    - Validate performance benchmarks
    - Check integration scenarios
    - Verify no regression in existing functionality
  outputs:
    - Test execution report
    - Performance metrics
    - Coverage analysis
```

### Phase 5: Quality Assurance
```yaml
quality_phase:
  duration: ~30 seconds
  responsible_agent: code-quality-agent
  activities:
    - Static analysis and code style validation
    - Documentation completeness check
    - Architecture compliance verification
    - Security review (if applicable)
  outputs:
    - Quality assessment report
    - Compliance verification
    - Security analysis
```

## Success Criteria

### Functional Requirements
- **New functionality works as specified** in the update description
- **All existing functionality preserved** - no breaking changes
- **Comprehensive test coverage** for new features (minimum 90%)
- **Error handling** for all edge cases and invalid inputs
- **Documentation** complete and accurate

### Technical Requirements
- **Performance**: New functionality performs within acceptable limits
- **Memory**: No memory leaks or excessive resource usage
- **Security**: Input validation and sanitization where applicable
- **Compatibility**: Maintains backward compatibility with existing API

### Integration Requirements
- **REST API**: New functionality exposed via appropriate endpoints
- **Service Layer**: Proper abstraction and error translation
- **Testing**: Integration tests validate end-to-end functionality
- **Documentation**: API documentation updated with examples

## Update Categories

### Feature Addition
```bash
/library-update math "Add trigonometric functions: sin, cos, tan"
```
**Pattern**: Extend library with new capabilities
**Validation**: Function accuracy, performance, edge cases

### Performance Optimization
```bash
/library-update string "Optimize concatenation for large strings using StringBuilder"
```
**Pattern**: Improve existing functionality performance
**Validation**: Performance benchmarks, memory usage, no functional changes

### Bug Fix
```bash
/library-update math "Fix division by zero handling in complex calculations"
```
**Pattern**: Correct existing behavior
**Validation**: Bug reproduction test, fix validation, regression prevention

### API Enhancement
```bash
/library-update string "Add overloaded methods for common use cases"
```
**Pattern**: Improve developer experience
**Validation**: Backward compatibility, documentation, ease of use

### Security Improvement
```bash
/library-update string "Add input sanitization for template processing"
```
**Pattern**: Enhance security posture
**Validation**: Security test cases, penetration testing, compliance

## Monitoring and Feedback

### Real-time Progress
```
🔧 Library Update: math - "Add factorial function"
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Phase 1: Analysis and Planning
✅ math-library-agent     │ Implementation plan complete (0.8s)

Phase 2: Implementation
✅ math-library-agent     │ Factorial function implemented (2.1s)
✅ math-library-agent     │ Unit tests added (1.3s)

Phase 3: Integration
🔄 java-main-agent        │ Adding REST endpoint... (0.5s elapsed)

Phases 4-5: Pending
Estimated completion: 2 minutes
```

### Completion Summary
```
✅ Library Update Complete: math - "Add factorial function"

📊 Implementation Summary:
• New function: MathLibrary.factorial(int n)
• Test cases: 8 comprehensive tests
• Performance: O(n) time complexity, validated up to n=170
• Integration: POST /api/math/factorial endpoint

🧪 Validation Results:
• Unit tests: 8/8 passing
• Integration tests: 3/3 passing  
• Performance: <1ms for n≤100, graceful degradation for larger values
• Coverage: 100% for new code, 87% overall (maintained)

🎯 Quality Metrics:
• Code style: ✅ Google Java Style compliant
• Documentation: ✅ Complete JavaDoc with examples
• Security: ✅ Input validation for negative numbers and overflow
• Architecture: ✅ Follows existing patterns

📂 Changes Made:
• libraries/math-lib/src/main/java/com/example/libraries/math/MathLibrary.java: +15 lines
• libraries/math-lib/src/test/java/com/example/libraries/math/MathLibraryTest.java: +32 lines
• webapp/src/main/java/com/example/webapp/service/MathService.java: +4 lines
• webapp/src/main/java/com/example/webapp/controller/ApiController.java: +12 lines
```

## Error Handling and Recovery

### Common Failure Scenarios

#### Implementation Failure
```
❌ Error in Phase 2: Implementation failed
Details: Compilation error in factorial function
Resolution: Review implementation, fix syntax errors, retry

Suggested fix:
- Check parameter validation logic
- Verify return type consistency
- Ensure proper exception handling
```

#### Test Failure
```
❌ Error in Phase 4: Test validation failed
Details: 2 unit tests failing for edge cases
Resolution: Review test failures, update implementation

Failed tests:
- factorial(-1): Expected IllegalArgumentException but got ArithmeticException
- factorial(171): Expected overflow handling but calculation succeeded
```

#### Integration Failure
```
❌ Error in Phase 3: REST endpoint integration failed
Details: Service layer cannot access new factorial method
Resolution: Check method visibility, update service layer imports

Action required:
- Ensure factorial method is public static
- Rebuild math-lib dependencies
- Update webapp service layer
```

### Rollback Strategy
```yaml
rollback_process:
  trigger: Any phase failure after implementation
  steps:
    1. Revert all code changes to last known good state
    2. Restore previous test suite
    3. Validate system returns to stable state
    4. Generate failure report with remediation suggestions
  automation: Automatic rollback on critical failures
  manual_override: Allow manual rollback via /rollback-update command
```

## Best Practices

### Update Description Guidelines
- **Be Specific**: "Add factorial function" vs "Add some math functions"
- **Include Requirements**: "with overflow protection", "supporting negative numbers"
- **Mention Performance**: "optimized for large inputs", "memory efficient"
- **Specify Scope**: "backward compatible", "breaking change for v2.0"

### When to Use Library Update vs Orchestrate
- **Use library-update for**:
  - Single library modifications
  - Focused feature additions
  - Performance optimizations
  - Bug fixes within one library

- **Use orchestrate for**:
  - Multi-library coordinated changes
  - Cross-system features
  - Major architectural changes
  - External AI integration tasks

The library-update command provides an efficient workflow for common development tasks while maintaining the quality and integration standards of the multi-agent system.