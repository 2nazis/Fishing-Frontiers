# Run from a PowerShell session: . .\Tools\enable_python.ps1
# Adds an existing Python 3 installation to this session's PATH.
$pythonCandidates = @(
    (Get-Command python.exe -All -ErrorAction SilentlyContinue | ForEach-Object Source),
    (Get-ChildItem -Path (Join-Path $env:USERPROFILE 'AppData\Local\Programs\Python') -Filter python.exe -Recurse -ErrorAction SilentlyContinue | ForEach-Object FullName)
) | Where-Object { $_ -and $_ -notlike '*\Microsoft\WindowsApps\*' } | Select-Object -Unique

$pythonExe = $pythonCandidates | Where-Object {
    try { (& $_ -c 'import sys; print(sys.version_info >= (3, 10))' 2>$null) -eq 'True' }
    catch { $false }
} | Select-Object -First 1

if (-not $pythonExe) {
    throw 'Python 3.10 or newer was not found. Install Python, then rerun this script.'
}

$pythonDir = Split-Path -Parent $pythonExe
$env:Path = "$pythonDir;$env:Path"
Write-Host "Python ready: $pythonExe"
