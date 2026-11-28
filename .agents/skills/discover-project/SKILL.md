---
name: discover-project
description: Scans the repository to detect language, framework, package manager, build/test/CI configuration, and existing agent tooling. Writes or updates `PROJECT_SKELETON.md`.
---

# Skill: discover-project

## Steps
1. SCAN repository for language indicators: `composer.json` (PHP), `package.json` (JS/TS), `pyproject.toml` (Python), `Cargo.toml` (Rust), etc.
2. DETECT frameworks from `require`/`dependencies` blocks.
3. DETECT package managers from lockfiles (`composer.lock`, `package-lock.json`, `pnpm-lock.yaml`, etc.).
4. DETECT build system from config files (`nuxt.config.ts`, `vite.config.*`, `webpack.*`, `tsconfig.json`).
5. DETECT testing framework from dev dependencies or config files (`phpunit.xml`, `jest.config.*`, `pytest.ini`).
6. CHECK for CI/CD configs (`.github/`, `.gitlab-ci.yml`, `Jenkinsfile`, `azure-pipelines.yml`).
7. CHECK for existing agent tooling directories (`.agents/agents/`, `.memory/`, `.cursor/`, `.claude/`, or equivalent).
8. CHECK for `docs/` and architecture notes.
9. WRITE or UPDATE `PROJECT_SKELETON.md` with all findings.
10. RECORD the current date under `## Last Discovery Run`.
