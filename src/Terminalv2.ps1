#╔════════════════════════════════════════════════════════════════════════════════╗
#║                                                                                ║
#║   Terminalv2.ps1                                                            ║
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
    [Parameter(Mandatory = $false)]
    [Alias("a")]
    [switch]$Admin,
    [Parameter(Mandatory = $false)]
    [switch]$Quake
)


function Start-TerminalCmd {
    [CmdletBinding(SupportsShouldProcess)]
    param
    (
        [Parameter(Mandatory = $false, Position = 0)]
        [ValidateSet("Core","Dos", "Git")]
        [string]$Mode = 'Core',
        [Parameter(Mandatory = $false)]
        [Alias("p","path","dir")]
        [string]$StartingDirectory,
        [Parameter(Mandatory = $false)]
        [Alias("a")]
        [switch]$Admin,
        [Parameter(Mandatory = $false)]
        [Alias("q")]
        [switch]$Quake,
        [Parameter(Mandatory = $false)]
        [Alias("m")]
        [switch]$Maximized,
        [Parameter(Mandatory = $false)]
        [ValidateSet("h","v")]
        [string]$Split,
        [Parameter(Mandatory = $false)]
        [Alias("t")]
        [switch]$NewTab,
        [Parameter(Mandatory = $false)]
        [string]$Title

    )
    try{
        $ExeTerminal = Join-Path "$ENV:LOCALAPPDATA" "Microsoft\WindowsApps\wt.exe"
        $ExecName = (Get-Item -Path $ExeTerminal).Name
        if(!(test-path $ExeTerminal)){throw "no wt.exe found"}
        
        [string]$TermProfile = $Mode
        [System.Collections.Arraylist]$cmdargs=[System.Collections.Arraylist]::new()
        if( ($PSBoundParameters.ContainsKey('StartingDirectory')) -And (!([string]::IsNullOrEmpty($StartingDirectory))) -And (Test-Path -Path "$StartingDirectory")) {
            [void]$cmdargs.Add("-d")
            [void]$cmdargs.Add("$StartingDirectory")
        }
        if( ($PSBoundParameters.ContainsKey('Title')) -And (!([string]::IsNullOrEmpty($Title)))) {
            [void]$cmdargs.Add("--title")
            [void]$cmdargs.Add("$Title")
        }
        if($Quake){
            [void]$cmdargs.Add("-w")
            [void]$cmdargs.Add("_quake")
        }
        if($Maximized){
            [void]$cmdargs.Add("-M")
        }
        [void]$cmdargs.Add("-p")
        [void]$cmdargs.Add("$TermProfile")
        if($NewTab){
            [void]$cmdargs.Add(";new-tab")
        }
        if ($PSBoundParameters.ContainsKey('Split')) {
            [void]$cmdargs.Add(";split-pane")
            $opt = "-{0}" -f $Split.ToUpper()
            [void]$cmdargs.Add("$opt")
        }


        [string]$ArgsString = ""
        $cmdargs | % { $ArgsString += "$_ " }

        Write-Verbose "Arguments => $ArgsString"
        $process = $null
        if ($Admin) {
            Write-Verbose "Start-Process -FilePath $ExeTerminal -ArgumentList `$cmdargs -Passthru -Verb RunAs"
            $process = Start-Process -FilePath $ExeTerminal -ArgumentList $cmdargs -Passthru -Verb RunAs
        } else {
            Write-Verbose "Start-Process -FilePath $ExeTerminal -ArgumentList `$cmdargs -Passthru"
            $process = Start-Process -FilePath $ExeTerminal -ArgumentList $cmdargs -Passthru 
        }
    } catch {
        Write-Error " Caught an Exception Error: $_"
    }
}

Start-TerminalCmd -Quake -Title "mainterm"
# SIG # Begin signature block
# MIIHTgYJKoZIhvcNAQcCoIIHPzCCBzsCAQExDzANBglghkgBZQMEAgEFADB5Bgor
# BgEEAYI3AgEEoGswaTA0BgorBgEEAYI3AgEeMCYCAwEAAAQQH8w7YFlLCE63JNLG
# KX7zUQIBAAIBAAIBAAIBAAIBADAxMA0GCWCGSAFlAwQCAQUABCDHNraUJP01fd9l
# +zk85JIPOMNLkxZ6ZFeFSbmsSmLeB6CCBDAwggQsMIIClKADAgECAhAUiNANG3zj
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
# MBwGCisGAQQBgjcCAQsxDjAMBgorBgEEAYI3AgEVMC8GCSqGSIb3DQEJBDEiBCCW
# j1JR/FHXqSW/zAirmvzYS6OtIc9fSbjWhiwX7jv2WDANBgkqhkiG9w0BAQEFAASC
# AYAvRuGvWjAmozVtFt6s7N/jr1pXnMIMXTfB9ZCxBQOgoHNQYQWGpwSZBffd64En
# gt3KS3vFDMh/MUkpt/JPfT/f3fHft42QPBnMcvUAozo98+QAsKgQECnV6i/yP3q9
# wWcYFifr5uLx6+2URRtSxOhwCoH2OOvh6vqm/E/pnMwWCRBuLvgLDtwpswoA9M5t
# tpQCIVVz7Vl25VysIPhudDV6AlUrxIAKKuMnnqvfQTV1FIUOOwVnhxtn4DebZRT1
# gh/RJ7aG3xrN+/xTYyF8ZvtzyXXoKTx+vnM6pQk+fjMWkeq45hjZ0dcPd4DaQeBQ
# /qgn2hvmWQa7aPav22fRjWQvazn6lXVE2pq3OVx2/GEXpT0fJi3mBQf18rExeuON
# GEH9iJx971bwklxuB6W52x6GU+AMAfDWnAoTDjLAZyQxcCtdAeG79C5kthnKFrNp
# 9RZ2BkUxQQvv/8MqOfitfcSzlOgmjdkPjeR99p+UgXZqxIlKZIxeN6pXvn0lY7oy
# 77s=
# SIG # End signature block
