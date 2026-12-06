@echo off
setlocal
cd /d "%~dp0\.."
set "TEST_CLASSES=%TEMP%\ShiftoraTests_%RANDOM%"
mkdir "%TEST_CLASSES%"
javac -encoding UTF-8 -d "%TEST_CLASSES%" app\src\main\java\com\gursoft\shiftora\AlarmRules.java tests\AlarmRulesTest.java
if errorlevel 1 exit /b 1
java -cp "%TEST_CLASSES%" com.gursoft.shiftora.AlarmRulesTest
set "RESULT=%ERRORLEVEL%"
rmdir /s /q "%TEST_CLASSES%"
exit /b %RESULT%
