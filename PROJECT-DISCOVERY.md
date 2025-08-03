# Project Discovery & Adaptation Guide

This guide provides instructions for LLMs to automatically discover project structure and adapt the multi-agent framework to any codebase.

## 🎯 Overview

The framework adaptation process involves:
1. **Project Structure Discovery** - Understanding the target project
2. **Technology Stack Analysis** - Identifying languages, frameworks, and tools
3. **Component Mapping** - Mapping project components to agent responsibilities
4. **Agent Customization** - Adapting agent definitions to project context
5. **Validation** - Ensuring the adapted framework works correctly

## 🔍 Phase 1: Project Structure Discovery

### Primary Discovery Commands

```bash
# 1. Identify project type and build system
echo "=== Discovering Project Type ==="
find . -maxdepth 2 -name "package.json" -o -name "pom.xml" -o -name "Cargo.toml" -o -name "requirements.txt" -o -name "go.mod" -o -name "composer.json" -o -name "Gemfile" -o -name "*.sln" -o -name "*.csproj"

# 2. Find build configuration files
echo "=== Build System Discovery ==="
find . -maxdepth 3 -name "Makefile" -o -name "build.gradle" -o -name "CMakeLists.txt" -o -name "webpack.config.*" -o -name "vite.config.*" -o -name "rollup.config.*"

# 3. Discover source code structure
echo "=== Source Code Structure ==="
find . -type d \( -name "src" -o -name "lib" -o -name "libraries" -o -name "modules" -o -name "services" -o -name "components" -o -name "packages" \) | head -20

# 4. Identify test directories
echo "=== Test Structure ==="
find . -type d \( -name "test" -o -name "tests" -o -name "__tests__" -o -name "spec" \) | head -10

# 5. Find configuration files
echo "=== Configuration Discovery ==="
find . -maxdepth 2 -name "*.config.*" -o -name ".*rc" -o -name ".env*" -o -name "*.toml" -o -name "*.yml" -o -name "*.yaml" | grep -v node_modules | head -15
```

### Technology Stack Analysis

```bash
# Programming languages used
echo "=== Language Analysis ==="
find . -name "*.js" -o -name "*.ts" -o -name "*.jsx" -o -name "*.tsx" | wc -l | xargs echo "JavaScript/TypeScript files:"
find . -name "*.java" | wc -l | xargs echo "Java files:"
find . -name "*.py" | wc -l | xargs echo "Python files:"
find . -name "*.go" | wc -l | xargs echo "Go files:"
find . -name "*.rs" | wc -l | xargs echo "Rust files:"
find . -name "*.cs" | wc -l | xargs echo "C# files:"
find . -name "*.cpp" -o -name "*.c" -o -name "*.h" | wc -l | xargs echo "C/C++ files:"

# Framework detection
echo "=== Framework Detection ==="
grep -r "react\|vue\|angular\|svelte" package.json 2>/dev/null | head -5
grep -r "spring\|springboot" pom.xml build.gradle 2>/dev/null | head -5
grep -r "express\|fastify\|koa\|nest" package.json 2>/dev/null | head -5
grep -r "django\|flask\|fastapi" requirements.txt setup.py 2>/dev/null | head -5
```

### Dependency Analysis

```bash
# Internal dependencies and project structure
echo "=== Internal Dependencies ==="
find . -name "*.js" -o -name "*.ts" -o -name "*.java" -o -name "*.py" | xargs grep -l "import.*\.\." | head -10
find . -name "*.js" -o -name "*.ts" | xargs grep -h "from.*/" | sort | uniq | head -15

# External dependencies
echo "=== External Dependencies ==="
[ -f package.json ] && cat package.json | jq '.dependencies' 2>/dev/null
[ -f pom.xml ] && grep -A 5 -B 1 "<dependency>" pom.xml | head -20
[ -f requirements.txt ] && head -10 requirements.txt
[ -f Cargo.toml ] && grep -A 10 "\[dependencies\]" Cargo.toml
```

## 🗺️ Phase 2: Component Mapping

### Automatic Component Detection

