<#
.SYNOPSIS
  Everything local that follows a CV edit, in one command.

.DESCRIPTION
  1. Builds site/resume.pdf (tools/build-resume.ps1, headless Edge).
  2. Checks the page count (pypdf through uv) against -MaxPages.
  3. Renders a PNG preview of every page (pypdfium2 through uv).
  4. Copies the PDF as Mark-Lester-Buenaobra-Resume.pdf, the name SEEK and OnlineJobs.ph uploads use.
  5. Compares site/resume.html with -Since and writes changes.md: what changed, which job sites
     and JOB-PROFILES.md sections it touches.
  Everything lands in job-search/cv-release/ (git-ignored). Nothing is committed, deployed or posted
  unless you pass -Deploy, which runs tools/deploy.ps1 at the end.

.PARAMETER Since
  Git ref to compare against. Default: HEAD when resume.html has uncommitted edits, otherwise the
  commit before the last one that touched resume.html.

.EXAMPLE
  pwsh tools/release-cv.ps1
.EXAMPLE
  pwsh tools/release-cv.ps1 -Since fc3c39b -NoPreview
#>
param(
  [string]$Since,
  [int]$MaxPages = 2,
  [switch]$NoPreview,
  [switch]$Deploy
)
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$html = Join-Path $root 'site\resume.html'
$pdf = Join-Path $root 'site\resume.pdf'
$out = Join-Path $root 'job-search\cv-release'
$pdfTool = Join-Path $PSScriptRoot 'pdf-tool.py'
$problems = @()

function Step($text) { Write-Host "`n== $text" -ForegroundColor Cyan }

# Fresh output folder (only files this script makes).
New-Item -ItemType Directory -Force $out | Out-Null
Get-ChildItem $out -File | Where-Object { $_.Name -match '^(page-\d+\.png|changes\.md|Mark-Lester-Buenaobra-Resume\.pdf)$' } | Remove-Item

Step 'Build the PDF'
& (Join-Path $PSScriptRoot 'build-resume.ps1')

Step 'Page count'
$uv = (Get-Command uv -ErrorAction SilentlyContinue).Source
if (-not $uv) { $uv = Join-Path $HOME '.local\bin\uv.exe' }
$pages = & $uv run --quiet --offline --no-project --with pypdf python -I $pdfTool pages $pdf 2>&1
if ($LASTEXITCODE -ne 0 -or "$pages" -notmatch '^\d+$') {
  $problems += "Page count failed: $pages"
  Write-Warning $problems[-1]
} elseif ([int]$pages -gt $MaxPages) {
  $problems += "The PDF has $pages pages; the limit is $MaxPages."
  Write-Warning $problems[-1]
} else { Write-Host "$pages page(s), limit ${MaxPages}: OK" }

if (-not $NoPreview) {
  Step 'Page previews'
  $r = & $uv run --quiet --offline --no-project --with pypdfium2 python -I $pdfTool render $pdf $out 2>&1
  if ($LASTEXITCODE -ne 0) {
    $problems += 'Previews skipped: pypdfium2 is not in the uv cache yet (one-time ~3 MB download from PyPI: uv run --no-project --with pypdfium2 python -c "import pypdfium2").'
    Write-Warning $problems[-1]
  } else { $r | ForEach-Object { Write-Host $_ } }
}

Step 'Upload copy'
$upload = Join-Path $out 'Mark-Lester-Buenaobra-Resume.pdf'
Copy-Item $pdf $upload
Write-Host $upload

Step 'What changed'
Push-Location $root
try {
  if (-not $Since) {
    if (git status --porcelain -- site/resume.html) { $Since = 'HEAD' }
    else { $Since = (git log -1 --format=%h -- site/resume.html) + '^' }
  }
  $sinceLabel = (git log -1 --format='%h %s' $Since 2>$null)
  $oldHtml = (git show "${Since}:site/resume.html") -join "`n"
} finally { Pop-Location }

