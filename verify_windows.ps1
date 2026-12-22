param([switch]$RequireCuda)
$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot
function Invoke-Checked {
  param([string[]]$Arguments)
  & python @Arguments
  if ($LASTEXITCODE -ne 0) { throw "Verification command failed: python $($Arguments -join ' ')" }
}
Invoke-Checked -Arguments @("-m", "unittest", "discover", "-v")
$device = "auto"
$gpuArgs = @("scripts/check_gpu.py")
if ($RequireCuda) {
  $device = "cuda"
  $gpuArgs += "--require-cuda"
}
Invoke-Checked -Arguments $gpuArgs
Invoke-Checked -Arguments @("scripts/train_synthetic_cnn.py", "--device", $device, "--epochs", "8", "--output", "models/local_phantom_check.pt")
Invoke-Checked -Arguments @("scripts/infer_synthetic_cnn.py", "--device", $device, "--model", "models/local_phantom_check.pt")
Invoke-Checked -Arguments @("tests/browser_smoke.py")
Write-Host "Local software, model and browser checks completed. This does not validate any medical diagnosis."
