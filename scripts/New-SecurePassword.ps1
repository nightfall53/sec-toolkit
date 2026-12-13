<#
.SYNOPSIS
    Generates a random password using a cryptographic random number generator.
.DESCRIPTION
    Builds a password from the requested character sets and shuffles it with a
    Fisher-Yates shuffle driven by [System.Security.Cryptography.RandomNumberGenerator].
    At least one character from every enabled set is always included.
.PARAMETER Length
    Total password length. Default 20, minimum 4.
.PARAMETER IncludeSymbols
    Include symbol characters in addition to letters and digits.
.EXAMPLE
    .\New-SecurePassword.ps1 -Length 24 -IncludeSymbols
#>
[CmdletBinding()]
param(
    [ValidateRange(4, 256)]
    [int]$Length = 20,
    [switch]$IncludeSymbols
)

$sets = [System.Collections.Generic.List[string]]::new()
$sets.Add('abcdefghjkmnpqrstuvwxyz')
$sets.Add('ABCDEFGHJKMNPQRSTUVWXYZ')
$sets.Add('23456789')
if ($IncludeSymbols) { $sets.Add('!@#$%^&*()-_=+[]{}<>?') }

$chars = [System.Collections.Generic.List[char]]::new()
$all = -join $sets
$rng = [System.Security.Cryptography.RandomNumberGenerator]::Create()

function Get-RandomIndex([int]$MaxExclusive) {
    $bytes = New-Object byte[] 4
    do {
        $rng.GetBytes($bytes)
        $value = [BitConverter]::ToUInt32($bytes, 0)
        $limit = [uint32]::MaxValue - ([uint32]::MaxValue % $MaxExclusive)
    } while ($value -ge $limit)
    return [int]($value % $MaxExclusive)
}

try {
    foreach ($set in $sets) {
        $idx = Get-RandomIndex $set.Length
        $chars.Add($set[$idx])
    }
    while ($chars.Count -lt $Length) {
        $idx = Get-RandomIndex $all.Length
        $chars.Add($all[$idx])
    }
    for ($i = $chars.Count - 1; $i -gt 0; $i--) {
        $j = Get-RandomIndex ($i + 1)
        $tmp = $chars[$i]; $chars[$i] = $chars[$j]; $chars[$j] = $tmp
    }
    -join $chars
}
finally {
    $rng.Dispose()
}
