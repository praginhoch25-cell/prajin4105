const express = require("express");
const router = express.Router();

router.get("/hello", (req, res) => {
  const name = req.query.name || "guest";
  res.send("<h1>Hello " + name + "</h1>");
});

router.post("/comment", (req, res) => {
  const comment = req.body.comment;
  res.send("<p>Your comment: " + comment + "</p>");
});

module.exports = router;