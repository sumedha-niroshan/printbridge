param(
    [string]$SourceDir = "release\v1.0.0",
    [string]$OutputDir = "release\PXL-Client.msix",
    [string]$PackageName = "PXLClient",
    [string]$PublisherId = "26e9bd65-66b2-4f7d-bdb0-d3d4478b64ae",
    [string]$PublisherDisplayName = "Sumedha Niroshan",
    [string]$AppVersion = "1.0.0.0"
)

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  PrintBridge MSIX Package Builder" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Validate source directory
if (-not (Test-Path $SourceDir)) {
    Write-Error "Source directory not found: $SourceDir"
    exit 1
}

# Check for main executable (support both pxl.exe and PrintBridge.exe)
$ExePath = $null
if (Test-Path "$SourceDir\pxl.exe") {
    $ExePath = "$SourceDir\pxl.exe"
    Write-Host "Found executable: pxl.exe" -ForegroundColor Green
} elseif (Test-Path "$SourceDir\PrintBridge.exe") {
    $ExePath = "$SourceDir\PrintBridge.exe"
    Write-Host "Found executable: PrintBridge.exe" -ForegroundColor Green
} else {
    Write-Error "No executable found in $SourceDir. Expected pxl.exe or PrintBridge.exe"
    exit 1
}

Write-Host "Source directory: $SourceDir" -ForegroundColor Gray
Write-Host "Output file:     $OutputDir" -ForegroundColor Gray
Write-Host "Package name:    $PackageName" -ForegroundColor Gray
Write-Host "Publisher:       CN=$PublisherId" -ForegroundColor Gray
Write-Host "Version:         $AppVersion" -ForegroundColor Gray
Write-Host ""

# Prepare staging directory
$MsixDir = "release\msix_temp"

if (Test-Path $MsixDir) {
    Remove-Item -Recurse -Force $MsixDir
}
New-Item -ItemType Directory -Path $MsixDir | Out-Null
New-Item -ItemType Directory -Path "$MsixDir\Assets" | Out-Null

# Copy main executable (always renamed to PrintBridge.exe for the package)
Write-Host "Copying executable..." -ForegroundColor Yellow
Copy-Item -Path $ExePath -Destination "$MsixDir\PrintBridge.exe"

# Copy config if present
if (Test-Path "$SourceDir\config.toml") {
    Copy-Item -Path "$SourceDir\config.toml" -Destination "$MsixDir\config.toml"
    Write-Host "  + config.toml" -ForegroundColor Gray
}

# Copy SDK files if present (these exist in CI builds)
foreach ($ext in @("*.js", "*.ts", "*.md", "*.toml")) {
    $files = Get-ChildItem -Path "$SourceDir\$ext" -ErrorAction SilentlyContinue
    foreach ($file in $files) {
        if ($file.Name -ne "config.toml") {
            Copy-Item -Path $file.FullName -Destination $MsixDir
            Write-Host "  + $($file.Name)" -ForegroundColor Gray
        }
    }
}

# Copy and prepare MSIX icon assets
Write-Host "Preparing icon assets..." -ForegroundColor Yellow
$IconPath = "icons\PXL Icon.png"
if (Test-Path $IconPath) {
    Copy-Item -Path $IconPath -Destination "$MsixDir\Assets\StoreLogo.png"
    Copy-Item -Path $IconPath -Destination "$MsixDir\Assets\Square150x150Logo.png"
    Copy-Item -Path $IconPath -Destination "$MsixDir\Assets\Square44x44Logo.png"
    Copy-Item -Path $IconPath -Destination "$MsixDir\Assets\Wide310x150Logo.png"
    Write-Host "  + Icons copied" -ForegroundColor Gray
} else {
    Write-Warning "Icon not found at $IconPath. Using placeholder icons may cause Store rejection."
}

# Generate AppxManifest.xml
Write-Host "Generating AppxManifest.xml..." -ForegroundColor Yellow
$ManifestContent = @"
<?xml version="1.0" encoding="utf-8"?>
<Package
  xmlns="http://schemas.microsoft.com/appx/manifest/foundation/windows10"
  xmlns:uap="http://schemas.microsoft.com/appx/manifest/uap/windows10"
  xmlns:rescap="http://schemas.microsoft.com/appx/manifest/foundation/windows10/restrictedcapabilities"
  IgnorableNamespaces="uap rescap">

  <Identity
    Name="$PackageName"
    Publisher="CN=$PublisherId"
    Version="$AppVersion" />

  <Properties>
    <DisplayName>PXL Client</DisplayName>
    <PublisherDisplayName>$PublisherDisplayName</PublisherDisplayName>
    <Logo>Assets\StoreLogo.png</Logo>
  </Properties>

  <Dependencies>
    <TargetDeviceFamily Name="Windows.Desktop" MinVersion="10.0.17763.0" MaxVersionTested="10.0.19041.0" />
  </Dependencies>

  <Resources>
    <Resource Language="en-us"/>
  </Resources>

  <Applications>
    <Application Id="PXLClient"
      Executable="PrintBridge.exe"
      EntryPoint="Windows.FullTrustApplication">
      <uap:VisualElements
        DisplayName="PXL Client"
        Description="Silent browser-based print client for Windows"
        BackgroundColor="transparent"
        Square150x150Logo="Assets\Square150x150Logo.png"
        Square44x44Logo="Assets\Square44x44Logo.png">
        <uap:DefaultTile Wide310x150Logo="Assets\Wide310x150Logo.png" />
      </uap:VisualElements>
    </Application>
  </Applications>

  <Capabilities>
    <rescap:Capability Name="runFullTrust" />
  </Capabilities>
</Package>
"@

Set-Content -Path "$MsixDir\AppxManifest.xml" -Value $ManifestContent -Encoding UTF8

# Find MakeAppx.exe
$MakeAppxPath = (Get-ChildItem "C:\Program Files (x86)\Windows Kits\10\bin\*\x64\makeappx.exe" -ErrorAction SilentlyContinue | Sort-Object FullName -Descending | Select-Object -First 1).FullName

if (-not $MakeAppxPath) {
    Write-Error "makeappx.exe not found. Please install the Windows 10 SDK."
    exit 1
}

Write-Host ""
Write-Host "Using makeappx.exe at: $MakeAppxPath" -ForegroundColor Gray
Write-Host "Packaging MSIX..." -ForegroundColor Yellow
Write-Host ""

& $MakeAppxPath pack /d $MsixDir /p $OutputDir /o

if ($LASTEXITCODE -eq 0) {
    Write-Host ""
    Write-Host "========================================" -ForegroundColor Green
    Write-Host "  MSIX package created successfully!" -ForegroundColor Green
    Write-Host "  Output: $OutputDir" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Green

    # Clean up staging directory
    Remove-Item -Recurse -Force $MsixDir
} else {
    Write-Error "Failed to create MSIX package."
    exit 1
}

