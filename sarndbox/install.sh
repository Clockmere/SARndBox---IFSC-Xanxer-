#!/bin/bash

echo "
================================================================================
 @@@@@          @@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@                            
 @@@@@          @@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@                            
 @@@@@          @@@@@      @@@@@ ,,,,,,,,,,,,,,,,,,,                            
 @@@@@          @@@@@      @@@@@ ,,,,,,,,,,,,,,,,,,,                            
 @@@@@          @@@@@      @@@@@ ,,,,, @@@@@@@@@@@@@  @@@@@@@@@@   @@@@@@@@@@@  
 @@@@@          @@@@@      @@@@@ ,,,,, @@@@@@@@@@@@@  @@@     @@@  @@@      @@@ 
 @@@@@          @@@@@      @@@@@ ,,,,, @@@@@          @@@     @@@  @@@@@@@@@@@  
 @@@@@          @@@@@      @@@@@ ,,,,, @@@@@          @@@@@@@@@    @@@   @@@@   
  @@@@@@@@@@@@@@@@@@       @@@@@ ,,,,, @@@@@          @@@          @@@     @@@  
     @@@@@@@@@@@@@         @@@@@ ,,,,, @@@@@          @@@          @@@      @@@ 

@@@@@@@@@@@@@@@@@@@@@@@@@@@@@ CAMPUS CAMPO MOURÃO @@@@@@@@@@@@@@@@@@@@@@@@@@@@@@

========================== PROJETO SARNDBOX UTFPR-CM ===========================
PROFESSORES: Maristela Mezzomo e André Kawamoto
INSTALADOR POR: Caio Miglioli

SARNDBOX, VRUI e KINECT POR: Oliver Kreylos (UCDavis)

SISTEMAS OPERACIONAIS SUPORTADOS:
 - Linux Mint Vera (21.1)
 - Linux Ubuntu Jammy Jellyfish (22.04)
================================================================================


Para instalar o SARNdbox em $HOME/src/SARNdbox, digite sua senha:"
sudo echo "Iniciando instalação..."

INSTALLER_DIR=`pwd`
rm -r $HOME/src

# Create src directory:
echo "Criando diretório de código fonte $HOME/src"
cd $HOME
mkdir src
cd src
CD_RESULT=$?

if [ $CD_RESULT -ne 0 ]; then
	echo "Não foi possível criar o diretório de código fonte $HOME/src. Por favor faça as mudanças necessárias e tente novamente."
	exit $CD_RESULT
fi

sudo apt update

##################################################
# Step 3: Install the Vrui VR Development Toolkit
##################################################

# Get prerequisite packages:
PREREQUISITE_PACKAGES="build-essential g++ libudev-dev libdbus-1-dev libusb-1.0-0-dev zlib1g-dev libssl-dev libpng-dev libjpeg-dev libtiff-dev libasound2-dev libspeex-dev libopenal-dev libv4l-dev libdc1394-25 libdc1394-dev libtheora-dev libbluetooth-dev libfreetype6-dev libxi-dev libxrandr-dev mesa-common-dev libgl1-mesa-dev libglu1-mesa-dev"
echo "Insira sua senha para baixar os pacotes pré-requisitos do VRUI:"
sudo apt-get install -f $PREREQUISITE_PACKAGES -y
INSTALL_RESULT=$?

if [ $INSTALL_RESULT -ne 0 ]; then
	echo "Não foi possível realizar o download dos pré-requisitos. Por favor faça as mudanças necessárias e tente novamente."
	exit $INSTALL_RESULT
fi

# Determine current Vrui version:
VRUI_VERSION=8.0
VRUI_RELEASE=002

# ~~~~~~~~~~~~~~~~ v
# Download and unpack Vrui tarball:
echo "Descompactando Vrui-$VRUI_VERSION-$VRUI_RELEASE em $HOME/src"
tar xfz $INSTALLER_DIR/Vrui-$VRUI_VERSION-$VRUI_RELEASE.tar.gz --directory $HOME/src/
# ~~~~~~~~~~~~~~~~ ^

