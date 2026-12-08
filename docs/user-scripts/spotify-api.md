# `spotify-api` 設計備忘

需求是整理使用者自己的 Spotify 歌單。結構照抄 `youtube-api`：
只用 Python 標準庫，留一個 `call` 子指令，憑證不進任何 repo。下面只寫不一樣的地方。

## 前提：帳號要有 Premium

2026-02 起，Development Mode 的 app 要求 app 擁有者有 Premium。Premium 停掉，app
就停；重新訂閱後恢復。見 Spotify 的
[February 2026 migration guide](https://developer.spotify.com/documentation/web-api/tutorials/february-2026-migration-guide)。

同一份指南的其他限制：

- 歌單內容只讀得到自己建的、或一起編輯的歌單。別人的歌單只回 metadata。
- 端點改名：`/playlists/{id}/tracks` 改成 `/playlists/{id}/items`；回應裡的 `tracks`
  改成 `items`，`track` 改成 `item`。網路上的舊範例大多還是舊名。

## 檔案與設定

憑證放 `${XDG_CONFIG_HOME:-~/.config}/spotify-api/`，不進任何 repo：

| 檔案 | 內容 |
|------|------|
| `client_id` | developer.spotify.com 上 app 的 Client ID，一行 |
| `token.json` | `spotify-api auth` 寫的 refresh token，權限 600 |

用 PKCE 登入，所以不需要 client secret。換新機器時，把 `client_id` 複製過去，再跑一次
`spotify-api auth`。

app 的設定：Redirect URI 填 `http://127.0.0.1:8765/callback`，API 勾 Web API。

## 兩個坑

- **Redirect URI 不能用 `localhost`。** Spotify 只接受 `127.0.0.1` 或 `[::1]`。
  port 寫死成 8765，因為登記的網址要完全一樣。8765 被占用時 `auth` 會失敗。
- **refresh token 可能會換新。** 換新時，腳本會把新的寫回 `token.json`。
