import { Router } from 'express';
import bcrypt from 'bcryptjs';
import jwt from 'jsonwebtoken';
import { pool } from './db.js';
import { authenticate, asyncRoute } from './middleware.js';
const router=Router();

router.post('/login', asyncRoute(async(req,res)=>{
  const {email,password}=req.body||{};
  if(!email||!password) return res.status(422).json({message:'Email dan kata sandi wajib diisi.'});
  const [rows]=await pool.execute('SELECT id_pengguna,nama,email,kata_sandi,peran,nomor_telepon FROM pengguna WHERE email=? LIMIT 1',[String(email).trim()]);
  const user=rows[0];
  if(!user || !await bcrypt.compare(String(password),user.kata_sandi||'')) return res.status(401).json({message:'Email atau kata sandi salah.'});
  const payload={id_pengguna:user.id_pengguna,nama:user.nama,email:user.email,peran:user.peran};
  const token=jwt.sign(payload,process.env.JWT_SECRET,{expiresIn:process.env.JWT_EXPIRES_IN||'8h',issuer:'marketplace-umkm-api'});
  res.json({message:'Login berhasil.',token,token_type:'Bearer',expires_in:process.env.JWT_EXPIRES_IN||'8h',user:{...payload,nomor_telepon:user.nomor_telepon}});
}));
router.get('/me',authenticate,asyncRoute(async(req,res)=>{
  const [rows]=await pool.execute('SELECT id_pengguna,nama,email,peran,nomor_telepon FROM pengguna WHERE id_pengguna=?',[req.user.id_pengguna]);
  if(!rows.length) return res.status(401).json({message:'Pengguna tidak ditemukan.'});
  res.json({data:rows[0]});
}));
router.post('/logout',authenticate,(_req,res)=>res.json({message:'Logout berhasil. Hapus token dari penyimpanan klien.'}));
router.post('/register',asyncRoute(async(req,res)=>{
  const {nama,email,password,nomor_telepon}=req.body||{};
  if(!nama||!email||!password||String(password).length<8) return res.status(422).json({message:'Nama, email, dan kata sandi minimal 8 karakter wajib diisi.'});
  const [existing]=await pool.execute('SELECT id_pengguna FROM pengguna WHERE email=?',[String(email).trim()]);
  if(existing.length) return res.status(409).json({message:'Email sudah terdaftar.'});
  const hash=await bcrypt.hash(String(password),12);
  const [result]=await pool.execute("INSERT INTO pengguna (nama,email,kata_sandi,peran,nomor_telepon) VALUES (?,?,?,'PEMBELI',?)",[String(nama).trim(),String(email).trim(),hash,nomor_telepon||null]);
  const user={id_pengguna:result.insertId,nama,email,peran:'PEMBELI',nomor_telepon:nomor_telepon||null};
  const token=jwt.sign({id_pengguna:user.id_pengguna,nama,email,peran:'PEMBELI'},process.env.JWT_SECRET,{expiresIn:process.env.JWT_EXPIRES_IN||'8h'});
  res.status(201).json({message:'Registrasi berhasil.',token,token_type:'Bearer',user});
}));
export default router;
