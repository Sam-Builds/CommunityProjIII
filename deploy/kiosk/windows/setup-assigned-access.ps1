# Windows Kiosk Setup (Assigned Access - Microsoft Edge Kiosk Mode)
# Requires Windows 10/11 Pro or Enterprise, run as Administrator.
# Note: Menu names in Windows Settings vary slightly across 22H2/23H2/24H2 builds.

$KioskUser = "CashierKiosk"
$PortalUrl = "https://app.comproj.samstack.site"

# 1. Create a local standard user account for the kiosk (if not already created)
if (-not (Get-LocalUser -Name $KioskUser -ErrorAction SilentlyContinue)) {
    New-LocalUser -Name $KioskUser -NoPassword -FullName "Shop POS Kiosk"
}

# 2. Configure Assigned Access with Edge in full-screen kiosk mode
# Set-AssignedAccess -UserName $KioskUser -AppUserModelId "Microsoft.MicrosoftEdge.Stable_8wekyb3d8bbwe!App"
Write-Host "Open Settings > Accounts > Other users > Set up a kiosk (Assigned access) and select '$KioskUser' with Microsoft Edge -> $PortalUrl"
