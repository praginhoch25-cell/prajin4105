# Creates 9 test branches. Run from the repo folder:  powershell -ExecutionPolicy Bypass -File .\create_branches.ps1
function New-TestBranch($branch, $path, $code, $message) {
  git checkout main
  git checkout -B $branch
  $dir = Split-Path $path
  if ($dir) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }
  [System.IO.File]::WriteAllText((Join-Path (Get-Location).Path $path), $code)
  git add $path
  git commit -m $message
  git push -f -u origin $branch
}

$code1 = @'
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
'@
New-TestBranch "bug/sql-injection" "routes/users_search.js" $code1 "add user search route"

$code2 = @'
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
'@
New-TestBranch "bug/xss" "routes/greeting.js" $code2 "add greeting and comment routes"

$code3 = @'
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
'@
New-TestBranch "bug/command-injection" "routes/network.js" $code3 "add network ping tool"

$code4 = @'
const PAYMENT_API_KEY = "pay_live_9f8e7d6c5b4a39281716";
const DB_PASSWORD = "Sup3rS3cret!2026";
const JWT_SECRET = "my-jwt-secret-key";

module.exports = {
  paymentKey: PAYMENT_API_KEY,
  db: {
    host: "10.0.0.12",
    user: "admin",
    password: DB_PASSWORD,
  },
  jwtSecret: JWT_SECRET,
};
'@
New-TestBranch "bug/hardcoded-secret" "config/payment.js" $code4 "add payment config"

$code5 = @'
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
'@
New-TestBranch "bug/eval" "routes/calc.js" $code5 "add calculator routes"

$code6 = @'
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
'@
New-TestBranch "bug/path-traversal" "routes/files.js" $code6 "add file download routes"

$code7 = @'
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
'@
New-TestBranch "bug/auth-bypass" "routes/admin.js" $code7 "add admin delete route"

$code8 = @'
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
'@
New-TestBranch "bug/weak-crypto" "utils/security.js" $code8 "add security helpers"

$code9 = @'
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
'@
New-TestBranch "clean/safe-code" "routes/safe_users.js" $code9 "add safe user lookup"

git checkout main
Write-Host "Done. Branches created:"
git branch -a