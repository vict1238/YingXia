#Requires -Version 7.3
param([switch]$Online)

$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot
$index = Get-Content -LiteralPath (Join-Path $root 'docs/release-assets.json') -Raw | ConvertFrom-Json
$repo = 'vict1238/YingXia'
$tags = @{}
$downloads = @{}
$total = 0L
foreach ($release in $index.releases) {
  $tag = $release.tag
  if ($tags.ContainsKey($tag)) { throw "Duplicate release $tag" }
  if ($release.url -cne "https://github.com/$repo/releases/tag/$tag" -or
      !(Test-Path -LiteralPath (Join-Path $root $release.notes) -PathType Leaf)) {
    throw "Check the URL and release notes for $tag"
  }
  $tags[$tag] = $release
  foreach ($asset in $release.assets) {
    $key = "$tag/$($asset.name)"
    if ($downloads.ContainsKey($key) -or !$asset.name -or $asset.size_bytes -le 0 -or
        $asset.sha256 -cnotmatch '^[a-f0-9]{64}$') { throw "Duplicate or invalid asset $key" }
    $downloads[$key] = $asset
    $total += $asset.size_bytes
  }
}
if ($index.repository -cne $repo -or !$tags.ContainsKey($index.latest) -or $tags[$index.latest].prerelease -or
    $tags.Count -ne $index.release_count -or $downloads.Count -ne $index.asset_count -or $total -ne $index.asset_bytes) {
  throw "Check the latest stable tag and totals ($($tags.Count) releases, $($downloads.Count) files, $total bytes)"
}
$readme = Get-Content -LiteralPath (Join-Path $root 'README.md') -Raw
foreach ($link in [regex]::Matches($readme, "https://github\.com/$repo/releases/download/([^\s)]+)")) {
  if (!$downloads.ContainsKey($link.Groups[1].Value)) { throw "Unknown download $($link.Value)" }
}

if ($Online) {
  $api = "https://api.github.com/repos/$repo/releases"
  $latest = Invoke-RestMethod -Uri "$api/latest" -TimeoutSec 30
  if ($latest.tag_name -cne $index.latest) { throw "Latest GitHub release is $($latest.tag_name)" }
  $page = 1
  do {
    $batch = Invoke-RestMethod -Uri "$($api)?per_page=100&page=$page" -TimeoutSec 30
    foreach ($remote in $batch) {
      if ($remote.draft) { continue }
      $tag = $remote.tag_name
      $local = $tags[$tag]
      if (!$local -or $local.title -cne $remote.name -or [bool]$local.prerelease -ne $remote.prerelease) {
        throw "Missing or outdated release $tag"
      }
      $tags.Remove($tag)
      foreach ($asset in $remote.assets) {
        $key = "$tag/$($asset.name)"
        $file = $downloads[$key]
        if (!$file -or $file.name -cne $asset.name -or $file.size_bytes -ne $asset.size -or
            "sha256:$($file.sha256)" -cne $asset.digest) { throw "Missing or mismatched GitHub asset $key" }
        $downloads.Remove($key)
      }
    }
    $page++
  } while ($batch.Count -eq 100)
  if ($tags.Count -or $downloads.Count) { throw "Absent on GitHub: $(($tags.Keys + $downloads.Keys) -join ', ')" }
}
Write-Output "Verified $($index.release_count) releases and $($index.asset_count) assets. Latest: $($index.latest)"
