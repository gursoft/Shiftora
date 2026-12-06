# Shiftora iOS

Android sürümüyle aynı tasarım, aynı veri modeli ve aynı alarm kurallarıyla yazılmış native SwiftUI uygulaması.

- Paket (bundle ID): `com.gursoft.shiftora` · widget: `com.gursoft.shiftora.alarmwidget`
- Minimum iOS 26 (AlarmKit gerekir) · iPhone · dikey
- İnternet, hesap, reklam ve sunucu yok. Veriler cihazda (UserDefaults) saklanır.

## Android ile farklar (platform gereği)
| Android | iOS |
|---|---|
| `setAlarmClock` ile sıradaki tek alarm planlanır, çalınca bir sonraki kurulur | iOS uygulamayı alarm anında çalıştırmaz; sıradaki 40 alarm AlarmKit'e önceden verilir |
| Shiftora'nın kendi tam ekran alarm ekranı | Kilit ekranında iOS'un alarm ekranı (Durdur / 5 dk ertele). Uygulama açıksa Shiftora'nın kendi alarm ekranı açılır |
| Bildirim, tam ekran ve kesin alarm izinleri | Tek izin: Alarmlar (AlarmKit) |
| Alarm 10 dk sonra kendiliğinden durur | Süreyi iOS yönetir |
| Saat dilimi değişince plan arka planda yenilenir | Uygulama açılınca yenilenir |

Aynı kalanlar: takvim, vardiya şablonları, renkler, alarm saati / önceki gün seçeneği, FREE ve izin günlerinde alarm kapalı,
düzenlemede çalan/ertelenmiş alarmın durması, çalmış alarmın tekrar çalmaması, TR/EN/otomatik dil, 10 saniyelik test alarmı.

## Yerelde derleme (Mac)
```sh
brew install xcodegen
cd ios && xcodegen generate && open Shiftora.xcodeproj
```
Xcode 26 veya üstü gerekir. Signing & Capabilities bölümünde ekibinizi seçin.

## GitHub ile IPA ve App Store Connect'e yükleme

`.github/workflows/ios.yml`:
- Her push/PR: simülatör için derler ve testleri çalıştırır (Apple hesabı gerekmez).
- `v*` etiketi (örn. `v1.0.0`) veya Actions > iOS > **Run workflow**: imzalı IPA üretir, artifact olarak saklar ve
  App Store Connect'e (TestFlight) yükler. İmzalama otomatiktir: sertifika ve profil API anahtarıyla bulutta oluşturulur.

### Bir kerelik kurulum (Apple hesabınızda kendiniz yapmalısınız)
1. **Team ID**: developer.apple.com > Account > Membership details > Team ID.
2. **Bundle ID**: developer.apple.com > Certificates, IDs & Profiles > Identifiers > + > App IDs > App:
   `com.gursoft.shiftora` (Explicit). Ek yetenek (capability) gerekmez.
3. **Uygulama kaydı**: appstoreconnect.apple.com > Apps > + > New App: iOS, ad `Shiftora` (alınmışsa farklı bir ad),
   dil Türkçe veya İngilizce, Bundle ID `com.gursoft.shiftora`, SKU `shiftora`.
4. **API anahtarı**: App Store Connect > Users and Access > Integrations > App Store Connect API > Team Keys > +.
   Erişim: **Admin** (bulutta imza sertifikası oluşturmak için gerekir). `.p8` dosyasını indirin (bir kez indirilebilir),
   Key ID ve Issuer ID'yi not edin.
5. **GitHub secrets** (repo > Settings > Secrets and variables > Actions > New repository secret):
   | Ad | Değer |
   |---|---|
   | `APPLE_TEAM_ID` | 10 karakterlik Team ID |
   | `ASC_KEY_ID` | API Key ID |
   | `ASC_ISSUER_ID` | Issuer ID |
   | `ASC_KEY_P8_BASE64` | Mac'te: `base64 -i AuthKey_XXXX.p8 \| pbcopy` çıktısı |

### Yükleme
- Actions > iOS > Run workflow (upload işaretli) **veya** `git tag v1.0.0 && git push origin v1.0.0`.
- Derleme numarası her çalıştırmada otomatik artar (`github.run_number`).
- IPA, çalıştırmanın **Artifacts** bölümünde `shiftora-ios-ipa` olarak da indirilebilir.

### Yayınlama (App Store Connect'te)
Yüklenen build 10–30 dk içinde TestFlight'ta görünür. App Store'a göndermek için uygulama sayfasında:
1. Ekran görüntüleri (6.9" iPhone), açıklama, anahtar kelimeler, destek URL'si, gizlilik politikası URL'si.
2. App Privacy: **Data Not Collected**. Age Rating anketi. Fiyat: Ücretsiz.
3. Build bölümünden yüklenen build'i seçin > **Add for Review** > **Submit to App Review**.