```bash
# Identify logical components
echo "=== Component Detection ==="

# Method 1: Directory-based components
find . -type d -mindepth 2 -maxdepth 3 | grep -E "(src|lib)/" | head -15

# Method 2: Package-based components (for monorepos)
find . -name "package.json" | grep -v node_modules | xargs -I {} dirname {} | head -10

# Method 3: Module-based components (Java/Maven)
find . -name "pom.xml" | grep -v target | xargs -I {} dirname {} | head -10

# Method 4: Namespace-based components
find . -name "*.py" | xargs grep -h "^import\|^from" | cut -d' ' -f2 | cut -d'.' -f1 | sort | uniq -c | sort -nr | head -10
```

### Component Responsibility Analysis

```python
# Python script for analyzing component responsibilities
import os
import re
from collections import defaultdict

def analyze_component_responsibilities():
    """Analyze what each component is responsible for based on file names and imports"""
    
    components = defaultdict(set)
    
    # Walk through project files
    for root, dirs, files in os.walk('.'):
        # Skip common ignore directories
        dirs[:] = [d for d in dirs if d not in ['node_modules', 'target', '__pycache__', '.git']]
        
        for file in files:
            if file.endswith(('.js', '.ts', '.java', '.py', '.go')):
                filepath = os.path.join(root, file)
                
                # Extract component from path
                path_parts = filepath.split(os.sep)
                if len(path_parts) > 2:
                    component = path_parts[1] if path_parts[1] != 'src' else path_parts[2]
                    
                    # Analyze file for domain indicators
                    try:
                        with open(filepath, 'r', encoding='utf-8') as f:
                            content = f.read()
                            
                            # Look for domain keywords
                            keywords = re.findall(r'\b(?:user|auth|payment|order|product|service|api|database|model|controller|handler)\w*\b', content.lower())
                            components[component].update(keywords)
                    except:
                        pass
    
    return components

# Run analysis
components = analyze_component_responsibilities()
for comp, keywords in components.items():
    print(f"{comp}: {', '.join(list(keywords)[:5])}")
```

## 🔧 Phase 3: Agent Customization

### Generate Specialized Agents

Based on discovery, create agent definitions for each major component:

```python
def generate_agent_definition(component_name, component_path, responsibilities, tech_stack):
    """Generate agent definition based on discovered component"""
    
    template = f"""---
name: {component_name}-agent
description: Specialist agent for {component_name} component - {', '.join(responsibilities[:3])}
tools: read_file, write_file, search_files, run_command
model: sonnet
---

You are the {component_name.title()} Specialist Agent responsible for:

**Component Path**: `{component_path}`
**Technology Stack**: {tech_stack}
**Primary Responsibilities**: {', '.join(responsibilities)}

## Component Context

{generate_component_context(component_path, tech_stack)}

## Build Commands

{generate_build_commands(tech_stack)}

## Testing Strategy

{generate_testing_strategy(component_name, tech_stack)}

## Quality Standards

{generate_quality_standards(tech_stack)}
"""
    
    return template

def generate_component_context(component_path, tech_stack):
    """Generate component-specific context"""
    
    context = f"""
### Auto-Discovery Results
```bash
# Component files
find {component_path} -name "*.{get_file_extensions(tech_stack)}" | head -10

# Dependencies
grep -r "import\\|require\\|from" {component_path} | head -10

# Tests
find . -path "*test*" -name "*{component_path}*" 
```
"""
    return context

def generate_build_commands(tech_stack):
    """Generate build commands based on tech stack"""
    
    commands = {
        'javascript': {
            'build': 'npm run build',
            'test': 'npm test',
            'lint': 'npm run lint'
        },
        'java': {
            'build': 'mvn compile',
            'test': 'mvn test',
            'lint': 'mvn checkstyle:check'
        },
        'python': {
            'build': 'python setup.py build',
            'test': 'pytest',
            'lint': 'flake8 .'
        },
        'go': {
            'build': 'go build',
            'test': 'go test',
            'lint': 'golint .'
        }
    }
    
    return commands.get(tech_stack, commands['javascript'])
```

### Update Command Definitions

Adapt the custom commands to work with the discovered project structure:

