@echo off
echo ====================================
echo ShopLite - Flutter App Setup
echo ====================================
echo.

echo [1/4] Cleaning previous builds...
call flutter clean
echo.

echo [2/4] Getting dependencies...
call flutter pub get
echo.

echo [3/4] Generating code files...
call flutter pub run build_runner build --delete-conflicting-outputs
echo.

echo [4/4] Running analysis...
call flutter analyze
echo.

echo ====================================
echo Setup Complete!
echo ====================================
echo.
echo To run the app:
echo   flutter run
echo.
echo To run tests:
echo   flutter test
echo.
echo Demo credentials:
echo   Username: emilys
echo   Password: emilyspass
echo.
pause

