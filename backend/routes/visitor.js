// routes/visitor.js
import express from "express";
import fs from "fs";
import path from "path";
import multer from "multer";
import pool from "../config/db.js";


const router = express.Router();


/* --------------------------- Multer Setup --------------------------- */
const storage = multer.diskStorage({
  destination: (_req, file, cb) => {
    let folder = "uploads/others"; // default
    if (file.fieldname === "visitorPhoto") folder = "stored_images";
    else if (file.fieldname === "id_photo_path") folder = "uploads/id_cards";

    // ensure folder exists
    fs.mkdirSync(path.join(process.cwd(), folder), { recursive: true });
    cb(null, folder);
  },
  filename: (_req, file, cb) => {
    cb(null, `${file.fieldname}_${Date.now()}_${file.originalname}`);
  },
});

// **Important:** Accept exactly these fields
const upload = multer({ storage });
const cpUpload = upload.fields([
  { name: "visitorPhoto", maxCount: 1 },
  { name: "id_photo_path", maxCount: 1 },
  { name: "vehiclePhoto", maxCount: 1 },
]);

/* ---------------------- Helper: Public URL Maker ---------------------- */
function makePublicUrl(filePath, req) {
  return `${req.protocol}://${req.get("host")}/${filePath.replace(/\\/g, "/")}`;
}
router.post("/add", cpUpload, async (req, res) => {
  const connection = await pool.getConnection();
  try {
    const { name, email, phone, gender, govid, empid, purposeid, inbyid, outbyid, guests, qrToken } = req.body;

    if (!name || !phone) {
      return res.status(400).json({ message: "Name and Phone are required" });
    }

    const visitorPhotoFile = req.files?.visitorPhoto?.[0];
    const idPhotoFile = req.files?.id_photo_path?.[0];

    const visitorPhotoPath = visitorPhotoFile ? visitorPhotoFile.path : null;
    const idPhotoPath = idPhotoFile ? idPhotoFile.path : null;

    await connection.beginTransaction();

    // Add visitor and get transactionId (via stored procedure)
    const sql = `CALL sp_add_or_update_visitor(
      ?, ?, ?, ?, ?, ?, ?, NOW(), NULL, ?, ?, ?, ?
    )`;
    const params = [
      name,
      email,
      phone,
      gender,
      govid || null,
      empid || null,
      purposeid || null,
      visitorPhotoPath,
      inbyid || null,
      outbyid || null,
      qrToken || null, // <-- pass QR token

    ];

    const [rows] = await connection.query(sql, params);
    const transactionId = rows?.[0]?.[0]?.transactionId;

    if (!transactionId) {
      await connection.rollback();
      return res.status(500).json({ success: false, message: "Failed to get transactionId" });
    }

    // Parse guests JSON
    let guestArray = [];
    if (guests) {
      try {
        guestArray = JSON.parse(guests);
        if (!Array.isArray(guestArray)) guestArray = [];
      } catch (err) {
        console.error("Guest parsing failed:", err);
        guestArray = [];
      }
    }

    // Insert all guests in batch if any
    if (guestArray.length > 0) {
      const values = guestArray
        .filter(g => g && g.trim() !== "")
        .map(g => [transactionId, guestArray.length, g.trim()]);

      if (values.length > 0) {
        await connection.query(
          "INSERT INTO visitor_guests (transactionid, no_of_guests, guest_name) VALUES ?",
          [values]
        );
      }
    }

    // Vehicle info
    const { vehicleNumber, driverName } = req.body;
    const vehiclePhotoFile = req.files?.vehiclePhoto?.[0];
    const vehiclePhotoPath = vehiclePhotoFile ? vehiclePhotoFile.path : null;

    if (vehicleNumber || driverName || vehiclePhotoPath) {
      await connection.query(
        "INSERT INTO visitor_vehicles (transactionid, vehicle_number, driver_name, vehicle_photo_path) VALUES (?, ?, ?, ?)",
        [transactionId, vehicleNumber || null, driverName || null, vehiclePhotoPath || null]
      );
    }

    await connection.commit();

    return res.json({
      success: true,
      message: "Visitor and guests saved successfully",
      transactionId
    });

  } catch (error) {
    await connection.rollback();
    console.error("Visitor Add Error:", error);
    return res.status(500).json({
      success: false,
      message: "Internal Server Error",
      error: error.message
    });
  } finally {
    connection.release();
  }
});

// Fetch current visitors from view
router.get("/current", async (req, res) => {
  try {
    const [rows] = await pool.query("CALL vwcards()");
    const visitors = rows[0].map(r => ({
      id: r.id,  // master visitor ID
      VisitorID: r.TransactionID,
      transactionId: r.TransactionID,
      name: r.name || '',
      email: r.email || '',
      phone: r.phone || '',
      gender: r.gender || '',
      person_to_meet: r.person_to_meet || '',
      purpose: r.purpose || '',
      status: r.OutTime ? 'out' : 'in',
      entry_time: r.InTime ? new Date(r.InTime) : null,
      exit_time: r.OutTime ? new Date(r.OutTime) : null,
      photo_path: r.visitorphoto
        ? `${req.protocol}://${req.get("host")}/${r.visitorphoto.replace(/\\/g, "/")}`
        : null,
      guestCount: r.guestCount || 0,
      guestNames: r.guestNames || '',
      qrToken: r.qrToken || '',
      vehicleNumbers: r.vehicles ? r.vehicles.split(', ').map(v => v.trim().split(' ')[0]) : [],//number only 
    }));
    res.json(visitors);
  } catch (err) {
    console.error("Error fetching all visitors:", err);
    res.status(500).json({ error: "Database error", details: err.message });
  }
});


