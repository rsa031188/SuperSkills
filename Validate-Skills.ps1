[CmdletBinding()]
param(
    [string]$RepositoryRoot = $PSScriptRoot
)

$ErrorActionPreference = 'Stop'
$failures = @()
$archives = Get-ChildItem -LiteralPath $RepositoryRoot -Filter '*.zip' -File |
    Sort-Object Name

if ($archives.Count -eq 0) {
    throw 'Nenhum pacote .zip foi encontrado.'
}

foreach ($archive in $archives) {
    $expectedName = [IO.Path]::GetFileNameWithoutExtension($archive.Name)
    Add-Type -AssemblyName System.IO.Compression.FileSystem

    try {
        $zip = [IO.Compression.ZipFile]::OpenRead($archive.FullName)
        $entries = @($zip.Entries)
        $skillEntries = @($entries | Where-Object {
            $_.FullName -match '/SKILL\.md$' -and $_.Length -gt 0
        })

        if ($skillEntries.Count -ne 1) {
            $failures += "$($archive.Name): esperado exatamente 1 SKILL.md, encontrado $($skillEntries.Count)"
        } else {
            $skillEntry = $skillEntries[0]
            $prefix = $skillEntry.FullName.Substring(
                0,
                $skillEntry.FullName.Length - 'SKILL.md'.Length
            ).TrimEnd('/')

            if ($prefix -ne $expectedName) {
                $failures += "$($archive.Name): pasta interna '$prefix' diferente de '$expectedName'"
            }

            $reader = New-Object IO.StreamReader($skillEntry.Open())
            try {
                $content = $reader.ReadToEnd()
            } finally {
                $reader.Dispose()
            }

            if (-not $content.StartsWith("---`n") -and -not $content.StartsWith("---`r`n")) {
                $failures += "$($archive.Name): frontmatter YAML ausente"
            } else {
                if ($content -notmatch '(?m)^name:\s*([^\r\n]+)\s*$') {
                    $failures += "$($archive.Name): campo name ausente"
                } elseif ($Matches[1].Trim().Trim('"') -ne $expectedName) {
                    $failures += "$($archive.Name): name diferente de '$expectedName'"
                }

                if ($content -notmatch '(?m)^description:\s*(.+)$') {
                    $failures += "$($archive.Name): campo description ausente"
                }
            }
        }
    } catch {
        $failures += "$($archive.Name): erro ao ler ZIP: $($_.Exception.Message)"
    } finally {
        if ($zip) {
            $zip.Dispose()
        }
    }
}

if ($failures.Count -gt 0) {
    $failures | ForEach-Object { Write-Error $_ }
    exit 1
}

Write-Host "Validado: $($archives.Count) pacotes .zip."
