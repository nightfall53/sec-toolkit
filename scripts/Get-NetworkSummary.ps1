<#
.SYNOPSIS
    Prints a one-screen summary of this machine's network configuration.
.DESCRIPTION
    Collects the active interface aliases, IPv4 addresses, default gateways,
    and DNS servers using Get-NetIPConfiguration, and returns them as a
    single object so the result can be formatted or saved by the caller.
.EXAMPLE
    .\Get-NetworkSummary.ps1
    .\Get-NetworkSummary.ps1 | Format-List
#>
[CmdletBinding()]
param()

try {
    $ipConfig = Get-NetIPConfiguration
}
catch {
    throw "Get-NetIPConfiguration is not available on this system: $($_.Exception.Message)"
}

$ipv4Addresses = @(
    $ipConfig.IPv4Address | ForEach-Object { $_.IPAddress } | Where-Object { $_ -and $_ -notlike '127.*' }
)
$gateways = @(
    $ipConfig.IPv4DefaultGateway | ForEach-Object { $_.NextHop } | Where-Object { $_ }
)
$dnsServers = @(
    $ipConfig.DNSServer.ServerAddresses | Where-Object { $_ } | Sort-Object -Unique
)

[pscustomobject]@{
    ComputerName  = $env:COMPUTERNAME
    Interfaces    = (@($ipConfig.InterfaceAlias | Sort-Object -Unique) -join ', ')
    IPv4Addresses = ($ipv4Addresses -join ', ')
    Gateways      = ($gateways -join ', ')
    DnsServers    = ($dnsServers -join ', ')
}
