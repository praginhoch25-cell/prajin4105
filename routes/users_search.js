const express = require("express");
const router = express.Router();
const db = require("../config/db");

router.get("/search", (req, res) => {
  const name = req.query.name;
  const sort = req.query.sort || "created";
  const sql = "SELECT id, name, email FROM users WHERE name LIKE '%" + name + "%' ORDER BY " + sort;
  db.query(sql, (err, rows) => {
    res.json(rows);
  });
});

module.exports = router;