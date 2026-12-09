# Windows only. Samples, every 5 seconds, the commit (private bytes) and working set of each Lean
# process that works on this repository, while a bash process whose command line matches -WaitFor is
# running; then writes the peak commit per process and file. Start it right after the run it watches:
#   bash scripts/dev.sh reproduce          (in one terminal)
#   pwsh -File scripts/memory-sampler.ps1 -Out evidence/memory-samples.log    (in another)
# evidence/memory-samples.log of 2026-12-09 was written by this sampling loop. In that run the output
# path (then a temporary file) was fixed in the script and the run was started by a launcher named
# final-run.sh, which called `bash scripts/dev.sh reproduce`; both are now parameters.
# A sample line reads: time, pid, process name, commit, working set, the Lean file or module.
# Two lines with the same time mean that two Lean processes ran at once.
param(
  [Parameter(Mandatory = $true)][string]$Out,
  [string]$WaitFor = 'dev\.sh reproduce|final-run\.sh',
  [string]$Repo = 'dales-zelazko-teardown'
)
"started $((Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ'))" | Out-File -FilePath $Out -Encoding utf8
$peak = @{}
while ($true) {
  $run = Get-CimInstance Win32_Process -Filter "Name='bash.exe'" | Where-Object { ([string]$_.CommandLine) -match $WaitFor }
  $procs = Get-CimInstance Win32_Process -Filter "Name='lean.exe' OR Name='leanchecker.exe'" | Where-Object { ([string]$_.CommandLine) -match $Repo -or ([string]$_.CommandLine) -match 'Audit/' -or ([string]$_.CommandLine) -match 'Upstream\.DalesZelazkoDisproof' }
  $t = (Get-Date).ToUniversalTime().ToString('HH:mm:ss')
  foreach ($p in $procs) {
    $file = ([string]$p.CommandLine) -replace '^.*?(OMAStatements[^" ]*|Upstream[^" ]*|DZTeardown[^" ]*|Audit[^" ]*).*$', '$1'
    $commitGB = [math]::Round($p.PrivatePageCount / 1GB, 2)
    $wsGB = [math]::Round($p.WorkingSetSize / 1GB, 2)
    "$t pid=$($p.ProcessId) $($p.Name) commit=${commitGB}GB ws=${wsGB}GB $file" | Out-File -FilePath $Out -Append -Encoding utf8
    $key = "$($p.Name) $file"
    if (-not $peak.ContainsKey($key) -or $peak[$key] -lt $commitGB) { $peak[$key] = $commitGB }
  }
  if (-not $run) { break }
  Start-Sleep -Seconds 5
}
"ended $((Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ'))" | Out-File -FilePath $Out -Append -Encoding utf8
"peak commit per process and file:" | Out-File -FilePath $Out -Append -Encoding utf8
foreach ($k in $peak.Keys) { "  $k : $($peak[$k]) GB" | Out-File -FilePath $Out -Append -Encoding utf8 }
