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

