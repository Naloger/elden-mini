param(
    [switch]$UpdateBaseline,
    [switch]$SkipVisual
)

$ErrorActionPreference = "Stop"
$Godot = "C:\CalismaAlani\Godot\Godot_v4.7.2-stable_win64\Godot_v4.7.2-stable_win64_console.exe"
$Proj = (Resolve-Path "$PSScriptRoot\..").Path

Write-Host "`n[1/4] Running Headless Rig, Animation & Scene QA..." -ForegroundColor Cyan
& $Godot --headless --path $Proj -s res://tools/verify_rig_and_anims.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

Write-Host "`n[2/4] Running End-to-End Gameplay & Combat E2E Tests..." -ForegroundColor Cyan
& $Godot --headless --path $Proj -s res://tools/test_gameplay_e2e.gd
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

if (-not $SkipVisual) {
    Write-Host "`n[3/4] Capturing 8-View Vulkan Visual QA Screenshots..." -ForegroundColor Cyan
    & $Godot --path $Proj -s res://tools/capture_visual_qa.gd
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

    if ($UpdateBaseline) {
        Write-Host "`n[4/4] Updating Golden Visual QA Baselines..." -ForegroundColor Yellow
        & $Godot --headless --path $Proj -s res://tools/visual_diff_gate.gd -- --update-baseline
    } else {
        Write-Host "`n[4/4] Running Visual Regression Diff Gate..." -ForegroundColor Cyan
        & $Godot --headless --path $Proj -s res://tools/visual_diff_gate.gd
    }
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
}

Write-Host "`nALL ELDENMINI QA GATES PASSED!" -ForegroundColor Green
