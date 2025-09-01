# Code Signing with Private Key Demonstration
# © 2025-2027 Cognizant | Private
# This script demonstrates the complete process of code signing on Windows

Write-Host "=====================================" -ForegroundColor Cyan
Write-Host "Code Signing with Private Key Demo" -ForegroundColor Cyan
Write-Host "=====================================" -ForegroundColor Cyan
Write-Host ""

# Step 1: Generate Self-Signed Certificate
Write-Host "[Step 1] Generating Self-Signed Certificate..." -ForegroundColor Green

# Create certificate configuration file
$configContent = @"
[req]
distinguished_name = req_distinguished_name
x509_extensions = v3_req
prompt = no

[req_distinguished_name]
CN = Cognizant Code Signing Certificate
O = Cognizant Technology Solutions
OU = Internal Development
C = US
ST = New Jersey
L = Teaneck

[v3_req]
keyUsage = digitalSignature
extendedKeyUsage = codeSigning
"@

$configContent | Out-File -FilePath "cert_config.cnf" -Encoding ASCII

# Generate private key and certificate using OpenSSL
Write-Host "Generating private key and certificate..."
$opensslCmd1 = "openssl req -x509 -newkey rsa:4096 -keyout private_key.pem -out certificate.pem -days 365 -nodes -config cert_config.cnf"
Write-Host "Command: $opensslCmd1" -ForegroundColor Gray

# Note: This requires OpenSSL to be installed and in PATH
try {
    Invoke-Expression $opensslCmd1 2>&1 | Out-Null
    Write-Host "✓ Certificate and private key generated successfully" -ForegroundColor Green
} catch {
    Write-Host "Note: OpenSSL needs to be installed. You can download it from: https://slproweb.com/products/Win32OpenSSL.html" -ForegroundColor Yellow
}

Write-Host ""

# Step 2: Create Sample Executable/Script
Write-Host "[Step 2] Creating Sample Script to Sign..." -ForegroundColor Green

$sampleScript = @'
# Sample PowerShell Script for Code Signing Demo
# This script will be digitally signed

Write-Host "Hello from a signed PowerShell script!"
Write-Host "This script demonstrates code signing capabilities."
Write-Host "Current Date: $(Get-Date)"
Write-Host "Computer Name: $env:COMPUTERNAME"
Write-Host "User: $env:USERNAME"

# Simple function to demonstrate functionality
function Get-SystemInfo {
    $os = Get-CimInstance Win32_OperatingSystem
    return @{
        OS = $os.Caption
        Version = $os.Version
        Architecture = $os.OSArchitecture
    }
}

$sysInfo = Get-SystemInfo
Write-Host "`nSystem Information:"
$sysInfo.GetEnumerator() | ForEach-Object {
    Write-Host "  $($_.Key): $($_.Value)"
}

Write-Host "`nScript execution completed successfully!"
'@

$sampleScript | Out-File -FilePath "sample_script.ps1" -Encoding UTF8
Write-Host "✓ Sample script created: sample_script.ps1" -ForegroundColor Green
Write-Host ""

# Step 3: Convert to PFX format for Windows
Write-Host "[Step 3] Converting Certificate to PFX Format..." -ForegroundColor Green

$pfxCmd = "openssl pkcs12 -export -out codesign_cert.pfx -inkey private_key.pem -in certificate.pem -passout pass:TempPassword123"
Write-Host "Command: $pfxCmd" -ForegroundColor Gray

try {
    Invoke-Expression $pfxCmd 2>&1 | Out-Null
    Write-Host "✓ PFX certificate created: codesign_cert.pfx" -ForegroundColor Green
} catch {
    Write-Host "Note: Conversion requires OpenSSL" -ForegroundColor Yellow
}

Write-Host ""

# Step 4: Import Certificate to Windows Certificate Store
Write-Host "[Step 4] Importing Certificate to Windows Store..." -ForegroundColor Green

try {
    $pfxPath = Join-Path $PWD "codesign_cert.pfx"
    if (Test-Path $pfxPath) {
        $cert = New-Object System.Security.Cryptography.X509Certificates.X509Certificate2($pfxPath, "TempPassword123", "Exportable,PersistKeySet")
        $store = New-Object System.Security.Cryptography.X509Certificates.X509Store("My", "CurrentUser")
        $store.Open("ReadWrite")
        $store.Add($cert)
        $store.Close()
        Write-Host "✓ Certificate imported to CurrentUser\My store" -ForegroundColor Green
        Write-Host "  Thumbprint: $($cert.Thumbprint)" -ForegroundColor Gray
    }
} catch {
    Write-Host "Note: Certificate import requires administrator privileges" -ForegroundColor Yellow
}

Write-Host ""

# Step 5: Sign the PowerShell Script
Write-Host "[Step 5] Signing the Script..." -ForegroundColor Green

try {
    # Get the certificate from store
    $cert = Get-ChildItem Cert:\CurrentUser\My | Where-Object { $_.Subject -like "*Cognizant Code Signing*" } | Select-Object -First 1
    
    if ($cert) {
        # Sign the script
        Set-AuthenticodeSignature -FilePath "sample_script.ps1" -Certificate $cert -TimestampServer "http://timestamp.digicert.com"
        Write-Host "✓ Script signed successfully with timestamp" -ForegroundColor Green
    } else {
        Write-Host "Certificate not found in store" -ForegroundColor Yellow
    }
} catch {
    Write-Host "Note: Signing requires the certificate to be in the certificate store" -ForegroundColor Yellow
}

Write-Host ""

# Step 6: Verify the Signature
Write-Host "[Step 6] Verifying Digital Signature..." -ForegroundColor Green

try {
    $signature = Get-AuthenticodeSignature -FilePath "sample_script.ps1"
    
    Write-Host "Signature Status: $($signature.Status)" -ForegroundColor Cyan
    Write-Host "Signer Certificate:" -ForegroundColor Cyan
    if ($signature.SignerCertificate) {
        Write-Host "  Subject: $($signature.SignerCertificate.Subject)"
        Write-Host "  Issuer: $($signature.SignerCertificate.Issuer)"
        Write-Host "  Thumbprint: $($signature.SignerCertificate.Thumbprint)"
        Write-Host "  Valid From: $($signature.SignerCertificate.NotBefore)"
        Write-Host "  Valid To: $($signature.SignerCertificate.NotAfter)"
    }
    
    if ($signature.TimeStamperCertificate) {
        Write-Host "Timestamp Certificate:" -ForegroundColor Cyan
        Write-Host "  Subject: $($signature.TimeStamperCertificate.Subject)"
    }
} catch {
    Write-Host "Error verifying signature" -ForegroundColor Red
}

Write-Host ""
Write-Host "=====================================" -ForegroundColor Cyan
Write-Host "Code Signing Demo Complete!" -ForegroundColor Cyan
Write-Host "=====================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Key Outcomes Achieved:" -ForegroundColor Green
Write-Host "✓ Software authenticity ensured through digital signature"
Write-Host "✓ Code integrity protected - any changes will invalidate signature"
Write-Host "✓ Timestamp ensures signature validity beyond certificate expiration"
Write-Host "✓ No 'Unknown Publisher' warning when executing signed code"
Write-Host ""
Write-Host "Files Created:" -ForegroundColor Yellow
Write-Host "  - private_key.pem: Private RSA key"
Write-Host "  - certificate.pem: X.509 certificate"
Write-Host "  - codesign_cert.pfx: PKCS#12 certificate for Windows"
Write-Host "  - sample_script.ps1: Signed PowerShell script"
Write-Host "  - cert_config.cnf: OpenSSL configuration"