---
external help file: PSOpenAI-help.xml
Module Name: PSOpenAI
online version: https://github.com/mkht/PSOpenAI/blob/main/Docs/Request-Response.md
schema: 2.0.0
---

# Request-Response

## SYNOPSIS
Creates a model response.

## SYNTAX

```
Request-Response
    [[-Message] <String>]
    [-Role <String>]
    [-Model <String>]
    [-SystemMessage <String[]>]
    [-DeveloperMessage <String[]>]
    [-Instructions <String>]
    [-Conversation <String>]
    [-PreviousResponseId <String>]
    [-PromptId <String>]
    [-PromptVariables <IDictionary>]
    [-PromptVersion <String>]
    [-Images <String[]>]
    [-ImageDetail <String>]
    [-Files <String[]>]
    [-InputAudio <String[]>]
    [-InputAudioSampleRate <Int32>]
    [-VideoFileId <String[]>]
    [-ToolChoice <Object>]
    [-MaxToolCalls <Int32>]
    [-ParallelToolCalls <Boolean>]
    [-Functions <IDictionary[]>]
    [-CustomTools <IDictionary[]>]
    [-UseFileSearchTool] 
    [-FileSearchVectorStoreIds <String[]>]
    [-FileSearchMaxNumberOfResults <Int32>]
    [-FileSearchRanker <String>]
    [-FileSearchScoreThreshold <Float>]
    [-FileSearchHybridSearchEmbeddingWeight <Float>]
    [-FileSearchHybridSearchTextWeight <Float>]
    [-UseWebSearchTool]
    [-WebSearchType <String>]
    [-WebSearchContextSize <String>]
    [-WebSearchAllowedDomains <String[]>]
    [-WebSearchUserLocationCity <String>]
    [-WebSearchUserLocationCountry <String>]
    [-WebSearchUserLocationRegion <String>]
    [-WebSearchUserLocationTimeZone <String>]
    [-UseVideoReadTool]
    [-UseComputerUseTool]
    [-ComputerUseEnvironment <String>]
    [-ComputerUseDisplayHeight <Int32>]
    [-ComputerUseDisplayWidth <Int32>]
    [-UseRemoteMCPTool]
    [-RemoteMCPServerLabel <String>]
    [-RemoteMCPServerUrl <String>]
    [-RemoteMCPTunnelId <String>]
    [-RemoteMCPServerDescription <String>]
    [-RemoteMCPAllowedTools <Object>]
    [-RemoteMCPRequireApproval <Object>]
    [-RemoteMCPHeaders <IDictionary>]
    [-RemoteMCPAuthorization <String>]
    [-UseConnectorTool]
    [-ConnectorLabel <String>]
    [-ConnectorId <String>]
    [-ConnectorRequireApproval <String>]
    [-ConnectorAuthorization <String>]
    [-UseCodeInterpreterTool]
    [-CodeInterpreterMemoryLimit <String>]
    [-ContainerId <String>]
    [-ContainerFileIds <String[]>]
    [-UseImageGenerationTool]
    [-ImageGenerationModel <String>]
    [-ImageGenerationComplexity <String>]
    [-ImageGenerationFrameCount <Int32>]
    [-ImageGenerationFrameDurationMs <Int32>]
    [-ImageGenerationSvgModel <String>]
    [-ImageGenerationSvgReasoningEffort <String>]
    [-ImageGenerationAction <String>]
    [-ImageGenerationBackGround <String>]
    [-ImageGenerationInputImageMask <String>]
    [-ImageGenerationModeration <String>]
    [-ImageGenerationOutputCompression <Int32>]
    [-ImageGenerationOutputFormat <String>]
    [-ImageGenerationPartialImages <Int32>]
    [-ImageGenerationQuality <String>]
    [-ImageGenerationSize <String>]
    [-UseLocalShellTool]
    [-UseShellTool]
    [-UseClockTool]
    [-UseApplyPatchTool]
    [-Include <String[]>]
    [-Truncation <String>]
    [-Temperature <Float>] 
    [-TopLogprobs <Int32>]
    [-TopP <Float>] 
    [-Store <Boolean>]
    [-Background]
    [-Stream]
    [-StreamOutputType <String>] 
    [-Verbosity <String>]
    [-ReasoningContext <String>]
    [-ReasoningEffort <String>]
    [-ReasoningMode <String>]
    [-ReasoningPersistentDeadline <String>]
    [-ReasoningSummary <String>]
    [-MetaData <IDictionary>]
    [-MaxOutputTokens <Int32>] 
    [-OutputType <Object>]
    [-OutputRawResponse]
    [-JsonSchema <String>]
    [-JsonSchemaName <String>] 
    [-JsonSchemaDescription <String>] 
    [-JsonSchemaStrict <Boolean>] 
    [-ServiceTier <String>]
    [-PromptCacheKey <String>]
    [-PromptCacheMode <String>]
    [-PromptCacheTtl <String>]
    [-PromptCacheComparisonResponseId <String>]
    [-PromptCachePrewarm]
    [-PromptCacheRetention <String>]
    [-SafetyIdentifier <String>]
    [-User <String>]
    [-Organization <String>]
    [-AsBatch]
    [-CustomBatchId <String>] 
    [-TimeoutSec <Int32>]
    [-MaxRetryCount <Int32>]
    [-ApiBase <Uri>] 
    [-ApiKey <SecureString>]
    [-History <Object[]>]
    [<CommonParameters>]
```

