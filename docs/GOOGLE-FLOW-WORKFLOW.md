# Google Flow export processing

This repository includes a **manual-import processing path** for videos generated in Google Flow. It does not automate Google Flow itself and does not call the Gemini, Pexels, or Pixabay APIs.

## What it does

1. Generate the anime clip in Google Flow using your existing subscription.
2. Export/download the MP4 from Flow.
3. Put the MP4 somewhere that provides a **direct, publicly downloadable HTTPS URL**. A preview/share page that requires sign-in or serves HTML is not a direct download.
4. If you have subtitles, host an SRT file at a second direct HTTPS URL. Hindi Unicode text is supported when the subtitle file is UTF-8.
5. In GitHub, open **Actions → Process Google Flow Export → Run workflow**.
6. Enter the direct MP4 URL, title, and optional SRT URL.
7. Download the `anime-short-<run number>` artifact when the run finishes. It contains:
   - `final.mp4`: H.264/AAC, 1080×1920, 30 fps
   - `thumbnail.jpg`: frame captured from the processed video
   - `metadata.json`: source/output probe details and publication status

## Video processing limits

- MP4 input must be a direct HTTPS download accessible without login.
- Maximum source size: 500 MB.
- Maximum duration: 180 seconds.
- Optional SRT maximum size: 2 MB.
- The processor center-crops to 9:16. Landscape/square footage may lose content at the edges; keep important characters/action near the center.
- Existing source audio is preserved. This workflow does not create narration or write subtitles; it can burn in an SRT file you supply.
- The thumbnail is a frame from the output, not a designed cover.
- GitHub-hosted runners and artifact storage have usage limits. Artifacts are retained for 14 days, not as a permanent media archive.

## Hindi voice preset in the existing dashboard

The app's language presets now include Hindi with Microsoft Edge TTS voice IDs `hi-IN-MadhurNeural` and `hi-IN-SwaraNeural`. Availability depends on the upstream Edge TTS service; it is not a paid Google Flow feature. Select Hindi in the dashboard after this branch is merged.

## Publishing safety

- The existing YouTube uploader now defaults to **private** visibility. To change it, set `YOUTUBE_DEFAULT_PRIVACY_STATUS` to `private`, `unlisted`, or `public` in the server environment. Do not set public until you deliberately want public uploads.
- Instagram publishing is deliberately blocked in this branch. The existing code used a fake placeholder URL; Meta needs a real public HTTPS media URL. A hosting adapter must be implemented and tested before Reels publishing can work.
- No platform publishing is triggered by the Flow processing workflow.

## Security

This repository is public. Never commit API keys, OAuth tokens, passwords, private character reference images, or authenticated URLs. Use GitHub Secrets for credentials. Workflow input URLs should be public, disposable download URLs only; do not put private or signed long-lived links in a public run.
