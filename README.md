# agent-pipeline-pilot

Pilot of an issue-to-PR pipeline: label an issue `agent:designing`, and Claude Code writes a design PR. Merge it, and Claude implements it in Apex, validates it against a Salesforce Developer Edition org (validation only, nothing is saved), and opens an implementation PR for review.

- Rules for the agent: `CLAUDE.md`
- Playbooks: `.claude/skills/`
- Workflows: `.github/workflows/`
