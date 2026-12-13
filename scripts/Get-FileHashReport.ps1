<#
.SYNOPSIS
    Reports SHA-256 hashes for a file or a folder of files.
.DESCRIPTION
    Useful for a quick integrity check or for building a small manifest of
    known-good hashes before copying files to another machine.
.PARAMETER Path
    A file, or a folder whose files should be hashed.
.PARAMETER Recurse
    When Path is a folder, include files in subfolders too.
.PARAMETER OutputCsv
    Also write the results to this CSV file.
.EXAMPLE
    .\Get-FileHashReport.ps1 -Path .\downloads -Recurse -OutputCsv .\hashes.csv
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$Path,
    [switch]$Recurse,
    [string]$OutputCsv
)

if (-not (Test-Path -LiteralPath $Path)) {
    throw "Path not found: $Path"
}

$item = Get-Item -LiteralPath $Path
if ($item.PSIsContainer) {
    $files = @(Get-ChildItem -LiteralPath $Path -File -Recurse:$Recurse)
}
else {
    $files = @($item)
}

$results = foreach ($file in $files) {
    $hash = Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256
    [pscustomobject]@{
        Name          = $file.Name
        SHA256        = $hash.Hash
        SizeBytes     = $file.Length
        LastWriteTime = $file.LastWriteTime
    }
}

if ($OutputCsv) {
    $results | Export-Csv -NoTypeInformation -Encoding UTF8 -Path $OutputCsv
    Write-Output "Wrote $(@($results).Count) hash(es) to $OutputCsv"
}
else {
    $results
}
