# Scan for PCI, PII, HIPAA
# Here is a script that searches for common patterns matching Payment Card Industry (PCI), Personally Identifiable Information (PII), and Health Insurance Portability and Accountability Act (HIPAA) data.
## PowerShell Scanner Script

# Define the path to your flat file
$FilePath = "C:\path\to\your\file.txt"
# Define Regex Patterns
$Patterns = @{
    # PCI: Visa, Mastercard, Amex, Discover (15-16 digits)
    "PCI_Credit_Card"  = '\b(?:4[0-9]{12}(?:[0-9]{3})?|5[1-5][0-9]{14}|6(?:011|5[0-9][0-9])[0-9]{12}|3[47][0-9]{13})\b'
    
    # PII: Social Security Number (Formatted: AAA-GG-SSSS)
    "PII_SSN"          = '\b[0-9]{3}-[0-9]{2}-[0-9]{4}\b'
    
    # PII: Email Address
    "PII_Email"        = '\b[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}\b'
    
    # HIPAA: National Provider Identifier (10-digit NPI)
    "HIPAA_NPI"        = '\b[12][0-9]{9}\b'
    
    # HIPAA: ICD-10 Diagnosis Codes (Format: A00.0 or A00.00)
    "HIPAA_ICD10"      = '\b[A-Z][0-9][0-9A-Z]\.[0-9A-Z]{1,4}\b'
}
# Verify file existenceif (-not (Test-Path $FilePath)) {
    Write-Error "File not found at $FilePath"
    exit
}
# Stream the file line-by-line to save memory
$LineNumber = 1
Get-Content $FilePath -ReadCount 1 | ForEach-Object {
    $Line = $_
    
    foreach ($Key in $Patterns.Keys) {
        if ($Line -match $Patterns[$Key]) {
            [PSCustomObject]@{
                LineNumber = $LineNumber
                DataType   = $Key
                MatchedText = $Matches[0]
            }
        }
    }
    $LineNumber++
}

## Critical Limitations to Consider

* False Positives: Broad patterns like ICD-10 or NPI codes will accidentally match random serial numbers or decimals.
* False Negatives: This script only looks for formatted strings. It will miss unformatted SSNs (9 digits straight) or names and medical conditions without clear structural patterns.
* Performance: Scanning massive multi-gigabyte flat files with multiple regex loops can be slow in PowerShell.