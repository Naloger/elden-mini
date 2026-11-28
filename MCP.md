# MCP.md — EldenMini MCP Servers & Integration Guide

Self-contained reference for the Model Context Protocol (MCP) servers relevant to **EldenMini** development (Godot 4.7, Blender 5.2, Android ADB, documentation, research, and codebase graph queries).

> **Security & Runtime Notes:**
> - Never commit raw API keys or credentials to this repository. Use environment placeholders (`"{env:VAR}"`) in shared docs.
> - MCP config is loaded once at startup and is **not hot-reloaded**. Restart your client after modifying `mcp_config.json` or `opencode.json`.

---

## Relevant Servers at a Glance

| Server | Type | Purpose in EldenMini | Tool namespace |
|:---|:---|:---|:---|
| `godot` | local | Godot 4.7 headless CLI + Editor WebSocket + runtime Game Bridge (scenes, scripts, QA, screenshots) | `godot_*` |
| `blender` | local | Blender 5.2 control: run `bpy` scripts, inspect meshes/bones, decimate, bake textures, export `.glb` | `blender_*` |
| `adb` | local | Android Debug Bridge: device list, APK install/deploy, `logcat` logs, shell commands, screenshots | `adb_*` |
| `context7` | remote | Up-to-date library/framework documentation (Godot 4.x, Blender Python API, Android Gradle/NDK) | `context7_*` |
| `exa` | remote | Semantic web search & clean page extraction for shader/rigging/FromSoft modding references | `exa_*` |
| `graphify` | local | Knowledge-graph queries over a prebuilt `graph.json` for structural codebase reasoning | `graphify_*` |

---

## 1. `godot` — Godot 4.7 Engine, Scene & Runtime Control

Local MCP server (`godot-mcp-enhanced`) with three tiers (Headless CLI + Editor WebSocket + Game Bridge) to inspect/edit scenes and GDScripts, validate scripts, run the game, capture viewport screenshots, and run QA checks.

- **Source**: <https://github.com/wgt19861219/godot-mcp-enhanced>
- **Local clone**: `C:\CalismaAlani\Godot\plugins\godot-mcp-enhanced`
- **Godot CLI binary**: `C:\CalismaAlani\Godot\Godot_v4.7.2-stable_win64\Godot_v4.7.2-stable_win64_console.exe`
- **Editor plugin**: `addons/godot_mcp_server/` (enabled in `project.godot`)

### Registration (`mcp_config.json`)

```jsonc
{
  "mcpServers": {
    "godot": {
      "command": "npx",
      "args": ["-y", "godot-mcp-enhanced"],
      "env": {
        "GODOT_PATH": "C:\\CalismaAlani\\Godot\\Godot_v4.7.2-stable_win64\\Godot_v4.7.2-stable_win64_console.exe",
        "GODOT_MCP_UPDATE_CHECK": "false"
      }
    }
  }
}
```

---

## 2. `blender` — Blender 5.2 3D Scene & Mesh Pipeline

Local MCP server (`mcp-for-blender`) connecting to a live Blender 5.2 instance via the `blender_mcp.py` add-on socket for `bpy` execution, mesh decimation, texture wiring, armature fixes, and `.glb` export.

- **Source**: <https://github.com/ahujasid/mcp-for-blender>
- **Local clone**: `C:\CalismaAlani\Blender\mcp-for-blender`
- **Executable**: `C:\Users\Asus\AppData\Roaming\uv\tools\mcp-for-blender\Scripts\mcp-for-blender.exe`
- **Add-on path**: `C:\Users\Asus\AppData\Roaming\Blender Foundation\Blender\5.2\scripts\addons\blender_mcp.py`
- **To connect**: Open Blender 5.2 → **Edit → Preferences → Add-ons** → enable **Interface: Blender MCP** → 3D Viewport sidebar (`N`) → **BlenderMCP** → **Connect to MCP server**.

### Registration (`mcp_config.json`)

```jsonc
{
  "mcpServers": {
    "blender": {
      "command": "C:\\Users\\Asus\\AppData\\Roaming\\uv\\tools\\mcp-for-blender\\Scripts\\mcp-for-blender.exe"
    }
  }
}
```

> Note: For automated batch exports when the Blender GUI is closed, prefer running Blender headlessly via CLI (`blender.exe --background --python <script.py>` — see `ENVIRONMENT.md`).

---

## 3. `adb` — Android Debug Bridge

Local MCP server (`adb-mcp`) wrapping `adb` for listing connected Android phones, installing exported APKs, tailing `logcat`, running shell commands, and capturing device screenshots.

- **Source**: <https://github.com/srmorete/adb-mcp>
- **Local build**: `C:\CalismaAlani\Android\adb-mcp\dist\index.js`
- **System `adb.exe`**: `C:\Users\Asus\AppData\Local\Android\Sdk\platform-tools\adb.exe`

### Registration (`mcp_config.json`)

```jsonc
{
  "mcpServers": {
    "adb": {
      "command": "node",
      "args": ["C:\\CalismaAlani\\Android\\adb-mcp\\dist\\index.js"]
    }
  }
}
```

---

## 4. `context7` — Up-to-Date Framework Docs

Remote MCP server for version-accurate API references (e.g., Godot 4.x `Skeleton3D`, `BoneAttachment3D`, `AnimationPlayer`, Blender 5.2 `bpy`).

```jsonc
{
  "mcp": {
    "context7": {
      "type": "remote",
      "url": "https://mcp.context7.com/mcp",
      "enabled": true,
      "headers": {
        "CONTEXT7_API_KEY": "{env:CONTEXT7_API_KEY}"
      }
    }
  }
}
```

---

## 5. `exa` — Semantic Web Research

Remote MCP server for semantic search and clean webpage extraction.

```jsonc
{
  "mcp": {
    "exa": {
      "type": "remote",
      "url": "https://mcp.exa.ai/mcp?tools=web_search_exa,web_fetch_exa,web_search_advanced_exa,agent_tools",
      "enabled": true,
      "headers": {
        "x-api-key": "{env:EXA_API_KEY}"
      }
    }
  }
}
```

---

## 6. `graphify` — Codebase Knowledge Graph

Local MCP server serving a prebuilt `graph.json` for architectural node/neighbor queries and blast-radius analysis.

- **Executable**: `C:\Users\Asus\AppData\Roaming\uv\tools\graphifyy\Scripts\python.exe -m graphify.serve <path-to-graph.json>`
- **Related skill**: `.agents/skills/graphify-mcp/SKILL.md`

---

## Troubleshooting

| Symptom | Likely cause | Fix |
|:---|:---|:---|
| `blender` MCP not responding | Add-on not enabled or socket not started in Blender GUI | Open Blender 5.2 → `N` sidebar → **BlenderMCP** → **Connect to MCP server**, or use headless `blender.exe --background --python` |
| `godot` MCP editor tools unreachable | Godot Editor is closed or `godot_mcp_server` plugin disabled | Open `dev/project.godot` in Godot 4.7.2 and confirm `godot_mcp_server` is enabled under **Project Settings → Plugins** |
| `adb` lists no devices | USB debugging off or cable/driver issue | Enable USB debugging on device and verify `adb devices` via `C:\Users\Asus\AppData\Local\Android\Sdk\platform-tools\adb.exe` |
| Remote server auth failure (`context7`/`exa`) | Missing API key env var in global client config | Verify key is set in `~/.gemini/config/mcp_config.json` or `~/.config/opencode/opencode.json` (never commit keys to repo) |
