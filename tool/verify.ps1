# Format, analyze, test. Exit non-zero on first failure.
# Usage: powershell -NoProfile -ExecutionPolicy Bypass -File tool/verify.ps1 [-SkipFormat] [-SkipAnalyze] [-SkipTest] [-- <flutter test args>]
param(
  [switch]$SkipFormat,
  [switch]$SkipAnalyze,
  [switch]$SkipTest,
  [Parameter(ValueFromRemainingArguments = $true)]
  [string[]]$TestArgs
)

$ErrorActionPreference = 'Stop'
Set-Location (Split-Path $PSScriptRoot -Parent)

function Invoke-Step([string]$Label, [scriptblock]$Block) {
  Write-Host "==> $Label" -ForegroundColor Cyan
  & $Block
  if ($LASTEXITCODE -ne 0) {
    throw "FAILED: $Label (exit $LASTEXITCODE)"
  }
}

if (-not $SkipFormat) {
  Invoke-Step 'dart format .' { dart format . }
}
if (-not $SkipAnalyze) {
  Invoke-Step 'flutter analyze' { flutter analyze }
}
if (-not $SkipTest) {
  Invoke-Step 'flutter test' {
    if ($TestArgs -and $TestArgs.Count -gt 0) {
      flutter test @TestArgs
    } else {
      flutter test
    }
  }
}

Write-Host 'OK: verify complete' -ForegroundColor Green
