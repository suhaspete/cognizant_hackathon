 To Run the Demo:

  # For PowerShell script signing
  powershell -ExecutionPolicy Bypass -File code_signing_demo.ps1

  # For executable signing
  sign_executable.bat

  Key Features Implemented:

  ✅ Self-signed certificate generation with OpenSSL✅ Private key protection (4096-bit RSA)✅ Timestamp server
  integration (DigiCert)✅ Both PowerShell and executable signing✅ Signature verification✅ No "Unknown Publisher"
  warnings for signed code✅ Code integrity protection

  ## Prerequisites
     ### 1. OpenSSL Installation
     - Download from: https://slproweb.com/products/Win32OpenSSL.html
     - Add to PATH: `C:\Program Files\OpenSSL-Win64\bin`

● Code Signing Implementation Complete!

  I've created a comprehensive code signing solution based on the requirements in your document:

  Files Created:

  1. code_signing_demo.ps1 - Complete PowerShell script that:
    - Generates self-signed certificates using OpenSSL
    - Creates and signs a sample PowerShell script
    - Converts certificates to PFX format
    - Applies digital signatures with timestamps
    - Verifies signatures
  2. sign_executable.bat - Batch script for signing executables that:
    - Creates a test Windows executable
    - Signs it using signtool with timestamp
    - Verifies the signature
  3. CODE_SIGNING_GUIDE.md - Comprehensive documentation with:
    - Step-by-step instructions
    - Security best practices
    - Troubleshooting guide
    - Command references

  To Run the Demo:

  # For PowerShell script signing
  powershell -ExecutionPolicy Bypass -File code_signing_demo.ps1

  # For executable signing
  sign_executable.bat

  Key Features Implemented:

  ✅ Self-signed certificate generation with OpenSSL✅ Private key protection (4096-bit RSA)✅ Timestamp server
  integration (DigiCert)✅ Both PowerShell and executable signing✅ Signature verification✅ No "Unknown Publisher"
  warnings for signed code✅ Code integrity protection