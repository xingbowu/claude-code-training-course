# Claude Code Training Course

A comprehensive 6-day training program that takes development teams from zero to expert-level Claude Code users. All course materials are in Chinese.

## What is This?

This is a production-ready training curriculum for [Claude Code](https://github.com/anthropics/claude-code) — Anthropic's terminal-based AI coding agent. The course covers everything from basic setup to enterprise-scale multi-agent orchestration and CI/CD integration.

**Course Philosophy:** Claude Code is not autocomplete — it's an autonomous AI coworker. This course teaches developers to shift from "write code, AI helps" to "describe intent, AI executes."

## Course Structure

| Day | Topic | Focus |
|-----|-------|-------|
| Day 1 | Fundamentals | Setup, interaction modes, first tasks |
| Day 2 | CLAUDE.md Deep Dive | Project configuration, prompt engineering, templates |
| Day 3 | Hooks & Skills | Custom commands, automation hooks, Skills system |
| Day 4 | MCP & Multi-Agent | Model Context Protocol, parallel agent orchestration |
| Day 5 | Practical Scenarios | 6 real-world scenarios, debugging, migrations |
| Day 6 | Team Rollout | Governance, cost control, org-wide adoption |

**Format:** 18 hours total — 30% theory, 30% demos, 40% hands-on labs.

## Repository Structure

```
├── claude-code-training-course.md      # Master curriculum (full 6-day outline)
├── claude-code-best-practices-outline.md # Quick reference guide
├── day2-claude-md-deep-dive.md         # CLAUDE.md configuration deep dive
├── day3-hooks-deep-dive.md             # Hooks automation deep dive
├── day4-mcp-multiagent-deep-dive.md    # MCP & multi-agent deep dive
├── day5-practical-deep-dive.md         # Real-world scenarios & team rollout
├── supplementary-skills-deep-dive.md   # Skills system deep dive
└── labs/                               # 66 hands-on lab files
    ├── day1-basics/          # Node.js/Express starter project
    ├── day2-claude-md/       # CLAUDE.md templates & exercises
    ├── day3-commands/        # 4 production command templates
    ├── day3-skills/          # 8 installable Skill packages
    ├── day3-hooks/           # 6 hook scripts + settings.json
    ├── day4-permissions/     # Permission mode configurations
    ├── day4-team-config/     # Turnkey team `.claude/` setup
    ├── day5-mcp/             # MCP configs + custom server
    ├── day5-multi-agent/     # 3 orchestration scripts
    ├── day5-cicd/            # GitHub Actions workflows
    └── day6-scenarios/       # 6 real-world scenario projects
```

## Highlights

- **Production-Ready Templates** — Every config file, hook script, and Skill is copy-paste ready
- **8 Complete Skills** — dep-analyzer, code-review, security-scan, test-generator, perf-analyzer, smart-commit, db-migrate, onboard-guide
- **6 Hook Scripts** — Auto-formatting, dangerous command blocking, sensitive file protection, pre-commit gates, session welcome, audit logging
- **6 Real-World Scenarios** — Codebase exploration, production bug triage, Jest-to-Vitest migration, fullstack feature development, legacy modernization, new employee onboarding
- **3 GitHub Actions Workflows** — Automated PR review, issue triage, and docs generation
- **3 Multi-Agent Orchestration Patterns** — Sequential pipeline, parallel fan-out, role specialist
- **Team Governance Framework** — AI code classification, quality gates, ownership model, cost controls

## Key Concepts Taught

1. **CLAUDE.md is the keystone** — A well-crafted CLAUDE.md yields ~300% consistency improvement
2. **Hooks guarantee determinism** — Unlike CLAUDE.md (probabilistic), Hooks are 100% reliable
3. **Skills > Commands for reuse** — Community-shareable, auto-triggered, context-isolated
4. **MCP extends capabilities** — GitHub, database, Slack, and custom API integrations
5. **Multi-Agent orchestration** — Parallel development with git worktree isolation

## Getting Started

1. Install [Claude Code](https://github.com/anthropics/claude-code)
2. Start with `claude-code-training-course.md` for the full curriculum overview
3. Follow the day-by-day deep dive materials
4. Practice with the hands-on labs in the `labs/` directory

## Target Audience

Development teams of all roles — frontend, backend, fullstack, QA, and tech leads. No prior Claude Code experience required.

## Assessment

| Component | Weight |
|-----------|--------|
| Personal CLAUDE.md (Day 1-2) | 15% |
| `.claude/` configuration PR (Day 3) | 20% |
| Skills + ecosystem integration (Day 4) | 15% |
| CI/CD or multi-agent script (Day 5) | 15% |
| Team rollout plan presentation (Day 6) | 35% |

## References

- [anthropics/claude-code](https://github.com/anthropics/claude-code) — Official Claude Code repository
- [anthropics/skills](https://github.com/anthropics/skills) — Community skills marketplace (2,300+)
- [anthropics/claude-code-action](https://github.com/anthropics/claude-code-action) — GitHub Actions integration

## License

MIT
