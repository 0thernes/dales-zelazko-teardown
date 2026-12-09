# Windows only. Samples, every 5 seconds, the commit (private bytes) and working set of every Lean process on this
# machine (lean.exe and leanchecker.exe, whatever repository they work on), while a bash process whose command line
# matches -WaitFor is running; then writes the peak commit per process and file. Start it right after the run it watches:
#   bash scripts/dev.sh reproduce          (in one terminal)
#   pwsh -File scripts/memory-sampler.ps1 -Out evidence/memory-samples.log    (in another)
# Sampling every Lean process, not only this repository's, is what the one-process-at-a-time rule needs: memory is
# shared by the whole machine. Each line says whose process it is: repo=this when the command line contains this
# repository's full path (compared case-sensitively), repo=other when it names another folder of Lean sources, and
# repo=unknown when it holds only a relative path such as Audit/Axioms.lean (then the file column is all there is).
# Lean processes inside WSL2 run in a virtual machine and are not Windows processes: this script cannot see them.
# evidence/run-2026-12-09-0307/memory-samples.log was written by an earlier version, which kept only processes whose
# command line matched 'dales-zelazko-teardown' (in any case), 'Audit/' or 'Upstream.DalesZelazkoDisproof'.
# A sample line reads: time, pid, process name, commit, working set, owner, the Lean file or module.
# Two lines with the same time mean that two Lean processes ran at once.
param(
  [Parameter(Mandatory = $true)][string]$Out,
  [string]$WaitFor = 'dev\.sh reproduce|final-run\.sh'
)
$repo = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$repoFwd = $repo -replace '\\', '/'
"started $((Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ'))" | Out-File -FilePath $Out -Encoding utf8
$peak = @{}
while ($true) {
  $run = Get-CimInstance Win32_Process -Filter "Name='bash.exe'" | Where-Object { ([string]$_.CommandLine) -match $WaitFor }
  $procs = Get-CimInstance Win32_Process -Filter "Name='lean.exe' OR Name='leanchecker.exe'"
  $t = (Get-Date).ToUniversalTime().ToString('HH:mm:ss')
  foreach ($p in $procs) {
    $cl = [string]$p.CommandLine
    if ($cl.Contains($repo) -or $cl.Contains($repoFwd)) { $owner = 'repo=this' }
    elseif ($cl -match '[A-Za-z]:[\\/]') { $owner = 'repo=other' }
    else { $owner = 'repo=unknown' }
    # Only the part from the module folder on is written: the rest of the command line holds local paths.
    $file = $cl -replace '^.*?(OMAStatements[^" ]*|Upstream[^" ]*|DZTeardown[^" ]*|Audit[^" ]*).*$', '$1'
    if ($file -eq $cl) { $file = '(no module name in the command line)' }
    $commitGB = [math]::Round($p.PrivatePageCount / 1GB, 2)
    $wsGB = [math]::Round($p.WorkingSetSize / 1GB, 2)
    "$t pid=$($p.ProcessId) $($p.Name) commit=${commitGB}GB ws=${wsGB}GB $owner $file" | Out-File -FilePath $Out -Append -Encoding utf8
    $key = "$($p.Name) $owner $file"
    if (-not $peak.ContainsKey($key) -or $peak[$key] -lt $commitGB) { $peak[$key] = $commitGB }
  }
  if (-not $run) { break }
  Start-Sleep -Seconds 5
}
"ended $((Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ'))" | Out-File -FilePath $Out -Append -Encoding utf8
"peak commit per process and file:" | Out-File -FilePath $Out -Append -Encoding utf8
foreach ($k in $peak.Keys) { "  $k : $($peak[$k]) GB" | Out-File -FilePath $Out -Append -Encoding utf8 }
