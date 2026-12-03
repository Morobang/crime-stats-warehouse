# Windows equivalent of the Makefile.  Usage:  .\scripts\tasks.ps1 all
param(
    [ValidateSet('all', 'up', 'down', 'reset', 'migrate', 'load-raw', 'test', 'psql')]
    [string]$Task = 'all'
)
$ErrorActionPreference = 'Stop'
Set-Location (Split-Path $PSScriptRoot -Parent)

function Invoke-Step([string[]]$CommandArgs) {
    & docker @CommandArgs
    if ($LASTEXITCODE -ne 0) { throw "docker $($CommandArgs -join ' ') failed ($LASTEXITCODE)" }
}

switch ($Task) {
    'up'       { Invoke-Step @('compose', 'up', '-d', '--build', '--wait') }
    'down'     { Invoke-Step @('compose', 'down') }
    'reset'    { Invoke-Step @('compose', 'down', '-v') }
    'migrate'  { Invoke-Step @('compose', 'exec', '-T', 'db', 'bash', '/db/scripts/migrate.sh') }
    'load-raw' { Invoke-Step @('compose', 'exec', '-T', 'db', 'bash', '/db/scripts/load_raw.sh') }
    'test'     { Invoke-Step @('compose', 'exec', '-T', 'db', 'bash', '/db/scripts/test.sh') }
    'psql'     { Invoke-Step @('compose', 'exec', 'db', 'sh', '-c', 'psql -U $POSTGRES_USER -d $POSTGRES_DB') }  # no inner quotes: PS 5.1 mangles them for native exes
    'all'      {
        Invoke-Step @('compose', 'up', '-d', '--build', '--wait')
        Invoke-Step @('compose', 'exec', '-T', 'db', 'bash', '/db/scripts/migrate.sh')
        Invoke-Step @('compose', 'exec', '-T', 'db', 'bash', '/db/scripts/load_raw.sh')
    }
}
