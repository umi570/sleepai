# Git Workflow Guidelines for Sleep AI

## Branch Naming Convention

- `main` - Production-ready code
- `develop` - Integration branch for features
- `feature/[feature-name]` - New features
- `bugfix/[bug-description]` - Bug fixes
- `hotfix/[issue-description]` - Emergency fixes for production
- `release/[version]` - Release preparation

## Commit Message Format

Follow the Conventional Commits specification:

```
<type>(<scope>): <subject>

<body>

<footer>
```

### Types:
- `feat`: A new feature
- `fix`: A bug fix
- `docs`: Documentation only changes
- `style`: Code style changes (formatting, missing semi-colons, etc)
- `refactor`: Code changes that neither fix a bug nor add a feature
- `perf`: Performance improvements
- `test`: Adding missing tests or correcting existing tests
- `build`: Changes to the build process or dependencies
- `ci`: Changes to CI configuration files and scripts
- `chore`: Other changes that don't modify src or test files

### Examples:
```bash
git commit -m "feat(sleep-tracking): add sleep phase detection"
git commit -m "fix(ui): correct navigation bar color in dark mode"
git commit -m "docs: update README with installation instructions"
```

## Workflow Process

### 1. Feature Development
```bash
# Create and switch to feature branch
git checkout -b feature/your-feature-name

# Make changes and commit
git add .
git commit -m "feat: describe your feature"

# Push to remote
git push origin feature/your-feature-name

# Create pull request to develop branch
```

### 2. Bug Fixes
```bash
# Create and switch to bugfix branch from develop
git checkout develop
git pull origin develop
git checkout -b bugfix/issue-description

# Fix the bug and commit
git add .
git commit -m "fix: describe the fix"

# Push and create PR
git push origin bugfix/issue-description
```

### 3. Hotfixes (Emergency Production Fixes)
```bash
# Create hotfix from main
git checkout main
git pull origin main
git checkout -b hotfix/critical-issue

# Apply fix
git add .
git commit -m "hotfix: describe critical fix"

# Push and create PR to both main and develop
git push origin hotfix/critical-issue
```

### 4. Release Process
```bash
# Create release branch from develop
git checkout develop
git pull origin develop
git checkout -b release/v1.0.0

# Version bump, final testing, documentation updates
git add .
git commit -m "chore: bump version to 1.0.0"

# Merge to main
git checkout main
git merge --no-ff release/v1.0.0
git tag -a v1.0.0 -m "Release version 1.0.0"

# Back-merge to develop
git checkout develop
git merge --no-ff release/v1.0.0
```

## Pre-commit Hooks

The repository is configured with pre-commit hooks that will:
1. Check code formatting with SwiftFormat
2. Lint code with SwiftLint
3. Prevent direct commits to main branch
4. Check for trailing whitespace
5. Ensure files end with a newline
6. Check for merge conflicts

To skip hooks in emergency (not recommended):
```bash
git commit --no-verify -m "emergency: reason"
```

## Pull Request Guidelines

1. **Title**: Use conventional commit format
2. **Description**: Include:
   - What changes were made
   - Why the changes were necessary
   - How to test the changes
   - Screenshots for UI changes
3. **Checklist**:
   - [ ] Code follows Swift style guidelines
   - [ ] Tests pass locally
   - [ ] Documentation updated if needed
   - [ ] No warnings from SwiftLint
   - [ ] UI tested on different device sizes

## Useful Git Commands

```bash
# View branch graph
git log --graph --oneline --all

# Amend last commit
git commit --amend

# Interactive rebase (squash commits)
git rebase -i HEAD~3

# Stash changes
git stash
git stash pop

# Cherry-pick specific commit
git cherry-pick <commit-hash>

# Reset to previous commit (soft - keeps changes)
git reset --soft HEAD~1

# Reset to previous commit (hard - discards changes)
git reset --hard HEAD~1

# View file history
git log --follow -p -- <file-path>
```

## GitHub Integration

### Issue Linking
Reference issues in commit messages:
```bash
git commit -m "fix: resolve navigation bug (fixes #42)"
git commit -m "feat: add sleep tracking (closes #15, #16)"
```

### PR Templates
Create meaningful PR descriptions that link to issues and explain the context.

## Code Review Process

1. All code must be reviewed before merging
2. Require at least 1 approval for feature branches
3. Address all review comments
4. Ensure CI/CD checks pass
5. Squash commits when merging to keep history clean