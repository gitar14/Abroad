const bcrypt = require("bcrypt");
const jwt = require("jsonwebtoken");
const db = require("../config/db");
const { getJwtSecret } = require("../config/auth");

function signToken(user) {
  return jwt.sign(
    {
      id_user: user.id_user,
      name: user.name,
      email: user.email,
    },
    getJwtSecret(),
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
  const body = req.body || {};
  const { password, photo_url = null } = body;
  const name = typeof body.name === "string" ? body.name.trim() : "";
  const email = typeof body.email === "string" ? body.email.trim().toLowerCase() : "";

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
          try {
            const token = signToken(user);
            return res.status(201).json({
              success: true,
              message: "Register success",
              data: {
                token,
                user: mapUser(user),
              },
            });
          } catch (tokenErr) {
            return res.status(500).json({ success: false, message: "Failed to create auth token", error: tokenErr.message });
          }
        }
      );
    } catch (hashErr) {
      return res.status(500).json({ success: false, message: "Failed to hash password", error: hashErr.message });
    }
  });
}

function login(req, res) {
  const body = req.body || {};
  const { password } = body;
  const email = typeof body.email === "string" ? body.email.trim().toLowerCase() : "";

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

    try {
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
    } catch (authErr) {
      return res.status(500).json({ success: false, message: "Login failed", error: authErr.message });
    }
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

function submitFeedback(req, res) {
  const kritik = typeof req.body?.kritik === "string" ? req.body.kritik.trim() : "";
  const saran = typeof req.body?.saran === "string" ? req.body.saran.trim() : "";
  const idUser = req.user?.id_user ?? null;

  if (!kritik || !saran) {
    return res.status(400).json({
      success: false,
      message: "kritik and saran are required",
    });
  }

  db.run(
    "INSERT INTO feedback_tpm (id_user, kritik, saran) VALUES (?, ?, ?)",
    [idUser, kritik, saran],
    function onInsert(err) {
      if (err) {
        return res.status(500).json({ success: false, message: "Failed to submit feedback", error: err.message });
      }

      return res.status(201).json({
        success: true,
        message: "Feedback submitted",
        data: { id: this.lastID },
      });
    }
  );
}

function listFeedback(req, res) {
  const idUser = req.user?.id_user;
  db.all(
    "SELECT id, kritik, saran, status, created_at FROM feedback_tpm WHERE id_user = ? ORDER BY id DESC LIMIT 20",
    [idUser],
    (err, rows) => {
      if (err) {
        return res.status(500).json({ success: false, message: "Failed to load feedback", error: err.message });
      }
      return res.json({
        success: true,
        message: "Feedback history fetched",
        data: rows,
      });
    }
  );
}

module.exports = {
  register,
  login,
  me,
  submitFeedback,
  listFeedback,
};
