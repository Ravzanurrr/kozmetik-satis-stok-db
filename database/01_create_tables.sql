USE KozmetikStokSatis;
GO
-- 2. Roller Tablosu (Admin, Kasiyer vb.)
CREATE TABLE Roller (
    RolID INT IDENTITY(1,1) PRIMARY KEY,
    RolAdi NVARCHAR(50) NOT NULL UNIQUE
);

-- 3. Kullanıcılar Tablosu (Login & Yetkilendirme)
CREATE TABLE Kullanicilar (
    KullaniciID INT IDENTITY(1,1) PRIMARY KEY,
    Ad NVARCHAR(50) NOT NULL,
    Soyad NVARCHAR(50) NOT NULL,
    KullaniciAdi NVARCHAR(50) NOT NULL UNIQUE,
    Email NVARCHAR(100) NOT NULL UNIQUE,
    SifreHash NVARCHAR(255) NOT NULL,
    RolID INT NOT NULL FOREIGN KEY REFERENCES Roller(RolID),
    EmailDogrulandiMi BIT NOT NULL DEFAULT 0,
    KayitTarihi DATETIME NOT NULL DEFAULT GETDATE()
);

-- 4. E-Posta Doğrulama Kodları Tablosu (2FA / Kayıt Onayı)
CREATE TABLE DogrulamaKodlari (
    KodID INT IDENTITY(1,1) PRIMARY KEY,
    KullaniciID INT NOT NULL FOREIGN KEY REFERENCES Kullanicilar(KullaniciID) ON DELETE CASCADE,
    Kod CHAR(6) NOT NULL,
    OlusturmaTarihi DATETIME NOT NULL DEFAULT GETDATE(),
    SonGecerlilikTarihi DATETIME NOT NULL,
    KullanildiMi BIT NOT NULL DEFAULT 0
);

-- 5. Kategoriler Tablosu (Cilt Bakımı, Makyaj, Parfüm vb.)
CREATE TABLE Kategoriler (
    KategoriID INT IDENTITY(1,1) PRIMARY KEY,
    KategoriAdi NVARCHAR(100) NOT NULL UNIQUE,
    Aciklama NVARCHAR(250) NULL
);

-- 6. Markalar Tablosu
CREATE TABLE Markalar (
    MarkaID INT IDENTITY(1,1) PRIMARY KEY,
    MarkaAdi NVARCHAR(100) NOT NULL UNIQUE,
    Ulke NVARCHAR(50) NULL
);

-- 7. Tedarikçiler Tablosu
CREATE TABLE Tedarikciler (
    TedarikciID INT IDENTITY(1,1) PRIMARY KEY,
    FirmaAdi NVARCHAR(150) NOT NULL,
    YetkiliKisi NVARCHAR(100) NULL,
    Telefon NVARCHAR(20) NOT NULL,
    Email NVARCHAR(100) NULL,
    Adres NVARCHAR(250) NULL
);

-- 8. Ürünler Tablosu (Ana Envanter)
CREATE TABLE Urunler (
    UrunID INT IDENTITY(1,1) PRIMARY KEY,
    BarkodNo NVARCHAR(50) NOT NULL UNIQUE,
    UrunAdi NVARCHAR(150) NOT NULL,
    KategoriID INT NOT NULL FOREIGN KEY REFERENCES Kategoriler(KategoriID),
    MarkaID INT NOT NULL FOREIGN KEY REFERENCES Markalar(MarkaID),
    TedarikciID INT NOT NULL FOREIGN KEY REFERENCES Tedarikciler(TedarikciID),
    AlisFiyati DECIMAL(10,2) NOT NULL CHECK (AlisFiyati >= 0),
    SatisFiyati DECIMAL(10,2) NOT NULL CHECK (SatisFiyati >= 0),
    StokMiktari INT NOT NULL DEFAULT 0 CHECK (StokMiktari >= 0),
    KritikStokSeviyesi INT NOT NULL DEFAULT 10,
    SonKullanmaTarihi DATE NULL,
    AktifMi BIT NOT NULL DEFAULT 1
);

-- 9. Satışlar Tablosu (Fiş / Fatura Üst Bilgisi)
CREATE TABLE Satislar (
    SatisID INT IDENTITY(1,1) PRIMARY KEY,
    FisNo NVARCHAR(30) NOT NULL UNIQUE,
    KullaniciID INT NOT NULL FOREIGN KEY REFERENCES Kullanicilar(KullaniciID),
    SatisTarihi DATETIME NOT NULL DEFAULT GETDATE(),
    ToplamTutar DECIMAL(12,2) NOT NULL DEFAULT 0,
    OdemeTuru NVARCHAR(30) NOT NULL CHECK (OdemeTuru IN ('Nakit', 'Kredi Kartı', 'Havale/EFT'))
);

-- 10. Satış Detayları Tablosu (Sepetteki Kalemler - Çoka-Çok İlişki Çözümü)
CREATE TABLE SatisDetaylari (
    DetayID INT IDENTITY(1,1) PRIMARY KEY,
    SatisID INT NOT NULL FOREIGN KEY REFERENCES Satislar(SatisID) ON DELETE CASCADE,
    UrunID INT NOT NULL FOREIGN KEY REFERENCES Urunler(UrunID),
    Adet INT NOT NULL CHECK (Adet > 0),
    BirimSatisFiyati DECIMAL(10,2) NOT NULL,
    AraToplam AS (Adet * BirimSatisFiyati) PERSISTED -- Hesaplanmış Sütun (Computed Column)
);

-- 11. Stok Hareketleri Tablosu (Log / Denetim Kaydı)
CREATE TABLE StokHareketleri (
    HareketID INT IDENTITY(1,1) PRIMARY KEY,
    UrunID INT NOT NULL FOREIGN KEY REFERENCES Urunler(UrunID),
    HareketTipi NVARCHAR(20) NOT NULL CHECK (HareketTipi IN ('GİRİŞ', 'ÇIKIŞ', 'İADE')),
    Miktar INT NOT NULL,
    Aciklama NVARCHAR(250) NULL,
    Tarih DATETIME NOT NULL DEFAULT GETDATE()
);
GO

-- Başlangıç Sabit Verileri
INSERT INTO Roller (RolAdi) VALUES ('Admin'), ('Kasiyer');
INSERT INTO Kategoriler (KategoriAdi, Aciklama) VALUES 
('Cilt Bakımı', 'Yüz temizleyiciler, nemlendiriciler, serumlar ve güneş kremleri'),
('Makyaj', 'Fondöten, ruj, maskara, allık ve göz farları'),
('Parfüm & Deodorant', 'Kadın, erkek parfümleri ve vücut spreyleri'),
('Saç Bakımı', 'Şampuan, saç kremi, bakım yağları ve maskeler');
GO