mkdir -p ~/Desktop/tempAdmin/Wrapper/Root/Applications/MakeMeAdmin.app/Contents
mkdir -p ~/Desktop/tempAdmin/Wrapper/Scripts
cat << 'EOF' > ~/Desktop/tempAdmin/Wrapper/Root/Applications/MakeMeAdmin.app/Contents/Info.plist
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://apple.com">
<plist version="1.0">
<dict>
    <key>CFBundleIdentifier</key>
    <string>com.jbs4bmx.tempadmin</string>
    <key>CFBundleName</key>
    <string>MakeMeAdmin</string>
    <key>CFBundleVersion</key>
    <string>1.1.3</string>
    <key>CFBundleShortVersionString</key>
    <string>1.1.3</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
	<key>CFBundleIconFile</key>
	<string>AppIcon</string>
	<key>CFBundleIconName</key>
	<string>AppIcon</string>
	<key>LSMinimumSystemVersion</key>
	<string>14.0</string>
</dict>
</plist>
EOF
sed -i '' 's/\r$//' ~/Desktop/tempAdmin/Wrapper/Scripts/postinstall
chmod +x ~/Desktop/tempAdmin/Wrapper/Scripts/postinstall
pkgbuild --root ~/Desktop/tempAdmin/Wrapper/root --scripts ~/Desktop/tempAdmin/Wrapper/Scripts --identifier "com.jbs4bmx.tempadmin" --version "1.1.3" ~/Desktop/MakeMeAdmin_1.1.3.pkg
