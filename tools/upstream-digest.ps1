param(
    [string]$Remote = "origin",
    [string]$Branch = "main",
    [switch]$NoFetch
)

$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent $PSScriptRoot
Push-Location $Root

try {
    $currentBranch = (git rev-parse --abbrev-ref HEAD).Trim()
    $targetRef = "$Remote/$Branch"

    if (-not $NoFetch) {
        Write-Host "[上游雷达] 正在拉取 $Remote ($Branch)..." -ForegroundColor Cyan
        git fetch $Remote $Branch --tags --quiet
        if ($LASTEXITCODE -ne 0) {
            throw "git fetch $Remote $Branch 失败 (exit=$LASTEXITCODE)"
        }
    }

    $counts = (git rev-list --left-right --count "HEAD...$targetRef").Trim() -split '\s+'
    $aheadCount = [int]$counts[0]
    $behindCount = [int]$counts[1]

    Write-Host ""
    Write-Host "================ DOUZHANZHE-Control 上游雷达 ================" -ForegroundColor Cyan
    Write-Host "当前分支 : $currentBranch (领先上游 $aheadCount 个提交)"
    Write-Host "上游目标 : $targetRef (待合入 $behindCount 个提交)"
    Write-Host "=============================================================" -ForegroundColor Cyan

    if ($behindCount -eq 0) {
        Write-Host ""
        Write-Host "[结果] 当前分支已完全包含 $targetRef 的全部更新，无需同步。" -ForegroundColor Green
        exit 0
    }

    $rawCommits = git log --no-merges --format="%H`t%h`t%ad`t%s" --date=short "HEAD..$targetRef"
    $meaningful = New-Object System.Collections.Generic.List[object]
    $noiseCount = 0

    foreach ($line in $rawCommits) {
        if ([string]::IsNullOrWhiteSpace($line)) { continue }
        $parts = $line -split "`t", 4
        if ($parts.Count -lt 4) { continue }
        $sha = $parts[0]
        $short = $parts[1]
        $date = $parts[2]
        $subj = $parts[3]

        if ($subj -match '^(api|frontend|chore): 更新 .*\(20\d{2}-\d{2}-\d{2} \d{2}:\d{2}\)$' -or
            $subj -match '^(api|frontend|chore): 更新 (20\d{2}|API|HAL|Shell|scripts|Changelog|CHANGELOG|package)') {
            $noiseCount++
            continue
        }

        $meaningful.Add([PSCustomObject]@{
            Sha = $sha
            Short = $short
            Date = $date
            Subject = $subj
        })
    }

    $upstreamTags = git tag --merged $targetRef --no-merged HEAD --sort=-creatordate | Select-Object -First 8
    if ($upstreamTags) {
        Write-Host ""
        Write-Host "--- 1. 上游新增标签 / Release ---" -ForegroundColor Yellow
        foreach ($t in $upstreamTags) {
            Write-Host "  * $t"
        }
    }

    Write-Host ""
    Write-Host "--- 2. 上游真实变更清单（已过滤 $noiseCount 条自动同步噪音）---" -ForegroundColor Yellow
    if ($meaningful.Count -eq 0) {
        Write-Host "  (全部均为构建同步类自动提交，无实质语义提交)" -ForegroundColor DarkGray
    } else {
        foreach ($c in $meaningful) {
            $tagColor = if ($c.Subject -match '^feat') { "Green" }
                        elseif ($c.Subject -match '^fix') { "Cyan" }
                        elseif ($c.Subject -match '^(test|refactor|perf)') { "White" }
                        else { "Gray" }
            Write-Host ("  [{0}] {1} | {2}" -f $c.Short, $c.Date, $c.Subject) -ForegroundColor $tagColor
        }
    }

    $mergeBase = (git merge-base HEAD $targetRef).Trim()
    $localFiles = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
    if ($mergeBase) {
        foreach ($f in (git diff --name-only "$mergeBase..HEAD")) {
            if ($f) { [void]$localFiles.Add($f) }
        }
    }

    $upstreamFiles = git diff --name-only "HEAD..$targetRef"
    $overlapFiles = New-Object System.Collections.Generic.List[string]
    $cleanFiles = New-Object System.Collections.Generic.List[string]

    foreach ($uf in $upstreamFiles) {
        if (-not $uf) { continue }
        if ($localFiles.Contains($uf)) { $overlapFiles.Add($uf) }
        else { $cleanFiles.Add($uf) }
    }

    Write-Host ""
    Write-Host "--- 3. 冲突雷达（共涉及 $($upstreamFiles.Count) 个文件）---" -ForegroundColor Yellow
    Write-Host ("  - 独立文件（无本地改动，低风险直合）: {0} 个" -f $cleanFiles.Count) -ForegroundColor Green
    if ($cleanFiles.Count -gt 0) {
        $cleanFiles | Select-Object -First 15 | ForEach-Object { Write-Host "      + $_" -ForegroundColor DarkGreen }
        if ($cleanFiles.Count -gt 15) {
            Write-Host ("      ... 其余 {0} 个" -f ($cleanFiles.Count - 15)) -ForegroundColor DarkGreen
        }
    }

    Write-Host ("  - 与我方本地分支重叠（合并时需复核保留我方改动）: {0} 个" -f $overlapFiles.Count) -ForegroundColor Red
    foreach ($of in $overlapFiles) {
        Write-Host "      ! $of" -ForegroundColor DarkYellow
    }

    Write-Host ""
    Write-Host "--- 4. 建议下一步命令 ---" -ForegroundColor Cyan
    Write-Host "  整库合并 : git merge --no-commit --no-ff $targetRef"
    Write-Host "  单条移植 : git cherry-pick <短SHA>"
    Write-Host ""
}
finally {
    Pop-Location
}
