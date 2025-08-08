#!/bin/bash

set -e

if command -v mvnd &> /dev/null; then
    MAVEN="mvnd"
else
    MAVEN="mvn"
fi

if [ ! -d "deps/speechd-java/.git" ] || [ ! -d "deps/tolk/.git" ]; then
    git submodule update --init --recursive
fi

mkdir -p lib

if [ ! -f "lib/desktop-1.0.jar" ]; then
    echo "ERROR: lib/desktop-1.0.jar not found!"
    echo "Copy it from your Slay the Spire installation:"
    echo "  ~/.steam/steam/steamapps/common/SlayTheSpire/desktop-1.0.jar"
    exit 1
fi

if [ ! -f "lib/ModTheSpire.jar" ]; then
    curl -L "https://github.com/kiooeht/ModTheSpire/releases/download/v3.6.3/ModTheSpire.zip" -o ModTheSpire.zip
    unzip -j ModTheSpire.zip "ModTheSpire.jar" -d lib/
    rm ModTheSpire.zip
fi

if [ ! -f "lib/BaseMod.jar" ]; then
    curl -L "https://github.com/daviscook477/BaseMod/releases/download/v5.5.0/BaseMod.jar" -o lib/BaseMod.jar
fi

if [[ "$OSTYPE" == "linux-gnu"* ]]; then
    cd deps/speechd-java
    ant clean jar
    cd ../..
    $MAVEN install:install-file \
        -Dfile=deps/speechd-java/lib/speechd.jar \
        -DgroupId=speechd \
        -DartifactId=speechd \
        -Dversion=unknown \
        -Dpackaging=jar
fi

cd deps/tolk/src/java
javac com/davykager/tolk/*.java
jar cf Tolk.jar com/davykager/tolk/*.class
cd ../../../..
$MAVEN install:install-file \
    -Dfile=deps/tolk/src/java/Tolk.jar \
    -DgroupId=com.davykager.tolk \
    -DartifactId=Tolk \
    -Dversion=unknown \
    -Dpackaging=jar

$MAVEN clean package
