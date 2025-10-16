import express from "express";
import cors from "cors";
import dotenv from "dotenv";
import multer from "multer";
import path from "path";

// Import routes
import dropdownRoutes from "./routes/dropdown.js"
import authRoutes from "./routes/authRoutes.js";
import profileRoutes from "./routes/profileRoutes.js";
import visitorRoutes from "./routes/visitor.js";
import vehicleRoutes from "./routes/vehicle.routes.js";
import helmetRoutes from "./routes/helmet.js"

dotenv.config();

const app = express();
const PORT = process.env.PORT || 3000;

// Multer setup for file uploads
const upload = multer({ dest: "uploads/" });

// -------------------- MIDDLEWARE --------------------
app.use(
  cors({
    origin: process.env.CLIENT_URL || "http://localhost:8100",
    methods: ["GET", "POST", "PUT", "DELETE", "OPTIONS"],
    allowedHeaders: ["Content-Type", "Authorization"],
    credentials: true,
  })
);

// Large JSON payloads (base64 images etc.)
app.use(express.json({ limit: "50mb" }));
app.use(express.urlencoded({ limit: "50mb", extended: true }));

// Serve uploaded/static images
app.use("/stored_images", express.static("stored_images"));
app.use("/uploads", express.static(path.join(process.cwd(), "uploads")));
// -------------------- ROUTES --------------------
app.use("/api/auth", authRoutes);
app.use("/api/profile", profileRoutes);
app.use("/api/visitor", visitorRoutes); // main visitor routes
app.use('/api', dropdownRoutes);
app.use("/api/vehicles", vehicleRoutes);
app.use("/api/helmet", helmetRoutes);

// Health check
app.get("/health", (_req, res) => {
  res.json({ status: "ok", message: "Backend running and DB connected" });
});

// Temporary Face Match test
app.post("/api/match-face", (_req, res) => {
  res.json({ success: true, message: "Face matched successfully" });
});

// Process ID image upload
app.post("/visitor/process-id", upload.single("id_photo_path"), (req, res) => {
  if (!req.file) {
    return res
      .status(400)
      .json({ success: false, message: "No image uploaded" });
  }
  res.json({ success: true, filename: req.file.filename });
});



// -------------------- ERROR HANDLERS --------------------
app.use((_req, res) => {
  res.status(404).json({ success: false, message: "Route not found" });
});

app.use((err, _req, res, _next) => {
  console.error("🔥 Server Error:", err.stack);
  res.status(500).json({
    success: false,
    message: "Internal Server Error",
    error: err.message,
  });
});

// -------------------- START SERVER --------------------
app.listen(PORT, '0.0.0.0', () => {
  console.log(`✅ Server running on http://0.0.0.0:${PORT}`);
});

