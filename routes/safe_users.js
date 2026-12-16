const express = require("express");
const router = express.Router();
const db = require("../config/db");

router.get("/user", (req, res) => {
  const id = Number(req.query.id);
  if (!Number.isInteger(id) || id <= 0) {
    return res.status(400).json({ error: "invalid id" });
  }
  db.query("SELECT id, name FROM users WHERE id = ?", [id], (err, rows) => {
    if (err) return res.status(500).json({ error: "server error" });
    res.json(rows);
  });
});
module.exports = router;