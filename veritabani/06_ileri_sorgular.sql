-- Sinema Rezervasyon Sistemi - Ileri Seviye SELECT Sorgulari (MS Access)
-- Alt sorgu, NOT EXISTS, LEFT JOIN / IS NULL, IIf, Weekday, Hour, DISTINCT alt tablo
-- ve HAVING ornekleri. Her sorgu Access sorgu tasarimcisinda (SQL gorunumu) tek tek calistirilabilir.

-- 1) Hic gosterimi planlanmamis filmler (LEFT JOIN + IS NULL)
SELECT f.film_no, f.ad, f.tur, f.vizyon_tarihi
FROM FILM AS f
     LEFT JOIN GOSTERIM AS g ON f.film_no = g.film_no
WHERE g.gosterim_no IS NULL
ORDER BY f.vizyon_tarihi;

-- 2) Her gosterimin doluluk orani (yuzde) - iptaller haric
SELECT g.gosterim_no, f.ad AS film_adi, s.ad AS sinema_adi, sa.ad AS salon_adi, g.tarih,
       sa.kapasite,
       (SELECT COUNT(*) FROM REZERVASYON AS r
        WHERE r.gosterim_no = g.gosterim_no AND r.odeme_durumu <> 'Iptal') AS dolu_koltuk,
       Round(100 * (SELECT COUNT(*) FROM REZERVASYON AS r
                    WHERE r.gosterim_no = g.gosterim_no AND r.odeme_durumu <> 'Iptal') / sa.kapasite, 2) AS doluluk_yuzde
FROM ((GOSTERIM AS g
      INNER JOIN FILM AS f ON g.film_no = f.film_no)
      INNER JOIN SALON AS sa ON (g.sinema_no = sa.sinema_no AND g.salon_no = sa.salon_no))
      INNER JOIN SINEMA AS s ON sa.sinema_no = s.sinema_no
ORDER BY 8 DESC, g.gosterim_no;

-- 3) Tur bazinda odenen bilet ve hasilat (bileti satilmamis turler de 0 ile listelenir)
SELECT f.tur,
       COUNT(r.rezervasyon_no) AS odenen_bilet,
       SUM(IIf(IsNull(r.rezervasyon_no), 0, g.bilet_fiyati)) AS hasilat
FROM (FILM AS f
     INNER JOIN GOSTERIM AS g ON f.film_no = g.film_no)
     LEFT JOIN (SELECT rezervasyon_no, gosterim_no FROM REZERVASYON WHERE odeme_durumu = 'Odendi') AS r
            ON g.gosterim_no = r.gosterim_no
GROUP BY f.tur
ORDER BY 3 DESC;

-- 4) Bilet fiyati, tum gosterimlerin ortalama fiyatinin uzerinde olan gosterimler (alt sorgu)
SELECT g.gosterim_no, f.ad AS film_adi, g.tarih, g.baslangic_saati, g.bilet_fiyati
FROM GOSTERIM AS g
     INNER JOIN FILM AS f ON g.film_no = f.film_no
WHERE g.bilet_fiyati > (SELECT AVG(bilet_fiyati) FROM GOSTERIM)
ORDER BY g.bilet_fiyati DESC;

-- 5) Her musterinin izledigi (rezervasyon yaptigi) farkli film sayisi
--    Access COUNT(DISTINCT ...) desteklemedigi icin DISTINCT alt tablo kullanildi
SELECT m.musteri_no, m.ad & ' ' & m.soyad AS musteri, COUNT(*) AS farkli_film_sayisi
FROM MUSTERI AS m
     INNER JOIN (SELECT DISTINCT r.musteri_no, g.film_no
                 FROM REZERVASYON AS r INNER JOIN GOSTERIM AS g ON r.gosterim_no = g.gosterim_no
                 WHERE r.odeme_durumu <> 'Iptal') AS mf
     ON m.musteri_no = mf.musteri_no
GROUP BY m.musteri_no, m.ad, m.soyad
ORDER BY 3 DESC, m.musteri_no;

-- 6) Odemesi bekleyen rezervasyonu olan musteriler ve bekleyen toplam tutar (EXISTS)
SELECT m.musteri_no, m.ad & ' ' & m.soyad AS musteri, m.eposta,
       (SELECT SUM(g.bilet_fiyati) FROM REZERVASYON AS r INNER JOIN GOSTERIM AS g ON r.gosterim_no = g.gosterim_no
        WHERE r.musteri_no = m.musteri_no AND r.odeme_durumu = 'Beklemede') AS bekleyen_tutar
