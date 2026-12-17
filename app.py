from flask import Flask, render_template, request, redirect, url_for, session, flash
import pyodbc

app = Flask(__name__)
app.secret_key = 'x19_cosmetics_gizli_anahtar'

# MS SQL Server Bağlantı Ayarı
DB_CONFIG = (
    'DRIVER={ODBC Driver 17 for SQL Server};'
    'SERVER=localhost\\SQLEXPRESS;'
    'DATABASE=KozmetikStokSatis;'
    'Trusted_Connection=yes;'
)

def get_db_connection():
    return pyodbc.connect(DB_CONFIG)

@app.route('/')
def index():
    return render_template('login.html')

@app.route('/login', methods=['POST'])
def login():
    email = request.form.get('email')
    sifre = request.form.get('password')

    try:
        conn = get_db_connection()
        cursor = conn.cursor()
        cursor.execute("""
            SELECT k.KullaniciID, k.Ad, k.Soyad, k.SifreHash, r.RolAdi
            FROM Kullanicilar k
            INNER JOIN Roller r ON k.RolID = r.RolID
            WHERE k.Email = ?
        """, (email,))
        user = cursor.fetchone()
        conn.close()

        if user and user.SifreHash == sifre:
            session['kullanici_id'] = user.KullaniciID
            session['ad_soyad'] = f"{user.Ad} {user.Soyad}"
            session['rol'] = user.RolAdi
            return redirect(url_for('dashboard'))
        else:
            flash('E-posta veya şifre hatalı!', 'danger')
            return redirect(url_for('index'))
    except Exception as e:
        return f"Veritabanı bağlantı hatası: {e}"

@app.route('/dashboard')
def dashboard():
    return render_template('dashboard.html')

@app.route('/products')
def products():
    try:
        conn = get_db_connection()
        cursor = conn.cursor()

        # Ürünleri çek
        cursor.execute("""
            SELECT 
                u.UrunID,
                u.BarkodNo,
                u.UrunAdi,
                k.KategoriAdi,
                m.MarkaAdi,
                u.AlisFiyati,
                u.SatisFiyati,
                u.StokMiktari,
                u.KritikStokSeviyesi,
                u.SonKullanmaTarihi,
                u.KategoriID,
                u.MarkaID,
                u.TedarikciID
            FROM Urunler u
            INNER JOIN Kategoriler k ON u.KategoriID = k.KategoriID
            INNER JOIN Markalar m ON u.MarkaID = m.MarkaID
            WHERE u.AktifMi = 1
            ORDER BY u.StokMiktari ASC
        """)
        urunler = cursor.fetchall()
        # Gerçek sayaçları hesapla
        toplam_urun = len(urunler)
        kritik_stok_sayisi = sum(1 for u in urunler if u.StokMiktari <= u.KritikStokSeviyesi)

        # Form açılır menüleri (dropdown) için listeleri çek
        cursor.execute("SELECT KategoriID, KategoriAdi FROM Kategoriler ORDER BY KategoriAdi")
        kategoriler = cursor.fetchall()

        cursor.execute("SELECT MarkaID, MarkaAdi FROM Markalar ORDER BY MarkaAdi")
        markalar = cursor.fetchall()

        cursor.execute("SELECT TedarikciID, FirmaAdi FROM Tedarikciler ORDER BY FirmaAdi")
        tedarikciler = cursor.fetchall()
        toplam_urun = len(urunler)
        kritik_stok_sayisi = sum(1 for u in urunler if u.StokMiktari <= u.KritikStokSeviyesi)
        conn.close()
        return render_template(
            'products.html',
            urunler=urunler,
            kategoriler=kategoriler,
            markalar=markalar,
            tedarikciler=tedarikciler,
            toplam_urun=toplam_urun,
            kritik_stok_sayisi=kritik_stok_sayisi
        )
    except Exception as e:
        return f"Ürünler çekilirken hata oluştu: {e}"


@app.route('/products/add', methods=['POST'])
def add_product():
    barkod_no = request.form.get('barkod_no')
    urun_adi = request.form.get('urun_adi')
    kategori_id = request.form.get('kategori_id')
    marka_id = request.form.get('marka_id')
    tedarikci_id = request.form.get('tedarikci_id')
    alis_fiyati = request.form.get('alis_fiyati')
    satis_fiyati = request.form.get('satis_fiyati')
    stok_miktari = request.form.get('stok_miktari') or 0
    kritik_stok = request.form.get('kritik_stok') or 10
    skt = request.form.get('son_kullanma_tarihi') or None

    try:
        conn = get_db_connection()
        cursor = conn.cursor()
        cursor.execute("""
            INSERT INTO Urunler (
                BarkodNo, UrunAdi, KategoriID, MarkaID, TedarikciID,
                AlisFiyati, SatisFiyati, StokMiktari, KritikStokSeviyesi, SonKullanmaTarihi, AktifMi
            )
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 1)
        """, (
            barkod_no, urun_adi, kategori_id, marka_id, tedarikci_id,
            alis_fiyati, satis_fiyati, stok_miktari, kritik_stok, skt
        ))
        conn.commit()
        conn.close()
        return redirect(url_for('products'))
    except Exception as e:
        return f"Ürün eklenirken hata oluştu: {e}"
@app.route('/products/edit/<int:urun_id>', methods=['POST'])
def edit_product(urun_id):

    try:
        barkod = request.form['barkod']
        urun_adi = request.form['urun_adi']
        kategori_id = request.form['kategori_id']
        marka_id = request.form['marka_id']
        tedarikci_id = request.form['tedarikci_id']
        alis_fiyati = request.form['alis_fiyati']
        satis_fiyati = request.form['satis_fiyati']
        stok_miktari = request.form['stok_miktari']
        kritik_stok = request.form['kritik_stok']
        skt = request.form['skt'] or None

        conn = get_db_connection()
        cursor = conn.cursor()
        cursor.execute("""
            UPDATE Urunler
            SET BarkodNo = ?, UrunAdi = ?, KategoriID = ?, MarkaID = ?,
                TedarikciID = ?, AlisFiyati = ?, SatisFiyati = ?,
                StokMiktari = ?, KritikStokSeviyesi = ?, SonKullanmaTarihi = ?
            WHERE UrunID = ?
        """, (barkod, urun_adi, kategori_id, marka_id, tedarikci_id,
              alis_fiyati, satis_fiyati, stok_miktari, kritik_stok, skt, urun_id))
        conn.commit()
        conn.close()
        return redirect(url_for('products'))
    except Exception as e:
        return f"Ürün güncellenirken hata oluştu: {e}"
@app.route('/products/delete/<int:urun_id>', methods=['POST'])
def delete_product(urun_id):
    try:
        conn = get_db_connection()
        cursor = conn.cursor()
        cursor.execute("UPDATE Urunler SET AktifMi = 0 WHERE UrunID = ?", (urun_id,))
        conn.commit()
        conn.close()
        return redirect(url_for('products'))
    except Exception as e:
        return f"Ürün silinirken hata oluştu: {e}"
@app.route('/pos')
def pos():
    return render_template('pos.html')

@app.route('/logout')
def logout():
    session.clear()
    return redirect(url_for('index'))

if __name__ == '__main__':
    app.run(debug=True)