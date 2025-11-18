# Contributing to AWS SAA Labs

Thank you for your interest in contributing to the AWS Solutions Architect Associate labs!

## How to Contribute

### Reporting Issues

- Use GitHub Issues to report bugs or suggest enhancements
- Check if the issue already exists before creating a new one
- Include detailed information:
  - Lab number and name
  - Steps to reproduce
  - Expected vs actual behavior
  - AWS region and deployment method used

### Submitting Changes

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/your-feature`)
3. Make your changes following our standards (see below)
4. Test your changes thoroughly
5. Commit with clear messages
6. Push to your fork
7. Submit a Pull Request

## Development Standards

### CloudFormation Templates

- Use YAML format
- Include descriptive parameter descriptions
- Add meaningful resource tags
- Follow AWS best practices
- Validate templates before submitting

### Terraform Configurations

- Use Terraform >= 1.0
- Follow HashiCorp style guide
- Include variable descriptions
- Add output values for important resources
- Run `terraform fmt` before committing

### Shell Scripts

- Use `#!/bin/bash` shebang
- Include `set -e` for error handling
- Add comments for complex logic
- Use meaningful variable names
- Make scripts executable (`chmod +x`)

### Python Scripts

- Use Python 3.8+
- Follow PEP 8 style guide
- Include docstrings
- Add type hints where appropriate
- Include error handling

### Documentation

- Use clear, concise language
- Include architecture diagrams (ASCII art)
- Provide step-by-step instructions
- Add cost estimates
- Include troubleshooting sections

## Lab Structure

Each lab must include:

```
lab-XX-name/
├── README.md
├── cloudformation/
│   └── template.yaml
├── terraform/
│   ├── main.tf
│   ├── variables.tf
│   └── outputs.tf
├── scripts/
│   ├── deploy.sh
│   ├── test.sh
│   └── cleanup.sh
├── cost-calculator/
│   └── estimate.py
└── exam-questions/
    └── questions.md
```

## Testing

Before submitting:

1. **Validate CloudFormation:**
   ```bash
   ./validate-templates.sh
   ```

2. **Test Terraform:**
   ```bash
   cd lab-XX-name/terraform
   terraform init
   terraform validate
   terraform plan
   ```

3. **Test Scripts:**
   ```bash
   cd lab-XX-name
   ./scripts/deploy.sh
   ./scripts/test.sh
   ./scripts/cleanup.sh
   ```

4. **Verify Cost Calculator:**
   ```bash
   python3 cost-calculator/estimate.py
   ```

## Code Review Process

1. Automated checks run via GitHub Actions
2. Maintainer reviews code and documentation
3. Address feedback and update PR
4. Once approved, changes are merged

## Cost Considerations

- Keep lab costs minimal (prefer Free Tier resources)
- Document all costs in README and cost calculator
- Include cleanup automation
- Add cost warnings for expensive resources

## License

By contributing, you agree that your contributions will be licensed under the MIT License.

## Questions?

Open an issue or reach out to the maintainers.

Thank you for contributing! 🎉
