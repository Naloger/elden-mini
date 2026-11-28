# EldenMini Visual Inspection Test Scenarios (`docs/VisualQA/`)

> **AMAÇ:** Yapay zeka ajanlarının (ve geliştiricilerin) tek bir sabit kareye bakıp yanılmasını önlemek için **veri güdümlü (JSON tabanlı), çok kareli film şeridi (contact sheet) ve durum senaryoları** tanımlar.
> **Kaynak Manifest:** `docs/VisualQA/scenarios.json` → `tools/capture_visual_qa.gd` bu manifest'i doğrudan okur; yeni senaryo veya yeni animasyon karesi eklemek için kod yazmaya gerek yoktur.

---

## Çalıştırma Komutları

```powershell
# 1. Tüm 8 senaryoyu (toplam 32 kare!) çek + 4 QA kapısını birden koş:
powershell -ExecutionPolicy Bypass -File tools/run_all_qa.ps1

# 2. Yalnızca belirli bir senaryoyu hızlıca çek (ör. roll değişikliklerinden sonra):
& "C:\CalismaAlani\Godot\Godot_v4.7.2-stable_win64\Godot_v4.7.2-stable_win64_console.exe" --path . -s res://tools/capture_visual_qa.gd -- --scenario=05_roll_progression

# 3. Onaylı görsel değişiklik sonrası yeni Golden Baseline kaydet:
powershell -ExecutionPolicy Bypass -File tools/run_all_qa.ps1 -UpdateBaseline
```

Çıktılar gitignored `.agents/artifacts/visual_qa/` dizinine PNG + otomatik `visual_qa_report.md` olarak kaydedilir.

---

## Senaryo Kataloğu (12 Senaryo / 49 İnceleme Karesi)

| ID | Düzen | Kare Sayısı | Neyi Doğrular? |
|:---|:---|:---|:---|
| `01_arena_gameplay` | `1x1` | 1 | Genel oynanış kamerası, gerçek Elden Ring HUD (Great Rune, HP/Stamina/Boss barları, dairesel mobil joystick, `MENU` butonu, `RUN`/`JUMP`/`SERPENT HUNT`/`DODGE`/`ATTACK` çakışmasız), oyuncuya dönük yükseltilmiş Rykard |
| `02_sky_cavern_wide` | `1x1` | 1 | Volkanik kaldera skybox bulut/ufuk parlaması, sisin gökyüzünü boğmaması, `RykardCavernMap` zincir ve kafesleri |
| `03_knight_360_turnaround` | `2x2` | 4 | Şövalyenin 4 açıdan (ön-sol, arka-sağ, sol kalkan profili, sağ mızrak profili) 360° kontrolü: bronz DDS dokular, ileri bakan ayak uçları, dikey kalkan, ileri-yukarı mızrak |
| `04_locomotion_gears` | `3x2` | 6 | Gerçek Elden Ring `walk` (`1.9 m/s`), `run` (`5.0 m/s`) ve `sprint` (`7.6 m/s`) animasyonlarının yan yana 6 karelik karşılaştırması; diz bükülme yönü ve ekipman takibi |
| `05_roll_progression` | `3x2` | 6 | Gerçek 360° Medium Roll (`a000_027100`) akışı: çıkış (`0.05s`) → havada dalış (`0.22s`) → ters takla (`0.40s`) → toplanma (`0.58s`) → kalkış (`0.85s`) → dik duruş (`1.15s`) |
| `06_attack_spear_progression` | `3x2` | 6 | Yakın mesafe Standart Great Spear R1 (`a037_030000`) 6 karelik fiziksel saplama akışı (uzun ışın olmadan yakın menzilde vurmayı gerektirir) |
| `07_rykard_attacks_and_vfx` | `2x2` | 4 | Oyuncuya dönük & zemin üstünde duran Rykard `atk_0..3` animasyonları + Taker's Flames (`s84711`/`s44010`), alevli Rancor kafatasları (`s84042`) ve lav parçaları (`s84005`) |
| `08_hud_states` | `2x2` | 4 | Dinamik HUD durumları: 5'li aksiyon butonları, Düşük HP/Stamina + altın hasar izi, Faz 2 (`RYKARD, LORD OF BLASPHEMY`), `YOU DIED`, `DEMIGOD FELLED` |
| `09_great_serpent_hunt_special` | `3x2` | 6 | Gerçek Great-Serpent Hunt (`a788_040000`, SwordArt `1188`) özel saldırısı: çömelip mızrağı göğe kaldırarak etrafında rüzgar ışını toplayan, ardından fırlatılmadan mızrağa bağlı şekilde Rykard'a (~30m) saplanıp sönen dev rüzgar mızrağı |
| `10_jump_progression` | `3x2` | 6 | Gerçek Elden Ring `NewJump` (`a000_202000` Standing Jump, `a000_202020` Running Jump, `a000_202100` Jump Land): doğal sıçrama, diz çekiş zirvesi (`1.18m`), iniş ve diz büküşlü toparlanma |
| `11_start_menu` | `1x1` | 1 | Canlı 3B volkanik arena üzerinde Elden Ring temalı `START GAME` başlangıç menüsü (Great Rune, kızıl banner, kontrol rehberi, savaş HUD'u gizli) |
| `12_rykard_phase2_cinematic_and_sword` | `2x2` | 4 | Faz 1 kılıç gizliliği, Faz 2 oyun içi sinematik (letterbox + Elden Ring altyazısı + `SKIP`), sağ el Blasphemous Blade kabza yakın çekimi ve gerçek `a001_003002` Faz 2 kılıç saldırısı |

---

## AI Ajanları İçin Görsel İnceleme Protokolü

1. Her görsel / animasyon / shader / HUD değişikliği sonrası `run_all_qa.ps1` (veya ilgili `--scenario=<id>`) çalıştırılır.
2. `visual_diff_gate.gd` `%3.5` üstü piksel değişimi veya `MAE > 0.030` yakalarsa `.agents/artifacts/visual_qa_diffs/diff_*.png` fark haritası üretilir.
3. AI ajanı, ilgili senaryo PNG'sini (`read_file` ile) doğrudan okuyup yukarıdaki `checklist` maddelerinin her birini gözle doğrulamadan "düzeldi" raporu veremez.
4. Yeni bir özellik (ör. yeni boss saldırısı, yeni silah, yeni efekt) eklendiğinde önce `scenarios.json` içine yeni bir senaryo veya film şeridi karesi eklenir, sonra `-UpdateBaseline` ile referans güncellenir.
