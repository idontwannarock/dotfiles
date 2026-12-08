# User Scripts

供使用者手動執行的輔助腳本。原始碼位於 `home/dot_local/bin/`，經 chezmoi 部署到 `~/.local/bin/`。

> 新增腳本一律放 `home/dot_local/bin/`。為什麼這條分界是雙向的、放錯會怎樣，見 [`context/`](../context/index.md) 的詞彙表 `.chezmoiroot` 條目。

## 腳本清單

| 腳本 | 平台 | 說明 | 呼叫方式 |
|------|------|------|----------|
| `scoop-interactive-update.ps1` | Windows | 互動式更新 scoop 套件 | `scoopupdate` alias |
| `switch-pwsh-to-msi.ps1` | Windows | 將 Microsoft Store（MSIX）版 PowerShell 7 換成官方 MSI 版 | 手動執行，需系統管理員權限 |
| `sdkupdate` | Linux/WSL、macOS | 互動式更新 SDKMAN 套件（JDK、Maven、Gradle…） | `sdkupdate`（`~/.local/bin` 已在 PATH，不需 alias） |
| `media-fetch` | Linux/WSL、macOS | 把一支線上影片（YouTube、Facebook 或其他 yt-dlp 支援的站）存成影片檔、縮圖、手寫字幕與完整 metadata | `media-fetch <url>` |
| `media-transcribe` | Linux/WSL、macOS | 讀 `media-fetch` 存好的資料夾，產出逐字稿。不連網 | `media-transcribe <資料夾>` |
| `media-transcript-review` | Linux/WSL、macOS | 校正 whisper 逐字稿的錯字：`prep` 把可疑詞連同前後文和一張影片截圖整理成 `review/cases.md`，`apply` 依模型的判斷改檔。不呼叫模型，也不連網 | 由 `media-transcribe` skill 的第 2 步呼叫；`media-transcript-review --help` |
| `youtube-api` | Linux/WSL、macOS | 用 YouTube Data API v3 操作自己的帳號：列播放清單、把影片加進播放清單，或任意一個 API 呼叫 | `youtube-api playlist-add <清單名或 id> <影片網址或 id>`；第一次要先 `youtube-api auth` |
| `spotify-api` | Linux/WSL、macOS | 用 Spotify Web API 操作自己的帳號：列歌單、列歌單裡的歌，或任意一個 API 呼叫 | `spotify-api items <歌單名或 id>`；第一次要先 `spotify-api auth` |
| `agent-mux` | Linux/WSL（Windows、macOS 未驗證） | 在 herdr 或 Ghostex 裡開一個 agent、送 prompt、等它結束、關掉。`review-cross-model` 用它，所以 skill 本文不寫任何多工器指令 | `agent-mux --help`；一般不手動呼叫 |
| `mermaid-ascii` | 全平台（Windows 走 Git Bash） | 把 Mermaid 轉成框線字元的純文字圖，給畫不出 Mermaid 的地方用（Slack、Mermaid 外掛壞掉的 Confluence） | `mermaid-ascii [options] <file>` 或從 stdin 讀；Confluence 要加 `--ascii` |
| `localfiles` | 全平台 | 把 gitignored 的 `.env*` 備份到每個 repo 的全域 store，切 branch 或 worktree 後還原。只補缺的檔，不覆蓋 | `localfiles restore \| backup [--branch] \| where`；`post-checkout` hook 自動跑 `restore`。store 結構見 `~/.agent/reference/local-files/` |
| `claude-memory-seed` | 全平台 | 把 Claude Code 的 `autoMemoryDirectory` 統一指到 `~/.agent/memory/<id>`，讓其他工具讀得到 | `claude-memory-seed apply \| where`；`post-checkout` hook 與 `SessionStart` hook 自動跑 `apply`。見 [Handoff 與 Memory](claude-handoff-memory.md) |

## 依賴

| 依賴 | 用途 | 備註 |
|------|------|------|
| [Scoop](https://scoop.sh/) | `scoop-interactive-update.ps1` | 僅 Windows |
| [SDKMAN!](https://sdkman.io/) | `sdkupdate` | 僅 Unix；SDKMAN 不支援 Windows 原生 |
| [uv](https://docs.astral.sh/uv/) | `media-fetch`、`media-transcribe` | 透過 `uvx` 取用 yt-dlp 與 whisper，不裝進系統 |
| ffmpeg | `media-fetch` | 合併影音軌、`--no-video` 時轉出 mp3 |
| Node + npm | `mermaid-ascii` | 第一次執行時把 `beautiful-mermaid` 裝到 `~/.local/share/beautiful-mermaid/<版本>/` |
| python3（只用標準庫）| `youtube-api`、`spotify-api` | 不用 `uv`，也不裝 Google 的 client library |
| jq | `agent-mux` | 解析 herdr 與 Ghostex 回的 JSON |
| JS runtime（deno / node / bun）| `media-fetch` | YouTube 的 token 檢查需要；缺了字幕端點會回 429 |

## 設計備忘

各腳本的設計決定、踩過的坑與量測，一支（或一組）一份：

| 腳本 | 備忘 |
|------|------|
| `sdkupdate` | [sdkupdate](user-scripts/sdkupdate.md) |
| `media-fetch`、`media-transcribe`、`media-transcript-review` | [media](user-scripts/media.md) |
| `mermaid-ascii` | [mermaid-ascii](user-scripts/mermaid-ascii.md) |
| `youtube-api` | [youtube-api](user-scripts/youtube-api.md) |
| `spotify-api` | [spotify-api](user-scripts/spotify-api.md) |
| `agent-mux` | [agent-mux](user-scripts/agent-mux.md) |

備忘只記程式碼說不清楚的事：為什麼這樣選、實測結果、外部服務的限制。程式碼本身能讀出來的行為，以腳本與它的註解為準。
