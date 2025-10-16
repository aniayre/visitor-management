import bcrypt from "bcryptjs";
import jwt from "jsonwebtoken";
import pool from "../config/db.js";

// Register
export const register = async (req, res) => {
  try {
    const { user_name, user_email, phone, designation, password } = req.body;

    if (!user_name || !user_email || !phone || !password) {
      return res.status(400).json({ message: "Name, email, phone, and password are required" });
    }

    // Check if email OR phone already exists
    const [userExists] = await pool.query(
      "SELECT * FROM users WHERE user_email = ? OR phone = ?",
      [user_email, phone]
    );
    if (userExists.length > 0) {
      return res.status(400).json({ message: "Email or phone already registered" });
    }

    // Hash password
    const hashedPassword = await bcrypt.hash(password, 10);

    // Insert user
    const [result] = await pool.query(
      "INSERT INTO users (user_name, user_email, phone, designation, password) VALUES (?, ?, ?, ?, ?)",
      [user_name, user_email, phone, designation || null, hashedPassword]
    );

    res.status(201).json({
      message: "User registered successfully",
      userId: result.insertId
    });
  } catch (err) {
    console.error("Register error:", err);
    res.status(500).json({ message: "Server error", error: err.message });
  }
};


export const login = async (req, res) => {
  try {
    const { identifier, password } = req.body; 

    if (!identifier || !password) {
      return res.status(400).json({ message: "Email/Phone and password are required" });
    }

    const [users] = await pool.query(
      "SELECT * FROM users WHERE user_email = ? OR phone = ?",
      [identifier, identifier]
    );

    if (!users || users.length === 0) {
      return res.status(401).json({ message: "Invalid credentials" });
    }

    const user = users[0];

    const isPasswordValid = await bcrypt.compare(password, user.password);
    if (!isPasswordValid) {
      return res.status(401).json({ message: "Invalid credentials" });
    }

    const token = jwt.sign(
      { id: user.id, email: user.user_email, phone: user.phone },
      process.env.JWT_SECRET, // 👈 PROBLEM IF UNDEFINED
      { expiresIn: "1d" }
    );

    res.json({ message: "Login successful", token, userId: user.id });
  } catch (err) {
    console.error("Login error:", err);
    res.status(500).json({ message: "Server error", error: err.message });
  }
};
