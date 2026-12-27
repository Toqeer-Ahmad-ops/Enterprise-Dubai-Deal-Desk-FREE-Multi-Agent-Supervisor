param( # Start runner input parameters
    [Parameter(Mandatory = $true)][ValidateRange(1, 4)][int]$BatchNumber, # Batch number must be 1, 2, 3, or 4
    [switch]$DryRun # Dry run validates batch selection without live supervisor calls
) # End runner input parameters

$downloadsPath = Join-Path $env:USERPROFILE "Downloads" # Build Downloads folder path for current Windows user
$datasetPath = Join-Path $downloadsPath "day15-eval-dataset.json" # Build frozen dataset JSON file path
$resultsPath = Join-Path $downloadsPath "day15-clean-batch$BatchNumber-results.json" # Build checkpoint results path for selected batch
$uri = "http://localhost:5678/webhook/day14-supervisor" # Local published supervisor webhook URL, local script only

if (-not (Test-Path $datasetPath)) { throw "Dataset file not found: $datasetPath" } # Stop before live calls if frozen dataset file is missing
$datasetJson = Get-Content $datasetPath -Raw -Encoding UTF8 | ConvertFrom-Json # Parse frozen dataset JSON array into one variable first
$dataset = @($datasetJson) # Flatten parsed dataset variable into 40 PowerShell row objects
if ($dataset.Count -ne 40) { throw "Dataset count must be 40, found $($dataset.Count)" } # Stop if exported dataset is not frozen 40 rows

$batchTests = @($dataset | Sort-Object run_order | Select-Object -Skip (($BatchNumber - 1) * 10) -First 10) # Select selected batch of 10 in run order
if ($batchTests.Count -ne 10) { throw "Batch count must be 10, found $($batchTests.Count)" } # Stop if selected batch does not contain 10 questions
$arabicCount = @($batchTests | Where-Object { $_.lang -eq "ar" }).Count # Count Arabic questions in selected batch
$englishCount = @($batchTests | Where-Object { $_.lang -eq "en" }).Count # Count English questions in selected batch
if ($arabicCount -ne 5 -or $englishCount -ne 5) { throw "Batch language balance must be ar 5 and en 5, found ar $arabicCount and en $englishCount" } # Stop if batch language balance is wrong

if ($DryRun) { # Start dry run validation block, no live calls inside
    $batchTests | Format-Table run_order, external_ref, lang, category -AutoSize # Show selected batch identity fields only
    Write-Host "DRY RUN PASS: batch $BatchNumber has 10 questions, ar 5, en 5. No live calls made." # Confirm dry run validation passed
    return # Exit script before any live supervisor request
} # End dry run validation block

if (Test-Path $resultsPath) { throw "Results file already exists, refusing overwrite or duplicate rerun: $resultsPath" } # Protect completed or partial batch evidence from overwrite
$results = @() # Start empty checkpoint results list for selected batch

