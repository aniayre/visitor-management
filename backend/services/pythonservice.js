import axios from "axios";
import FormData from "form-data";
import fs from "fs";

const PYTHON_API = "http://localhost:5000";

// Static image upload
export async function sendImageToPython(imagePath) {
  const form = new FormData();
  form.append("image", fs.createReadStream(imagePath));

  const res = await axios.post(`${PYTHON_API}/process`, form, {
    headers: form.getHeaders(),
  });

  return res.data;
}

// Start webcam
export async function startWebcam() {
  const res = await axios.post(`${PYTHON_API}/start_webcam`);
  return res.data;
}

// Stop webcam
export async function stopWebcam() {
  const res = await axios.post(`${PYTHON_API}/stop_webcam`);
  return res.data;
}
