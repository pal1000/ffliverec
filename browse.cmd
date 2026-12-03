@setlocal enabledelayedexpansion
@set bfld=""
@IF EXIST "%~1" set  bfld="%~1"

:browse-menu
@cls
@TITLE Browsing HLS playlists in %bfld%
@set choice=
@set playlists=0
@echo 0.Exit
@IF EXIST %bfld% for /R  %bfld% %%a IN (*.m3u, *.m3u8, *.hls) DO @(
@set /a playlists+=1
@echo !playlists!."%%~a"
@set playlists[!playlists!]=="%%~a"
)
@IF %playlists% EQU 0 echo ^>%playlists%. Set folder to scan for playlists
@IF %playlists% GTR 0 echo ^>%playlists%. Change folder to scan for playlists or refresh current folder
@echo.
@set /p choice=Enter choice:
@echo.
@if "%choice%"=="" GOTO browse-menu
@if %choice% EQU 0 exit /b
@if %choice% GTR 0 if %choice% LEQ %playlists% call "%~dp0m3u2ffmpeg.cmd" !playlists[%choice%]!
@if %choice% GTR %playlists% set /p bfld=Enter folder path to browse for playlists (subfolders included):
@if %choice% GTR %playlists% echo.
@if %choice% GTR 0 GOTO browse-menu
