# Quick Test Script for TEA Encryption Utility
# PowerShell version

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  TEA Encryption Utility - Quick Test  " -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Check if tea.exe exists
if (-not (Test-Path "tea.exe")) {
    Write-Host "[ERROR] tea.exe not found!" -ForegroundColor Red
    Write-Host "Please compile first: build.bat or make" -ForegroundColor Yellow
    exit 1
}

Write-Host "[OK] tea.exe found" -ForegroundColor Green
Write-Host ""

# Check if test file exists
if (-not (Test-Path "test_input.txt")) {
    Write-Host "Creating test file..." -ForegroundColor Yellow
    @"
Это тестовый файл для TEA шифрования!
Tiny Encryption Algorithm из книги Брюса Шнайера
=====================================================
Строка с русским текстом: Привет, мир!
Цифры: 0123456789
English text: The quick brown fox jumps over the lazy dog.
"@ | Out-File -FilePath "test_input.txt" -Encoding UTF8
    Write-Host "[OK] Test file created" -ForegroundColor Green
}

Write-Host "Original file content:" -ForegroundColor Cyan
Get-Content "test_input.txt"
Write-Host ""
Write-Host "File size: $((Get-Item test_input.txt).Length) bytes" -ForegroundColor Gray
Write-Host ""

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Step 1: Encryption" -ForegroundColor Yellow
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Password for test: test123" -ForegroundColor Gray
Write-Host ""

# Encrypt
$password = "test123"
$password | .\tea.exe -e test_input.txt test_encrypted.tea

Write-Host ""

if (Test-Path "test_encrypted.tea") {
    Write-Host "[OK] File encrypted successfully!" -ForegroundColor Green
    Write-Host "Encrypted file size: $((Get-Item test_encrypted.tea).Length) bytes" -ForegroundColor Gray
} else {
    Write-Host "[ERROR] Encryption failed!" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Step 2: Decryption" -ForegroundColor Yellow
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Password for test: test123" -ForegroundColor Gray
Write-Host ""

# Decrypt
$password | .\tea.exe -d test_encrypted.tea test_decrypted.txt

Write-Host ""

if (Test-Path "test_decrypted.txt") {
    Write-Host "[OK] File decrypted successfully!" -ForegroundColor Green
    Write-Host "Decrypted file size: $((Get-Item test_decrypted.txt).Length) bytes" -ForegroundColor Gray
} else {
    Write-Host "[ERROR] Decryption failed!" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Step 3: Verification" -ForegroundColor Yellow
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Compare files
$original = Get-Content "test_input.txt" -Raw
$decrypted = Get-Content "test_decrypted.txt" -Raw

if ($original -eq $decrypted) {
    Write-Host "[SUCCESS] Files are identical!" -ForegroundColor Green
    Write-Host "[SUCCESS] Encryption and decryption work correctly!" -ForegroundColor Green
} else {
    Write-Host "[ERROR] Files differ!" -ForegroundColor Red
    Write-Host "Original length: $($original.Length)" -ForegroundColor Gray
    Write-Host "Decrypted length: $($decrypted.Length)" -ForegroundColor Gray
}

Write-Host ""
Write-Host "Decrypted content:" -ForegroundColor Cyan
Get-Content "test_decrypted.txt"

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Test completed!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

Write-Host "Generated files:" -ForegroundColor Gray
Get-ChildItem test_*.* | Format-Table Name, Length, LastWriteTime -AutoSize

Write-Host ""