/* --------------------------- Save Gov ID Record --------------------------- */
router.post("/id-records", upload.single("id_photo_path"), async (req, res) => {
  try {
    const { name, id_type, id_number } = req.body;

    if (!name || !id_type || !id_number) {
      return res.status(400).json({ error: "Missing required fields" });
    }

    if (!req.file) {
      return res.status(400).json({ error: "ID photo is required" });
    }

    // Save only relative path or filename
    const idPhotoPath = path.join("uploads/id_cards", req.file.filename);

    const [result] = await pool.query(
      "INSERT INTO govid (name, id_type, id_number, id_photo_path) VALUES (?, ?, ?, ?)",
      [name, id_type, id_number, idPhotoPath]
    );

    return res.json({
      success: true,
      id: result.insertId,
      name,
      id_type,
      id_number,
      id_photo_path: idPhotoPath,
    });
  } catch (err) {
    console.error("Error saving ID record:", err);
    return res.status(500).json({
      error: "Internal server error",
      details: err.message,
    });
  }
});

/* --------------------------- Get All ID Records --------------------------- */
router.get("/id-records", async (req, res) => {
  try {
    const [rows] = await pool.query("SELECT * FROM govid ORDER BY id DESC");

    const records = rows.map((r) => ({
      ...r,
      id_photo_url: r.id_photo_path
        ? `${req.protocol}://${req.get("host")}/${r.id_photo_path}`
        : null,
    }));

    return res.json(records);
  } catch (err) {
    console.error("Error fetching ID records:", err);
    return res.status(500).json({
      error: "Internal server error",
      details: err.message,
    });
  }
});

/* ============================================================================ 
                             DASHBOARD STATS                               
============================================================================ */
// routes/visitor.js
router.get("/stats", async (_req, res) => {
  try {
    const [rows] = await pool.query("CALL GetVisitorStats()");

    // rows[0] contains the result set from the stored procedure
    res.json({
      totalClients: rows[0][0].totalVisitors,
      todaysVisitors: rows[0][0].todaysVisitors,
      inVisitors: rows[0][0].inVisitors,
    });
  } catch (err) {
    console.error("Error fetching dashboard stats:", err);
    res.status(500).json({ error: "Internal server error", details: err.message });
  }
});

// routes/visitor.js
router.put("/:transactionId/exit", async (req, res) => {
  try {
    const transactionId = req.params.transactionId;

    const [rows] = await pool.query(
      `SELECT * FROM transactionalvisitor 
       WHERE id = ? LIMIT 1`,
      [transactionId]
    );

    if (rows.length === 0) {
      return res.status(404).json({ success: false, message: "Transaction not found" });
    }

    const transaction = rows[0];
    if (transaction.OutTime) {
      return res.status(400).json({ success: false, message: "Already checked out" });
    }

    const now = new Date().toISOString().slice(0, 19).replace("T", " ");
    await pool.query(
      `UPDATE transactionalvisitor 
       SET OutTime = NOW()
       WHERE id = ?`,
      [transactionId]
    );

    res.json({ success: true, message: "Visitor checked out successfully", outTime: now });
  } catch (err) {
    console.error("❌ Exit error:", err);
    res.status(500).json({ success: false, message: "Server error", error: err.message });
  }
});


// ➡️ Add a new visit for an existing visitor (revisit)
router.post("/revisit", async (req, res) => {
  try {
    const { phone, inbyid, empid, purposeid, visitorphoto } = req.body;

    if (!phone || !inbyid) {
      return res.status(400).json({ success: false, message: "Missing required fields for revisit" });
    }

    const relativePhotoPath = visitorphoto
      ? visitorphoto.replace(`${req.protocol}://${req.get("host")}/`, "")
      : null;

    const [result] = await pool.query(
      "CALL sp_addRevisit(?, ?, ?, ?, ?)",
      [phone, inbyid, empid || null, purposeid || null, relativePhotoPath]
    );

    res.json({
      success: true,
      message: "Revisit recorded successfully",
      visitId: result[0]?.visitId
    });
  } catch (err) {
    console.error("❌ Revisit error:", err);
    const msg = err.sqlMessage === 'Visitor not found' ? 'Visitor not found' : 'Internal server error';
    res.status(err.sqlMessage === 'Visitor not found' ? 404 : 500).json({ success: false, message: msg, error: err.message });
  }
});


router.get("/history/:visitorId", async (req, res) => {
  try {
    const { visitorId } = req.params;

    const [rows] = await pool.query("CALL sp_getVisitorHistory(?)", [visitorId]);

    // MySQL returns results in nested arrays with CALL
    res.json({ success: true, data: rows[0] });
  } catch (err) {
    console.error("❌ Error in /history:", err);
    res.status(500).json({ success: false, message: "Internal server error" });
  }
});


// ✅ Get visitor by QR token
router.get("/by-qr/:token", async (req, res) => {
  try {
    const token = req.params.token;

    const [rows] = await pool.query(`CALL GetVisitorByQR(?)`, [token]);

    // Stored procedures in MySQL return results in an array of arrays
    const visitor = rows[0][0];

    if (!visitor) {
      return res.status(404).json({ success: false, message: "QR token not found" });
    }

    res.json({ success: true, data: visitor });
  } catch (error) {
    console.error("Error fetching visitor by QR:", error);
    res.status(500).json({ success: false, message: "Server error" });
  }
});

export default router;