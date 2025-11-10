#╔════════════════════════════════════════════════════════════════════════════════╗
#║                                                                                ║
#║   Terminal.ps1                                                              ║
#║                                                                                ║
#╟────────────────────────────────────────────────────────────────────────────────╢
#║   Written by Guillaume Plante <guillaumeplante@eaton.com>                      ║
#║                                                                                ║
#║   Copyright (C) 2025 Eaton Corporation. All rights reserved                    ║
#║   This file and its contents are proprietary and confidential.                 ║
#║   Unauthorized copying or distribution is prohibited.                          ║
#╚════════════════════════════════════════════════════════════════════════════════╝
[CmdletBinding(SupportsShouldProcess)]
param
(
    [Parameter(Position = 0, Mandatory = $false)]
    [string]$Path,
    [Parameter(Position = 1, Mandatory = $false)]
    [ValidateSet("FA", "FB", "T1", "T2", "T3", "T1A", "T2A", "T3A", "T1T3", "T1T3A", "T1T2", "T1T2A", "T1T1", "Q1", "Q2")]
    [string]$Mode,
    [switch]$Setup
)

if ((Get-Command 'Get-BuildingFlag' -ErrorAction Ignore)) {
    $IsBuilding = Get-BuildingFlag
    if ($IsBuilding) {
        Write-Host "===============================================================================" -f DarkRed
        Write-Host "CURRENTLY BUILDING - BAILING OUT" -f DarkYellow;
        Write-Host "===============================================================================" -f DarkRed
        return
    }
}


$Script:GitProfile = 'Git'
$Script:PwshCoreProfile = 'Core'
$Script:DosProfile = 'Dos'
$Script:RegistryPathWinTerminal = "$ENV:OrganizationHKCU\windows.terminal"

function Invoke-Terminal {
    [CmdletBinding(SupportsShouldProcess)]
    param
    (
        [Parameter(Mandatory = $false, Position = 0)]
        [ValidateSet("FA", "FB", "T1", "T2", "T3", "T1A", "T2A", "T3A", "T1T3", "T1T3A", "T1T2", "T1T2A", "T1T1", "Q1", "Q2")]
        $Mode
    )
    try {
        if ($PSBoundParameters.ContainsKey('Mode') -eq $False) {
            $Mode = "T1"
        }

        $ExeTerminal = "C:\Users\$ENV:USERNAME\AppData\Local\Microsoft\WindowsApps\wt.exe"
        $ExecName = (Get-Item -Path $ExeTerminal).Name
        $ArgumentList = ''
        $Verb = ''
        switch ($Mode) {
            "FA" { $Verb = ''; $ArgumentList = "wt --title termmain -w _quake -p $PwshCoreProfile" }
            "FB" { $Verb = 'Admin'; $ArgumentList = "wt --title termmainadm -w _quake -p $PwshCoreProfile" }
            "T1" { $Verb = ''; $ArgumentList = " new-tab -p $PwshCoreProfile" }
            "T2" { $Verb = ''; $ArgumentList = " new-tab -p $DosProfile" }
            "T3" { $Verb = ''; $ArgumentList = " new-tab -p $GitProfile" }

            "T1A" { $Verb = 'RunAs'; $ArgumentList = " new-tab -p $PwshCoreProfile" }
            "T2A" { $Verb = 'RunAs'; $ArgumentList = " new-tab -p $DosProfile " }
            "T3A" { $Verb = 'RunAs'; $ArgumentList = " new-tab -p $GitProfile " }

            "T1T3" { $Verb = ''; $ArgumentList = " new-tab -p $GitProfile ; split-pane  -H" }
            "T1T3A" { $Verb = 'RunAs'; $ArgumentList = " new-tab -p $GitProfile ; split-pane  -H" }

            "T1T2" { $Verb = ''; $ArgumentList = " new-tab -p $DosProfile ; split-pane -H" }
            "T1T2A" { $Verb = 'RunAs'; $ArgumentList = " new-tab -p $DosProfile ; split-pane -p $DosProfile -H" }


            "T1T1" { $Verb = ''; $ArgumentList = " new-tab -p $PwshCoreProfile ; split-pane  -H" }
            "Q1" { $Verb = ''; $ArgumentList = "wt -w _quake -p $PwshCoreProfile" }
            "Q2" { $Verb = 'Admin'; $ArgumentList = "wt -w _quake -p $PwshCoreProfile" }
        }

        Write-Host "[TERMINAL] " -f DarkRed -NoNewline
        Write-Host "$ExecName $ArgumentList" -f DarkYellow

        $process = $null
        if ($Verb -eq '') {
            $process = Start-Process -FilePath $ExeTerminal -ArgumentList $ArgumentList -Passthru
        } else {
            $process = Start-Process -FilePath $ExeTerminal -ArgumentList $ArgumentList -Passthru -Verb $Verb
        }
    }
    catch {
        Write-Warning $_.Exception
        Write-Warning " Caught an Exception Error: $_"
    }
}



