$ErrorActionPreference = 'Stop'
Set-Location -LiteralPath $PSScriptRoot
if (-not (Test-Path -LiteralPath 'project.godot')) { throw 'Missing project.godot; place these scripts in the project directory.' }
$default = Get-Command godot -ErrorAction SilentlyContinue
$godot = Read-Host 'Path to Godot 4.8 console .exe (drag file here, or Enter to use godot from PATH)'
$godot = $godot.Trim().Trim('"')
if (-not $godot -and $default) { $godot = $default.Source }
if (-not $godot -or -not (Test-Path -LiteralPath $godot -PathType Leaf)) { throw 'Godot executable not found.' }
$godot = (Resolve-Path -LiteralPath $godot).Path
$logs = Join-Path $PSScriptRoot ('.godot\m3-12-' + (Get-Date -Format 'yyyyMMdd-HHmmss'))
New-Item -ItemType Directory -Path $logs -Force | Out-Null
Write-Host "Logs: $logs"
$results = New-Object System.Collections.Generic.List[string]
function Invoke-Check([string]$Name, [string[]]$Arguments, [int]$TimeoutSeconds) {
    Write-Host "Running $Name ..."
    $stdout = Join-Path $logs ($Name + '.out.log')
    $stderr = Join-Path $logs ($Name + '.err.log')
    # Start directly through .NET to retain the process handle and exit code.
    # Drain both redirected streams asynchronously, so a busy child cannot
    # block on a full pipe while the parent waits for it to exit.
    $info = New-Object System.Diagnostics.ProcessStartInfo
    $info.FileName = $godot
    # All arguments here are fixed tokens without whitespace (paths use '.').
    $info.Arguments = ($Arguments -join ' ')
    $info.WorkingDirectory = $PSScriptRoot
    $info.UseShellExecute = $false
    $info.CreateNoWindow = $true
    $info.RedirectStandardOutput = $true
    $info.RedirectStandardError = $true
    $process = New-Object System.Diagnostics.Process
    $process.StartInfo = $info
    $utf8 = New-Object System.Text.UTF8Encoding($false)
    $code = $null
    $timedOut = $false
    $streamsReady = $false
    try {
        if (-not $process.Start()) { throw "Could not start Godot for $Name." }
        $outTask = $process.StandardOutput.ReadToEndAsync()
        $errTask = $process.StandardError.ReadToEndAsync()
        if (-not $process.WaitForExit($TimeoutSeconds * 1000)) {
            $timedOut = $true
            try { $process.Kill(); $null = $process.WaitForExit(5000) } catch { }
        } else {
            $code = $process.ExitCode
        }
        $outReady = $outTask.Wait(5000)
        $errReady = $errTask.Wait(5000)
        $streamsReady = ($outReady -and $errReady)
        $outText = if ($outReady) { $outTask.Result } else { '[stdout did not close]' }
        $errText = if ($errReady) { $errTask.Result } else { '[stderr did not close]' }
        [System.IO.File]::WriteAllText($stdout, $outText, $utf8)
        [System.IO.File]::WriteAllText($stderr, $errText, $utf8)
    } finally {
        $process.Dispose()
    }
    if ($timedOut) {
        $results.Add("$Name : TIMEOUT after ${TimeoutSeconds}s")
        return $false
    }
    if (-not $streamsReady -or $null -eq $code) {
        $results.Add("$Name : FAIL (missing exit code or incomplete output)")
        return $false
    }
    $errors = @(Get-Content -LiteralPath $stderr -ErrorAction SilentlyContinue | Select-String -Pattern '(^|\s)(SCRIPT ERROR|ERROR|Parse Error):')
    $outputErrors = @(Get-Content -LiteralPath $stdout -ErrorAction SilentlyContinue | Select-String -Pattern '(^|\s)(SCRIPT ERROR|ERROR|Parse Error):')
    $ok = ($code -eq 0 -and $errors.Count -eq 0 -and $outputErrors.Count -eq 0)
    $status = if ($ok) { 'PASS' } else { 'FAIL' }
    $results.Add("$Name : $status (exit=$code, errors=$($errors.Count + $outputErrors.Count))")
    return $ok
}
try {
    if (-not (Invoke-Check 'version' @('--version') 15)) { throw 'Version check failed.' }
    $version = (Get-Content -LiteralPath (Join-Path $logs 'version.out.log') -Raw).Trim()
    if ($version -notmatch '^4\.8(\.|$)') { throw "Expected Godot 4.8, got: $version" }
    if (-not (Invoke-Check 'import' @('--headless','--path','.','--import') 45)) { throw 'Import failed.' }
    if (-not (Invoke-Check 'smoke' @('--headless','--path','.','--script','res://tests/smoke_main.gd') 45)) { throw 'Smoke test failed.' }
    if (-not (Invoke-Check 'regression' @('--headless','--path','.','--script','res://tests/run_tests.gd') 45)) { throw 'Regression failed or timed out.' }
    $regression = Get-Content -LiteralPath (Join-Path $logs 'regression.out.log') -Raw
    if ($regression -notmatch '(?m)^Tests:\s*[1-9][0-9]*, failed:\s*0\s*$') { throw 'Missing successful full-runner summary.' }
    $allProfiles = $true
    foreach ($count in @(50,200)) {
        $name = "profile-$count"
        $ok = Invoke-Check $name @('--headless','--path','.','--script','res://tests/benchmarks/economy_profile.gd','--',"$count") 180
        if ($ok) {
            $profile = Get-Content -LiteralPath (Join-Path $logs ($name + '.out.log')) -Raw
            if ($profile -notmatch '(?m)^M3-12 PROFILE: PASS') {
                $results.Add("$name : missing functional workload marker")
                $ok = $false
            }
        }
        if (-not $ok) { $allProfiles = $false }
    }
    if (-not $allProfiles) { throw 'One or more economy profiles failed.' }
    $results.Add('Automated checks passed; manual UI validation and roadmap review still required.')
    $exitCode = 0
} catch {
    $results.Add("BLOCKER: $($_.Exception.Message)")
    $exitCode = 1
} finally {
    $results | Set-Content -LiteralPath (Join-Path $logs 'summary.txt') -Encoding UTF8
    $results | ForEach-Object { Write-Host $_ }
    Write-Host "Send summary.txt, regression.out.log, profile-50.out.log and profile-200.out.log; include error logs on failure."
    Write-Host "Logs: $logs"
}
exit $exitCode
