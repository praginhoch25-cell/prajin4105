const express = require("express");
const { exec } = require("child_process");
const router = express.Router();

router.get("/ping", (req, res) => {
  const host = req.query.host;
  exec("ping -c 2 " + host, (err, stdout) => {
    res.type("text").send(stdout);
  });
});

module.exports = router;