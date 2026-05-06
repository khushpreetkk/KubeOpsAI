# Contributing to KubeOpsAI

Thank you for your interest in contributing to KubeOpsAI! This document provides guidelines and instructions for contributing.

## 🎯 Code of Conduct

- Be respectful and inclusive
- Welcome newcomers and help them get started
- Focus on constructive feedback
- Respect differing viewpoints and experiences

## 🚀 Getting Started

### Prerequisites

Ensure you have the following installed:
- Docker 20.10+
- kubectl 1.25+
- k3d 5.0+
- Helm 3.10+
- Python 3.11+
- Terraform 1.5+
- Git

### Setting Up Development Environment

1. **Fork and Clone**
```bash
git clone https://github.com/YOUR_USERNAME/kubeopsai.git
cd kubeopsai
```

2. **Install Dependencies**
```bash
make install
```

3. **Set Up Local Environment**
```bash
make setup
```

4. **Start Development Services**
```bash
make dev
```

## 📝 Development Workflow

### 1. Create a Branch

```bash
git checkout -b feature/your-feature-name
# or
git checkout -b fix/your-bug-fix
```

Branch naming conventions:
- `feature/` - New features
- `fix/` - Bug fixes
- `docs/` - Documentation updates
- `refactor/` - Code refactoring
- `test/` - Test additions or modifications
- `chore/` - Maintenance tasks

### 2. Make Your Changes

- Write clean, readable code
- Follow Python PEP 8 style guide
- Add tests for new functionality
- Update documentation as needed
- Keep commits atomic and well-described

### 3. Test Your Changes

```bash
# Run all tests
make test

# Run specific test suites
make test-unit
make test-integration
make test-e2e

# Run linters
make lint

# Format code
make format

# Security scan
make security-scan
```

### 4. Commit Your Changes

Follow conventional commit format:

```bash
git commit -m "feat: add incident detection algorithm"
git commit -m "fix: resolve memory leak in AI analyzer"
git commit -m "docs: update deployment guide"
```

Commit types:
- `feat`: New feature
- `fix`: Bug fix
- `docs`: Documentation changes
- `style`: Code style changes (formatting, etc.)
- `refactor`: Code refactoring
- `test`: Test additions or modifications
- `chore`: Maintenance tasks
- `perf`: Performance improvements
- `ci`: CI/CD changes

### 5. Push and Create Pull Request

```bash
git push origin feature/your-feature-name
```

Then create a Pull Request on GitHub with:
- Clear title and description
- Reference to related issues
- Screenshots/logs if applicable
- Checklist of changes

## 🏗️ Project Structure

```
kubeopsai/
├── apps/                   # Microservices
├── infrastructure/         # IaC (Terraform, Helm, K8s)
├── observability/          # Monitoring configs
├── gitops/                 # ArgoCD applications
├── scripts/                # Automation scripts
├── docs/                   # Documentation
└── tests/                  # Test suites
```

## 🧪 Testing Guidelines

### Unit Tests
- Test individual functions and methods
- Mock external dependencies
- Aim for >80% code coverage
- Place in `tests/unit/`

### Integration Tests
- Test service interactions
- Use test databases/services
- Place in `tests/integration/`

### E2E Tests
- Test complete workflows
- Use real or staging environment
- Place in `tests/e2e/`

### Writing Tests

```python
# tests/unit/test_incident_detector.py
import pytest
from apps.incident_detector.services import IncidentDetector

def test_detect_pod_crash():
    detector = IncidentDetector()
    event = {"type": "PodCrash", "pod": "test-pod"}
    result = detector.detect(event)
    assert result.severity == "high"
    assert result.incident_type == "pod_failure"
```

## 📚 Documentation

### Code Documentation
- Add docstrings to all functions and classes
- Use type hints
- Include examples in docstrings

```python
def analyze_logs(logs: List[str], context: str = "") -> AnalysisResult:
    """
    Analyze logs using AI/LLM for root cause analysis.
    
    Args:
        logs: List of log lines to analyze
        context: Additional context for analysis
        
    Returns:
        AnalysisResult containing insights and recommendations
        
    Example:
        >>> logs = ["Error: Connection timeout", "Retry failed"]
        >>> result = analyze_logs(logs, context="production")
        >>> print(result.root_cause)
    """
    pass
```

### Documentation Files
- Update relevant docs in `docs/` directory
- Keep README.md up to date
- Add architecture diagrams when needed

## 🔒 Security

### Reporting Security Issues
- **DO NOT** open public issues for security vulnerabilities
- Email security concerns to: security@kubeopsai.io
- Include detailed description and reproduction steps

### Security Best Practices
- Never commit secrets or credentials
- Use environment variables for sensitive data
- Run security scans before submitting PR
- Follow principle of least privilege

## 🎨 Code Style

### Python
- Follow PEP 8
- Use Black for formatting
- Use type hints
- Maximum line length: 100 characters

```python
# Good
def process_incident(
    incident_id: str,
    severity: str,
    metadata: Dict[str, Any]
) -> ProcessingResult:
    """Process an incident with given parameters."""
    pass

# Bad
def process_incident(incident_id,severity,metadata):
    pass
```

### Terraform
- Use consistent naming conventions
- Add comments for complex logic
- Use variables for reusable values
- Follow HashiCorp style guide

### Helm Charts
- Use semantic versioning
- Document all values in values.yaml
- Include helpful comments
- Test charts before committing

## 🔄 Pull Request Process

### PR Checklist
- [ ] Code follows project style guidelines
- [ ] Tests added/updated and passing
- [ ] Documentation updated
- [ ] Commit messages follow convention
- [ ] PR description is clear and complete
- [ ] No merge conflicts
- [ ] CI/CD checks passing
- [ ] Reviewed by at least one maintainer

### PR Review Process
1. Automated checks run (CI/CD)
2. Code review by maintainers
3. Address feedback and update PR
4. Final approval
5. Merge to main branch

### After Merge
- Delete your feature branch
- Update your local main branch
- Close related issues

## 🐛 Bug Reports

### Before Submitting
- Check existing issues
- Verify bug in latest version
- Collect relevant information

### Bug Report Template
```markdown
**Description**
Clear description of the bug

**To Reproduce**
Steps to reproduce:
1. Go to '...'
2. Click on '...'
3. See error

**Expected Behavior**
What should happen

**Actual Behavior**
What actually happens

**Environment**
- OS: [e.g., Ubuntu 22.04]
- Kubernetes version: [e.g., 1.28]
- KubeOpsAI version: [e.g., 0.1.0]

**Logs/Screenshots**
Relevant logs or screenshots
```

## 💡 Feature Requests

### Feature Request Template
```markdown
**Problem Statement**
What problem does this solve?

**Proposed Solution**
How should it work?

**Alternatives Considered**
Other approaches you've thought about

**Additional Context**
Any other relevant information
```

## 📋 Issue Labels

- `bug` - Something isn't working
- `enhancement` - New feature or request
- `documentation` - Documentation improvements
- `good first issue` - Good for newcomers
- `help wanted` - Extra attention needed
- `priority: high` - High priority
- `priority: medium` - Medium priority
- `priority: low` - Low priority

## 🏆 Recognition

Contributors will be:
- Listed in CONTRIBUTORS.md
- Mentioned in release notes
- Credited in documentation

## 📞 Getting Help

- GitHub Discussions for questions
- GitHub Issues for bugs/features
- Slack/Discord community (coming soon)

## 📄 License

By contributing, you agree that your contributions will be licensed under the MIT License.

---

Thank you for contributing to KubeOpsAI! 🚀