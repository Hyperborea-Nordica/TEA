# Makefile for TEA Encryption Utility
# Компиляция для Windows

CC = gcc
CFLAGS = -Wall -Wextra -O2 -std=c99
TARGET = tea.exe
SOURCE = TEA.C

# Цель по умолчанию
all: $(TARGET)

# Компиляция программы
$(TARGET): $(SOURCE)
	@echo Компиляция TEA Encryption Utility...
	$(CC) $(CFLAGS) -o $(TARGET) $(SOURCE)
	@echo Готово! Исполняемый файл: $(TARGET)

# Очистка скомпилированных файлов
clean:
	@echo Очистка...
	@if exist $(TARGET) del $(TARGET)
	@if exist *.o del *.o
	@echo Очистка завершена.

# Тестирование
test: $(TARGET)
	@echo Создание тестового файла...
	@echo Это тестовый файл для проверки шифрования TEA > test_input.txt
	@echo Tiny Encryption Algorithm работает! >> test_input.txt
	@echo ================================== >> test_input.txt
	@echo Тест русских символов: Привет, мир! >> test_input.txt
	@echo.
	@echo Тестовый файл создан: test_input.txt
	@echo.
	@echo Запустите команды для тестирования:
	@echo   1. tea.exe -e test_input.txt test_encrypted.tea
	@echo   2. tea.exe -d test_encrypted.tea test_decrypted.txt
	@echo   3. fc test_input.txt test_decrypted.txt

# Справка
help:
	@echo Makefile для TEA Encryption Utility
	@echo.
	@echo Доступные цели:
	@echo   make          - Компиляция программы
	@echo   make all      - Компиляция программы (то же что make)
	@echo   make clean    - Удаление скомпилированных файлов
	@echo   make test     - Создание тестового файла
	@echo   make help     - Показать эту справку

.PHONY: all clean test help

