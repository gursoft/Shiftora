# Shiftora 1.0.0 — Vardiya takvimi ve alarm

Android (Java, bu klasör) ve iOS (SwiftUI, `ios/` klasörü) sürümleri aynı tasarım ve aynı alarm kurallarını kullanır.
iOS kurulumu, IPA üretimi ve App Store Connect'e yükleme: `ios/README_IOS.md`.

## GitHub Actions
- `.github/workflows/android.yml`: testler + debug/release APK + AAB (Artifacts: `shiftora-android`).
  Mağaza imzası için secrets: `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`,
  `ANDROID_KEY_PASSWORD`. Yoksa release derlemesi debug anahtarıyla imzalanır.
- `.github/workflows/ios.yml`: simülatör derlemesi + testler; `v*` etiketi veya elle çalıştırmada IPA + TestFlight yüklemesi.

## Hızlı kurulum
`APK/Shiftora-v1.0.0.apk` dosyasını Android telefona kopyalayarak kurun.
Android 8.0 ve üzeri desteklenir. İlk açılışta Ayarlar bölümünden:
1. Alarmlar ve hatırlatıcılar iznini açın.
2. Bildirim iznini açın.
3. Tam ekran alarm iznini açın (Android 14+).
4. Telefonun alarm ses seviyesini kontrol edip **10 saniye sonra test alarmı** düğmesini deneyin.

## Kullanım
- Vardiyalar: Ad, başlama/bitiş saati, renk, Alarm kur, alarm saati ve Önceki gün.
- Takvim: Gün kutusuna dokunun ve vardiya seçin. Aynı menüden günü temizleyin.
- Ay başlığına dokunarak farklı bir aya geçebilirsiniz; oklar önceki/sonraki ayı açar.
- FREE ve Yıllık izin şablonlarında alarm başlangıçta kapalıdır.
- Alarm saati vardiya saatinden bağımsızdır. 08–16 için 06:30 seçebilirsiniz.
- 00–08 vardiyası için 22:30 + Önceki gün örneği desteklenir.
- Şablon değişiklikleri o şablonu kullanan tüm günlere uygulanır.
- Şablonu silmek o şablonun takvim atamalarını da siler; önce onay istenir.
- Vardiya/takvim değişikliği, çalan veya ertelenmiş alarmı durdurup planı yeniden oluşturur.
- Alarm ekranında Durdur ve 5 dakika ertele seçenekleri bulunur.
- Uygulama açık değilken de Android sistem alarm altyapısı kullanılır.
- Takvim başlangıçta boştur; ekrandaki görseldeki örnek tarihler kullanıcı takvimine eklenmez.

## Dil
Telefonun birinci dili Türkçeyse Türkçe; diğer dillerde İngilizce açılır.
Ayarlar > Dil: Otomatik, Türkçe, English. Kullanıcının verdiği vardiya adları çevrilmez.

## Alarm davranışı
Bu sürüm kullanıcının seçtiği ikinci alarm yöntemini kullanır: Android `setAlarmClock`
ile Shiftora'nın kendi alarmı. Telefonun Saat uygulamasının alarm listesine eklenmez.
Sıradaki uygun alarm planlanır; tetiklendiğinde bir sonraki planlanır. Yeniden başlatma,
saat/saat dilimi değişimi ve izin verilmesi sonrasında plan yenilenir.
İlk kilit açılmadan alarm planlayabilmek için vardiya verileri cihaz korumalı yerel
alanda saklanır. İnternet, hesap ve sunucu yoktur. Uygulamayı kaldırmak verileri siler.
Çalmış aynı tarih/vardiya/alarm saati, yalnızca saat dilimi değiştiği için tekrar çalmaz.
Alarm 10 dakika sonra durur. 15 dakikadan fazla gecikmiş tetiklemeler atlanır.
Telefon kapalıyken veya uygulama zorla durdurulmuşken alarm çalışamaz. Zorla durdurma
sonrası uygulamayı açın. Üreticinin pil kısıtlamalarını ve alarm ses seviyesini kontrol edin.
Bildirim izni kapalıyken çalan alarmı durdurmak için Shiftora'yı açabilirsiniz.

## Android Studio
1. ZIP'i `C:\PROJELER\Shiftora` gibi bir klasöre çıkarın.
2. `settings.gradle` bulunan Shiftora klasörünü Android Studio ile açın.
3. Gradle JDK: 17. SDK Platform 35 ve Build Tools 35.0.0 kurulu olsun.
4. Gradle Sync çalıştırın, ardından Run veya Build APK.

Paket: `com.gursoft.shiftora` · minSdk 26 · target/compileSdk 35
Android Gradle Plugin 8.9.1 · Gradle 8.11.1 · Java 17
Ek uygulama kütüphanesi bağımlılığı yoktur. Gradle ilk senkronizasyonda internet ister.
`debug.keystore` yalnızca geliştirme imzasıdır; paketteki APK ve projenin debug derlemesi
aynı anahtarı kullanır. Mağaza yayını için ayrı release anahtarı oluşturun.

## Doğrulama
- 13 saf Java tarih/dil/oluşum-kimliği kontrolü geçti (`tests/run-tests.bat` veya `.sh`).
- Tüm Java kaynakları Android 35 android.jar ile derlendi.
- Kaynaklar aapt2 ile paketlendi, kod D8 ile DEX'e çevrildi.
- APK zipalign ve apksigner ile üretildi; imza doğrulandı.
- Bu ortamda Gradle Maven bağımlılık çözümü tamamlanamadı; APK doğrudan Android SDK
  araçlarıyla üretildi. Android Studio/Gradle uçtan uca derlemesi burada doğrulanmadı.
- Gerçek cihaz/emülatör testi yapılmadı. Kilit ekranı, yeniden başlatma ve üreticiye
  özgü pil yönetimi davranışlarını kendi cihazınızda 10 saniyelik testle doğrulayın.

## Cihaz kontrol listesi
[ ] 10 saniyelik alarm ekran açıkken çalıyor; durdur/ertele çalışıyor.
[ ] Ekran kilitliyken alarm çalıyor ve kontroller açılıyor.
[ ] FREE atayınca önceki vardiya alarmı kaldırılıyor.
[ ] Vardiya saati değişince sıradaki alarm yenileniyor.
[ ] Yeniden başlatmadan sonra alarm planı korunuyor (ilk kilit açılmadan da deneyin).
[ ] Bildirim/tam ekran izni reddi uygulamayı çökertmiyor.
[ ] TR/EN ve otomatik dil seçimi doğru çalışıyor.
