---
external help file: PSOpenAI-help.xml
Module Name: PSOpenAI
online version: https://github.com/mkht/PSOpenAI/blob/main/Docs/Stop-Response.md
schema: 2.0.0
---

# Stop-Response

## SYNOPSIS
Cancels a background response.

## SYNTAX

```
Stop-Response
    [-ResponseId] <String>
    [-PassThru]
    [-TimeoutSec <Int32>]
    [-MaxRetryCount <Int32>]
    [-ApiBase <Uri>]
    [-ApiKey <SecureString>]
    [-Organization <String>]
    [<CommonParameters>]
```

## DESCRIPTION
Requests cancellation of a response created with `Request-Response -Background`. The API returns the final state if the response has already finished. Use `Remove-Response` to delete a stored response.

## EXAMPLES

### Example 1: Cancel by ID

```powershell
PS C:\> Stop-Response -ResponseId 'resp_abc123'
```

### Example 2: Inspect the result of cancellation

```powershell
PS C:\> $Job = Request-Response -Model 'gpt-6.3-astra' -Message 'Check the schedule for conflicts.' -Background
PS C:\> $Result = $Job | Stop-Response -PassThru
PS C:\> $Result.status
```

## PARAMETERS

### -ResponseId
The ID of the background response to cancel. You can pipe a response object with an `id` property to this command.

```yaml
Type: String
Aliases: InputObject, Id, Response, response_id
Required: True
Position: 0
Accept pipeline input: True (ByPropertyName, ByValue)
```

### -PassThru
Returns the response from the cancellation endpoint. By default the command produces no output.

```yaml
Type: SwitchParameter
Required: False
Position: Named
```

### -TimeoutSec
Maximum time in seconds to wait for the cancellation request. The default is 0 (no timeout).

```yaml
Type: Int32
Required: False
Position: Named
```

### -MaxRetryCount
Maximum retry count for rate limits and server errors, from 0 to 100. The default is 0.

```yaml
Type: Int32
Required: False
Position: Named
```

### -ApiBase
Base URL for the API. Defaults to `https://api.openai.com/v1`.

```yaml
Type: System.Uri
Required: False
Position: Named
```

### -ApiKey
API key as a string or secure string. Defaults to `$global:OPENAI_API_KEY` or `$env:OPENAI_API_KEY`.

```yaml
Type: SecureString
Required: False
Position: Named
```

### -Organization
Organization ID for this request.

```yaml
Type: String
Aliases: OrgId
Required: False
Position: Named
```

## INPUTS

### System.String

### PSOpenAI.Response

## OUTPUTS

### PSOpenAI.Response

Returned only with `-PassThru`.

## RELATED LINKS

[Cancel a response](https://developers.openai.com/api/reference/resources/responses/methods/cancel)
