const express = require("express");
const { register, login, me, submitFeedback, listFeedback } = require("../controllers/authController");
const authMiddleware = require("../middleware/authMiddleware");

const router = express.Router();

router.post("/register", register);
router.post("/login", login);
router.get("/me", authMiddleware, me);
router.post("/feedback", authMiddleware, submitFeedback);
router.get("/feedback", authMiddleware, listFeedback);

module.exports = router;