## DESCRIPTION
Creates a model response. Provide text, audio, images, files, or uploaded video references to generate text or JSON outputs.

## EXAMPLES

### Example 1: Text input
```powershell
PS C:\> Request-Response "How do I make sauerkraut?" -Model 'gpt-4o' | select output_text
```
```
Making sauerkraut is a simple process that involves fermenting cabbage. ...
```

### Example 2: Image input
```powershell
PS C:\> Request-Response "What is this?" -Images 'C:\donut.png' -Model 'gpt-4o'
```

### Example 3: File input
```powershell
PS C:\> Request-Response "Summarize this document" -Files 'C:\recipient.pdf' -Model 'gpt-4.1'
```

### Example 4: Web search
```powershell
PS C:\> Request-Response "Tell me a recent top 3 tech news." -UseWebSearchTool -Model 'gpt-4o'
```

### Example 5: Streaming output
```powershell
PS C:\> Request-Response "Implement Zeller's congruence in PowerShell." -Stream | Write-Host -NoNewline
```

### Example 6: Analyze an uploaded video
```powershell
PS C:\> $Video = Add-OpenAIFile -File 'clip.mp4' -Purpose user_data
PS C:\> $Response = Request-Response -Model 'gpt-6.3-astra' -Message 'Summarize the clip.' -UseVideoReadTool -VideoFileId $Video.id
PS C:\> $FollowUp = Request-Response -Model 'gpt-6.3-astra' -Message 'When did that happen?' -UseVideoReadTool -History $Response.History
PS C:\> $FollowUp.output_text
```

Keep the uploaded file available for follow-up questions. To ask about multiple videos, pass their file IDs as an array to `-VideoFileId`.

### Example 7: Analyze recordings
```powershell
PS C:\> $Audio = Add-OpenAIFile -File 'meeting.m4a' -Purpose user_data
PS C:\> $Response = Request-Response -Model 'gpt-6.3-astra' -InputAudio 'intro.mp3', $Audio.id -Message 'Compare the background sounds in these recordings.'
PS C:\> $Response.output_text
PS C:\> Request-Response -Model 'gpt-6.3-astra' -InputAudio 'sample.pcm' -InputAudioSampleRate 16000 -Message 'What can you hear?'
```

Keep the uploaded recording available for follow-up questions and remove it with `Remove-OpenAIFile` when finished.

### Example 8: Start a persistent reasoning task (beta)
```powershell
PS C:\> $Job = Request-Response -Model 'gpt-6.3-astra' -Message 'Schedule a round-robin tournament for six teams. Verify that every pair meets exactly once.' -ReasoningPersistentDeadline 24h -UseClockTool -Background
PS C:\> $Result = Get-Response -ResponseId $Job.id
PS C:\> $Result.status
PS C:\> $Result.output | Where-Object type -EQ 'reasoning_deadline'
```

Repeat `Get-Response` while the status is `queued` or `in_progress`. Read `$Result.output_text` when the response completes. To cancel a running background response, use `$Job | Stop-Response -PassThru`.

## PARAMETERS

### -Message
A text input to the model.

```yaml
Type: String
Aliases: UserMessage, input
Required: False
Position: 0
```

### -Role
The role of the message input. One of `user`, `system`, or `developer`. The default is `user`.

