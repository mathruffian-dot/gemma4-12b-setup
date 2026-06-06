# Gemma 4 12B 本地模型架構專案

## 專案簡介
專門用來架構、佈署與整合本地 Gemma 4 12B 模型的專案，讓 Gemma 4 能在 OpenCode 環境中順暢運作。

## 關鍵時程
<!-- 尚未設定 -->

## 語言與風格
- 所有回應、文件皆使用**繁體中文**
- 修改前先確認計畫，優先保留原有資料結構

## Obsidian 關聯資料
以下 Obsidian 筆記可作為佐證素材，路徑相對於 vault 根目錄：
<!-- 待補充 -->

## 目前進度
- [x] 專案初始化
- [x] Ollama 升級至 v0.30.6
- [x] 下載 Gemma 4 12B（Q4_K_M, 7.6GB）
- [x] OpenCode 整合設定
- [x] Context 長度調校（RTX 4080 Laptop 12GB）

## 已知限制：RTX 4080 Laptop 12GB Context 調校

| num_ctx | VRAM | 運算位置 | 狀態 |
|---|---|---|---|
| 8K–128K (131072) | ~8.2 GB | 100% GPU | ✅ 全速 |
| 192K (196608) | 9.6 GB | 79% GPU / 21% CPU | ⚠️ 開始掉 CPU |
| 256K (262144) | 9.9 GB | 71% GPU / 29% CPU | ❌ 會卡死 |

**安全上限：128K（131072），維持 100% GPU 全速。**

> Gemma 4 採用 sliding-window attention，KV cache 很省：從 8K 拉到 128K，VRAM 幾乎不變。

## 最近更動紀錄
| 日期 | 變更摘要 | GDrive | Obsidian | GitHub |
|------|----------|--------|----------|--------|
| 2026-06-06 | 專案初始化 | ✅ | ✅ | ✅ |
| 2026-06-06 | 安裝 Gemma 4 12B + OpenCode 整合 | ✅ | ✅ | ✅ |
| 2026-06-06 | Context 調校 + 公開 repo | ✅ | ✅ | ✅ |

## 資料夾結構
```
G:\我的雲端硬碟\2025_Gamma4_12B\
├── CLAUDE.md              # 本專案設定檔
├── setup-gemma4.ps1       # Windows 一鍵安裝腳本
└── opencode.json           # OpenCode 設定檔參考
```

## 三處同步指引

| 平台 | 路徑 / 位置 | 用途 |
|------|-------------|------|
| Google Drive | `G:\我的雲端硬碟\2025_Gamma4_12B\` | 主要工作目錄 |
| Obsidian | `2025_Gamma4_12B/` | 第二大腦與草稿 |
| GitHub | `mathruffian-dot/gemma4-12b-setup` | 公開安裝指南（含自動腳本） |

## 工作注意事項
- 此資料夾位於 Google 雲端硬碟
- 跨裝置作業，每次開始前應先瀏覽現有檔案確認最新狀態
- 新增或修改檔案後，更新「資料夾結構」與「最近更動紀錄」
- 每次對話結束前，確認三處同步狀態是否一致

## 跨裝置工作流程
1. **開工前**：瀏覽「目前進度」與「最近更動紀錄」
2. **工作中**：優先在 Google Drive 編輯，完成後同步至 Obsidian
3. **收工前**：更新「最近更動紀錄」，標記同步狀態
4. **跨電腦切換**：Google Drive 自動同步、Obsidian 確認 vault 同步、GitHub `git pull`
