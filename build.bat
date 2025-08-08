@echo off
setlocal enabledelayedexpansion

where mvnd >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    set MAVEN=mvnd
) else (
    set MAVEN=mvn
)

if not exist "deps\speechd-java\.git" (
    git submodule update --init --recursive
)
if not exist "deps\tolk\.git" (
    git submodule update --init --recursive
)

if not exist lib mkdir lib

if not exist "lib\desktop-1.0.jar" (
    echo ERROR: lib\desktop-1.0.jar not found!
    echo Copy it from your Slay the Spire installation:
    echo   C:\Program Files ^(x86^)\Steam\steamapps\common\SlayTheSpire\desktop-1.0.jar
    exit /b 1
)

if not exist "lib\ModTheSpire.jar" (
    powershell -Command "Invoke-WebRequest -Uri 'https://github.com/kiooeht/ModTheSpire/releases/download/v3.6.3/ModTheSpire.zip' -OutFile 'ModTheSpire.zip'"
    powershell -Command "Expand-Archive -Path 'ModTheSpire.zip' -DestinationPath 'temp_mts' -Force"
    for /r "temp_mts" %%f in (ModTheSpire.jar) do (
        copy "%%f" "lib\ModTheSpire.jar" >nul
        goto :mts_done
    )
    :mts_done
    rmdir /S /Q temp_mts
    del ModTheSpire.zip
)

if not exist "lib\BaseMod.jar" (
    powershell -Command "Invoke-WebRequest -Uri 'https://github.com/daviscook477/BaseMod/releases/download/v5.5.0/BaseMod.jar' -OutFile 'lib\BaseMod.jar'"
)

cd deps\tolk\src\java
javac com\davykager\tolk\*.java
jar cf Tolk.jar com\davykager\tolk\*.class
cd ..\..\..\..
call %MAVEN% install:install-file ^
    -Dfile=deps\tolk\src\java\Tolk.jar ^
    -DgroupId=com.davykager.tolk ^
    -DartifactId=Tolk ^
    -Dversion=unknown ^
    -Dpackaging=jar

if not exist "src\main\resources\tolk\x86" (
    if not exist "src\main\resources\tolk" mkdir "src\main\resources\tolk"
    if not exist "src\main\resources\tolk\x86" mkdir "src\main\resources\tolk\x86"
    if not exist "src\main\resources\tolk\x64" mkdir "src\main\resources\tolk\x64"
    
    xcopy /Y "deps\tolk\libs\x86\*.dll" "src\main\resources\tolk\x86\"
    xcopy /Y "deps\tolk\libs\x64\*.dll" "src\main\resources\tolk\x64\"
)

if not exist temp_speechd mkdir temp_speechd
cd temp_speechd
echo package speechd.ssip; public class SSIPClient {} > SSIPClient.java
echo package speechd.ssip; public class SSIPException extends Exception {} > SSIPException.java
echo package speechd.ssip; public enum SSIPPriority { MESSAGE } > SSIPPriority.java
javac *.java
jar cf speechd.jar speechd\ssip\*.class
cd ..
call %MAVEN% install:install-file ^
    -Dfile=temp_speechd\speechd.jar ^
    -DgroupId=speechd ^
    -DartifactId=speechd ^
    -Dversion=unknown ^
    -Dpackaging=jar
rmdir /S /Q temp_speechd

call %MAVEN% clean package

