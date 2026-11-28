# ENVIRONMENT.md — Run-Time Environment & Tool Paths

**Self-contained page. Read this before running any command.** Describes the host OS, shell, exact paths for **Godot**, **Blender**, **Elden Ring**, **SoulsTools**, **Android SDK / ADB**, and common failure modes for THIS machine.

---

## The running rule

An agent must never guess the shell, binary location, or game install path. Check this page first. If a new tool or workaround is discovered, record it here rather than re-deriving it every session.

---

## Host

| Property | Value |
|:---|:---|
| Operating system | Windows 11 (x64) |
| Shell | `pwsh` (PowerShell 7.6.10) |
| Path style | Backslash `\` (NTFS); use forward `/` in Godot `res://` and Markdown `file://` links |
| Case sensitivity | Case-insensitive filesystem (NTFS); Godot `res://` paths should still match exact casing for Android APK exports |
| Repo root (main worktree) | `C:\CalismaAlani\CodingC++\EldenMini` (`main`) |
| Active dev worktree | `C:\CalismaAlani\CodingC++\EldenMini\dev` (`dev` — **primary Godot project**) |
| Research worktree | `C:\CalismaAlani\CodingC++\EldenMini\research` (`research`) |
| Deploy worktree | `C:\CalismaAlani\CodingC++\EldenMini\deploy` (`deploy`) |
| Git remote | `https://github.com/Naloger/elden-mini.git` |

---

## Toolchain — Exact Paths on This Machine

### Game Engine & 3D Pipeline

