# Sinema Rezervasyon Sistemi

Veri Tabanı Yönetim Sistemleri dersi projesi.

> **Not:** Projenin ilk (MySQL) sürümü `v1/` klasöründe, güncel MS Access (`.accdb`) sürümü ve proje raporu ana dizindedir.

## Senaryo

Sinemaların benzersiz bir numarası, adı, adresi ve birden fazla telefon numarası vardır. Her sinemada birden fazla salon bulunur ve her salonun benzersiz bir numarası, adı ve oturma kapasitesi vardır. Filmlerin benzersiz bir numarası, adı, türü, süresi ve gösterime giriş tarihi bulunur. Filmler sinema salonlarında gösterilir ve her gösterim için tarih, başlangıç saati ve bilet fiyatı kaydedilir. Müşterilerin benzersiz bir kimlik numarası, adı, soyadı, e-posta adresi ve birden fazla telefon numarası vardır. Müşteriler gösterimler için rezervasyon yapar. Her rezervasyonun benzersiz bir numarası, rezervasyon tarihi, koltuk numarası ve ödeme durumu bulunur.

## İlişkisel Şema (3NF)

- **SINEMA** (<u>sinema_no</u>, ad, adres)
- **SINEMA_TELEFON** (<u>sinema_no</u>, <u>telefon</u>)
- **SALON** (<u>sinema_no</u>, <u>salon_no</u>, ad, kapasite)
- **FILM** (<u>film_no</u>, ad, tur, sure_dk, vizyon_tarihi)
- **GOSTERIM** (<u>gosterim_no</u>, film_no, sinema_no, salon_no, tarih, baslangic_saati, bilet_fiyati)
- **MUSTERI** (<u>musteri_no</u>, ad, soyad, eposta)
- **MUSTERI_TELEFON** (<u>musteri_no</u>, <u>telefon</u>)
- **REZERVASYON** (<u>rezervasyon_no</u>, musteri_no, gosterim_no, rezervasyon_tarihi, koltuk_no, odeme_durumu)

## Klasör Yapısı

```
Proje_Sunumu_Sinema_Rezervasyon.pptx   proje sunumu
Proje_Raporu_Sinema_Rezervasyon.docx   proje raporu (Sorular 1-6)
veritabani/
    SinemaRezervasyon.accdb            MS Access veritabanı dosyası
    01_create_tables.sql               CREATE TABLE komutları
    02_insert_data.sql                 INSERT INTO komutları
    03_select.sql                      SELECT sorguları
    04_update.sql                      UPDATE sorguları
    05_delete.sql                      DELETE sorguları
    06_ileri_sorgular.sql              ileri seviye SELECT sorguları (alt sorgu, EXISTS, HAVING...)
dokumanlar/
    er_diyagrami.drawio
    er_diyagrami.svg / .png
    iliskisel_sema.svg / .png
    iliskisel_sema.md
web/SinemaApp/                         C# ASP.NET Core (.NET 5.0) web arayüzü
v1/                                    projenin ilk (MySQL) sürümü
```

## Kurulum

### Gereksinimler

