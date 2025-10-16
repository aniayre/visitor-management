import { Router } from 'express';
const router = Router();

router.get('/dashboard', (_req, res) => {
  res.json({ message: 'Protected route accessed' });
});

export default router; // ✅ Only export the router
