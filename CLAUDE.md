# Multi-Agent AI Development Framework - Claude Code Integration Guide

## Framework Overview

This is a **production-ready, reusable multi-agent framework** for transforming any software development project into an AI-managed system. The framework provides hierarchical agent coordination where specialized AI agents manage individual components while coordinating through an architect agent.

## 🚀 Framework Application Context

**IMPORTANT FOR LLMs**: This project serves as both:
1. **Working Example** - Demonstrates multi-agent coordination with Java/Maven
2. **Reusable Framework** - Template for applying to any project structure

### Current State: Example Implementation
- **Java/Maven multi-module project** with Spring Boot webapp
- **Libraries**: math-lib, string-lib (example domains)
- **18 comprehensive tests** across all modules
- **Complete agent system** with 7 specialized agents

### Framework Goal: Universal Application
- **Any programming language** (JavaScript, Python, Go, Rust, etc.)
- **Any project structure** (monorepo, microservices, traditional apps)
- **Any build system** (npm, Maven, Cargo, make, etc.)
- **Any domain** (web apps, APIs, data pipelines, desktop apps)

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

## 🔧 Framework Adaptation Process

**For LLMs applying this framework to new projects:**

### 1. Auto-Discovery Phase
```bash
# Discover target project structure
PROJECT_PATH="/path/to/target/project"
cd $PROJECT_PATH

# Run project discovery
find . -name "package.json" -o -name "pom.xml" -o -name "Cargo.toml" -o -name "requirements.txt"
find . -type d -name "src" -o -name "lib" -o -name "modules" -o -name "services"
```

### 2. Component Mapping
- **Identify project components** (frontend, backend, database, etc.)
- **Map to agent responsibilities** (domain specialists)
- **Understand technology stack** (build system, test framework)
- **Analyze dependencies** (internal and external)

### 3. Agent Customization
- **Use domain-specialist-agent-template.md** for creating component agents
- **Adapt architect-agent.md** for project-specific coordination
- **Update command definitions** with project's build system
- **Configure quality hooks** for project's testing approach

### 4. Critical Adaptation Notes

**⚠️ IMPORTANT**: The current implementation is **Java/Maven specific**. When applying to other projects:

- **Replace all Maven commands** (`mvn test`, `mvn clean install`) with appropriate build commands
- **Adapt agent domains** (math-library-agent → your-component-agent)
- **Update file paths** (libraries/math-lib → your/component/path)
- **Modify technology references** (Spring Boot → your framework)
- **Adapt quality tools** (SpotBugs → ESLint/PyLint/etc.)

## 🚀 Framework Application Examples

### JavaScript/React Project
```bash
# Build commands
npm run build → npm test → npm run lint

# Components
src/components → frontend-agent
src/api → backend-agent
src/utils → utility-agent
```

### Python/Django Project
```bash
# Build commands  
python manage.py test → pytest → flake8

# Components
apps/users → user-management-agent
apps/orders → order-processing-agent
apps/payments → payment-agent
```

### Go Microservices
```bash
# Build commands
go build → go test → golint

# Components
services/auth → authentication-agent
services/api → api-gateway-agent
services/data → data-service-agent
```

## 📋 Framework Reusability Features

### Proven Design Principles
- **Technology Agnostic**: Core coordination patterns work with any stack
- **Component Isolation**: Agents manage specific domains without interference
- **Quality Automation**: Adaptable validation hooks for any build system
- **External AI Integration**: Framework for incorporating Gemini, Aider, etc.
- **Rollback Capabilities**: Git-based state management for safe operations

### Coordination Patterns (Universal)
- **Sequential Chains**: `task → component-agent → testing → validation`
- **Parallel Execution**: `{frontend-agent, backend-agent} → integration → validation`
- **Conditional Routing**: `architect analyzes complexity → routes to appropriate specialists`
- **Quality Gates**: `pre-change validation → implementation → post-change testing`

### Adaptation Success Criteria
- [ ] All build commands work with target project's system
- [ ] Agent definitions reflect actual project components
- [ ] Quality hooks integrate with existing tools
- [ ] Test execution follows project's testing philosophy
- [ ] External integrations configured for project needs

---

**This framework transforms any development workflow into an autonomous multi-agent system while preserving project-specific practices and technologies.** 🚀