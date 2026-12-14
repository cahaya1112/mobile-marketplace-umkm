import { Router } from 'express';
import { pool } from './db.js';
import { asyncRoute } from './middleware.js';
const router=Router();
const productSelect=`SELECT p.id_produk,p.nama,p.deskripsi,p.harga_retail,p.berat_gram,p.gambar,
 k.id_kategori,k.nama AS nama_kategori,u.id_umkm,u.nama AS nama_umkm,u.deskripsi AS deskripsi_umkm,u.alamat,u.kontak,u.gambar_logo,
 COALESCE(s.jumlah_stok,0) AS stok
 FROM produk p LEFT JOIN kategori k ON k.id_kategori=p.id_kategori
 LEFT JOIN umkm u ON u.id_umkm=p.id_umkm LEFT JOIN stok s ON s.id_produk=p.id_produk`;
function shape(p){return {...p,kategori:p.id_kategori?{id_kategori:p.id_kategori,nama:p.nama_kategori}:null,umkm:p.id_umkm?{id_umkm:p.id_umkm,nama:p.nama_umkm}:null,tersedia:Number(p.stok)>0};}
router.get('/produk',asyncRoute(async(req,res)=>{
 const page=Math.max(1,Number(req.query.page)||1), perPage=Math.min(50,Math.max(1,Number(req.query.per_page)||12));
 const where=[],args=[];
 if(req.query.q){where.push('(p.nama LIKE ? OR p.deskripsi LIKE ?)');args.push(`%${req.query.q}%`,`%${req.query.q}%`);}
 if(req.query.kategori){where.push('p.id_kategori=?');args.push(Number(req.query.kategori));}
 if(req.query.umkm){where.push('p.id_umkm=?');args.push(Number(req.query.umkm));}
 if(req.query.ketersediaan==='tersedia')where.push('COALESCE(s.jumlah_stok,0)>0');
 if(req.query.ketersediaan==='habis')where.push('COALESCE(s.jumlah_stok,0)<=0');
 const clause=where.length?' WHERE '+where.join(' AND '):'';
 const [count]=await pool.execute(`SELECT COUNT(*) AS total FROM produk p LEFT JOIN stok s ON s.id_produk=p.id_produk${clause}`,args);
 const [rows]=await pool.execute(`${productSelect}${clause} ORDER BY p.id_produk DESC LIMIT ? OFFSET ?`,[...args,perPage,(page-1)*perPage]);
 const total=Number(count[0].total);
 res.json({data:rows.map(shape),meta:{current_page:page,last_page:Math.max(1,Math.ceil(total/perPage)),per_page:perPage,total}});
}));
router.get('/produk/:id',asyncRoute(async(req,res)=>{
 const [rows]=await pool.execute(`${productSelect} WHERE p.id_produk=?`,[req.params.id]);
 if(!rows.length)return res.status(404).json({message:'Produk tidak ditemukan.'});
 res.json({data:shape(rows[0])});
}));
router.get('/kategori',asyncRoute(async(_req,res)=>{
 const [rows]=await pool.query('SELECT id_kategori,nama FROM kategori ORDER BY nama');
 res.json({data:rows});
}));
router.get('/umkm/:id',asyncRoute(async(req,res)=>{
 const [rows]=await pool.execute(`SELECT u.id_umkm,u.nama,u.deskripsi,u.alamat,u.kontak,u.gambar_logo AS logo,COUNT(p.id_produk) AS jumlah_produk FROM umkm u LEFT JOIN produk p ON p.id_umkm=u.id_umkm WHERE u.id_umkm=? GROUP BY u.id_umkm`,[req.params.id]);
 if(!rows.length)return res.status(404).json({message:'UMKM tidak ditemukan.'});
 res.json({data:rows[0]});
}));
export default router;
