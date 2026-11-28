# EldenMini — Sürüm Tarihçesi (VERSIONS.md)

> **Proje:** EldenMini — *Elden Ring: Rykard, Lord of Blasphemy* (Godot `4.7.2-stable`, Forward Mobile / Vulkan, Windows & Android)
> **Aktif Dal:** `dev` (`https://github.com/Naloger/elden-mini.git`)

---

## v0.2.1 — 2026-11-28 *(Güncel — Mobil 60 FPS GPU/CPU Optimizasyonu)*

### Performans İyileştirmeleri
- **30x Üçgen & 12x Draw Call Azaltımı** (`aeg277_089..097`, `aeg270_516/522/523` + `scripts/mobile_optimizer.gd`)
  - 12 yüksek poligonlu arena prop modeli Blender'da UV/materyal korunarak decimate edildi (`10,468,510` → `~680K` masaüstü, mobilde mesafe kırpma ile `~380K` toplam üçgen).
  - `Arena/RykardProps` içindeki `1,170` ayrı `MeshInstance3D` düğümü başlangıçta otomatik olarak `~45` (mobilde `~30`) **`MultiMeshInstance3D`** çağrısına birleştirildi (`1,230` → `105` draw call).
- **67x Daha Hızlı Gölge Geçişi (`1,230` → `54` Gölge Atıcı)**
  - Statik arena prop'ları, zemin, lav halkası, mağara duvarı ve partiküllerde gölge atma kapatıldı; gerçek zamanlı gölge yalnızca **Player** ve **Rykard** (`161K` üçgen) için çalışır.
  - Mobilde 4-kaskad 4096px gölge yerine tek kaskad (`SHADOW_ORTHOGONAL`, `1024px`, `56m` menzil) gölgeye geçildi.
- **Mobil Vulkan & Shader Optimizasyonu** (`project.godot`, `scenes/main.tscn`, `volcano_sky.gdshader`, `volcano_floor.gdshader`, `rykard_boss.gd`)
  - Mobilde **0.65x 3B çözünürlük ölçekleme** (`SCALING_3D_MODE_BILINEAR`, HUD %100 yerel keskinlikte kalır — fragment yükü **2.4x** azaldı) ve `MSAA` kapatıldı.
  - Gökyüzü küp haritası (`Sky_volcano`) her karede 6 yüz yeniden çizilmek yerine `PROCESS_MODE_INCREMENTAL` + `RADIANCE_SIZE_32` yapıldı; `volcano_sky` ve `volcano_floor` FBM oktavları yarıya indirildi.
  - Mobilde ekstra tam-arena `CavernRimLight` ve Rancor kafatası başına `OmniLight3D` kaldırıldı, `Embers` (`90` → `24`) ve kamera uzak kesimi (`1200m` → `260m`) sıkılaştırıldı.
- **Android APK (`v0.2.1`, `versionCode = 2`):** `deploy/EldenMini.apk` (`155.06 MB`, `apksigner` v2+v3 doğrulanmış, **64/64 QA PASS**).

---

## v0.2.0 — 2026-11-28 *(Rykard Faz 2, Oyun İçi Sinematik & İlk APK)*

### Öne Çıkan Yenilikler
- **Rykard Faz 2 (*RYKARD, LORD OF BLASPHEMY*) & Blasphemous Blade El Hizalaması** (`35dd7dc`)
  - Faz 1 (*God-Devouring Serpent*) sırasında `#00#` Blasphemous Blade mesh'leri (`mesh[4..7]`) tamamen gizlenir; havada süzülen kılıç görseli giderildi.
  - Gerçek Elden Ring `c4710` Faz 2 animasyonları (`a001_000020`, `a001_003000..3003`) 387 kemikli gerçek `c4710` iskeletiyle GLB olarak dışa aktarılıp entegre edildi; Blasphemous Blade sağ el avuç içine sıfır boşlukla oturur.
  - Faz 2'de alevli kızıl-turuncu magma parlaması ve `R_Sword1` üzerine bağlı dinamik `OmniLight3D` kılıç ışığı eklendi.
- **Gerçek Zamanlı Oyun İçi Faz 2 Sinematiği** (`35dd7dc`)
  - Rykard `%55 HP` altına indiğinde 6.6 saniyelik 3 aşamalı kamera sekansı (`Head11` yakın çekim → Blasphemous Blade tutuşma ve magma patlaması → geniş açı kahramanca geri çekiliş).
  - 2.39:1 sinema bantları (letterbox), gerçek Elden Ring diyalog altyazıları (*"Mmm... Very well." / "You... join the Serpent King, as family..." / "Together, we will devour the very gods!"*) ve **`SKIP`** (`Space`/`Enter`/`Esc`/dokunmatik) butonu.
- **Pürüzsüz Boss Animasyon Geçişleri, Start Game Menüsü & Mobil UX** (`2af12c7`)
  - Rykard `BossAnimPlayer` içindeki `.stop()` çağrıları kaldırıldı; `0.38s–0.85s` sürekli crossfade ve `RECOVER` takip süresi eklendi.
  - Canlı 3B volkanik arena üzerinde Elden Ring temalı **`START GAME`** başlangıç ekranı ve savaş içi **`MENU`** butonu eklendi.
  - Dairesel dinamik sanal joystick (sol ekran `%42`), sağ ekran kamera kaydırma, Android safe-area (çentik) desteği, `aspect="expand"`, yatay (landscape) kilit, `2x MSAA` ve mobil titreşim (haptics).
