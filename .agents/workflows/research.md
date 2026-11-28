---
description: External investigation of libraries, APIs, and best practices via the researcher agent.
---

# Research Workflow (`/research`)

This workflow invokes **`researcher`** to investigate libraries, frameworks, dependencies, and prior art.

## Workflow Execution Steps

### Step 1: Scope Definition
1. Define the research question (library/framework, version, specific concern).
2. Check `.agents/memory/research/` for existing research on the same topic.

### Step 2: Source Gathering
1. Collect information from official documentation, source code, and community guides.
2. Use `web_fetch` for online docs, `grep`/`glob` for codebase-local investigation.
3. Check for security advisories and deprecation notices.

### Step 3: Synthesis
1. Structure findings with summary, key facts, usage guidance, and gotchas.
2. Include concrete code examples for imports, config, and patterns.

### Step 4: Persistence
1. Write research to `.agents/memory/research/{topic}-research.md`.
2. Return recommendation to caller with path to the document.
