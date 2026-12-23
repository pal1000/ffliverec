@setlocal ENABLEDELAYEDEXPANSION
@set CRLF=^


@cd "%~dp0"
@set TITLE="%~1"
@IF /I NOT "%multifile%"=="y" TITLE %TITLE% -^> "%~2" 2>nul
@IF /I "%multifile%"=="y" TITLE %TITLE% -^> "%~dpn2\" 2>nul
@set c=ffmpeg -hide_banner
@IF /I "%multifile%"=="y" set c=%c% -y
@if not "%~3"=="" set c=%c% -referer "%~3"
@if not "%~4"=="" set c=%c% -user_agent "%~4"
@if not "%~5"=="" set c=%c% -headers "%~5"
@set c=%c% -i "%~1"

:trystream
@(IF EXIST "%~2" IF /I NOT "%multifile%"=="y" type nul >> "%~2") 2>nul || @(echo ERROR: File in use! && echo. && GOTO trystream)
@(IF EXIST "%~dpn2\lock" IF /I "%multifile%"=="y" for /f delims^= %%a IN ('type "%~dpn2\lock"') DO @type nul >> "%~dpn2\%%a") 2>nul || @(echo ERROR: File in use! && echo. && GOTO trystream)
@echo ---------------------
@echo Checking input stream
@echo ---------------------
@set streamtype=
@set format=mpegts
@for /f tokens^=*^ delims^= %%a IN ('%c% 2^>^&1') DO @(
echo %%a
for /f tokens^=2^ delims^=^] %%b IN ("%%a") DO @for /f tokens^=1^ delims^=^  %%c IN ("%%b") DO @(
IF "%%c"=="Opening" set streamtype=playlist
IF "%%c"=="URL" set streamtype=playlist
)
for /f tokens^=1^-3^ eol^= %%b IN ("%%a") DO @IF /I "%%b %%c %%d"=="Not detecting m3u8/hls" set streamtype=playlist
for /f tokens^=1^,3^ delims^=^,^  %%b IN ("%%a") DO @IF /I "%%b"=="input" if not defined streamtype (
@set streamtype=blob
@set format=%%c
)
)
@if "%streamtype%"=="playlist" set c=%c:~0,19% -allowed_extensions ALL -extension_picky 0%c:~19%
@if /I "%normalplaybackspeed%"=="y" if "%streamtype%"=="blob" set c=%c:~0,19% -re%c:~19%
@if not defined streamtype GOTO trystream
@echo ---------------------
@set codecs=-c copy -f mpegts
@if /I %format%==matroska set codecs=-c copy -f matroska
@echo %c% %codecs% %limitfrg% - ^> nul
@echo.
@IF /I NOT "%multifile%"=="y" call loop.cmd %c% -loglevel warning %codecs% -f mpegts - | @call splitrec.cmd "%~2"
@IF /I NOT "%multifile%"=="y" exit /B
@if EXIST "%~dpn2\" RD /S /Q "%~dpn2"
@MD "%~dpn2"
@cd "%~dpn2"
@set "frg="

:rec_f
@TITLE %TITLE% -^> "%~dpn2\_%~n2%frg%.ts" 2>nul
@echo _%~n2%frg%.ts > lock
@echo.
@echo -------------------------------------------------------------------------
@echo %c% %codecs% %limitfrg% "%~dpn2\_%~n2%frg%.ts"
@echo -------------------------------------------------------------------------
@%c% %codecs% %limitfrg% _%~n2%frg%.ts
@for %%a in (_%~n2%frg%.ts) do @IF %%~za GTR 0 (
@IF NOT DEFINED frg set frg=-1
@set /a frg+=1
)
@GOTO rec_f