```yaml
Type: String
Required: False
Position: Named
```

### -Model
The name of model to use.  
The default value is `gpt-6-luna`.

```yaml
Type: String
Required: False
Position: Named
Accept pipeline input: True (ByPropertyName)
Default value: gpt-6-luna
```

### -SystemMessage
(Instead of this parameter, the use of the `-Instructions` parameter is recommended.)  
Instructions that the model should follow.

```yaml
Type: String[]
Required: False
Position: Named
```

### -DeveloperMessage
(Instead of this parameter, the use of the `-Instructions` parameter is recommended.)  
Instructions that the model should follow.

```yaml
Type: String[]
Required: False
Position: Named
```

### -Instructions
A system (or developer) message inserted into the model's context.

```yaml
Type: String
Required: False
Position: Named
```

### -Conversation
The conversation that this response belongs to. Input items and output items from this response are automatically added to this conversation after this response completes.

```yaml
Type: String
Aliases: conversation_id
Required: False
Position: Named
```

### -PreviousResponseId
The unique ID of the previous response to the model. Use this to create multi-turn conversations.

```yaml
Type: String
Aliases: previous_response_id
Required: False
Position: Named
Accept pipeline input: True (ByPropertyName)
```

### -PromptId
The unique identifier of the prompt template to use.

```yaml
Type: String
Required: False
Position: Named
```

### -PromptVariables
Optional map of values to substitute in for variables in your prompt. 

```yaml
Type: IDictionary
Required: False
Position: Named
```

### -PromptVersion
Optional version of the prompt template.

```yaml
Type: String
Required: False
Position: Named
```

### -Images
A list of images to passing the model. You can specify local image file or remote url.  

```yaml
Type: String[]
Required: False
Position: Named
```

### -ImageDetail
Controls how the model processes the image and generates its textual understanding. You can select from `Low` or `High`.  

```yaml
Type: String
Accepted values: auto, low, high
Required: False
Position: Named
Default value: auto
```

### -Files
A file input to the model.  
You can speciy a list of the local file path, the URL of the file or the ID of the file to be uploaded.

```yaml
Type: String[]
Required: False
Position: Named
```

### -InputAudio
One or more local audio paths or Files API IDs for a model that supports audio understanding, such as `gpt-6.3-astra`. Recordings appear in the user message in the supplied order, before the question. Existing local paths take precedence over file IDs. Remote URLs are unsupported.

Local WAV, MP3, M4A, WebM, Ogg, and raw PCM files are sent as inline Base64 data URLs and retained in local history. For large recordings, upload with `Add-OpenAIFile -Purpose user_data` and pass the file ID. The API enforces a 20-minute limit per recording, 50 MiB per complete data URL, 100 MiB per uploaded recording, and 64 MiB of decoded audio across the request, including earlier turns and tool results.

```yaml
Type: String[]
Aliases: input_audio
Required: False
Position: Named
```

### -InputAudioSampleRate
Sample rate in Hz (8000 to 48000) for mono, signed 16-bit little-endian raw PCM. Required for local `.pcm` files and uploaded raw PCM. When supplied, this rate applies to every file ID in `-InputAudio` and all local `.pcm` files. Local container formats use their embedded metadata. Send uploaded container files in a separate request when specifying a PCM rate.

```yaml
Type: Int32
Required: False
Position: Named
```

### -VideoFileId
One or more Files API IDs for videos uploaded with purpose `user_data`. Each ID starts with lowercase `file`, uses only ASCII letters, digits, hyphens, or underscores, and is at most 64 characters long. Upload local videos with `Add-OpenAIFile` and pass the returned IDs in the desired order. Requires `-UseVideoReadTool`.

```yaml
Type: String[]
Required: False
Position: Named
```

### -ToolChoice
How the model should select which tool (or tools) to use when generating a response.

```yaml
Type: String
Aliases: tool_choice
Required: False
Position: Named
```

### -MaxToolCalls
The maximum number of total calls to built-in tools that can be processed in a response.

```yaml
Type: Int32
Aliases: max_tool_calls
Required: False
Position: Named
```

### -ParallelToolCalls
Whether to allow the model to run tool calls in parallel.

```yaml
Type: Boolean
Aliases: parallel_tool_calls
Required: False
Position: Named
```

### -Functions
A list of functions the model may call.

```yaml
Type: IDictionary[]
Required: False
Position: Named
```

