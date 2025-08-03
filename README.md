# Multi-Agent AI Development Framework

A **production-ready framework** for implementing hierarchical AI agent coordination in software development projects. Transform any codebase into a multi-agent managed system where specialized AI agents coordinate to handle complex development tasks.

## 🎯 What This Framework Provides

This framework enables **autonomous multi-agent coordination** for software development:

- **7 Specialized Agent Types** that can be adapted to any project domain
- **Agent Coordination Patterns** (sequential, parallel, conditional routing)
- **Quality Automation** with pre/post-change validation hooks
- **External AI Integration** bridge for Gemini API and Aider CLI
- **Rollback Capabilities** with comprehensive state management
- **Custom Commands** for orchestrating complex multi-component tasks

## 🏗️ Framework Architecture

```mermaid
graph TB
    subgraph "Your Main Project"
        MP[Main Application]
        MP --> L1[Library/Module 1]
        MP --> L2[Library/Module 2]
        MP --> L3[Service Component N]
    end
    
    subgraph "Multi-Agent Framework"
        AA[architect-agent<br/>Master Orchestrator]
        AA --> MA[module-agent-1<br/>Domain Specialist]
        AA --> MB[module-agent-2<br/>Domain Specialist]
        AA --> TA[testing-orchestrator<br/>Quality Coordinator]
        AA --> QA[code-quality-agent<br/>Standards Enforcer]
        AA --> IA[integration-bridge<br/>External AI Coordinator]
    end
    
    subgraph "External AI Tools"
        G[Gemini API]
        AI[Aider CLI]
        EXT[Other AI Tools]
    end
    
    MA -.-> L1
    MB -.-> L2
    TA -.-> MP
    QA -.-> MP
    IA -.-> G
    IA -.-> AI
    IA -.-> EXT
```

## 🚀 Quick Start Guide

### Prerequisites
- **Claude Code CLI** installed and configured
- **Git** repository for your project
- **Python 3.x** (for external AI integration)
- Your project's **build system** (Maven, npm, cargo, etc.)

### Installation Steps

1. **Clone this framework:**
   ```bash
   git clone <this-repo-url> multi-agent-framework
   cd multi-agent-framework
   ```

2. **Start Claude Code in the framework directory:**
   ```bash
   claude-code
   ```

3. **Tell Claude about your target project:**
   ```
   I want to apply this multi-agent framework to my project located at:
   - Main project: /path/to/your/main-project
   - Sub-projects/modules: 
     * /path/to/your/main-project/module-a (responsible for: authentication, user management)
     * /path/to/your/main-project/module-b (responsible for: data processing, analytics)
     * /path/to/your/other-project (responsible for: external API integration)
   
   My project uses: [Maven/npm/cargo/other] build system
   Testing approach: [describe your current testing setup]
   ```

4. **Let Claude analyze and adapt the framework:**
   Claude will auto-discover your project structure and adapt the agent configurations.

5. **Review and customize the adapted `.claude/` configuration** in your project.

## 📋 Framework Components

### Core Agent Types (Adaptable Templates)

| Agent Type | Current Example | Your Adaptation |
|------------|-----------------|-----------------|
| **architect-agent** | System orchestrator | *Adapts to your overall architecture* |
| **domain-specialist-agent** | math-library-agent, string-library-agent | *Becomes your module/service specialists* |
| **main-application-agent** | java-main-agent (Spring Boot) | *Adapts to your main app technology* |
| **testing-orchestrator-agent** | Test coordination | *Adapts to your testing framework* |
| **code-quality-agent** | Standards enforcement | *Adapts to your quality tools* |
| **integration-bridge-agent** | External AI coordination | *Configures for your external tools* |

### Custom Commands

- **`/orchestrate <task>`** - Complex multi-agent task coordination
- **`/test-system <scenario>`** - Multi-agent testing scenarios  
- **`/library-update <module> <task>`** - Targeted module updates

### Quality Automation Hooks

- **Pre-change validation** - System state verification before changes
- **Post-change testing** - Comprehensive validation after changes
- **CI integration** - Build server result monitoring and feedback

## 🔧 Adaptation Process

### 1. Project Discovery
The framework will analyze your project to understand:
- **Build system** (Maven, npm, cargo, make, etc.)
- **Module structure** and dependencies
- **Testing approach** and coverage
- **Quality tools** and CI setup
- **External integrations** and APIs

### 2. Agent Specialization
Each agent adapts to your project context:
- **Domain specialists** learn your module responsibilities
- **Technology agents** adapt to your stack (React, Spring Boot, Python, etc.)
- **Quality agents** integrate with your linting, testing, and CI tools

### 3. Command Customization
Commands adapt to your workflows:
- **Build commands** use your project's build system
- **Test execution** follows your testing patterns
- **Quality checks** use your existing tools (ESLint, SonarQube, etc.)

## 📚 Usage Scenarios

### Scenario 1: Feature Development
```
/orchestrate "Add user authentication with JWT tokens across frontend and backend"
```
**Agent Flow:**
1. `architect-agent` analyzes scope (frontend + backend + security)
2. `frontend-agent` implements login UI components
3. `backend-agent` adds JWT middleware and auth endpoints
4. `testing-orchestrator-agent` creates integration tests
5. `code-quality-agent` validates security practices

