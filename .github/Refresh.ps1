#requires -Version 7.2
[CmdletBinding()]
param([string]$Output = "$PSScriptRoot/../repo.json")
$ErrorActionPreference='Stop'
$headers=@{'User-Agent'='Forma-Dalamud-Feed';Accept='application/vnd.github+json'}
if ($env:FEED_TOKEN) { $headers.Authorization="Bearer $env:FEED_TOKEN" }
$previous=Get-Content -LiteralPath $Output -Raw | ConvertFrom-Json -AsHashtable
$list=foreach($name in 'Forma','FormaCloset'){
    $repo="Coasted-create/$name"
    $projectUrl="https://github.com/$repo"
    $old=$previous | Where-Object InternalName -CEQ $name
    # A missing public release leaves the last verified package available.
    try {
        $release=Invoke-RestMethod -Headers $headers -Uri "https://api.github.com/repos/$repo/releases/latest"
    } catch {
        if ([int]$_.Exception.Response.StatusCode -eq 404 -and $old) { $old; continue }
        throw
    }
    $tag=$release.tag_name
    if ($release.draft -or $release.prerelease -or $tag -cnotmatch '^v\d+\.\d+\.\d+(\.\d+)?$') { throw "Invalid release for $name" }
    $version=[version]$tag.Substring(1)
    if ($version.Revision -lt 0) { $version=[version]"$version.0" }
    if ($version -le [version]$old.AssemblyVersion) { $old; continue }
    $time=([DateTimeOffset]$release.published_at).ToUnixTimeSeconds()
    $asset=@($release.assets | Where-Object name -CEQ "$name.zip")
    if ($asset.Count -ne 1 -or $asset[0].state -ne 'uploaded' -or $asset[0].size -gt 32MB) { throw "Invalid release for $name" }
    $package=[IO.Path]::GetTempFileName()
    $url="$projectUrl/releases/download/$tag/$name.zip"
    try {
        if ($asset[0].browser_download_url -cne $url) { throw "Unexpected URL for $name" }
        Invoke-WebRequest -Uri $url -OutFile $package
        if ("sha256:$((Get-FileHash -LiteralPath $package).Hash)" -ne $asset[0].digest) { throw "Bad digest for $name" }
        $zip=[IO.Compression.ZipFile]::OpenRead($package)
        try {
            $required=@("$name.dll","$name.json","$name.deps.json",'NOTICE','LICENSE')
            if (Compare-Object $required $zip.Entries.FullName -CaseSensitive) {throw "Unexpected archive entries for $name"}
            if ($zip.Entries.Where({$_.Length -gt 32MB}).Count) { throw 'Oversized archive entry' }
            $reader=[IO.StreamReader]::new($zip.GetEntry("$name.json").Open())
            try { $item=$reader.ReadToEnd() | ConvertFrom-Json -AsHashtable } finally { $reader.Dispose() }
            $tmp=[IO.Path]::GetTempFileName()
            try {
                [IO.Compression.ZipFileExtensions]::ExtractToFile($zip.GetEntry("$name.dll"),$tmp,$true)
                $dll=[Reflection.AssemblyName]::GetAssemblyName($tmp)
            } finally { [IO.File]::Delete($tmp) }
        } finally { $zip.Dispose() }
        if ($dll.Name -cne $name -or $dll.Version -ne $version -or $item.InternalName -cne $name -or
            $item.AssemblyVersion -cne $version.ToString() -or $item.RepoUrl -cne $projectUrl -or $item.DalamudApiLevel -lt 1) {
            throw "Release tag, manifest or assembly mismatch for $name"
        }
        $relative="packages/$name/$version/$name.zip"
        $destination=Join-Path (Split-Path -Parent $Output) $relative
        [void][IO.Directory]::CreateDirectory((Split-Path -Parent $destination))
        [IO.File]::Copy($package,$destination,$false)
        $item.RepoUrl='https://github.com/Coasted-create/FormaPlugins'
        $url="https://raw.githubusercontent.com/Coasted-create/FormaPlugins/main/$relative"
    } finally { [IO.File]::Delete($package) }
    $item.IsHide=$false
    $item.IsTestingExclusive=$false
    $item.DownloadCount=0
    $item.LastUpdate=$time
    $item.DownloadLinkInstall=$url
    $item.DownloadLinkUpdate=$url
    $item.DownloadLinkTesting=$url
    $item
}
if ($list.Count -ne 2) { throw 'Expected both plugins' }
$list | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath $Output -Encoding utf8NoBOM
