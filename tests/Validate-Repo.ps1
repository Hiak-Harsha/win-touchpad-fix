$ErrorActionPreference = "Stop"

$repoRoot = Split-Path -Parent $PSScriptRoot
$scripts = @("WinTouchpadFix.ps1", "install.ps1")

foreach ($script in $scripts) {
    $path = Join-Path $repoRoot $script
    if (-not (Test-Path $path)) {
        throw "Missing PowerShell script: $path"
    }
    $tokens = $null
    $errors = $null
    [void][System.Management.Automation.Language.Parser]::ParseFile($path, [ref]$tokens, [ref]$errors)
    if ($errors -and $errors.Count -gt 0) {
        $msg = ($errors | ForEach-Object { "$($_.Extent.StartLineNumber): $($_.Message)" }) -join "; "
        throw "Syntax errors in ${script}: $msg"
    }
}

$mainAst = [System.Management.Automation.Language.Parser]::ParseFile((Join-Path $repoRoot "WinTouchpadFix.ps1"), [ref]$tokens, [ref]$errors)
$paramNames = $mainAst.ParamBlock.Parameters | ForEach-Object { $_.Name.VariablePath.UserPath }
foreach ($expected in @("AuditOnly", "Revert", "NoRestorePoint")) {
    if ($paramNames -notcontains $expected) {
        throw "WinTouchpadFix.ps1 missing expected parameter: -$expected"
    }
}

foreach ($bat in @("Audit_Only.bat", "Instant_Revive.bat", "Revert_Fix.bat", "Run_Fix.bat")) {
    if (-not (Test-Path (Join-Path $repoRoot $bat))) {
        throw "Missing batch launcher: $bat"
    }
}

Write-Output "All WinTouchpadFix validation checks passed."
