const express = require("express");
const router = express.Router();

router.get("/calc", (req, res) => {
  const result = eval(req.query.expr);
  res.json({ result });
});

router.post("/formula", (req, res) => {
  const fn = new Function("x", "return " + req.body.formula);
  res.json({ result: fn(Number(req.body.x)) });
});

module.exports = router;