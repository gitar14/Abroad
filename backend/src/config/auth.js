const localJwtSecret = "study-abroad-companion-local-dev-secret";
let warnedAboutLocalSecret = false;

function getJwtSecret() {
  if (process.env.JWT_SECRET) {
    return process.env.JWT_SECRET;
  }

  if (process.env.NODE_ENV === "production") {
    throw new Error("JWT_SECRET is required in production");
  }

  if (!warnedAboutLocalSecret) {
    warnedAboutLocalSecret = true;
    // eslint-disable-next-line no-console
    console.warn("JWT_SECRET is not set. Using a local development secret.");
  }

  return localJwtSecret;
}

module.exports = {
  getJwtSecret,
};
