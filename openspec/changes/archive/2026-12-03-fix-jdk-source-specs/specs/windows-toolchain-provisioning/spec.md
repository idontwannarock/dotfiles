## RENAMED Requirements

- FROM: `### Requirement: JDK 與 Maven 由 external archive 提供`
- TO: `### Requirement: JDK 由 opt-archives 腳本提供，Maven 由 external archive 提供`

## MODIFIED Requirements

### Requirement: JDK 由 opt-archives 腳本提供，Maven 由 external archive 提供

系統 SHALL 以 `run_install-00-opt-archives.ps1.tmpl` 安裝 temurin 8/11/17/21/25 至 `~/.local/opt/jdk-N`:安裝來源 URL 記在各目錄的 sentinel,sentinel 與 pin 一致時跳過,不一致時刪除整個目錄後重裝。Apache Maven SHALL 由 `.chezmoiexternal.toml` archive 安裝至 `~/.local/opt/maven`。系統 MUST NOT 再經由 Scoop 安裝這些 JDK 與 maven，且 `graalvm21-jdk21` 與 `graalvm-oracle-jdk` SHALL 一律移除、不再提供（CE 21 已凍結，user 確認不需 graalvm）。

#### Scenario: 五個 temurin JDK 並存於 ~/.local/opt
- **WHEN** chezmoi apply 完成
- **THEN** `~/.local/opt/jdk-{8,11,17,21,25}` 各自含可執行的 `bin/java.exe`（真實檔），且 `~/.local/opt/graalvm21` 不存在

#### Scenario: maven 由 external 提供
- **WHEN** chezmoi apply 完成
- **THEN** `~/.local/opt/maven/bin` 在 PATH，`mvn -version` 正常且其 Java runtime 指向 JAVA_HOME

#### Scenario: 不再有 scoop JDK/maven
- **WHEN** migration 完成後檢查
- **THEN** `scoop list` 不含 `maven3`、`temurin{8,11,17,21,25}-jdk`、`graalvm21-jdk21`、`graalvm-oracle-jdk`

#### Scenario: pin 未變時不重新下載
- **WHEN** 某個 JDK 目錄的 sentinel 所記 URL 與目前 pin 相同
- **THEN** 該 JDK 不下載、不解壓

#### Scenario: pin 變動時整個目錄重裝
- **WHEN** 某個 JDK 的 pin 與 sentinel 所記 URL 不同
- **THEN** 腳本以 `Remove-Item -Force` 刪除該目錄後重裝,不因 archive 內的唯讀檔而出現 `Access is denied`
