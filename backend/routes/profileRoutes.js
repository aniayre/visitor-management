import express from 'express';


const router = express.Router();
router.get("/profile/:id", async (req, res) => {
  try {
    const userId = req.params.id;
    const [rows] = await pool.query(
      "SELECT name, email, mobile FROM users WHERE id = ?",
      [userId]
    );
    if (rows.length === 0) return res.status(404).json({ message: "User not found" });
    res.json(rows[0]);
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
});


router.put("/profile/:id", async (req, res) => {
  try {
    const { name, mobile } = req.body;
    const userId = req.params.id;
    await pool.query("UPDATE users SET name=?, mobile=? WHERE id=?", [name, mobile, userId]);
    res.json({ message: "Profile updated successfully" });
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
});
router.put("/profile/:id/password", async (req, res) => {
  try {
    const { currentPassword, newPassword } = req.body;
    const userId = req.params.id;

    // If verifying old password is needed
    // const [rows] = await pool.query("SELECT password FROM users WHERE id=?", [userId]);
    // if (!bcrypt.compareSync(currentPassword, rows[0].password)) {
    //   return res.status(400).json({ message: "Current password is incorrect" });
    // }

    // Hash new password
    const bcrypt = await import('bcryptjs');
    const hashedPassword = await bcrypt.hash(newPassword, 10);

    await pool.query("UPDATE users SET password=? WHERE id=?", [hashedPassword, userId]);
    res.json({ message: "Password updated successfully" });
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
});



export default router;



