# Responses integration tests

## Audio understanding

The two Online cases reuse [voice_japanese.mp3](../TestData/voice_japanese.mp3) from the audio transcription tests without conversion. On 2026-12-12, `gpt-6.3-astra` identified the spoken language as Japanese in both cases. One sent the MP3 as an inline data URL. The other used a Files API ID with purpose `user_data` and confirmed deletion after the test.

Run only these two paid tests with the full name filter alone.

```powershell
$configuration = . ./PesterConfiguration.ps1
$configuration.Run.Path = './Tests/Responses/Request-Response.tests.ps1'
$configuration.Filter.FullName = '*Identifies the spoken language from * audio input'
Invoke-Pester -Configuration $configuration
```

## Video read integration test

The Online test in `Request-Response.tests.ps1` uses [video-read.mp4](../TestData/video-read.mp4), a silent, synthetic H.264 clip generated once with FFmpeg 9.0.2. It contains 40 frames at 320 × 240 and 10 fps. The first two seconds are blue and the next two seconds are yellow. No user media is included.

```powershell
ffmpeg -n -loglevel error -f lavfi -i "color=blue:s=320x240:r=10:d=2" -f lavfi -i "color=yellow:s=320x240:r=10:d=2" -filter_complex "[0:v][1:v]concat=n=2:v=1:a=0" -c:v libx264 -pix_fmt yuv420p Tests/TestData/video-read.mp4
```

The test uploads the fixture with purpose `user_data`, requests server-side reads at 1 and 3 seconds, and removes the uploaded file in a finally block. The expected color order comes from the source frames. On 2026-12-12 the live test passed with `gpt-6.3-astra`. The response completed, a server-side `video_read_call_output` matched the first `video_read_call` by `call_id`, and the answer contained blue followed by yellow. The Files API confirmed deletion after the test.

Run only this paid test from the repository root with Pester 6. Use the full name filter alone because adding the Online tag filter also selects other online tests.

```powershell
$configuration = . ./PesterConfiguration.ps1
$configuration.Run.Path = './Tests/Responses/Request-Response.tests.ps1'
$configuration.Filter.FullName = '*Reads uploaded video frames in chronological order'
$configuration.Output.Verbosity = 'Detailed'
Invoke-Pester -Configuration $configuration
```
