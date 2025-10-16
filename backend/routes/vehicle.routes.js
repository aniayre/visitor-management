import express from "express";
import mysql from "mysql2/promise";
import multer from "multer";
import path from "path";
import fs from "fs";

const router = express.Router();

// MySQL pool
const pool = mysql.createPool({
  host: "localhost",
  user: "root",
  password: "Aniket@1003",
  database: "schvisitor",
});

// Ensure uploads folder exists
const uploadDir = path.join(process.cwd(), "uploads");
if (!fs.existsSync(uploadDir)) fs.mkdirSync(uploadDir);

// Multer storage config
const storage = multer.diskStorage({
  destination: (req, file, cb) => cb(null, uploadDir),
  filename: (req, file, cb) => {
    const uniqueName = Date.now() + "-" + Math.round(Math.random() * 1e9);
    cb(null, uniqueName + path.extname(file.originalname));
  },
});
const upload = multer({ storage });

// ---------------- Add vehicle ----------------
router.post(
  "/add-vehicle",
  upload.fields([
    { name: "vehicle_photo", maxCount: 1 },
    { name: "insurance_photo", maxCount: 1 },
    { name: "rc_book_photo", maxCount: 1 },
    { name: "driving_licence_photo", maxCount: 1 },
  ]),
  async (req, res) => {
    try {
      const {
        vehicle_number,
        driver_name,
        driver_phone,
        driving_licence_number,
      } = req.body;

      // Required validation
      if (
        !vehicle_number ||
        !driver_name ||
        !driver_phone ||
        !driving_licence_number ||
        !req.files["vehicle_photo"]
      ) {
        return res
          .status(400)
          .json({ success: false, message: "Missing required fields" });
      }

      const vehicle_photo = req.files["vehicle_photo"][0].path;
      const insurance_photo = req.files["insurance_photo"]
        ? req.files["insurance_photo"][0].path
        : null;
      const rc_book_photo = req.files["rc_book_photo"]
        ? req.files["rc_book_photo"][0].path
        : null;
      const driving_licence_photo = req.files["driving_licence_photo"]
        ? req.files["driving_licence_photo"][0].path
        : null;

      const query = `
        INSERT INTO vehicles 
        (vehicle_number, driver_name, driver_phone, driving_licence_number, vehicle_photo, insurance_photo, rc_book_photo, driving_licence_photo, created_at)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, NOW())
      `;

      const [result] = await pool.execute(query, [
        vehicle_number,
        driver_name,
        driver_phone,
        driving_licence_number,
        vehicle_photo,
        insurance_photo,
        rc_book_photo,
        driving_licence_photo,
      ]);

      res.json({ success: true, message: "Vehicle added successfully", id: result.insertId });
    } catch (err) {
      console.error("Error adding vehicle:", err);
      res.status(500).json({ success: false, message: "Database error" });
    }
  }
);

// ---------------- Get all vehicles ----------------
router.get("/get-vehicle", async (req, res) => {
  try {
    const [rows] = await pool.query(
      "SELECT * FROM vehicles ORDER BY created_at DESC"
    );

    const vehicles = rows.map((r) => ({
      id: r.id,
      vehicleNumber: r.vehicle_number,
      driverName: r.driver_name,
      driverPhone: r.driver_phone,
      dlNumber: r.driving_licence_number,
      vehiclePhoto: r.vehicle_photo
        ? `${req.protocol}://${req.get("host")}/${r.vehicle_photo.replace(/\\/g, "/")}`
        : null,
      insurancePhoto: r.insurance_photo
        ? `${req.protocol}://${req.get("host")}/${r.insurance_photo.replace(/\\/g, "/")}`
        : null,
      rcBookPhoto: r.rc_book_photo
        ? `${req.protocol}://${req.get("host")}/${r.rc_book_photo.replace(/\\/g, "/")}`
        : null,
      drivingLicencePhoto: r.driving_licence_photo
        ? `${req.protocol}://${req.get("host")}/${r.driving_licence_photo.replace(/\\/g, "/")}`
        : null,
      createdAt: r.created_at,
      status: r.out_time ? "out" : "in",
      inTime: r.created_at,
      outTime: r.out_time,
    }));

    res.json({ success: true, vehicles });
  } catch (err) {
    console.error("Error fetching vehicles:", err);
    res.status(500).json({ success: false, message: "Database error" });
  }
});

// ---------------- Mark vehicle exit ----------------
router.put("/:id/exit", async (req, res) => {
  try {
    const { id } = req.params;
    const outTime = new Date();

    await pool.execute("UPDATE vehicles SET out_time = ? WHERE id = ?", [
      outTime,
      id,
    ]);

    res.json({ success: true, outTime });
  } catch (err) {
    console.error("Error updating vehicle exit:", err);
    res.status(500).json({ success: false, message: "Database error" });
  }
});

export default router;
