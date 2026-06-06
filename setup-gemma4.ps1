# Gemma 4 12B 本地模型自動安裝腳本（Windows）
# 適用於 OpenCode 桌面版 / CLI 整合
# 使用前請確認：NVIDIA GPU（建議 12GB VRAM 以上）

#Requires -RunAsAdministrator

$ErrorActionPreference = "Stop"
$Host.UI.RawUI.WindowTitle = "Gemma 4 12B Setup"

Write-Host "=== Gemma 4 12B 本地安裝腳本 ===" -ForegroundColor Cyan
Write-Host ""

# ---------- 步驟 1：檢查 Ollama ----------
Write-Host "[1/4] 檢查 Ollama ..." -ForegroundColor Yellow
$ollamaPath = Get-Command ollama -ErrorAction SilentlyContinue
if (-not $ollamaPath) {
    Write-Host "  Ollama 未安裝，正在下載安裝 ..." -ForegroundColor Yellow
    $installer = "$env:TEMP\OllamaSetup.exe"
    Invoke-WebRequest -Uri "https://ollama.com/download/OllamaSetup.exe" -OutFile $installer
    Start-Process -Wait -FilePath $installer -ArgumentList "/S"
    Write-Host "  Ollama 安裝完成" -ForegroundColor Green
} else {
    Write-Host "  Ollama 已安裝：$(ollama --version)" -ForegroundColor Green
}

# ---------- 步驟 2：啟用 Ollama 服務 ----------
Write-Host "[2/4] 啟動 Ollama 服務 ..." -ForegroundColor Yellow
$ollamaProc = Get-Process ollama -ErrorAction SilentlyContinue
if (-not $ollamaProc) {
    Start-Process ollama -WindowStyle Hidden
    Start-Sleep -Seconds 5
}
# 等候 port 11434
$s = Get-Date
while ($true) {
    $port = netstat -ano | Select-String ":11434.*LISTENING"
    if ($port) { break }
    if ((Get-Date)-$s -gt [TimeSpan]::FromSeconds(30)) {
        Write-Host "  Ollama 啟動失敗" -ForegroundColor Red; exit 1
    }
    Start-Sleep -Seconds 1
}
Write-Host "  Ollama 服務已就緒" -ForegroundColor Green

# ---------- 步驟 3：下載 Gemma 4 12B ----------
Write-Host "[3/4] 下載 Gemma 4 12B（Q4_K_M, ~7.6GB）..." -ForegroundColor Yellow
ollama pull gemma4:12b
if ($LASTEXITCODE -ne 0) {
    Write-Host "  下載失敗，請確認 Ollama 版本 >= 0.30.6" -ForegroundColor Red; exit 1
}
Write-Host "  gemma4:12b 下載完成" -ForegroundColor Green

# ---------- 步驟 4：寫入 OpenCode 設定 ----------
Write-Host "[4/4] 寫入 OpenCode 設定 ..." -ForegroundColor Yellow
$configDir = "$env:USERPROFILE\.config\opencode"
$configFile = "$configDir\opencode.json"
if (-not (Test-Path $configDir)) {
    New-Item -ItemType Directory -Path $configDir -Force | Out-Null
}

$config = @{
    '$schema' = "https://opencode.ai/config.json"
    model     = "ollama/gemma4-12b"
    provider  = @{
        ollama = @{
            npm  = "@ai-sdk/openai-compatible"
            name = "Ollama (local)"
            options = @{
                baseURL = "http://localhost:11434/v1"
            }
            models = @{
                "gemma4-12b" = @{
                    id   = "gemma4:12b"
                    name = "Gemma 4 12B"
                    options = @{
                        num_ctx = 131072
                    }
                }
            }
        }
    }
}

$config | ConvertTo-Json -Depth 10 | Set-Content -Path $configFile -Encoding UTF8
Write-Host "  設定已寫入：$configFile" -ForegroundColor Green

# ---------- Context 調校測試 ----------
Write-Host ""
Write-Host "=== Context 調校測試 ===" -ForegroundColor Cyan
Write-Host "測試 num_ctx = 131072（128K），應 100% GPU 全速" -ForegroundColor Yellow

$testJson = '{"model":"gemma4:12b","prompt":"你好","stream":false,"options":{"num_ctx":131072}}' | Set-Content -Path "$env:TEMP\gemma_test_ctx.json" -Encoding Ascii
$result = & curl.exe -s --max-time 60 -d "@$env:TEMP\gemma_test_ctx.json" http://localhost:11434/api/generate
if ($result -match '"response"') {
    Write-Host "  ✅ 模型回應成功" -ForegroundColor Green
} else {
    Write-Host "  ⚠️ 回應異常，請手動確認" -ForegroundColor Red
}

Write-Host ""
Write-Host "=== 安裝完成 ===" -ForegroundColor Green
Write-Host "在 OpenCode 中輸入 /models 選擇：Ollama (local) > Gemma 4 12B" -ForegroundColor Cyan
Write-Host "或在終端機執行：ollama launch opencode --model gemma4:12b" -ForegroundColor Cyan
