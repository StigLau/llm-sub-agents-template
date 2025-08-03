#!/usr/bin/env python3
"""
External Agent Bridge - Integration with Gemini, Aider, and other AI tools
"""

import subprocess
import json
import os
import yaml
import requests
import time
import logging
from typing import Dict, Any, List, Optional
from dataclasses import dataclass, asdict
from datetime import datetime
import tempfile
import shutil

# Configure logging
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(name)s - %(levelname)s - %(message)s',
    handlers=[
        logging.FileHandler('ai-integration/integration.log'),
        logging.StreamHandler()
    ]
)
logger = logging.getLogger(__name__)

@dataclass
class ExternalTask:
    agent: str
    task_type: str
    description: str
    files: List[str] = None
    context: Dict[str, Any] = None
    priority: str = "normal"
    timeout_override: Optional[int] = None

@dataclass
class TaskResult:
    success: bool
    agent: str
    task_type: str
    result: Dict[str, Any]
    duration_seconds: float
    timestamp: str
    errors: List[str] = None

class TaskTranslator:
    """Translates internal tasks to external agent formats"""
    
    def translate_for_gemini(self, task: ExternalTask) -> Dict[str, Any]:
        """Convert internal task to Gemini API format"""
        files_content = self._read_files_content(task.files) if task.files else ""
        
        # Create specialized prompts based on task type
        prompt_templates = {
            "code_review": """
As an expert code reviewer, please analyze the following code and provide:

1. **Code Quality Assessment**
   - Adherence to best practices
   - Code structure and organization
   - Naming conventions and clarity

2. **Potential Improvements**
   - Performance optimizations
   - Memory usage improvements
   - Algorithm efficiency

3. **Security Considerations**
   - Input validation
   - Error handling
   - Potential vulnerabilities

4. **Maintainability**
   - Code readability
   - Documentation quality
   - Test coverage gaps

Task: {description}

Code to review:
{files_content}

Please provide specific, actionable recommendations.
""",
            "optimization_analysis": """
As a performance optimization expert, analyze this code for:

1. **Performance Bottlenecks**
   - Slow algorithms
   - Inefficient data structures
   - Resource-intensive operations

2. **Memory Optimization**
   - Memory leaks
   - Excessive object creation
   - Garbage collection impact

3. **Scalability Issues**
   - Thread safety
   - Concurrent access patterns
   - Resource contention

Task: {description}

Code to analyze:
{files_content}

Provide specific optimization recommendations with expected impact.
""",
            "architecture_review": """
As a software architect, review this code for:

1. **Architectural Patterns**
   - Design pattern usage
   - Separation of concerns
   - Module dependencies

2. **SOLID Principles**
   - Single responsibility
   - Open/closed principle
   - Dependency inversion

3. **Maintainability**
   - Code organization
   - Interface design
   - Extension points

Task: {description}

Code to review:
{files_content}

Provide architectural recommendations and design improvements.
"""
        }
        
        prompt = prompt_templates.get(task.task_type, """
Please analyze the following code according to this request: {description}

Code:
{files_content}

Provide detailed analysis and recommendations.
""").format(description=task.description, files_content=files_content)
        
        return {
            "model": "gemini-pro",
            "prompt": prompt,
            "parameters": {
                "temperature": 0.1,  # More deterministic for code analysis
                "max_tokens": 2048,
                "top_p": 0.9
            }
        }
    
    def translate_for_aider(self, task: ExternalTask) -> Dict[str, Any]:
        """Convert internal task to Aider command format"""
        cmd_args = ["aider"]
        
        # Add model and basic args
        cmd_args.extend(["--model", "claude-3-opus", "--no-git", "--yes"])
        
        # Add task-specific arguments
        if task.task_type == "refactoring":
            cmd_args.extend(["--architect"])  # Use architect mode for refactoring
        elif task.task_type == "code_generation":
            cmd_args.extend(["--auto-commits", "--commit"])
            
        # Add the task description
        cmd_args.extend(["--message", task.description])
        
        # Add files if specified
        if task.files:
            cmd_args.extend(task.files)
            
        return {
            "command": cmd_args,
            "working_directory": os.getcwd(),
            "timeout": task.timeout_override or 300
        }
    
    def _read_files_content(self, files: List[str]) -> str:
        """Read and concatenate file contents for analysis"""
        content = ""
        for file_path in files:
            try:
                with open(file_path, 'r', encoding='utf-8') as f:
                    content += f"\n\n=== {file_path} ===\n"
                    content += f.read()
                    
                    # Limit individual file size to prevent API limits
                    if len(content) > 40000:  # 40KB limit per file
                        content += f"\n\n[File truncated - too large for analysis]"
                        break
                        
            except Exception as e:
                content += f"\n\n=== {file_path} (ERROR: {e}) ===\n"
                logger.warning(f"Could not read file {file_path}: {e}")
                
        return content

