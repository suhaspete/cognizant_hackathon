@echo off
REM Code Signing for Executables using SignTool
REM © 2025-2027 Cognizant | Private

echo =====================================
echo Code Signing with SignTool Demo
echo =====================================
echo.

REM Check if SignTool is available
where signtool >nul 2>&1
if %errorlevel% neq 0 (
    echo SignTool not found in PATH!
    echo Please install Windows SDK or Visual Studio
    echo Download from: https://developer.microsoft.com/en-us/windows/downloads/windows-sdk/
    echo.
    echo Typical location: "C:\Program Files (x86)\Windows Kits\10\bin\[version]\x64\signtool.exe"
    pause
    exit /b 1
)

REM Step 1: Create a test executable (using PowerShell to compile C# code)
echo [Step 1] Creating Test Executable...

powershell -Command "Add-Type -TypeDefinition @'^
using System;
using System.Windows.Forms;

public class TestApp {
    public static void Main() {
        MessageBox.Show(\"This is a signed application!\", \"Cognizant Code Signing Demo\");
        Console.WriteLine(\"Application executed successfully.\");
        Console.WriteLine(\"This executable has been digitally signed.\");
    }
}
'@ -ReferencedAssemblies System.Windows.Forms -OutputAssembly TestApp.exe -OutputType ConsoleApplication"

if exist TestApp.exe (
    echo Test executable created: TestApp.exe
) else (
    echo Failed to create test executable
    pause
    exit /b 1
)

echo.

REM Step 2: Sign the executable with SignTool
echo [Step 2] Signing Executable with SignTool...

REM Using PFX file
if exist codesign_cert.pfx (
    echo Using PFX certificate file...
    signtool sign /f codesign_cert.pfx /p TempPassword123 /t http://timestamp.digicert.com /v TestApp.exe
    
    if %errorlevel% equ 0 (
        echo Successfully signed TestApp.exe
    ) else (
        echo Failed to sign executable with PFX
        
        REM Alternative: Try using certificate from store
        echo.
        echo Trying certificate from Windows store...
        signtool sign /n "Cognizant Code Signing Certificate" /t http://timestamp.digicert.com /v TestApp.exe
    )
) else (
    echo PFX file not found. Attempting to use certificate from store...
    signtool sign /n "Cognizant Code Signing Certificate" /t http://timestamp.digicert.com /v TestApp.exe
)

echo.

REM Step 3: Verify the signature
echo [Step 3] Verifying Digital Signature...
signtool verify /pa /v TestApp.exe

if %errorlevel% equ 0 (
    echo.
    echo ========================================
    echo Signature Verification: SUCCESSFUL
    echo ========================================
    echo The executable is properly signed!
    echo - No "Unknown Publisher" warning
    echo - Code integrity is protected
    echo - Timestamp ensures long-term validity
) else (
    echo.
    echo ========================================
    echo Signature Verification: FAILED
    echo ========================================
    echo Please check the certificate and signing process
)

echo.
echo Additional signature information:
signtool verify /v /d TestApp.exe

echo.
echo =====================================
echo Code Signing Process Complete!
echo =====================================
echo.
echo Files created:
echo   - TestApp.exe (signed executable)
echo.
echo You can now run TestApp.exe without security warnings!
echo.
pause