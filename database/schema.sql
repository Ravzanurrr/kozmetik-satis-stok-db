USE [master]
GO
IF DB_ID('KozmetikStokSatis') IS NULL CREATE DATABASE [KozmetikStokSatis]
GO
USE [KozmetikStokSatis]
GO
/****** Object:  Table [dbo].[Kategoriler]    Script Date: 18.12.2026 00:04:51 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Kategoriler](
	[KategoriID] [int] IDENTITY(1,1) NOT NULL,
	[KategoriAdi] [nvarchar](100) NOT NULL,
	[Aciklama] [nvarchar](250) NULL,
PRIMARY KEY CLUSTERED 
(
	[KategoriID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Markalar]    Script Date: 18.12.2026 00:04:51 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Markalar](
	[MarkaID] [int] IDENTITY(1,1) NOT NULL,
	[MarkaAdi] [nvarchar](100) NOT NULL,
	[Ulke] [nvarchar](50) NULL,
PRIMARY KEY CLUSTERED 
(
	[MarkaID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Tedarikciler]    Script Date: 18.12.2026 00:04:51 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Tedarikciler](
	[TedarikciID] [int] IDENTITY(1,1) NOT NULL,
	[FirmaAdi] [nvarchar](150) NOT NULL,
	[YetkiliKisi] [nvarchar](100) NULL,
	[Telefon] [nvarchar](20) NOT NULL,
	[Email] [nvarchar](100) NULL,
	[Adres] [nvarchar](250) NULL,
PRIMARY KEY CLUSTERED 
(
	[TedarikciID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Urunler]    Script Date: 18.12.2026 00:04:51 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Urunler](
	[UrunID] [int] IDENTITY(1,1) NOT NULL,
	[BarkodNo] [nvarchar](50) NOT NULL,
	[UrunAdi] [nvarchar](150) NOT NULL,
	[KategoriID] [int] NOT NULL,
	[MarkaID] [int] NOT NULL,
	[TedarikciID] [int] NOT NULL,
	[AlisFiyati] [decimal](10, 2) NOT NULL,
	[SatisFiyati] [decimal](10, 2) NOT NULL,
	[StokMiktari] [int] NOT NULL,
	[KritikStokSeviyesi] [int] NOT NULL,
	[SonKullanmaTarihi] [date] NULL,
	[AktifMi] [bit] NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[UrunID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  View [dbo].[vw_KritikStokUrunler]    Script Date: 18.12.2026 00:04:51 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- 4. VIEW (Görünüm): Kritik Stok Seviyesinin Altına Düşen Ürünler Raporu
CREATE VIEW [dbo].[vw_KritikStokUrunler] AS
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
/****** Object:  Table [dbo].[Kullanicilar]    Script Date: 18.12.2026 00:04:51 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Kullanicilar](
	[KullaniciID] [int] IDENTITY(1,1) NOT NULL,
	[Ad] [nvarchar](50) NOT NULL,
	[Soyad] [nvarchar](50) NOT NULL,
	[KullaniciAdi] [nvarchar](50) NOT NULL,
	[Email] [nvarchar](100) NOT NULL,
	[SifreHash] [nvarchar](255) NOT NULL,
	[RolID] [int] NOT NULL,
	[EmailDogrulandiMi] [bit] NOT NULL,
	[KayitTarihi] [datetime] NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[KullaniciID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Satislar]    Script Date: 18.12.2026 00:04:51 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Satislar](
	[SatisID] [int] IDENTITY(1,1) NOT NULL,
	[FisNo] [nvarchar](30) NOT NULL,
	[KullaniciID] [int] NOT NULL,
	[SatisTarihi] [datetime] NOT NULL,
	[ToplamTutar] [decimal](12, 2) NOT NULL,
	[OdemeTuru] [nvarchar](30) NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[SatisID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[SatisDetaylari]    Script Date: 18.12.2026 00:04:51 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[SatisDetaylari](
	[DetayID] [int] IDENTITY(1,1) NOT NULL,
	[SatisID] [int] NOT NULL,
	[UrunID] [int] NOT NULL,
	[Adet] [int] NOT NULL,
	[BirimSatisFiyati] [decimal](10, 2) NOT NULL,
	[AraToplam]  AS ([Adet]*[BirimSatisFiyati]) PERSISTED,
PRIMARY KEY CLUSTERED 
(
	[DetayID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  View [dbo].[vw_SatisAnalizRaporu]    Script Date: 18.12.2026 00:04:51 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- 5. VIEW (Görünüm): Detaylı Satış ve Kâr Analizi Raporu
CREATE VIEW [dbo].[vw_SatisAnalizRaporu] AS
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
/****** Object:  Table [dbo].[DogrulamaKodlari]    Script Date: 18.12.2026 00:04:51 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[DogrulamaKodlari](
	[KodID] [int] IDENTITY(1,1) NOT NULL,
	[KullaniciID] [int] NOT NULL,
	[Kod] [char](6) NOT NULL,
	[OlusturmaTarihi] [datetime] NOT NULL,
	[SonGecerlilikTarihi] [datetime] NOT NULL,
	[KullanildiMi] [bit] NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[KodID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Roller]    Script Date: 18.12.2026 00:04:51 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Roller](
	[RolID] [int] IDENTITY(1,1) NOT NULL,
	[RolAdi] [nvarchar](50) NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[RolID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[StokHareketleri]    Script Date: 18.12.2026 00:04:51 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[StokHareketleri](
	[HareketID] [int] IDENTITY(1,1) NOT NULL,
	[UrunID] [int] NOT NULL,
	[HareketTipi] [nvarchar](20) NOT NULL,
	[Miktar] [int] NOT NULL,
	[Aciklama] [nvarchar](250) NULL,
	[Tarih] [datetime] NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[HareketID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
SET IDENTITY_INSERT [dbo].[Kategoriler] ON 

INSERT [dbo].[Kategoriler] ([KategoriID], [KategoriAdi], [Aciklama]) VALUES (1, N'Cilt Bakımı', N'Yüz temizleyiciler, nemlendiriciler, serumlar ve güneş kremleri')
INSERT [dbo].[Kategoriler] ([KategoriID], [KategoriAdi], [Aciklama]) VALUES (2, N'Makyaj', N'Fondöten, ruj, maskara, allık ve göz farları')
INSERT [dbo].[Kategoriler] ([KategoriID], [KategoriAdi], [Aciklama]) VALUES (3, N'Parfüm & Deodorant', N'Kadın, erkek parfümleri ve vücut spreyleri')
INSERT [dbo].[Kategoriler] ([KategoriID], [KategoriAdi], [Aciklama]) VALUES (4, N'Saç Bakımı', N'Şampuan, saç kremi, bakım yağları ve maskeler')
SET IDENTITY_INSERT [dbo].[Kategoriler] OFF
GO
SET IDENTITY_INSERT [dbo].[Kullanicilar] ON 

INSERT [dbo].[Kullanicilar] ([KullaniciID], [Ad], [Soyad], [KullaniciAdi], [Email], [SifreHash], [RolID], [EmailDogrulandiMi], [KayitTarihi]) VALUES (1, N'Varsayilan', N'Kasiyer', N'kasiyer', N'kasiyer@kozmetik.com', N'03AC674216F3E15C761EE1A5E255F067953623C8B388B4459E13F978D7C846F4', 2, 0, CAST(N'2026-12-17T15:46:00.833' AS DateTime))
INSERT [dbo].[Kullanicilar] ([KullaniciID], [Ad], [Soyad], [KullaniciAdi], [Email], [SifreHash], [RolID], [EmailDogrulandiMi], [KayitTarihi]) VALUES (2, N'Selin', N'Yılmaz', N'selin', N'selin.yilmaz@x19cosmetics.com', N'03AC674216F3E15C761EE1A5E255F067953623C8B388B4459E13F978D7C846F4', 3, 0, CAST(N'2026-12-17T19:40:48.687' AS DateTime))
SET IDENTITY_INSERT [dbo].[Kullanicilar] OFF
GO
SET IDENTITY_INSERT [dbo].[Markalar] ON 

INSERT [dbo].[Markalar] ([MarkaID], [MarkaAdi], [Ulke]) VALUES (1, N'L''Oréal Paris', N'Fransa')
INSERT [dbo].[Markalar] ([MarkaID], [MarkaAdi], [Ulke]) VALUES (2, N'Flormar', N'Türkiye')
INSERT [dbo].[Markalar] ([MarkaID], [MarkaAdi], [Ulke]) VALUES (3, N'Sinoz', N'Türkiye')
INSERT [dbo].[Markalar] ([MarkaID], [MarkaAdi], [Ulke]) VALUES (4, N'Bioxcin', N'Türkiye')
SET IDENTITY_INSERT [dbo].[Markalar] OFF
GO
SET IDENTITY_INSERT [dbo].[Roller] ON 

INSERT [dbo].[Roller] ([RolID], [RolAdi]) VALUES (1, N'Admin')
INSERT [dbo].[Roller] ([RolID], [RolAdi]) VALUES (2, N'Kasiyer')
INSERT [dbo].[Roller] ([RolID], [RolAdi]) VALUES (3, N'Mudur')
SET IDENTITY_INSERT [dbo].[Roller] OFF
GO
SET IDENTITY_INSERT [dbo].[SatisDetaylari] ON 

INSERT [dbo].[SatisDetaylari] ([DetayID], [SatisID], [UrunID], [Adet], [BirimSatisFiyati]) VALUES (1, 3, 8, 1, CAST(299.90 AS Decimal(10, 2)))
INSERT [dbo].[SatisDetaylari] ([DetayID], [SatisID], [UrunID], [Adet], [BirimSatisFiyati]) VALUES (2, 3, 1, 1, CAST(549.90 AS Decimal(10, 2)))
INSERT [dbo].[SatisDetaylari] ([DetayID], [SatisID], [UrunID], [Adet], [BirimSatisFiyati]) VALUES (3, 4, 16, 1, CAST(399.90 AS Decimal(10, 2)))
INSERT [dbo].[SatisDetaylari] ([DetayID], [SatisID], [UrunID], [Adet], [BirimSatisFiyati]) VALUES (4, 5, 16, 1, CAST(399.90 AS Decimal(10, 2)))
INSERT [dbo].[SatisDetaylari] ([DetayID], [SatisID], [UrunID], [Adet], [BirimSatisFiyati]) VALUES (5, 6, 19, 1, CAST(189.90 AS Decimal(10, 2)))
INSERT [dbo].[SatisDetaylari] ([DetayID], [SatisID], [UrunID], [Adet], [BirimSatisFiyati]) VALUES (6, 7, 19, 1, CAST(189.90 AS Decimal(10, 2)))
INSERT [dbo].[SatisDetaylari] ([DetayID], [SatisID], [UrunID], [Adet], [BirimSatisFiyati]) VALUES (7, 8, 11, 1, CAST(349.90 AS Decimal(10, 2)))
INSERT [dbo].[SatisDetaylari] ([DetayID], [SatisID], [UrunID], [Adet], [BirimSatisFiyati]) VALUES (8, 9, 16, 1, CAST(399.90 AS Decimal(10, 2)))
SET IDENTITY_INSERT [dbo].[SatisDetaylari] OFF
GO
SET IDENTITY_INSERT [dbo].[Satislar] ON 

INSERT [dbo].[Satislar] ([SatisID], [FisNo], [KullaniciID], [SatisTarihi], [ToplamTutar], [OdemeTuru]) VALUES (3, N'FIS-20261217154617', 1, CAST(N'2026-12-17T15:46:17.600' AS DateTime), CAST(849.80 AS Decimal(12, 2)), N'Kredi Kartı')
INSERT [dbo].[Satislar] ([SatisID], [FisNo], [KullaniciID], [SatisTarihi], [ToplamTutar], [OdemeTuru]) VALUES (4, N'FIS-20261217184136', 1, CAST(N'2026-12-17T18:41:36.433' AS DateTime), CAST(399.90 AS Decimal(12, 2)), N'Nakit')
INSERT [dbo].[Satislar] ([SatisID], [FisNo], [KullaniciID], [SatisTarihi], [ToplamTutar], [OdemeTuru]) VALUES (5, N'FIS-20261217184145', 1, CAST(N'2026-12-17T18:41:45.547' AS DateTime), CAST(399.90 AS Decimal(12, 2)), N'Nakit')
INSERT [dbo].[Satislar] ([SatisID], [FisNo], [KullaniciID], [SatisTarihi], [ToplamTutar], [OdemeTuru]) VALUES (6, N'FIS-20261217212652', 1, CAST(N'2026-12-17T21:26:52.990' AS DateTime), CAST(189.90 AS Decimal(12, 2)), N'Kredi Kartı')
INSERT [dbo].[Satislar] ([SatisID], [FisNo], [KullaniciID], [SatisTarihi], [ToplamTutar], [OdemeTuru]) VALUES (7, N'FIS-20261217215824', 1, CAST(N'2026-12-17T21:58:24.923' AS DateTime), CAST(189.90 AS Decimal(12, 2)), N'Kredi Kartı')
INSERT [dbo].[Satislar] ([SatisID], [FisNo], [KullaniciID], [SatisTarihi], [ToplamTutar], [OdemeTuru]) VALUES (8, N'FIS-20261217215927', 1, CAST(N'2026-12-17T21:59:27.243' AS DateTime), CAST(349.90 AS Decimal(12, 2)), N'Nakit')
INSERT [dbo].[Satislar] ([SatisID], [FisNo], [KullaniciID], [SatisTarihi], [ToplamTutar], [OdemeTuru]) VALUES (9, N'FIS-20261217232710', 1, CAST(N'2026-12-17T23:27:10.910' AS DateTime), CAST(399.90 AS Decimal(12, 2)), N'Nakit')
SET IDENTITY_INSERT [dbo].[Satislar] OFF
GO
SET IDENTITY_INSERT [dbo].[StokHareketleri] ON 

INSERT [dbo].[StokHareketleri] ([HareketID], [UrunID], [HareketTipi], [Miktar], [Aciklama], [Tarih]) VALUES (1, 8, N'ÇIKIŞ', 1, N'Satış Fişi ID: 3', CAST(N'2026-12-17T15:46:17.630' AS DateTime))
INSERT [dbo].[StokHareketleri] ([HareketID], [UrunID], [HareketTipi], [Miktar], [Aciklama], [Tarih]) VALUES (2, 1, N'ÇIKIŞ', 1, N'Satış Fişi ID: 3', CAST(N'2026-12-17T15:46:17.637' AS DateTime))
INSERT [dbo].[StokHareketleri] ([HareketID], [UrunID], [HareketTipi], [Miktar], [Aciklama], [Tarih]) VALUES (3, 16, N'ÇIKIŞ', 1, N'Satış Fişi ID: 4', CAST(N'2026-12-17T18:41:36.453' AS DateTime))
INSERT [dbo].[StokHareketleri] ([HareketID], [UrunID], [HareketTipi], [Miktar], [Aciklama], [Tarih]) VALUES (4, 16, N'ÇIKIŞ', 1, N'Satış Fişi ID: 5', CAST(N'2026-12-17T18:41:45.547' AS DateTime))
INSERT [dbo].[StokHareketleri] ([HareketID], [UrunID], [HareketTipi], [Miktar], [Aciklama], [Tarih]) VALUES (5, 19, N'ÇIKIŞ', 1, N'Satış Fişi ID: 6', CAST(N'2026-12-17T21:26:53.013' AS DateTime))
INSERT [dbo].[StokHareketleri] ([HareketID], [UrunID], [HareketTipi], [Miktar], [Aciklama], [Tarih]) VALUES (6, 19, N'ÇIKIŞ', 1, N'Satış Fişi ID: 7', CAST(N'2026-12-17T21:58:24.947' AS DateTime))
INSERT [dbo].[StokHareketleri] ([HareketID], [UrunID], [HareketTipi], [Miktar], [Aciklama], [Tarih]) VALUES (7, 11, N'ÇIKIŞ', 1, N'Satış Fişi ID: 8', CAST(N'2026-12-17T21:59:27.267' AS DateTime))
INSERT [dbo].[StokHareketleri] ([HareketID], [UrunID], [HareketTipi], [Miktar], [Aciklama], [Tarih]) VALUES (8, 16, N'ÇIKIŞ', 1, N'Satış Fişi ID: 9', CAST(N'2026-12-17T23:27:10.933' AS DateTime))
SET IDENTITY_INSERT [dbo].[StokHareketleri] OFF
GO
SET IDENTITY_INSERT [dbo].[Tedarikciler] ON 

INSERT [dbo].[Tedarikciler] ([TedarikciID], [FirmaAdi], [YetkiliKisi], [Telefon], [Email], [Adres]) VALUES (1, N'Anadolu Kozmetik Dağıtım A.Ş.', N'Mehmet Yılmaz', N'0212 555 1020', N'siparis@anadolukozmetik.com', N'İstanbul')
INSERT [dbo].[Tedarikciler] ([TedarikciID], [FirmaAdi], [YetkiliKisi], [Telefon], [Email], [Adres]) VALUES (2, N'Doğu Dermokozmetik Ecza Deposu', N'Ayşe Demir', N'0424 233 4455', N'info@dogudermo.com', N'Elazığ')
SET IDENTITY_INSERT [dbo].[Tedarikciler] OFF
GO
SET IDENTITY_INSERT [dbo].[Urunler] ON 

INSERT [dbo].[Urunler] ([UrunID], [BarkodNo], [UrunAdi], [KategoriID], [MarkaID], [TedarikciID], [AlisFiyati], [SatisFiyati], [StokMiktari], [KritikStokSeviyesi], [SonKullanmaTarihi], [AktifMi]) VALUES (1, N'869000100101', N'Revitalift Clinical SPF 50+ Fluid 50ml', 1, 1, 1, CAST(320.00 AS Decimal(10, 2)), CAST(549.90 AS Decimal(10, 2)), 24, 10, CAST(N'2028-06-30' AS Date), 1)
INSERT [dbo].[Urunler] ([UrunID], [BarkodNo], [UrunAdi], [KategoriID], [MarkaID], [TedarikciID], [AlisFiyati], [SatisFiyati], [StokMiktari], [KritikStokSeviyesi], [SonKullanmaTarihi], [AktifMi]) VALUES (2, N'869000100102', N'Sheer Up 18 Ruj', 2, 2, 1, CAST(110.00 AS Decimal(10, 2)), CAST(219.90 AS Decimal(10, 2)), 8, 10, CAST(N'2027-11-15' AS Date), 1)
INSERT [dbo].[Urunler] ([UrunID], [BarkodNo], [UrunAdi], [KategoriID], [MarkaID], [TedarikciID], [AlisFiyati], [SatisFiyati], [StokMiktari], [KritikStokSeviyesi], [SonKullanmaTarihi], [AktifMi]) VALUES (3, N'869000100103', N'Vücut Peelingi (Body Scrub) 250ml', 1, 3, 2, CAST(140.00 AS Decimal(10, 2)), CAST(269.90 AS Decimal(10, 2)), 30, 12, CAST(N'2028-03-20' AS Date), 1)
INSERT [dbo].[Urunler] ([UrunID], [BarkodNo], [UrunAdi], [KategoriID], [MarkaID], [TedarikciID], [AlisFiyati], [SatisFiyati], [StokMiktari], [KritikStokSeviyesi], [SonKullanmaTarihi], [AktifMi]) VALUES (4, N'869000100104', N'Sun Care Acnium SPF 50+ Güneş Kremi', 1, 4, 2, CAST(210.00 AS Decimal(10, 2)), CAST(389.90 AS Decimal(10, 2)), 15, 8, CAST(N'2027-09-01' AS Date), 1)
INSERT [dbo].[Urunler] ([UrunID], [BarkodNo], [UrunAdi], [KategoriID], [MarkaID], [TedarikciID], [AlisFiyati], [SatisFiyati], [StokMiktari], [KritikStokSeviyesi], [SonKullanmaTarihi], [AktifMi]) VALUES (5, N'869000100105', N'Güneş kremi ', 1, 4, 1, CAST(230.00 AS Decimal(10, 2)), CAST(300.00 AS Decimal(10, 2)), 20, 10, NULL, 1)
INSERT [dbo].[Urunler] ([UrunID], [BarkodNo], [UrunAdi], [KategoriID], [MarkaID], [TedarikciID], [AlisFiyati], [SatisFiyati], [StokMiktari], [KritikStokSeviyesi], [SonKullanmaTarihi], [AktifMi]) VALUES (6, N'869000100201', N'Hyaluronik Asit Nemlendirici Serum 30ml', 1, 1, 1, CAST(220.00 AS Decimal(10, 2)), CAST(419.90 AS Decimal(10, 2)), 18, 10, CAST(N'2028-05-15' AS Date), 1)
INSERT [dbo].[Urunler] ([UrunID], [BarkodNo], [UrunAdi], [KategoriID], [MarkaID], [TedarikciID], [AlisFiyati], [SatisFiyati], [StokMiktari], [KritikStokSeviyesi], [SonKullanmaTarihi], [AktifMi]) VALUES (7, N'869000100202', N'Niacinamide %10 Gözenek Karşıtı Serum', 1, 1, 1, CAST(195.00 AS Decimal(10, 2)), CAST(369.90 AS Decimal(10, 2)), 6, 10, CAST(N'2028-03-20' AS Date), 1)
INSERT [dbo].[Urunler] ([UrunID], [BarkodNo], [UrunAdi], [KategoriID], [MarkaID], [TedarikciID], [AlisFiyati], [SatisFiyati], [StokMiktari], [KritikStokSeviyesi], [SonKullanmaTarihi], [AktifMi]) VALUES (8, N'869000100203', N'C Vitamini Aydınlatıcı Tonik 200ml', 1, 1, 1, CAST(160.00 AS Decimal(10, 2)), CAST(299.90 AS Decimal(10, 2)), 21, 8, CAST(N'2027-11-30' AS Date), 1)
INSERT [dbo].[Urunler] ([UrunID], [BarkodNo], [UrunAdi], [KategoriID], [MarkaID], [TedarikciID], [AlisFiyati], [SatisFiyati], [StokMiktari], [KritikStokSeviyesi], [SonKullanmaTarihi], [AktifMi]) VALUES (9, N'869000100204', N'Hassas Ciltler İçin Yüz Yıkama Jeli 250ml', 1, 1, 1, CAST(145.00 AS Decimal(10, 2)), CAST(279.90 AS Decimal(10, 2)), 35, 10, CAST(N'2028-08-10' AS Date), 1)
INSERT [dbo].[Urunler] ([UrunID], [BarkodNo], [UrunAdi], [KategoriID], [MarkaID], [TedarikciID], [AlisFiyati], [SatisFiyati], [StokMiktari], [KritikStokSeviyesi], [SonKullanmaTarihi], [AktifMi]) VALUES (10, N'869000100205', N'Micellar Makyaj Temizleme Suyu 400ml', 1, 1, 1, CAST(110.00 AS Decimal(10, 2)), CAST(219.90 AS Decimal(10, 2)), 9, 10, CAST(N'2027-12-01' AS Date), 1)
INSERT [dbo].[Urunler] ([UrunID], [BarkodNo], [UrunAdi], [KategoriID], [MarkaID], [TedarikciID], [AlisFiyati], [SatisFiyati], [StokMiktari], [KritikStokSeviyesi], [SonKullanmaTarihi], [AktifMi]) VALUES (11, N'869000100206', N'Göz Çevresi Kafein Serumu 15ml', 1, 1, 1, CAST(180.00 AS Decimal(10, 2)), CAST(349.90 AS Decimal(10, 2)), 13, 5, CAST(N'2028-01-25' AS Date), 1)
INSERT [dbo].[Urunler] ([UrunID], [BarkodNo], [UrunAdi], [KategoriID], [MarkaID], [TedarikciID], [AlisFiyati], [SatisFiyati], [StokMiktari], [KritikStokSeviyesi], [SonKullanmaTarihi], [AktifMi]) VALUES (12, N'869000100207', N'Yoğun Nemlendirici Dudak Balmı', 1, 1, 1, CAST(65.00 AS Decimal(10, 2)), CAST(129.90 AS Decimal(10, 2)), 40, 12, CAST(N'2028-09-18' AS Date), 1)
INSERT [dbo].[Urunler] ([UrunID], [BarkodNo], [UrunAdi], [KategoriID], [MarkaID], [TedarikciID], [AlisFiyati], [SatisFiyati], [StokMiktari], [KritikStokSeviyesi], [SonKullanmaTarihi], [AktifMi]) VALUES (13, N'869000100208', N'Hacim Veren Siyah Maskara', 2, 1, 1, CAST(175.00 AS Decimal(10, 2)), CAST(329.90 AS Decimal(10, 2)), 5, 10, CAST(N'2027-10-12' AS Date), 1)
INSERT [dbo].[Urunler] ([UrunID], [BarkodNo], [UrunAdi], [KategoriID], [MarkaID], [TedarikciID], [AlisFiyati], [SatisFiyati], [StokMiktari], [KritikStokSeviyesi], [SonKullanmaTarihi], [AktifMi]) VALUES (14, N'869000100209', N'Mat Bitişli Likit Ruj - Nude Pink', 2, 1, 1, CAST(130.00 AS Decimal(10, 2)), CAST(249.90 AS Decimal(10, 2)), 19, 8, CAST(N'2028-02-14' AS Date), 1)
INSERT [dbo].[Urunler] ([UrunID], [BarkodNo], [UrunAdi], [KategoriID], [MarkaID], [TedarikciID], [AlisFiyati], [SatisFiyati], [StokMiktari], [KritikStokSeviyesi], [SonKullanmaTarihi], [AktifMi]) VALUES (15, N'869000100210', N'Suya Dayanıklı Siyah Eyeliner', 2, 1, 1, CAST(120.00 AS Decimal(10, 2)), CAST(229.90 AS Decimal(10, 2)), 7, 10, CAST(N'2027-09-05' AS Date), 1)
INSERT [dbo].[Urunler] ([UrunID], [BarkodNo], [UrunAdi], [KategoriID], [MarkaID], [TedarikciID], [AlisFiyati], [SatisFiyati], [StokMiktari], [KritikStokSeviyesi], [SonKullanmaTarihi], [AktifMi]) VALUES (16, N'869000100211', N'Doğal Bitişli BB Krem SPF 20 - Orta', 2, 1, 1, CAST(210.00 AS Decimal(10, 2)), CAST(399.90 AS Decimal(10, 2)), 13, 8, CAST(N'2028-04-22' AS Date), 1)
INSERT [dbo].[Urunler] ([UrunID], [BarkodNo], [UrunAdi], [KategoriID], [MarkaID], [TedarikciID], [AlisFiyati], [SatisFiyati], [StokMiktari], [KritikStokSeviyesi], [SonKullanmaTarihi], [AktifMi]) VALUES (17, N'869000100212', N'Transparan Sabitleyici Pudra 10g', 2, 1, 1, CAST(165.00 AS Decimal(10, 2)), CAST(319.90 AS Decimal(10, 2)), 11, 5, CAST(N'2028-07-01' AS Date), 1)
INSERT [dbo].[Urunler] ([UrunID], [BarkodNo], [UrunAdi], [KategoriID], [MarkaID], [TedarikciID], [AlisFiyati], [SatisFiyati], [StokMiktari], [KritikStokSeviyesi], [SonKullanmaTarihi], [AktifMi]) VALUES (18, N'869000100213', N'Krem Allık - Şeftali Tonu', 2, 1, 1, CAST(140.00 AS Decimal(10, 2)), CAST(269.90 AS Decimal(10, 2)), 25, 8, CAST(N'2028-06-30' AS Date), 1)
INSERT [dbo].[Urunler] ([UrunID], [BarkodNo], [UrunAdi], [KategoriID], [MarkaID], [TedarikciID], [AlisFiyati], [SatisFiyati], [StokMiktari], [KritikStokSeviyesi], [SonKullanmaTarihi], [AktifMi]) VALUES (19, N'869000100214', N'Kaş Sabitleyici Şeffaf Jel', 2, 1, 1, CAST(95.00 AS Decimal(10, 2)), CAST(189.90 AS Decimal(10, 2)), 3, 10, CAST(N'2027-11-15' AS Date), 1)
INSERT [dbo].[Urunler] ([UrunID], [BarkodNo], [UrunAdi], [KategoriID], [MarkaID], [TedarikciID], [AlisFiyati], [SatisFiyati], [StokMiktari], [KritikStokSeviyesi], [SonKullanmaTarihi], [AktifMi]) VALUES (20, N'869000100215', N'Işıltılı Likit Aydınlatıcı 15ml', 2, 1, 1, CAST(155.00 AS Decimal(10, 2)), CAST(299.90 AS Decimal(10, 2)), 20, 6, CAST(N'2028-10-01' AS Date), 1)
INSERT [dbo].[Urunler] ([UrunID], [BarkodNo], [UrunAdi], [KategoriID], [MarkaID], [TedarikciID], [AlisFiyati], [SatisFiyati], [StokMiktari], [KritikStokSeviyesi], [SonKullanmaTarihi], [AktifMi]) VALUES (21, N'85792507852', N'Parfüm', 3, 4, 1, CAST(560.00 AS Decimal(10, 2)), CAST(650.00 AS Decimal(10, 2)), 6, 10, CAST(N'2027-06-14' AS Date), 1)
INSERT [dbo].[Urunler] ([UrunID], [BarkodNo], [UrunAdi], [KategoriID], [MarkaID], [TedarikciID], [AlisFiyati], [SatisFiyati], [StokMiktari], [KritikStokSeviyesi], [SonKullanmaTarihi], [AktifMi]) VALUES (22, N'85789137805', N'Saç Maskesi', 4, 2, 1, CAST(120.00 AS Decimal(10, 2)), CAST(149.00 AS Decimal(10, 2)), 23, 10, CAST(N'2027-09-25' AS Date), 1)
INSERT [dbo].[Urunler] ([UrunID], [BarkodNo], [UrunAdi], [KategoriID], [MarkaID], [TedarikciID], [AlisFiyati], [SatisFiyati], [StokMiktari], [KritikStokSeviyesi], [SonKullanmaTarihi], [AktifMi]) VALUES (23, N'88492750', N'ondokuz', 2, 1, 1, CAST(89.00 AS Decimal(10, 2)), CAST(123.00 AS Decimal(10, 2)), 21, 10, CAST(N'2026-12-08' AS Date), 0)
SET IDENTITY_INSERT [dbo].[Urunler] OFF
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [UQ__Kategori__110FF79E7E8984BD]    Script Date: 18.12.2026 00:04:51 ******/
ALTER TABLE [dbo].[Kategoriler] ADD UNIQUE NONCLUSTERED 
(
	[KategoriAdi] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [UQ__Kullanic__5BAE6A75EEAE7287]    Script Date: 18.12.2026 00:04:51 ******/
ALTER TABLE [dbo].[Kullanicilar] ADD UNIQUE NONCLUSTERED 
(
	[KullaniciAdi] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [UQ__Kullanic__A9D10534473693F1]    Script Date: 18.12.2026 00:04:51 ******/
ALTER TABLE [dbo].[Kullanicilar] ADD UNIQUE NONCLUSTERED 
(
	[Email] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [UQ__Markalar__16F7A96B1F2C9111]    Script Date: 18.12.2026 00:04:51 ******/
ALTER TABLE [dbo].[Markalar] ADD UNIQUE NONCLUSTERED 
(
	[MarkaAdi] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [UQ__Roller__85F2635DFA8AB7E0]    Script Date: 18.12.2026 00:04:51 ******/
ALTER TABLE [dbo].[Roller] ADD UNIQUE NONCLUSTERED 
(
	[RolAdi] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [UQ__Satislar__61CDCE24B1C1F499]    Script Date: 18.12.2026 00:04:51 ******/
ALTER TABLE [dbo].[Satislar] ADD UNIQUE NONCLUSTERED 
(
	[FisNo] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [UQ__Urunler__FA8C06C6D172FEF0]    Script Date: 18.12.2026 00:04:51 ******/
ALTER TABLE [dbo].[Urunler] ADD UNIQUE NONCLUSTERED 
(
	[BarkodNo] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
ALTER TABLE [dbo].[DogrulamaKodlari] ADD  DEFAULT (getdate()) FOR [OlusturmaTarihi]
GO
ALTER TABLE [dbo].[DogrulamaKodlari] ADD  DEFAULT ((0)) FOR [KullanildiMi]
GO
ALTER TABLE [dbo].[Kullanicilar] ADD  DEFAULT ((0)) FOR [EmailDogrulandiMi]
GO
ALTER TABLE [dbo].[Kullanicilar] ADD  DEFAULT (getdate()) FOR [KayitTarihi]
GO
ALTER TABLE [dbo].[Satislar] ADD  DEFAULT (getdate()) FOR [SatisTarihi]
GO
ALTER TABLE [dbo].[Satislar] ADD  DEFAULT ((0)) FOR [ToplamTutar]
GO
ALTER TABLE [dbo].[StokHareketleri] ADD  DEFAULT (getdate()) FOR [Tarih]
GO
ALTER TABLE [dbo].[Urunler] ADD  DEFAULT ((0)) FOR [StokMiktari]
GO
ALTER TABLE [dbo].[Urunler] ADD  DEFAULT ((10)) FOR [KritikStokSeviyesi]
GO
ALTER TABLE [dbo].[Urunler] ADD  DEFAULT ((1)) FOR [AktifMi]
GO
ALTER TABLE [dbo].[DogrulamaKodlari]  WITH CHECK ADD FOREIGN KEY([KullaniciID])
REFERENCES [dbo].[Kullanicilar] ([KullaniciID])
ON DELETE CASCADE
GO
ALTER TABLE [dbo].[Kullanicilar]  WITH CHECK ADD FOREIGN KEY([RolID])
REFERENCES [dbo].[Roller] ([RolID])
GO
ALTER TABLE [dbo].[SatisDetaylari]  WITH CHECK ADD FOREIGN KEY([SatisID])
REFERENCES [dbo].[Satislar] ([SatisID])
ON DELETE CASCADE
GO
ALTER TABLE [dbo].[SatisDetaylari]  WITH CHECK ADD FOREIGN KEY([UrunID])
REFERENCES [dbo].[Urunler] ([UrunID])
GO
ALTER TABLE [dbo].[Satislar]  WITH CHECK ADD FOREIGN KEY([KullaniciID])
REFERENCES [dbo].[Kullanicilar] ([KullaniciID])
GO
ALTER TABLE [dbo].[StokHareketleri]  WITH CHECK ADD FOREIGN KEY([UrunID])
REFERENCES [dbo].[Urunler] ([UrunID])
GO
ALTER TABLE [dbo].[Urunler]  WITH CHECK ADD FOREIGN KEY([KategoriID])
REFERENCES [dbo].[Kategoriler] ([KategoriID])
GO
ALTER TABLE [dbo].[Urunler]  WITH CHECK ADD FOREIGN KEY([MarkaID])
REFERENCES [dbo].[Markalar] ([MarkaID])
GO
ALTER TABLE [dbo].[Urunler]  WITH CHECK ADD FOREIGN KEY([TedarikciID])
REFERENCES [dbo].[Tedarikciler] ([TedarikciID])
GO
ALTER TABLE [dbo].[SatisDetaylari]  WITH CHECK ADD CHECK  (([Adet]>(0)))
GO
ALTER TABLE [dbo].[Satislar]  WITH CHECK ADD CHECK  (([OdemeTuru]='Havale/EFT' OR [OdemeTuru]='Kredi Kartı' OR [OdemeTuru]='Nakit'))
GO
ALTER TABLE [dbo].[StokHareketleri]  WITH CHECK ADD CHECK  (([HareketTipi]='İADE' OR [HareketTipi]='ÇIKIŞ' OR [HareketTipi]='GİRİŞ'))
GO
ALTER TABLE [dbo].[Urunler]  WITH CHECK ADD CHECK  (([AlisFiyati]>=(0)))
GO
ALTER TABLE [dbo].[Urunler]  WITH CHECK ADD CHECK  (([SatisFiyati]>=(0)))
GO
ALTER TABLE [dbo].[Urunler]  WITH CHECK ADD CHECK  (([StokMiktari]>=(0)))
GO
/****** Object:  StoredProcedure [dbo].[sp_SatisKalemiEkle]    Script Date: 18.12.2026 00:04:51 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- 3. STORED PROCEDURE (Saklı Yordam): Güvenli Satış Kalemi Ekleme ve Fiş Toplamını Güncelleme
CREATE PROCEDURE [dbo].[sp_SatisKalemiEkle]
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
/****** Object:  Trigger [dbo].[trg_SatisSonrasiStokDus]    Script Date: 18.12.2026 00:04:51 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- 1. TRIGGER (Tetikleyici): Satış Detayı eklendiğinde stoğu otomatik düşürür ve StokHareketleri'ne log yazar
CREATE TRIGGER [dbo].[trg_SatisSonrasiStokDus]
ON [dbo].[SatisDetaylari]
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
ALTER TABLE [dbo].[SatisDetaylari] ENABLE TRIGGER [trg_SatisSonrasiStokDus]
GO
/****** Object:  Trigger [dbo].[trg_StokGirisEkle]    Script Date: 18.12.2026 00:04:51 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- 2. TRIGGER (Tetikleyici): Yeni stok girişi yapıldığında (StokHareketleri'ne 'GİRİŞ' eklendiğinde) ürün stoğunu artırır
CREATE TRIGGER [dbo].[trg_StokGirisEkle]
ON [dbo].[StokHareketleri]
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
ALTER TABLE [dbo].[StokHareketleri] ENABLE TRIGGER [trg_StokGirisEkle]
GO
USE [master]
GO
ALTER DATABASE [KozmetikStokSatis] SET  READ_WRITE 
GO
