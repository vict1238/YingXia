#Requires -Version 7.3
# Package a tiny runtime in a clean directory without touching an existing payload.
$ErrorActionPreference = 'Stop'
$go = (Get-Command go -CommandType Application | Select-Object -First 1).Source
$launcher = Join-Path $PSScriptRoot '../native_windows_client/launcher'
$scratch = [IO.Directory]::CreateTempSubdirectory('yingxia-launcher-')
Push-Location -LiteralPath $scratch.FullName
try {
  Get-ChildItem -LiteralPath $launcher -File | Copy-Item -Destination .
  New-Item -ItemType Directory -Path 'test bundle/data' | Out-Null
  foreach ($name in 'yingxia_native.exe', 'yingxia_backend.exe', 'flutter_windows.dll', 'debug.pdb') {
    Set-Content -LiteralPath "test bundle/$name" -Value $name
  }
  $build = @{ BundleRoot = './test bundle'; OutputExe = './test launcher.exe'; GoExe = $go }
  try {
    ./build_launcher.ps1 @build
    throw 'An incomplete runtime was accepted.'
  } catch {
    if ($_.Exception.Message -ne 'Missing runtime file: data/app.so') { throw }
  }
  Set-Content -LiteralPath 'test bundle/data/app.so' -Value 'test data'
  $result = ./build_launcher.ps1 @build | ConvertFrom-Json
  $exe = Get-Item -LiteralPath $build.OutputExe
  if ($result.bundle_files -ne 4 -or $exe.Length -eq 0) {
    throw 'Expected a launcher with four runtime files and no debug symbols.'
  }
  $pubspec = Get-Content -LiteralPath (Join-Path $launcher '../pubspec.yaml') -Raw
  if ($pubspec -notmatch '(?m)^version:\s*(\d+\.\d+\.\d+)\+') { throw 'Missing client version.' }
  $version = $Matches[1]
  $info = $exe.VersionInfo
  if ($info.FileVersion -ne $version -or $info.ProductVersion -ne $version -or
      $info.OriginalFilename -ne "YingXia_v${version}_Native_Windows_x64.exe") {
    throw "Expected Windows file properties for $version, got $($info.FileVersion) / $($info.OriginalFilename). Rebuild launcher resources."
  }
  try {
    ./build_launcher.ps1 @build
    throw 'The existing executable was overwritten.'
  } catch {
    if ($_.Exception.Message -notlike 'Preserve existing published artifacts*') { throw }
  }
  & $go test -count=1 -timeout=2m ./...
  if ($LASTEXITCODE) { throw 'Launcher tests failed.' }
  & $go vet ./...
  if ($LASTEXITCODE) { throw 'Launcher vet failed.' }
} finally {
  Pop-Location
  if ($scratch.Parent.FullName -eq [IO.Path]::TrimEndingDirectorySeparator([IO.Path]::GetTempPath()) -and
      $scratch.Name.StartsWith('yingxia-launcher-')) {
    Remove-Item -LiteralPath $scratch.FullName -Recurse -Force
  }
}
