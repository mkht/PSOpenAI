#Requires -Modules @{ ModuleName="Pester"; ModuleVersion="6.0.0" }

BeforeAll {
    $script:ModuleRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
    $script:ModuleName = 'PSOpenAI'
    Import-Module (Join-Path $script:ModuleRoot "$script:ModuleName.psd1") -Force
}

Describe 'Stop-Response' {
    Context 'Unit tests (offline)' -Tag 'Offline' {
        BeforeAll {
            Mock -ModuleName $script:ModuleName Initialize-APIKey { [securestring]::new() }
            Mock -ModuleName $script:ModuleName Invoke-OpenAIHttpRequest {
                '{"id":"resp_test","object":"response","status":"cancelled","output":[]}'
            }
        }

        It 'Posts to the cancellation endpoint and is silent by default' {
            Stop-Response -ResponseId 'resp_test' -ErrorAction Stop | Should -BeNullOrEmpty
            Should -Invoke Invoke-OpenAIHttpRequest -ModuleName $script:ModuleName -Exactly -Times 1 -ParameterFilter {
                $Method -eq 'Post' -and $Uri.AbsolutePath -eq '/v1/responses/resp_test/cancel'
            }
        }

        It 'Accepts a response object and returns the parsed result on request' {
            $Job = [pscustomobject]@{ PSTypeName = 'PSOpenAI.Response'; id = 'resp_test'; status = 'queued' }
            $Result = $Job | Stop-Response -PassThru -ErrorAction Stop
            $Result.status | Should -BeExactly 'cancelled'
            $Result.PSObject.TypeNames | Should -Contain 'PSOpenAI.Response'
            Should -Invoke Invoke-OpenAIHttpRequest -ModuleName $script:ModuleName -Exactly -Times 1 -ParameterFilter {
                $Uri.AbsolutePath -eq '/v1/responses/resp_test/cancel'
            }
        }
    }

    Context 'Integration tests (online)' -Tag 'Online' {
        It 'Cancels a background persistent reasoning turn' {
            $Job = Request-Response -Model 'gpt-6.3-astra' -Message 'List the first 100 primes and check their sum.' `
                -UseClockTool -ReasoningPersistentDeadline 24h -Background -Store $false `
                -MaxOutputTokens 1024 -TimeoutSec 30 -ErrorAction Stop
            try {
                $Result = Stop-Response -ResponseId $Job.id -PassThru -TimeoutSec 20 -ErrorAction Stop
                $Result.id | Should -BeExactly $Job.id
                $Result.status | Should -Be 'cancelled'
            }
            finally {
                if ($null -eq $Result -or $Result.status -in 'queued', 'in_progress') {
                    Stop-Response -ResponseId $Job.id -TimeoutSec 20 -ErrorAction Stop
                }
            }
        }
    }
}
