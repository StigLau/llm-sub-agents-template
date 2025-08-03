---
name: orchestrate
description: Main orchestration command for complex multi-agent tasks. Triggers the architect-agent to analyze and coordinate specialized agents.
---

# Orchestrate Command

Triggers the architect-agent to analyze complex tasks and coordinate multiple specialized agents for implementation.

## Usage
```bash
/orchestrate <task-description>
```

## Purpose
- **Complex Task Management**: Handle tasks requiring multiple library changes or cross-component coordination
- **Agent Coordination**: Automatically determine which agents need to be involved
- **Quality Assurance**: Ensure proper testing and validation across all changes
- **Architectural Consistency**: Maintain system integrity during complex changes

## Examples

### Simple Multi-Library Feature
```bash
/orchestrate "Add statistical functions to math library with formatted output templates"
```
**Expected Flow:**
1. **architect-agent** analyzes scope (math + string libraries)
2. **math-library-agent** implements statistical functions (mean, median, mode, variance)
3. **string-library-agent** adds number formatting templates
4. **java-main-agent** creates REST endpoints for new functionality
5. **testing-orchestrator-agent** validates integration
6. **code-quality-agent** ensures standards compliance

### Cross-System Refactoring
```bash
/orchestrate "Implement caching layer across all libraries with performance monitoring"
```
**Expected Flow:**
1. **architect-agent** designs caching strategy and coordination plan
2. **math-library-agent** adds caching to expensive calculations
3. **string-library-agent** implements template compilation caching
4. **java-main-agent** integrates caching infrastructure (Redis/in-memory)
5. **testing-orchestrator-agent** validates performance improvements
6. **code-quality-agent** reviews caching implementation patterns

### External AI Integration
```bash
/orchestrate "Optimize all library performance using external AI code review"
```
**Expected Flow:**
1. **architect-agent** creates optimization strategy
2. **integration-bridge-agent** coordinates with Gemini for code analysis
3. **integration-bridge-agent** uses Aider for automated optimizations
4. **math-library-agent** + **string-library-agent** implement suggested improvements
5. **testing-orchestrator-agent** validates performance gains
6. **code-quality-agent** ensures optimization quality

### Breaking Change Management
```bash
/orchestrate "Migrate math library to BigDecimal for high precision with backward compatibility"
```
**Expected Flow:**
1. **architect-agent** designs migration strategy with deprecation plan
2. **math-library-agent** implements BigDecimal versions alongside existing methods
3. **string-library-agent** adds BigDecimal formatting support
4. **java-main-agent** updates service layer with version negotiation
5. **testing-orchestrator-agent** validates both old and new APIs
6. **code-quality-agent** ensures migration documentation and standards

## Task Analysis Framework

The architect-agent uses this framework to process orchestration requests:

### 1. Complexity Classification
- **Simple**: Single library, isolated change
- **Standard**: Multi-library coordination, well-defined patterns
- **Complex**: System-wide changes, new architectural patterns

### 2. Component Impact Analysis
```yaml
affected_components:
  - math-lib: [new functions, performance changes, API modifications]
  - string-lib: [formatting, templates, validation]
  - webapp: [new endpoints, service layer changes, error handling]
  - testing: [new test scenarios, performance benchmarks]
  - documentation: [API docs, migration guides]
```

### 3. Agent Allocation Strategy
```yaml
coordination_pattern: parallel | sequential | conditional
agents_required:
  - architect-agent: [design, coordination, validation]
  - math-library-agent: [implementation, testing]
  - string-library-agent: [formatting, templates]
  - java-main-agent: [integration, REST API]
  - testing-orchestrator-agent: [validation, scenarios]
  - code-quality-agent: [standards, review]
  - integration-bridge-agent: [external AI, optimization]
```

