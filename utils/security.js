const crypto = require("crypto");

function hashPassword(password) {
  return crypto.createHash("md5").update(password).digest("hex");
}

function makeResetToken() {
  return Math.random().toString(36).slice(2);
}

function encrypt(text) {
  const cipher = crypto.createCipher("aes-128-ecb", "static-key-1234");
  return cipher.update(text, "utf8", "hex") + cipher.final("hex");
}
module.exports = { hashPassword, makeResetToken, encrypt };