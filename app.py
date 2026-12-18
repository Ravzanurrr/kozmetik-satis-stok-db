from flask import Flask, render_template, request, redirect, url_for, session, flash
import hashlib
from datetime import datetime
from flask import jsonify
import pyodbc
import os
from dotenv import load_dotenv
load_dotenv()

app = Flask(__name__)
@app.before_request
def erisim_kontrolu():
    acik_sayfalar = ('index', 'login', 'logout', 'static')
    if request.endpoint in acik_sayfalar or request.endpoint is None:
        return

    # Giriş yapmamış kimse içeri giremez
    if 'kullanici_id' not in session:
        return redirect(url_for('index'))

    # Sadece müdürün girebildiği sayfalar
    mudur_sayfalari = ('staff', 'add_product', 'edit_product', 'delete_product')
    if request.endpoint in mudur_sayfalari and session.get('rol') != 'Mudur':
                return render_template('403.html'), 403
@app.template_filter('tl')
def tl_filter(value):
    sayi = float(value or 0)
    return '₺' + f"{sayi:,.2f}".replace(',', 'X').replace('.', ',').replace('X', '.')
app.secret_key = os.environ.get('SECRET_KEY', 'gelistirme-anahtari')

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
        sifre_hash = hashlib.sha256(sifre.encode('utf-8')).hexdigest().upper()

        if user and user.SifreHash.upper() == sifre_hash:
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
    if 'kullanici_id' not in session:
        return redirect(url_for('index'))
    try:
        conn = get_db_connection()
        cursor = conn.cursor()

        cursor.execute("SELECT ISNULL(SUM(ToplamTutar), 0), COUNT(*) FROM Satislar")
        toplam_satis, islem_sayisi = cursor.fetchone()

        cursor.execute("SELECT ISNULL(SUM(NetKar), 0) FROM vw_SatisAnalizRaporu")
        net_kar = cursor.fetchone()[0]

        cursor.execute("SELECT COUNT(*) FROM Urunler WHERE AktifMi = 1")
        toplam_urun = cursor.fetchone()[0]

        cursor.execute("""
            SELECT u.BarkodNo, u.UrunAdi, m.MarkaAdi, u.AlisFiyati, u.SatisFiyati,
                   u.StokMiktari, u.SonKullanmaTarihi
            FROM Urunler u
            INNER JOIN Markalar m ON u.MarkaID = m.MarkaID
            WHERE u.AktifMi = 1 AND u.StokMiktari <= u.KritikStokSeviyesi
            ORDER BY u.StokMiktari ASC
        """)
        kritik_urunler = cursor.fetchall()

        cursor.execute("""
            SELECT COUNT(*) FROM Urunler
            WHERE AktifMi = 1
              AND SonKullanmaTarihi BETWEEN CAST(GETDATE() AS date)
                                        AND DATEADD(day, 30, CAST(GETDATE() AS date))
        """)
        skt_yaklasan = cursor.fetchone()[0]

        cursor.execute("""
            SELECT TOP 1 UrunAdi FROM Urunler
            WHERE AktifMi = 1 AND SonKullanmaTarihi >= CAST(GETDATE() AS date)
            ORDER BY SonKullanmaTarihi ASC
        """)
        satir = cursor.fetchone()
        siradaki_skt = satir[0] if satir else '-'
        cursor.execute("""
            SELECT TOP 4 s.FisNo, s.SatisTarihi, s.ToplamTutar, s.OdemeTuru,
                   (SELECT SUM(d.Adet) FROM SatisDetaylari d WHERE d.SatisID = s.SatisID) AS UrunAdedi
            FROM Satislar s
            ORDER BY s.SatisTarihi DESC, s.SatisID DESC
        """)
        son_satislar = cursor.fetchall()
        conn.close()

        aylar = ['Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran', 'Temmuz',
                 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık']
        gunler = ['Pazartesi', 'Salı', 'Çarşamba', 'Perşembe', 'Cuma', 'Cumartesi', 'Pazar']
        simdi = datetime.now()
        tarih_yazi = f"{simdi.day} {aylar[simdi.month - 1]} {gunler[simdi.weekday()]}"

        return render_template(
            'dashboard.html',
            ad=session.get('ad_soyad', '').split(' ')[0],
            tarih_yazi=tarih_yazi,
            toplam_satis=toplam_satis,
            islem_sayisi=islem_sayisi,
            net_kar=net_kar,
            toplam_urun=toplam_urun,
            kritik_urunler=kritik_urunler,
            skt_yaklasan=skt_yaklasan,
            siradaki_skt=siradaki_skt,
            son_satislar=son_satislar
        )
    except Exception as e:
        return f"Dashboard yüklenirken hata oluştu: {e}"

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
    try:
        conn = get_db_connection()
        cursor = conn.cursor()

        # Aktif ve stoğu 0'dan büyük olan ürünleri çek
        cursor.execute("""
            SELECT u.UrunID, u.BarkodNo, u.UrunAdi, u.SatisFiyati, u.StokMiktari,
                   k.KategoriAdi, m.MarkaAdi
            FROM Urunler u
            LEFT JOIN Kategoriler k ON u.KategoriID = k.KategoriID
            LEFT JOIN Markalar m ON u.MarkaID = m.MarkaID
            WHERE u.AktifMi = 1
            ORDER BY u.UrunAdi ASC
        """)
        rows = cursor.fetchall()
        columns = [column[0] for column in cursor.description]
        urunler = [dict(zip(columns, row)) for row in rows]

        conn.close()
        return render_template('pos.html', urunler=urunler)
    except Exception as e:
        return f"Kasa sayfası yüklenirken hata oluştu: {e}"


@app.route('/logout')
def logout():
    session.clear()
    return redirect(url_for('index'))
@app.route('/sales-history')
def sales_history():
    try:
        conn = get_db_connection()
        cursor = conn.cursor()
        cursor.execute("""
            SELECT
                s.SatisID,
                s.FisNo,
                s.ToplamTutar,
                s.OdemeTuru,
                s.SatisTarihi,
                (k.Ad + ' ' + k.Soyad) AS PersonelAdi
            FROM Satislar s
            LEFT JOIN Kullanicilar k ON s.KullaniciID = k.KullaniciID
            ORDER BY s.SatisTarihi DESC, s.SatisID DESC
        """)
        rows = cursor.fetchall()
        columns = [column[0] for column in cursor.description]
        satislar = [dict(zip(columns, row)) for row in rows]
        conn.close()
        return render_template('sales_history.html', satislar=satislar)
    except Exception as e:
        return f"Satış geçmişi yüklenirken hata oluştu: {e}"


@app.route('/staff')
def staff():
    try:
        conn = get_db_connection()
        cursor = conn.cursor()
        cursor.execute("""
            SELECT
                k.KullaniciID,
                k.Ad,
                k.Soyad,
                k.KullaniciAdi,
                k.Email,
                r.RolAdi,
                k.KayitTarihi
            FROM Kullanicilar k
            INNER JOIN Roller r ON k.RolID = r.RolID
            ORDER BY k.KullaniciID ASC
        """)
        rows = cursor.fetchall()
        columns = [column[0] for column in cursor.description]
        personeller = [dict(zip(columns, row)) for row in rows]
        conn.close()
        return render_template('staff.html', personeller=personeller)
    except Exception as e:
        return f"Personel listesi yüklenirken hata oluştu: {e}"


@app.route('/pos/checkout', methods=['POST'])
def pos_checkout():
    data = request.get_json()
    items = data.get('items', [])
    odeme_turu = data.get('odemeTuru', 'Kredi Kartı')

    if not items:
        return jsonify({'success': False, 'message': 'Sepet boş!'}), 400

    # Geçerli ödeme türü kontrolü (SQL CHECK constraint ile uyumlu)
    if odeme_turu not in ('Nakit', 'Kredi Kartı', 'Havale/EFT'):
        odeme_turu = 'Kredi Kartı'

    conn = None
    try:
        conn = get_db_connection()
        cursor = conn.cursor()

        # Benzersiz Fiş No ve Kullanıcı ID (giriş yapmış kullanıcı varsa session'dan al, yoksa ilkini al)
        fis_no = f"FIS-{datetime.now().strftime('%Y%m%d%H%M%S')}"
        kullanici_id = session.get('kullanici_id')
        if not kullanici_id:
            cursor.execute("SELECT TOP 1 KullaniciID FROM Kullanicilar ORDER BY KullaniciID ASC")
            row_k = cursor.fetchone()
            kullanici_id = row_k[0] if row_k else None

        # Fiyatı tarayıcıdan değil, veritabanından oku (güvenlik)
        kalemler = []
        toplam_tutar = 0
        for item in items:
            adet = int(item['qty'])
            if adet <= 0:
                return jsonify({'success': False, 'message': 'Geçersiz adet!'}), 400
            cursor.execute(
                "SELECT SatisFiyati, StokMiktari FROM Urunler WHERE UrunID = ? AND AktifMi = 1",
                (int(item['id']),)
            )
            row_u = cursor.fetchone()
            if not row_u:
                return jsonify({'success': False, 'message': 'Ürün bulunamadı!'}), 400
            if adet > row_u[1]:
                return jsonify({'success': False, 'message': 'Yetersiz stok!'}), 400
            fiyat = float(row_u[0])
            kalemler.append((int(item['id']), adet, fiyat))
            toplam_tutar += fiyat * adet

        # 1) Satislar tablosuna ana kaydı ekle
        cursor.execute("""
            INSERT INTO Satislar (FisNo, KullaniciID, ToplamTutar, OdemeTuru)
            OUTPUT INSERTED.SatisID
            VALUES (?, ?, ?, ?)
        """, (fis_no, kullanici_id, toplam_tutar, odeme_turu))
        satis_id = cursor.fetchone()[0]

        # 2) SatisDetaylari tablosuna ürünleri ekle (stoku trigger düşürür)
        for urun_id, adet, fiyat in kalemler:
            cursor.execute("""
                INSERT INTO SatisDetaylari (SatisID, UrunID, Adet, BirimSatisFiyati)
                VALUES (?, ?, ?, ?)
            """, (satis_id, urun_id, adet, fiyat))

        conn.commit()
        return jsonify({'success': True, 'satis_id': satis_id, 'fis_no': fis_no})

    except Exception as e:
        if conn:
            conn.rollback()
        return jsonify({'success': False, 'message': str(e)}), 500
    finally:
        if conn:
            conn.close()
if __name__ == '__main__':
    app.run(debug=True)