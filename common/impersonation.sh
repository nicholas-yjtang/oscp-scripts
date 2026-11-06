#!/bin/bash
SCRIPTDIR=$(dirname "${BASH_SOURCE[0]}")

compile_sharpimpersonation() {
    local url="https://github.com/nicholas-yjtang/SharpImpersonation/archive/refs/heads/main.zip"
    download_git_mainzip "$url" "SharpImpersonation"
    sed -E -i SharpImpersonation/SharpImpersonation/SharpImpersonation.csproj -e 's/v4\.0/v4\.8/g'
    local msbuild_platform="Any CPU"
    #local msbuild_configuration="Debug"
    local msbuild_additional_options+=" /p:PlatformTarget=x64"
    build_windows_msbuild "SharpImpersonation"
    unzip -o "$target_build_dir.zip"
    generate_windows_download "$target_build_dir/SharpImpersonation.exe" "SharpImpersonation.exe"
}

compile_sharptoken() {
    local url="https://github.com/BeichenDream/SharpToken/archive/refs/heads/main.zip"
    download_git_mainzip "$url" "SharpToken"
    sed -E -i SharpToken/SharpToken.csproj -e 's/v2\.0/v4\.8/g'
    local msbuild_platform="Any CPU"
    build_dotnet "SharpToken"
    unzip -o "$target_build_dir.zip"
    generate_windows_download "$target_build_dir/SharpToken.exe" "SharpToken.exe"
}


download_tokenvator() {
    local url="https://github.com/0xbadjuju/Tokenvator/releases/download/3.0.1/Tokenvator.exe"
    wget -q -O "Tokenvator.exe" "$url"
    generate_windows_download "Tokenvator.exe" "Tokenvator.exe"
}

compile_tokenvator() {
    #local url="https://github.com/0xbadjuju/Tokenvator/archive/refs/heads/master.zip"
    local git_url="https://github.com/0xbadjuju/Tokenvator.git"
    git clone --recursive "$git_url"
    local msbuild_platform="x64"
    sed -E -i Tokenvator/Tokenvator/Tokenvator.csproj -e 's/v4\.5/v4\.8/g'
    local msbuild_additional_options=" /p:IncludePath=\"C:\\Program Files (x86)\\Windows Kits\\10\\Include\\10.0.26100.0\\km;C:\\Program Files (x86)\\Windows Kits\\10\\Include\\10.0.26100.0\\shared;C:\\Program Files (x86)\\Windows Kits\\10\\Include\\10.0.26100.0\\um;\$(IncludePath)\""
    msbuild_additional_options+=" /p:LibraryPath=\"C:\\Program Files (x86)\\Windows Kits\\10\\Lib\\10.0.26100.0\\km\\x64;\$(LibraryPath)"
    #msbuild_additional_options+=" /p:DefineConstants=\"AMD64%3B_AMD64_\""
    local msbuild_additional_prebuild_commands="set CL=/D_AMD64_ /DAMD64"
    build_windows_msbuild "Tokenvator"
    unzip -o "$target_build_dir.zip"
    generate_windows_download "$target_build_dir/Tokenvator.exe" "Tokenvator.exe"
}