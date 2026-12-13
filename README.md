# sec-toolkit
Small PowerShell utilities for learning, system checks, and everyday dev work.

## Tools

| Tool | What it does |
|---|---|
| [New-SecurePassword](scripts/New-SecurePassword.ps1) | Generates a random password with a crypto RNG; one character from every enabled set is guaranteed, symbols optional. |
| [Convert-TextBase64](scripts/Convert-TextBase64.ps1) | Encodes or decodes UTF-8 text as Base64. |
| [Get-FileHashReport](scripts/Get-FileHashReport.ps1) | SHA-256 hash report for a file or folder, with optional CSV export for integrity manifests. |
| [Get-NetworkSummary](scripts/Get-NetworkSummary.ps1) | One-object summary of this machine's interfaces, IPv4 addresses, gateways, and DNS servers. |
| [Test-TcpPort](scripts/Test-TcpPort.ps1) | Quick TCP reachability check for one or more ports with a configurable timeout. |
