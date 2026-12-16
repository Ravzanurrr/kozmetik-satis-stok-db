USE KozmetikStokSatis;
GO

-- 1. TRIGGER (Tetikleyici): Satış Detayı eklendiğinde stoğu otomatik düşürür ve StokHareketleri'ne log yazar
CREATE TRIGGER trg_SatisSonrasiStokDus
ON SatisDetaylari
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    -- Ürün stoğunu satılan adet kadar azalt
    UPDATE U
    SET U.StokMiktari = U.StokMiktari - I.Adet
    FROM Urunler U
    INNER JOIN inserted I ON U.UrunID = I.UrunID;

    -- StokHareketleri tablosuna otomatik 'ÇIKIŞ' kaydı ekle
    INSERT INTO StokHareketleri (UrunID, HareketTipi, Miktar, Aciklama)
    SELECT 
        I.UrunID, 
        'ÇIKIŞ', 
        I.Adet, 
        'Satış Fişi ID: ' + CAST(I.SatisID AS NVARCHAR(20))
    FROM inserted I;
END;
GO

-- 2. TRIGGER (Tetikleyici): Yeni stok girişi yapıldığında (StokHareketleri'ne 'GİRİŞ' eklendiğinde) ürün stoğunu artırır
CREATE TRIGGER trg_StokGirisEkle
ON StokHareketleri
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE U
    SET U.StokMiktari = U.StokMiktari + I.Miktar
    FROM Urunler U
    INNER JOIN inserted I ON U.UrunID = I.UrunID
    WHERE I.HareketTipi = 'GİRİŞ';
END;
GO

-- 3. STORED PROCEDURE (Saklı Yordam): Güvenli Satış Kalemi Ekleme ve Fiş Toplamını Güncelleme
CREATE PROCEDURE sp_SatisKalemiEkle
    @SatisID INT,
    @UrunID INT,
    @Adet INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @MevcutStok INT;
        DECLARE @BirimFiyat DECIMAL(10,2);

        -- Stok ve fiyat kontrolü
        SELECT @MevcutStok = StokMiktari, @BirimFiyat = SatisFiyati
        FROM Urunler
        WHERE UrunID = @UrunID AND AktifMi = 1;

        IF @MevcutStok IS NULL
        BEGIN
            RAISERROR('Ürün bulunamadı veya pasif durumda.', 16, 1);
        END

        IF @MevcutStok < @Adet
        BEGIN
            RAISERROR('Yetersiz stok! Satış gerçekleştirilemedi.', 16, 1);
        END

        -- Satış detayını ekle (Bu işlem trg_SatisSonrasiStokDus trigger'ını tetikler)
        INSERT INTO SatisDetaylari (SatisID, UrunID, Adet, BirimSatisFiyati)
        VALUES (@SatisID, @UrunID, @Adet, @BirimFiyat);

        -- Satislar tablosundaki ToplamTutar alanını güncelle
        UPDATE Satislar
        SET ToplamTutar = (SELECT SUM(AraToplam) FROM SatisDetaylari WHERE SatisID = @SatisID)
        WHERE SatisID = @SatisID;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

-- 4. VIEW (Görünüm): Kritik Stok Seviyesinin Altına Düşen Ürünler Raporu
CREATE VIEW vw_KritikStokUrunler AS
SELECT 
    U.UrunID,
    U.BarkodNo,
    U.UrunAdi,
    M.MarkaAdi,
    K.KategoriAdi,
    T.FirmaAdi AS TedarikciFirma,
    T.Telefon AS TedarikciTelefon,
    U.StokMiktari,
    U.KritikStokSeviyesi,
    U.SonKullanmaTarihi
FROM Urunler U
INNER JOIN Markalar M ON U.MarkaID = M.MarkaID
INNER JOIN Kategoriler K ON U.KategoriID = K.KategoriID
INNER JOIN Tedarikciler T ON U.TedarikciID = T.TedarikciID
WHERE U.StokMiktari <= U.KritikStokSeviyesi AND U.AktifMi = 1;
GO

-- 5. VIEW (Görünüm): Detaylı Satış ve Kâr Analizi Raporu
CREATE VIEW vw_SatisAnalizRaporu AS
SELECT 
    S.FisNo,
    S.SatisTarihi,
    KL.Ad + ' ' + KL.Soyad AS Kasiyer,
    U.UrunAdi,
    M.MarkaAdi,
    SD.Adet,
    SD.BirimSatisFiyati,
    SD.AraToplam,
    ((SD.BirimSatisFiyati - U.AlisFiyati) * SD.Adet) AS NetKar,
    S.OdemeTuru
FROM Satislar S
INNER JOIN Kullanicilar KL ON S.KullaniciID = KL.KullaniciID
INNER JOIN SatisDetaylari SD ON S.SatisID = SD.SatisID
INNER JOIN Urunler U ON SD.UrunID = U.UrunID
INNER JOIN Markalar M ON U.MarkaID = M.MarkaID;
GO

-- 6. ÖRNEK KOZMETİK VERİLERİ (Markalar, Tedarikçiler, Ürünler ve Yönetici Hesabı)
INSERT INTO Markalar (MarkaAdi, Ulke) VALUES 
('L''Oréal Paris', 'Fransa'),
('Flormar', 'Türkiye'),
('Sinoz', 'Türkiye'),
('Bioxcin', 'Türkiye');

INSERT INTO Tedarikciler (FirmaAdi, YetkiliKisi, Telefon, Email, Adres) VALUES 
('Anadolu Kozmetik Dağıtım A.Ş.', 'Mehmet Yılmaz', '0212 555 1020', 'siparis@anadolukozmetik.com', 'İstanbul'),
('Doğu Dermokozmetik Ecza Deposu', 'Ayşe Demir', '0424 233 4455', 'info@dogudermo.com', 'Elazığ');

INSERT INTO Urunler (BarkodNo, UrunAdi, KategoriID, MarkaID, TedarikciID, AlisFiyati, SatisFiyati, StokMiktari, KritikStokSeviyesi, SonKullanmaTarihi) VALUES
('869000100101', 'Revitalift Clinical SPF 50+ Fluid 50ml', 1, 1, 1, 320.00, 549.90, 25, 10, '2028-06-30'),
('869000100102', 'Sheer Up 18 Ruj', 2, 2, 1, 110.00, 219.90, 8, 10, '2027-11-15'), -- Kritik stok altında örnek
('869000100103', 'Vücut Peelingi (Body Scrub) 250ml', 1, 3, 2, 140.00, 269.90, 30, 12, '2028-03-20'),
('869000100104', 'Sun Care Acnium SPF 50+ Güneş Kremi', 1, 4, 2, 210.00, 389.90, 15, 8, '2027-09-01');
GO