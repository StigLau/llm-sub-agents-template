# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a **multi-agent AI architecture proof of concept** for Java application management. The system demonstrates a hierarchical agent structure where specialized sub-agents manage individual library components while coordinating through an architect agent.

## Architecture

### Agent Structure
- **architect-agent**: Master orchestrator for system-wide design decisions and agent coordination
- **project-manager-agent**: Manages project-level tasks and development workflows
- **java-main-agent**: Specializes in Spring Boot web application development
- **math-library-agent**: Manages mathematical operations library
- **string-library-agent**: Manages string manipulation library
- **testing-orchestrator-agent**: Coordinates all testing activities
- **integration-bridge-agent**: Bridges communication with external AI agents (Gemini, Aider)
- **code-quality-agent**: Ensures code quality through static analysis

### Directory Structure
```
.claude/
├── agents/          # Agent definitions (*.md files)
├── commands/        # Custom commands (orchestrate, test-system, library-update)
└── hooks/          # Pre/post-change validation scripts

src/main/java/com/example/
├── webapp/         # Spring Boot main application
└── libraries/      # Shared library components

libraries/
├── math-lib/       # Mathematical operations library
└── string-lib/     # String manipulation library

test-scenarios/     # Multi-agent test scenarios
ai-integration/     # External agent bridge configuration
```

## Development Commands

### Build System
- **Primary build**: `mvn clean install` (multi-module Maven project)
- **Run tests**: `mvn test`
- **Individual module**: `mvn test -pl libraries/math-lib`
- **Start webapp**: `mvn spring-boot:run -pl webapp`

### Quality Checks
- **Static analysis**: `mvn spotbugs:check`
- **Code formatting**: `mvn com.github.ekryd.sortpom:sortpom-maven-plugin:sort`
- **Test coverage**: `mvn jacoco:report`

### Agent Commands
- **Complex orchestration**: `/orchestrate <task-description>`
- **System testing**: `/test-system <scenario-name|all>`
- **Library updates**: `/library-update <library-name> <description>`

## Agent Coordination Patterns

### Sequential Chain
`task → architect-agent → specific-library-agent → testing-orchestrator-agent`

### Parallel Execution
`architect-agent → {math-library-agent, string-library-agent} → integration → validation`

### Conditional Routing
`architect-agent → analyzes complexity → routes to appropriate specialist(s)`

## Multi-Agent Test Scenarios

### Scenario Types
1. **simple-update**: Single library modification (one agent)
2. **cross-library**: Feature requiring multiple library coordination
3. **breaking-change**: API changes affecting multiple components
4. **external-integration**: Testing external agent bridges (Gemini/Aider)

### Test Execution
- Scenarios defined in `test-scenarios/*.yaml`
- Automated via `testing-orchestrator-agent`
- Validates agent communication and task handoffs

## External Integration

### Supported External Agents
- **Gemini**: API-based integration for code review and optimization
- **Aider**: Command-line integration for refactoring and migrations
- **Configuration**: `ai-integration/agent-config.yaml`
- **Bridge**: `ai-integration/external-agent-bridge.py`

## Quality Standards

### Code Requirements
- **Java Style**: Google Java Style Guide
- **Test Coverage**: Minimum 80%
- **Documentation**: Complete JavaDoc for public APIs
- **Architecture**: Clear separation between webapp and libraries

### Validation Gates
- Pre-commit: Code formatting, basic static analysis, quick tests
- Pull request: Full static analysis, architecture compliance, comprehensive testing
- Post-change: Affected tests, quality checks, documentation updates

## Implementation Notes

This system is designed to be **fully reusable** - copy the `.claude/` directory structure to any Java project and adapt agent prompts for your specific domain. The architecture demonstrates how sub-agents can maintain specialized knowledge while coordinating through a central orchestrator for complex development tasks.

### Key Design Principles
- Isolated agent contexts prevent knowledge pollution
- Clear interfaces between library components
- Automated quality enforcement at multiple checkpoints
- Support for both internal coordination and external tool integration