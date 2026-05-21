---
name: git-commit-message
description: Use when creating Git commits in this repository; requires a concise title, detailed commit body, and Co-Authored-By trailer.
---

# Git Commit Message

Use this skill whenever creating a Git commit in this repository.

## Commit Format

Every commit message must include:

1. A concise title line.
2. A detailed body explaining the meaningful changes.
3. A `Co-Authored-By` trailer.

Use this shape:

```text
<type>: <short summary>

<Detailed paragraph or bullets explaining what changed and why.>

Co-Authored-By: Codex <codex@openai.com>
```

## Title

Keep the title short and action-oriented.

Preferred types:

- `docs`: documentation changes
- `feat`: user-facing feature
- `fix`: bug fix
- `refactor`: behavior-preserving code change
- `test`: test-only change
- `chore`: tooling, configuration, or maintenance

## Body

The body should describe the actual project impact, not repeat file names mechanically.

Good body content:

- Requirements or behavior clarified
- Architecture or model decisions recorded
- Configuration or operational assumptions added
- Any notable scope decision or tradeoff

Avoid vague bodies such as `Updated files` or `Misc changes`.

## Trailer

Always end with:

```text
Co-Authored-By: Codex <codex@openai.com>
```

If the user explicitly provides a different co-author, use the provided trailer instead.
