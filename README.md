# Gemma 4 12B 本機安裝（Windows）＋ OpenCode 整合

讓本機的 Gemma 4 12B（Ollama）直接當 OpenCode 的模型用。RTX 4080 Laptop 12GB 實測。

## 安裝

```powershell
# 1. 以系統管理員開 PowerShell，執行一鍵腳本（安裝／升級 Ollama、拉 Gemma 4 12B Q4_K_M、設定 context）
powershell -ExecutionPolicy Bypass -File .\setup-gemma4.ps1

# 2. 把 opencode.json 的 provider 段合併到你的 ~/.config/opencode/opencode.json
```

## Context 長度

12GB VRAM 的安全上限是 **128K（131072）**，維持 100% GPU；192K 開始掉 CPU，256K 會卡死。詳見 `CLAUDE.md` 的表格。

## 檔案

| 檔案 | 用途 |
|---|---|
| `setup-gemma4.ps1` | 一鍵安裝腳本 |
| `opencode.json` | OpenCode 設定參考 |
| `CLAUDE.md` | 專案筆記（給 agent 讀） |