- **Gerçek Elden Ring `NewJump` Zıplama Sistemi** (`f085fb7`, `c7f4fb5`)
  - `c0000.behbnd.dcx` içinden gerçek Elden Ring `NewJump` klipleri (`a000_202000` Standing Jump, `a000_202020` Running Jump, `a000_202100` Jump Land) çıkarılıp `crucible_knight.glb` içine bake edildi.
  - `F`/`E`/`JUMP` ile zıplama ve Rykard'ın zemin şok dalgalarının / lav havuzlarının üstünden hasarsız atlama eklendi.
- **Android APK Yapılandırması & Derleme** (`v0.2.0`, `com.naloger.eldenmini`, `arm64-v8a`)
  - Godot `4.7.2-stable` Android export şablonları, Android SDK / JDK 21 yapılandırması ve `deploy/EldenMini.apk` (`164.88 MB`, `apksigner` v2+v3 imzalı ve doğrulanmış) üretildi.

### Kalite Kapıları (QA)
- **64/64 PASS** (`run_all_qa.ps1`): `26` Rig/Animasyon + `26` E2E Oynanış + `12` Görsel Regresyon Senaryosu (`49` inceleme karesi).

---

## v0.1.8 — 2026-11-28 *(Gerçek Savaş Mekanikleri, Great-Serpent Hunt & Veri Güdümlü Görsel QA)*

- **Rykard Yön & Yükseklik Düzeltmesi** (`de64349`, `4c41edc`)
  - `Boss/ModelPivot` `180° Y` döndürülerek yılan başı, dişleri ve saldırıları doğrudan oyuncuya (`+Z`) bakacak şekilde düzeltildi; `ModelPivot.y = 3.15` ile gömülme giderildi.
- **Yakın Menzil Standart Saldırı (R1) & Gerçek Great-Serpent Hunt Özel Saldırısı** (`4c41edc`)
  - Yakın mesafe fiziksel mızrak saplaması (`ATTACK` / `LMB` / `J`, `<= 8.5m`, `a037_030000`) eklendi.
  - `a788_040000` (SwordArt `1188`) animasyonuyla fırlatılmadan mızrağa bağlı şekilde uzayıp Rykard'a (`~30m`) saplanan ve ardından sönen dev rüzgar mızrağı (`serpent_beam.gd`) geliştirildi.
- **Gerçek Elden Ring HUD, VFX & RUN Butonu** (`e60a855`, `1d2d322`)
  - `SB_FE` / `SB_FE_01` dokularından gerçek Elden Ring HP/Stamina/Boss barları, altın gecikmeli hasar izi, Great Rune amblemi ve `DODGE` yanına basılı-tutmalı `RUN` sprint butonu eklendi.
  - Gerçek Elden Ring Rykard VFX modelleri (`s84005` lav parçaları, `s84711` magma tacı, `s84042` alevli Rancor kafatasları, `s44010` ruh sütunu) entegre edildi.
- **Veri Güdümlü Çok Kareli Görsel QA Altyapısı** (`81f5e8e`)
  - `docs/VisualQA/scenarios.json` ve `VisualTestScenarios.md` ile otomatik `2x2` / `3x2` film şeridi (contact sheet) üreten `capture_visual_qa.gd` oluşturuldu.

---

## v0.1.5 — 2026-11-28 *(1:1 Elden Ring Hareket/TAE Senkronizasyonu & Otomatik QA)*

- **Gerçek TAE3 Zamanlamaları & 1:1 Hareket Hızları** (`7e1ff45`, `ed5fc4b`)
  - `extract_elden_tae.py` ile `c0000` ve `c4710` TAE3 i-frame / hitbox pencereleri çıkarıldı (`Roll` `0.433s` i-frame, `4.34m` mesafe; `Walk 1.9 m/s`, `Run 5.0 m/s`, `Sprint 7.6 m/s`).
  - Volkanik kaldera gökyüzü shader'ı (`volcano_sky.gdshader`) ve `RykardCavernMap` tavan zincir/kafesleri eklendi.
- **Crucible Knight İskelet, Ekipman & Animasyon Düzeltmeleri** (`38daf22`, `9144c53`)
  - `c0000` kemik eksenleri, `R_Weapon` / `L_Weapon` anatomik tutuşları, Crucible Hornshield ve Serpent-Hunter hizalamaları Blender'da temiz unit-quaternion olarak bake edildi.
- **4 Kapılı Otomatik QA Süiti & Dokümantasyon** (`0fd5e92`, `67b231c`, `0676c98`, `7e1ff45`)
  - `verify_rig_and_anims.gd`, `test_gameplay_e2e.gd`, `visual_diff_gate.gd` ve `run_all_qa.ps1` oluşturuldu.
  - `.agents/` dokümantasyonu (`ENVIRONMENT.md`, `PROJECT_SKELETON.md`, `AnimationSheets/`) eklendi.

---

## v0.1.0 — 2026-11-19 – 2026-11-20 *(İlk Oynanabilir Prototip)*

- **Temel Sahne, Arena & Karakter Modelleri** (`71c2330` → `e81252c`)
  - Godot `4.7.2-stable` projesi başlatıldı (`scenes/main.tscn`).
  - Elden Ring'den `c4710` (Rykard), `wp_a_0935` (Serpent-Hunter), Crucible Tree zırh seti (`bd/hd/am/lg_m_211x`), Crucible Hornshield (`wp_a_2013`) ve `m16_00_00_00` Volcano Manor / Rykard Arena'dan 465 sahne öğesi aktarıldı.
  - İlk `c0000` / `c4710` Havok animasyonları, bazalt arena zemini, lav halkası shader'ı ve temel savaş döngüsü (State Machine + dokunmatik kontroller) kuruldu.
