@echo off
chcp 65001 >nul
echo ========================================
echo   Тестирование TEA Encryption Utility
echo ========================================
echo.

REM Проверка наличия tea.exe
if not exist tea.exe (
    echo ОШИБКА: tea.exe не найден!
    echo Сначала скомпилируйте программу: make или build.bat
    pause
    exit /b 1
)

REM Проверка наличия тестового файла
if not exist test_input.txt (
    echo Создание тестового файла...
    echo Это тестовый файл для TEA шифрования! > test_input.txt
    echo Tiny Encryption Algorithm из книги Брюса Шнайера >> test_input.txt
    echo ===================================================== >> test_input.txt
    echo Строка с русским текстом: Привет, мир! >> test_input.txt
    echo. >> test_input.txt
)

echo Исходный файл:
type test_input.txt
echo.
echo ========================================
echo.

echo Шаг 1: Шифрование файла
echo Пароль для теста: test123
echo.
echo test123| tea.exe -e test_input.txt test_encrypted.tea
echo.

if not exist test_encrypted.tea (
    echo ОШИБКА: Файл не зашифрован!
    pause
    exit /b 1
)

echo Зашифрованный файл создан: test_encrypted.tea
dir test_encrypted.tea | find "test_encrypted.tea"
echo.
echo ========================================
echo.

echo Шаг 2: Дешифрование файла
echo Пароль для теста: test123
echo.
echo test123| tea.exe -d test_encrypted.tea test_decrypted.txt
echo.

if not exist test_decrypted.txt (
    echo ОШИБКА: Файл не расшифрован!
    pause
    exit /b 1
)

echo ========================================
echo.
echo Шаг 3: Сравнение файлов
echo.

fc /b test_input.txt test_decrypted.txt >nul
if %ERRORLEVEL% EQU 0 (
    echo ✓ УСПЕХ! Файлы идентичны!
    echo ✓ Шифрование и дешифрование работают корректно!
) else (
    echo ✗ ОШИБКА! Файлы различаются!
    echo ✗ Расшифрованный файл не совпадает с исходным!
    fc test_input.txt test_decrypted.txt
)

echo.
echo ========================================
echo.
echo Расшифрованное содержимое:
type test_decrypted.txt
echo.
echo ========================================
echo.
echo Тест завершён!
echo.
echo Файлы:
dir test_*.* | find "test_"
echo.
pause

