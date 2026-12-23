@setlocal enabledelayedexpansion
@cd /d "%~dp0"
@set tracks=0
@set track=0
@set "HTTP_PROXY="
@cls
@echo Lissting tracks in "%~1"...
@echo.
@IF EXIST "%~1" for /f delims^= %%a IN ('type "%~1"') DO @for /f tokens^=1^,2^,*^ delims^=^:^,^= %%b IN ("%%a") DO @(
@set line=%%a
@if /I "%%b"=="#EXTINF" set /a tracks+=1
@if /I "%%b"=="#EXTINF" set referer[!tracks!]=""
@if /I "%%b"=="#EXTINF" set UA[!tracks!]=""
@if /I "%%b"=="#EXTINF" set MRL[!tracks!]=""
@if /I "%%b"=="#EXTINF" set proxies[!tracks!]=""
@if /I "%%b"=="#EXTINF" set headers[!tracks!]=""
@if /I "%%b"=="#EXTINF" set label[!tracks!]=!tracks!.%%d
@if /I "%%b"=="#EXTVLCOPT" if /I "%%c"=="http-referrer" set referer[!tracks!]="%%~d"
@if /I "%%b"=="#EXTVLCOPT" if /I "%%c"=="http-referer" set referer[!tracks!]="%%~d"
@if /I "%%b"=="#EXTVLCOPT" if /I "%%c"=="http-ua" set UA[!tracks!]="%%~d"
@if /I "%%b"=="#EXTVLCOPT" if /I "%%c"=="http-user-agent" set UA[!tracks!]="%%~d"
@if /I "%%b"=="#EXTVLCOPT" if /I "%%c"=="http-header" set headers[!tracks!]="%%~d"
@if /I "%%b"=="#EXTVLCOPT" if /I "%%c"=="http-headers" set headers[!tracks!]="%%~d"
@if /I "%%b"=="#HTTP_PROXY" set proxies[!tracks!]=%%c:%%d
@if /I "%%b"=="#EXTVLCOPT" if /I "%%c"=="http-proxy" set proxies[!tracks!]="%%~d"
@if NOT "!line:~0,1!"=="#" if NOT "!line:~0,1!"==";" set MRL[!tracks!]="%%~a"
)
@IF %tracks% GTR 0 for /L %%a IN (1,1,%tracks%) DO @IF NOT !MRL[%%a]!=="" echo !label[%%a]!
@IF %tracks% GTR 0 echo.
@set /p track=Select track to record:
@echo.
@set sufix=
@set /p sufix=Record sufix (if needing to keep old record from same playlist):
@echo.
@set /p normalplaybackspeed=Use normal playback speed (y/n):
@echo.
@set "multifile="
@IF EXIST multifile.ini IF %track% GTR 0 IF %track% LEQ %tracks% IF NOT !MRL[%track%]!=="" for /f delims^= %%a IN ('type multifile.ini') DO @for /f %%b IN ('echo !MRL[%track%]! ^| find "%%a" 2^>nul') DO @(
@echo Switching to multifile mode per configuration rule %%a in mutifile.ini...
@set multifile=y
@pause
)
@IF NOT DEFINED multifile set /p multifile=Create new file everytime recording restarts (y/n):
@IF %track% GTR 0 IF %track% LEQ %tracks% IF NOT !MRL[%track%]!=="" IF NOT !proxies[%track%]!=="" set HTTP_PROXY=!proxies[%track%]!
@IF %track% GTR 0 IF %track% LEQ %tracks% IF NOT !MRL[%track%]!=="" set MRL=!MRL[%track%]:~1,-1!
@IF %track% GTR 0 IF %track% LEQ %tracks% IF NOT !MRL[%track%]!=="" IF EXIST "%~dp0config.cmd" call "%~dp0config.cmd"
@IF NOT DEFINED outputfolder set outputfolder=%USERPROFILE%\Videos
@rem Single file duration must not exceed 26h30m or else duration metadata becomes corrupt.
@IF NOT DEFINED limitfrg set limitfrg=-t 94800
@IF %track% GTR 0 IF %track% LEQ %tracks% IF NOT !MRL[%track%]!=="" start record.cmd !MRL[%track%]! "%outputfolder%\%~n1%sufix%.ts" !referer[%track%]! !UA[%track%]! !headers[%track%]!
