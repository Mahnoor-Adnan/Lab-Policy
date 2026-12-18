# ===== Set-ClientPolicy.ps1 =====
$PolicyVersion = "v1"
$Folder = "C:\ProgramData\CorpPolicy"
$Log    = "$Folder\policy.log"
New-Item -ItemType Directory -Path $Folder -Force | Out-Null
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

# ---- (a) Wallpaper ----
$wallUrl  = "https://raw.githubusercontent.com/Mahnoor-Adnan/Lab-Policy/main/wallpaper.jpg"
$wallPath = "$Folder\wallpaper.jpg"
Invoke-WebRequest -Uri $wallUrl -OutFile $wallPath -UseBasicParsing

Set-ItemProperty "HKCU:\Control Panel\Desktop" -Name WallpaperStyle -Value "10"
Set-ItemProperty "HKCU:\Control Panel\Desktop" -Name TileWallpaper  -Value "0"

if (-not ([System.Management.Automation.PSTypeName]'Wallpaper').Type) {
Add-Type @"
using System.Runtime.InteropServices;
public class Wallpaper {
  [DllImport("user32.dll", CharSet=CharSet.Auto)]
  public static extern int SystemParametersInfo(int a, int b, string c, int d);
}
"@
}
[Wallpaper]::SystemParametersInfo(20, 0, $wallPath, 3) | Out-Null

# ---- (b) Local user + groups ----
$pw = ConvertTo-SecureString "Lab@Admin#2026" -AsPlainText -Force
if (-not (Get-LocalUser -Name "LabAdmin" -ErrorAction SilentlyContinue)) {
    New-LocalUser -Name "LabAdmin" -Password $pw -FullName "Lab Admin" `
      -Description "Created by GitHub policy" -PasswordNeverExpires
}
Add-LocalGroupMember -Group "Administrators" -Member "LabAdmin" -ErrorAction SilentlyContinue
Add-LocalGroupMember -Group "Users"          -Member "LabAdmin" -ErrorAction SilentlyContinue

# ---- (c) Local account policies ----
net accounts /minpwlen:8 /maxpwage:60 /minpwage:1 /uniquepw:3 /lockoutthreshold:5 /lockoutduration:30 /lockoutwindow:30 | Out-Null

Add-Content $Log "$(Get-Date) - Policy $PolicyVersion applied"
