// routes/dropdown.js
import express from 'express';
import db from '../config/db.js';

const router = express.Router();

// Employees
router.get('/masemp', async (_req, res) => {
  try {
    const [rows] = await db.query('SELECT id AS id, Name AS name FROM masemp');
    res.json(rows);
  } catch (err) {
    console.error('Error fetching employees:', err);
    res.status(500).json({ error: 'Database error' });
  }
});

// Purposes
router.get('/maspurpose', async (_req, res) => {
  try {
    const [rows] = await db.query('SELECT Id AS id, PurposeID AS name FROM maspurpose');
    res.json(rows);
  } catch (err) {
    console.error('Error fetching purposes:', err);
    res.status(500).json({ error: 'Database error' });
  }
});

export default router;
