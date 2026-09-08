# ==============================================================================
# AUTOMATED XMRIG SETUP & LAUNCHER (PowerShell - Command Line Args)
# ==============================================================================

# 1. MINTA HAK AKSES ADMINISTRATOR
if (-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host "[!] Meminta akses Administrator..." -ForegroundColor Yellow
    Start-Process powershell -Verb RunAs -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`""
    exit
}

# 2. VARIABEL KONFIGURASI
$installDir  = "C:\xmrig"
$repoBaseUrl = "https://raw.githubusercontent.com/mirza2839/cdn/main"
$xmrigExe    = "xmrig-notls.exe"
$sysFile     = "WinRing0x64.sys"

Write-Host "=== PERSIAPAN MINING XMRIG (CLI Mode) ===" -ForegroundColor Green

# 3. BUAT DIREKTORI DAN KECUALIKAN DARI WINDOWS DEFENDER
if (-not (Test-Path -Path $installDir)) {
    New-Item -ItemType Directory -Path $installDir | Out-Null
    Write-Host "[+] Folder $installDir berhasil dibuat." -ForegroundColor Cyan
}

Write-Host "[+] Menambahkan pengecualian Windows Defender..." -ForegroundColor Cyan
Add-MpPreference -ExclusionPath $installDir -ErrorAction SilentlyContinue

# Mengatur agar error/interupsi langsung memicu blok catch
$ErrorActionPreference = "Stop"

# 4. BLOK TRY-CATCH UNTUK UNDUHAN DAN PENANGANAN CTRL+C
try {
    Write-Host "[+] Mendownload $xmrigExe dari mirza2839/cdn..." -ForegroundColor Cyan
    Invoke-WebRequest -Uri "$repoBaseUrl/$xmrigExe" -OutFile "$installDir\$xmrigExe"
    
    Write-Host "[+] Mendownload $sysFile dari mirza2839/cdn..." -ForegroundColor Cyan
    Invoke-WebRequest -Uri "$repoBaseUrl/$sysFile" -OutFile "$installDir\$sysFile"

    # 5. JALANKAN XMRIG DENGAN ARGUMEN COMMAND LINE
    Write-Host "[+] Persiapan Selesai! Memulai XMRig..." -ForegroundColor Green
    Set-Location -Path $installDir
    
    # Kumpulan argumen command line
    $xmrigArgs = "-o pool.supportxmr.com:443 -u 48Cdv8BajGJJrgA4aFnQU64sugzQWzqKwLMMuKdjZdFvNAXF3P2WabWKjsfV3YMsb4BAaDDn5dYzea7HuyQ9RDvhAZQnNCx -k --tls -p abud"
    
    Start-Process -FilePath "$installDir\$xmrigExe" -ArgumentList $xmrigArgs -WorkingDirectory $installDir
}
catch {
    # BLOK INI AKAN DIEKSEKUSI JIKA DIBATALKAN (CTRL+C) ATAU GAGAL DOWNLOAD
    Write-Host "`n[!] Instalasi diinterupsi atau terjadi error! Membersihkan file yang diunduh..." -ForegroundColor Yellow
    
    # Hapus file jika sudah terlanjur terunduh
    if (Test-Path "$installDir\$xmrigExe") { Remove-Item "$installDir\$xmrigExe" -Force -ErrorAction SilentlyContinue }
    if (Test-Path "$installDir\$sysFile") { Remove-Item "$installDir\$sysFile" -Force -ErrorAction SilentlyContinue }
    
    Write-Host "Pembersihan selesai. Keluar dari script." -ForegroundColor Red
    exit
}