### 4. Success Criteria Definition
```yaml
acceptance_criteria:
  - All existing tests continue to pass
  - New functionality has comprehensive test coverage
  - Performance regression < 10% (or improvement documented)
  - Documentation updated and complete
  - Code quality standards maintained
  - Backward compatibility preserved (or migration path provided)
```

## Orchestration Patterns

### Sequential Pattern
```
Task → architect-agent → agent1 → agent2 → agent3 → validation
```
**Use Case**: Dependencies between agent tasks, linear workflow
**Example**: API design → implementation → integration → testing

### Parallel Pattern
```
Task → architect-agent → {agent1, agent2, agent3} → merge → validation
```
**Use Case**: Independent tasks that can be done simultaneously
**Example**: Parallel library updates that don't interact

### Conditional Pattern
```
Task → architect-agent → analysis → route_to_specialist → conditional_follow_up
```
**Use Case**: Complex tasks requiring decision points
**Example**: Performance optimization requiring external analysis

### Hybrid Pattern
```
Task → architect-agent → {parallel_phase1} → sequential_phase2 → {parallel_phase3} → validation
```
**Use Case**: Complex multi-phase projects
**Example**: Feature development with design → implementation → integration phases

## Quality Gates and Validation

### Phase Gates
Each orchestration includes automatic quality gates:

1. **Design Gate**: Architecture review and approval
2. **Implementation Gate**: Code review and unit testing
3. **Integration Gate**: Cross-component testing
4. **Performance Gate**: Regression and benchmark validation
5. **Documentation Gate**: Complete documentation review
6. **Final Gate**: End-to-end validation and approval

### Rollback Strategy
If any phase fails:
1. **Automatic Rollback**: Revert all changes to last known good state
2. **Failure Analysis**: Document what went wrong and why
3. **Recovery Plan**: Provide steps to fix issues and retry
4. **Learning Integration**: Update orchestration patterns based on failures

## Monitoring and Reporting

### Real-time Progress Tracking
```
🚀 Orchestration: "Add statistical functions with formatted output"
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

✅ architect-agent     │ Design complete - 5 agents coordinated
🔄 math-library-agent  │ Implementing statistical functions... (60%)
🔄 string-library-agent│ Adding number formatting templates... (40%)
⏳ java-main-agent     │ Waiting for library implementations
⏳ testing-orchestrator│ Waiting for implementations
⏳ code-quality-agent  │ Waiting for code review

Estimated completion: 15 minutes
```

### Completion Summary
```
✅ Orchestration Complete: "Add statistical functions with formatted output"

📊 Results Summary:
• math-library-agent: Added 6 statistical functions with comprehensive tests
• string-library-agent: Added 4 number formatting templates
• java-main-agent: Created 6 new REST endpoints with proper error handling
• testing-orchestrator-agent: 24 new tests added, all passing
• code-quality-agent: All quality gates passed, documentation complete

⚡ Performance Impact: +2ms average response time (within acceptable limits)
📈 Test Coverage: Maintained at 87% (above 80% threshold)
🎯 Quality Score: 94/100 (no issues found)

🔗 Integration Points Validated:
• Math calculations → String formatting: ✅
• REST API → Library integration: ✅
• Error handling → User messaging: ✅
```

## Best Practices

### Task Description Guidelines
- **Be Specific**: "Add factorial function" vs "Add math stuff"
- **Include Context**: Mention performance requirements, compatibility needs
- **Define Scope**: Specify which components should be affected
- **Set Quality Expectations**: Performance, testing, documentation requirements

### When to Use Orchestrate
- **Multi-component changes** requiring coordination
- **New feature development** spanning multiple libraries
- **Performance optimization** across the system
- **Breaking changes** requiring careful migration
- **External AI integration** for complex tasks

### When NOT to Use Orchestrate
- **Simple single-library changes** (use direct agent communication)
- **Bug fixes** in isolated components
- **Documentation updates** only
- **Configuration changes** without code impact

The orchestrate command is the primary interface for complex development tasks that require the full power of the multi-agent system.