### Scenario 2: Refactoring
```
/orchestrate "Extract user service into separate microservice"
```
**Agent Flow:**
1. `architect-agent` designs extraction strategy
2. `backend-agent` creates new service structure
3. `integration-bridge-agent` uses external AI for dependency analysis
4. `testing-orchestrator-agent` ensures no regression
5. `code-quality-agent` validates architectural compliance

### Scenario 3: Quality Improvement
```
/test-system performance-regression
```
**Agent Flow:**
1. `testing-orchestrator-agent` runs performance test suite
2. `integration-bridge-agent` gets external AI optimization suggestions
3. `domain-specialists` implement performance improvements
4. `code-quality-agent` validates changes don't break functionality

## 🧪 Testing Philosophy & CI Integration

### Recommended Testing Strategy

Based on proven development practices, this framework supports:

#### Unit Tests
- **Purpose**: Document features and verify component behavior
- **Scope**: Individual functions, classes, and modules
- **Execution**: Part of local development workflow and git commit hooks
- **Coverage**: Aim for high coverage of business logic

#### Integration Tests
- **Purpose**: Verify component interactions and external dependencies
- **Approach**: Synthetic/minimal test data sets
- **Mocking**: Use tools like WireMock for external system stubbing
- **Documentation**: Expected interactions with 3rd party systems

#### Test Execution Tiers

1. **Local Development** (Fast feedback)
   - Unit tests + "cheap" integration tests
   - Git commit hooks to prevent regressions
   - Sub-5-minute execution time

2. **CI Pipeline** (Comprehensive validation)
   - Full test suite including expensive integration tests
   - Containerized/dockerized external dependencies
   - Database tests with larger datasets
   - Performance regression tests

3. **Agent Feedback Loop** (Autonomous quality)
   - Agents receive CI build results via hooks
   - LLM feedback on coding decisions and assumptions
   - Automatic documentation of problems and solutions
   - Prevention of "circular problem-solving"

### CI Integration Hooks

The framework can integrate with CI systems to provide real-time feedback:

```yaml
# Example: GitHub Actions integration
- name: Notify Agents of Build Results
  if: always()
  run: |
    curl -X POST "http://agent-bridge/ci-feedback" \
      -d '{"status": "${{ job.status }}", "details": "${{ steps.test.outputs.results }}"}'
```

## ⚠️ Important Adaptation Notes

### For LLMs Implementing This Framework

1. **🔍 Context Discovery**: Always scan the target project thoroughly before adaptation
2. **🎯 Domain Adaptation**: Agents must learn the specific domain and responsibilities of their assigned components
3. **🔧 Build System Integration**: Adapt all build commands to the target project's system
4. **📊 Quality Tool Integration**: Integrate with existing linting, testing, and quality tools
5. **💾 Conflict Resolution**: Existing `.claude/` configurations must be evaluated and merged carefully
6. **📋 Documentation Updates**: All agent prompts and commands must be updated with project-specific context

### For Developers

1. **📁 File Structure**: The example Java/Maven structure is just a template - adapt to your project
2. **🤖 Agent Roles**: The current agents (math-library, string-library) are examples - customize for your domains
3. **🔨 Build Commands**: All Maven commands should be replaced with your build system
4. **✅ Testing**: Implement the testing philosophy according to your project's needs and constraints

## 🛠️ Advanced Configuration

### External AI Integration

Configure external AI tools in `ai-integration/agent-config.yaml`:

```yaml
external_agents:
  gemini:
    type: api
    endpoint: "https://generativelanguage.googleapis.com/v1beta"
    auth:
      key_env_var: "GEMINI_API_KEY"
  
  aider:
    type: command
    executable: "aider"
    default_args: ["--model", "claude-3-opus"]
```

### Quality Automation

Customize validation hooks in `.claude/hooks/`:
- `pre-change-validation.sh` - Adapt to your project's pre-flight checks
- `post-change-test.sh` - Integrate with your testing and quality pipeline

### Agent Coordination Patterns

The framework supports multiple coordination patterns:

- **Sequential**: `task → agent1 → agent2 → validation`
- **Parallel**: `{agent1, agent2} → merge → validation`
- **Conditional**: `analyze → route_to_specialist → follow_up`

## 🤝 Contributing & Extension

### Adding New Agent Types

1. Create agent definition in `.claude/agents/your-agent.md`
2. Define coordination patterns with existing agents
3. Add relevant commands in `.claude/commands/`
4. Update this README with usage examples

### Framework Improvements

This framework is designed to evolve. Consider:
- **Multi-language support** for non-Java projects
- **Cloud-native integrations** for distributed development
- **Advanced AI model integrations** beyond Gemini and Aider
- **Visual coordination interfaces** for complex agent interactions

## 📖 Further Reading

- **Agent Definitions**: See `.claude/agents/` for detailed agent responsibilities
- **Command Reference**: See `.claude/commands/` for available coordination commands
- **Quality Automation**: See `.claude/hooks/` for validation and testing automation
- **External Integration**: See `ai-integration/` for external AI tool setup

---

**Transform your development workflow with autonomous AI agent coordination!** 🚀

This framework represents a proven approach to multi-agent software development, ready to be adapted to your specific project needs and development philosophy.