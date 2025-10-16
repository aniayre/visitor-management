import express from "express";
import pool from "../config/db.js";

const router = express.Router();

//  Add Helmet
router.post("/add", async (req, res) => {
  try {
    const { helmet_id, color } = req.body;

    if (!helmet_id || !color) {
      return res.status(400).json({ success: false, message: "Missing data" });
    }

    const [result] = await pool.query(
      "INSERT INTO helmets (helmet_id, color) VALUES (?, ?)",
      [helmet_id, color]
    );

    res.status(201).json({
      success: true,
      message: "Helmet added successfully",
      data: { id: result.insertId, helmet_id, color },
    });
  } catch (err) {
    console.error("Error adding helmet:", err);
    res.status(500).json({ success: false, message: "Server error" });
  }
});

//  Get All Helmets
router.get("/current", async (req, res) => {
  try {
    const [rows] = await pool.query("SELECT * FROM helmets ORDER BY id DESC");
    res.json({ success: true, data: rows });
  } catch (err) {
    res.status(500).json({ success: false, message: "Server error" });
  }
});

// DELETE helmet
router.delete("/helmet/:id", async (req, res) => {
  const helmetId = req.params.id;
  try {
    await db.query("DELETE FROM helmets WHERE helmet_id = ?", [helmetId]);
    return res.status(200).json({ success: true, message: "Helmet deleted" });
  } catch (err) {
    console.error(err);
    return res.status(500).json({ success: false, message: "Failed to delete helmet" });
  }
});





router.post("/helmet/assign", (req, res) => {
  const { transactionId, helmetId } = req.body;

  if (!transactionId || !helmetId) {
    return res.status(400).json({ error: "Missing transactionId or helmetId" });
  }

  // Check duplicate
  db.query(
    "SELECT * FROM visitor_helmet_assignments WHERE helmet_id = ? AND collected_at IS NULL",
    [helmetId],
    (err, results) => {
      if (results.length > 0) {
        return res.status(400).json({ error: "Helmet already assigned" });
      }

      // Insert assignment
      db.query(
        "INSERT INTO visitor_helmet_assignments (transactionId, helmet_id) VALUES (?, ?)",
        [transactionId, helmetId],
        (err2) => {
          if (err2) return res.status(500).json({ error: err2 });
          res.json({ success: true, message: "Helmet assigned successfully" });
        }
      );
    }
  );
});


// Collect helmet (mark collected_at)
router.post("/helmet/collect", (req, res) => {
  const { transactionId } = req.body;

  if (!transactionId) {
    return res.status(400).json({ error: "Missing transactionId" });
  }

  db.query(
    "UPDATE visitor_helmet_assignments SET collected_at = NOW() WHERE transactionId = ? AND collected_at IS NULL",
    [transactionId],
    (err, result) => {
      if (err) return res.status(500).json({ error: err });

      if (result.affectedRows === 0) {
        return res.status(404).json({ error: "No active assignment found" });
      }

      res.json({ success: true, message: "Helmet collected successfully" });
    }
  );
});


router.get("/helmet/assigned", (req, res) => {
  const query = `
    SELECT v.id AS transactionId, v.name, v.phone, v.person_to_meet, h.helmet_id, a.assigned_at
    FROM transactionalvisitor v
    LEFT JOIN visitor_helmet_assignments a 
    ON v.id = a.transactionId AND a.collected_at IS NULL
    LEFT JOIN helmets h ON a.helmet_id = h.helmet_id
    WHERE v.status = 'in'
  `;

  db.query(query, (err, results) => {
    res.json(results);
  });
});


export default router;
