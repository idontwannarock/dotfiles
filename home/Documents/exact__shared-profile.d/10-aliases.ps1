Set-Alias scoopupdate "$HOME\.local\bin\scoop-interactive-update.ps1"

# Worklog workflow trigger — 觸發遠端 create-daily.yml GitHub Actions workflow
# 與等待 run 完成。不讀 WORKLOGS_PATH、不依賴 CWD、不做本地 git 操作。
# repo hardcoded: idontwannarock/worklogs（與 CLAUDE.md 的 skills 設定一致）
#
# 錯誤回報走 [Console]::Error.WriteLine + 顯式 $global:LASTEXITCODE，避免
# Write-Error 在 caller 設 $ErrorActionPreference='Stop' 時變成 terminating
# error，與 POSIX 版的 printf >&2 + return 1 行為對齊。
function createnewlog {
    [CmdletBinding()]
    param()

    $repo = 'idontwannarock/worklogs'
    $workflow = 'create-daily.yml'

    # Capture the previously most-recent run ID before triggering, so the
    # poll can distinguish the new run from existing history (race window:
    # gh workflow run returns before GitHub indexes the new run record).
    $prevRunId = gh -R $repo run list --workflow=$workflow --limit=1 --json databaseId --jq '.[0].databaseId'
    if ($LASTEXITCODE -ne 0) {
        [Console]::Error.WriteLine("error: 查詢既有 run 列表失敗 (gh run list exit=$LASTEXITCODE)")
        $global:LASTEXITCODE = 1
        return
    }

    Write-Host '==> 觸發 Create Daily Worklog workflow...' -ForegroundColor Cyan
    gh -R $repo workflow run $workflow
    if ($LASTEXITCODE -ne 0) {
        [Console]::Error.WriteLine("error: 觸發 workflow 失敗 (gh workflow run exit=$LASTEXITCODE)")
        $global:LASTEXITCODE = 1
        return
    }

    # Poll until a NEW run ID appears（最多 10 秒，每秒一次）。
    # 比較 $candidate -ne $prevRunId 避免撞到舊 run（重要：若只檢查
    # 「非空」，prev_id 存在時第一次 poll 會立刻撈到舊 run，把它的歷史
    # 結果當成新 run 的結果回報，造成假成功/假失敗）。
    $runId = $null
    for ($i = 0; $i -lt 10; $i++) {
        Start-Sleep -Seconds 1
        $candidate = gh -R $repo run list --workflow=$workflow --limit=1 --json databaseId --jq '.[0].databaseId'
        if ($LASTEXITCODE -ne 0) {
            [Console]::Error.WriteLine("error: 查詢 run ID 失敗 (gh run list exit=$LASTEXITCODE)")
            $global:LASTEXITCODE = 1
            return
        }
        if ($candidate -and $candidate -ne $prevRunId) {
            $runId = $candidate
            break
        }
    }

    if (-not $runId) {
        [Console]::Error.WriteLine('error: 找不到 workflow run（輪詢 10 秒仍未出現新 run），請到 GitHub Actions 頁面確認')
        $global:LASTEXITCODE = 1
        return
    }

    # gh run watch 非零有兩種原因：run 失敗，或 GitHub API 暫時出錯（例如
    # HTTP 502）。非零時用 gh run view 查 run 實際狀態：completed/success 視為
    # 成功；completed/其他是真失敗；其餘（未完成、view 也失敗）等 5 秒重試，最多
    # 120 次（約 10 分鐘）。
    $runUrl = "https://github.com/$repo/actions/runs/$runId"
    $watchStatus = 0
    $attempt = 0
    Write-Host "==> 等待 workflow run #$runId 完成..." -ForegroundColor Cyan
    while ($attempt -lt 120) {
        $attempt++
        gh -R $repo run watch $runId --exit-status
        $watchStatus = $LASTEXITCODE
        if ($watchStatus -eq 0) { break }

        $runState = gh -R $repo run view $runId --json status,conclusion --jq '.status + "/" + .conclusion'
        if ($LASTEXITCODE -eq 0) {
            if ($runState -eq 'completed/success') {
                $watchStatus = 0
                break
            }
            if ($runState -like 'completed/*') {
                [Console]::Error.WriteLine("error: workflow run #$runId 失敗或被取消 (exit=$watchStatus) $runUrl")
                $global:LASTEXITCODE = $watchStatus
                return
            }
        }
        Start-Sleep -Seconds 5
    }

    if ($watchStatus -ne 0) {
        [Console]::Error.WriteLine("error: 無法確認 workflow run #$runId 是否完成（重試 $attempt 次仍失敗），請到 $runUrl 確認")
        $global:LASTEXITCODE = $watchStatus
        return
    }

    Write-Host '==> Workflow 完成。' -ForegroundColor Green
}

# gitk: point back at the .exe.
# Machine PATH puts C:\Program Files\Git\ucrt64\bin ahead of ...\Git\cmd, so that
# git resolves to the real binary instead of the 46 KB launcher (see
# docs/git-windows-path.md). ucrt64\bin also holds `gitk` -- an extensionless
# /bin/sh script -- which PowerShell picks before cmd\gitk.exe and then refuses to
# run: "cannot run a document in the middle of a pipeline". cmd.exe is unaffected,
# because PATHEXT makes it skip a file with no extension.
# gitk is the only one of the 21 extensionless files in ucrt64\bin that collides.
# (Git for Windows before 2.56.0 used mingw64\bin; same collision.)
if (Test-Path 'C:\Program Files\Git\cmd\gitk.exe') {
    Set-Alias gitk 'C:\Program Files\Git\cmd\gitk.exe'
}

# ls / ll: GNU ls from uutils coreutils when it is installed, same as Linux.
# PS7 already rewrites a typed `ls` to coreutils (the injected block at the end of
# the PS7 profile); these functions give PS5 the same behaviour. The .cmd shim, not
# the .exe, keeps PS7 on legacy argument passing, so a quoted "*" stays literal.
# Without coreutils, ls stays the built-in Get-ChildItem alias.
if (Test-Path 'C:\Program Files\coreutils\cmd\ls.cmd') {
    Remove-Item Alias:ls -Force -ErrorAction SilentlyContinue
    function ls { & 'C:\Program Files\coreutils\cmd\ls.cmd' --color=auto @args }
    function ll { & 'C:\Program Files\coreutils\cmd\ls.cmd' --color=auto -alF @args }
} else {
    function ll { Get-ChildItem -Force @args }
}