```bash
# Update orchestrate command
sed -i 's/mvn test/$(detect_build_system)/g' .claude/commands/orchestrate.md

# Update library-update command  
sed -i 's/libraries\/math-lib/$(discover_component_path)/g' .claude/commands/library-update.md

# Update test-system command
sed -i 's/mvn clean install/$(detect_build_command)/g' .claude/commands/test-system.md
```

## 🔍 Phase 4: Framework Integration

### Validate Adaptation

```bash
# Test framework integration
echo "=== Framework Validation ==="

# 1. Verify agent definitions
find .claude/agents -name "*.md" | xargs -I {} echo "Validating agent: {}"

# 2. Test build system integration
echo "Testing build commands..."
# Try detected build command
$(detect_primary_build_command)

# 3. Verify test execution
echo "Testing test commands..."
$(detect_primary_test_command)

# 4. Check quality tool integration
echo "Testing quality tools..."
$(detect_lint_command) || echo "No linting configured"
```

### Generate Integration Report

```markdown
# Framework Adaptation Report

## Project Analysis Summary
- **Project Type**: [Detected project type]
- **Primary Language**: [Most common language]
- **Build System**: [Detected build system]
- **Test Framework**: [Detected testing approach]

## Component Mapping
| Component | Path | Responsibilities | Agent Created |
|-----------|------|------------------|---------------|
| frontend | src/frontend | UI, user interaction | ✅ frontend-agent |
| backend | src/api | API, business logic | ✅ backend-agent |
| database | src/models | Data persistence | ✅ database-agent |

## Adaptation Changes Made
1. **Agent Definitions**: Created [N] specialized agents
2. **Build Commands**: Adapted to [build system]
3. **Test Integration**: Configured for [test framework]
4. **Quality Tools**: Integrated with [quality tools]

## Validation Results
- [ ] All agents can access their components
- [ ] Build commands execute successfully
- [ ] Test commands work correctly
- [ ] Quality checks run properly

## Recommendations
1. **Manual Review**: Check agent definitions for domain accuracy
2. **Test Coverage**: Ensure adequate test coverage for agent operations
3. **Documentation**: Update project-specific documentation
4. **Training**: Run sample orchestration to verify agent coordination
```

## 🚨 Common Adaptation Challenges

### Challenge 1: Complex Project Structures

**Problem**: Nested components, monorepos, or unconventional structures

**Solution**: 
```bash
# Use flexible discovery patterns
find . -type f -name "*.json" | grep package | head -20
find . -type f -name "pom.xml" | head -20
find . -name "*.sln" -o -name "*.csproj" | head -10

# Map logical vs physical structure
grep -r "moduleName\|packageName\|namespace" . | head -20
```

### Challenge 2: Multiple Technology Stacks

**Problem**: Project uses multiple languages/frameworks

**Solution**:
- Create agents per technology stack
- Use bridge agents for inter-stack communication
- Implement stack-specific build commands

### Challenge 3: Legacy Codebases

**Problem**: Old projects without modern tooling

**Solution**:
- Implement basic quality checks
- Focus on testing integration
- Gradual modernization approach

### Challenge 4: Microservices Architecture

**Problem**: Multiple independent services

**Solution**:
- Create service-specific agents
- Implement cross-service coordination
- Use container-based testing

## 📋 Adaptation Checklist

**Pre-Adaptation**:
- [ ] Target project location confirmed
- [ ] Claude Code access to project directories
- [ ] Project builds successfully
- [ ] Basic understanding of project purpose

**Discovery Phase**:
- [ ] Project structure analyzed
- [ ] Technology stack identified
- [ ] Components mapped
- [ ] Dependencies understood
- [ ] Build system detected

**Customization Phase**:
- [ ] Agent definitions created/adapted
- [ ] Commands updated for project
- [ ] Quality hooks configured
- [ ] External integrations setup

**Validation Phase**:
- [ ] All agents functional
- [ ] Build commands work
- [ ] Tests execute successfully
- [ ] Quality checks operational
- [ ] Sample orchestration successful

**Documentation Phase**:
- [ ] Adaptation report generated
- [ ] Project-specific instructions created
- [ ] Integration guide updated
- [ ] Team onboarding materials ready

---

**This discovery process enables the framework to adapt to virtually any project structure while maintaining the core multi-agent coordination capabilities.** 🚀