| Gereksinim | Açıklama |
|---|---|
| Windows | `System.Data.OleDb` ve Access sürücüsü yalnızca Windows'ta çalışır. |
| .NET SDK | Proje `net5.0` hedefler. .NET 5 SDK yoksa daha yeni bir SDK (6, 8, 9, 10) ile de derlenir; çalıştırmak için aşağıdaki *roll forward* ayarı gerekir. |
| Microsoft Access Database Engine | `Microsoft.ACE.OLEDB.12.0` sağlayıcısı. Office/Access kuruluysa genellikle vardır; yoksa [Microsoft Access Database Engine 2016 Redistributable](https://www.microsoft.com/en-us/download/details.aspx?id=54920) kurulmalıdır. |

**Bit uyumu önemli:** Access sürücüsünün bit sayısı (32/64) ile `dotnet`'in bit sayısı aynı olmalıdır. Varsayılan `dotnet` 64-bit olduğu için 64-bit sürücü (`accessdatabaseengine_X64.exe`) gerekir.

Sürücünün kurulu olup olmadığını PowerShell ile kontrol etmek için:

```powershell
(New-Object System.Data.OleDb.OleDbEnumerator).GetElements() | Select-Object SOURCES_NAME
```

Listede `Microsoft.ACE.OLEDB.12.0` görünmelidir.

### Web Arayüzünü Çalıştırma

Visual Studio ile `web/SinemaApp/SinemaApp.sln` dosyasını açıp çalıştırabilir veya komut satırından:

```
cd web/SinemaApp
dotnet run
```

komutuyla başlatabilirsiniz. Uygulama `veritabani/SinemaRezervasyon.accdb` dosyasına `System.Data.OleDb` (`Microsoft.ACE.OLEDB.12.0`) ile bağlanır.

Bilgisayarda .NET 5 runtime'ı yoksa (yalnızca daha yeni bir .NET kuruluysa) uygulamayı yeni runtime üzerinde çalıştırmak için:

```powershell
cd web/SinemaApp
$env:DOTNET_ROLL_FORWARD = "Major"
dotnet run
```

### Farklı bir veritabanı dosyası kullanmak

Veritabanı yolu `appsettings.json` içindeki `AccessDosyasi` ayarından okunur (`web/SinemaApp` klasörüne göre). Asıl dosyayı bozmadan denemek için veritabanının bir kopyasını oluşturup ortam değişkeniyle gösterebilirsiniz:

```powershell
Copy-Item ..\..\veritabani\SinemaRezervasyon.accdb $env:TEMP\deneme.accdb
$env:AccessDosyasi = "$env:TEMP\deneme.accdb"
dotnet run
```

### SQL dosyalarını çalıştırma

`veritabani/*.sql` dosyaları Access SQL sözdizimiyle yazılmıştır (`#tarih#`, `IIf`, `DateAdd('n', ...)`). Access bir seferde tek sorgu çalıştırır: `SinemaRezervasyon.accdb` dosyasını açın, **Oluştur > Sorgu Tasarımı > SQL Görünümü** ile her sorguyu ayrı ayrı yapıştırıp çalıştırın.

## Sorun Giderme

| Hata | Sebep / Çözüm |
|---|---|
| `The 'Microsoft.ACE.OLEDB.12.0' provider is not registered on the local machine` | Access sürücüsü kurulu değil veya bit sayısı uyuşmuyor. 64-bit `dotnet` için 64-bit Access Database Engine kurun. Office 32-bit kuruluysa 64-bit sürücü kurulumu hata verir; bu durumda kurulumu komut satırından `/quiet` parametresiyle çalıştırmak veya 32-bit `dotnet` (x86) kullanmak gerekir. |
| `You must install or update .NET to run this application` / `Framework 'Microsoft.NETCore.App', version '5.0.0' was not found` | .NET 5 runtime'ı yok. Yukarıdaki `DOTNET_ROLL_FORWARD=Major` ayarını kullanın veya .NET 5 runtime'ını kurun. |
| `warning NETSDK1138: The target framework 'net5.0' is out of support` | Yalnızca uyarıdır, derleme başarılı olur. |
| `Could not find file '...SinemaRezervasyon.accdb'` | Uygulama `web/SinemaApp` dışından başlatılmış olabilir. `cd web/SinemaApp` ile klasöre girip çalıştırın veya `AccessDosyasi` ayarına tam yol verin. |
| `The database has been placed in a state by user ... that prevents it from being opened or locked` / dosya kilitli | Veritabanı Access'te tasarım görünümünde açık. Access'i kapatın (`.laccdb` kilit dosyası silinir) ve tekrar deneyin. |
| `Operation must use an updateable query` | Uygulamanın `veritabani` klasörüne yazma izni yok (ör. salt okunur klasör, OneDrive senkronizasyonu). Projeyi yazılabilir bir klasöre taşıyın. |
