# Skill Authoring Best Practices

Guidelines for creating effective Claude Code skills.

## Description Writing

### Good Descriptions

```yaml
# Specific, includes keywords, states when to use
description: Manages Talos Linux and Terraform infrastructure layer (L0). Use for terraform operations, talos cluster management, node provisioning, Cilium CNI configuration, or cluster bootstrap.
```

### Bad Descriptions

```yaml
# Too vague - won't trigger correctly
description: Helps with infrastructure

# First person - avoid
description: I can help you manage infrastructure

# No trigger keywords
description: Platform management capabilities
```

### Description Formula

```
[Action verb] [specific domain] [layer identifier]. Use for [keyword1], [keyword2], [keyword3], or [keyword4].
```

## Tool Restrictions

### Read-Only Pattern

For skills that should never make changes:

```yaml
allowed-tools: Read, Glob, Grep, Bash(kubectl:get,describe,logs,top)
```

### Tiered Pattern

For skills with read auto-execute, write needs approval:

```yaml
# All kubectl commands allowed, approval needed for destructive ones
allowed-tools: Read, Glob, Grep, Bash(kubectl:*)
```

### Restrictive Pattern

For highly sensitive operations:

```yaml
# Only specific commands allowed
allowed-tools: Read, Bash(talosctl:health,version)
```

## File Organization

### Directory Structure

```
.claude/skills/<skill-name>/
├── SKILL.md              # Required - main skill file
├── reference/            # Optional - detailed docs
│   ├── topic-a.md
│   └── topic-b.md
└── scripts/              # Optional - utility scripts
    ├── diagnose.sh
    └── validate.sh
```

### Naming Conventions

- **Directories**: kebab-case (`l0-infrastructure`)
- **SKILL.md**: Always uppercase
- **Reference files**: kebab-case (`common-errors.md`)
- **Scripts**: kebab-case with `.sh` extension

## Progressive Disclosure

### SKILL.md (Quick Reference)

Keep under 500 lines. Include:
- Quick commands for common tasks
- Memory file references
- Links to detailed docs
- Brief troubleshooting

### Reference Files (Detailed Docs)

Put comprehensive information here:
- Full command references
- Configuration templates
- Detailed troubleshooting
- Background context

### Scripts (Utilities)

For operations that should execute, not be read:
- Diagnostic collectors
- Validation scripts
- Status reporters

## Memory Integration

### Standard Memory Files

```markdown
## Memory Files

Read these files for current context:
- `meta/memory/current-state.md` - Live infrastructure state
- `meta/memory/architecture-decisions.md` - ADRs and design choices
- `meta/memory/troubleshooting-history.md` - Past issues and solutions
```

### When to Read Memory

- At start of skill execution
- When context is needed
- For troubleshooting past issues

## Avoiding Overlap

### Domain Boundaries

Each skill should own a specific domain:

| Skill | Owns | Does NOT Own |
|-------|------|--------------|
| l0-infrastructure | Terraform, Talos | Application deployment |
| l1-cluster-services | MetalLB, DNS, Karpenter | GitOps, policies |
| troubleshooting-pods | Debugging pods | Creating deployments |

### Keyword Separation

Ensure trigger keywords are unique:

```
l0-infrastructure:  terraform, talos, bootstrap, cilium, nodes
l1-cluster-services: metallb, dns, karpenter, loadbalancer
l2-gitops-platform:  argocd, gitops, kyverno, linkerd, policy
```

### Cross-References

If skills need to reference each other:

```markdown
For pod-level debugging, use the `troubleshooting-pods` skill.
```

## Script Best Practices

### Template

```bash
#!/bin/bash
# Script description
# Usage: ./script.sh [args]

set -euo pipefail

# Variables with defaults
VAR="${1:-default_value}"

# Main logic
echo "Running..."

# Error handling
if ! command -v kubectl &> /dev/null; then
    echo "kubectl not found"
    exit 1
fi

# Output
echo "Complete"
```

### Guidelines

1. Always use `set -euo pipefail`
2. Provide usage instructions
3. Use meaningful variable names
4. Include error handling
5. Provide clear output
6. Make executable: `chmod +x script.sh`

## Testing Skills

### Before Deployment

1. Validate frontmatter syntax
2. Check file references exist
3. Test scripts execute
4. Verify no keyword overlaps
5. Test trigger phrases

### After Deployment

1. Restart Claude Code to load skills
2. Test with natural language queries
3. Verify correct skill triggers
4. Check tool restrictions work
5. Validate memory file access
