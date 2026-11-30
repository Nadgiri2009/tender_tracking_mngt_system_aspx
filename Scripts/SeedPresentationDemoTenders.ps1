$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

$repositoryRoot = Split-Path -Parent $PSScriptRoot
[xml]$configuration = Get-Content -LiteralPath (Join-Path $repositoryRoot 'Web.config') -Raw
$connectionEntry = @($configuration.configuration.connectionStrings.add |
    Where-Object { $_.name -eq 'TenderManagement' }) | Select-Object -First 1
if ($null -eq $connectionEntry) {
    throw 'The TenderManagement connection string is missing from Web.config.'
}

$connectionString = $connectionEntry.GetAttribute('connectionString')
$dataSourceMatch = [regex]::Match(
    $connectionString,
    '(?i)(?:^|;)\s*Data Source\s*=\s*([^;]+)')
if ($connectionString -notmatch '(?i)(?:^|;)\s*Initial Catalog\s*=\s*tender_tracking\s*(?:;|$)' -or
    $connectionString -notmatch '(?i)(?:^|;)\s*Integrated Security\s*=\s*(true|sspi)\s*(?:;|$)' -or
    -not $dataSourceMatch.Success) {
    throw 'Demo seeding is restricted to the configured local tender_tracking database using integrated security.'
}
$dataSource = $dataSourceMatch.Groups[1].Value.Trim()

$uploadRootEntry = @($configuration.configuration.appSettings.add |
    Where-Object { $_.GetAttribute('key') -eq 'UploadRoot' }) | Select-Object -First 1
