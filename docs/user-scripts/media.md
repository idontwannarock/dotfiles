# `media-fetch` / `media-transcribe` 設計備忘

兩支腳本共用一個資料夾。一支影片一個資料夾，路徑是 `<base>/<site>/<上傳日期>-<video id>/`。
`<site>` 是 yt-dlp metadata 的 `extractor_key` 小寫；沒有就用 `extractor`，再沒有就是 `unknown`。
base 依序取 `--base-dir`、`$MEDIA_BASE`、`~/archive/video`。

- `media-fetch <url>` 負責所有網路動作。它存影片、縮圖、手寫字幕與 metadata，然後結束。
  只想保留影片時，跑這一支就好。
- `media-transcribe <資料夾>` 只讀資料夾裡的檔案，不連網。所以可以晚點再跑，也可以換
  模型重跑，都不會重新下載。

`media-transcribe` **不做摘要**。它只量逐字稿長度，在 manifest 印出建議的模型級別，
然後結束。摘要交給呼叫者，因為模型選擇是呼叫者的成本決定，不是這支腳本的事。

## 產物

| 檔案 | 誰寫的 | 內容 |
|------|--------|------|
| `video.mp4` | fetch | 影片檔，最高畫質。`--no-video` 可略過 |
| `audio.mp3` | fetch | 只有 `--no-video` 時才有。有影片檔時，whisper 直接從 `video.mp4` 解出音軌 |
| `subs.<語言>.srt` 或 `.vtt` | fetch | 上傳者手寫的字幕，只在有的時候存 |
| `thumbnail.<原生格式>` | fetch | 縮圖 |
| `metadata.json` | fetch | yt-dlp 回報的原始 metadata，一個欄位都不刪 |
| `metadata.md` | fetch | 同上的可讀版：frontmatter 放常用欄位，body 放章節與影片說明 |
| `transcript.txt` | transcribe | 純文字逐字稿，摘要就讀這份 |
| `transcript.srt` 等 | transcribe | 帶時間戳的版本 |

`transcript_source` 是 `subtitles:<語言>` 或 `whisper:<模型>`。2026-10-12 以前的
資料夾寫的是 `youtube-subtitles:<語言>`，意思相同。

## 五個刻意的決定

- **不使用自動字幕。** YouTube 的自動字幕是滾動視窗格式：同一句話會在連續兩三個 cue
  裡重複出現，內部還夾著逐字時間標記。攤平成散文要真的做去重，而且結果仍然比
  whisper 從音檔轉出來的差。所以只用上傳者手寫的字幕；判斷來源是 `metadata.json`
  已經分開的 `subtitles`（手寫）與 `automatic_captions`（自動）兩個欄位，不多打一次網路。
- **metadata 照抓照留。** 不篩欄位。現在挑掉的欄位，就是以後想問卻問不到的答案。
  代價是檔案可能到十幾 MB，因為 `--print-json` 會帶上所有格式與字幕軌清單。
- **縮圖不轉檔。** 不加 `--convert-thumbnails`：轉檔是重新編碼，存下來的就不再是
  網站實際給的那個檔。原生格式通常是 `.webp`。
- **跑 whisper 時帶 `--hotwords`，內容是影片標題加說明欄第一段（上限 600 字）。**
  whisper 的錯字大多是專有名詞：沒看過 `Grok Bot`、`poteto`。標題和說明欄剛好寫著這些名字。
  2026-11-19 在一支 17 分鐘的英文演講（`small.en`）上比過：不帶提示時 `Poteto`、`pstack`、
  `Lean`、`pull requests` 都錯；`--hotwords` 全部修正；`--initial_prompt` 只修正了其中一部分。
  沒修好的是不屬於提示內容的字：`Bret Taylor`（聽成 Brett）、`jank`（聽成 jang）、
  `prose`（聽成 pros）。只量過這一支，不要當成通則。
- **字幕的貢獻者掛名要濾掉。** TED 這類社群翻譯會把 `Translator:` / `Reviewer:`
  放在第一個 cue 裡。那不是講出來的話，留著會污染摘要。

## 三個踩過的坑

- **`yt-dlp` 要夠新。** Ubuntu 套件庫的版本停在 2022，對現在的 YouTube 直接失敗。改用 `uvx` 取最新版。JS runtime 的需求見 `media-fetch` 的註解。
- **`--convert-subs srt` 不保證產出 `.srt`。** 只找 `.srt` 的話，字幕明明抓到了也會
  被判定失敗而白跑一次 whisper。收檔要同時接受 `.srt` 與 `.vtt`。
- **沒有人聲的短片，whisper 會編出一句話。** 只有配樂的 Facebook reel 轉出來是
  `Thanks for watching!`。這是 whisper 的已知幻覺，不是腳本壞了。逐字稿只有一兩句時，
  先懷疑影片根本沒人說話。

## `media-transcript-review`：校正流程與量測

流程在 `media-transcribe` skill 的第 2 步（修的是逐字稿，不是摘要，所以不管誰呼叫轉逐字稿，都會得到修過的版本）：小模型列可疑詞 → `prep` 整理證據 → 中模型
（Sonnet 級）對照前後文和影片截圖判斷 → `apply` 改檔。全程不問人。腳本本身不呼叫模型，
只做確定性的部分：對時間、截圖、改五種格式的檔、備份、寫報告。

- **只套用 `high`。** 2026-11-19 在一支 17 分鐘的英文演講上，拿已校正的逐字稿再跑一次，
  驗證員把 `inverse pyramid`、`innocent` 這類「憑感覺」的改動標成 `medium`。這些改了就是
  改掉講者的話，所以 `medium` 和 `low` 只列進 `transcript-review.md`，不改檔。
- **截圖和前後文一次給。** 分成兩次呼叫並沒有更省：只給前後文時，8 個案例對 7 個，
  `silers`（`compilers`）只能猜；加上截圖後 8/8。
- **不用重聽音檔。** 用 `medium` 模型重轉可疑處前後 3 秒，沒有比原本的 `small.en` 加前後文
  好，有一處（`employee requests`）反而變成 `ploy crests`。`large-v3` 沒測，這台沒快取。
- **瓶頸是第一步的清單，不是驗證。** 同一份原始逐字稿跑一次：清單抓到大部分錯字，
  但漏了 `Brett Taylor`、`tech dep`、`flop`，第一行的 `Potato` 也沒列。清單沒列的字，
  後面沒有人檢查。清單是小模型寫的，每次結果不同（同一支影片另一次就有列到 `flop`）。
- **`line` 要容許偏差。** 小模型數行數會差一行（`tech dep` 報 57，實際在 58）。腳本在
  前後 2 行內找原文，找不到才記為「未套用」。
- **同一個錯字出現多處。** 模型一行一行列，會漏重複的。`apply` 改完後會在全文搜一次
  剛改掉的錯誤寫法，剩下的列進 doubts，不自動全文取代，因為同一個字別處可能是對的。
- **已知的小缺口。** 只改了 `lean` 沒改前面的 `a`，結果是 `a Lean`；Skill 已要求驗證員
  可以把片語擴到相鄰的字。`informal`→`formal` 會少一個 `and`，意思仍通。

只測了一支影片，不要當成通則。
