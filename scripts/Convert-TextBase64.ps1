<#
.SYNOPSIS
    Encodes or decodes UTF-8 text as Base64.
.PARAMETER Mode
    Encode (default) or Decode.
.PARAMETER Text
    The text to encode, or the Base64 string to decode.
.EXAMPLE
    .\Convert-TextBase64.ps1 -Mode Encode -Text "hello toolkit"
    .\Convert-TextBase64.ps1 -Mode Decode -Text "aGVsbG8gdG9vbGtpdA=="
#>
[CmdletBinding()]
param(
    [ValidateSet('Encode', 'Decode')]
    [string]$Mode = 'Encode',
    [Parameter(Mandatory = $true)]
    [string]$Text
)

if ($Mode -eq 'Encode') {
    [Convert]::ToBase64String([System.Text.Encoding]::UTF8.GetBytes($Text))
}
else {
    [System.Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($Text))
}