$uploadRoot = if ($null -eq $uploadRootEntry) { '~/Uploads' } else { $uploadRootEntry.GetAttribute('value') }
$uploadRoot = ($uploadRoot -replace '^~[\\/]*', '').Replace('/', '\')
$storageRoot = Join-Path $repositoryRoot $uploadRoot
$pdfEncoding = [System.Text.Encoding]::ASCII

function ConvertTo-PdfLiteral {
    param([Parameter(Mandatory = $true)][string]$Value)
    return $Value.Replace('\', '\\').Replace('(', '\(').Replace(')', '\)')
}

function New-DemoPdfBytes {
    param([Parameter(Mandatory = $true)][string[]]$Lines)

    $wrappedLines = New-Object 'System.Collections.Generic.List[string]'
    foreach ($line in $Lines) {
        $words = ([string]$line).Split([char[]]@(' '), [System.StringSplitOptions]::RemoveEmptyEntries)
        $currentLine = ''
        foreach ($word in $words) {
            if ($currentLine.Length -gt 0 -and ($currentLine.Length + $word.Length + 1) -gt 86) {
                $wrappedLines.Add($currentLine)
                $currentLine = $word
            }
            elseif ($currentLine.Length -eq 0) {
                $currentLine = $word
            }
            else {
                $currentLine += ' ' + $word
            }
        }
        if ($currentLine.Length -gt 0) {
            $wrappedLines.Add($currentLine)
        }
    }

    if ($wrappedLines.Count -gt 48) {
        throw 'A demo PDF exceeds the one-page sample document limit.'
    }

    $content = New-Object System.Text.StringBuilder
    [void]$content.Append("BT`n/F1 10 Tf`n50 750 Td`n14 TL`n")
    foreach ($line in $wrappedLines) {
        [void]$content.Append('(')
        [void]$content.Append((ConvertTo-PdfLiteral $line))
        [void]$content.Append(") Tj`nT*`n")
    }
    [void]$content.Append("ET`n")
    $contentBytes = $pdfEncoding.GetBytes($content.ToString())

    $objects = @(
        '<< /Type /Catalog /Pages 2 0 R >>',
        '<< /Type /Pages /Kids [3 0 R] /Count 1 >>',
        '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 612 792] /Resources << /Font << /F1 4 0 R >> >> /Contents 5 0 R >>',
        '<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>',
        "<< /Length $($contentBytes.Length) >>`nstream`n$($content.ToString())endstream"
    )

    $pdf = New-Object System.Text.StringBuilder
    [void]$pdf.Append("%PDF-1.4`n")
    $offsets = New-Object 'System.Collections.Generic.List[int]'
    foreach ($index in 0..($objects.Count - 1)) {
        $offsets.Add($pdfEncoding.GetByteCount($pdf.ToString()))
        [void]$pdf.Append("$($index + 1) 0 obj`n$($objects[$index])`nendobj`n")
    }
    $xrefOffset = $pdfEncoding.GetByteCount($pdf.ToString())
    [void]$pdf.Append("xref`n0 6`n0000000000 65535 f `n")
    foreach ($offset in $offsets) {
        [void]$pdf.Append($offset.ToString('D10', [System.Globalization.CultureInfo]::InvariantCulture))
        [void]$pdf.Append(" 00000 n `n")
    }
    [void]$pdf.Append("trailer`n<< /Size 6 /Root 1 0 R >>`nstartxref`n")
    [void]$pdf.Append($xrefOffset.ToString([System.Globalization.CultureInfo]::InvariantCulture))
    [void]$pdf.Append("`n%%EOF`n")
    return $pdfEncoding.GetBytes($pdf.ToString())
}

$tenders = @(
    @{
        Number = 'DEMO-SMC-001'
        Department = 'City Engineer'
        Title = 'DEMO - North Canal Road Resurfacing and Footpath Renewal'
        Category = 'Road Construction and Improvement'
        Estimate = '7850000.00'
        WinningBid = '7612500.00'
        OtherBid = '7790000.00'
        WinningBidder = 'DEMO Kaveri Roadworks Consortium'
        OtherBidder = 'DEMO Granite Civic Works Group'
        WorkOrder = 'DEMO-SMC-WO-001'
        Agreement = 'DEMO-SMC-AGR-001'
        Scope = 'Resurface the North Canal approach, renew selected footpaths and kerbs, restore drainage tie-ins, maintain safe pedestrian access, and submit quality and completion records.'
        Technical = 'Illustrative requirements include approved pavement layers, compliant materials, compaction tests, accessible ramps, traffic control, site safety, and inspection records.'
        Boq = @(
            'Pavement resurfacing: 2500 square metres x INR 1800 = INR 4500000',
            'Footpath and kerb renewal: 1000 metres x INR 1850 = INR 1850000',
            'Drainage tie-ins and reinstatement: 1000 metres x INR 1500 = INR 1500000'
        )
        Site = 'Fictional demonstration corridor near the North Canal service road. No surveyed municipal location or live work package is represented.'
    },
    @{
        Number = 'DEMO-SMC-002'
        Department = 'PHE'
        Title = 'DEMO - East Reservoir Water Supply Pipeline Extension'
        Category = 'Public Health Engineering - Water Supply'
        Estimate = '6420000.00'
        WinningBid = '6151200.00'
        OtherBid = '6370500.00'
        WinningBidder = 'DEMO Bluewell Water Network Partners'
        OtherBidder = 'DEMO Clearflow Utility Works'
        WorkOrder = 'DEMO-SMC-WO-002'
        Agreement = 'DEMO-SMC-AGR-002'
        Scope = 'Extend a fictional distribution main from the East Reservoir demonstration boundary, install valves and service connections, pressure-test the network, and reinstate affected surfaces.'
        Technical = 'Illustrative requirements include approved pressure-rated pipes, jointing records, valve chambers, hydrostatic testing, disinfection, as-built drawings, and public-safety controls.'
        Boq = @(
            'Pressure pipeline supply and laying: 1800 metres x INR 2100 = INR 3780000',
            'Isolation valves and chambers: 12 each x INR 55000 = INR 660000',
            'Demonstration service connections: 24 each x INR 82500 = INR 1980000'
        )
        Site = 'Fictional demonstration alignment between an illustrative reservoir boundary and service area. No actual network data is included.'
    },
    @{
        Number = 'DEMO-SMC-003'
        Department = 'Zone 1'
        Title = 'DEMO - Zone 1 Road and Drainage Maintenance Package'
        Category = 'Road and Drainage Maintenance'
        Estimate = '4875000.00'
        WinningBid = '4780000.00'
        OtherBid = '4860000.00'
        WinningBidder = 'DEMO Saffron Road and Drainage Works'
        OtherBidder = 'DEMO Central Ward Infrastructure Group'
        WorkOrder = 'DEMO-SMC-WO-003'
        Agreement = 'DEMO-SMC-AGR-003'
        Scope = 'Complete a fictional maintenance package covering pavement patching, drain lining repairs, inlet clearing, safe work-zone management, and reinstatement.'
        Technical = 'Illustrative requirements include documented surface preparation, compatible repair materials, drain flow checks, daily safety controls, inspection hold-points, and completion photographs.'
        Boq = @(
            'Road patch repairs: 1500 square metres x INR 1800 = INR 2700000',
            'Drain lining repairs: 600 metres x INR 2200 = INR 1320000',
            'Inlet repairs: 10 each x INR 85500 = INR 855000'
        )
        Site = 'Fictional Zone 1 demonstration locations only. Quantities are sample values and are not based on an official survey.'
    }
)

$documents = New-Object 'System.Collections.Generic.List[object]'
foreach ($tender in $tenders) {
    $common = @(
        'DEMONSTRATION DATA - NOT A LIVE TENDER',
        'SMC tender lifecycle presentation sample; all values and organizations are fictional.',
        "Tender number: $($tender.Number)",
        "Department: $($tender.Department)",
        "Tender title: $($tender.Title)",
        "Category: $($tender.Category)",
        "Estimated amount (INR): $($tender.Estimate)"
    )
    $folder = Join-Path (Join-Path $storageRoot 'presentation-demo') $tender.Number

    $baseDocuments = @(
        @{
            Name = "$($tender.Number)-scope-of-work.pdf"
            Lines = @($common + @('DOCUMENT: SCOPE OF WORK', $tender.Scope,
                'Contractor shall follow the final approved schedule, safety controls, quality inspections, and handover requirements.'))
        },
        @{
            Name = "$($tender.Number)-technical-specifications.pdf"
            Lines = @($common + @('DOCUMENT: TECHNICAL SPECIFICATIONS', $tender.Technical,
                'Specifications are for demonstration only. Confirm all standards and approvals before any real procurement.'))
        },
        @{
            Name = "$($tender.Number)-financial-requirements.pdf"
            Lines = @($common + @('DOCUMENT: FINANCIAL REQUIREMENTS',
                'Illustrative financial requirements include the fictional bid security, sample submission schedule, and evaluation basis.',
                'No actual guarantee, payment, procurement obligation, or bidder qualification is represented.'))
        },
        @{
            Name = "$($tender.Number)-bill-of-quantities.pdf"
            Lines = @($common + @('DOCUMENT: BILL OF QUANTITIES') + $tender.Boq +
                @('Quantities and rates are illustrative and are not an approved municipal estimate.'))
        },
        @{
            Name = "$($tender.Number)-tender-terms.pdf"
            Lines = @($common + @('DOCUMENT: TENDER TERMS AND CONDITIONS',
                'Sample terms: bids are evaluated against the stated scope, technical compliance, and the approved financial comparison.',
                'Any award, payment, or contractual obligation is expressly excluded from this demonstration record.',
                'All dates, terms, approvals, and bidder values are fictional.'))
        },
        @{
            Name = "$($tender.Number)-site-safety-notes.pdf"
            Lines = @($common + @('DOCUMENT: SITE AND SAFETY NOTES', $tender.Site,
                'Illustrative controls: protect the public, maintain safe access, coordinate inspections, and record reinstatement checks.'))
        }
    )
    foreach ($document in $baseDocuments) {
        $documents.Add([pscustomobject]@{
            Path = Join-Path $folder $document.Name
            Bytes = New-DemoPdfBytes -Lines $document.Lines
        })
    }

    foreach ($bidder in @(
        @{ Key = '001'; Name = $tender.WinningBidder; Amount = $tender.WinningBid; Rank = 1 },
        @{ Key = '002'; Name = $tender.OtherBidder; Amount = $tender.OtherBid; Rank = 2 }
    )) {
        $documents.Add([pscustomobject]@{
            Path = Join-Path $folder "$($tender.Number)-bidder-$($bidder.Key)-registration.pdf"
            Bytes = New-DemoPdfBytes -Lines @($common + @(
                'DOCUMENT: FICTIONAL BIDDER PROFILE',
                "Organization: $($bidder.Name)",
                "Illustrative bid rank: $($bidder.Rank)",
                'Registration, contact details, tax identifiers, and personal information are intentionally omitted.',
                'This organization and profile exist only for demonstration.'
            ))
        })
    }

    $documents.Add([pscustomobject]@{
        Path = Join-Path $folder "$($tender.Number)-financial-bid-comparison.pdf"
        Bytes = New-DemoPdfBytes -Lines @($common + @(
            'DOCUMENT: FINANCIAL BID COMPARISON',
            "Rank 1 - $($tender.WinningBidder) - INR $($tender.WinningBid)",
            "Rank 2 - $($tender.OtherBidder) - INR $($tender.OtherBid)",
            'Chief Audit sample decision: Approved for presentation.',
            'Comparison is fictional and creates no procurement, award, or payment obligation.'
        ))
    })
    $documents.Add([pscustomobject]@{
        Path = Join-Path $folder "$($tender.Number)-work-order.pdf"
        Bytes = New-DemoPdfBytes -Lines @($common + @(
            'DOCUMENT: DEMONSTRATION WORK ORDER - SPECIMEN',
            "Work Order number: $($tender.WorkOrder)",
            "Illustrative contractor: $($tender.WinningBidder)",
            "Approved sample amount (INR): $($tender.WinningBid)",
            "Work description: $($tender.Scope)",
            'Authorized signatory: DEMO Municipal Engineer (fictional)',
            'SPECIMEN ONLY - NOT ISSUED, SIGNED, OR LEGALLY EFFECTIVE.'
        ))
    })
    $documents.Add([pscustomobject]@{
        Path = Join-Path $folder "$($tender.Number)-tender-agreement.pdf"
        Bytes = New-DemoPdfBytes -Lines @($common + @(
            'DOCUMENT: DEMONSTRATION TENDER AGREEMENT - SPECIMEN',
            "Agreement number: $($tender.Agreement)",
            "Related Work Order: $($tender.WorkOrder)",
            "Illustrative contractor: $($tender.WinningBidder)",
            "Approved sample amount (INR): $($tender.WinningBid)",
            'Specimen signatory block: DEMO Authorized Officer / DEMO Contractor Representative.',
            'No genuine signature or personal information is present.',
            'SPECIMEN ONLY - NOT EXECUTED AND HAS NO LEGAL EFFECT.'
        ))
    })
    $documents.Add([pscustomobject]@{
        Path = Join-Path $folder "$($tender.Number)-final-boq.pdf"
        Bytes = New-DemoPdfBytes -Lines @($common + @('DOCUMENT: FINAL DEMONSTRATION BOQ') +
            $tender.Boq + @('Fictional award comparison; not an approved municipal estimate.'))
    })
}

$createdCount = 0
$existingCount = 0
foreach ($document in $documents) {
    $directory = Split-Path -Parent $document.Path
    [System.IO.Directory]::CreateDirectory($directory) | Out-Null
    if ([System.IO.File]::Exists($document.Path)) {
        $existingHash = [System.Security.Cryptography.SHA256]::Create()
        try {
            $existingBytes = [System.IO.File]::ReadAllBytes($document.Path)
            $existingDigest = [System.BitConverter]::ToString($existingHash.ComputeHash($existingBytes))
            $expectedDigest = [System.BitConverter]::ToString($existingHash.ComputeHash($document.Bytes))
        }
        finally {
            $existingHash.Dispose()
        }
        if ($existingDigest -ne $expectedDigest) {
            throw "Refusing to overwrite an existing file with different contents: $($document.Path)"
        }
        $existingCount++
        continue
    }

    $stream = [System.IO.File]::Open(
        $document.Path,
        [System.IO.FileMode]::CreateNew,
        [System.IO.FileAccess]::Write,
        [System.IO.FileShare]::None)
    try {
        $stream.Write($document.Bytes, 0, $document.Bytes.Length)
    }
    finally {
        $stream.Dispose()
    }
    $createdCount++
}

$sqlcmd = Get-Command sqlcmd -ErrorAction SilentlyContinue
if ($null -eq $sqlcmd) {
    throw 'sqlcmd is required to seed the configured SQL Server database.'
}
$seedScript = Join-Path $PSScriptRoot 'SeedPresentationDemoTenders.sql'
& $sqlcmd.Source -S $dataSource -d tender_tracking `
    -E -b -W -i $seedScript
if ($LASTEXITCODE -ne 0) {
    throw "SQL Server demo seeding failed with exit code $LASTEXITCODE."
}

Write-Output "Presentation demo documents: $createdCount created, $existingCount verified unchanged."
