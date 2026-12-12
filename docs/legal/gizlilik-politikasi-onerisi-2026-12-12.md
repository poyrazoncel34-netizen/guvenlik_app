# KoruBeni gizlilik politikası: düzeltilmiş metin önerisi (taslak, yayında değil)

**Durum:** Öneri. Bu dosya hiçbir yayındaki sayfanın yerini otomatik almaz.
`store/privacy_policy.html` ve `.gh-pages-publish/` bu değişiklikle aynı kaldı;
ikisini birbirine bağlayan senkron testleri (`scripts/sync_privacy_policy.sh`)
bozmamak için. Metni onaylarsan yayına alma adımları en alttadır.

**Neden gerekli:**

1. Herkese açık `korubeni-privacy` reposundaki eski politika (7 Şubat 2026)
   Firebase Analytics/Crashlytics, telefon numarasıyla hesap, profil fotoğrafı,
   Face ID/Touch ID ve "13 yaş altı" diyor; RevenueCat'i hiç anmıyor. Bunların
   hiçbiri bugünkü kodla uyuşmuyor. Play Console'a o adres girildiyse Google
   Play'in "yanıltıcı politika" kuralına takılır.
2. Bu repodaki `store/privacy_policy.html` (v3.5.0, 11 Ekim 2026) çok daha doğru
   ama dört eksiği var: yurt dışı aktarımda ülke ve hukuki dayanak yazmıyor,
   güvenlik geçmişi / plan notu / yerel hata kaydı / şifreli yedek / veri dışa
   aktarma hiç geçmiyor, KVKK tablosunda konumun amacı yanlış ("acil durum konum
   durumu"; kodda konum yalnız Harita ekranında), ve yeni yerel huni sayaçları
   (bu PR) anlatılmıyor.

**v3.5.0'a göre değişenler (özet):**

- Yurt dışı aktarım bölümü RevenueCat (ABD) ve OpenStreetMap karo sunucusunu
  (OpenStreetMap Foundation, Birleşik Krallık; içerik dağıtım ağı üzerinden)
  adıyla anıyor ve KVKK Md. 9 dayanağını yazıyor.
- Cihazda tutulan veriler listesine güvenlik geçmişi, plan notu, prova tarihi,
  yerel hata kayıtları, yerel kullanım sayaçları, şifreli kişi yedeği ve veri
  dışa aktarma eklendi.
- KVKK tablosunda konumun amacı "Harita ekranında kendi konumunu gösterme"
  olarak düzeltildi.
- "Toplamadığımız veriler" bölümü, yerel sayaçların cihazdan çıkmadığını
  açıkça söylüyor.
- Panik/SOS'un ücretsiz olup olmaması politikayı değiştirmez; bu yüzden metin
  hangi özelliğin Pro olduğunu saymıyor.

**[ONAY GEREKLİ]** işaretli yerler senin bilgin olmadan doğrulanamaz.

---

## KoruBeni Gizlilik Politikası

Son güncelleme: [YAYIN TARİHİ] (Sürüm 3.6.0)

> ⚠️ KoruBeni resmi bir acil servis değildir; 112, 155, 156 ve diğer resmi acil
> servislerin yerini tutmaz. Gerçek bir acil durumda önce resmi acil servisleri
> arayın.

KoruBeni ("Uygulama", "biz") kişisel güvenlik için geliştirilmiş bir Android
uygulamasıdır. Uygulamanın geliştirici sunucusu, kullanıcı hesabı veya bulut
veritabanı yoktur. Verileriniz cihazınızda tutulur. Cihaz dışına çıkan veriler
yalnızca aşağıda adı geçen iki durumla sınırlıdır: isteğe bağlı Pro abonelik
(Google Play ve RevenueCat) ve çevrimiçi harita karoları (OpenStreetMap).

### 1. Cihazınızda tutulan veriler

Bu veriler bize veya başka birine gönderilmez.

- **Acil kişiler:** Seçtiğiniz veya elle girdiğiniz kişilerin adı ve telefon
  numarası. Uygulama rehberinizin tamamını okumaz. Cihazın güvenli deposunda
  saklanır.
- **PIN:** 4 haneli PIN, cihazın güvenli deposunda saklanır. Biyometrik kilit
  kullanılmaz.
- **Profil adı:** İsteğe bağlı.
- **Sahte çağrı ayarları:** Arayan adı, zamanlama ve isteğe bağlı görsel.
- **Güvenlik geçmişi ve plan notu:** Uygulama içi olaylarınız (örneğin bir
  check-in'in başladığı ve bittiği an) ve yazdığınız plan notları.
- **Prova tarihi:** Test Modu provasını en son ne zaman tamamladığınız.
- **Yerel hata kayıtları:** Uygulamanın kendi hatalarını not ettiği, kişi,
  numara veya konum içermeyen teknik kayıtlar. Hiçbir sunucuya gönderilmez.
- **Yerel kullanım sayaçları:** Uygulamanın ilk açılışı, tanıtımın bitmesi,
  provanın tamamlanması, abonelik ekranının açılması ve satın almanın başlayıp
  bitmesi için yalnızca gün ve sayı tutan sayaçlar. Kimlik, kişi, numara veya
  konum içermez, cihazdan çıkmaz.
- **Etkin güvenlik oturumu:** Bir panik, check-in veya güvenli yürüyüş sürerken
  aranacak numara ve süre bilgisi; oturum bitince veya en geç 24 saat sonra
  silinir.
- **Harita önbelleği:** Gördüğünüz harita karoları, en fazla 128 MiB ve
  sağlayıcının belirttiği süre (belirtmezse 7 gün) boyunca.
- **Yasal onay kayıtları:** Hangi metni ne zaman onayladığınız.

### 2. Cihaz dışına çıkan veriler

- **Google Play Billing ve RevenueCat (yalnız Pro abonelik için):** Satın
  alma, yenileme, iptal ve geri yükleme işlemleri Google Play üzerinden
  yürür. RevenueCat, aboneliğinizin geçerli olup olmadığını doğrulamak için
  anonim bir uygulama kullanıcı kimliğini, satın alma olaylarını, cihaz ve
  uygulama bilgilerini işler. Kart bilgileriniz uygulamaya hiç gelmez.
- **OpenStreetMap (yalnız Harita ekranı açıkken):** Harita karolarını yüklemek
  için karo sunucusuna istek yapılır. Bu istekte IP adresiniz, uygulamanın
  tanıtıcısı (User-Agent) ve istenen karonun koordinatı sunucuya ulaşır.
- **Acil arama:** Bir panik, check-in veya güvenli yürüyüş süresi dolduğunda
  telefonunuzun kendi arama uygulaması, seçtiğiniz kişiyi arar. Bu arama
  operatörünüz üzerinden yapılır; KoruBeni SMS göndermez, konum paylaşmaz.

### 3. Toplamadığımız veriler

Reklam, analitik veya çökme raporlama hizmeti kullanmayız. Kullanım
istatistiklerinizi, çağrı kayıtlarınızı, tarama geçmişinizi ve arka plan
konumunuzu toplamayız. Bölüm 1'deki yerel sayaçlar yalnız sizin cihazınızda
durur.

### 4. Konum

Konumunuz yalnızca Harita ekranını açtığınızda ve o ekran açık kaldığı sürece,
size kendi konumunuzu göstermek için kullanılır. Panik, check-in ve güvenli
yürüyüş konum kullanmaz ve konum paylaşmaz. Arka planda konum takibi yoktur.

### 5. Yedek ve veri dışa aktarma

- **Şifreli kişi yedeği:** Uygulama buluta yedek almaz (Android yedeklemesi
  kapalıdır). Acil kişilerinizi yeni bir telefona taşımak isterseniz,
  belirlediğiniz bir parolayla şifrelenmiş bir dosya oluşturabilirsiniz. Dosya
  sizde kalır; parolayı kaybederseniz biz de açamayız.
- **Veri dışa aktarma:** Ayarlar'dan, cihazdaki verilerinizin bir kopyasını
  okunabilir bir dosya (JSON) olarak alabilirsiniz. Bu dosyayı kiminle
  paylaşacağınıza siz karar verirsiniz.

### 6. Saklama süresi ve silme

Cihazınızdaki veriler siz silene kadar kalır. Ayarlar'daki "verileri sil"
akışı, uygulamanın verilerini siler; uygulamayı kaldırmak da hepsini siler.
Pro aboneliğiniz varsa Google Play üzerinden ayrıca iptal etmeniz gerekir.
RevenueCat'te tutulan anonim abonelik kaydının silinmesi için bize
yazabilirsiniz.

### 7. Yurt dışına aktarım (KVKK Md. 9)

Pro abonelik kullanırsanız RevenueCat, Inc. (Amerika Birleşik Devletleri)
abonelik doğrulama verilerini işler. Harita ekranını açarsanız OpenStreetMap
Foundation'ın (Birleşik Krallık) karo sunucusu ve kullandığı içerik dağıtım
ağı IP adresinizi ve karo isteğini işler.

Bu aktarımlar KVKK Md. 9 kapsamında [ONAY GEREKLİ: (a) RevenueCat ile
imzalanan ve 5 iş günü içinde Kişisel Verileri Koruma Kurumu'na bildirilen
standart sözleşmeye, ya da (b) aktarımın arızi olduğu durumlarda açık
rızanıza] dayanır. Harita ve Pro'yu kullanmamak, bu aktarımları tamamen
önler; uygulamanın diğer özellikleri bunlar olmadan çalışır.

### 8. KVKK Md. 10 aydınlatma tablosu

| Kategori | Veri | Amaç | Hukuki sebep |
|---|---|---|---|
| Kimlik | Profil adı (isteğe bağlı) | Uygulama içi hitap | Açık rıza |
| İletişim | Acil kişi adı ve numarası | Sizin başlattığınız acil arama | Açık rıza |
| Konum | Anlık konum (yalnız Harita ekranı açıkken) | Size kendi konumunuzu göstermek | Açık rıza |
| Müşteri işlem | Anonim abonelik kimliği, satın alma olayları | Pro aboneliği doğrulamak | Sözleşmenin ifası (Md. 5/2-c) |
| İşlem güvenliği | Yerel hata kayıtları, yasal onay kayıtları | Hataları bulmak, onayı ispatlamak | Meşru menfaat / hukuki yükümlülük |

Biyometrik veri işlenmez.

### 9. Haklarınız (KVKK Md. 11)

Verilerinizin işlenip işlenmediğini öğrenme, bilgi isteme, amacını öğrenme,
aktarıldığı kişileri bilme, düzeltme, silme, bunların aktarılan kişilere
bildirilmesini isteme, otomatik analize itiraz ve zararın giderilmesini isteme
haklarınız vardır. Başvuru için **korubeni.destek@gmail.com** adresine
"KVKK Başvurusu" konusuyla yazın. En geç 30 gün içinde yanıt veririz.

Acil kişi listenize eklediğiniz kişiler de bu haklara sahiptir. Onları
bilgilendirmek ve onaylarını almak sizin sorumluluğunuzdadır.

### 10. Yaş sınırı

KoruBeni 18 yaş ve üzeri içindir. 18 yaşından küçüklerden bilerek veri
toplamayız.

### 11. Değişiklikler

Bu politikayı güncellersek sürüm numarasını ve tarihi değiştirir, önemli
değişiklikleri uygulama içinde bildiririz.

### 12. Veri sorumlusu ve iletişim

Poyraz Öncel, bireysel yazılım geliştirici, İzmir, Türkiye.
E-posta: korubeni.destek@gmail.com

---

## Yayına alma adımları (onaylarsan)

1. `[ONAY GEREKLİ]` yerlerini doldur (özellikle Bölüm 7'deki hukuki dayanak).
2. Metni `store/privacy_policy.html` içine taşı ve sürümü 3.6.0 yap
   (`scripts/bump_legal.sh` varsa onunla). Uygulama içi aydınlatma metni ile
   `store/aydinlatma_metni.html` aynı değişiklikleri almalı.
3. `scripts/sync_privacy_policy.sh` ile `.gh-pages-publish/` dosyalarını eşitle,
   testleri çalıştır.
4. `korubeni-privacy` reposundaki eski Firebase'li metni bu metinle değiştir ya
   da o sayfayı yeni adrese yönlendir.
5. Play Console'daki gizlilik politikası URL'sinin bu yeni sayfayı gösterdiğini
   ve Data safety formunun (RevenueCat, harita IP'si) bununla aynı şeyi
   söylediğini kontrol et.
