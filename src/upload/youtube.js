const fs = require("fs");
const { google } = require("googleapis");
const authService = require("../services/authService");

function getUploadPrivacyStatus() {
  const value = (process.env.YOUTUBE_DEFAULT_PRIVACY_STATUS || "private").toLowerCase();
  const allowed = new Set(["private", "unlisted", "public"]);
  if (!allowed.has(value)) {
    throw new Error("YOUTUBE_DEFAULT_PRIVACY_STATUS must be private, unlisted, or public.");
  }
  return value;
}

async function uploadToYoutube(account, videoPath, title, description, tags = []) {
  const accessToken = await authService.refreshYouTubeToken(account);

  const oauth2Client = authService.getYouTubeOAuth2Client();
  oauth2Client.setCredentials({ access_token: accessToken });

  const youtube = google.youtube({ version: "v3", auth: oauth2Client });

  const tagsArray = Array.isArray(tags) ? tags : (tags ? tags.split(",").map(t => t.trim()) : []);
  const privacyStatus = getUploadPrivacyStatus();
  const res = await youtube.videos.insert({
    part: "snippet,status",
    requestBody: {
      snippet: {
        title: title.substring(0, 100),
        description: (description || "") + "\n\n#Shorts",
        tags: tagsArray,
        categoryId: "25",
      },
      status: {
        privacyStatus,
        selfDeclaredMadeForKids: false,
      },
    },
    media: {
      body: fs.createReadStream(videoPath),
    },
  });

  const videoId = res.data.id;
  console.log(`YouTube [${account.account_name}] uploaded with ${privacyStatus} visibility: https://youtube.com/shorts/${videoId}`);
  return videoId;
}

module.exports = { uploadToYoutube };