### -CustomTools
A list of custom tools the model may call.

```yaml
Type: IDictionary[]
Required: False
Position: Named
```

### -UseFileSearchTool
If you want to use the File search built-in tool, Should specify this switch as enabled.

```yaml
Type: SwitchParameter
Required: False
Position: Named
```

### -FileSearchVectorStoreIds
The IDs of the vector stores to search.

```yaml
Type: String[]
Required: False
Position: Named
```

### -FileSearchMaxNumberOfResults
The maximum number of results to return.

```yaml
Type: Int32
Required: False
Position: Named
```

### -FileSearchRanker
The ranker to use for the file search.

```yaml
Type: String
Required: False
Position: Named
```

### -FileSearchScoreThreshold
The score threshold for the file search, a number between 0 and 1. Numbers closer to 1 will attempt to return only the most relevant results, but may return fewer results.

```yaml
Type: Float
Required: False
Position: Named
```

### -FileSearchHybridSearchEmbeddingWeight
The weight of the embedding in the reciprocal ranking fusion.

```yaml
Type: Float
Required: False
Position: Named
```

### -FileSearchHybridSearchTextWeight
The weight of the text in the reciprocal ranking fusion.

```yaml
Type: Float
Required: False
Position: Named
```

### -UseWebSearchTool
If you want to use the Web search built-in tool, Should specify this switch as enabled.

```yaml
Type: SwitchParameter
Required: False
Position: Named
```

### -WebSearchType
The type of the web search tool.

```yaml
Type: String
Required: False
Position: Named
```

### -WebSearchContextSize
High level guidance for the amount of context window space to use for the search. One of `low`, `medium`, or `high`. `medium` is the default.

```yaml
Type: String
Accepted values: low, medium, high
Required: False
Position: Named
Default value: medium
```

### -WebSearchAllowedDomains
Allowed domains for the search. If not provided, all domains are allowed. Subdomains of the provided domains are allowed as well.

```yaml
Type: String[]
Required: False
Position: Named
```

### -WebSearchUserLocationCity
Free text input for the city of the user, e.g. `San Francisco`.

```yaml
Type: String
Required: False
Position: Named
```

### -WebSearchUserLocationCountry
The two-letter ISO country code of the user, e.g. `US`.

```yaml
Type: String
Required: False
Position: Named
```

### -WebSearchUserLocationRegion
Free text input for the region of the user, e.g. `California`.

```yaml
Type: String
Required: False
Position: Named
```

### -WebSearchUserLocationTimeZone
The IANA timezone of the user, e.g. `America/Los_Angeles`.

```yaml
Type: String
Required: False
Position: Named
```

### -UseVideoReadTool
Enables server-side video reading with a model that supports it, such as `gpt-6.3-astra`. Supply `-VideoFileId` for new videos. For follow-up questions, specify the switch again and pass `-History` or the ID of a stored response through `-PreviousResponseId`.

Use `-History` in place of `-Conversation`. Background requests require explicit `-Store $false` and use `-History` for prior turns in place of `-PreviousResponseId`. Omit any `video_read` entry in `-CustomTools` when using this switch.

```yaml
Type: SwitchParameter
Required: False
Position: Named
```

### -UseComputerUseTool
If you want to use the Computer-use built-in tool, Should specify this switch as enabled.

```yaml
Type: SwitchParameter
Required: False
Position: Named
```

### -ComputerUseEnvironment
The type of computer environment to control.  
Possible values: `browser`, `mac`, `windows`, `ubuntu`.

```yaml
Type: String
Required: False
Position: Named
```

### -ComputerUseDisplayHeight
The height of the computer display.

```yaml
Type: Int32
Required: False
Position: Named
```

### -ComputerUseDisplayWidth
The width of the computer display.

```yaml
Type: Int32
Required: False
Position: Named
```

### -UseRemoteMCPTool
If you want to use the Remote MCP built-in tool, Should specify this switch as enabled.

```yaml
Type: SwitchParameter
Required: False
Position: Named
```

### -RemoteMCPServerLabel
A label for this MCP server, used to identify it in tool calls.

```yaml
Type: String
Required: False
Position: Named
```

### -RemoteMCPServerUrl
The URL for the MCP server. Specify either this parameter or `-RemoteMCPTunnelId`.

```yaml
Type: String
Required: False
Position: Named
```

