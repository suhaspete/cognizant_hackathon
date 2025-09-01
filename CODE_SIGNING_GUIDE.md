# Code Signing with Private Key - Implementation Guide

## Overview
This guide demonstrates how to implement code signing with a private key on Windows 11 using OpenSSL and SignTool.

## Prerequisites

### 1. OpenSSL Installation
- Download from: https://slproweb.com/products/Win32OpenSSL.html
- Add to PATH: `C:\Program Files\OpenSSL-Win64\bin`

### 2. SignTool Installation
- Part of Windows SDK
- Download from: https://developer.microsoft.com/en-us/windows/downloads/windows-sdk/
- Location: `C:\Program Files (x86)\Windows Kits\10\bin\[version]\x64\`

## Implementation Steps

### Step 1: Generate Self-Signed Certificate

```bash
# Generate private key and certificate
openssl req -x509 -newkey rsa:4096 -keyout private_key.pem -out certificate.pem -days 365 -nodes -subj "/CN=Cognizant Code Signing/O=Cognizant/C=US"

# Convert to PFX format for Windows
openssl pkcs12 -export -out codesign_cert.pfx -inkey private_key.pem -in certificate.pem -password pass:YourSecurePassword
```

### Step 2: Sign PowerShell Scripts

```powershell
# Import certificate to Windows store
$cert = New-Object System.Security.Cryptography.X509Certificates.X509Certificate2("codesign_cert.pfx", "YourSecurePassword", "Exportable,PersistKeySet")
$store = New-Object System.Security.Cryptography.X509Certificates.X509Store("My", "CurrentUser")
$store.Open("ReadWrite")
$store.Add($cert)
$store.Close()

# Sign a PowerShell script
$cert = Get-ChildItem Cert:\CurrentUser\My | Where-Object { $_.Subject -like "*Cognizant Code Signing*" }
Set-AuthenticodeSignature -FilePath "script.ps1" -Certificate $cert -TimestampServer "http://timestamp.digicert.com"
```

### Step 3: Sign Executables

```batch
# Using PFX file
signtool sign /f codesign_cert.pfx /p YourSecurePassword /t http://timestamp.digicert.com /v application.exe

# Using certificate from store
signtool sign /n "Cognizant Code Signing" /t http://timestamp.digicert.com /v application.exe
```

### Step 4: Verify Signatures

```batch
# Verify executable signature
signtool verify /pa /v application.exe

# Verify PowerShell script signature
Get-AuthenticodeSignature -FilePath script.ps1
```

## Key Security Benefits

### 1. **Authentication**
- Proves the software comes from a known, trusted source
- Eliminates "Unknown Publisher" warnings

### 2. **Integrity**
- Any modification to signed code invalidates the signature
- Protects against tampering and unauthorized changes

### 3. **Non-Repudiation**
- Publisher cannot deny having signed the code
- Provides accountability for software distribution

### 4. **Timestamping**
- Ensures signature remains valid even after certificate expiration
- Critical for long-term software distribution

## Best Practices

1. **Protect Private Keys**
   - Store private keys securely (HSM or secure key storage)
   - Never share or expose private keys
   - Use strong passwords for PFX files

2. **Use Timestamping**
   - Always include timestamp server when signing
   - Recommended servers:
     - http://timestamp.digicert.com
     - http://timestamp.comodoca.com
     - http://timestamp.sectigo.com

3. **Certificate Management**
   - Use certificates from trusted CAs for production
   - Keep track of certificate expiration dates
   - Plan for certificate renewal

4. **Verification**
   - Always verify signatures after signing
   - Test signed code on target systems
   - Monitor for signature validation failures

## Troubleshooting

### Common Issues and Solutions

1. **"Unknown Publisher" still appears**
   - Certificate not trusted: Install certificate in Trusted Publishers store
   - Certificate expired: Check certificate validity dates
   - Missing timestamp: Re-sign with timestamp server

2. **SignTool not found**
   - Install Windows SDK
   - Add SignTool path to system PATH variable

3. **Signature verification fails**
   - File was modified after signing
   - Certificate not valid or expired
   - Missing intermediate certificates

## Scripts Provided

1. **code_signing_demo.ps1**
   - Complete PowerShell demonstration
   - Generates certificates, signs scripts, verifies signatures

2. **sign_executable.bat**
   - Batch script for signing executables
   - Creates test executable and signs it

3. **CODE_SIGNING_GUIDE.md**
   - This comprehensive guide

## Running the Demo

1. Open PowerShell as Administrator
2. Navigate to the project directory
3. Run: `powershell -ExecutionPolicy Bypass -File code_signing_demo.ps1`
4. For executables: Run `sign_executable.bat`

## Outcomes

By implementing this code signing solution:
- ✅ Software authenticity is guaranteed
- ✅ Code integrity is protected
- ✅ No security warnings for end users
- ✅ Compliance with security best practices
- ✅ Professional software distribution

## References

- [Microsoft Code Signing Documentation](https://docs.microsoft.com/en-us/windows/win32/seccrypto/cryptography-tools)
- [OpenSSL Documentation](https://www.openssl.org/docs/)
- [SignTool Documentation](https://docs.microsoft.com/en-us/windows/win32/seccrypto/signtool)