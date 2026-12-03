@echo off
setlocal
cd /d "%~dp0"
rem Igual ao ..\make_wannabe.bat do professor, mas usa o DE0_CV.qsf desta pasta.
set QUARTUS_PATH=c:\altera\13.0sp1\quartus\bin64\
rem Se o Quartus nao estiver no caminho acima, procura nas pastas comuns
if not exist "%QUARTUS_PATH%quartus_sh.exe" (
  for /d %%D in (C:\intelFPGA_lite\* C:\intelFPGA\* C:\altera_lite\* C:\altera\*) do (
    if exist "%%D\quartus\bin64\quartus_sh.exe" set "QUARTUS_PATH=%%D\quartus\bin64\"
  )
)
set FAMILY="Cyclone V"
set PART=5CEBA4F23C7
set BOARDFILE=DE0_CV.qsf
set SRCS="*.sv *.v"
set QUARTUS_ARGS=

if exist project.qsf del project.qsf
if exist project.qpf del project.qpf

"%QUARTUS_PATH%quartus_sh.exe" %QUARTUS_ARGS% --prepare -f %FAMILY% -t top project
if  errorlevel 1 goto ERROR
type %BOARDFILE% >> project.qsf

"%QUARTUS_PATH%quartus_map.exe" %QUARTUS_ARGS% --read_settings_files=on --source=%SRCS% project
if  errorlevel 1 goto ERROR

"%QUARTUS_PATH%quartus_fit.exe" %QUARTUS_ARGS% --part=%PART% --effort=fast --one_fit_attempt=on --read_settings_files=on project
if  errorlevel 1 goto ERROR

"%QUARTUS_PATH%quartus_asm.exe" %QUARTUS_ARGS% project
if  errorlevel 1 goto ERROR

"%QUARTUS_PATH%quartus_sta.exe" %QUARTUS_ARGS% project
if  errorlevel 1 goto ERROR

"%QUARTUS_PATH%quartus_pgm.exe" --no_banner --mode=jtag -o "P;project.sof"
if  errorlevel 1 goto ERROR

@echo SUCCESSFUL
goto EOF

:ERROR
echo FAILED!
exit /b 1

:EOF
