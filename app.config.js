const base = require("./app.json");

module.exports = ({ config }) => ({
  ...base.expo,
  ...config,
  extra: {
    ...base.expo.extra,
    ...config.extra,
    eas: {
      ...base.expo.extra?.eas,
      ...config.extra?.eas,
      projectId: process.env.EAS_PROJECT_ID || base.expo.extra?.eas?.projectId
    }
  }
});
