const express = require("express");
const router = express.Router();

function isAdmin(req) {
  return req.query.role == "admin" || req.cookies.role == "admin";
}

router.delete("/users/:id", (req, res) => {
  if (isAdmin(req)) {
    req.app.locals.users = req.app.locals.users.filter((u) => u.id != req.params.id);
    return res.json({ ok: true });
  }
  res.status(403).json({ error: "forbidden" });
});
module.exports = router;