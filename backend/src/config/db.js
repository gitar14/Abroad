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

  db.run(`
    CREATE TABLE IF NOT EXISTS feedback_tpm (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      id_user INTEGER,
      kritik TEXT NOT NULL,
      saran TEXT NOT NULL,
      status TEXT NOT NULL DEFAULT 'submitted',
      created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
      FOREIGN KEY (id_user) REFERENCES users(id_user)
    )
  `);

  db.run("ALTER TABLE feedback_tpm ADD COLUMN status TEXT NOT NULL DEFAULT 'submitted'", () => {});
});

module.exports = db;
