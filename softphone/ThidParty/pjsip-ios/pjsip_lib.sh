#!/bin/sh


#rm -d include
#rm -d lib

#mkdir Frameworks
#cd Frameworks
mkdir lib
#cd ..



#openH264
cp -R /Users/stas/FFMPEG/build/openh264/include ./ |
cp  /Users/stas/FFMPEG/build/openh264/lib/* ./lib |
#openssl
cp -R /Users/stas/FFMPEG/build/openssl/include ./ |
cp /Users/stas/FFMPEG/build/openssl/lib/* ./lib |
#opus
#cp -R /Users/stas/FFMPEG/build/pjproject/src/third_party/opus/include ./ |
#cp /Users/stas/FFMPEG/build/pjproject/src/third_party/opus/lib/* ./lib |
cp -R /Users/stas/FFMPEG/build/opus/dependencies/include ./ |
cp /Users/stas/FFMPEG/build/opus/dependencies/lib/* ./lib |
#ffmpeg
#cp -R /Users/stas/FFMPEG/build/FFmpeg-iOS/include ./ |
#cp /Users/stas/FFMPEG/build/FFmpeg-iOS/lib/* ./lib |


#include
cp -R /Users/stas/FFMPEG/build/pjproject/src/pjsip/include ./  |
cp -R /Users/stas/FFMPEG/build/pjproject/src/pjnath/include  ./  |
cp -R /Users/stas/FFMPEG/build/pjproject/src/pjmedia/include  ./  |
cp -R /Users/stas/FFMPEG/build/pjproject/src/pjlib-util/include  ./  |
cp -R /Users/stas/FFMPEG/build/pjproject/src/pjlib/include  ./ |
#lib
cp /Users/stas/FFMPEG/build/pjproject/src/third_party/lib/* ./lib |
cp /Users/stas/FFMPEG/build/pjproject/src/pjsip/lib/* ./lib  |
cp /Users/stas/FFMPEG/build/pjproject/src/pjnath/lib/*  ./lib  |
cp /Users/stas/FFMPEG/build/pjproject/src/pjmedia/lib/*  ./lib  |
cp /Users/stas/FFMPEG/build/pjproject/src/pjlib-util/lib/*  ./lib  |
cp /Users/stas/FFMPEG/build/pjproject/src/pjlib/lib/*  ./lib

cp -R ~/Frameworks-Add/include/add ./include/add |
cp -R ~/Frameworks-Add/lib/add ./lib/add |

echo "Everything done! "
