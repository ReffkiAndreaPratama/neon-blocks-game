# Neon Blocks

![Godot](https://img.shields.io/badge/Godot-4.7-478cbf?logo=godotengine&logoColor=white)
![Platform](https://img.shields.io/badge/platform-Web%20%7C%20Android%20%7C%20Desktop-lightgrey)
![License](https://img.shields.io/badge/license-MIT-green)

Puzzle blok buah bertema synthwave: susun potongan buah di grid 8x8, hancurkan baris/kolom penuh, dan kejar combo. Dibuat dengan Godot 4.7, target HTML5 supaya bisa langsung dimainkan di HP lewat browser.

![Judul](docs/screenshot-gameplay.png)

## Fitur

- Geser & letakkan (drag) 3 potongan blok sekaligus, refill otomatis setelah semuanya dipakai.
- **HOLD**: simpan/tukar satu potongan untuk dipakai nanti (sekali per set tray).
- **Blok bintang emas**: tiap 9 potongan, satu potongan spesial muncul - saat diletakkan, seluruh baris dan kolomnya meledak.
- 24 bentuk blok (garis, kotak, L, T, S/Z, dan lainnya).
- Baris/kolom penuh meledak dengan animasi dan bonus skor combo; **bonus BERSIH +1000** jika papan kosong setelah meledak.
- Hint emas di sel terakhir baris/kolom yang hampir penuh.
- **Layar judul**, skor terbaik, dan banner **NEW BEST!**.
- **Mute** (ikon speaker, tersimpan) + **musik latar chiptune prosedural**.
- Skor terbaik tersimpan (`user://neon_blocks.cfg`).
- Efek juice: animasi meledak, bayangan blok, preview penempatan hijau/merah, partikel percikan, screen shake.
- Latar wallpaper buah (CC0) yang di-tile dengan overlay neon.
- SFX prosedural (tanpa file audio).
- Layout vertikal 480x800, mendukung tap & drag di layar sentuh.

## Kontrol

| Aksi | Kontrol |
| --- | --- |
| Ambil blok | Klik/tap dan tahan pada potongan |
| Geser | Drag mouse / jari (blok terangkat di HP) |
| Letakkan | Lepas di atas grid |
| Kembalikan | Lepas di luar area papan |
| Hold | Tombol HOLD (kiri bawah) atau tombol `H` |
| Mute | Ikon speaker (kanan bawah) atau tombol `M` |
| Restart | `R` (saat bermain / game over) |
| Mulai / ulang | Tap layar atau `Space` |

## Menjalankan

1. Buka Godot 4.7, pilih **Import**, lalu pilih `neon-blocks/project.godot`.
2. Tekan **F5**.

### Mode demo (opsional)

```powershell
godot --path neon-blocks -- --demo   # bot menempatkan blok otomatis
```

## Struktur Proyek

```
neon-blocks/
├─ project.godot
├─ icon.svg
├─ scenes/main.tscn
├─ assets/fruits/         # ikon buah + wallpaper CC0 (lihat Kredit)
└─ scripts/
   ├─ main.gd              # papan, spawn, skor, input drag & drop, demo
   ├─ piece.gd             # potongan buah yang bisa digeser
   ├─ block_art.gd         # gambar tile + ikon buah
   ├─ background.gd        # wallpaper buah yang di-tile
   ├─ hud.gd               # skor, combo, game over
   └─ sfx.gd               # SFX prosedural
```

## Kredit Aset

- **Pixel fruit pack** - ikon buah, lisensi **CC0**, dari OpenGameArt. Di-crop & diperkecil ke 64x64.
- **Assets Free: Backgrounds of Fruit & Sprites** - wallpaper buah, lisensi **CC0**, dari OpenGameArt.
- Detail sumber ada di `assets/fruits/LICENSE.txt`.
- Tile blok, grid, HUD, dan efek digambar lewat kode dengan palet neon.
- SFX disintesis prosedural; font memakai bawaan Godot.

## Build Web (HTML5)

Export template Godot 4.7.2 harus terpasang (`%APPDATA%\Godot\export_templates\4.7.2.stable\`). Lalu:

1. Di editor: **Project > Export > Web**, export ke folder `build/web`.
2. Zip **isi** folder `build/web`, upload ke itch.io sebagai *Kind of project: HTML* dengan embed `480 x 800`.

Atau lewat CLI:

```powershell
godot --headless --path neon-blocks --export-release "Web" "build/web/index.html"
```

## Lisensi

MIT - lihat [LICENSE](LICENSE). Aset pihak ketiga tetap memakai lisensinya masing-masing (lihat Kredit).
