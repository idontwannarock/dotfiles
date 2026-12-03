## Decisions

- 不改行為：被併入的每條規則都在新要求中保留，只是從 41 條改為 20 條。
- 下載網址、asset 名稱與版本不再寫進 spec：以 `.chezmoiexternal.toml` 為準。spec 只留該檔看不出原因的約束（為什麼用 `int128` 而非 `Azure`、為什麼 ffmpeg 不用 `latest`）。
- 不動 `Scoop 清理腳本`、7z、字型、vim 套件等要求：它們各自描述一支腳本的獨有行為。
