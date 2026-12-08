# Contributing to gcp-secret-manager-module

## 🤝 Welcome Contributors!

Thank you for your interest in contributing to our enterprise-grade GCP Terraform modules! This guide will help you get started.

## 📋 Prerequisites

- **Terraform**: >= 1.5.0
- **gcloud CLI**: Latest version
- **Git**: Latest version
- **Valid GCP project** with Secret Manager Admin permissions for the project you are testing against

## 🏗️ Development Environment Setup

### 1. Clone the Repository
```bash
git clone https://github.com/AIRCLOUD-PL/gcp-secret-manager-module.git
cd gcp-secret-manager-module
```

### 2. Set Up GCP Credentials
```bash
# Method 1: gcloud CLI
gcloud auth login
gcloud auth application-default login
gcloud config set project "your-project-id"

# Method 2: Service Account Key (CI / automation)
export GOOGLE_APPLICATION_CREDENTIALS="/path/to/service-account.json"
export GOOGLE_PROJECT="your-project-id"
```

### 3. Test Environment
```bash
# Validate the module
terraform init -backend=false
terraform validate

# Validate an example
cd examples/basic-secret
terraform init -backend=false
terraform validate
```

## 📝 Contribution Workflow

### 1. Create Feature Branch
```bash
git checkout -b feature/your-feature-name
```

### 2. Make Changes
- Follow our coding standards
- Add tests for new functionality
- Update documentation

### 3. Run Tests Locally
```bash
# Validate Terraform
terraform fmt -check -recursive
terraform init -backend=false
terraform validate
```

### 4. Submit Pull Request
- Fill out PR template completely
- Ensure all checks pass
- Request review from appropriate team

## 🎯 Types of Contributions

### 🐛 Bug Fixes
- Fix security vulnerabilities
- Resolve Terraform validation issues
- Improve test reliability

### ✨ New Features
- Add new replication shapes or secret metadata coverage
- Enhance existing module inputs/outputs
- Improve security compliance

### 📚 Documentation
- Update README files
- Improve code comments
- Add usage examples

### 🧪 Testing
- Add test coverage
- Improve test reliability
- Add security tests

## 📐 Coding Standards

### Terraform Code
```hcl
# Use the additive *_iam_member resource, never the authoritative *_iam_binding
# resource, so this module composes safely with bindings set elsewhere
resource "google_secret_manager_secret_iam_member" "this" {
  for_each = local.flattened_iam_members

  secret_id = each.value.secret_id
  role      = each.value.role
  member    = each.value.member
}
```

## 🔒 Security Guidelines

### Security Requirements
- ✅ Mark every variable and local that can carry a secret value `sensitive = true`, and never introduce an output that re-exposes one
- ✅ Use `google_secret_manager_secret_iam_member` (additive) only — never `google_secret_manager_secret_iam_binding` (authoritative), which clobbers bindings set outside this module
- ✅ Keep `replication_policy` validation strict, including the `user-managed` + `replica_locations` requirement
- ✅ Only ever use obviously-fake placeholder values in examples (e.g. `CHANGE_ME_do_not_use_in_production`) and re-run `gitleaks detect` before every commit
- ✅ Follow Google Cloud's Secret Manager best practices

### Security Testing
- All modules must pass security compliance tests
- Regular vulnerability scanning required
- Security audit before major releases

## 📊 Module Structure

This module follows this structure:
```
gcp-secret-manager-module/
├── main.tf              # Main resources
├── variables.tf         # Input variables
├── outputs.tf          # Output values
├── versions.tf         # Provider versions
├── README.md           # Module documentation
├── SECURITY.md         # Security considerations
├── examples/
│   ├── basic-secret/       # One secret, auto replication, initial value
│   └── complete-secrets/   # Mixed replication, container-only secret, IAM
└── .github/workflows/ # CI/CD pipeline
```

## 🧪 Testing Requirements

### Unit Tests
- Test all module functionality
- Validate security configurations
- Check compliance requirements

### Integration Tests
- Multi-environment testing
- Cross-module compatibility
- End-to-end scenarios

### Security Tests
- Replication policy validation (`auto` / `user-managed`)
- Additive-IAM behaviour verification (no clobbering of externally-managed bindings)
- Confirm no output or log path re-exposes a secret value

## 📋 Pull Request Checklist

Before submitting your PR, ensure:

- [ ] **Code Quality**
  - [ ] Terraform code validates successfully
  - [ ] `terraform fmt -recursive` produces no diff
  - [ ] Code follows style guidelines

- [ ] **Documentation**
  - [ ] README updated (if applicable)
  - [ ] Code comments added
  - [ ] Examples provided
  - [ ] CHANGELOG updated

- [ ] **Security**
  - [ ] Security review completed
  - [ ] No secrets in code
  - [ ] Compliance requirements met
  - [ ] Security tests added

- [ ] **Testing**
  - [ ] New tests for new functionality
  - [ ] Existing tests still pass
  - [ ] Test coverage maintained
  - [ ] Integration tests updated

## 🎖️ Recognition

Contributors will be recognized in:
- Release notes
- Repository contributors section
- Annual contributor appreciation
- Technical blog posts (with permission)

## 📞 Getting Help

### Communication Channels
- **GitHub Issues**: Bug reports and feature requests
- **GitHub Discussions**: General questions and ideas
- **Slack**: `#gcp-modules` channel (internal)
- **Email**: gcp-modules@aircloud.pl

### Code Review Process
1. **Automated Checks**: CI/CD pipeline runs automatically
2. **Peer Review**: At least 2 approvals required
3. **Security Review**: Security team review for sensitive changes
4. **Maintainer Approval**: Final approval from module maintainers

## 🏆 Contributor Levels

### 🌟 Contributor
- Submit PRs and issues
- Participate in discussions
- Help with documentation

### 🚀 Regular Contributor
- Consistent contributions
- Help review other PRs
- Mentor new contributors

### 👑 Maintainer
- Module ownership
- Release management
- Strategic planning

## 📜 Code of Conduct

We follow the [Contributor Covenant Code of Conduct](CODE_OF_CONDUCT.md). Please read and follow these guidelines to ensure a welcoming environment for all contributors.

## 📄 License

By contributing, you agree that your contributions will be licensed under the same license as this project.

---

**Happy Contributing!** 🎉

For questions or assistance, don't hesitate to reach out to our maintainers or open an issue.