### -RemoteMCPTunnelId
The ID of a secure MCP tunnel. Specify either this parameter or `-RemoteMCPServerUrl`.

```yaml
Type: String
Required: False
Position: Named
```

### -RemoteMCPServerDescription
Optional description of the MCP server, used to provide more context.

```yaml
Type: String
Required: False
Position: Named
```

### -RemoteMCPAllowedTools
List of allowed tool names or a filter object.

```yaml
Type: Object
Required: False
Position: Named
```

### -RemoteMCPRequireApproval
Specify which of the MCP server's tools require approval. When you want to specify a single approval policy for all tools. One of `always` or `never`.

```yaml
Type: Object
Required: False
Position: Named
```

### -RemoteMCPHeaders
Optional HTTP headers to send to the MCP server. Use for authentication or other purposes.

```yaml
Type: IDictionary
Required: False
Position: Named
```

### -RemoteMCPAuthorization
An OAuth access token that can be used with a remote MCP server.

```yaml
Type: String
Required: False
Position: Named
```

### -UseConnectorTool
If you want to use the service connector, Should specify this switch as enabled.

```yaml
Type: SwitchParameter
Required: False
Position: Named
```

### -ConnectorLabel
A label for this connector, used to identify it in tool calls.

```yaml
Type: String
Required: False
Position: Named
```

### -ConnectorId
Deprecated for models released after September 1, 2026. Use a remote MCP server URL or secure tunnel instead. The parameter remains available for compatibility with earlier models.

The supported connector ID values are:
- Dropbox: `connector_dropbox`
- Gmail: `connector_gmail`
- Google Calendar: `connector_googlecalendar`
- Google Drive: `connector_googledrive`
- Microsoft Teams: `connector_microsoftteams`
- Outlook Calendar: `connector_outlookcalendar`
- Outlook Email: `connector_outlookemail`
- SharePoint: `connector_sharepoint`

```yaml
Type: String
Required: False
Position: Named
```

### -ConnectorRequireApproval
Specify whether the connector requires approval. One of `always` or `never`.

```yaml
Type: String
Required: False
Position: Named
```

### -ConnectorAuthorization
An OAuth access token that can be used with a service connector.

```yaml
Type: String
Required: False
Position: Named
```

### -UseCodeInterpreterTool
If you want to use the Code Interpreter built-in tool, Should specify this switch as enabled.

```yaml
Type: SwitchParameter
Required: False
Position: Named
```

### -CodeInterpreterMemoryLimit
{{No description provided}}

```yaml
Type: String
Required: False
Position: Named
```

### -ContainerId
The code interpreter container. Can be a container ID or `auto` to use the default container.

```yaml
Type: String
Required: False
Position: Named
Default value: auto
```

### -ContainerFileIds
An optional list of uploaded files to make available to your code.

```yaml
Type: String[]
Required: False
Position: Named
```

### -UseImageGenerationTool
If you want to use the Imagae Generation built-in tool, Should specify this switch as enabled.

```yaml
Type: SwitchParameter
Required: False
Position: Named
```

### -ImageGenerationModel
The image generation model to use, including `gpt-image-2.6-sunburst` and `gpt-image-2.6-flare`. Completion suggestions do not restrict custom model or deployment names.

```yaml
Type: String
Required: False
Position: Named
```

### -ImageGenerationComplexity
Computation spent planning the image: `low`, `medium`, or `high`. Requires `UseImageGenerationTool`. This overrides the outer response's `ReasoningEffort` for image generation only. If omitted, the tool inherits a supported outer reasoning effort or uses the image model's configured default. For SVG output, this controls the reference image, not the SVG author's reasoning.

```yaml
Type: String
Required: False
Position: Named
```

### -ImageGenerationFrameCount
Number of GIF frames, from 2 through 16. Requires `UseImageGenerationTool` and GIF output. If omitted, the API defaults to 9.

```yaml
Type: Int32
Required: False
Position: Named
```

### -ImageGenerationFrameDurationMs
Duration per GIF frame, from 20 through 2000 milliseconds, rounded by the API to 10 ms. Requires `UseImageGenerationTool` and GIF output. If omitted, the API defaults to 200.

```yaml
Type: Int32
Required: False
Position: Named
```

### -ImageGenerationSvgModel
The model used to author SVG output, for example `gpt-6-luna`. Requires `UseImageGenerationTool` and SVG output. When SVG model selection is enabled, omitting this parameter uses the outer response model. Otherwise omit model overrides to use the API's default author. Completed image generation items retain `svg_usage` separately from image rendering usage when returned by the API.