function Setup {
    [CmdletBinding(SupportsShouldProcess)]
    param
    (
        [Parameter(Mandatory = $false, Position = 0)]
        [string]$Path = ""
    )
    try {

        if ($Path -eq "") {
            $Path = (Get-Location).Path
        }
        Write-Host " Setup..."
        if (-not (Test-Path -Path $Script:RegistryPathWinTerminal)) {
            New-Item -Path $Script:RegistryPathWinTerminal -Force | out-null
        }
        $SettingsFile = "C:\Users\$ENV:USERNAME\AppData\Local\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json"
        if ((Get-Item -Path $Script:RegistryPathWinTerminal -ErrorAction ignore) -eq $null) {
            $null = New-Item -Path $Script:RegistryPathWinTerminal -Value 'PowerShellCore' -Force
        }
        $null = New-ItemProperty -Path $Script:RegistryPathWinTerminal -Name "StartingDirectory" -Value $Path -Force
        $null = New-ItemProperty -Path $Script:RegistryPathWinTerminal -Name "Settings" -Value $SettingsFile -Force
        $null = New-ItemProperty -Path $Script:RegistryPathWinTerminal -Name "Single" -Value 'wt new-tab -p $PwshCoreProfile' -Force
        $null = New-ItemProperty -Path $Script:RegistryPathWinTerminal -Name "Dual" -Value 'new-tab -p $PwshCoreProfile ; split-pane -p $PwshCoreProfile -H;' -Force
        Write-Host " Done"
        return

    }
    catch {
        Write-Warning $_.Exception
        Write-Warning " Caught an Exception Error: $_"
    }
}

if ($Setup) {
    Set-Location ~
    $p = (pwd).Path
    Setup $p
    return
} else {
    if ($Path -eq "") {
        $Path = (Get-Location).Path
    }

    Write-Host "===============================================================================" -f DarkRed
    Write-Host "WINDOWS TERMINAL" -f DarkYellow;
    Write-Host "===============================================================================" -f DarkRed
    Write-Host "Path         `t" -NoNewline -f DarkYellow; Write-Host "$Path" -f Gray
    Write-Host "Mode         `t" -NoNewline -f DarkYellow; Write-Host "$Mode" -f Gray
    if ((Get-Item -Path $Script:RegistryPathWinTerminal -ErrorAction ignore) -eq $null) {
        New-Item -Path $Script:RegistryPathWinTerminal -Value "$Path" -Force
    }

    $null = New-ItemProperty -Path $Script:RegistryPathWinTerminal -Name "StartingDirectory" -Value $Path -Force
    $null = New-ItemProperty -Path $Script:RegistryPathWinTerminal -Name "UseRegistryStartingDirectory" -Value "1" -Force

    if (($Mode -ne $Null) -and ($Mode -ne '')) {
        Invoke-Terminal $Mode
    } else {
        Invoke-Terminal
    }

}


