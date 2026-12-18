# X19 Cosmetics: Kozmetik Stok ve Satış Takip Sistemi

**Güzelliğin 19 katı**

Bir kozmetik mağazasının **kasa ve stok takibini** yapan web uygulaması. Müşteri sisteme girmez; uygulamayı mağazada **Kasiyer** veya **Müdür** kullanır.

Fırat Üniversitesi, Veritabanı Yönetim Sistemleri (VTYS) dersi dönem projesidir.

## Özellikler

- E-posta ve şifre ile giriş (şifreler SHA-256 ile hash'lenerek saklanır)
- **Rol bazlı yetkilendirme:** Müdür her sayfaya girer. Kasiyer Personel sayfasını menüde göremez, adresi elle yazsa bile sunucu `403` döndürür.
- Kasa ekranı: ürün arama, sepet, ödeme türü seçimi, fiş oluşturma
- Satış sonrası stok **trigger ile otomatik** düşer ve stok hareketine "ÇIKIŞ" kaydı yazılır
- Dashboard: toplam satış, net kâr, kritik stok uyarıları, son satışlar
- Ürün ekleme, düzenleme ve silme (sadece Müdür; silme işlemi pasife alma şeklindedir)
- Satış geçmişi ve personel listesi

## Teknolojiler

| Katman | Teknoloji |
|---|---|
| Veritabanı | Microsoft SQL Server Express (SSMS) |
| Backend | Python, Flask, pyodbc |
| Arayüz | HTML, Tailwind CSS, Jinja2 |

## Veritabanı

10 tablo: `Roller`, `Kullanicilar`, `DogrulamaKodlari`, `Kategoriler`, `Markalar`, `Tedarikciler`, `Urunler`, `StokHareketleri`, `Satislar`, `SatisDetaylari`

- `Satislar` ile `Urunler` arasındaki çoka çok ilişki `SatisDetaylari` tablosuyla çözülmüştür.
- Veri bütünlüğü için primary key, foreign key ve CHECK kısıtları kullanılmıştır.
- **View'lar:** `vw_KritikStokUrunler`, `vw_SatisAnalizRaporu`
- **Stored procedure:** `sp_SatisKalemiEkle`
- **Trigger:** `trg_SatisSonrasiStokDus`

## Kurulum

**Gereksinimler:** Python 3, SQL Server Express, SSMS, ODBC Driver 17 for SQL Server

1. Projeyi indir:
   ```
   git clone https://github.com/Ravzanurrr/kozmetik-satis-stok-db.git
   ```
2. SSMS'te `localhost\SQLEXPRESS`'e bağlan, `database/schema.sql` dosyasını aç ve çalıştır. Veritabanı, tablolar, örnek veriler, view'lar, procedure ve trigger kurulur.
3. Paketleri kur:
   ```
   pip install flask pyodbc python-dotenv
   ```
4. (İsteğe bağlı) Proje klasörüne `.env` dosyası oluştur:
   ```
   SECRET_KEY=kendi-gizli-anahtarin
   ```
5. Uygulamayı başlat:
   ```
   python app.py
   ```
6. Tarayıcıda `http://127.0.0.1:5000` adresini aç.

Sunucu adın `localhost\SQLEXPRESS` değilse `app.py` içindeki `DB_CONFIG` ayarını kendi sunucu adınla değiştir.

## Test Hesapları

Aşağıdaki hesaplar sadece ders projesi içindir.

| Rol | E-posta | Şifre |
|---|---|---|
| Müdür | selin.yilmaz@x19cosmetics.com | 1234 |
| Kasiyer | kasiyer@kozmetik.com | 1234 |

## Klasör Yapısı

```
app.py            Flask uygulaması
templates/        HTML sayfaları
database/         SQL dosyaları (schema.sql: tam kurulum betiği)
docs/             Dokümanlar
```

## Ekip

- İrem Bektaş
- Revzanur Çeliker

**Ders:** Veritabanı Yönetim Sistemleri, Doç. Dr. Mahmut Kaya