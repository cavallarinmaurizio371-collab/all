$ErrorActionPreference = 'Stop'
$ProjectRoot = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..')).Path
$VenvPath = Join-Path $ProjectRoot '.venv'
$PythonCommand = Get-Command python -ErrorAction SilentlyContinue
if ($null -eq $PythonCommand) {
  throw 'Python was not found. Install 64-bit Python 3.12 and reopen PowerShell.'
}
$BasePython = $PythonCommand.Source
$Version = & $BasePython -c "import sys; print(f'{sys.version_info.major}.{sys.version_info.minor}')"
if ($Version -ne '3.12') {
  throw "Python 3.12 is required for the tested environment; found Python $Version at $BasePython"
}
if (-not (Test-Path -LiteralPath $VenvPath)) { & $BasePython -m venv $VenvPath }
$env:PIP_CACHE_DIR = Join-Path $ProjectRoot 'cache\pip'
$env:TEMP = Join-Path $ProjectRoot 'cache\temp'
$env:TMP = $env:TEMP
New-Item -ItemType Directory -Force -Path $env:PIP_CACHE_DIR,$env:TEMP | Out-Null
& (Join-Path $VenvPath 'Scripts\python.exe') -m pip install --disable-pip-version-check --upgrade pip
if ($LASTEXITCODE -ne 0) { throw "Local pip upgrade failed with exit code $LASTEXITCODE" }
& (Join-Path $VenvPath 'Scripts\python.exe') -m pip install --disable-pip-version-check --timeout 180 --retries 5 -r (Join-Path $ProjectRoot 'requirements.txt')
if ($LASTEXITCODE -ne 0) { throw "Project-local dependency installation failed with exit code $LASTEXITCODE" }
$CudaReady = & (Join-Path $VenvPath 'Scripts\python.exe') -c "import torch; print('1' if torch.cuda.is_available() else '0')"
if ($CudaReady -eq '1') { Write-Host 'Setup complete. CUDA acceleration is available.' }
else { Write-Warning 'Setup complete in CPU mode. Install a driver-compatible CUDA PyTorch build if GPU acceleration is required.' }
Write-Host 'Next: run scripts\download_models.ps1, calibrate this camera, then run scripts\run.ps1'
