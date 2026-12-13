# Degisiklik Gunlugu

Bu dosya her yayin icin **Play "Yenilikler" metninin kaynagidir** — iki ayri
yerde iki farkli surum notu tutmak, ikisinin de yanlis olmasinin en hizli yolu.

Bicim: [Keep a Changelog](https://keepachangelog.com/tr/1.1.0/) tarzi.
Surumleme: `pubspec.yaml` 1.0.0+1'de SABITTIR; gercek `versionCode`
`.github/workflows/release.yml` icinde git tag'inden turer.

## Yayinlanmadi

### Eklendi
- Kisi Yedegi (Ayarlar > Yasal Bilgiler > Kisi Yedegi): guvenliginiz icin bulut
  yedegi ve cihazlar arasi aktarim kapali oldugundan, telefon degistirdiginizde
  ya da uygulamayi sildiginizde acil durum kisileriniz geri gelmez. Bu ekran
  bunu acikca soyluyor ve kisilerinizi sizin belirlediginiz ayri bir sifreyle
  (uygulama PIN'inden bagimsiz, en az 8 karakter) sifrelenmis bir dosyaya
  yedeklemenizi, yeni telefonda bu dosyadan geri yuklemenizi sagliyor. Dosyada
  yalnizca kisilerin adi, telefonu ve birincil kisi bilgisi bulunur; PIN ve
  guvenlik ayarlari asla dosyaya yazilmaz. Yanlis sifre, bozuk ya da baska bir
  dosya mevcut kisilerinizi degistirmez. Ayarlar ve gecmis yedeklenmez.

### Duzeltildi
- Guvenli depodan PIN okunurken gelen gecici bir hata (ozellikle guncellemeden
  sonraki ilk acilista yavas calisan cihaz anahtar deposu) artik uygulamayi
  dogrudan "Guvenli baslatma tamamlanamadi" ekranina dusurmuyor: okuma kisa
  araliklarla en fazla 3 kez deneniyor. Okuma her denemede hata verirse ekran
  bunu acikca soyluyor; tek cikisin PIN, acil durum kisileri ve ayarlar dahil tum
  yerel verileri silen sifirlama oldugunu sifirlamadan once anlatiyor (PIN'imi
  unuttum ile ayni kural). Acil durum kisileri okunamadiginda da uygulama artik
  cikissiz bir hata ekraninda kalmiyor; ayni kurtarma ekrani aciliyor.

### Degisti
- Tanitim ekranlari: ikinci sayfa artik "Sevdigin biri icin" diyor ve
  panik aramasinin normal telefon hattindan gittigini, internet gerektirmedigini
  anlatiyor. Ilk sayfaya "Hesap yok, e-posta yok. Hemen basla." satiri eklendi.
- Yasal metinlerdeki konum aciklamalari uygulamanin gercek davranisiyla
  eslestirildi. Uygulamada "konum oturumu" diye bir ozellik yok: konum yalnizca
  Harita ekrani acikken, kendi konumunuzu haritada gostermek icin okunuyor.
  Panik, Kontrol Noktasi ve Guvenli Yuruyus konum kullanmiyor ve konum
  paylasmiyor. Rıza ekranindaki konum maddesi, Kullanim Sartlari ve KVKK
  aydinlatma metni buna gore duzeltildi (Kullanim Sartlari 4.1.0, KVKK 3.5.0).
  **Surum degistigi icin uygulama acilista yeniden onay isteyecek; istege bagli
  onaylari (konum, acil kisi, profil, sahte cagri) yeniden isaretlemeniz
  gerekiyor.**

### Eklendi
- Harita karolari yuklenemediginde (sunucu reddi 403/429, zaman asimi, baglanti
  hatasi) harita artik sessizce bos kalmiyor: "Harita su an yuklenemiyor" uyarisi
  gosteriliyor. Sunucu reddettiginde uygulama karo istemeyi bir sure (Retry-After'a
  gore, en fazla 1 saat) durduruyor; bu surede onbellekteki karolar gosterilmeye
  devam ediyor. OpenStreetMap atfi yukleme ve uyari katmanlarinin ustunde kaliyor.
- Kurulumda yeni bir **Arka Plan Koruması** adimi. Android 14 ve uzerinde "alarm ve
  hatirlatici" erisimi yeni kurulumlarda kapali geliyor ve bu erisim olmadan Kontrol
  Noktasi, Guvenli Yuruyus ve korumali panik baslatilamiyor. Adim bunu kurulumda
  anlatiyor ve dokununca ilgili Android ayarini aciyor. Simdilik atlayabilirsin;
  atladiginda kurulum eksik gorunmeye devam eder.
- Pro etkinlestiginde (satin alma ya da geri yukleme) ve zaten Pro olan bir
  kurulumun ilk acilisinda, korumali panigin ihtiyac duydugu eksik izinler
  sirayla isteniyor: alarm ve hatirlatici erisimi, arama izni, bildirimler ve
  "Acil Bildirimler" kanali. Her adim atlanabilir; Ayarlardan donunce kurulum
  kalan izinlerle devam ediyor.

### Duzeltildi
- Cift SIM'li ve "her seferinde sor" ayarli telefonlarda acil arama artik SIM
  secme penceresinde beklemiyor: arama varsayilan hatta, varsayilan yoksa aktif
  bir SIM'e yonlendiriliyor. Bunun icin telefon izni penceresi, hangi hattan
  aranacagini okuma iznini de (READ_PHONE_STATE) istiyor; telefon numaraniz veya
  cihaz kimliginiz okunmuyor. Izin verilmezse arama eskisi gibi baslatiliyor.
- Panik reddedildiginde acilan pencerede cogu durumda yalnizca "Kapat" dugmesi
  vardi. Ornegin Android 14 ve uzerinde yeni kurulumda kapali gelen alarm
  erisimi yuzunden yeni bir Pro kullanicinin ilk gercek panigi reddediliyor ve
  pencere ne yapilacagini gostermiyordu. Artik pencere her ret nedeni icin
  duzeltmeyi tek dokunusla aciyor (alarm erisimi, arama izni, bildirim
  ayarlari, "Acil Bildirimler" kanali, acil kisi, PIN, abonelik). Cihaz ya da
  surum kaynakli retlerde acil kisiyi hemen arama secenegi de sunuluyor.
  Ayarlardan donunce pencere eksik kalan bir sonraki izni gosteriyor. Ret
  kurali degismedi: koruma kurulamiyorsa panik yine baslatilmiyor.
- Ana ekrandaki "Arka Plan Hazirligi" yalnizca "Acil Bildirimler" kanali
  kisildiginda artik uygulamanin genel bildirim sayfasini degil, dogrudan o
  kanalin ayarini aciyor.
- Rehberden secilen kisinin numarasi bolunmez bosluk, yon isareti, "/", sekme
  veya tam genislikli rakam iceriyorsa uygulama "Secilen kiside telefon
  numarasi yok" diyordu; kurulumda acil kisi eklemek bu yuzden takilabiliyordu.
  Artik numara bu bicimsel karakterlerden temizlenip kaydediliyor. Rehberin
  standart (+90...) bicimi yalnizca rehberde gorunen numarayla ayni numaraysa
  kullaniliyor; baska bir uygulamanin gizlice yazdigi farkli bir numara
  aranmiyor. Numarasi olmayan kisi icin "numara yok", numarasi olup aranamayan
  kisi icin ayri bir uyari gosteriliyor. Elle giriste ",123" gibi bekleme/dahili
  ekleri, "*", "#" ve harfler artik sessizce silinip numaraya karistirilmiyor;
  numara reddediliyor.
- Ses tusu tetikleyicisi acikken uygulama her ses tusu basisini yutuyordu; uygulama
  acikken ses seviyesi tuslarla hic degistirilemiyordu. Artik yalnizca tetiklemeyi
  tamamlayan basis (2 saniye icindeki 3. basis) yutuluyor, diger basislarda ses
  normal sekilde degisiyor. Tusu basili tutmak da artik uc basis sayilmiyor ve acil
  durumu baslatmiyor; tetikleme icin 2 saniye icinde uc ayri basis gerekiyor.
- Hazirlik karti, cihaz durumu hic okunamadiginda artik "Kuruluma N adim kaldi" demiyor;
  durumun okunamadigini soyluyor. Eskisi, olmayan adimlar icin Ayarlar'da aratiyordu.
- Suresi gecmis bir guvenlik oturumu, hangi yolun once ulastigina gore farkli
  davraniyordu: uygulamayi acmak 5 dakikadan fazla gecikmis bir oturumu elle
  aramaya birakirken, alarmin kendisi saatler sonra bile otomatik arama
  yapabiliyordu. Artik butun yollar ayni kurali uyguluyor: 5 dakikaya kadar
  gecikmede otomatik arama yapilir, sonrasinda arama size birakilir.
- Telefonun saati aktif bir Kontrol Noktasi veya Guvenli Yuruyus sirasinda
  degisirse sure yanlis degerlendirilebiliyordu: saat ileri alininca hala suresi
  olan bir oturum "cok gecikti" sayilip sonlandiriliyor, geri alininca suresi
  gercekten dolmus bir oturum hic tetiklenmiyordu. Sure artik telefonun saatine
  degil, uykuyu da sayan kesintisiz sayaca gore olculuyor.
- Uygulama zorla kapatildiktan sonra yeniden acilirken telefonun saati de
  degismisse, hala suren bir oturum aninda "suresi doldu" sayilip acil kisi
  saatler once aranabiliyordu.
- Telefonun saati panik geri sayimi sirasinda ileri alinirsa geri sayim aninda
  bitiyor, PIN ile iptal ekrani kayboluyor ve arama ekrani aciliyordu; otomatik
  arama ise yine asil surede gidiyordu. Geri sayim artik saat degisikliklerinden
  etkilenmiyor.
- Check-In veya Guvenli Yuruyus surerken telefonun saati degisirse ekran yanlis
  kalan sure gosteriyordu (saat geri alininca saatlerce, ileri alininca "Sure
  doldu"). Ekran artik asil kalan sureyi gosteriyor.
- PIN kilidi telefonun saati ileri alinarak kaldirilabiliyor, geri alininca
  saatlerce surebiliyordu. Kilit artik saat degisikliklerinden etkilenmiyor.
- Uygulama arka plandayken telefonun saati geri alinirsa, 2 dakikadan uzun arka
  plandan donuste istenen PIN kilidi atlanabiliyordu.
- Test Modu provasi, PIN kilidi suresince dogru PIN'i kabul edebiliyordu. Prova
  artik kilit surerken PIN denemesi kabul etmiyor.
- Panik geri sayimi sirasinda uygulama sistem tarafindan kapatilirsa, yeniden
  acildiginda geri sayim ve PIN ile iptal ekrani geri gelmiyor, arama sure
  dolunca yapiliyordu. Geri sayim artik kalan sureyle yeniden gosteriliyor.
- Ayni durumda uygulama widget, hizli ayar kutucugu veya ses tuslariyla yeniden
  acilirsa "Hicbir islem tamamlanmadi" hatasi cikiyor ve PIN ile iptal mumkun
  olmuyordu; arama ise sure dolunca yine yapiliyordu. Artik suren geri sayim
  gosteriliyor ve iptal edilebiliyor.
- Geri sayim baslar baslamaz girilen dogru PIN bazen "iptal dogrulanamadi"
  sayiliyor, sure sonunda yanlislikla "arama basarisiz" uyarisi cikabiliyordu.
- Arama veya bildirim izni olmadiginda baslatilan panik Guvenlik Zaman
  Cizelgesi'ne yazilmiyordu.
- Abonelik dogrulamasi gecici olarak yapilamadiginda Pro uyelerin panik dugmesi,
  ilk basisa kadar "Kilitli" gorunuyordu.
- Bir baglanti ekrani acikken gelen ikinci baglanti hemen acilmiyor, cok sonra
  beklenmedik bir anda aciliyordu.
- 2 dakikadan uzun arka plandan sonra odeme ekrani PIN kilidinin ustunde
  acilabiliyordu.
- Panik geri sayimi veya Test Modu provasi surerken bir baglantiyla baska
  bir ekran acilirsa, geri sayim bitince yanlislikla O ekran kapaniyordu;
  prova "0 saniye"de kalip geri tusu ve PIN ile kapatilamiyordu, gercek panikte
  ise ust uste acik kilit ekrani arama sonucu ekraniyla degistirilebiliyordu.
  Geri sayim artik yalnizca kendisini kapatiyor; geri sayim surerken gelen
  baglantilar ve odeme ekrani geri sayim bitene kadar bekliyor.
- Widget, Hizli Ayarlar veya ses tuslariyla baslatilan panikten sonra arama
  sonucu ekranindaki "bitir" dugmesi, 2 dakikadan uzun arka plandan donuste
  acilan PIN kilidini de kapatiyordu. Kilit artik yalnizca dogru PIN ile veya
  "PIN'i unuttum" ile verilerin silinmesiyle kalkiyor; kilit, calisan bir
  panik geri sayiminin ustune acilmiyor, geri sayim bitince geliyor.
- Panik geri sayiminin son aninda girilen dogru PIN, dogrulama arama baslatildiktan
  sonra bittiyse yanlis PIN sayiliyordu.
- Telefon yeniden baslarken saat agdan guncellenirse, suren bir Check-In veya
  Guvenli Yuruyus oturumunun son tarihi telefonun onceki acik kalma suresi
  kadar (gunlerce) ileri kayabiliyordu. Yeniden baslatma sonrasi son tarih
  artik saatin guncellenme sirasindan bagimsiz olarak dogru hesaplaniyor.
- Siren calarken uygulama sistem tarafindan kapatilirsa alarm ses seviyesi
  en yuksekte kaliyordu. Uygulama bir sonraki acilisinda, siz arada degistirmediyseniz,
  eski seviyeyi geri yukluyor.
- Ayni anda kaydedilen iki guvenlik olayindan biri Guvenlik Zaman
  Cizelgesi'nden dusebiliyordu.
- Guvenlik kayitlari okunamazsa Zaman Cizelgesi surekli yukleniyor gorunuyor,
  notlariniz da gosterilmiyordu. Artik notlar gosteriliyor ve listenin eksik
  olabilecegi belirtiliyor.
- Acil kisi kayitliyken hazirlik karti hala "Once acil kisini ekleyelim"
  diyordu.
- Check-In suresine veya Guvenli Yuruyus "Basla"ya iki kez hizlica dokunulunca
  oturum basladigi halde "Guvenlik oturumu kurulmadi" uyarisi cikiyordu.
- Bir ozellik icin gereken onay verilmemisken uygulama yalnizca "ilgili onay
  gereklidir" diyordu. Artik onayin nereden verilecegini (Ayarlar > Yasal
  Bilgiler & KVKK > Riza Yonetimi) soyluyor.
- Telefonun guvenli anahtar deposunda bir okuma hatasi olursa uygulama
  PIN'i (ayni sekilde acil kisileri veya PIN deneme sayacini) sessizce
  siliyor ve PIN sormadan yeni PIN kurulumunu aciyordu. Artik uygulama kilitli
  kaliyor; "Yeniden Dene" veya bilincli "Yerel Verileri Sifirla" secenegi
  sunuluyor, veri kendiliginden silinmiyor.
- Profil veya "Verilerimi Sil" ekranindan cihaz verileri silindikten sonra
  Android uygulamayi arka planda kapatip yeniden actiginda "Bir sorun olustu"
  hata ekrani geliyordu. Silme sonrasi uygulama artik her durumda ilk kurulum
  ekranina donuyor.
- Uygulama kilit ekrani (2 dakikadan uzun arka plan sonrasi PIN) acikken
  gelen bir baglanti veya bildirim dokunusu, Guvenlik Zaman Cizelgesi gibi
  ekranlari PIN sorulmadan kilidin ustunde aciyordu. Artik hedef ekran ancak
  PIN girildikten sonra aciliyor.
- Test Modu provasinda PIN iptal tuslari hic gorunmuyor, ekranda surekli
  "Guvenlik PIN'i dogrulaniyor…" yaziyordu. Prova artik PIN ile iptal
  edilebiliyor; gercek arama yapilmiyor.
- Panik geri sayimi cok nadiren, son milisaniyede arama ekranini (dialer) da
  acip ayni anda otomatik arama istegi gonderebiliyordu. Geri sayim artik
  tam suresinde bitiyor; arama zamani degismedi.
- Harita sekmesi hic acilmasa bile uygulama her acilista OpenStreetMap'ten
  harita karolari indiriyordu. Karolar artik yalnizca Harita sekmesi
  acildiginda isteniyor.
- Siren cok hizli durdurulursa telefonun alarm ses seviyesi en yuksekte
  kalabiliyordu. Alarm ses seviyesi artik her durumda eski haline donuyor.
- Panik, Check-In veya Guvenli Yuruyus suresi dolmak uzereyken telefon saati
  geri alinirsa, nadir bir zamanlamada arama istegi gonderilmeden oturum
  takili kalabiliyordu. Sure dolduysa istek artik gonderiliyor; 5 dakikadan
  fazla gecikmis bir oturum aranmiyor, bildirimle oneriliyor.
- Prova (Test Modu) iptali artik Guvenlik Zaman Cizelgesi'ne "acil durum
  iptal edildi" olarak yazilmiyor.
- Check-In ekrani acikken bekleme suresine girildiginde "Uyari bildirimi
  gosterilemedi" mesaji, bildirim aslinda gosterildigi halde cikiyordu;
  Guvenli Yuruyus'teki 2 dakika uyarisi icin de ayni yanlis mesaj
  gorunebiliyordu. Uygulama sure dolmadan bir saniye kadar erken davranip
  telefonun reddettigi bir istek gonderiyordu. Artik istek tam zamaninda
  gidiyor; arama zamani degismedi.
- Panik butonuyla acilan geri sayim ekrandayken ses tusu, Hizli Ayarlar
  kutucugu veya ana ekran widget'i ikinci bir geri sayim acip gercek geri
  sayimin PIN iptal tuslarini "Guvenlik oturumu hazir degil" uyarisiyla
  ortebiliyordu. Artik ayni anda yalniz bir geri sayim acilabiliyor.
- Uygulama kapaliyken yapilan bir acil arama, uygulama sonra acildiginda
  Guvenlik Zaman Cizelgesi'ne "countdown_emergency_title" gibi cevrilmemis
  teknik metinle kaydediliyordu. Kayit artik Turkce/Ingilizce metinle
  yaziliyor.
- Acil durum cekirdegiyle baglanti uygulama icinde kurulamadiginda panik geri
  sayimi korumali bir geri sayimdan farksiz basliyor, PIN ile iptal de
  onaylanamiyordu. Artik geri sayim baslamiyor; "Guvenlik oturumu kurulmadi"
  uyarisi acil kisiyi hemen aramak icin "Simdi Ara" dugmesiyle gosteriliyor.
- Hizli Ayarlar kutucugu, ana ekran widget'i veya ses tusuyla PIN sorulmadan
  acilan geri sayim ve arama ekrani acil kisinin tam adini gosteriyordu. Bu
  yuzeylerde ad artik yalnizca bas harfiyle (ornegin "A***") gorunuyor.
- Ayarlar ve profil ekranlarindaki, hicbir zaman doldurulamayan bos e-posta
  satiri kaldirildi. "Verilerimi disa aktar" dosyasi artik bos bir e-posta
  alani icermiyor; eski surumlerde girilmis bir e-posta, profil ekrani hic
  acilmasa bile uygulama acilisinda cihazdan siliniyor.
- Cihaz guvenligi (root) kontrolu, yapamadigi bir denetimi "cihaz guvenli"
  sayiyordu. Kontrol artik uygulamanin kendi kodunda calisiyor; okunamayan
  veya zaman asimina ugrayan her denetim "bilinmiyor" olarak yerel kayda
  geciyor ve hicbir zaman "guvenli" sonucuna donusmuyor.
- Panik butonuna basip geri sayim yuklenirken telefon hemen kilitlenirse
  acil durum oturumu ekran tekrar acilana kadar kurulmayabiliyordu. Kurulum
  artik ekran kapali olsa da en gec 300 ms icinde basliyor.
- Geri sayimda dogru PIN girilip iptal onaylandiktan sonra PIN kilit sayaci
  sifirlanamazsa ekran kapanmiyor ve kullanici uygulamayi kapatmak zorunda
  kaliyordu. Iptal artik her durumda ekrandan cikiyor.
- Platformun "animasyonlari kaldir" tercihi yedi ekranda yok sayiliyordu.
  Sonsuz nabizlar `AnimationController(...)..repeat()` insa kaskadiyla, yani
  MediaQuery okunabilir hale gelmeden basliyordu. Bastirilan nabizlar artik
  gorunur bir ara degerde park ediliyor.
- Guvenlik Gecmisi'nde bir kaydi kalici olarak silmek onay istemiyordu; tek bir
  yanlis dokunus geri alinamaz bir silme yapiyordu. Artik silinecek kaydi adiyla
  soyleyen bir onay var.
- Erisim ayarlari altindaki tasma kusuru kapatildi.
- Dokunma hedefleri 48 dp'ye cikarildi; erisilemez cevrimdisi banneri onarildi.
- Cevrimdisi banneri sayfa basligini ortuyordu; artik kapladigi yeri ayiriyor.
- Buyuk yazi tipi olceginde (1.5x ve uzeri) cevrimdisi banneri kendi
  etiketini alttan kirpiyordu; banner artik metin olcegiyle birlikte buyuyor.
- Arka plan kilidi hic tetiklenmiyordu (`AppLifecycleState.inactive` donus
  yolunda da tetikleniyor ve sayaci sifirliyordu).
- Gunler once yarida kalmis bir acil oturum kaydi, uygulama yeniden acildiginda
  yas sinirina bakilmadan aranabiliyordu. Vadesi 5 dakikayi asmis boyle bir
  kayit artik sessizce aranmiyor; kullaniciya bildirimle teklif ediliyor.
- "Verilerimi sil" ayni oturum icinde calistirildiginda silinen acil kisiler
  Kisiler ekraninda gorunmeye devam edebiliyor ve sonraki bir duzenleme eski
  listeyi geri yazabiliyordu. Silme artik ekranlardaki listeleri de bosaltiyor.
- Gecikmeli sahte cagri "zamanlandi" denmesine ragmen hic gelmiyordu: zamanlanmis
  bildirimi teslim edecek alici uygulama manifestinde yoktu. Alici eklendi;
  yeniden baslatmadan sonra da yeniden zamanlaniyor.
- Ses tusu tetikleyici Ayarlar'dan acildiginda bir sonraki uygulama donusune
  kadar hicbir sey yapmiyordu; native taraf tuslari yutuyor, uygulama tarafinda
  karsiligi calismiyordu. Tetikleyici artik acildigi anda calisiyor.
- Arka plan kilidi, guvenli depo okunamadiginda hic gosterilmiyordu (hata
  yutuluyor ve "PIN yok" sayiliyordu). Okuma hatasi artik kilit ekranina
  dusuyor.
- Panik geri sayimi calisirken, PIN bilinmeden ulasilabilen "PIN'imi unuttum"
  sifirlamasi bu oturumu iptal edebiliyordu: aktif oturum kontrolu yalnizca
  check-in ve guvenli yuruyusu goruyor, paniki gormuyordu. Kontrol artik panik
  oturumunu da kapsiyor; okunamadiginda sifirlama reddediliyor.
- PIN deneme sayaclari okunamadiginda kilit tamamen devre disi kaliyordu
  (sayac "0 hata" sayiliyor, hicbir kayit dusulmuyordu). Okunamayan sayac artik
  kilitli kabul ediliyor ve yerel kayda geciyor; "PIN'imi unuttum" erisilebilir
  kaliyor.
- Android 14 ve uzerinde temiz kurulumda "alarm ve hatirlatici" izni kapali
  geliyor. Bu izin olmadan baslayan panik geri sayimi korumali geri sayimla
  ayni gorunuyor, uygulama kapanirsa ise kimse aranmiyordu. Panik artik bu izin
  olmadan baslamiyor: "Arka plan korumasini ac" uygulamanin kendi izin
  anahtarini aciyor (genel liste yerine), "Simdi Ara" acil kisiyi hemen aramayi
  sunuyor. Ana sayfadaki "Arka Plan Hazirligi" de pil sihirbazi yerine eksik
  izni aciyor.
- Arama izni verilmemisken baslayan, arka plan korumasi olmayan panik geri
  sayimi artik "Sinirli koruma — uygulama kapanirsa arama yapilmaz" basligiyla
  gorunuyor. Arama ve alarm izni birlikte eksikse alarm izni isteniyor.
- Check-In veya Guvenli Yuruyus surerken alarm izni kapatilirsa uyari ve arama
  birkac dakika gecikebiliyor, ekran ise tam korumali gorunuyordu. Artik
  "Arka plan korumasi kapali veya dogrulanamiyor" uyarisi cikiyor; dokununca
  izin sayfasi aciliyor, izin geri verilince tam zamanli alarmlar yeniden
  kuruluyor.
- Android arama istegini kabul ettikten 5 saniye sonra ekran, arama ayni
  telefonda calarken "Yardim cagrisi henuz gitmedi / Arama baglanmadi ...
  manuel arayin" diyordu. Artik "Arama istegi gonderildi" deniyor ve
  KoruBeni'nin aramanin baglanip baglanmadigini dogrulayamadigi aciklaniyor;
  ikinci bir aramaya itilmiyor. "Telefon uygulamasini ac" baglantisi numarayi
  doldurulmus arayiciyi aciyor. Gercek basarisizlikta manuel arama teklifi
  kaliyor.
- PIN kilidi telefon yeniden baslatilip saat ileri alinarak kaldirilabiliyordu.
  Etkin bir kilit artik yeniden baslatmadan sonra tam suresiyle yeniden
  basliyor; saat, saat dilimi ve otomatik saat degisiklikleri onu kaldirmiyor.
- Check-In veya Guvenli Yuruyus'un son uyari bildirimi gosterilemediginde
  (or. bildirimler kapaliysa) bu, nedeniyle Guvenlik Zaman Cizelgesi'ne
  yaziliyor. Guvenli Yuruyus tanitimi ek sureyi ve uyarinin en iyi caba
  oldugunu acikliyor.
- Uygulama ici metinler var olmayan bir "konum oturumu" ozelliginden soz
  ediyordu; kaldirildi. Gizlilik detayi harita karolarinin cihazda
  onbellege alindigini ve verileri silince silindigini soyluyor.
- Android 10-14'te Check-In veya Guvenli Yuruyus surerken uygulama zorla
  durdurulursa (Ayarlar'dan "Durmaya zorla" ya da bazi uretici pil
  temizleyicileri) sure doldugunda tetiklenecek alarmlar siliniyor,
  uygulama yeniden acildiginda geri kurulmuyordu; ekran oturumu suruyor
  gosteriyordu. Uygulama acildiginda bu alarmlar artik ayni son tarihle
  yeniden kuruluyor.

### Degistirildi
- Paywall ve magaza metnindeki "Gelismis guvenlik otomasyonlari" faydasi
  kaldirildi: karsiligi olan bir islev yoktu. Gercek otomasyonlar (panik/SOS,
  guvenli yuruyus, check-in, ses tusu tetikleyici) kendi maddeleriyle listeleniyor.

### Eklendi
- Guvenli depodan PIN okunamadiginda uygulama artik cikissiz bir hata
  ekraninda kalmiyor; yeniden deneme ve yazarak onaylanan yerel sifirlama
  sunan bir kurtarma ekrani geliyor.
- `docs/audit/evidence/` altinda makine-okunur kanit artefaktlari ve her biri
  icin negatif kontrollu dogrulayicilar.
- `docs/release/incident_runbook.md`, `SECURITY.md`, bu dosya.
- Boyut x metin-olcegi matrisi (`test/screens/layout_size_matrix_test.dart`).

## 1.0.0 — ilk yayin adayi

Ilk Play Store yayin adayi. Panik butonu, geri sayim, acil kisiler, guvenli
yuruyus, prova, yerel PIN kilidi, KVKK riza akisi, cevrimdisi harita katmani.
