# Skill Validation Checklist

Complete checklist for validating Claude Code skills.

## 1. Frontmatter Validation

### Required Fields

- [ ] **name**: Present and valid
  - Kebab-case only (lowercase, hyphens)
  - Maximum 64 characters
  - Matches directory name

- [ ] **description**: Present and effective
  - Maximum 1024 characters
  - Includes trigger keywords
  - Describes WHAT it does
  - Describes WHEN to use it
  - Third person (not "I can help")

### Optional Fields

- [ ] **allowed-tools**: If present, valid format
  - Tool names are correct
  - Bash restrictions use correct syntax: `Bash(cmd:verb1,verb2)`

- [ ] **model**: Only if specific model required
  - Valid model identifier

## 2. Content Validation

### Structure

- [ ] SKILL.md < 500 lines
- [ ] Clear section headings
- [ ] Step-by-step instructions
- [ ] Code examples with proper formatting

### References

- [ ] All `reference/*.md` files exist
- [ ] All `scripts/*.sh` files exist
- [ ] File paths use forward slashes
- [ ] Relative paths are correct

### Scripts

- [ ] Scripts are executable (`chmod +x`)
- [ ] Shebang line present (`#!/bin/bash`)
- [ ] `set -euo pipefail` for safety
- [ ] Error handling included

## 3. Non-Overlap Verification

### Domain Boundaries

| Skill | Exclusive Domain |
|-------|-----------------|
| platform-overview | Cross-layer status only |
| l0-infrastructure | Terraform, Talos, Cilium only |
| l1-cluster-services | MetalLB, external-dns, Karpenter only |
| l2-gitops-platform | Argo CD, Kyverno, Linkerd only |
| troubleshooting-pods | Pod debugging only |
| security-audit | RBAC, policies, CVE only |

### Keyword Analysis

Check that trigger keywords don't overlap:

```bash
# Extract descriptions
for skill in .claude/skills/*/SKILL.md; do
    echo "=== $(dirname $skill | xargs basename) ==="
    sed -n '/^description:/p' "$skill"
done
```

### Conflict Resolution

If overlap exists:
1. Narrow one skill's domain
2. Update description to be more specific
3. Add exclusion note in SKILL.md

## 4. Execution Mode Verification

### Read-Only Skills

Should have `allowed-tools` that only permit read operations:

```yaml
allowed-tools: Read, Glob, Grep, Bash(kubectl:get,describe,logs)
```

### Tiered Skills

Should allow read operations to auto-execute but require approval for writes:

```yaml
allowed-tools: Read, Glob, Grep, Bash(kubectl:*, terraform:*)
# Note: Write operations will still prompt for approval
```

## 5. Memory Integration

### Memory File Paths

Verify these paths are correct:
- `meta/memory/current-state.md`
- `meta/memory/architecture-decisions.md`
- `meta/memory/troubleshooting-history.md`
- `meta/memory/component-ownership.md`

### Memory Usage Pattern

Each SKILL.md should document which memory files to read:

```markdown
## Memory Files

Read these files for current context:
- `meta/memory/current-state.md` - Live infrastructure state
```

## 6. Testing

### Trigger Testing

Test that skill triggers on expected phrases:

| Skill | Test Phrase |
|-------|-------------|
| platform-overview | "What's the cluster status?" |
| l0-infrastructure | "Show me terraform state" |
| l1-cluster-services | "Check MetalLB configuration" |
| l2-gitops-platform | "Sync the Argo CD application" |
| troubleshooting-pods | "Why is my pod crashing?" |
| security-audit | "Audit RBAC permissions" |

### Negative Testing

Verify skills DON'T trigger incorrectly:

- l0-infrastructure should NOT trigger for "deploy application"
- troubleshooting-pods should NOT trigger for "create deployment"

## 7. Documentation Quality

### SKILL.md Content

- [ ] Quick reference section
- [ ] Common commands listed
- [ ] Memory files documented
- [ ] Reference docs linked
- [ ] Troubleshooting section

### Reference Docs

- [ ] Comprehensive coverage
- [ ] Code examples included
- [ ] Troubleshooting tips
- [ ] Cross-references to other docs
