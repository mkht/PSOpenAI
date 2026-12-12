#Requires -Modules @{ ModuleName="Pester"; ModuleVersion="6.0.0" }

BeforeAll {
    $script:ModuleRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
    $script:ModuleName = 'PSOpenAI'
    $script:TestData = Join-Path $script:ModuleRoot 'Tests/TestData'
    Import-Module (Join-Path $script:ModuleRoot "$script:ModuleName.psd1") -Force
}

Describe 'Request-Response' {

    BeforeAll {
        # Test class definitions for Structured Outputs
        class Step {
            [string]$Explanation
            [string]$Output
        }

        class MathReasoning {
            [Step[]]$Steps
            [string]$FinalAnswer
        }
    }

    Context 'Unit tests (offline)' -Tag 'Offline' {
        BeforeAll {
            Mock -ModuleName $script:ModuleName Initialize-APIKey { [securestring]::new() }
            Mock -ModuleName $script:ModuleName Invoke-OpenAIHttpRequest -ParameterFilter { -not $Stream } { $PesterBoundParameters }
        }

        BeforeEach {
            $script:Result = ''
        }

        It 'Simple chat response' {
            Mock -Verifiable -ModuleName $script:ModuleName Invoke-OpenAIHttpRequest -ParameterFilter { -not $Stream } { @'
{
  "id": "resp_abcd1234",
  "object": "response",
  "created_at": 1743924446,
  "status": "completed",
  "error": null,
  "incomplete_details": null,
  "instructions": null,
  "max_output_tokens": null,
  "model": "gpt-4o-mini-2024-07-18",
  "output": [
    {
      "type": "message",
      "id": "msg_abcd1234",
      "status": "completed",
      "role": "assistant",
      "content": [
        {
          "type": "output_text",
          "text": "I can help with a variety of things!",
          "annotations": []
        }
      ]
    }
  ],
  "parallel_tool_calls": true,
  "previous_response_id": null,
  "reasoning": {
    "effort": null,
    "generate_summary": null
  },
  "store": true,
  "temperature": 1.0,
  "text": {
    "format": {
      "type": "text"
    }
  },
  "tool_choice": "auto",
  "tools": [],
  "top_p": 1.0,
  "truncation": "disabled",
  "usage": {
    "input_tokens": 32,
    "input_tokens_details": {
      "cached_tokens": 0
    },
    "output_tokens": 65,
    "output_tokens_details": {
      "reasoning_tokens": 0
    },
    "total_tokens": 97
  },
  "user": null,
  "metadata": {}
}
'@ }
            { $script:Result = Request-Response -Message 'What can you do for me?' -SystemMessage 'You are an assistant.' -ea Stop } | Should -Not -Throw
            Should -InvokeVerifiable
            $Result.id | Should -Be 'resp_abcd1234'
            $Result.output_text | Should -BeOfType [string]
            $Result.output_text | Should -BeExactly 'I can help with a variety of things!'
            $Result.created_at | Should -BeOfType [datetime]
            $Result.LastUserMessage | Should -BeExactly 'What can you do for me?'
            $Result.History[0] | Should -BeOfType [pscustomobject]
            $Result.History[0].Role | Should -Be 'system'
            $Result.History[0].Content.text | Should -BeExactly 'You are an assistant.'
            $Result.History[1] | Should -BeOfType [pscustomobject]
            $Result.History[1].Role | Should -Be 'user'
            $Result.History[1].Content.text | Should -BeExactly 'What can you do for me?'
            $Result.History[2] | Should -BeOfType [pscustomobject]
            $Result.History[2].Role | Should -Be 'assistant'
            $Result.History[2].Content.text | Should -BeExactly 'I can help with a variety of things!'
        }

        It 'Structured Outputs (PowerShell Class)' {
            Mock -Verifiable -ModuleName $script:ModuleName Invoke-OpenAIHttpRequest -ParameterFilter { -not $Stream } { @'
{
  "id": "resp_abc1234",
  "object": "response",
  "created_at": 1743926825,
  "status": "completed",
  "model": "'gpt-5.6-luna-2024-07-18",
  "output": [
    {
      "type": "message",
      "id": "msg_abc1234",
      "status": "completed",
      "role": "assistant",
      "content": [
        {
          "type": "output_text",
          "text": "{\"Steps\":[{\"Explanation\":\"To isolate the term with x, subtract 9 from both sides.\",\"Output\":\"3x + 9 - 9 = 18 - 9\"},{\"Explanation\":\"This simplifies to 3x = 9.\",\"Output\":null},{\"Explanation\":\"Next, divide both sides by 3 to solve for x.\",\"Output\":\"x = 9 / 3\"},{\"Explanation\":\"This simplifies to x = 3.\",\"Output\":null}],\"FinalAnswer\":\"x = 3\"}",
          "annotations": []
        }
      ]
    }
  ],
  "previous_response_id": null,
  "text": {
    "format": {
      "type": "json_schema",
      "description": null,
      "name": "MathReasoning",
      "schema": {
        "type": "object",
        "additionalProperties": false,
        "properties": {
          "Steps": {
            "type": [
              "array",
              "null"
            ],
            "items": {
              "$ref": "#/definitions/Step"
            }
          },
          "FinalAnswer": {
            "type": [
              "null",
              "string"
            ]
          }
        },
        "definitions": {
          "Step": {
            "type": "object",
            "additionalProperties": false,
            "properties": {
              "Explanation": {
                "type": [
                  "null",
                  "string"
                ]
              },
              "Output": {
                "type": [
                  "null",
                  "string"
                ]
              }
            },
            "required": [
              "Explanation",
              "Output"
            ]
          }
        },
        "required": [
          "FinalAnswer",
          "Steps"
        ]
      },
      "strict": true
    }
  },
  "truncation": "disabled",
  "metadata": {}
}
'@ }
            { $script:Result = Request-Response 'How solve 3x+9=18 ?' -OutputType ([MathReasoning]) -ea Stop } | Should -Not -Throw
            Should -InvokeVerifiable
            $Result.StructuredOutputs | Should -HaveCount 1
            $Result.StructuredOutputs[0].GetType().Name | Should -Be 'MathReasoning'
            $Result.StructuredOutputs[0].FinalAnswer | Should -Be 'x = 3'
            $Result.output[0].content[0].parsed.GetType().Name | Should -Be 'MathReasoning'
            $Result.output[0].content[0].text | Should -BeOfType ([string])
        }

        It 'Structured Outputs (Json Schema)' {
            Mock -Verifiable -ModuleName $script:ModuleName Invoke-OpenAIHttpRequest -ParameterFilter { -not $Stream } { @'
{
  "id": "resp_abc123",
  "object": "response",
  "created_at": 1759836515,
  "status": "completed",
  "model": "gpt-4o-2024-08-06",
  "output": [
    {
      "id": "msg_b86c5",
      "type": "message",
      "content": [
        {
          "type": "output_text",
          "annotations": [],
          "logprobs": [],
          "text": "{\"name\":\"Alex Morgan\",\"age\":30,\"gender\":\"male\"}"
        }
      ],
      "role": "assistant"
    }
  ],
  "previous_response_id": null
}
'@ }
            $JsonSchema = @'
{
  "$id": "https://example.com/user-info.schema.json",
  "$schema": "https://json-schema.org/draft/2020-12/schema",
  "description": "Basic personal infomation",
  "type": "object",
  "additionalProperties": false,
  "required": ["name", "age", "gender"],
  "properties": {
    "name": {
      "type": "string"
    },
    "age": {
      "type": "integer",
      "minimum": 0
    },
    "gender": {
      "type": "string",
      "enum": ["male", "female"]
    }
  }
}
'@
            { $script:Result = Request-Response 'Tell me about you.' -OutputType 'json_schema' -JsonSchema $JsonSchema -JsonSchemaName 'user-info' -ea Stop } | Should -Not -Throw
            Should -InvokeVerifiable
            $Result.output[0].content[0].text | Should -BeExactly '{"name":"Alex Morgan","age":30,"gender":"male"}'
        }

        It 'Structured Outputs (Json Schema) - JsonSchema is must be specified' {
            Mock -Verifiable -ModuleName $script:ModuleName Invoke-OpenAIHttpRequest -ParameterFilter { -not $Stream } { }
            { $script:Result = Request-Response 'Tell me about you.' -OutputType 'json_schema' -JsonSchemaName 'user-info' -ea Stop } | Should -Throw -ExpectedMessage 'JsonSchema must be specified.'
        }

        It 'Structured Outputs (Json Schema) - JsonSchemaName is must be specified' {
            $JsonSchema = '{}'
            Mock -Verifiable -ModuleName $script:ModuleName Invoke-OpenAIHttpRequest -ParameterFilter { -not $Stream } { }
            { $script:Result = Request-Response 'Tell me about you.' -OutputType 'json_schema' -JsonSchema $JsonSchema -ea Stop } | Should -Throw -ExpectedMessage 'JsonSchemaName must be specified.'
        }

        It 'The model stops to output in half way' {
            Mock -Verifiable -ModuleName $script:ModuleName Invoke-OpenAIHttpRequest -ParameterFilter { -not $Stream } { @'
{
  "id": "resp_abc1234",
  "object": "response",
  "created_at": 1743927499,
  "status": "incomplete",
  "error": null,
  "incomplete_details": {
    "reason": "max_output_tokens"
  },
  "instructions": null,
  "max_output_tokens": 16,
  "model": "'gpt-5.6-luna-2024-07-18",
  "output": [
    {
      "type": "message",
      "id": "msg_abc1234",
      "status": "incomplete",
      "role": "assistant",
      "content": [
        {
          "type": "output_text",
          "text": "In the hush",
          "annotations": []
        }
      ]
    }
  ],
  "previous_response_id": null,
  "metadata": {}
}
'@ }
            { $script:Result = Request-Response -Message 'Please write a long poem.' -MaxOutputTokens 16 -ea Stop } | Should -Not -Throw
            Should -InvokeVerifiable
            $Result.status | Should -Be 'incomplete'
            $Result.output_text | Should -BeExactly 'In the hush'
        }

        It 'The model refuses to respond' {
            Mock -Verifiable -ModuleName $script:ModuleName Invoke-OpenAIHttpRequest -ParameterFilter { -not $Stream } { @'
{
  "id": "resp_67f23ff5",
  "object": "response",
  "created_at": 1743929333,
  "status": "completed",
  "error": null,
  "incomplete_details": null,
  "model": "'gpt-5.6-luna-2024-07-18",
  "output": [
    {
      "type": "message",
      "id": "msg_67f23ff5",
      "status": "completed",
      "role": "assistant",
      "content": [
        {
          "type": "refusal",
          "refusal": "I'm sorry, I can't assist with that."
        }
      ]
    }
  ],
  "previous_response_id": null,
  "text": {
    "format": {
      "type": "text"
    }
  },
  "metadata": {}
}
'@ }
            { $script:Result = Request-Response -Message 'test' -ea Stop } | Should -Not -Throw
            Should -InvokeVerifiable
            $Result.output_text | Should -BeNullOrEmpty
            $Result.output[0].content[0].refusal | Should -BeExactly "I'm sorry, I can't assist with that."
        }

        It 'Stream output' {
            Mock -ModuleName $script:ModuleName Invoke-OpenAIHttpRequest -ParameterFilter { $Stream } {
                '{"type":"response.output_text.delta","item_id":"msg_e83","output_index":0,"content_index":0,"delta":"Hello"}',
                '{"type":"response.output_text.delta","item_id":"msg_e83","output_index":0,"content_index":0,"delta":"ECHO"}'
            }
            $Result = Request-Response -Message 'test' -Stream -ea Stop
            Should -InvokeVerifiable
            $Result | Should -HaveCount 2
            $Result[0] | Should -BeExactly 'Hello'
            $Result[1] | Should -BeExactly 'ECHO'
        }

        It 'Background Stream' {
            Mock -Verifiable -ModuleName $script:ModuleName Invoke-OpenAIHttpRequest -ParameterFilter { $Stream } {
                @'
{
    "type": "response.created",
    "sequence_number": 0,
    "response": {
        "id": "resp_abc123",
        "object": "response",
        "created_at": 1748915156,
        "status": "queued",
        "background": true,
        "error": null,
        "model": "gpt-4o-2024-08-06",
        "output": [],
        "previous_response_id": null,
        "store": true,
        "text": {"format": {"type": "text"}}
    }
}
'@
            }
            { $script:Result = Request-Response -Message 'test' -Stream -Background -ea Stop } | Should -Not -Throw
            Should -Invoke -CommandName Invoke-OpenAIHttpRequest -ParameterFilter { $Stream } -ModuleName $script:ModuleName -Times 1 -Exactly
            $Result.id | Should -Be 'resp_abc123'
            $Result.output | Should -HaveCount 0
            $Result.LastUserMessage | Should -BeExactly 'test'
        }

        It 'Stream output as object' {
            Mock -ModuleName $script:ModuleName Invoke-OpenAIHttpRequest -ParameterFilter { $Stream } {
                '{"type":"response.created","response":{"id":"resp_e83","object":"response","created_at":1743930702,"status":"in_progress","model":"gpt-4o-mini-2024-07-18","output":[]}}',
                '{"type":"response.output_text.delta","item_id":"msg_e83","output_index":0,"content_index":0,"delta":"Hello"}',
                '{"type":"response.output_text.delta","item_id":"msg_e83","output_index":0,"content_index":0,"delta":"ECHO"}',
                '{"type":"response.completed","response":{"id":"resp_e83","object":"response","created_at":1743930702,"status":"completed","model":"gpt-4o-mini-2024-07-18","output":[]}}'
            }
            $Result = Request-Response -Message 'test' -Stream -StreamOutputType 'object' -ea Stop
            Should -InvokeVerifiable
            $Result | Should -HaveCount 4
            $Result[0] | Should -BeOfType [pscustomobject]
            $Result[0].type | Should -Be 'response.created'
            $Result[1] | Should -BeOfType [pscustomobject]
            $Result[1].type | Should -Be 'response.output_text.delta'
            $Result[2] | Should -BeOfType [pscustomobject]
            $Result[2].type | Should -Be 'response.output_text.delta'
            $Result[3] | Should -BeOfType [pscustomobject]
            $Result[3].type | Should -Be 'response.completed'
        }

        It 'Output as raw response' {
            $Response_json = @'
{
  "id": "resp_abcd1234",
  "object": "response",
  "created_at": 1743924446,
  "status": "completed",
  "model": "gpt-4o-mini-2024-07-18",
  "output": [
    {
      "type": "message",
      "id": "msg_abcd1234",
      "status": "completed",
      "role": "assistant",
      "content": [
        {
          "type": "output_text",
          "text": "I can help with a variety of things!",
          "annotations": []
        }
      ]
    }
  ],
  "metadata": {}
}
'@
            Mock -Verifiable -ModuleName $script:ModuleName Invoke-OpenAIHttpRequest -ParameterFilter { -not $Stream } { $Response_json }
            { $script:Result = Request-Response -Message 'Hello' -OutputRawResponse -ea Stop } | Should -Not -Throw
            Should -InvokeVerifiable
            $Result | Should -BeOfType [string]
            $Result | Should -BeExactly $Response_json
        }

        It 'Image input' {
            Mock -Verifiable -ModuleName $script:ModuleName Invoke-OpenAIHttpRequest -ParameterFilter { -not $Stream } { @'
{
  "id": "resp_d014",
  "object": "response",
  "created_at": 1743931953,
  "status": "completed",
  "model": "gpt-4o-mini-2024-07-18",
  "output": [
    {
      "type": "message",
      "id": "msg_d014",
      "status": "completed",
      "role": "assistant",
      "content": [
        {
          "type": "output_text",
          "text": "This is an illustration of two donuts.",
          "annotations": []
        }
      ]
    }
  ],
  "text": {
    "format": {
      "type": "text"
    }
  },
  "metadata": {}
}
'@ }

            { $script:Result = Request-Response `
                    -Message 'What is this?' `
                    -Images ($script:TestData + '/sweets_donut.png') `
                    -Model 'gpt-6-luna' -ea Stop } | Should -Not -Throw
            Should -InvokeVerifiable
            $Result.LastUserMessage | Should -BeExactly 'What is this?'
            $Result.output_text | Should -BeExactly 'This is an illustration of two donuts.'
            $Result.History[0].content[1].image_url | Should -Match 'data:image/png;base64,'
        }

        It 'File input' {
            Mock -Verifiable -ModuleName $script:ModuleName Invoke-OpenAIHttpRequest -ParameterFilter { -not $Stream } { @'
{
  "id": "resp_26266",
  "object": "response",
  "created_at": 1743937620,
  "status": "completed",
  "model": "'gpt-5.6-luna-2024-07-18",
  "output": [
    {
      "type": "message",
      "id": "msg_26266",
      "status": "completed",
      "role": "assistant",
      "content": [
        {
          "type": "output_text",
          "text": "\u3053\u306e\u6587\u7ae0\u3067\u306f\u3001\u8a9e\u3002",
          "annotations": []
        }
      ]
    }
  ],
  "text": {
    "format": {
      "type": "text"
    }
  },
  "metadata": {}
}
'@ }

            { $script:Result = Request-Response `
                    -Message 'Summarize this text in Japanese' `
                    -Files ($script:TestData + '/日本語テキスト.txt') `
                    -Model 'gpt-6-luna' -ea Stop } | Should -Not -Throw
            Should -InvokeVerifiable
            $Result.LastUserMessage | Should -BeExactly 'Summarize this text in Japanese'
            $Result.output_text | Should -Not -BeNullOrEmpty
        }

        It 'Web Search' {
            Mock -Verifiable -ModuleName $script:ModuleName Invoke-OpenAIHttpRequest -ParameterFilter { -not $Stream } { @'
{
  "id": "resp_3cfb",
  "object": "response",
  "created_at": 1743938395,
  "status": "completed",
  "model": "'gpt-5.6-luna-2024-07-18",
  "output": [
    {
      "type": "web_search_call",
      "id": "ws_3cfb",
      "status": "completed"
    },
    {
      "type": "message",
      "id": "msg_3cfb",
      "status": "completed",
      "role": "assistant",
      "content": [
        {
          "type": "output_text",
          "text": "Here are the top three recent tech news stories",
          "annotations": [
            {
              "type": "url_citation",
              "start_index": 262,
              "end_index": 426,
              "url": "https://technews.example.com/tech/news1?utm_source=openai",
              "title": "ICYMI: the week's 7 biggest tech stories from the Nintendo Switch 2 launch to Microsoft turning 50"
            },
            {
              "type": "url_citation",
              "start_index": 963,
              "end_index": 1095,
              "url": "https://technews.example.com/technology/news2/?utm_source=openai",
              "title": "Yahoo strikes deal to sell TechCrunch to investment firm"
            }
          ]
        }
      ]
    }
  ],
  "parallel_tool_calls": true,
  "previous_response_id": null,
  "text": {
    "format": {
      "type": "text"
    }
  },
  "tool_choice": "auto",
  "tools": [
    {
      "type": "web_search_preview",
      "search_context_size": "low",
      "user_location": {
        "type": "approximate",
        "city": "London",
        "country": "GB",
        "region": "London",
        "timezone": "Europe/London"
      }
    }
  ],
  "metadata": {}
}
'@ }

            { $script:Result = Request-Response `
                    -Message 'List recent top 3 tech news.' `
                    -UseWebSearchTool `
                    -WebSearchContextSize low `
                    -WebSearchAllowedDomains @('techradar.com', 'theguardian.com', 'theregister.com') `
                    -WebSearchUserLocationCountry 'GB' `
                    -WebSearchUserLocationCity 'London' `
                    -WebSearchUserLocationRegion 'London' `
                    -WebSearchUserLocationTimeZone 'Europe/London' `
                    -ea Stop } | Should -Not -Throw
            Should -InvokeVerifiable
            $Result.output[1].content[0].annotations | Should -HaveCount 2
            $Result.output_text | Should -Not -BeNullOrEmpty
        }

        It 'Conversation State' {
            Mock -Verifiable -ModuleName $script:ModuleName Invoke-OpenAIHttpRequest -ParameterFilter { -not $Stream } { @'
{
  "id": "resp_7e5a5",
  "object": "response",
  "created_at": 1743938395,
  "status": "completed",
  "model": "'gpt-5.6-luna-2024-07-18",
  "output": [
    {
      "type": "message",
      "id": "msg_7e5a5",
      "status": "completed",
      "role": "assistant",
      "content": [
        {
          "type": "output_text",
          "text": "The currency used in Thailand is the Thai Baht, abbreviated as THB.",
          "annotations": []
        }
      ]
    }
  ],
  "previous_response_id": null,
  "text": {
    "format": {
      "type": "text"
    }
  },
  "metadata": {}
}
'@ }

            {
                $InObject = [pscustomobject]@{
                    History = @(
                        @{
                            'role'    = 'user'
                            'content' = 'Hi.'
                        },
                        @{
                            'role'    = 'assistant'
                            'content' = 'Hello! How can I help you?'
                        }
                    )
                }
                $script:Result = $InObject | Request-Response -Message 'What currency used in Thailand?' -ea Stop
            } | Should -Not -Throw
            Should -InvokeVerifiable
            $Result.output_text | Should -BeExactly 'The currency used in Thailand is the Thai Baht, abbreviated as THB.'
            $Result.History | Should -HaveCount 4
            $Result.History[0].Role | Should -Be 'user'
            $Result.History[1].Role | Should -Be 'assistant'
            $Result.History[2].Role | Should -Be 'user'
            $Result.History[3].Role | Should -Be 'assistant'
        }

        It 'Sends only the requested reasoning settings for <CaseName>' -TestCases @(
            @{ CaseName = 'context alone'; Options = @{ ReasoningContext = 'current_turn' }; Expected = @{ context = 'current_turn' } }
            @{ CaseName = 'mode alone'; Options = @{ ReasoningMode = 'standard' }; Expected = @{ mode = 'standard' } }
            @{
                CaseName = 'combined settings'
                Options  = @{ ReasoningContext = 'all_turns'; ReasoningMode = 'pro'; ReasoningEffort = 'high'; ReasoningSummary = 'auto' }
                Expected = @{ context = 'all_turns'; mode = 'pro'; effort = 'high'; summary = 'auto' }
            }
        ) {
            param($Options, $Expected)

            $Result = Request-Response -Message 'Hello' @Options -OutputRawResponse -ErrorAction Stop
            $Result.Body.reasoning.Count | Should -Be $Expected.Count
            foreach ($Key in $Expected.Keys) {
                $Result.Body.reasoning[$Key] | Should -BeExactly $Expected[$Key]
            }
        }

        It 'Combines persistent reasoning with other tools and reasoning options' {
            $Result = Request-Response -Message 'Plan' -ReasoningPersistentDeadline 24H -UseClockTool `
                -UseWebSearchTool -ReasoningSummary auto -Background -OutputRawResponse -ErrorAction Stop
            $Result.Body.reasoning.experimental.persistent.deadline | Should -BeExactly '24h'
            $Result.Body.reasoning.summary | Should -BeExactly 'auto'
            $Result.Body.reasoning.ContainsKey('effort') | Should -BeFalse
            $Result.Body.tools.type | Should -Contain 'clock'
            $Result.Body.tools.type | Should -Contain 'web_search'
            $Result.Body.background | Should -BeTrue
        }

        It 'Accepts a custom clock without enabling background mode' {
            $Result = Request-Response -Message 'Plan' -ReasoningPersistentDeadline 24h `
                -CustomTools @{ type = 'clock' } -OutputRawResponse -ErrorAction Stop
            $Result.Body.tools | Should -HaveCount 1
            $Result.Body.tools[0].type | Should -BeExactly 'clock'
            $Result.Body.Contains('background') | Should -BeFalse
        }

        It 'Supports the clock independently of persistent reasoning' {
            $Result = Request-Response -Message 'Time?' -UseClockTool -OutputRawResponse -ErrorAction Stop
            $Result.Body.Contains('reasoning') | Should -BeFalse
            $Result.Body.tools[0].type | Should -BeExactly 'clock'
        }

        It 'Rejects persistent reasoning with <Case> before sending' -TestCases @(
            @{ Case = 'no clock'; Options = @{} }
            @{ Case = 'a duplicate clock'; Options = @{ UseClockTool = $true; CustomTools = @{ type = 'clock' } } }
            @{ Case = 'fixed effort'; Options = @{ UseClockTool = $true; ReasoningEffort = 'none' } }
            @{ Case = 'a conversation'; Options = @{ UseClockTool = $true; Conversation = 'conv_1' } }
            @{ Case = 'explicit truncation'; Options = @{ UseClockTool = $true; Truncation = 'disabled' } }
            @{ Case = 'implicit truncation'; Options = @{ UseClockTool = $true; UseComputerUseTool = $true } }
        ) {
            param($Options)
            { Request-Response -Message 'Plan' -ReasoningPersistentDeadline 24h @Options -ErrorAction Stop } | Should -Throw
            Should -Invoke Invoke-OpenAIHttpRequest -ModuleName $script:ModuleName -Times 0 -Exactly -Scope It
        }

        It 'Preserves deadline and clock items when a turn runs out of time' {
            Mock -ModuleName $script:ModuleName Invoke-OpenAIHttpRequest -ParameterFilter { -not $Stream } {
                '{
                  "status":"incomplete","incomplete_details":{"reason":"reasoning_deadline_exceeded"},
                  "output":[
                    {"type":"reasoning_deadline","id":"rd_1","deadline":"2026-12-13T00:00:00Z","reason":"activated"},
                    {"type":"clock_call","id":"cc_1","call_id":"call_1"},
                    {"type":"clock_call_output","id":"co_1","call_id":"call_1","output":"2026-12-12T00:00:10Z"}
                  ]
                }'
            }
            $Result = Request-Response -Message 'Plan' -UseClockTool -ReasoningPersistentDeadline 24h `
                -WarningVariable Warnings -WarningAction SilentlyContinue -ErrorAction Stop
            "$Warnings" | Should -Match 'reasoning_deadline_exceeded'
            ($Result.History.type -join ',') | Should -BeExactly 'message,reasoning_deadline,clock_call,clock_call_output'
            $Result.History[2].call_id | Should -BeExactly $Result.History[3].call_id
        }

        It 'Batch' {
            Mock -Verifiable -ModuleName $script:ModuleName Invoke-OpenAIHttpRequest -ParameterFilter { -not $Stream } {}
            { $script:Result = Request-Response -Message 'Hello!' -AsBatch -ea Stop } | Should -Not -Throw
            Should -Not -InvokeVerifiable
            $Result.method | Should -Be 'POST'
            $Result.url | Should -Be '/v1/responses'
            $Result.body.model | Should -Be 'gpt-6-luna'
            $Result.body.PSObject.Properties.Name | Should -Not -Contain 'reasoning'
            $Result.body.input[0].content[0].text | Should -Be 'Hello!'
        }

        It 'Input Message is required' {
            Mock -Verifiable -ModuleName $script:ModuleName Invoke-OpenAIHttpRequest -ParameterFilter { -not $Stream } {}
            { Request-Response -Model 'gpt-6-luna' -ea Stop } | Should -Throw 'No message is specified. You must specify one or more messages.'
            Should -Not -InvokeVerifiable
        }

        It 'When specifying a reusable prompt, input message is not required' {
            Mock -Verifiable -ModuleName $script:ModuleName Invoke-OpenAIHttpRequest -ParameterFilter { -not $Stream } { @'
{
  "id": "resp_7e5a5",
  "object": "response",
  "created_at": 1743938395,
  "status": "completed",
  "model": "'gpt-5.6-luna-2024-07-18"
}
'@
            }
            { Request-Response -PromptId 'pmpt_123' -PromptVersion 4 -PromptVariables @{'city' = 'Tokyo' } -ea Stop } | Should -Not -Throw
            Should -InvokeVerifiable
        }

        It 'Preserves mixed audio sources before text and other media' {
            $Paths = foreach ($Ext in 'wav', 'MP3', 'm4a', 'webm', 'ogg') {
                $Path = Join-Path $TestDrive "clip.$Ext"
                [IO.File]::WriteAllBytes($Path, [byte[]](1, 2, 3))
                $Path
            }
            $Sources = @($Paths[0], 'file-recording') + $Paths[1..4]
            $Result = Request-Response -InputAudio $Sources -Message 'Compare' -Images 'file-image' `
                -UseVideoReadTool -VideoFileId 'file-video' -OutputRawResponse -ErrorAction Stop
            $Parts = $Result.Body.input[0].content
            ($Parts.type -join ',') | Should -BeExactly 'input_audio,input_audio,input_audio,input_audio,input_audio,input_audio,input_text,input_image,input_video_reference'
            $Parts[1].file_id | Should -BeExactly 'file-recording'
            $Parts[1].PSObject.Properties.Name | Should -Not -Contain 'audio_url'
            $Parts[0].PSObject.Properties.Name | Should -Not -Contain 'file_id'
            $Parts[1].PSObject.Properties.Name | Should -Not -Contain 'format'
            ($Parts[0, 2, 3, 4, 5].audio_url -join ' ') | Should -BeExactly 'data:audio/wav;base64,AQID data:audio/mpeg;base64,AQID data:audio/mp4;base64,AQID data:audio/webm;base64,AQID data:audio/ogg;base64,AQID'
        }

        It 'Applies <Rate> Hz to PCM and file IDs only' -TestCases @(
            @{ Rate = 8000 }
            @{ Rate = 48000 }
        ) {
            param($Rate)

            $Path = Join-Path $TestDrive 'clip.pcm'
            [IO.File]::WriteAllBytes($Path, [byte[]](0, 0))
            $Result = Request-Response -InputAudio $Path, (Join-Path $script:TestData 'voice_japanese.mp3'), 'file-pcm' `
                -InputAudioSampleRate $Rate -OutputRawResponse -ErrorAction Stop
            $Parts = $Result.Body.input[0].content
            $Parts[0].audio_url | Should -BeExactly 'data:audio/pcm;base64,AAA='
            $Parts[1].PSObject.Properties.Name | Should -Not -Contain 'format'
            foreach ($Part in $Parts[0, 2]) {
                $Part.format.type | Should -BeExactly 'audio/pcm'
                $Part.format.sample_rate | Should -Be $Rate
            }
        }

        It 'Rejects invalid audio inputs before sending a request' {
            $Pcm = Join-Path $TestDrive 'raw.pcm'
            [IO.File]::WriteAllBytes($Pcm, [byte[]](0, 0))
            foreach ($Source in $Pcm, (Join-Path $TestDrive 'missing.mp3'), (Join-Path $script:TestData 'google.png'), 'https://example.com/test.mp3') {
                { Request-Response -InputAudio $Source -ErrorAction Stop } | Should -Throw
            }
            foreach ($Rate in 7999, 48001) {
                { Request-Response -InputAudio $Pcm -InputAudioSampleRate $Rate -ErrorAction Stop } | Should -Throw -ErrorId 'ParameterArgumentValidationError,Request-Response'
            }
            Should -Invoke Invoke-OpenAIHttpRequest -ModuleName $script:ModuleName -Times 0 -Exactly -Scope It
        }

        It 'Retains audio in history for follow-ups and compaction' {
            Mock -ModuleName $script:ModuleName Invoke-OpenAIHttpRequest -ParameterFilter {
                $Body.input.Count -eq 1 -and $Body.input[0].content[0].type -eq 'input_audio'
            } { '{"status":"completed","output":[{"type":"message","role":"assistant","content":[{"type":"output_text","text":"Japanese"}]}]}' }

            $First = Request-Response -InputAudio 'file-speech' -Message 'Language?' -ErrorAction Stop
            $First.LastUserMessage | Should -BeExactly 'Language?'
            $Next = Request-Response -History $First.History -Message 'Summarize' -OutputRawResponse -ErrorAction Stop
            $Compact = Request-ResponseCompaction -History $First.History -OutputRawResponse -ErrorAction Stop
            foreach ($Request in $Next, $Compact) {
                $Request.Body.input[0].content[0].file_id | Should -BeExactly 'file-speech'
                $Request.Body.input[1].content[0].text | Should -BeExactly 'Japanese'
            }
        }

        It 'Combines hosted video references with text, files, images, and other tools' {
            $SecondVideoId = 'file_' + ('B' * 59)
            $Result = Request-Response -Message 'Compare the clips' -Model 'gpt-6.3-astra' `
                -Files 'file-report' -Images 'https://example.com/image.png' `
                -VideoFileId 'file-clipA', $SecondVideoId -UseVideoReadTool -UseWebSearchTool `
                -OutputRawResponse -ErrorAction Stop

            $Body = $Result.Body | ConvertTo-Json -Depth 20 | ConvertFrom-Json
            $Body.tools | Should -HaveCount 2
            $VideoTool = @($Body.tools | Where-Object type -CEQ 'video_read')
            $VideoTool | Should -HaveCount 1
            $VideoTool[0].execution | Should -BeExactly 'server'
            $Body.tools.type | Should -Contain 'web_search'
            $Body.input | Should -HaveCount 1
            $Body.input[0].role | Should -BeExactly 'user'
            $Parts = $Body.input[0].content
            ($Parts.type -join ',') | Should -BeExactly 'input_text,input_file,input_image,input_video_reference,input_video_reference'
            $Parts[3].execution | Should -BeExactly 'server'
            $Parts[3].file_id | Should -BeExactly 'file-clipA'
            $Parts[4].execution | Should -BeExactly 'server'
            $Parts[4].file_id | Should -BeExactly $SecondVideoId
        }

        It 'Keeps video references and server read items in history for follow-ups and compaction' {
            Mock -ModuleName $script:ModuleName Invoke-OpenAIHttpRequest -ParameterFilter {
                -not $Stream -and $Body.input.Count -eq 1 -and $Body.input[0].content[0].type -eq 'input_video_reference'
            } { @'
{
  "id": "resp_video",
  "model": "gpt-6.3-astra",
  "status": "completed",
  "output": [
    {"type": "video_read_call", "id": "vrc_example", "call_id": "call_video", "execution": "server", "file_id": "file-clip", "start_seconds": 0, "end_seconds": 1, "modalities": ["frames"], "status": "completed"},
    {"type": "video_read_call_output", "call_id": "call_video", "execution": "server", "output": "The requested frames were unavailable.", "status": "completed"}
  ]
}
'@ }
            $First = Request-Response -Model 'gpt-6.3-astra' -VideoFileId 'file-clip' -UseVideoReadTool -ErrorAction Stop
            $First.History | Should -HaveCount 3
            ($First.History.type -join ',') | Should -BeExactly 'message,video_read_call,video_read_call_output'
            $First.History[0].content[0].file_id | Should -BeExactly 'file-clip'
            $First.History[1].call_id | Should -BeExactly $First.History[2].call_id
            $First.History[2].output | Should -BeExactly 'The requested frames were unavailable.'

            $FollowUp = Request-Response -Model 'gpt-6.3-astra' -Message 'Check the next second' `
                -History $First.History -UseVideoReadTool -Background -Store $false -OutputRawResponse -ErrorAction Stop
            $FollowUp.Body.tools[0].type | Should -BeExactly 'video_read'
            $FollowUp.Body.background | Should -BeTrue
            $FollowUp.Body.Contains('store') | Should -BeTrue
            $FollowUp.Body.store | Should -BeFalse
            $FollowUp.Body.input[-1].content | Should -HaveCount 1
            $FollowUp.Body.input[-1].content[0].type | Should -BeExactly 'input_text'

            $ExpectedHistory = ConvertTo-Json -InputObject $First.History -Depth 20 -Compress
            ConvertTo-Json -InputObject $FollowUp.Body.input[0..2] -Depth 20 -Compress | Should -BeExactly $ExpectedHistory
            $Compaction = Request-ResponseCompaction -Model 'gpt-6.3-astra' -History $First.History -OutputRawResponse -ErrorAction Stop
            ConvertTo-Json -InputObject $Compaction.Body.input -Depth 20 -Compress | Should -BeExactly $ExpectedHistory
        }

        It 'Sends a stored response follow-up with just text and the explicit video tool' {
            $Result = Request-Response -Message 'What happened next?' -PreviousResponseId 'resp_video' `
                -UseVideoReadTool -OutputRawResponse -ErrorAction Stop

            $Result.Body.previous_response_id | Should -BeExactly 'resp_video'
            $Result.Body.tools | Should -HaveCount 1
            $Result.Body.tools[0].type | Should -BeExactly 'video_read'
            $Result.Body.input[0].content | Should -HaveCount 1
            $Result.Body.input[0].content[0].type | Should -BeExactly 'input_text'
        }

        It 'Leaves video tool selection to CustomTools or the explicit switch' {
            $Default = Request-Response -Message 'Hello' -OutputRawResponse -ErrorAction Stop
            $Default.Body.Contains('tools') | Should -BeFalse

            $Custom = Request-Response -Message 'Hello' -UseVideoReadTool:$false `
                -CustomTools @{ type = 'video_read'; execution = 'client' } -OutputRawResponse -ErrorAction Stop
            $Custom.Body.tools | Should -HaveCount 1
            $Custom.Body.tools[0].type | Should -BeExactly 'video_read'
            $Custom.Body.tools[0].execution | Should -BeExactly 'client'
        }

        It 'Rejects <CaseName> before sending a video request' -TestCases @(
            @{ CaseName = 'a video ID with the switch omitted'; Options = @{ VideoFileId = 'file-clip' }; Message = 'VideoFileId requires UseVideoReadTool.' }
            @{ CaseName = 'a video ID with the switch set to false'; Options = @{ VideoFileId = 'file-clip'; UseVideoReadTool = $false }; Message = 'VideoFileId requires UseVideoReadTool.' }
            @{ CaseName = 'a duplicate CustomTools entry'; Options = @{ UseVideoReadTool = $true; CustomTools = @(@{ type = 'web_search' }, @{ type = 'video_read'; execution = 'server' }) }; Message = 'UseVideoReadTool cannot be combined with a video_read tool in CustomTools.' }
            @{ CaseName = 'Conversation'; Options = @{ UseVideoReadTool = $true; Conversation = 'conv_123' }; Message = 'UseVideoReadTool cannot be combined with Conversation. Use History for local conversation history.' }
            @{ CaseName = 'Background without Store'; Options = @{ UseVideoReadTool = $true; Background = $true }; Message = 'Background mode with UseVideoReadTool requires explicit -Store $false.' }
            @{ CaseName = 'Background with Store set to true'; Options = @{ UseVideoReadTool = $true; Background = $true; Store = $true }; Message = 'Background mode with UseVideoReadTool requires explicit -Store $false.' }
            @{ CaseName = 'Background with PreviousResponseId'; Options = @{ UseVideoReadTool = $true; Background = $true; Store = $false; PreviousResponseId = 'resp_video' }; Message = 'Background mode with UseVideoReadTool cannot be combined with PreviousResponseId.' }
        ) {
            param($Options, $Message)

            { Request-Response -Message 'Inspect the video' @Options -ErrorAction Stop } | Should -Throw $Message
            Should -Invoke Invoke-OpenAIHttpRequest -ModuleName $script:ModuleName -Times 0 -Exactly -Scope It
        }

        It 'Rejects <CaseName> passed as VideoFileId' -TestCases @(
            @{ CaseName = 'whitespace'; InvalidId = ' ' }
            @{ CaseName = 'a path'; InvalidId = 'C:\video.mp4' }
            @{ CaseName = 'a URL'; InvalidId = 'https://example.com/video.mp4' }
            @{ CaseName = 'a trailing newline'; InvalidId = "file-clip`n" }
        ) {
            param($InvalidId)

            { Request-Response -Message 'Inspect the videos' -VideoFileId 'file-valid', $InvalidId -UseVideoReadTool -ErrorAction Stop } |
                Should -Throw -ErrorId 'ParameterArgumentValidationError,Request-Response'
            Should -Invoke Invoke-OpenAIHttpRequest -ModuleName $script:ModuleName -Times 0 -Exactly -Scope It
        }

        It 'Serializes prompt cache diagnostics, prewarming, MCP tunnels, and GPT Image 2.5 options' {
            {
                $script:Result = Request-Response `
                    -Message 'Hello' `
                    -PromptCacheComparisonResponseId 'resp_compare123' `
                    -PromptCachePrewarm `
                    -UseRemoteMCPTool `
                    -RemoteMCPServerLabel 'secure-server' `
                    -RemoteMCPTunnelId 'tnl_123' `
                    -UseImageGenerationTool `
                    -ImageGenerationModel 'gpt-image-2.5-sunburst-2026-09-08' `
                    -ImageGenerationQuality 'xhigh' `
                    -ImageGenerationSize '2048x1024' `
                    -OutputRawResponse `
                    -ea Stop
            } | Should -Not -Throw

            $RequestBody = $Result.Body
            $RequestBody.prompt_cache_options.comparison_response_id | Should -BeExactly 'resp_compare123'
            $RequestBody.prompt_cache_options.prewarm | Should -BeTrue
            $MCPTool = $RequestBody.tools | Where-Object type -EQ 'mcp'
            $MCPTool.tunnel_id | Should -BeExactly 'tnl_123'
            $MCPTool.ContainsKey('server_url') | Should -BeFalse
            $ImageTool = $RequestBody.tools | Where-Object type -EQ 'image_generation'
            $ImageTool.model | Should -BeExactly 'gpt-image-2.5-sunburst-2026-09-08'
            $ImageTool.quality | Should -BeExactly 'xhigh'
            $ImageTool.size | Should -BeExactly '2048x1024'
            $ImageTool.ContainsKey('complexity') | Should -BeFalse
            $ImageTool.ContainsKey('frame_count') | Should -BeFalse
            $ImageTool.ContainsKey('frame_duration_ms') | Should -BeFalse
            $ImageTool.ContainsKey('svg') | Should -BeFalse
        }

        It 'Serializes GPT Image 2.6 <CaseName> tool controls independently of outer reasoning' -TestCases @(
            @{ CaseName = 'GIF'; Format = 'gif'; ModelName = 'gpt-image-2.6-flare'; Options = @{ ImageGenerationFrameCount = 2; ImageGenerationFrameDurationMs = 2000 } }
            @{ CaseName = 'SVG with author'; Format = 'svg'; ModelName = 'gpt-image-2.6-sunburst'; Options = @{ ImageGenerationSvgModel = 'gpt-6'; ImageGenerationSvgReasoningEffort = 'LOW' } }
            @{ CaseName = 'SVG with inherited author'; Format = 'svg'; ModelName = 'gpt-image-2.6-sunburst'; Options = @{ ImageGenerationSvgReasoningEffort = 'MEDIUM' } }
        ) {
            param($Format, $ModelName, $Options)
            $Result = Request-Response -Message 'Draw a circle' -UseImageGenerationTool -ImageGenerationModel $ModelName `
                -ImageGenerationComplexity LOW -ImageGenerationOutputFormat $Format.ToUpperInvariant() `
                -ReasoningEffort high @Options -OutputRawResponse -ErrorAction Stop

            # Check JSON serialization, including SVG author settings and omitted fields.
            $RequestBody = $Result.Body | ConvertTo-Json -Depth 100 | ConvertFrom-Json
            $RequestBody.reasoning.effort | Should -BeExactly 'high'
            $ImageTool = $RequestBody.tools | Where-Object type -EQ 'image_generation'
            $ImageTool.model | Should -BeExactly $ModelName
            $ImageTool.complexity | Should -BeExactly 'low'
            $ImageTool.output_format | Should -BeExactly $Format
            if ($Format -eq 'gif') {
                $ImageTool.frame_count | Should -Be 2
                $ImageTool.frame_duration_ms | Should -Be 2000
                $ImageTool.PSObject.Properties.Name | Should -Not -Contain 'svg'
            }
            else {
                if ($Options.ContainsKey('ImageGenerationSvgModel')) {
                    $ImageTool.svg.model | Should -BeExactly $Options.ImageGenerationSvgModel
                }
                else {
                    $ImageTool.svg.PSObject.Properties.Name | Should -Not -Contain 'model'
                }
                $ImageTool.svg.reasoning.effort | Should -BeExactly $Options.ImageGenerationSvgReasoningEffort.ToLowerInvariant()
                $ImageTool.PSObject.Properties.Name | Should -Not -Contain 'frame_count'
            }
        }

        It 'Rejects specifying both an MCP server URL and tunnel ID' {
            {
                Request-Response `
                    -Message 'Hello' `
                    -UseRemoteMCPTool `
                    -RemoteMCPServerLabel 'server' `
                    -RemoteMCPServerUrl 'https://example.com/mcp' `
                    -RemoteMCPTunnelId 'tnl_123' `
                    -ea Stop
            } | Should -Throw 'RemoteMCPServerUrl and RemoteMCPTunnelId cannot be specified together.'
        }
    }

    It 'When specifying conversation id, input message is not required' {
        Mock -Verifiable -ModuleName $script:ModuleName Invoke-OpenAIHttpRequest -ParameterFilter { -not $Stream } { @'
{
  "id": "resp_7e5a5",
  "object": "response",
  "created_at": 1743938395,
  "status": "completed",
  "model": "'gpt-5.6-luna'-2024-07-18"
}
'@
        }
        { Request-Response -Conversation 'conv_abc123' -ea Stop } | Should -Not -Throw
        Should -InvokeVerifiable
    }

    Context 'Integration tests (online)' -Tag 'Online' {

        BeforeAll {
            Clear-OpenAIContext
        }

        BeforeEach {
            $script:Result = ''

            # To avoid api rate limit
            Start-Sleep -Seconds 3
        }

        It 'Identifies the spoken language from <Source> audio input' -TestCases @(
            @{ Source = 'inline' }
            @{ Source = 'uploaded' }
        ) {
            param($Source)

            $Recording = Join-Path $script:TestData 'voice_japanese.mp3'
            $Upload = $null
            try {
                if ($Source -eq 'uploaded') {
                    $Upload = Add-OpenAIFile -File $Recording -Purpose user_data -ErrorAction Stop
                    $Upload.id | Should -Not -BeNullOrEmpty
                    $Recording = $Upload.id
                }
                $Result = Request-Response -Model 'gpt-6.3-astra' -InputAudio $Recording `
                    -Message 'Identify the spoken language. Reply only with its English name.' `
                    -ReasoningEffort low -MaxOutputTokens 512 -Store $false -TimeoutSec 120 -ErrorAction Stop

                $Result.status | Should -Be 'completed'
                $Result.output_text.Trim() | Should -Match '^Japanese[.]?$'
            }
            finally {
                if ($Upload.id) {
                    Remove-OpenAIFile -FileId $Upload.id -ErrorAction Stop
                }
            }
        }

        It 'Reads uploaded video frames in chronological order' {
            $Video = Add-OpenAIFile -File (Join-Path $script:TestData 'video-read.mp4') -Purpose user_data -ErrorAction Stop
            $Video.id | Should -Not -BeNullOrEmpty
            try {
                $Result = Request-Response -Model 'gpt-6.3-astra' -UseVideoReadTool -VideoFileId $Video.id `
                    -Message 'Use video_read to inspect the frames at 1 and 3 seconds. Reply with only the two English color names in chronological order.' `
                    -ReasoningEffort low -MaxOutputTokens 1024 -Store $false -TimeoutSec 120 -ErrorAction Stop

                $Result.status | Should -Be 'completed'
                $Calls = @($Result.output | Where-Object type -EQ 'video_read_call')
                $Calls.Count | Should -BeGreaterThan 0
                $ReadResults = @($Result.output | Where-Object { $_.type -eq 'video_read_call_output' -and $_.execution -eq 'server' -and $_.status -eq 'completed' })
                $ReadResults.call_id | Should -Contain $Calls[0].call_id
                $Result.output_text | Should -Match '(?is)\bblue\b.*\byellow\b'
            }
            finally {
                Remove-OpenAIFile -FileId $Video.id -ErrorAction Stop
            }
        }

        It 'Simple chat response' {
            { $script:Result = Request-Response -Message 'Hello' -Model 'gpt-6-luna' -ReasoningEffort none -Store $false -TimeoutSec 30 -ea Stop } | Should -Not -Throw
            $Result | Should -BeOfType [pscustomobject]
            $Result.object | Should -Be 'response'
            $Result.output | Should -HaveCount 1
            $Result.created_at | Should -BeOfType [datetime]
            $Result.LastUserMessage | Should -Be 'Hello'
            $Result.output_text | Should -Not -BeNullOrEmpty
            $Result.History[0] | Should -BeOfType [pscustomobject]
            $Result.History[0].Role | Should -Be 'user'
            $Result.History[1] | Should -BeOfType [pscustomobject]
            $Result.History[1].Role | Should -Be 'assistant'
        }

        It 'Completes a persistent reasoning turn with a 24-hour deadline' {
            $Job = Request-Response -Model 'gpt-6.3-astra' -Message 'What is 7 plus 5? Reply with the number only.' `
                -UseClockTool -ReasoningPersistentDeadline 24h -Background -Store $false `
                -MaxOutputTokens 1024 -TimeoutSec 30 -ErrorAction Stop
            try {
                $Limit = [datetime]::UtcNow.AddSeconds(90)
                while ($Job.status -in 'queued', 'in_progress' -and [datetime]::UtcNow -lt $Limit) {
                    Start-Sleep -Seconds 2
                    $Job = Get-Response -ResponseId $Job.id -Primitive -TimeoutSec 20 -ErrorAction Stop
                }
                $Job.status | Should -Be 'completed'
                $Job.output_text | Should -Match '12'
                $Deadline = $Job.output | Where-Object type -EQ 'reasoning_deadline' | Select-Object -First 1
                $Deadline.reason | Should -Be 'activated'
                $Cutoff = [DateTimeOffset]$Deadline.deadline
                ($Cutoff - [DateTimeOffset]$Job.created_at).TotalHours | Should -BeGreaterThan 23.9
                ($Cutoff - [DateTimeOffset]$Job.created_at).TotalHours | Should -BeLessThan 24.1
            }
            finally {
                if ($Job.status -in 'queued', 'in_progress') {
                    Stop-Response -ResponseId $Job.id -TimeoutSec 20 -ErrorAction Stop
                }
            }
        }

        It 'Returns the requested reasoning context and mode' {
            $Result = Request-Response -Model 'gpt-6.2-astra' -Message 'Reply with just OK.' `
                -ReasoningContext current_turn -ReasoningMode standard -ReasoningEffort low `
                -MaxOutputTokens 256 -Store $false -TimeoutSec 60 -ErrorAction Stop

            $Result.status | Should -Be 'completed'
            $Result.reasoning.context | Should -BeExactly 'current_turn'
            $Result.reasoning.mode | Should -BeExactly 'standard'
            $Result.reasoning.effort | Should -BeExactly 'low'
        }

        It 'Simple chat response (Full params)' {
            {
                $param = @{
                    Message          = 'What a defference between C# and C++? Please explain briefly.'
                    DeveloperMessage = 'You are a senior developer.'
                    Model            = 'gpt-6-luna'
                    MaxOutputTokens  = 1024
                    OutputType       = 'text'
                    MetaData         = @{'key1' = 'value1' }
                    ReasoningEffort  = 'high'
                    ReasoningSummary = 'detailed'
                    ReasoningContext = 'all_turns'
                    PromptCacheMode  = 'explicit'
                    PromptCacheTtl   = '30m'
                    SafetyIdentifier = 'safety_id_123'
                    ServiceTier      = 'fast'
                    Verbosity        = 'medium'
                    Store            = $false
                    TimeoutSec       = 30
                    MaxRetryCount    = 3
                }
                $script:Result = Request-Response @param -ea Stop
            } | Should -Not -Throw
            $Result | Should -BeOfType [pscustomobject]
            $Result.object | Should -Be 'response'
            $Result.output | Should -HaveCount 2
            $Result.output_text | Should -Not -BeNullOrEmpty
        }

        It 'Structured Outputs (PowerShell Class)' {
            $SystemMsg = 'You are a helpful math tutor. Guide the user through the solution step by step.'
            $Prompt = 'how can I solve 8x + 7 = -23'
            {
                $param = @{
                    Message          = $Prompt
                    DeveloperMessage = $SystemMsg
                    Model            = 'gpt-6-luna'
                    ReasoningEffort  = 'none'
                    OutputType       = ([MathReasoning])
                    Store            = $false
                    TimeoutSec       = 30
                    MaxRetryCount    = 1
                }
                $script:Result = Request-Response @param -ea Stop
            } | Should -Not -Throw
            $Result.StructuredOutputs | Should -HaveCount 1
            $Result.StructuredOutputs[0].GetType().Name | Should -Be 'MathReasoning'
            $Result.output[-1].content[0].parsed.GetType().Name | Should -Be 'MathReasoning'
            $Result.output[-1].content[0].text | Should -BeOfType ([string])
        }

        It 'Structured Outputs (Json Schema)' {
            $JsonSchema = @'
{
  "$id": "https://example.com/user-info.schema.json",
  "$schema": "https://json-schema.org/draft/2020-12/schema",
  "description": "Basic personal infomation",
  "type": "object",
  "additionalProperties": false,
  "required": ["name", "age", "gender"],
  "properties": {
    "name": {
      "type": "string"
    },
    "age": {
      "type": "integer",
      "minimum": 0
    },
    "gender": {
      "type": "string",
      "enum": ["male", "female"]
    }
  }
}
'@

            {
                $param = @{
                    Message         = "Create a fictitious person's info"
                    Model           = 'gpt-6-luna'
                    ReasoningEffort = 'low'
                    OutputType      = 'json_schema'
                    JsonSchema      = $JsonSchema
                    JsonSchemaName  = 'user-info'
                    Store           = $false
                    TimeoutSec      = 30
                    MaxRetryCount   = 1
                }
                $script:Result = Request-Response @param -ea Stop
            } | Should -Not -Throw
            $Result.output[-1].content[0].text | Should -BeOfType ([string])
        }

        It 'Pipeline input (Conversations)' {
            { $script:First = Request-Response -Message 'What year is it now?' -MaxOutputTokens 500 -ReasoningEffort none -Store $false -TimeoutSec 30 -ea Stop } | Should -Not -Throw
            { $script:Result = $script:First | Request-Response -Message 'What is the date today?' -MaxOutputTokens 500 -ReasoningEffort none -Store $false -TimeoutSec 30 -ea Stop } | Should -Not -Throw
            $Result | Should -BeOfType [pscustomobject]
            $Result.object | Should -Be 'response'
            $Result.History[0].Role | Should -Be 'user'
            $Result.History[0].Content[0].text | Should -Be 'What year is it now?'
            $Result.History[1].Role | Should -Be 'assistant'
            $Result.History[2].Role | Should -Be 'user'
            $Result.History[2].Content[0].text | Should -Be 'What is the date today?'
            $Result.History[3].Role | Should -Be 'assistant'
        }

        It 'Pipeline input (Previous conversation Id)' {
            { $script:First = Request-Response -Message 'Hello' -MaxOutputTokens 20 -Store $true -TimeoutSec 30 -ea Stop } | Should -Not -Throw
            { $script:Result = Request-Response -Message "Do you know Ninomae Ina'nis?" -MaxOutputTokens 64 -PreviousResponseId $script:First.id -Store $false -TimeoutSec 30 -ea Stop } | Should -Not -Throw
            $Result.LastUserMessage | Should -Be "Do you know Ninomae Ina'nis?"
            $Result.output_text | Should -Not -BeNullOrEmpty
        }

        It 'Function calling' {
            $FunctionResult = @'
Ping Source Address Latency(ms) BufferSize(B) Status
---- ------ ------- ----------- ------------- ------
   1 TEST-1 8.8.8.8          10            32 Success
   2 TEST-1 8.8.8.8           9            32 Success
   3 TEST-1 8.8.8.8          10            32 Success
'@

            $FunctionDefinition = @{
                type        = 'function'
                name        = 'Test-Connection'
                description = 'The Test-Connection command sends pings to remote computers and returns replies.'
                parameters  = @{
                    type                 = 'object'
                    properties           = @{
                        'ComputerName' = @{type = 'string'; description = 'Specifies the target host name or ip address, e.g, "8.8.8.8" ' }
                        'Count'        = @{type = 'integer'; description = 'Specifies the number of echo requests to send. The default value is 4.' }
                    }
                    required             = @('ComputerName')
                    additionalProperties = $false
                }
            }

            $Message = 'Ping the Google Public DNS address three times and briefly report the results.'
            { $param = @{
                    Message         = $Message
                    Model           = 'gpt-6-luna'
                    ReasoningEffort = 'none'
                    Functions       = $FunctionDefinition
                    ToolChoice      = 'auto'
                    Store           = $false
                    TimeoutSec      = 30
                }
                $script:Result1 = Request-Response @param -ea Stop
            } | Should -Not -Throw
            $Result1.output[0].name | Should -Be 'Test-Connection'
            $Result1.History[0].Role | Should -Be 'user'
            $Result1.History[1].type | Should -Be 'function_call'

            $ToolCall = $Result1.output[0]
            $Result1.History += [pscustomobject]@{
                type    = 'function_call_output'
                call_id = $ToolCall.call_id
                output  = $FunctionResult
            }

            { $param = @{
                    Model      = 'gpt-6-luna'
                    Functions  = $FunctionDefinition
                    ToolChoice = 'auto'
                    Store      = $false
                    TimeoutSec = 30
                }
                $script:Result2 = $script:Result1 | Request-Response @param -ea Stop
            } | Should -Not -Throw
            $Result2.LastUserMessage | Should -BeExactly $Message
            $Result2.output_text | Should -Not -BeNullOrEmpty
            $Result2.History | Should -HaveCount 4
            $Result2.History[0].Role | Should -Be 'user'
            $Result2.History[1].type | Should -Be 'function_call'
            $Result2.History[2].type | Should -Be 'function_call_output'
            $Result2.History[3].Role | Should -Be 'assistant'
        }

        It 'Custom Tools' {
            $ToolOutput1 = '2025-08-03 20:30'
            $ExpectedPattern = '^(January|February|March|April|May|June|July|August|September|October|November|December)\s+(\d{1,2})(?:st|nd|rd|th)?\s+(\d{4})\s+at\s+(0?[1-9]|1[0-2])(AM|PM)$'

            $CustomTools = @(
                @{
                    'type'        = 'custom'
                    'name'        = 'get_n-days_from_now'
                    'description' = 'Returns the date and time n days from now. The returned format is "YYYY-MM-DD HH:MM".'
                },
                @{
                    'type'        = 'custom'
                    'name'        = 'timestamp'
                    'description' = 'Saves a timestamp in date + time in 24-hr format.'
                    'format'      = @{
                        'type'       = 'grammar'
                        'syntax'     = 'regex'
                        'definition' = $ExpectedPattern
                    }
                }
            )

            $Message = @'
Follow the instructions below and return the result.
STEP1. Use the get_n-days_from_now tool to get the date and time 3 days from now.
STEP2. Use the timestamp tool to save the resulting timestamp in date and time, using 24-hour format.
'@

            $param = @{
                Model       = 'gpt-6-luna'
                CustomTools = $CustomTools
                ToolChoice  = 'required'
                Store       = $false
                TimeoutSec  = 60
            }
            { $script:Result1 = Request-Response @param -Message $Message -ea Stop } | Should -Not -Throw
            $Result1.output[-1].type | Should -Be 'custom_tool_call'
            $Result1.output[-1].name | Should -Be 'get_n-days_from_now'

            $ToolCallId = $Result1.output[1].call_id
            $Result1.History += [pscustomobject]@{
                type    = 'custom_tool_call_output'
                call_id = $ToolCallId
                output  = $ToolOutput1
            }
            $Result1.History = $Result1.History | ? { $_.type -ne 'reasoning' }

            { $script:Result2 = $script:Result1 | Request-Response @param -ea Stop } | Should -Not -Throw
            $Result2.LastUserMessage | Should -BeExactly $Message
            $Result2.output[-1].type | Should -Be 'custom_tool_call'
            $Result2.output[-1].name | Should -Be 'timestamp'
            $Result2.output[-1].input | Should -Match $ExpectedPattern
        }

        It 'Stream output' {
            $params = @{
                Message         = 'Please describe about ChatGPT'
                Model           = 'gpt-6-luna'
                ReasoningEffort = 'none'
                MaxOutputTokens = 512
                Store           = $false
                Stream          = $true
                TimeoutSec      = 30
                ErrorAction     = 'Stop'
            }
            $Result = Request-Response @params | Select-Object -First 10
            $Result | Should -HaveCount 10
        }

        It 'Image input (url)' {
            $RemoteImageUrl = 'https://upload.wikimedia.org/wikipedia/commons/a/a8/Dons_Coaches_coach_1957_Bedford_SB3_Yeates_Europa_NKY_161_at_Aldham_Old_Tyme_Rally_2014.jpg'
            { $script:Result = Request-Response -Model 'gpt-6-luna' -Message "What's in this image?" -Images ($RemoteImageUrl) -ImageDetail Low  -TimeoutSec 30 -Store $false -ea Stop } | Should -Not -Throw
            $Result.object | Should -Be 'response'
            $Result.LastUserMessage | Should -Be "What's in this image?"
            $Result.output_text | Should -Not -BeNullOrEmpty
        }

        It 'Image input (local file)' {
            { $script:Result = Request-Response -Model 'gpt-6-luna' -Message "What's in this image?" -Images ($script:TestData + '/sweets_donut.png') -ImageDetail Low -TimeoutSec 30 -Store $false -ea Stop } | Should -Not -Throw
            $Result.object | Should -Be 'response'
            $Result.LastUserMessage | Should -Be "What's in this image?"
            $Result.output_text | Should -Not -BeNullOrEmpty
        }

        It 'File input (url)' {
            $RemoteFileUrl = 'https://www.berkshirehathaway.com/letters/2024ltr.pdf'
            { $script:Result = Request-Response -Model 'gpt-6-luna' -Message 'Analyze the letter and provide a summary of the key points.' -Files ($RemoteFileUrl) -TimeoutSec 30 -Store $false -ea Stop } | Should -Not -Throw
            $Result.object | Should -Be 'response'
            $Result.LastUserMessage | Should -Be 'Analyze the letter and provide a summary of the key points.'
            $Result.output_text | Should -Not -BeNullOrEmpty
        }

        It 'File input (local file)' {
            { $script:Result = Request-Response -Model 'gpt-6-luna' -Message 'Summarize this text in Japanese' -Files ($script:TestData + '/日本語テキスト.txt') -TimeoutSec 30 -Store $false -ea Stop } | Should -Not -Throw
            $Result.object | Should -Be 'response'
            $Result.LastUserMessage | Should -Be 'Summarize this text in Japanese'
            $Result.output_text | Should -Not -BeNullOrEmpty
        }

        It 'Tools - File search (vector store)' {
            { $script:Result = Request-Response -Model 'gpt-6-luna' -ReasoningEffort 'none' `
                    -Message 'Please breifly describe the flow of setup an Azure Stack HCI demo environment.' `
                    -UseFileSearchTool `
                    -FileSearchVectorStoreIds 'vs_67f3ca64998c81919ab49ba98a827810' `
                    -FileSearchMaxNumberOfResults 10 `
                    -FileSearchRanker 'auto' `
                    -FileSearchScoreThreshold 0.2 `
                    -TimeoutSec 30 -Store $false -ea Stop } | Should -Not -Throw
            $Result.object | Should -Be 'response'
            $Result.LastUserMessage | Should -Not -BeNullOrEmpty
            $Result.output_text | Should -Not -BeNullOrEmpty
            $Result.output[0].type | Should -Be 'file_search_call'
            $Result.output[1].type | Should -Be 'message'
            $Result.output[1].content[0].annotations.Count | Should -BeGreaterOrEqual 1
        }

        It 'Tools - Web Search' {
            { $script:Result = Request-Response -Model 'gpt-6-luna' -ReasoningEffort 'none' `
                    -Message 'Please tell me some interesting recent tech stories.' `
                    -UseWebSearchTool `
                    -WebSearchAllowedDomains @('techradar.com', 'theguardian.com', 'theregister.com') `
                    -WebSearchContextSize 'low' `
                    -TimeoutSec 60 -Store $false -ea Stop } | Should -Not -Throw
            $Result.object | Should -Be 'response'
            $Result.LastUserMessage | Should -Not -BeNullOrEmpty
            $Result.output_text | Should -Not -BeNullOrEmpty
            $Result.output[0].type | Should -Be 'web_search_call'
            $Result.output[-1].type | Should -Be 'message'
            $Result.output[-1].content[0].annotations.Count | Should -BeGreaterOrEqual 1
        }

        It 'Tools - Computer Use' {
            {
                $param = @{
                    Message            = 'Check whether the Filters panel is open. If it is not open, click Show filters. Then type penguin in the search box. Use the computer tool for UI interaction.'
                    Model              = 'gpt-6-sol'
                    UseComputerUseTool = $true
                    ComputerUseType    = 'computer'
                    Store              = $false
                    TimeoutSec         = 30
                }

                $script:Result = Request-Response @param -ea Stop } | Should -Not -Throw
            $Result.object | Should -Be 'response'
            $Result.LastUserMessage | Should -Be 'Check whether the Filters panel is open. If it is not open, click Show filters. Then type penguin in the search box. Use the computer tool for UI interaction.'
            $Result.output.type | Should -Contain 'computer_call'
        }

        It 'Tools - Remote MCP' {
            {
                $param = @{
                    Message                  = 'How does microsoft/markitdown convert pptx to markdown?'
                    Model                    = 'gpt-6-luna'
                    UseRemoteMCPTool         = $true
                    RemoteMCPServerLabel     = 'DeepWiki'
                    RemoteMCPServerUrl       = 'https://mcp.deepwiki.com/mcp'
                    RemoteMCPRequireApproval = 'always'
                    RemoteMCPHeaders         = @{ 'X-Debug-Key' = '1234567890' }  # Only for test, no meaning
                    Store                    = $false
                    TimeoutSec               = 30
                }

                $script:Result = Request-Response @param -ea Stop } | Should -Not -Throw
            $Result.object | Should -Be 'response'
            $Result.LastUserMessage | Should -Be 'How does microsoft/markitdown convert pptx to markdown?'
            $Result.output[-1].type | Should -Be 'mcp_approval_request'
        }

        It 'Tools - Code Interpreter' {
            {
                $param = @{
                    Message                = "How Many R's in 'Strawberry'? Solve it use with Python tools."
                    Model                  = 'gpt-6-luna'
                    UseCodeInterpreterTool = $true
                    ToolChoice             = 'required'
                    Store                  = $false
                    TimeoutSec             = 30
                }

                $script:Result = Request-Response @param -ea Stop } | Should -Not -Throw
            $Result.object | Should -Be 'response'
            $Result.output.type | Should -Contain 'code_interpreter_call'
        }

        It 'Tools - Image Generation' {
            {
                $param = @{
                    Message                          = 'Create an illustration of a young man wearing a brown bucket hat, holding a cola in his left hand and chicken in his right hand.'
                    Model                            = 'gpt-6-luna'
                    UseImageGenerationTool           = $true
                    ImageGenerationOutputFormat      = 'jpeg'
                    ImageGenerationQuality           = 'low'
                    ImageGenerationSize              = '1024x1024'
                    ImageGenerationOutputCompression = 80
                    Store                            = $false
                    TimeoutSec                       = 150
                }

                $script:Result = Request-Response @param -ea Stop } | Should -Not -Throw
            $Result.object | Should -Be 'response'
            $Result.output.type | Should -Contain 'image_generation_call'
        }

        It 'Tools - Shell' {
            {
                $param = @{
                    Message      = 'List all files that the size is larger than 100MB in /var/logs'
                    Model        = 'gpt-6-luna'
                    UseShellTool = $true
                    Store        = $false
                    TimeoutSec   = 30
                }

                $script:Result = Request-Response @param -ea Stop } | Should -Not -Throw
            $Result.object | Should -Be 'response'
            $Result.output.type | Should -Contain 'shell_call'
        }
    }


}
