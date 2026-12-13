<#
.SYNOPSIS
    Checks whether TCP ports on a host accept connections.
.DESCRIPTION
    Uses TcpClient.BeginConnect with a wait timeout, so each port is reported
    quickly instead of hanging on unreachable hosts. No ICMP or admin rights
    needed, unlike ping-based checks.
.PARAMETER HostName
    Host name or IP address to test.
.PARAMETER Port
    One or more TCP port numbers.
.PARAMETER TimeoutMs
    Milliseconds to wait per port before reporting it closed. Default 2000.
.EXAMPLE
    .\Test-TcpPort.ps1 -HostName 127.0.0.1 -Port 22, 443, 8080
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$HostName,
    [Parameter(Mandatory = $true)]
    [int[]]$Port,
    [ValidateRange(100, 60000)]
    [int]$TimeoutMs = 2000
)

foreach ($p in $Port) {
    $client = New-Object System.Net.Sockets.TcpClient
    $timer = [System.Diagnostics.Stopwatch]::StartNew()
    $open = $false
    try {
        $pending = $client.BeginConnect($HostName, $p, $null, $null)
        if ($pending.AsyncWaitHandle.WaitOne($TimeoutMs, $false) -and $client.Connected) {
            $client.EndConnect($pending)
            $open = $true
        }
    }
    catch {
        $open = $false
    }
    finally {
        $timer.Stop()
        $client.Close()
    }

    [pscustomobject]@{
        Host       = $HostName
        Port       = $p
        Open       = $open
        ResponseMs = [int]$timer.ElapsedMilliseconds
    }
}