```yaml
Type: String
Required: False
Position: Named
```

### -ImageGenerationSvgReasoningEffort
Reasoning effort for the SVG author, independently of `ImageGenerationComplexity` and the outer response's `ReasoningEffort`. Suggested values are `none`, `minimal`, `low`, `medium`, `high`, `xhigh`, and `max`; support depends on the author model. Requires `UseImageGenerationTool` and SVG output. This can be specified without `ImageGenerationSvgModel` to keep the default author selection. Omit this parameter to use the author's default; no reasoning settings are sent when omitted.

```yaml
Type: String
Required: False
Position: Named
```

### -ImageGenerationAction
Whether to generate a new image or edit an existing image. Default: `auto`.

```yaml
Type: String
Required: False
Position: Named
Default value: auto
```

### -ImageGenerationBackGround
Background type for the generated image. One of `transparent`, `opaque`, or `auto`

```yaml
Type: String
Required: False
Position: Named
Default value: auto
```

### -ImageGenerationInputImageMask
Optional mask for inpainting. Contains image_url (string, optional) and file_id (string, optional).

```yaml
Type: String
Required: False
Position: Named
```

### -ImageGenerationModeration
Moderation level for the generated image. Default: auto

```yaml
Type: String
Required: False
Position: Named
Default value: auto
```

### -ImageGenerationOutputCompression
Compression level for the output image. Default: 100.

```yaml
Type: Int32
Required: False
Position: Named
```

### -ImageGenerationOutputFormat
The output format of the generated image: `png`, `webp`, `jpeg`, `gif`, or `svg`. GIF and SVG require support from the selected model and account. GIF does not support partial images greater than 0, input image masks, or custom output compression. Responses lifecycle events can still be streamed for GIF output.

```yaml
Type: String
Required: False
Position: Named
Default value: png
```

### -ImageGenerationPartialImages
Number of partial images to generate in streaming mode, from 0 (default value) to 3.

```yaml
Type: Int32
Required: False
Position: Named
```

### -ImageGenerationQuality
The quality of the generated image. One of `low`, `medium`, `high`, `xhigh`, `max`, or `auto`, subject to model support.

```yaml
Type: String
Required: False
Position: Named
Default value: auto
```

### -ImageGenerationSize
The size of the generated image. Use `auto` or a `WIDTHxHEIGHT` value supported by the selected image model. GPT Image 2, 2.5, and 2.6 accept supported resolutions; GIF frame and pixel limits also apply.

```yaml
Type: String
Required: False
Position: Named
Default value: auto
```

### -UseLocalShellTool
If you want to use the Local Shell built-in tool, Should specify this switch as enabled.

```yaml
Type: SwitchParameter
Required: False
Position: Named
```

### -UseShellTool
If you want to use the Shell built-in tool, Should specify this switch as enabled.

```yaml
Type: SwitchParameter
Required: False
Position: Named
```

### -UseClockTool
Adds the hosted clock tool. OpenAI returns the current UTC time to the model. The client does not need to handle clock calls. For persistent reasoning, supply this switch or a single `clock` entry in `-CustomTools`. Do not specify both.

```yaml
Type: SwitchParameter
Required: False
Position: Named
```

### -UseApplyPatchTool
If you want to use the Apply Patch built-in tool, Should specify this switch as enabled.

```yaml
Type: SwitchParameter
Required: False
Position: Named
```

### -Include
Specify additional output data to include in the model response.

```yaml
Type: String[]
Required: False
Position: Named
```

### -Truncation
The truncation strategy to use for the model response. `disabled` (default) or `auto`.

```yaml
Type: String
Required: False
Position: Named
Default value: disabled
```

### -Temperature
What sampling temperature to use, between 0 and 2. Higher values like 0.8 will make the output more random.

```yaml
Type: Float
Required: False
Position: Named
```

### -TopLogprobs
An integer between 0 and 20 specifying the number of most likely tokens to return at each token position, each with an associated log probability.

```yaml
Type: Int32
Aliases: top_logprobs
Required: False
Position: Named
```

### -TopP
An alternative to sampling with temperature, called nucleus sampling, where the model considers the results of the tokens with top_p probability mass. So 0.1 means only the tokens comprising the top 10% probability mass are considered.

