import { Router } from 'express';
import { pool } from './db.js';
import { asyncRoute } from './middleware.js';
const cart=Router(), orders=Router();
async function cartId(conn,userId,create=true){
 const [r]=await conn.execute('SELECT id_keranjang FROM keranjang WHERE id_pengguna=? LIMIT 1',[userId]);
 if(r.length)return r[0].id_keranjang;
 if(!create)return null;
 const [x]=await conn.execute('INSERT INTO keranjang (id_pengguna) VALUES (?)',[userId]);return x.insertId;
}
cart.get('/',asyncRoute(async(req,res)=>{
 const id=await cartId(pool,req.user.id_pengguna,false); if(!id)return res.json({data:[]});
 const [rows]=await pool.execute(`SELECT ki.id_keranjang_item,ki.id_produk,ki.jumlah,p.nama,p.harga_retail,p.gambar,COALESCE(s.jumlah_stok,0) stok FROM keranjang_item ki JOIN produk p ON p.id_produk=ki.id_produk LEFT JOIN stok s ON s.id_produk=p.id_produk WHERE ki.id_keranjang=? ORDER BY ki.id_keranjang_item DESC`,[id]);
 res.json({data:rows});
}));
cart.post('/items',asyncRoute(async(req,res)=>{
 const productId=Number(req.body?.id_produk), quantity=Math.max(1,Number(req.body?.jumlah)||1);
 const conn=await pool.getConnection();
 try{
  await conn.beginTransaction();
  const id=await cartId(conn,req.user.id_pengguna,true);
  const [p]=await conn.execute('SELECT p.id_produk,COALESCE(s.jumlah_stok,0) stok FROM produk p LEFT JOIN stok s ON s.id_produk=p.id_produk WHERE p.id_produk=? FOR UPDATE',[productId]);
  if(!p.length)throw Object.assign(new Error('Produk tidak ditemukan.'),{status:404});
  if(p[0].stok<quantity)throw Object.assign(new Error('Stok tidak mencukupi.'),{status:409});
  const [old]=await conn.execute('SELECT id_keranjang_item,jumlah FROM keranjang_item WHERE id_keranjang=? AND id_produk=?',[id,productId]);
  if(old.length)await conn.execute('UPDATE keranjang_item SET jumlah=? WHERE id_keranjang_item=?',[old[0].jumlah+quantity,old[0].id_keranjang_item]);
  else await conn.execute('INSERT INTO keranjang_item (id_keranjang,id_produk,jumlah) VALUES (?,?,?)',[id,productId,quantity]);
  await conn.commit();res.status(201).json({message:'Produk ditambahkan ke keranjang.'});
 }catch(e){await conn.rollback();res.status(e.status||500).json({message:e.message});}finally{conn.release();}
}));
cart.patch('/items/:id',asyncRoute(async(req,res)=>{
 const jumlah=Number(req.body?.jumlah);if(!Number.isInteger(jumlah)||jumlah<1)return res.status(422).json({message:'Jumlah minimal 1.'});
 const [r]=await pool.execute(`UPDATE keranjang_item ki JOIN keranjang k ON k.id_keranjang=ki.id_keranjang SET ki.jumlah=? WHERE ki.id_keranjang_item=? AND k.id_pengguna=?`,[jumlah,req.params.id,req.user.id_pengguna]);
 if(!r.affectedRows)return res.status(404).json({message:'Item keranjang tidak ditemukan.'});
 res.json({message:'Jumlah keranjang diperbarui.'});
}));
cart.delete('/items/:id',asyncRoute(async(req,res)=>{
 const [r]=await pool.execute(`DELETE ki FROM keranjang_item ki JOIN keranjang k ON k.id_keranjang=ki.id_keranjang WHERE ki.id_keranjang_item=? AND k.id_pengguna=?`,[req.params.id,req.user.id_pengguna]);
 if(!r.affectedRows)return res.status(404).json({message:'Item keranjang tidak ditemukan.'});
 res.json({message:'Item dihapus.'});
}));
orders.get('/',asyncRoute(async(req,res)=>{
 const [rows]=await pool.execute(`SELECT p.id_pesanan,p.kode_pesanan,p.tanggal_pesanan,sp.id_sub_pesanan,sp.status_sub_pesanan,sp.biaya_pengiriman,sp.nomor_resi,u.id_umkm,u.nama AS nama_umkm,dp.id_detail_pesanan,dp.id_produk,dp.harga_retail,dp.jumlah,pr.nama AS nama_produk FROM pesanan p LEFT JOIN sub_pesanan sp ON sp.id_pesanan=p.id_pesanan LEFT JOIN umkm u ON u.id_umkm=sp.id_umkm LEFT JOIN detail_pesanan dp ON dp.id_sub_pesanan=sp.id_sub_pesanan LEFT JOIN produk pr ON pr.id_produk=dp.id_produk WHERE p.id_pengguna=? ORDER BY p.id_pesanan DESC`,[req.user.id_pengguna]);
 const grouped={};
 for(const r of rows){const k=r.id_pesanan;grouped[k]??={id_pesanan:r.id_pesanan,kode_pesanan:r.kode_pesanan,tanggal_pesanan:r.tanggal_pesanan,sub_pesanan:[]};if(r.id_sub_pesanan){let sub=grouped[k].sub_pesanan.find(x=>x.id_sub_pesanan===r.id_sub_pesanan);if(!sub){sub={id_sub_pesanan:r.id_sub_pesanan,status_sub_pesanan:r.status_sub_pesanan,biaya_pengiriman:r.biaya_pengiriman,nomor_resi:r.nomor_resi,umkm:{id_umkm:r.id_umkm,nama:r.nama_umkm},detail:[]};grouped[k].sub_pesanan.push(sub);}if(r.id_detail_pesanan)sub.detail.push({id_detail_pesanan:r.id_detail_pesanan,id_produk:r.id_produk,nama_produk:r.nama_produk,harga_retail:r.harga_retail,jumlah:r.jumlah});}}
 res.json({data:Object.values(grouped)});
}));
orders.get('/:id/status',asyncRoute(async(req,res)=>{
 const [rows]=await pool.execute(`SELECT p.id_pesanan,p.kode_pesanan,sp.id_sub_pesanan,sp.status_sub_pesanan,sp.nomor_resi,u.nama AS nama_umkm FROM pesanan p JOIN sub_pesanan sp ON sp.id_pesanan=p.id_pesanan JOIN umkm u ON u.id_umkm=sp.id_umkm WHERE p.id_pesanan=? AND p.id_pengguna=?`,[req.params.id,req.user.id_pengguna]);
 if(!rows.length)return res.status(404).json({message:'Pesanan tidak ditemukan.'});
 res.json({data:rows});
}));
export default {cart,orders};