# SIG # Begin signature block
# MIIHTgYJKoZIhvcNAQcCoIIHPzCCBzsCAQExDzANBglghkgBZQMEAgEFADB5Bgor
# BgEEAYI3AgEEoGswaTA0BgorBgEEAYI3AgEeMCYCAwEAAAQQH8w7YFlLCE63JNLG
# KX7zUQIBAAIBAAIBAAIBAAIBADAxMA0GCWCGSAFlAwQCAQUABCBQhS2T23OsqSu+
# drBWkboRXs39XQIF8Kq7GBNJB+PxGKCCBDAwggQsMIIClKADAgECAhAUiNANG3zj
# p0U/KDSBkGfnMA0GCSqGSIb3DQEBCwUAMC4xLDAqBgNVBAMMI0d1aWxsYXVtZSBQ
# bGFudGUgKERldiBDb2RlIFNpZ25pbmcpMB4XDTI1MTExMDAxMzk1MVoXDTI4MTEx
# MDAxNDk1MFowLjEsMCoGA1UEAwwjR3VpbGxhdW1lIFBsYW50ZSAoRGV2IENvZGUg
# U2lnbmluZykwggGiMA0GCSqGSIb3DQEBAQUAA4IBjwAwggGKAoIBgQDNtS5Po9Nh
# zeqSwRPGh7K9cW2vIzSjyQSe+RwMf9uqvtWSgQ1NdYVz2BHaCY2P6+nyaPwj6IqY
# OnWI2NI6iPTSbOZgGot7KI7m7PyLnXlTeLROt77j9uoYqSlFdt0AAIGULpzPBH+a
# L7fp81YQtgEANaAgHx9+DcvyBBnVNirUyL8qgxXrGiERX73FC7Xjp0ZwhPNiE6Qn
# GH62IhZHEhpevLFvHPA049DBoo3J1x1AFzTVRpWEpQiy2PzMiYQzHtjTdggLcEUM
# 4AaK8E8koLvehCs4Su0XetmF3mBExAhKTZe0X9sPzvpn77698N2SPnlPmnal7Evv
# XvN3UVB8I6dwQsSDth52EXWU8dHoBdR/Fr3K6ncj3Tr2Lt2QhRtWFVBL91YiXl8z
# Ki+pGC1URu+3mJgeIv6djB38WFVUOwveI914UKL8834H0xYKnzjRsgcAMI1cu3BA
# 9W1GCEaDOmxL9PX1QzfgpgGyXW9klqMhCFBhtO048hXpgruamHBVER0CAwEAAaNG
# MEQwDgYDVR0PAQH/BAQDAgeAMBMGA1UdJQQMMAoGCCsGAQUFBwMDMB0GA1UdDgQW
# BBQyHm576+dQI3D2EeTojJF7IUH2eTANBgkqhkiG9w0BAQsFAAOCAYEAMuuH5/Ru
# wEm6w1nNYcixd9yWRgK6I6egsIHmuKJNvZU3sXZKBrDZqW1cTOcgezXgzkInfO7/
# nY54DuG4Y1CP1caL80F8WRouSptwd7RJmKwd9lAUsPjaLDZt+Asa3OjYwIlB3Y5Q
# sbFMs1QXZzLI2TBAJ8hYRnagEx20YLvzvF75Re8SlgzmI/G5tR7fsyz9+xTrJtAo
# H1rXhTMid5rYPNwnJs3htwHesUUY1f+SL4Lx904zut8tFlSjNSPFkDGU2PJzcjNf
# 1zButoZe7rwuIB9NLCBwBEuBzxuqxwRGPwl5Xesa49fPhieUQCYxYcVFs0SZbqul
# wlX8LjhQp10bat3KqzZiYJ5vb5zWXopHbvC22DvOMrUV7dCX5L1jcsXa0FB0SAc5
# pxd+46MarKv3GYjgKhqJ6N1+4YIMkAQ0z4OSXPcMHSDFzAL17EPInDBGXDsaaRmR
# w6eNDXRkW/zBgU0VkROO/IJucQIl8wrwqdMQO4Y+67OIqUJ0VQ216XCQMYICdDCC
# AnACAQEwQjAuMSwwKgYDVQQDDCNHdWlsbGF1bWUgUGxhbnRlIChEZXYgQ29kZSBT
# aWduaW5nKQIQFIjQDRt846dFPyg0gZBn5zANBglghkgBZQMEAgEFAKCBhDAYBgor
# BgEEAYI3AgEMMQowCKACgAChAoAAMBkGCSqGSIb3DQEJAzEMBgorBgEEAYI3AgEE
# MBwGCisGAQQBgjcCAQsxDjAMBgorBgEEAYI3AgEVMC8GCSqGSIb3DQEJBDEiBCBc
# e8PDltEvG4XHB5TmcDe9T1MIuQA27YHeOivIcLnzuTANBgkqhkiG9w0BAQEFAASC
# AYBaMhn0shKJeW2pP8r0XCHMpiROXlEJXqaU+3ux4Q40gJjFIbhp4ffp5m0iPp0Z
# Wu8ZGAr/fulMLvI96aRJ+4cdUhIovv6qXIIZ9iHGQTZNlaNtk3tWnMDrKz+twLXL
# k9W/xcaPbS9/pkq7UJNkypSKjD9fMtAPkk/OFTIuPyZVhIQVo4ygocwXZqxho5Rt
# iqHZTbnF/2b6te/zR8A58Lf0UsXmjAf6Bnoi9zI3MM8qMl9X2wen75D7YP9lsomK
# XZFPVQqoW3Q0x+Ja75eT4HsN0uwFWgQ1LqmHIlo7lEJYzHdmpOcu7VnyReiqRQjE
# m0QfBaOnsdaKQZ8LZV9VDPcoNYUKdaXUpqoiDFU8nyijwTNxYAjTZP1Oww3YcGdf
# fL8VnDeJ480HEdd/ZrJ+1ckInQsJgM7dLzVbFX+/HVI2KMo4G0ZHasFW1XJsLppN
# x5zQjLHP7QnicJCK0UPLhNYpY8/VAXvgb+Xq2Iud9YIo6D7WTcVWLmL/A651kbAJ
# 9z4=
# SIG # End signature block
