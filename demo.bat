@echo off
chcp 65001 >nul
cls
echo.
echo ╔═══════════════════════════════════════════════════════════════╗
echo ║                                                               ║
echo ║    TEA - Tiny Encryption Algorithm CLI Utility               ║
echo ║    Интерактивная демонстрация                                ║
echo ║                                                               ║
echo ╚═══════════════════════════════════════════════════════════════╝
echo.

REM Проверка наличия tea.exe
if not exist tea.exe (
    echo [ОШИБКА] tea.exe не найден!
    echo.
    echo Сначала скомпилируйте программу:
    echo   • Запустите: build.bat
    echo   • Или: make
    echo.
    pause
    exit /b 1
)

echo [✓] Программа tea.exe найдена
echo.
echo ───────────────────────────────────────────────────────────────
echo  ДЕМОНСТРАЦИЯ РАБОТЫ
echo ───────────────────────────────────────────────────────────────
echo.

:MENU
echo Выберите действие:
echo.
echo   1. Зашифровать файл
echo   2. Расшифровать файл
echo   3. Запустить автоматический тест
echo   4. Показать справку
echo   5. Выход
echo.
set /p choice="Ваш выбор (1-5): "

if "%choice%"=="1" goto ENCRYPT
if "%choice%"=="2" goto DECRYPT
if "%choice%"=="3" goto AUTOTEST
if "%choice%"=="4" goto HELP
if "%choice%"=="5" goto END

echo.
echo Неверный выбор! Попробуйте снова.
echo.
goto MENU

:ENCRYPT
echo.
echo ───────────────────────────────────────────────────────────────
echo  ШИФРОВАНИЕ ФАЙЛА
echo ───────────────────────────────────────────────────────────────
echo.
set /p infile="Введите имя входного файла: "
if not exist "%infile%" (
    echo ОШИБКА: Файл '%infile%' не найден!
    echo.
    pause
    cls
    goto MENU
)
set /p outfile="Введите имя выходного файла (например, encrypted.tea): "
echo.
tea.exe -e "%infile%" "%outfile%"
echo.
if exist "%outfile%" (
    echo [✓] Файл успешно зашифрован: %outfile%
) else (
    echo [✗] Ошибка при шифровании!
)
echo.
pause
cls
goto MENU

:DECRYPT
echo.
echo ───────────────────────────────────────────────────────────────
echo  ДЕШИФРОВАНИЕ ФАЙЛА
echo ───────────────────────────────────────────────────────────────
echo.
set /p infile="Введите имя зашифрованного файла: "
if not exist "%infile%" (
    echo ОШИБКА: Файл '%infile%' не найден!
    echo.
    pause
    cls
    goto MENU
)
set /p outfile="Введите имя выходного файла: "
echo.
tea.exe -d "%infile%" "%outfile%"
echo.
if exist "%outfile%" (
    echo [✓] Файл успешно расшифрован: %outfile%
) else (
    echo [✗] Ошибка при дешифровании!
)
echo.
pause
cls
goto MENU

:AUTOTEST
echo.
echo ───────────────────────────────────────────────────────────────
echo  АВТОМАТИЧЕСКИЙ ТЕСТ
echo ───────────────────────────────────────────────────────────────
echo.
if exist test.bat (
    call test.bat
) else (
    echo ОШИБКА: Файл test.bat не найден!
    pause
)
cls
goto MENU

:HELP
echo.
echo ───────────────────────────────────────────────────────────────
echo  СПРАВКА
echo ───────────────────────────────────────────────────────────────
echo.
tea.exe
echo.
echo Дополнительная информация:
echo   • README.md - Подробная документация
echo   • USAGE_RU.txt - Краткое руководство на русском
echo.
echo Примеры использования:
echo   tea.exe -e document.txt document.tea
echo   tea.exe -d document.tea document_decrypted.txt
echo.
echo Особенности:
echo   • Размер блока: 64 бита (8 байт)
echo   • Размер ключа: 128 бит (16 байт)
echo   • Режим работы: CBC с случайным IV
echo   • Padding: PKCS#7
echo.
pause
cls
goto MENU

:END
echo.
echo ╔═══════════════════════════════════════════════════════════════╗
echo ║            Спасибо за использование TEA Utility!             ║
echo ╚═══════════════════════════════════════════════════════════════╝
echo.
exit /b 0

