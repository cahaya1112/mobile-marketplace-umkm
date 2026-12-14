import express from 'express';
import cors from 'cors';
import helmet from 'helmet';
import rateLimit from 'express-rate-limit';
import dotenv from 'dotenv';
import { assertDatabase } from './db.js';
import authRoutes from './routes-auth.js';
import catalogRoutes from './routes-catalog.js';
import commerceRoutes from './routes-commerce.js';
import { authenticate } from './middleware.js';
dotenv.config();

if (!process.env.JWT_SECRET || process.env.JWT_SECRET.length < 32) {
  throw new Error('JWT_SECRET wajib diisi minimal 32 karakter pada .env');
}
const app = express();
app.use(helmet());
const origins = (process.env.CORS_ORIGINS || '').split(',').map(x=>x.trim()).filter(Boolean);
app.use(cors({ origin(origin, cb) { if (!origin || origins.length===0 || origins.includes(origin)) return cb(null,true); cb(new Error('Origin tidak diizinkan CORS')); }, credentials:false }));
app.use(express.json({limit:'1mb'}));
app.use(rateLimit({windowMs:15*60*1000, limit:300, standardHeaders:true, legacyHeaders:false}));
app.get('/api/health', async (_req,res) => res.json({status:'ok',service:'marketplace-umkm-api',database:await assertDatabase()}));
app.use('/api/auth', authRoutes);
app.use('/api/catalog', catalogRoutes);
app.use('/api/cart', authenticate, commerceRoutes.cart);
app.use('/api/orders', authenticate, commerceRoutes.orders);
app.use((req,res)=>res.status(404).json({message:'Endpoint tidak ditemukan.'}));
app.use((err,req,res,_next)=>{
  console.error('[API]', err.message);
  if (err.code==='ER_NO_SUCH_TABLE') return res.status(500).json({message:`Tabel database tidak ditemukan: ${err.sqlMessage || err.message}`});
  res.status(500).json({message:process.env.NODE_ENV==='production'?'Terjadi kesalahan server.':err.message});
});
const port=Number(process.env.PORT||3000);
app.listen(port, async()=>{
  try { console.log(`Marketplace API berjalan pada http://127.0.0.1:${port}/api`); console.log('Database:',await assertDatabase()); }
  catch(e){ console.error('Koneksi database gagal:',e.message); process.exitCode=1; }
});
