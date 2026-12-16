const express = require("express");
const fs = require("fs");
const path = require("path");
const router = express.Router();
const BASE = path.join(__dirname, "..", "uploads");

router.get("/download", (req, res) => {
  const file = req.query.file;
  res.sendFile(path.join(BASE, file));
});

router.get("/read", (req, res) => {
  res.send(fs.readFileSync(BASE + "/" + req.query.name, "utf8"));
});
module.exports = router;