```yaml
Type: Float
Aliases: top_p
Required: False
Position: Named
```

### -Store
Whether to store the generated model response for later retrieval via API. The default is `$true`.

```yaml
Type: Boolean
Required: False
Position: Named
Default value: True
```

### -Background
Whether to run the model response in the background. The default is `$false`.

```yaml
Type: SwitchParameter
Required: False
Position: Named
```

### -Stream
If set, the model response data will be streamed to the client.

```yaml
Type: SwitchParameter
Required: False
Position: Named
```

### -StreamOutputType
Specifying the format that the function output. This parameter is only valid for the stream output.  
  - `text`   : Output only text deltas that the model generated. (Default)  
  - `object` : Output all events that the API respond.  

```yaml
Type: String
Accepted values: text, object
Required: False
Position: Named
Default value: text
```

### -Verbosity
Controls the verbosity level of the response.  
Valid values are `low`, `medium`, or `high`.  

```yaml
Type: String
Required: False
Position: Named
Default value: medium
```

### -ReasoningContext
Controls which reasoning items the model receives on later turns. Use `current_turn` for the current turn, `all_turns` for all turns, or `auto` to let the model decide. If omitted, the model uses its default.

```yaml
Type: String
Required: False
Position: Named
```

### -ReasoningEffort
Constrains effort on reasoning for reasoning models. Supported values are `none`, `minimal`, `low`, `medium`, `high`, `xhigh`, `max`.  

```yaml
Type: String
Required: False
Position: Named
```

### -ReasoningMode
Sets the reasoning execution mode, such as `standard` or `pro`. Supported modes depend on the model. If omitted, the API selects the default mode.

```yaml
Type: String
Required: False
Position: Named
```

