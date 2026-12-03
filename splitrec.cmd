:rec_l
@TITLE %TITLE% -^> "%~dpn1%frg%.ts" 2>nul
@rem Single file duration must not exceed 26h30m or else duration metadata becomes corrupt.
@IF NOT DEFINED limitfrg set limitfrg=-t 94800
@ffmpeg -hide_banner -y -i - -c copy %limitfrg% "%~dpn1%frg%.ts"
@for %%a in ("%~dpn1%frg%.ts") do @IF %%~za GTR 0 (
@if "%frg%"=="" set frg=-1
@set /a frg+=1
)
@set "ERRORLEVEL="
@ping -n 10 127.0.0.1 >nul 2>&1
@GOTO rec_l
