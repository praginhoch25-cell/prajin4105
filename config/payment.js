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