class ResponseAggregator:
    """Processes and aggregates responses from external agents"""
    
    def integrate_gemini_response(self, response: Dict[str, Any]) -> Dict[str, Any]:
        """Process Gemini response into actionable insights"""
        try:
            # Extract text from Gemini response format
            if 'candidates' in response and response['candidates']:
                content = response['candidates'][0]['content']['parts'][0]['text']
            else:
                content = str(response)
            
            # Parse structured insights
            insights = self._extract_insights(content)
            suggestions = self._extract_suggestions(content)
            
            return {
                "source": "gemini",
                "raw_response": content,
                "insights": insights,
                "suggestions": suggestions,
                "confidence": 0.85,  # Default confidence for Gemini
                "actionable_items": self._extract_actionable_items(content)
            }
            
        except Exception as e:
            logger.error(f"Error processing Gemini response: {e}")
            return {
                "source": "gemini",
                "error": str(e),
                "raw_response": response
            }
    
    def integrate_aider_response(self, response: Dict[str, Any]) -> Dict[str, Any]:
        """Process Aider response and file changes"""
        try:
            return {
                "source": "aider",
                "exit_code": response.get('exit_code', -1),
                "stdout": response.get('stdout', ''),
                "stderr": response.get('stderr', ''),
                "command": response.get('command', ''),
                "changes_made": self._extract_file_changes(response.get('stdout', '')),
                "success": response.get('exit_code', -1) == 0
            }
            
        except Exception as e:
            logger.error(f"Error processing Aider response: {e}")
            return {
                "source": "aider",
                "error": str(e),
                "raw_response": response
            }
    
    def _extract_insights(self, content: str) -> List[str]:
        """Extract key insights from response text"""
        insights = []
        lines = content.split('\n')
        
        for line in lines:
            line = line.strip()
            # Look for bullet points, numbered lists, or key phrases
            if (line.startswith('•') or line.startswith('-') or 
                line.startswith('*') or line.match(r'^\d+\.') or
                'improvement' in line.lower() or 'issue' in line.lower()):
                insights.append(line)
                
        return insights[:10]  # Limit to top 10 insights
    
    def _extract_suggestions(self, content: str) -> List[str]:
        """Extract actionable suggestions"""
        suggestions = []
        lines = content.split('\n')
        
        suggestion_keywords = ['recommend', 'suggest', 'should', 'consider', 'improve']
        
        for line in lines:
            line = line.strip()
            if any(keyword in line.lower() for keyword in suggestion_keywords):
                suggestions.append(line)
                
        return suggestions[:8]  # Limit to top 8 suggestions
    
    def _extract_actionable_items(self, content: str) -> List[Dict[str, str]]:
        """Extract specific actionable items with priority"""
        items = []
        lines = content.split('\n')
        
        for i, line in enumerate(lines):
            line = line.strip()
            if ('TODO' in line.upper() or 'FIXME' in line.upper() or 
                'ACTION' in line.upper() or line.startswith('- [ ]')):
                
                priority = "medium"
                if 'critical' in line.lower() or 'urgent' in line.lower():
                    priority = "high"
                elif 'minor' in line.lower() or 'optional' in line.lower():
                    priority = "low"
                    
                items.append({
                    "item": line,
                    "priority": priority,
                    "line_number": i + 1
                })
                
        return items
    
    def _extract_file_changes(self, stdout: str) -> List[Dict[str, str]]:
        """Extract file changes from Aider output"""
        changes = []
        lines = stdout.split('\n')
        
        for line in lines:
            if 'modified:' in line.lower() or 'created:' in line.lower() or 'deleted:' in line.lower():
                parts = line.split()
                if len(parts) >= 2:
                    changes.append({
                        "action": parts[0].rstrip(':').lower(),
                        "file": ' '.join(parts[1:])
                    })
                    
        return changes

