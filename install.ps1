$ErrorActionPreference = 'Stop'

$Repo = if ($env:KAZO_RELEASE_REPO) { $env:KAZO_RELEASE_REPO } else { 'OpenComets/kazocode' }
$Version = if ($env:KAZO_VERSION) { $env:KAZO_VERSION } else { '0.1.0-beta.1' }
$InstallDir = if ($env:KAZO_INSTALL_DIR) { $env:KAZO_INSTALL_DIR } else { Join-Path $env:LOCALAPPDATA 'KazoCode\bin' }

$Archive = "kazo-$Version-windows-x64.zip"
$Url = "https://github.com/$Repo/releases/download/v$Version/$Archive"
$Tmp = Join-Path $env:TEMP ("kazo-install-" + [Guid]::NewGuid().ToString('N'))

New-Item -ItemType Directory -Force -Path $Tmp, $InstallDir | Out-Null
try {
  $ZipPath = Join-Path $Tmp $Archive
  Write-Host "Downloading KazoCode CLI $Version..."
  Invoke-WebRequest -Uri $Url -OutFile $ZipPath -UseBasicParsing
  Expand-Archive -Path $ZipPath -DestinationPath $Tmp -Force
  Copy-Item -Path (Join-Path $Tmp 'kazo.exe') -Destination (Join-Path $InstallDir 'kazo.exe') -Force

  $UserPath = [Environment]::GetEnvironmentVariable('Path', 'User')
  if ($UserPath -notlike "*$InstallDir*") {
    [Environment]::SetEnvironmentVariable('Path', ($UserPath.TrimEnd(';') + ';' + $InstallDir), 'User')
    Write-Host "Added $InstallDir to user PATH. Restart your terminal to run 'kazo'."
  } else {
    Write-Host "Installed kazo.exe to $InstallDir"
  }
} finally {
  Remove-Item -Recurse -Force -ErrorAction SilentlyContinue $Tmp
}
