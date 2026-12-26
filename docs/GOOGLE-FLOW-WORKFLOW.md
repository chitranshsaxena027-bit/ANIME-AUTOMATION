# Google Flow export processing

This repository now has a **manual-import processing path** for videos generated in Google Flow. It does not automate Google Flow itself and does not use Gemini, Pexels, or Pixabay APIs.

## What it does

1. You generate the anime clip in Google Flow using your existing subscription.
2. Export/download the MP4 from Flow.
3. Put the file somewhere that provides a **direct, publicly downloadable HTTPS URL**. Do not use a preview/share page that requires sign-in or displays an HTML page.
4. In GitHub, open **Actions → Process Google Flow Export → Run workflow**.
5. Enter the direct video URL and a title.
6. When the run finishes, download the `anime-short-<run number>` artifact. It contains:
   - `final.mp4`: H.264/AAC, 1080×1920, 30 fps
   - `metadata.json`: source/output probe details and publication status

## Current limits

- Input must be a direct HTTPS download URL accessible without a login. A normal Google Drive sharing/preview URL may not work; the workflow deliberately fails rather than pretending it downloaded a video.
- Maximum source size: 500 MB.
- Maximum duration: 180 seconds.
- The processor center-crops to 9:16. If your Flow export is landscape or square, parts of the frame may be cropped. Keep the important character/action centered.
- This workflow preserves source audio when present. It does not generate Hindi voiceover, subtitles, story scripts, or character consistency.
- It does not publish to YouTube, Instagram, or TikTok. Publishing remains disabled until each platform's credentials and upload requirements are configured and tested.
- GitHub-hosted runners and artifact storage have usage limits. This is not a permanent media archive.

## Security

Never put API keys, OAuth tokens, passwords, or private character assets in this public repository. Do not paste private or authenticated URLs into workflow logs. The workflow only accepts HTTPS URLs and does not store credentials.