class ExternalAgentBridge:
    """Main bridge class for external AI agent integration"""
    
    def __init__(self, config_path: str = "ai-integration/agent-config.yaml"):
        self.config = self._load_config(config_path)
        self.translator = TaskTranslator()
        self.aggregator = ResponseAggregator()
        
        # Setup logging
        self.logger = logging.getLogger(f"{__name__}.{self.__class__.__name__}")
        
        # Initialize request session for API calls
        self.session = requests.Session()
        self.session.headers.update({'User-Agent': 'AI-Managed-App-Bridge/1.0'})
    
    def execute_task(self, task: ExternalTask) -> TaskResult:
        """Execute task on appropriate external agent"""
        start_time = time.time()
        timestamp = datetime.now().isoformat()
        
        self.logger.info(f"Executing task: {task.task_type} on {task.agent}")
        
        try:
            # Validate task
            if not self._is_task_suitable(task):
                return TaskResult(
                    success=False,
                    agent=task.agent,
                    task_type=task.task_type,
                    result={"error": f"Task {task.task_type} not suitable for agent {task.agent}"},
                    duration_seconds=time.time() - start_time,
                    timestamp=timestamp,
                    errors=["Task not suitable for specified agent"]
                )
            
            # Get agent configuration
            agent_config = self.config['external_agents'].get(task.agent)
            if not agent_config:
                return TaskResult(
                    success=False,
                    agent=task.agent,
                    task_type=task.task_type,
                    result={"error": f"Agent {task.agent} not configured"},
                    duration_seconds=time.time() - start_time,
                    timestamp=timestamp,
                    errors=[f"Agent {task.agent} not found in configuration"]
                )
            
            # Execute based on agent type
            if agent_config['type'] == 'api':
                result = self._execute_api_task(agent_config, task)
            elif agent_config['type'] == 'command':
                result = self._execute_command_task(agent_config, task)
            else:
                result = {"error": f"Unknown agent type: {agent_config['type']}"}
            
            success = 'error' not in result
            
            return TaskResult(
                success=success,
                agent=task.agent,
                task_type=task.task_type,
                result=result,
                duration_seconds=time.time() - start_time,
                timestamp=timestamp,
                errors=[] if success else [result.get('error', 'Unknown error')]
            )
            
        except Exception as e:
            self.logger.error(f"Task execution failed: {e}")
            return TaskResult(
                success=False,
                agent=task.agent,
                task_type=task.task_type,
                result={"error": str(e)},
                duration_seconds=time.time() - start_time,
                timestamp=timestamp,
                errors=[str(e)]
            )
    
    def _execute_api_task(self, config: Dict, task: ExternalTask) -> Dict[str, Any]:
        """Execute task via API (Gemini)"""
        if task.agent == 'gemini':
            return self._call_gemini_api(config, task)
        else:
            return {"error": f"API agent {task.agent} not implemented"}
    
    def _execute_command_task(self, config: Dict, task: ExternalTask) -> Dict[str, Any]:
        """Execute task via command line (Aider)"""
        if task.agent == 'aider':
            return self._call_aider_command(config, task)
        else:
            return {"error": f"Command agent {task.agent} not implemented"}
    
    def _call_gemini_api(self, config: Dict, task: ExternalTask) -> Dict[str, Any]:
        """Call Gemini API for code analysis"""
        try:
            # Get API key
            api_key = os.getenv(config['auth']['key_env_var'])
            if not api_key:
                return {"error": f"{config['auth']['key_env_var']} environment variable not set"}
            
            # Translate task to Gemini format
            request_data = self.translator.translate_for_gemini(task)
            
            # Make API request
            url = f"{config['endpoint']}/models/{config['model']}:generateContent"
            headers = {
                'Content-Type': 'application/json',
                'x-goog-api-key': api_key
            }
            
            payload = {
                "contents": [{"parts": [{"text": request_data['prompt']}]}],
                "generationConfig": request_data['parameters']
            }
            
            self.logger.info(f"Calling Gemini API: {url}")
            
            response = self.session.post(
                url,
                headers=headers,
                json=payload,
                timeout=config.get('timeout_seconds', 30)
            )
            
            if response.status_code == 200:
                result = response.json()
                return self.aggregator.integrate_gemini_response(result)
            else:
                return {
                    "error": f"Gemini API error: {response.status_code} - {response.text}"
                }
                
        except requests.exceptions.Timeout:
            return {"error": "Gemini API request timed out"}
        except requests.exceptions.RequestException as e:
            return {"error": f"Gemini API request failed: {str(e)}"}
        except Exception as e:
            return {"error": f"Gemini integration failed: {str(e)}"}
    
    def _call_aider_command(self, config: Dict, task: ExternalTask) -> Dict[str, Any]:
        """Call Aider for code refactoring"""
        try:
            # Translate task to Aider command
            command_data = self.translator.translate_for_aider(task)
            
            self.logger.info(f"Executing Aider command: {' '.join(command_data['command'])}")
            
            # Execute command
            result = subprocess.run(
                command_data['command'],
                capture_output=True,
                text=True,
                timeout=command_data['timeout'],
                cwd=command_data['working_directory']
            )
            
            return self.aggregator.integrate_aider_response({
                'exit_code': result.returncode,
                'stdout': result.stdout,
                'stderr': result.stderr,
                'command': ' '.join(command_data['command'])
            })
            
        except subprocess.TimeoutExpired:
            return {"error": "Aider command timed out"}
        except FileNotFoundError:
            return {"error": "Aider executable not found. Please install aider: pip install aider-chat"}
        except Exception as e:
            return {"error": f"Aider integration failed: {str(e)}"}
    
    def _is_task_suitable(self, task: ExternalTask) -> bool:
        """Check if task is suitable for specified agent"""
        rules = self.config.get('integration_rules', [])
        for rule in rules:
            if (rule['agent'] == task.agent and 
                task.task_type in rule['suitable_for']):
                
                # Check constraints
                constraints = rule.get('constraints', {})
                
                # Check file size constraints
                if task.files and 'max_file_size_chars' in constraints:
                    total_size = sum(self._get_file_size(f) for f in task.files)
                    if total_size > constraints['max_file_size_chars']:
                        return False
                
                # Check file count constraints
                if task.files and 'max_files_per_request' in constraints:
                    if len(task.files) > constraints['max_files_per_request']:
                        return False
                
                return True
        return False
    
    def _get_file_size(self, file_path: str) -> int:
        """Get file size in characters"""
        try:
            with open(file_path, 'r', encoding='utf-8') as f:
                return len(f.read())
        except:
            return 0
    
    def _load_config(self, path: str) -> Dict:
        """Load configuration from YAML file"""
        try:
            with open(path, 'r') as f:
                return yaml.safe_load(f)
        except Exception as e:
            self.logger.warning(f"Could not load config from {path}: {e}")
            # Return minimal default configuration
            return {
                'external_agents': {
                    'gemini': {
                        'type': 'api',
                        'model': 'gemini-pro',
                        'auth': {'key_env_var': 'GEMINI_API_KEY'},
                        'timeout_seconds': 30
                    },
                    'aider': {
                        'type': 'command',
                        'executable': 'aider',
                        'timeout_seconds': 300
                    }
                },
                'integration_rules': [
                    {
                        'agent': 'gemini',
                        'suitable_for': ['code_review', 'optimization_analysis'],
                        'constraints': {'max_file_size_chars': 50000}
                    },
                    {
                        'agent': 'aider', 
                        'suitable_for': ['refactoring', 'code_generation'],
                        'constraints': {'max_files_per_request': 10}
                    }
                ]
            }

