@echo off
REM Скрипт компиляции TEA Encryption Utility для Windows

echo ========================================
echo   Компиляция TEA Encryption Utility
echo ========================================
echo.

REM Проверка наличия GCC
where gcc >nul 2>nul
if %ERRORLEVEL% EQU 0 (
    echo Обнаружен GCC компилятор
    echo Компиляция с помощью GCC...
    gcc -Wall -Wextra -O2 -std=c99 -o tea.exe TEA.C
    if %ERRORLEVEL% EQU 0 (
        echo.
        echo Успешно! Создан файл: tea.exe
        echo.
        echo Использование:
        echo   tea.exe -e input.txt encrypted.tea
        echo   tea.exe -d encrypted.tea decrypted.txt
        goto :end
    ) else (
        echo Ошибка компиляции!
        goto :error
    )
)

REM Проверка наличия Visual Studio CL
where cl >nul 2>nul
if %ERRORLEVEL% EQU 0 (
    echo Обнаружен Microsoft Visual C++ компилятор
    echo Компиляция с помощью CL...
    cl /W4 /O2 /Fe:tea.exe TEA.C
    if %ERRORLEVEL% EQU 0 (
        echo.
        echo Успешно! Создан файл: tea.exe
        echo.
        echo Использование:
        echo   tea.exe -e input.txt encrypted.tea
        echo   tea.exe -d encrypted.tea decrypted.txt
        goto :end
    ) else (
        echo Ошибка компиляции!
        goto :error
    )
)

REM Компилятор не найден
echo ОШИБКА: Компилятор не найден!
echo.
echo Пожалуйста, установите один из:
echo   1. MinGW-w64 (GCC для Windows)
echo   2. Microsoft Visual Studio (включает CL)
echo.
echo Для MinGW-w64:
echo   https://www.mingw-w64.org/
echo.
echo Для Visual Studio:
echo   https://visualstudio.microsoft.com/
echo.
goto :error

:error
exit /b 1

:end
echo.
pause