# Turn the resume into "Section | Entry | text" lines. One element per line in resume.html.
function Get-CvLines([string]$source) {
  $section = 'Header'; $entry = ''
  foreach ($line in $source -split "`r?`n") {
    if ($line -match '<h2[^>]*>(.*?)</h2>') { $section = $Matches[1]; $entry = ''; continue }
    if ($line -match '<h3>(.*?)</h3>') { $entry = $Matches[1] }
    $hrefs = [regex]::Matches($line, 'href="([^"]+)"') | ForEach-Object { $_.Groups[1].Value }
    $text = $line -replace '<[^>]+>', ' ' -replace '\s+', ' '
    $text = ([System.Net.WebUtility]::HtmlDecode($text) -replace ' ([.,;:)])', '$1').Trim()
    if (-not $text -or ($section -eq 'Header' -and $line -match '<(title|meta|link)')) { continue }
    if ($hrefs) { $text += '  [' + ($hrefs -join ', ') + ']' }
    [pscustomobject]@{ Section = $section; Entry = $entry; Text = $text }
  }
}
$old = Get-CvLines $oldHtml
$new = Get-CvLines ((Get-Content $html -Raw))
# Which job sites and JOB-PROFILES.md sections each CV section feeds.
$sites = [ordered]@{
  'Header'         = @('Upwork title (max 70 chars)', 'LinkedIn headline + location', 'Indeed', 'SEEK', 'OnlineJobs.ph', 'GitHub README'), @('Title', 'Location')
  'Summary'        = @('Upwork overview (no links)', 'LinkedIn About', 'Indeed summary', 'SEEK personal summary', 'OnlineJobs.ph profile description', 'GitHub README'), @('Overview')
  'Experience'     = @('Upwork employment (riders: Other experiences)', 'LinkedIn experience (client on first line)', 'Indeed', 'SEEK (telecom stays 3 entries)', 'OnlineJobs.ph'), @('Employment history', 'Other experiences')
  'Projects'       = @('Upwork portfolio + overview "(see portfolio)"', 'LinkedIn Projects', 'Indeed Additional Info', 'OnlineJobs.ph PROJECTS block', 'GitHub README'), @('Portfolio (Upwork)', 'Project entry')
  'Skills'         = @('Upwork skills (20)', 'LinkedIn skills', 'Indeed skills', 'SEEK skills', 'OnlineJobs.ph skills (check experience dropdown)'), @('Skills')
  'Certifications' = @('Upwork', 'LinkedIn', 'Indeed ("Verify: <url>")', 'SEEK ("Verify: <url>")', 'OnlineJobs.ph (line in description)', 'GitHub README'), @('Certifications')
  'Education'      = @('Upwork', 'LinkedIn', 'Indeed', 'SEEK', 'OnlineJobs.ph'), @('Education')
  'Languages'      = @('Upwork ("Tagalog")', 'LinkedIn', 'Indeed', 'SEEK', 'OnlineJobs.ph'), @('Languages')
}

# Old CVs used other headings (e.g. "Project: homelab managed as code"); fold them into the current ones.
foreach ($l in $old) { if (-not $sites.Contains($l.Section)) { $k = $sites.Keys | Where-Object { $l.Section -match "^$($_.TrimEnd('s'))" } | Select-Object -First 1; if ($k) { $l.Section = $k } } }
$diff = Compare-Object $old $new -Property Section, Entry, Text


$md = @("# CV release $(Get-Date -Format 'yyyy-MM-dd HH:mm')", '',
  "Compared with: ``$Since`` ($sinceLabel)", "PDF: $pages page(s), limit $MaxPages. Upload copy: ``$upload``", '')
if ($problems) { $md += '## Problems'; $md += $problems | ForEach-Object { "- $_" }; $md += '' }

if (-not $diff) {
  $md += 'No text or link changes in resume.html. Still re-upload the PDF if its layout changed.'
} else {
  $touched = $diff.Section | Select-Object -Unique
  $md += '## Changes'
  foreach ($g in $diff | Group-Object Section, Entry) {
    $first = $g.Group[0]
    $md += ''; $md += "### $($first.Section)" + $(if ($first.Entry) { " / $($first.Entry)" })
    foreach ($d in ($g.Group | Sort-Object -Stable SideIndicator)) { $md += $(if ($d.SideIndicator -eq '=>') { "+ $($d.Text)" } else { "- $($d.Text)" }) }
  }
  $md += ''; $md += '## Update these'
  foreach ($s in $touched) {
    $m = $sites[$s]
    if (-not $m) { $md += "- **$s**: not mapped; check JOB-PROFILES.md by hand"; continue }
    $md += "- **$s** -> JOB-PROFILES.md: $($m[1] -join ', ')"
    $md += $m[0] | ForEach-Object { "  - [ ] $_" }
  }
}
$md += ''; $md += '## Every release'
$md += '- [ ] JOB-PROFILES.md updated to the new wording'
$md += '- [ ] Deploy: pwsh tools/deploy.ps1 (after Lester''s OK)'
$md += '- [ ] SEEK: upload Mark-Lester-Buenaobra-Resume.pdf, make it default, delete the old copy'
$md += '- [ ] OnlineJobs.ph: UPDATE RESUME with the same file (Edge; the built-in pane cannot upload)'
$md += '- [ ] LinkedIn: "Notify network" OFF on every save'
$changes = Join-Path $out 'changes.md'
$md | Set-Content -Encoding utf8 $changes
$md | Select-Object -Skip 2 | ForEach-Object { Write-Host $_ }
Write-Host "`nWrote $changes"

if ($Deploy) {
  Step 'Deploy'
  & (Join-Path $PSScriptRoot 'deploy.ps1')
}
if ($problems) { exit 1 }