### -ReasoningPersistentDeadline
Enables [persistent reasoning (beta)](https://developers.openai.com/api/docs/guides/persistent-reasoning) on supporting models such as `gpt-6.3-astra`. The only deadline currently supported is `24h`. The model can finish earlier. Queue time and time spent waiting for tools count toward the deadline. Persistent reasoning can increase token usage and cost.

Enable the clock explicitly. Omit `-ReasoningEffort`, `-Conversation`, and `-Truncation`. The computer use switch sets truncation automatically and cannot be combined with persistent reasoning. Multi-agent requests are unsupported. For long tasks, specify `-Background` to avoid client timeouts. The deadline does not change `-TimeoutSec`.

Repeat the reasoning settings and tools when continuing a turn. Use `-PreviousResponseId` for a stored response. For stateless HTTP, specify `-Store $false -Include reasoning.encrypted_content` from the first request and preserve the full ordered history. The latest `reasoning_deadline` item gives the UTC cutoff. Returning a tool result does not reset it. If the deadline expires, check `incomplete_details.reason` for `reasoning_deadline_exceeded`.

```yaml
Type: String
Required: False
Position: Named
```

### -ReasoningSummary
A summary of the reasoning performed by the model. This can be useful for debugging and understanding the model's reasoning process. One of `auto`, `concise` or `detailed`.

```yaml
Type: String
Required: False
Position: Named
```

### -MetaData
Developer-defined tags and values used for filtering completions in the dashboard.

```yaml
Type: IDictionary
Required: False
Position: Named
```

### -MaxOutputTokens
An upper bound for the number of tokens that can be generated for a response.

```yaml
Type: Int32
Aliases: max_output_tokens
Required: False
Position: Named
```

### -OutputType
An object specifying the format that the model must output.  
  - `text`        : Default response format. Used to generate text responses.  
  - `json_schema` : Enables Structured Outputs  
  - `json_object` : Enables the older JSON mode (Not recommended)  

```yaml
Type: Object
Required: False
Position: Named
```

### -OutputRawResponse
If specifies this switch, an output of this function to be a raw response value from the API. (Normally JSON formatted string.)

```yaml
Type: SwitchParameter
Required: False
Position: Named
```

### -JsonSchema
The schema for the response format, described as a JSON Schema object.

```yaml
Type: String
Required: False
Position: Named
```

### -JsonSchemaName
The name of the response format.

```yaml
Type: String
Required: False
Position: Named
```

### -JsonSchemaDescription
A description of what the response format is for, used by the model to determine how to respond in the format.

```yaml
Type: String
Required: False
Position: Named
```

### -JsonSchemaStrict
Whether to enable strict schema adherence when generating the output.

```yaml
Type: Boolean
Required: False
Position: Named
```

### -ServiceTier
Specifies the processing type used for serving the request.

```yaml
Type: String
Aliases: service_tier
Required: False
Position: Named
```

### -PromptCacheKey
Used by OpenAI to cache responses for similar requests to optimize your cache hit rates.

```yaml
Type: String
Aliases: prompt_cache_key
Required: False
Position: Named
```

### -PromptCacheMode
Controls whether OpenAI automatically creates an implicit cache breakpoint. Defaults to implicit. With implicit.

```yaml
Type: String
Aliases: prompt_cache_options.mode
Required: False
Position: Named
```

### -PromptCacheTtl
The minimum lifetime applied to every implicit and explicit cache breakpoint written by the request. Defaults to 30m, which is currently the only supported value. The backend may retain cache entries for longer.

```yaml
Type: String
Aliases: prompt_cache_options.ttl
Required: False
Position: Named
```

### -PromptCacheComparisonResponseId
The response ID to compare against when producing prompt cache diagnostics.

```yaml
Type: String
Aliases: prompt_cache_options.comparison_response_id
Required: False
Position: Named
```

### -PromptCachePrewarm
Prepares the prompt cache without generating output. The option is sent to the server as `prompt_cache_options.prewarm`.

```yaml
Type: SwitchParameter
Aliases: prompt_cache_options.prewarm
Required: False
Position: Named
```

### -PromptCacheRetention
Deprecated. Use `-PromptCacheTtl` instead.

```yaml
Type: String
Aliases: prompt_cache_retention
Required: False
Position: Named
```

### -SafetyIdentifier
A stable identifier used to help detect users of your application that may be violating OpenAI's usage policies. The IDs should be a string that uniquely identifies each user.

```yaml
Type: String
Aliases: safety_identifier
Required: False
Position: Named
```

### -User
(deprecated) This field is being replaced by `SafetyIdentifier` and `PromptCacheKey`.

```yaml
Type: String
Required: False
Position: Named
```

### -Organization
Specifies Organization ID which used for an API request.  
If not specified, it will try to use `$global:OPENAI_ORGANIZATION` or `$env:OPENAI_ORGANIZATION`

```yaml
Type: string
Aliases: OrgId
Required: False
Position: Named
```

### -AsBatch
If this is specified, this cmdlet returns an object for Batch input  
It does not perform an API request to OpenAI. It is useful with `Start-Batch` cmdlet.

```yaml
Type: SwitchParameter
Required: False
Position: Named
Default value: False
```

### -CustomBatchId
A unique id that will be used to match outputs to inputs of batch. Must be unique for each request in a batch.  
This parameter is valid only when the `-AsBatch` swicth is used.

```yaml
Type: String
Required: False
Position: Named
```

### -TimeoutSec
Specifies the timeout in seconds for each HTTP attempt, including reading the response body or stream. Retry delays are excluded.  
The default value is `0` (infinite).

```yaml
Type: Int32
Required: False
Position: Named
Default value: 0
```

### -MaxRetryCount
Number between `0` and `100`.  
Specifies the maximum number of retries if the request fails.  
The default value is `0` (No retry).  
Note : Retries will only be performed if the request fails with a `429 (Rate limit reached)` or `5xx (Server side errors)` error. Other errors (e.g., authentication failure) will not be performed.  

```yaml
Type: Int32
Required: False
Position: Named
Default value: 0
```

### -ApiBase
Specifies an API endpoint URL such like: `https://your-api-endpoint.test/v1`  
If not specified, it will use `https://api.openai.com/v1`

```yaml
Type: System.Uri
Required: False
Position: Named
Default value: https://api.openai.com/v1
```

### -ApiKey
Specifies API key for authentication.  
The type of data should `[string]` or `[securestring]`.  
If not specified, it will try to use `$global:OPENAI_API_KEY` or `$env:OPENAI_API_KEY`

```yaml
Type: Object
Required: False
Position: Named
```

### -History
An object for keeping the conversation history.

```yaml
Type: Object[]
Required: False
Position: Named
Accept pipeline input: True (ByPropertyName)
```

## INPUTS

## OUTPUTS

## NOTES

## RELATED LINKS

[https://developers.openai.com/api/reference/resources/responses/](https://developers.openai.com/api/reference/resources/responses/)
