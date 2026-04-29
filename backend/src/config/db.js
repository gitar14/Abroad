const path = require("path");
const sqlite3 = require("sqlite3").verbose();

const dbPath = path.resolve(__dirname, "../../data/app.db");

const db = new sqlite3.Database(dbPath, (err) => {
  if (err) {
    // eslint-disable-next-line no-console
    console.error("Failed to connect SQLite:", err.message);
    return;
  }
  // eslint-disable-next-line no-console
  console.log("SQLite connected:", dbPath);
});

db.serialize(() => {
  db.run(`
    CREATE TABLE IF NOT EXISTS users (
      id_user INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      email TEXT NOT NULL UNIQUE,
      password_hash TEXT NOT NULL,
      photo_url TEXT
    )
  `);
});

module.exports = db;
