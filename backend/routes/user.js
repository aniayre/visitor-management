// routes/user.js
import express from "express";
import pool from "../config/db.js";
const router = express.Router();

// Get profile of logged-in user
router.get("/profile/:id", async (req, res) => {
  try {
    const userId = req.params.id;
    const [rows] = await pool.query("SELECT name, email, phone FROM users WHERE id = ?", [userId]);
    if (rows.length === 0) return res.status(404).json({ message: "User not found" });
    res.json(rows[0]);
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
});
