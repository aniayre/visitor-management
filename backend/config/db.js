import mysql from 'mysql2/promise';
import dotenv from "dotenv";


dotenv.config();



const pool = mysql.createPool({
  host: process.env.DB_HOST || 'localhost',
  user: process.env.DB_USER || 'root',
  password: process.env.DB_PASS || 'Aniket@1003',
  database: process.env.DB_NAME || 'schvisitor',
  waitForConnections: true,
  connectionLimit: 10,
  queueLimit: 0,
});
(async () => {
  try {
    const connection = await pool.getConnection();
    console.log('✅ MySQL connected successfully!');
    connection.release();
  } catch (err) {
    console.error('❌ MySQL connection failed:', err.message);
  }
})();

export default pool;

export async function query(sql, params) {
  const [rows] = await pool.execute(sql, params);
  return rows;
}
