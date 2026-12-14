import mysql from 'mysql2/promise';
import dotenv from 'dotenv';

dotenv.config();

// Mendukung nama variabel DB_NAME/DB_USER yang dipakai pada .env,
// serta alias DB_DATABASE/DB_USERNAME untuk kompatibilitas.
const database = process.env.DB_NAME || process.env.DB_DATABASE;
const user = process.env.DB_USER || process.env.DB_USERNAME;

if (!database) {
  throw new Error('DB_NAME wajib diisi pada file .env.');
}

export const pool = mysql.createPool({
  host: process.env.DB_HOST || '127.0.0.1',
  port: Number(process.env.DB_PORT || 3306),
  database,
  user: user || 'root',
  password: process.env.DB_PASSWORD || '',
  waitForConnections: true,
  connectionLimit: 10,
  namedPlaceholders: true,
  decimalNumbers: true
});

export async function assertDatabase() {
  const [rows] = await pool.query('SELECT DATABASE() AS database_name');
  if (!rows?.[0]?.database_name) {
    throw new Error('Database MySQL belum terpilih.');
  }
  return rows[0].database_name;
}