# CLI interface for testing and manual usage
def main():
    import argparse
    
    parser = argparse.ArgumentParser(description='External AI Agent Bridge')
    parser.add_argument('agent', choices=['gemini', 'aider'], help='External agent to use')
    parser.add_argument('task_type', help='Type of task to perform')
    parser.add_argument('description', help='Task description')
    parser.add_argument('files', nargs='*', help='Files to include in task')
    parser.add_argument('--test', action='store_true', help='Test connectivity without making requests')
    parser.add_argument('--config', default='ai-integration/agent-config.yaml', help='Config file path')
    
    args = parser.parse_args()
    
    bridge = ExternalAgentBridge(args.config)
    
    if args.test:
        # Test connectivity
        print("🧪 Testing external agent connectivity...")
        
        if args.agent == 'gemini':
            api_key = os.getenv('GEMINI_API_KEY')
            if api_key:
                print("✅ Gemini API key found")
            else:
                print("❌ GEMINI_API_KEY environment variable not set")
                
        elif args.agent == 'aider':
            if shutil.which('aider'):
                print("✅ Aider executable found")
            else:
                print("❌ Aider not found. Install with: pip install aider-chat")
        
        return
    
    # Create and execute task
    task = ExternalTask(
        agent=args.agent,
        task_type=args.task_type,
        description=args.description,
        files=args.files if args.files else None
    )
    
    print(f"🚀 Executing task: {args.task_type} on {args.agent}")
    result = bridge.execute_task(task)
    
    # Print results
    print(f"\n📊 Task Result:")
    print(f"Success: {'✅' if result.success else '❌'}")
    print(f"Duration: {result.duration_seconds:.2f}s")
    
    if result.success:
        print(f"\n📝 Results:")
        print(json.dumps(result.result, indent=2))
    else:
        print(f"\n❌ Errors:")
        for error in result.errors:
            print(f"  - {error}")

if __name__ == "__main__":
    main()