FROM MUSTERI AS m
WHERE EXISTS (SELECT 1 FROM REZERVASYON AS r
              WHERE r.musteri_no = m.musteri_no AND r.odeme_durumu = 'Beklemede')
ORDER BY m.musteri_no;

-- 7) Hic iptal edilmis rezervasyonu olmayan musteriler (NOT EXISTS)
SELECT m.musteri_no, m.ad, m.soyad
FROM MUSTERI AS m
WHERE NOT EXISTS (SELECT 1 FROM REZERVASYON AS r
                  WHERE r.musteri_no = m.musteri_no AND r.odeme_durumu = 'Iptal')
ORDER BY m.musteri_no;

-- 8) Odeme durumlarina gore rezervasyon dagilimi ve yuzdesi
SELECT r.odeme_durumu, COUNT(*) AS adet,
       Round(100 * COUNT(*) / (SELECT COUNT(*) FROM REZERVASYON), 2) AS yuzde
FROM REZERVASYON AS r
GROUP BY r.odeme_durumu
ORDER BY 2 DESC;

-- 9) Hafta ici / hafta sonu odenen bilet sayisi ve hasilat (Weekday(..., 2): 1=Pazartesi ... 7=Pazar)
SELECT IIf(Weekday(g.tarih, 2) >= 6, 'Hafta Sonu', 'Hafta Ici') AS gun_tipi,
       COUNT(r.rezervasyon_no) AS odenen_bilet,
       SUM(IIf(IsNull(r.rezervasyon_no), 0, g.bilet_fiyati)) AS hasilat
FROM GOSTERIM AS g
     LEFT JOIN (SELECT rezervasyon_no, gosterim_no FROM REZERVASYON WHERE odeme_durumu = 'Odendi') AS r
            ON g.gosterim_no = r.gosterim_no
GROUP BY IIf(Weekday(g.tarih, 2) >= 6, 'Hafta Sonu', 'Hafta Ici');

-- 10) Aksam seanslari (18:00 ve sonrasi) - film, salon ve bitis saati
SELECT g.gosterim_no, f.ad AS film_adi, s.ad AS sinema_adi, g.tarih,
       Format(g.baslangic_saati, 'hh:nn') AS baslangic,
       Format(DateAdd('n', f.sure_dk, g.baslangic_saati), 'hh:nn') AS bitis
FROM ((GOSTERIM AS g
      INNER JOIN FILM AS f ON g.film_no = f.film_no)
      INNER JOIN SALON AS sa ON (g.sinema_no = sa.sinema_no AND g.salon_no = sa.salon_no))
      INNER JOIN SINEMA AS s ON sa.sinema_no = s.sinema_no
WHERE Hour(g.baslangic_saati) >= 18
ORDER BY g.tarih, g.baslangic_saati;

-- 11) Birden fazla sinemada gosterilen filmler (HAVING + DISTINCT alt tablo)
SELECT f.film_no, f.ad, COUNT(*) AS sinema_sayisi
FROM FILM AS f
     INNER JOIN (SELECT DISTINCT film_no, sinema_no FROM GOSTERIM) AS fs ON f.film_no = fs.film_no
GROUP BY f.film_no, f.ad
HAVING COUNT(*) > 1
ORDER BY 3 DESC, f.film_no;

-- 12) Her salonun en pahali gosterimi (iliskili alt sorgu ile MAX)
SELECT s.ad AS sinema_adi, sa.ad AS salon_adi, f.ad AS film_adi, g.tarih, g.bilet_fiyati
FROM ((GOSTERIM AS g
      INNER JOIN FILM AS f ON g.film_no = f.film_no)
      INNER JOIN SALON AS sa ON (g.sinema_no = sa.sinema_no AND g.salon_no = sa.salon_no))
      INNER JOIN SINEMA AS s ON sa.sinema_no = s.sinema_no
WHERE g.bilet_fiyati = (SELECT MAX(g2.bilet_fiyati) FROM GOSTERIM AS g2
                        WHERE g2.sinema_no = g.sinema_no AND g2.salon_no = g.salon_no)
ORDER BY s.ad, sa.ad;