| Tool | Version | Exact Path | How to invoke / Notes |
|:---|:---|:---|:---|
| **Godot Engine (CLI / Console)** | `4.7.2-stable` | `C:\CalismaAlani\Godot\Godot_v4.7.2-stable_win64\Godot_v4.7.2-stable_win64_console.exe` | Preferred for headless tests, scripts, and imports |
| **Godot Engine (GUI Editor)** | `4.7.2-stable` | `C:\CalismaAlani\Godot\Godot_v4.7.2-stable_win64\Godot_v4.7.2-stable_win64.exe` | Visual editor + WebSocket MCP bridge |
| **Godot Plugin Sources** | — | `C:\CalismaAlani\Godot\plugins\` | Contains `godot-mcp-enhanced`, `godot-statecharts`, `PankuConsole` |
| **Blender** | `5.2.0 LTS` | `C:\CalismaAlani\Blender\Blender 5.2\blender.exe` | Headless Python baking: `--background --python <script.py>` (bundles Python 3.13) |
| **Blender MCP Repo** | — | `C:\CalismaAlani\Blender\mcp-for-blender` | Add-on installed in `%APPDATA%\Blender Foundation\Blender\5.2\scripts\addons\blender_mcp.py` |

### Elden Ring Source Assets & Extraction Suite

| Tool / Resource | Exact Path | Purpose |
|:---|:---|:---|
| **Elden Ring Root** | `C:\Games\EldenRing\Elden Ring` | Base PC installation |
| **Elden Ring Game Dir** | `C:\Games\EldenRing\Elden Ring\Game` | Contains `eldenring.exe`, `regulation.bin`, `Data0..3.bdt/.bhd`, `DLC.bdt/.bhd`, and UXM-unpacked `chr\`, `parts\`, `map\`, `asset\`, `sd\`, `sound\` |
| **SoulsTools Root** | `C:\CalismaAlani\SoulsTools` | All FromSoftware modding/extraction tools & extracted caches |
| **UXM Selective Unpack** | `C:\CalismaAlani\SoulsTools\UXM-Selective-Unpack\UXM Selective Unpack 2.4.2.0\UXM Selective Unpack.exe` | Unpacks `.bdt`/`.bhd` archives selectively into `Game\` |
| **WitchyBND** | `C:\CalismaAlani\SoulsTools\WitchyBND\WitchyBND.exe` | Unpacks `.chrbnd.dcx`, `.partsbnd.dcx`, `.geombnd.dcx`, `.texbnd.dcx`, `.tpf`, `.anibnd.dcx` |
| **Aqua Toolset / SoulsModelTool** | `C:\CalismaAlani\SoulsTools\Aqua-Toolset\net9.0-windows7.0\SoulsModelTool.exe` | Converts `.flver` → `.fbx` (also `AquaModelTool.exe`, `AquaAutoRig.exe`) |
| **FLVER Editor** | `C:\CalismaAlani\SoulsTools\FLVER_Editor\FLVER_Editor.exe` | Inspects/converts `.flver` meshes and materials |
| **DS Anim Studio** | `C:\CalismaAlani\SoulsTools\DSAnimStudio\DS ANIM STUDIO.exe` | Visualizes `.anibnd.dcx` / `.hkx` animation IDs and TAE events |
| **Havok Toolset** | `C:\CalismaAlani\SoulsTools\HavokToolset\havok_toolset.exe` | Converts `.hkx` → `.glb` *(Warning: `hk_to_gltf` can corrupt quaternions on some `c0000` clips; verify before use)* |
| **Smithbox** | `C:\CalismaAlani\SoulsTools\Smithbox\Smithbox.Vulkan.exe` | 3D map viewer (`m16_00_00_00` Volcano Manor / Rykard Arena), param & MSB inspection |
| **rewwise-bnk2json** | `C:\CalismaAlani\SoulsTools\rewwise-bnk2json\bnk2json.exe` | Unpacks Wwise `.bnk` soundbanks into `.wem` |
| **vgmstream CLI** | `C:\CalismaAlani\SoulsTools\vgmstream\vgmstream-cli.exe` | Decodes `.wem` audio into `.wav` / `.ogg` |
| **gltf-transform** | `C:\CalismaAlani\SoulsTools\gltf-transform` | CLI glTF/GLB inspection and optimization |
| **Extracted Rykard Cache** | `C:\CalismaAlani\SoulsTools\extracted_rykard` | Extracted `c4710` boss, `wp_a_0935` Serpent-Hunter, `m16_00_00_00` arena pieces, `aeg270_*`/`aeg277_*` props, `anims` |
| **Extracted Crucible Cache** | `C:\CalismaAlani\SoulsTools\extracted_crucible` | Extracted Crucible Tree armor (`bd_m_2115`, `hd_m_2115`, `am_m_2110`, `lg_m_2110`) & Crucible Hornshield (`wp_a_2013`) |

### Android Deployment & General Runtimes

| Tool | Version / Details | Exact Path |
|:---|:---|:---|
| **Android SDK** | Platforms `34`, `35`, `36`; Build-Tools `34.0.0`–`36.0.0`; CMake `3.22.1` | `C:\Users\Asus\AppData\Local\Android\Sdk` |
| **Android NDK** | `28.2.13676358` | `C:\Users\Asus\AppData\Local\Android\Sdk\ndk\28.2.13676358` |
| **ADB** | Platform-Tools | `C:\Users\Asus\AppData\Local\Android\Sdk\platform-tools\adb.exe` (also on `PATH` via `scrcpy`) |
| **ADB MCP Server** | Node stdio server | `C:\CalismaAlani\Android\adb-mcp\dist\index.js` |
| **OpenJDK (`JAVA_HOME`)** | JDK 22 | `C:\CalismaAlani\Jdks\openJdk22` |
| **Python** | `3.11.15` | On `PATH` (`python`) |
| **Node.js** | `v24.22.1` | On `PATH` (`node`, `npx`) |
| **Git** | `2.56.1.windows.1` | `C:\Program Files\Git\cmd\git.exe` |

---

## Page-Native Command Patterns

### Godot 4.7.2 Headless Verification & Reimport

```powershell
# 1. Smoke test main scene for 120 frames (0 errors expected)
& "C:\CalismaAlani\Godot\Godot_v4.7.2-stable_win64\Godot_v4.7.2-stable_win64_console.exe" --headless --path "C:\CalismaAlani\CodingC++\EldenMini\dev" --quit-after 120

# 2. Run a standalone SceneTree diagnostic script
& "C:\CalismaAlani\Godot\Godot_v4.7.2-stable_win64\Godot_v4.7.2-stable_win64_console.exe" --headless --path "C:\CalismaAlani\CodingC++\EldenMini\dev" -s res://your_test.gd