# Set up Vrui's installation directory:
VRUI_INSTALLDIR=/usr/local
if [ $# -ge 1 ]; then
	VRUI_INSTALLDIR=$1
fi

# Check if make install requires sudo, i.e., install directory is not under user's home:
INSTALL_NEEDS_SUDO=1
[[ $VRUI_INSTALLDIR = $HOME* ]] && INSTALL_NEEDS_SUDO=0

# Check if make directory path needs Vrui-<version> shim:
VRUI_MAKEDIR=$VRUI_INSTALLDIR/share/Vrui-$VRUI_VERSION/make
[[ $VRUI_INSTALLDIR = *Vrui-$VRUI_VERSION* ]] && VRUI_MAKEDIR=$VRUI_INSTALLDIR/share/make 

# Determine the number of CPUs on the host computer:
NUM_CPUS=`cat /proc/cpuinfo | grep processor | wc -l`

# ~~~~~~~~~~~~~~~~ v
# Small fix
sed -i "s|#include <Vrui/Vislet.h>|#include <Vrui/Vislet.h>\\n#include <cstddef>|g" $HOME/src/Vrui-8.0-002/Vrui/Vislets/FrameRateViewer.h

cd $HOME/src/Vrui-$VRUI_VERSION-$VRUI_RELEASE

# Build Vrui:
echo "Compilando VRUI com $NUM_CPUS CPUs"
make -j$NUM_CPUS INSTALLDIR=$VRUI_INSTALLDIR
BUILD_RESULT=$?

if [ $BUILD_RESULT -ne 0 ]; then
	echo "Erro na compilação. Por favor faça as mudanças necessárias e tente novamente."
	exit $BUILD_RESULT
fi
# ~~~~~~~~~~~~~~~~ ^

# ~~~~~~~~~~~~~~~~ v
Install Vrui
cd $HOME/src/Vrui-$VRUI_VERSION-$VRUI_RELEASE

echo "Compilado com sucesso! Instalando o VRUI em $VRUI_INSTALLDIR."
if [ $INSTALL_NEEDS_SUDO -ne 0 ]; then
	echo "Por favor, insira sua senha para realizar a instalação do VRUI:"
	sudo make INSTALLDIR=$VRUI_INSTALLDIR install
else
	make INSTALLDIR=$VRUI_INSTALLDIR install
fi
INSTALL_RESULT=$?

if [ $INSTALL_RESULT -ne 0 ]; then
	echo "Não foi possível instalar o VRUI em $VRUI_INSTALLDIR. Por favor faça as mudanças necessárias e tente novamente."
	exit $INSTALL_RESULT
fi

# Install device permission rules
echo "Instalação do VRUI em $VRUI_INSTALLDIR realizada com sucesso! Instalando as permissões de dispositivo em /etc/udev/rules.d"
echo "Insira sua senha para realizar a instalação:"
sudo make INSTALLDIR=$VRUI_INSTALLDIR installudevrules
UDEVRULES_RESULT=$?
if [ $UDEVRULES_RESULT -ne 0 ]; then
	echo "Não foi possível instalar as permissões de dispositivo em /etc/udev/rules.d. Por favor faça as mudanças necessárias e tente novamente."
	exit $UDEVRULES_RESULT
fi
# ~~~~~~~~~~~~~~~~ ^

##################################################
# Step 4: Install the Kinect 3D Video Package
##################################################

# ~~~~~~~~~~~~~~~~ v
# Download and unpack kinect tarball:
echo "Descompactando Kinect-3.10.tar.gz em $HOME/src"
tar xfz $INSTALLER_DIR/Kinect-3.10.tar.gz --directory $HOME/src/
# ~~~~~~~~~~~~~~~~ ^

# ~~~~~~~~~~~~~~~~ v
cd $HOME/src/Kinect-3.10
make
sudo make install
sudo make installudevrules
sudo udevadm control --reload
sudo udevadm trigger --action=change
# ~~~~~~~~~~~~~~~~ ^

##################################################
# Step 5: Install the Augmented Reality Sandbox
##################################################

# ~~~~~~~~~~~~~~~~ v
# Download and unpack kinect tarball:
echo "Descompactando SARndbox-2.8.tar.gz em $HOME/src"
tar xfz $INSTALLER_DIR/SARndbox-2.8.tar.gz --directory $HOME/src/
# ~~~~~~~~~~~~~~~~ ^

# ~~~~~~~~~~~~~~~~ v
cd $HOME/src/SARndbox-2.8
make
# sudo cp -r $HOME/src/SARndbox-2.8/etc/SARndbox-2.8 /etc/SARndbox-2.8

EXECUTAVEIS=`ls $HOME/src/SARndbox-2.8/bin`
if [[ "$EXECUTAVEIS" = *"CalibrateProjector"* && "$EXECUTAVEIS" = *"SARndbox"* && "$EXECUTAVEIS" = *"SARndboxClient"* ]]; then
    echo "Instalação do SARndbox concluída com sucesso!"
else
    echo "A instalação do SARndbox falhou. Por favor faça as mudanças necessárias e tente novamente."
	exit 1
fi
# ~~~~~~~~~~~~~~~~ ^

# ~~~~~~~~~~~~~~~~ v
echo "Criando atalhos de inicialização, digite sua senha caso necessário:"
sudo ln -s $HOME/src/SARndbox-2.8/bin/SARndbox /usr/local/bin/sarndbox

sudo mkdir /usr/local/sarndbox
sudo cp $INSTALLER_DIR/files/sarndbox.png /usr/local/sarndbox/sarndbox.png
sudo cp $INSTALLER_DIR/files/sarndbox.desktop /usr/share/applications/sarndbox.desktop
sudo chown root.root /usr/share/applications/sarndbox.desktop
# ~~~~~~~~~~~~~~~~ ^

echo "================================================================================"
echo "Instalação realizada com sucesso!"
echo "Leia o arquivo LEIA-ME.txt para instruções de como configurar seu dispositivo."
echo "Para testar o funcionamento do programa agora, insira um dispositivo kinect e digite o comando 'sarndbox' no terminal."
sleep 2
##################################################