for ($index = 0; $index -lt $batchTests.Count; $index++) { # Start same loop for every question in selected batch
    $test = $batchTests[$index] # Select current eval question object
    $actualRoute = "" # Reset actual route before current request
    $confidence = $null # Reset confidence before current request
    $needsHuman = $true # Default needs human true until supervisor response proves otherwise
    $answerText = "" # Reset answer text before current request
    $status = "" # Reset response status before current request
    $errorCode = "" # Reset response error code before current request
    $errorMessage = "" # Reset request error message before current request

    $bodyObject = @{ business_id = "demo-biz"; external_ref = ($test.external_ref -replace '^day15-eval-', 'day15-clean-'); message = $test.question; language = $test.lang } # Build supervisor webhook body for current question
    $bodyJson = $bodyObject | ConvertTo-Json # Convert webhook body object to JSON text
    $bodyBytes = [System.Text.Encoding]::UTF8.GetBytes($bodyJson) # Encode JSON as UTF8 bytes so Arabic question text stays correct
    $stopwatch = [System.Diagnostics.Stopwatch]::StartNew() # Start latency timer before supervisor request

    try { # Start live supervisor request block
        $response = Invoke-RestMethod -Uri $uri -Method Post -ContentType "application/json; charset=utf-8" -Body $bodyBytes -TimeoutSec 120 # Send current question to published supervisor, wait maximum 120 seconds
        $responseItem = if ($response -is [array]) { $response[0] } else { $response } # Normalize array or object response to one response item
        $actualRoute = [string]$responseItem.route # Read actual route returned by supervisor
        $confidence = $responseItem.confidence # Read confidence returned by supervisor
        $needsHuman = [bool]$responseItem.needs_human # Read needs human flag returned by supervisor
        $answerText = if ($responseItem.answer) { [string]$responseItem.answer } elseif ($responseItem.reply_draft) { [string]$responseItem.reply_draft } else { "" } # Read finance answer, fallback to reply draft, fallback to empty
        $status = [string]$responseItem.status # Read response status if supervisor returned one
        $errorCode = [string]$responseItem.error_code # Read response error code if supervisor returned one
    } catch { # Start request error block
        $errorMessage = $_.Exception.Message # Save request error message for checkpoint evidence
    } # End live supervisor request and error blocks

    $stopwatch.Stop() # Stop latency timer before delay, so latency excludes sleep
    $containsExpected = $false # Default expected substring signal false
    if ($test.expected_answer -and $answerText) { $containsExpected = $answerText.IndexOf([string]$test.expected_answer, [System.StringComparison]::OrdinalIgnoreCase) -ge 0 } # Check expected answer substring inside actual answer, signal only

    $result = [pscustomobject][ordered]@{ # Start checkpoint result object for current question
        run_order = $test.run_order # Copy Day 15 run order
        external_ref = ($test.external_ref -replace '^day15-eval-', 'day15-clean-') # Copy unique Day 15 external reference
        dataset_id = $test.dataset_id # Copy frozen dataset row id
        question = $test.question # Copy eval question text
        lang = $test.lang # Copy eval language
        category = $test.category # Copy eval category
        expected_doc_key = $test.expected_doc_key # Copy expected document key
        expected_answer = $test.expected_answer # Copy expected answer for human judging
        expected_route = $test.expected_route # Copy expected route, finance_rag
        actual_route = $actualRoute # Save actual supervisor route
        confidence = $confidence # Save supervisor confidence
        needs_human = $needsHuman # Save supervisor needs human flag
        answer = $answerText # Save actual answer text for human judging
        contains_expected = $containsExpected # Save expected substring signal, not final pass judge
        latency_ms = [int]$stopwatch.ElapsedMilliseconds # Save end to end latency excluding sleep
        status = $status # Save response status if present
        error_code = $errorCode # Save response error code if present
        error = $errorMessage # Save request error message if request failed
    } # End checkpoint result object

    $results += $result # Add current result to batch checkpoint list
    ConvertTo-Json -InputObject $results -Depth 10 | Set-Content -Path $resultsPath -Encoding UTF8 # Save checkpoint JSON array after every question, including partial one row batch    Write-Host "$(($test.external_ref -replace '^day15-eval-', 'day15-clean-')) lang=$($test.lang) route=$actualRoute latency_ms=$($result.latency_ms) contains_expected=$containsExpected error=$errorMessage" # Show one progress line without answer text

    if ($errorMessage) { break } # Stop batch on first request error, preserve partial checkpoint
    if ($index -lt ($batchTests.Count - 1)) { Start-Sleep -Seconds 5 } # Wait 5 seconds before next question, skip delay after last question
} # End same loop after batch finishes or first error stops it

$results | Format-Table external_ref, lang, actual_route, latency_ms, contains_expected, error -Wrap # Show final batch summary table without answer text
Write-Host "Checkpoint saved: $resultsPath" # Show checkpoint results file path
Write-Host "Rows saved: $($results.Count) of 10" # Show saved row count, partial batch stays labelled partial