# 3. Force reimport after replacing a .glb or texture in assets/
#    Note: delete stale cached .scn/.md5 in .godot/imported/ if needed, then run editor import scan.
Remove-Item "C:\CalismaAlani\CodingC++\EldenMini\dev\.godot\imported\*crucible_knight*" -Force
& "C:\CalismaAlani\Godot\Godot_v4.7.2-stable_win64\Godot_v4.7.2-stable_win64_console.exe" --headless --editor --quit --path "C:\CalismaAlani\CodingC++\EldenMini\dev"
```

### Blender 5.2 Headless Python Baking

```powershell
# Run an asset export / cleanup / animation baking script headlessly
& "C:\CalismaAlani\Blender\Blender 5.2\blender.exe" --background --python "path\to\script.py"
```

### Android Device Check & APK Deployment

```powershell
& "C:\Users\Asus\AppData\Local\Android\Sdk\platform-tools\adb.exe" devices
& "C:\Users\Asus\AppData\Local\Android\Sdk\platform-tools\adb.exe" install -r "C:\CalismaAlani\CodingC++\EldenMini\deploy\EldenMini.apk"
& "C:\Users\Asus\AppData\Local\Android\Sdk\platform-tools\adb.exe" logcat -s godot
```

### Git Operations (Worktree-Aware)

```powershell
git -C "C:\CalismaAlani\CodingC++\EldenMini\dev" status
git -C "C:\CalismaAlani\CodingC++\EldenMini\dev" add -A
git -C "C:\CalismaAlani\CodingC++\EldenMini\dev" commit -m "type(scope): summary"
git -C "C:\CalismaAlani\CodingC++\EldenMini\dev" push origin dev
```

---

## Shell Command Mapping (Windows + PowerShell 7)

| Linux / bash | PowerShell 7 (`pwsh`) | Notes |
|:---|:---|:---|
| `grep pattern file` | `Select-String -Path file -Pattern pattern` | — |
| `find . -name "*.gd"` | `Get-ChildItem -Recurse -Filter "*.gd"` | — |
| `cat file` | `Get-Content file` | Prefer the `read_file` tool |
| `sed -i 's/a/b/g'` | Use the `edit_file` tool | Prefer dedicated edit tools |
| `rm -rf dir` | `Remove-Item -Recurse -Force dir` | Use cautiously |
| `&&` chaining | Supported in PowerShell 7+ | Both shells accept it |
| `export VAR=val` | `$env:VAR = "val"` | Session-scoped |

---

## Common Failures & Resolutions

| Symptom | Likely Cause | Fix |
|:---|:---|:---|
| `godot --headless --editor --quit` hangs after `[ DONE ] first_scan_filesystem` | `godot_mcp_server` and `panku_console` editor plugins keep a background socket/loop alive | Wait for `[ DONE ] first_scan_filesystem`, confirm `.godot/imported/*.scn` updated, then terminate the headless editor process |
| Updated `.glb` still shows old meshes/animations in `-s` headless run | Standalone Godot (`-s`) does not auto-reimport `.glb` files | Delete matching `.godot/imported/<name>.*` files and run `--headless --editor --quit` once |
| `git add` / `git commit` fails with `.git/worktrees/dev/index.lock: Permission denied` | Standard sandbox cannot lock parent repo `.git/worktrees/` metadata | Run only the git staging/commit/push command with elevated access (outside sandbox); keep Godot/Blender/file edits sandboxed |
| Access denied reading `C:\Games\EldenRing` | Directory is outside the workspace sandbox | Only read/extract needed files from `C:\Games\EldenRing` when necessary, or reuse already extracted assets in `C:\CalismaAlani\SoulsTools\extracted_*` |
| `havok_toolset` glTF animations freeze in T-pose or spin wildly | Floating-point underflow (`10^-30`) / overflow (`10^32`) in decompressed HKX quaternions | Inspect quaternion norms first; bake clean unit-quaternion NLA tracks in Blender if corrupted |
| `test_*.gd` fails `assert` on physics timers in headless mode | `await process_frame` does not advance `_physics_process` reliably in headless mode | Use `await process_frame` to mount scene, then `await physics_frame` for physics ticks |
| `Weapon` vertices stretch toward origin in Godot | Weapon `.glb` contains a dummy `Armature`/`Skeleton3D` nested under character's `Skeleton3D` | Strip all armatures/modifiers/vertex groups in Blender and export weapons/shields as pure static `MeshInstance3D` |

---

## Tests

```powershell
# Canonical headless smoke test (0 errors)
& "C:\CalismaAlani\Godot\Godot_v4.7.2-stable_win64\Godot_v4.7.2-stable_win64_console.exe" --headless --path "C:\CalismaAlani\CodingC++\EldenMini\dev" --quit-after 120
```

## See Also

- `PROJECT_SUMMARY.md` — what EldenMini is.
- `PROJECT_SKELETON.md` — folder tree and rigging/code invariants.
- `MCP.md` — Godot, Blender, and ADB MCP configurations.
- `.agents/memory/research/TECH-elden-ring-asset-pipeline.md` — asset IDs, bone axes, and export pipeline details.
