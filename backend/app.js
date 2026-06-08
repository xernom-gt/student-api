const express = require("express");
const mysql = require("mysql2");
const cors = require("cors");
const bodyParser = require("body-parser");

const app = express();
app.use(cors());
app.use(bodyParser.json());

//koneksi ke mysql
const db = mysql.createPool({
    host : "localhost",
    user : "root",
    password : "",
    database : "db_siswa",
    waitForConnections: true,
    connectionLimit: 10,
    queueLimit: 0
});

db.getConnection((err, connection) => {
    if (err) {
        console.error("Database connection failed: ", err.message);
        return;
    }
    console.log("connection success!");
    connection.release();
});

//routes

app.get("/", (req, res) => {
    res.json({ message: "API Siswa berjalan dengan baik! Akses /siswa untuk melihat data." });
});

//1. get all siswa 
app.get("/siswa",(req,res) => {
    db.query("select * FROM siswa", (err, results)=>{
        if (err) return res.status(500).send(err);
        res.json(results);
    });
});

//2. post siswa (tambah data)
app.post("/siswa",(req,res) => {
    const {nama, kelas, nis} =req.body;
    const sql = "INSERT into siswa (nama, kelas, nis) values (?, ?, ?)";
    db.query(sql, [nama, kelas, nis], (err, result) => {
        if (err) {
            if (err.code === 'ER_DUP_ENTRY') {
                return res.status(400).json({message: "NIS sudah terdaftar!"});
            }
            return res.status(500).json(err);
        }
        res.json({message : "DATA MASUK!", id : result.insertId});
    });
});

//3. update siswa (edit data)
app.put("/siswa/:id",(req,res) => {
    const {id} = req.params;
    const {nama, kelas, nis} = req.body;
    const sql = "UPDATE siswa SET nama = ?, kelas = ?, nis = ? WHERE id = ?";
    db.query(sql, [nama, kelas, nis, id], (err, result) => {
        if (err) return res.status(500).send(err);
        res.json({message : "DATA BERHASIL DIUPDATE!"});
    });
});

//4. delete siswa
app.delete("/siswa/:id",(req,res) => {
    const {id} = req.params;
    db.query("DELETE FROM siswa WHERE id = ?", [id], (err) => {
        if (err) return res.status(500).send(err);
        res.json({message : "DATA BERHASIL DI HAPUS!"});
    });
});

const PORT = process.env.PORT || 3000;
app.listen(PORT, () =>{
    console.log(`Server jalan di: http://localhost:${PORT}`);

});
