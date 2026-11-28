---
name: graphify-mcp
description: "Query prebuilt codebase knowledge graphs (graph.json) for node lookup, community mapping, blast radius analysis, and structural reasoning using the Graphify MCP server."
---

# Graphify MCP Skill

This skill provides workflow guidance for querying codebase knowledge graphs using the **Graphify MCP server** (`graphify_*` tools). It enables structural reasoning across software projects, mapping architecture dependencies, finding core abstractions, and analyzing pull request blast radius.

---

## 1. Tool Overview & Capabilities

| Tool | Purpose | Primary Use Case |
|:---|:---|:---|
| `graphify_query_graph` | BFS/DFS natural language / keyword graph search | Find relevant code concepts or files for a requirement |
| `graphify_get_node` | Full metadata and attributes for a specific node | Inspect a known class, function, or module |
| `graphify_get_neighbors` | Direct inbound and outbound connections for a node | Trace callers, callees, or module dependencies |
| `graphify_get_community` | Retrieve all nodes belonging to a structural cluster | Examine modular subsystems or domain clusters |
| `graphify_god_nodes` | Find the highest degree centrality nodes | Identify core abstractions and critical codebase hubs |
| `graphify_graph_stats` | Summary of nodes, edges, communities, and density | Initial graph inspection & architectural metrics |
| `graphify_shortest_path` | Find dependency path between two distant concepts | Understand how module A interacts with module B |
| `graphify_get_pr_impact` | Assess files, nodes, and communities affected by a PR | Pre-merge impact assessment & regression risk |
| `graphify_list_prs` | List open PRs with CI state and graph impact | PR dashboard and triage planning |
| `graphify_triage_prs` | Rank PRs by architectural impact and risk score | Code review prioritization |

---

## 2. Standard Query Workflows

### Workflow 1: Initial Architecture Exploration
When approaching a codebase or new workspace domain:
1. Call `graph_stats` to understand total size and community structure.
2. Call `god_nodes` to identify key central hubs (classes, interfaces, controllers).
3. Call `get_community` on key community IDs to review subsystem boundaries.

```json
graphify_graph_stats {}
graphify_god_nodes {}
```

### Workflow 2: Feature / Refactoring Impact Analysis
Before modifying a class or API method:
1. Find the node using `get_node { "label": "TargetClassName" }`.
2. Inspect upstream/downstream dependants using `get_neighbors { "node_id": "TargetNodeID" }`.
3. If connecting two modules, trace coupling using `shortest_path { "source": "SourceModule", "target": "TargetModule" }`.

### Workflow 3: Pull Request Risk Triage
Before reviewing or merging a PR:
1. Run `get_pr_impact { "pr_number": 42 }` to get affected nodes and community blast radius.
2. Run `triage_prs {}` to score architectural risk across all active PRs.

---

## 3. Hot-Reloading & Project Switching

The Graphify MCP server maintains an internal LRU cache of project graphs.
- By default, queries execute against the graph path configured at server startup (`docs/graphify-out/graph.json`).
- To target a different project graph dynamically, pass `project_path` in tool calls:

```json
graphify_query_graph {
  "query": "authentication flow",
  "project_path": "C:\\CalismaAlani\\CodingPHP\\appstore\\docs\\graphify-out\\graph.json"
}
```
