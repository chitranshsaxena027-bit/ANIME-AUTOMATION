/**
 * Instagram Reels publishing is intentionally blocked until a real public-media
 * hosting adapter is configured. The Graph API cannot fetch a local filesystem
 * path; passing a made-up URL here would create a broken container or publish job.
 */
async function uploadToInstagram() {
  throw new Error(
    "Instagram publishing is not configured: upload the rendered MP4 to a public HTTPS media host and implement its URL adapter before enabling Reels publishing. No placeholder URL will be sent to Meta."
  );
}

module.exports = { uploadToInstagram };
