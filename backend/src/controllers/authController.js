const bcrypt = require("bcrypt");
const jwt = require("jsonwebtoken");
const db = require("../config/db");

function signToken(user) {
  return jwt.sign(
    {
      id_user: user.id_user,
      name: user.name,
      email: user.email,
    },
    process.env.JWT_SECRET,
    { expiresIn: process.env.JWT_EXPIRES_IN || "7d" }
  );
}

function mapUser(user) {
  return {
    id_user: user.id_user,
    name: user.name,
    email: user.email,
    photo_url: user.photo_url,
  };
}

function register(req, res) {
  const { name, email, password, photo_url = null } = req.body;

  if (!name || !email || !password) {
    return res.status(400).json({
      success: false,
      message: "name, email, and password are required",
    });
  }

  db.get("SELECT id_user FROM users WHERE email = ?", [email], async (checkErr, existing) => {
    if (checkErr) {
      return res.status(500).json({ success: false, message: "Database error", error: checkErr.message });
    }
    if (existing) {
      return res.status(409).json({ success: false, message: "Email already registered" });
    }

    try {
      const passwordHash = await bcrypt.hash(password, 10);
      db.run(
        "INSERT INTO users (name, email, password_hash, photo_url) VALUES (?, ?, ?, ?)",
        [name, email, passwordHash, photo_url],
        function onInsert(insertErr) {
          if (insertErr) {
            return res.status(500).json({ success: false, message: "Failed to register", error: insertErr.message });
          }

          const user = {
            id_user: this.lastID,
            name,
            email,
            photo_url,
          };
          const token = signToken(user);
          return res.status(201).json({
            success: true,
            message: "Register success",
            data: {
              token,
              user: mapUser(user),
            },
          });
        }
      );
    } catch (hashErr) {
      return res.status(500).json({ success: false, message: "Failed to hash password", error: hashErr.message });
    }
  });
}

function login(req, res) {
  const { email, password } = req.body;

  if (!email || !password) {
    return res.status(400).json({
      success: false,
      message: "email and password are required",
    });
  }

  db.get("SELECT * FROM users WHERE email = ?", [email], async (err, user) => {
    if (err) {
      return res.status(500).json({ success: false, message: "Database error", error: err.message });
    }
    if (!user) {
      return res.status(401).json({ success: false, message: "Invalid credentials" });
    }

    const isMatch = await bcrypt.compare(password, user.password_hash);
    if (!isMatch) {
      return res.status(401).json({ success: false, message: "Invalid credentials" });
    }

    const token = signToken(user);
    return res.json({
      success: true,
      message: "Login success",
      data: {
        token,
        user: mapUser(user),
      },
    });
  });
}

function me(req, res) {
  const { id_user } = req.user;

  db.get("SELECT id_user, name, email, photo_url FROM users WHERE id_user = ?", [id_user], (err, user) => {
    if (err) {
      return res.status(500).json({ success: false, message: "Database error", error: err.message });
    }
    if (!user) {
      return res.status(404).json({ success: false, message: "User not found" });
    }

    return res.json({
      success: true,
      message: "User profile fetched",
      data: user,
    });
  });
}

module.exports = {
  register,
  login,
  me,
};
