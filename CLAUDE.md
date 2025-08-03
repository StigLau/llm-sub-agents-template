# Multi-Agent AI Architecture - Claude Code Integration Guide

## Project Overview

This is a **fully operational multi-agent AI system** for Java application management, designed as a **reusable framework**. The system demonstrates hierarchical agent coordination where specialized sub-agents manage individual library components while coordinating through an architect agent.

### Core Capabilities ✅
- **7 Specialized Agents**: Each with domain expertise (math, string, webapp, testing, quality, integration, architecture)
- **3 Custom Commands**: `/orchestrate`, `/test-system`, `/library-update` for different coordination patterns
- **External AI Integration**: Gemini API and Aider CLI bridges for advanced code analysis
- **Quality Automation**: Pre/post-change validation hooks with comprehensive testing
- **Multi-Agent Scenarios**: Automated coordination testing and validation
- **Production-Ready**: Complete with logging, error handling, and rollback mechanisms

### Current Architecture Status
- **Completion**: ✅ **100% Complete** - Fully operational multi-agent system
- **Components**: Working Java foundation + complete agent coordination layer
- **Testing**: All 18+ tests passing, multi-agent scenarios validated
- **Quality**: Comprehensive documentation, automated quality gates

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

## Git Workflow Preferences

- **Branch Strategy**: Each major feature/step implemented in separate branches for isolation
- **Commit Style**: Descriptive commits with clear scope and purpose
- **Current Status**: Complete implementation across all branches
- **⚠️ NEVER PUSH**: User handles all upstream pushes - Claude must NOT push to remote

## Development Commands

### Build System
- **Primary build**: `mvn clean install` (multi-module Maven project)
- **Run tests**: `mvn test`
- **Individual module**: `mvn test -pl libraries/math-lib`
- **Start webapp**: `mvn spring-boot:run -pl webapp`

### Quality Automation
- **Pre-change validation**: `.claude/hooks/pre-change-validation.sh`
- **Post-change testing**: `.claude/hooks/post-change-test.sh`
- **Static analysis**: `mvn spotbugs:check`
- **Test coverage**: `mvn jacoco:report`

### Multi-Agent Commands ⭐
- **Complex orchestration**: `/orchestrate <task-description>`
- **System validation**: `/test-system <scenario-name|all>`
- **Targeted updates**: `/library-update <library-name> <description>`
- **External AI integration**: `python ai-integration/external-agent-bridge.py <agent> <task> <description>`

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

## Critical Architecture Documentation

### Agent System Architecture
- **READ FIRST**: Individual agent files in `.claude/agents/` - Each agent has specific responsibilities and coordination patterns
- **Command Definitions**: `.claude/commands/` - Detailed usage patterns for orchestration, testing, and updates
- **Quality Gates**: `.claude/hooks/` - Automated validation ensuring system integrity

### External AI Integration
- **Gemini API**: Advanced code analysis, optimization suggestions, architectural review
- **Aider CLI**: Automated refactoring, code generation, pattern implementation
- **Configuration**: `ai-integration/agent-config.yaml` - Complete integration settings
- **Python Bridge**: `ai-integration/external-agent-bridge.py` - Production-ready external agent interface

## Framework Reusability ⭐

This system is designed to be **fully reusable across projects**:

### Quick Setup for New Projects
1. **Copy Structure**: `cp -r .claude/ <new-project>/`
2. **Adapt Agents**: Modify agent prompts in `.claude/agents/` for your domain
3. **Configure Integration**: Update `ai-integration/agent-config.yaml` 
4. **Test System**: Run `/test-system simple-update` to validate

### Key Design Principles
- **Isolated Agent Contexts**: Prevent knowledge pollution between specialists
- **Quality Automation**: Multi-checkpoint validation with rollback capabilities
- **External Tool Integration**: Seamless AI tool coordination via standardized interfaces
- **Production Ready**: Comprehensive logging, error handling, and monitoring

### Proven Coordination Patterns
- **Sequential Chains**: Dependencies between agent tasks
- **Parallel Execution**: Independent tasks processed simultaneously  
- **Conditional Routing**: Dynamic agent selection based on complexity analysis
- **Quality Gates**: Automated checkpoints ensuring standards compliance

---

**As the expert architect, my role is to help you implement your vision using this multi-agent framework. The system provides specialized agents that can coordinate to handle complex development tasks while maintaining quality and consistency.**