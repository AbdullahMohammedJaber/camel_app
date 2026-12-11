param([string]$Html, [string]$Out, [int]$W, [int]$H)
$chrome = "C:\Program Files\Google\Chrome\Application\chrome.exe"
$profile = Join-Path $env:TEMP "claude-render-profile"
$url = "file:///" + ($Html -replace '\\','/')
& $chrome --headless=new --disable-gpu --hide-scrollbars --force-device-scale-factor=1 `
  --user-data-dir="$profile" --allow-file-access-from-files --virtual-time-budget=3000 `
  --window-size="$W,$H" --screenshot="$Out" $url 2>$null | Out-Null
if (Test-Path $Out) { "ok $Out" } else { "FAILED $Out" }
