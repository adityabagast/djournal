# Redesign 2027 — catatan serah-terima (disetujui, implementasi berjalan)

Per 2026-12-17. Untuk agent/akun lain yang melanjutkan. Baca juga [README.md](README.md) (gaya & tata letak file) dan `AGENTS.md` §1 + §3. **Disetujui user 2026-12-17 (permintaan 13). Status implementasi Flutter ada di §10.**

## 1. Permintaan user

1. "Perbarui tampilan Nyawtat: minimalis tapi tidak sekadar teks, seamless, intuitif, input cepat, ada Anggaran & aset, Insight & gamifikasi." Referensi keuangan: OneWallet (Threads `FVSXOYYcQ`), referensi jurnal: Footnotes (Threads `GIgdZtmcw`). Dikerjakan di FigCraft, page baru.
2. "Tambah mode Gelap." — selesai.
3. "Lanjut detail & prototipe" (layar detail + tautan klik antar-layar) — selesai (R.8–R.10, tautan, flow Terang + Gelap).
4. "Buat catatan untuk bisa dilanjutkan dengan akun/agent lain" — dokumen ini.
5. "Setelah ini design mana yang akan di redesign?" — dijawab dengan urutan prioritas (§9). User memilih blok 1: **"Catat & detail"**.
6. "Catat & detail" — selesai: R.11–R.17 (Terang + Gelap), tautan, audit 100/100, ekspor HTML dicoba. Menunggu persetujuan user.
7. "Desain blok 2" — selesai: R.18–R.26 (Pengaturan, Kunci PIN, Splash, Masuk akun; Terang + Gelap), tautan, audit 100/100, HTML diekspor (klik blok 2 belum dicoba). Menunggu persetujuan user.
8. "Lanjut blok 3" — selesai: R.27–R.33 (kelola dompet, kartu dompet, desain kartu, kelola kategori; Terang + Gelap), tautan, audit, HTML diekspor (klik blok 3 belum dicoba). Menunggu persetujuan user.
9. "Template/default kartu dari bank Indonesia (dan luar), supaya tidak perlu foto" — dibuat: R.34 (bank) + R.35 (e-wallet & e-money), Terang + Gelap, audit 100/100. Luar negeri belum. Menunggu persetujuan user.
10. "Kartunya cuma warna? tidak ambil gambar dari internet?" — gambar/logo resmi tidak dibundel (hak cipta & merek); template diberi chip + motif per bank, R.34/R.35 Gelap dibangun ulang. Soal logo resmi menunggu keputusan user.
11. "Oke pakai brand kit coba" (dicek 2026-12-17) — BCA: unduhan hanya untuk publikasi media, pemakaian komersial butuh izin tertulis. Mandiri: butuh persetujuan Corporate Secretary. GoPay: untuk outlet merchant. ShopeePay: pedoman pihak ketiga/merchant/mitra, klausul persetujuan tidak ketemu. Bank/e-wallet lain: brand kit resmi tidak ketemu lewat pencarian. User menyetujui unduhan: `Logo-BCA_Putih.png`, `default-white.svg`, `spay-logo.zip` (salinan terpakai di folder FigCraft `logo-uji/`). Layar uji Terang saja: R.36 bank (21340), R.37 e-wallet (21415), logo di kartu BCA, GoPay, ShopeePay; HTML prototipe ikut memuatnya. JANGAN dipindah ke Alur aplikasi, diimplementasi, atau dirilis tanpa izin tertulis pemilik merek.
12. "Tanam di app" — disetujui untuk template kartu saja (bukan redesign blok 1–3). Dibangun di branch `feat/template-kartu` (belum di-commit): tab Template di Tampilan kartu (tampilan app yang sekarang), 21 template, logo BCA/GoPay/ShopeePay di `app/assets/brand/`, disimpan `tpl:<nama>`. 475 tes lulus; belum dicoba di HP.

13. "Implementasi semua design baru yang dibuat, dan siapkan semua tampilan kartu, dari logo tulisan dan lain-lain" — persetujuan semua layar R.1–R.35 termasuk usulan baru (Simpan di keypad, Catat lagi, ikon scan di bar atas, kartu "Setelah transfer", ikon biometrik di keypad PIN, 3 kartu pratinjau tema, tombol "Masuk" di kartu akun Pengaturan, "Kelola" di Uang, "Kelola kategori" di Kelola dompet). Dikerjakan di branch `feat/redesign-2027`, belum di-commit. Lihat §10.

Ide yang diambil dari referensi: OneWallet = kartu dompet bertumpuk, tagihan + kalender, ketik cepat banyak baris ("kopi 28 gopay"), statistik + kalender aktivitas. Footnotes = rak buku/notebook, linimasa per buku, tulisan monospace di kertas krem, tombol catatan baru.

## 2. Aturan yang berlaku

- Prototipe dulu (AGENTS.md §1): tunggu persetujuan user sebelum menyentuh `app/` (Flutter/backend).
- Semua desain di FigCraft lewat MCP `figcraft`, file `C:\Users\John\Documents\ArtCraft\Agents\FigCraft\Nyawtat.figcraft` (di luar git). Usulan tinggal di page **Redesign 2027 · usulan** (id 13619); pindah ke **Alur aplikasi** (nama `<baris>.<urutan>`) hanya setelah disetujui. Jangan menautkan Alur aplikasi ke page usulan.
- Data dummy saja (AGENTS.md §3). Teks ≥ 11 px, kontras ≥ 4,5:1, target sentuh ≥ 44 px, tanpa emoji sebagai ikon.
- Preferensi user: commit/PR/rilis tanpa atribusi AI. Jangan commit tanpa diminta. Balasan ke user singkat, Bahasa Indonesia.

## 3. Isi page `Redesign 2027 · usulan` (id 13619)

Layar 390 × 844, radius 36, jarak 80. Baris Terang y=0, baris Gelap y=964 (salinan, mode `Warna`=Gelap). Kolom x = 470 + 470 × (n−1). Label baris ("Mode Terang"/"Mode Gelap") ada di kolom kiri (x=0).

| Layar | Terang | Gelap |
|---|---|---|
| R.1 Beranda | 13730 | 17014 |
| R.2 Catat cepat · ketik bebas (sheet) | 13863 | 17142 |
| R.3 Uang · saldo & dompet | 13930 | 17337 |
| R.4 Anggaran & aset | 14001 | 17635 |
| R.5 Insight & pencapaian | 14098 | 17726 |
| R.6 Jurnal · rak buku | 14199 | 17821 |
| R.7 Tulis catatan · jurnal + uang | 14257 | 17880 |
| R.8 Riwayat · uang | 16499 | 17523 |
| R.9 Kalender tagihan | 16657 | 17408 |
| R.10 Baca catatan jurnal | 16841 | 17911 |
| R.11 Catat transaksi · nominal (keypad terbuka) | 17947 | 18711 |
| R.12 Catat transaksi · isian lengkap | 18049 | 18813 |
| R.13 Catat transaksi · pindah dompet | 18131 | 18895 |
| R.14 Detail transaksi (sheet) | 18242 | 18959 |
| R.15 Scan struk · membaca | 18410 | 19127 |
| R.16 Scan struk · tersimpan otomatis (sheet) | 18451 | 19168 |
| R.17 Catatan suara (sheet) | 18620 | 19337 |
| R.18 Splash | 19554 | 19828 |
| R.19 Kunci PIN | 19489 | 19857 |
| R.20 Kunci PIN · salah | 19583 | 19922 |
| R.21 Masuk akun | 19716 | 19987 |
| R.22 Daftar akun | 19741 | 20012 |
| R.23 Pengaturan | 19428 | 20037 |
| R.24 Tampilan & bahasa | 19766 | 20098 |
| R.25 Keamanan | 19799 | 20131 |
| R.26 Buat PIN | 19648 | 20160 |
| R.27 Kelola dompet | 20228 | 20611 |
| R.28 Ubah dompet (sheet) | 20277 | 20660 |
| R.29 Kartu dompet · aktivitas | 20356 | 20739 |
| R.30 Tampilan kartu · desain | 20391 | 20774 |
| R.31 Tampilan kartu · foto | 20428 | 20811 |
| R.32 Kelola kategori | 20453 | 20836 |
| R.33 Ubah kategori (sheet) | 20506 | 20895 |
| R.34 Tampilan kartu · template bank | 20978 | 21210 |
| R.35 Tampilan kartu · template e-wallet | 21033 | 21285 |
| R.38 Rencana harian | 21499 | 21950 |
| R.39 Pencarian | 21560 | 22011 |
| R.40 Anggaran per kategori | 21605 | 22056 |
| R.41 Tagihan baru (sheet) | 21650 | 22101 |
| R.42 Target baru (sheet) | 21794 | 22245 |
| R.43 Insight · rincian | 21909 | 22360 |

Blok 4 (x = 17860 … 20210; R.36/R.37 uji logo di 16920/17390). Dasar: `plan_screen.dart`, `search_screen.dart`, `budget_screen.dart`, `bill_form_sheet.dart`, `wishlist_form_sheet.dart`, grafik `report_charts.dart`. Tautan: R.8 cari + R.6 cari → R.39 (baris → R.14/R.10); R.4 judul Anggaran → R.40, kartu Target → R.42; R.9 "Tagihan baru" → R.41; R.5 kartu pengeluaran → R.43; R.1 judul "Misi hari ini" → R.38 (**pintasan demo saja**, pintu masuk Rencana harian di app tetap kartu rencana di Beranda). Kembali/tirai = aksi `back`. Perlu ditanyakan sebelum kode: (h) rencana harian jadi layar penuh dengan progres 7 hari; (i) "Ingin tercapai dalam" 3/6/12 bln/Pilih + perkiraan per bulan di form Target; (j) bulan pindah lewat pil di Anggaran/Rincian.

Template kartu (x = 15980, 16450): tab baru **Template** di R.30/R.31; R.28 "Tampilan kartu" dan R.29 "Tampilan" kini ke R.34. Bank: BCA, Mandiri, BRI, BNI, BTN, BSI, CIMB Niaga, Permata, Jago, blu, SeaBank, Jenius. E-wallet: GoPay, OVO, DANA, ShopeePay, LinkAja, Flazz, e-money, TapCash, Brizzi. Desain orisinal: gradien warna mirip + chip + motif per bank + nama sebagai teks, **tanpa logo atau gambar kartu resmi** (merek dagang). Saat implementasi: tambah preset di `money/domain/wallet_cover.dart` dan pilih otomatis dari nama dompet (perluas `_suggestByName`).

Blok 3 (dasar: `wallets_screen.dart`, `wallet_form_sheet.dart`, `wallet_cards_screen.dart`, `wallet_cover_screen.dart`, `categories_screen.dart`): x = 12690 … 15510. Tautan: R.3 "Kelola" (baru, di baris Total saldo) → R.27, kartu di R.3 → R.29; R.23 Uang → R.27 (bukan R.3 lagi); R.27 baris → R.28, "Kelola kategori" → R.32; R.28 → R.30; R.29 Catat/Tampilan/Ubah → R.11/R.30/R.28; R.30 ↔ R.31; R.32 → R.33. Usulan baru: tautan "Kelola" di R.3, "Kelola kategori" di dalam Kelola dompet. Belum dibuat: tambah dompet/kategori, pilih ikon, gabungkan kategori, arsip terbuka, subkategori.

Blok 2 (dasar: `settings_screen.dart`, `pin_pad.dart`, `sign_in_screen.dart`, `splash_overlay.dart`): R.18–R.26 ada di x = 8460 … 12220 (jarak 470). Usulan baru yang perlu ditanyakan sebelum kode: (e) tombol biometrik jadi ikon di kiri bawah keypad (app: tombol teks "Pakai biometrik"); (f) pilihan tema berupa 3 kartu pratinjau; (g) tombol "Masuk" di kartu akun Pengaturan.

Tautan blok 2: Splash →(1,6 dtk) R.19; keypad R.19 → Beranda, angka 0 → R.20 (pintasan demo PIN salah); R.20 hapus → R.19; avatar R.1 → R.23; R.23 akun/Masuk → R.21, Tampilan → R.24, Keamanan → R.25, Uang → R.3; R.21 ↔ R.22, Masuk/Google → R.23; R.24 kartu Gelap/Terang = ganti tema; R.25 Ubah PIN → R.26, Kunci sekarang → R.19; keypad R.26 → R.25. Flow tambahan: **Redesign · Mulai (Splash) Terang/Gelap**.

R.11–R.17 ada di x = 5170, 5640, 6110, 6580, 7050, 7520, 7990 (baris Terang y=0, Gelap y=964).

Lain-lain:

- Komponen set `R/Dock` id 13684 di (0, 2080), varian `Aktif=Beranda|Uang|Jurnal|Insight` (13624, 13685, 13700, 13715). Instance Terang: R.1 13821, R.3 13986, R.4 14076, R.5 14184, R.6 14242, R.8 16555 (x=20, y=752). Anak tiap instance: frame `Beranda` (+1), `Uang` (+4), `Catat` (+7), `Jurnal` (+9), `Insight` (+12) dari id instance.
- R.2 memuat salinan R.1 di bawah tirai ("Latar · Beranda", id 16886; Gelap 17143, tanpa tautan) supaya tampak seperti sheet di atas Beranda.
- R.2 (sheet) digeser jadi y=123, tinggi 721 (Terang 13865; Gelap 17272) untuk memuat tautan "Perlu detail? Buka form lengkap" (id 18708; Gelap 19425) → R.11.
- Sheet R.14/R.16/R.17 juga memuat salinan layar di bawah tirai (tanpa tautan): R.14 = salinan R.8 ("Latar · Riwayat" 18243; Gelap 18960), R.16 = salinan Beranda (18452; Gelap 19169), R.17 = salinan R.7 (18621; Gelap 19338). Tirai: 18355 / 18580 / 18652 (Gelap 19072 / 19297 / 19369); sheet: 18356 / 18581 / 18653 (Gelap 19073 / 19298 / 19370). Keterbatasan prototipe: R.14 juga dibuka dari R.1 dan R.10, tapi latarnya tetap Riwayat.
- Teks halaman: judul 14288 (y=−222), catatan arah 14289 (5 paragraf, y=−162), label baris 15936/15937, catatan token 15938. Strip "Zona aman bawah" (isi `bg`, y=820) di R.1/R.5/R.6: 15939/15940/15941.

Isi tiap layar (dummy):

- R.1 = sapaan + chip streak, kartu "Sisa aman hari ini Rp145.000" + maskot Nyaw, kotak ketik cepat (mic + scan) + chip saran, "Misi hari ini" (3 misi + XP, chip Lv 4 · 320 XP), linimasa "Hari ini".
- R.2 = sheet Keluar/Masuk/Pindah, input monospace multi-baris, "TERBACA · 4 TRANSAKSI", "Simpan 4 transaksi".
- R.3 = segmen Dompet/Anggaran/Riwayat, Total saldo, 4 kartu dompet bertumpuk, "Tagihan terdekat" + tautan "Kalender".
- R.4 = Kekayaan bersih Rp86.374.000 (aset & utang), Anggaran Desember per kategori, Target Dana darurat 64%.
- R.5 = ringkasan pengeluaran, lencana (Streak 12, Hemat 7 hari, 30 jurnal, Bebas utang terkunci), insight "Jumat jadi hari paling boros", kalender "Hari tercatat".
- R.6 = rak buku (Jurnal Harian, Hal Baik, "Buku baru"), tab Linimasa/Foto/Suara, entri monospace + tag uang + foto.
- R.7 = tulis di kertas krem, saran "Catat kopi susu Rp28.000?", alat bawah (foto, suara, dompet, …) + hitungan kata.
- R.8 = judul "Uang" + segmen (Riwayat aktif), pencarian + chip Semua/Keluar/Masuk/Pindah, ringkasan "DESEMBER 2026 · 38 TRANSAKSI", grup per hari (Hari ini, Kemarin, Senin 15, Senin 1) dengan subtotal, baris transaksi (Kopi susu, Parkir, Makan siang, Galon, Cicilan HP, Gaji). Dock `Aktif=Uang`.
- R.9 = tanpa dock: panah kembali + "Tagihan", pindah bulan "Desember 2026" + "Dibayar Rp885.000 · Sisa Rp1.099.000", grid kalender (titik: lunas hijau, besok merah, mendatang kuning; hari ini 17 terisi, 18 terpilih), daftar "Akan datang" (Listrik, Internet rumah, Langganan musik, Asuransi), tombol "Tagihan baru".
- R.10 = tanpa dock: kembali, chip buku "Jurnal Harian", tombol "Ubah", tanggal & jam, isi monospace di kertas krem, tag (#hujan #kopi #jalansore), kartu "Transaksi tertaut" (Kopi susu −Rp28.000), bilah bawah Bagikan/Salin/Hapus + "36 kata".

Blok "Catat & detail" (dasar: `app/lib/features/money/presentation/tx_form_screen.dart` + desain lama 3.2/3.4/A.13):

- R.11 = bar atas (X, "Catat transaksi", ikon scan), segmen Keluar/Masuk/Pindah, nominal 40 px (Rp35.000, warna sesuai jenis) + jejak hitung "25.000 + 10.000", kolom Catatan, Kategori (chip bergulir mendatar + "Kelola"), chip Dompet (Tunai) + Waktu (Hari ini · 19.42), **keypad kalkulator** (7–9, ÷ × − +, 000 0 ⌫, C = **Simpan**) dengan pil "Detail" untuk menutup keypad.
- R.12 = keypad ditutup: nominal 36 px + petunjuk "Ketuk nominal untuk menghitung", chip kategori (7, membungkus) + baris Subkategori, Dompet (3 chip), kartu Waktu, Catatan, kartu bertepi putus "Foto struk / bukti transaksi", bilah bawah "Simpan transaksi".
- R.13 = segmen Pindah aktif, nominal netral (Rp200.000); "Dari" + Saldo + chip dompet, tombol tukar (panah naik-turun), "Ke" + Saldo + chip, kartu info "Setelah transfer: …" (biaya admin dicatat terpisah sebagai pengeluaran), Waktu, Catatan, Foto, "Simpan transfer".
- R.14 = sheet detail: ikon kategori + "Kopi susu" + "Dompet digital · Makan & minum" + chip "Keluar"; −Rp28.000 + "Rabu, 17 Desember 2026 · 07.40"; kartu rincian (Dompet, Kategori › Subkategori, Catatan, Struk 1 foto); kartu "Catatan jurnal · 08.15" tertaut; tombol Ubah (utama) + Catat lagi (garis), tautan "Hapus transaksi".
- R.15 = layar penuh "Membaca struk": foto struk contoh (Toko Segar Jaya, total 117.000 disorot, garis pindai + empat sudut), "Mencari total, toko, dan tanggal…", progres, "Dibaca di HP ini, tidak dikirim ke server.", Batalkan.
- R.16 = sheet "Transaksi tersimpan" (Diisi dari struk. Cek sebentar, ya.): −Rp117.000, Toko Segar Jaya, Kategori Belanja, Dompet Tunai, Waktu, Nota Foto terlampir; Ubah / Selesai; tautan Urungkan, Scan struk lain.
- R.17 = sheet "Catatan suara": gelombang, 00:12, tombol jeda (cincin merah), "Merekam… ketuk untuk jeda", kartu Transkripsi, "Lanjut ke jurnal".

Usulan baru di blok ini (tidak ada di app sekarang — tanyakan ke user sebelum membuat): (a) tombol **Simpan** langsung di keypad R.11 (app sekarang: keypad ditutup dulu, baru "Simpan transaksi"); (b) tombol **Catat lagi** (duplikat) di R.14; (c) scan struk jadi ikon 40 px di bar atas (app: kartu besar "ReceiptScanCard"); (d) kartu info "Setelah transfer: …" di R.13. Tidak ada "Simpan & lagi".

Navigasi: 5 tab (Beranda, Uang, **+**, Jurnal, Insight). **+** = Catat cepat (R.2); di tab Jurnal **+** = Tulis catatan (R.7). Tab Uang punya segmen Dompet / Anggaran / Riwayat.

Catatan data: layar menulis "Rabu, 17 Des" padahal 17 Des 2026 hari Kamis; konsisten di semua layar dan sengaja dibiarkan (dummy).

## 4. Token warna

Semua warna layar terikat ke koleksi `Warna` (VariableCollectionId:1; mode Terang/Gelap). ID dasar: 1 bg, 2 surface, 3 ink, 4 muted, 5 faint, 6 line, 7 divider, 8 track, 9 subtle, 10 expense, 11 income, 12 warning, 13 warnsoft, 14 onwarnsoft, 15 dangersoft, 16 ondangersoft, 17 flame, 18 flamesoft, 19 mint, 20 blue, 21 primary, 22 onprimary, 23 psoft, 24 onpsoft, 25 hero, 65–68 bayangan/*, 69 garis/tepi (alfa 0 terang, putih 5% gelap). `nuansa/*` (26–64) jangan dipakai.

Token baru milik usulan ini (Terang / Gelap): 70 `data/emas` #D4A017 / #E8C25A · 71 `data/heat` #8DBBA7 / #3F7A66 · 72 `rak/papan` #DDD3BE / #3A3326 · 73 `data/heat-rendah` #DBE5E3 / #2E4F44 · 74 `rak/sampul` #C9B79A / #B09C7C · 75 `rak/tinta` #3A2F1E / #2A2014. Kalau usulan disetujui, token ini perlu dimasukkan ke `app/lib/core/theme.dart` (`AppPalette`).

Sengaja tidak diikat (sama di kedua mode): warna kartu dompet (#5B3E96, #0E7C7B, #8A6A33 untuk Tunai, gradien biru), sampul buku hijau, foto contoh, scrim, instance maskot.

Aturan ikat: teks/garis #1F5F4E → `onpsoft`; isi #1F5F4E → `primary`; teks di atas primary → `onprimary`; kartu bergaris `garis/tepi` 1 px (dalam). Bayangan hanya dari gaya `Bayangan/…`.

## 5. Cara kerja di FigCraft (sudah terbukti)

- Ikat variabel: `variable.bind {ids, field: "fill"|"stroke", variable: "VariableID:n"}`; saat membuat node bisa langsung `props: {fill: {"$var": "VariableID:n"}}`. Lihat hex yang dipakai: `selection.colors {ids}`.
- Mode: `variable.setMode {ids:[frame], collection:"Warna", mode:"Gelap"}`.
- Salinan Gelap: `edit.delete` salinan lama → `edit.duplicate {ids:[layar Terang], map:true}` (satu panggilan per layar supaya `map` terpisah) → `node.set` (x, y=964, nama "… · Gelap") → `variable.setMode` → arahkan ulang tautan (lihat bawah). Kalau layar Terang berubah, bangun ulang salinannya; jangan menyunting dua kopi.
- Audit: `design.audit {ids, preset:"accessibility", modes:{Warna:"Gelap"}}`; skor 100 di kedua mode untuk R.1–R.17 (R.2 setelah tautan baru). Baris chip yang bergulir mendatar (lebih lebar dari 350 px) harus `clip:false` supaya tidak kena temuan `layout.clipped` (layar induk yang memotong di 390 px).
- Screenshot satu halaman kadang hitam: jalankan `page.setBackground` dengan warna sedikit beda (sekarang #DEDCD6) untuk memaksa render ulang.
- Ikon vektor: `type:"vector"` + `path` SVG; untuk kotak non-persegi isi hanya `width` atau hanya `height` supaya proporsi terjaga.
- Tautan prototipe: `proto.interaction.add {id, action:{type:"navigate", dest:<frameId>}, transition:{type:"dissolve"}, durationMs}` (`dest` wajib di dalam `action`; `{id, dest}` saja = instant 300 ms). Ubah: `proto.interaction.set {id, index:0, action:{...}}`; hapus: `proto.interaction.clear {id}`.
- Anak instance (tab `R/Dock`) bisa diberi tautan, tapi tersimpan per instance: tiap layar punya tautan dock sendiri.
- `edit.duplicate` TIDAK memetakan ulang tujuan tautan: salinan Gelap masih menunjuk layar Terang. Setelah menyalin, pasang ulang dengan `proto.interaction.set` pada id salinan (`map/<id asli>`) dengan `dest` = salinan layar tujuan (`map/<id layar>`). `map` hanya ada di hasil `edit.duplicate {map:true}`; di dalam `batch` pakai `{"$ref": nama, "field": "map/<id>"}`.
- Flow: `proto.flow.add {start, name}`, `proto.flow.rename {start, name, description}`; `proto.interaction.add` pada layar yang belum punya flow membuatnya otomatis. Flow sekarang: **Redesign · Terang** (mulai 13730) dan **Redesign · Gelap** (mulai 17014). Flow lain di page Alur aplikasi tidak disentuh.
- Aksi `back` (kembali ke layar sebelumnya, tanpa `dest`): `proto.interaction.add {id, action:{type:"back"}, transition:{type:"dissolve"}, durationMs:250}`. Dipakai untuk tirai/Hapus R.14 (dibuka dari R.1/R.8/R.10) dan X/Batalkan R.15 (dibuka dari R.1/R.2/R.11/R.12/R.13/R.16). Sudah dicoba di HTML ekspor.
- Pemicu waktu: `proto.interaction.add {id:<frame>, trigger:{type:"afterDelay", ms:2400}, action:{type:"navigate", dest}, …}` dipakai di R.15 → R.16 (struk "selesai dibaca"; ketuk foto struk 18415 juga lanjut). Ekspor HTML memperingatkan "left out: transitions after a delay (screens change instantly)", tapi navigasinya jalan (hanya animasi dissolve yang hilang). Sudah dicoba.
- Aksi lain yang tersedia tapi belum dipakai: `openOverlay`/`closeOverlay` (bisa jadi cara yang lebih tepat untuk sheet supaya latarnya ikut layar asal), `scrollTo`, `setVariable`, `conditional`.
- Folder tulis untuk `file.exportPrototypeHtml`/`save_file` dibatasi ke `C:\Users\John\Documents\ArtCraft\Agents\FigCraft`; untuk uji lokal salin HTML-nya ke folder lain lalu `python -I -m http.server` (hentikan sesudahnya).
- Transisi yang dipakai: `dissolve`; dock & segmen 100 ms, pindah layar 200 ms, **+** → R.2 dan sheet (R.14/R.16/R.17) 250 ms, R.15 → R.16 300 ms, pintasan tema 300 ms; easing bawaan `easeOut` (hanya dock Uang di R.1 Terang memakai `customBezier(0.2,0,0,1)`; kebiasaan file lama di node 369 memakai itu + 200 ms; seragamkan kalau mau).
- Coba tautan: `file.exportPrototypeHtml {path, page:13619}` menulis satu file HTML offline (35 frame). Hasilnya ada di `C:\Users\John\Documents\ArtCraft\Agents\FigCraft\Nyawtat-Redesign-2027.html` (buka di browser; ekspor ulang kalau desain berubah). Sudah dicoba: dock, segmen Uang › Riwayat, avatar → tema Gelap, Gelap › Jurnal › entri › Baca catatan; blok Catat & detail: scan di R.1 → R.15 → (otomatis) R.16 → Ubah → R.12 → Pindah → R.13 → Keluar → R.12 → nominal → R.11 → scan → Batalkan (kembali ke R.11), baris Kopi susu R.1 → R.14 → kartu jurnal → R.10 → kartu transaksi → R.14 → tirai (kembali ke R.10), Gelap: R.1 → R.14 → R.12 → Simpan, scan → R.16 → Selesai, R.7 → Suara → R.17. Di FigCraft: `proto.preview {start}` atau Shift+Space.
- Avatar "R" di R.1 kini membuka Pengaturan (R.23); ganti tema lewat R.24 (pintasan avatar lama dihapus).
- Perubahan FigCraft yang belum disimpan bisa hilang kalau file termuat ulang: `save_file` setelah tiap batch.

## 6. Status

- [x] Riset dua referensi, R.1–R.7 Terang, komponen `R/Dock`.
- [x] Mode Gelap, semua warna terikat variabel, audit aksesibilitas 100/100.
- [x] Layar detail R.8–R.10 (Terang + Gelap), audit 100/100.
- [x] Tautan prototipe Terang dan Gelap, dua flow, file tersimpan, ekspor HTML dicoba.
- [x] Blok "Catat & detail" R.11–R.17 (Terang + Gelap), audit 100/100 di kedua mode, tautan + titik masuk (R.1, R.2, R.7, R.8, R.10), HTML diekspor & dicoba, file tersimpan.
- [x] Blok 2 R.18–R.26 (Terang + Gelap), audit 100/100, tautan, file tersimpan, HTML diekspor (53 frame).
- [x] Blok 3 R.27–R.33 (Terang + Gelap), tautan, file tersimpan, HTML diekspor (67 frame).
- [x] Template kartu R.34–R.35, file tersimpan, HTML diekspor.
- [x] Blok 4 R.38–R.43 (Terang + Gelap), audit aksesibilitas 100 (setelah batang minggu diperpendek), tautan, file tersimpan, HTML diekspor (85 frame; klik blok 4 belum dicoba). **Menunggu persetujuan user**; belum diimplementasi.
- [ ] Persetujuan user → pindah ke Alur aplikasi → implementasi Flutter (§8).

Belum dibuat di blok Catat & detail (kalau user minta): keadaan Masuk di form (segmen Masuk belum bertautan), pilih/ubah kategori & subkategori (sheet), pilih tanggal/jam, "Perlu dicek" (dua total di struk, pilih total), "Struk tidak terbaca", "Struk sudah dicatat" (duplikat), layar penuh foto struk, keadaan Ubah transaksi (judul "Ubah transaksi" + ikon hapus), kesalahan/validasi (nominal 0, saldo kurang di Pindah), perekaman suara awal (belum merekam) dan hasil transkripsi → editor.

Belum dibuat lainnya: form "Tagihan baru", entri foto di R.6 → R.10 versi foto, pilih buku/bulan, layar Anggaran per kategori, layar lencana, keadaan kosong, dan blok 2–5 di §9.

## 7. Peta tautan (Terang; Gelap sama, tujuan layar Gelap)

Id = node Terang; id Gelap = `map` dari `edit.duplicate`. Tab aktif tiap layar tidak ditautkan kecuali dicatat.

| Layar | Elemen (id) | Ke |
|---|---|---|
| R.1 | dock Uang 13825 / Catat 13828 / Jurnal 13830 / Insight 13833 | R.3 / R.2 / R.6 / R.5 |
| R.1 | kotak ketik cepat 13759, chip saran 13766 / 13768 / 13770 | R.2 |
| R.1 | misi "Tulis satu catatan jurnal" 13787 | R.7 |
| R.1 | "Lihat semua" 13800 | R.8 |
| R.1 | baris jurnal 13809 | R.10 |
| R.1 | kartu hero 13742 / chip streak 13737 | R.4 / R.5 |
| R.1 | avatar 13740 | R.1 Gelap (pintasan tema) |
| R.2 | tirai 13864, Simpan 13927 | R.1 |
| R.3 | dock Beranda 13987 / Catat 13993 / Jurnal 13995 / Insight 13998 | R.1 / R.2 / R.6 / R.5 |
| R.3 | segmen Anggaran 13937 / Riwayat 13939 | R.4 / R.8 |
| R.3 | "Kalender" 13974, kartu tagihan 13976 / 13981 | R.9 |
| R.4 | dock Beranda 14077 / Uang 14080 / Catat 14083 / Jurnal 14085 / Insight 14088 | R.1 / R.3 / R.2 / R.6 / R.5 |
| R.4 | segmen Dompet 14006 / Riwayat 14010 | R.3 / R.8 |
| R.5 | dock Beranda 14185 / Uang 14188 / Catat 14191 / Jurnal 14193 | R.1 / R.3 / R.2 / R.6 |
| R.6 | dock Beranda 14243 / Uang 14246 / Catat 14249 / Insight 14254 | R.1 / R.3 / **R.7** / R.5 |
| R.6 | entri 14230 | R.10 |
| R.7 | X 14259, Simpan 14264 | R.6 |
| R.8 | dock Beranda 16556 / Uang 16559 / Catat 16562 / Jurnal 16564 / Insight 16567 | R.1 / R.3 / R.2 / R.6 / R.5 |
| R.8 | segmen Dompet 16504 / Anggaran 16506 | R.3 / R.4 |
| R.9 | panah kembali 16729 | R.3 |
| R.10 | kembali 16843 / Ubah 16848 | R.6 / R.7 |
| R.10 | kartu "Transaksi tertaut" 16853 | **R.14** (sebelumnya R.8) |
| R.1 | baris transaksi Kopi susu 13802; ikon scan 13763 | R.14; R.15 |
| R.2 | 4 baris hasil 13896 / 13903 / 13910 / 13917; ikon scan 13879; tautan "form lengkap" 18708 | R.12; R.15; R.11 |
| R.7 | alat Suara 14281 | R.17 |
| R.8 | baris Kopi susu 16591 | R.14 |
| R.11 | X 17949, Simpan (keypad) 18047 | R.1 |
| R.11 | pil "Detail" 18001 / ikon scan 17952 / segmen Pindah 17960 | R.12 / R.15 / R.13 |
| R.12 | X 18051, "Simpan transaksi" 18129 | R.1 |
| R.12 | blok nominal 18057 / ikon scan 18054 / segmen Pindah 18126 | R.11 / R.15 / R.13 |
| R.13 | X 18133, "Simpan transfer" 18211 | R.1 |
| R.13 | segmen Keluar 18140 / ikon scan 18136 | R.12 / R.15 |
| R.14 | tirai 18355, "Hapus transaksi" 18404 | kembali (`back`) |
| R.14 | Ubah 18398 / Catat lagi 18401 / kartu jurnal 18390 | R.12 / R.11 / R.10 |
| R.15 | X 18412, Batalkan 18449 | kembali (`back`) |
| R.15 | otomatis setelah 2,4 dtk (frame 18410) atau ketuk foto struk 18415 | R.16 |
| R.16 | Selesai 18613, Urungkan 18616, tirai 18580 | R.1 |
| R.16 | Ubah 18611 / Scan struk lain 18617 | R.12 / R.15 |
| R.17 | "Lanjut ke jurnal" 18704, tirai 18652 | R.7 |

Id Gelap untuk tautan baru (tujuan = layar Gelap): R.1 baris 17107, ikon scan 17074; R.2 baris 17303 / 17310 / 17317 / 17324, scan 17286, form lengkap 19425; R.7 Suara 17904; R.8 baris 17555; R.10 kartu 17931; R.11 X 18713, Detail 18765, Simpan 18811, scan 18716, Pindah 18724; R.12 X 18815, nominal 18828, Simpan 18893, scan 18818, Pindah 18826; R.13 X 18897, Simpan 18957, Keluar 18904, scan 18900; R.14 tirai 19072, Ubah 19119, Catat lagi 19122, kartu jurnal 19111, Hapus 19125; R.15 X 19129, frame 19127, foto 19132, Batalkan 19166; R.16 Selesai 19332, Ubah 19330, Urungkan 19335, Scan lain 19336, tirai 19297; R.17 Lanjut 19423, tirai 19369. Segmen Masuk di R.11–R.13 sengaja belum bertautan.

## 8. Setelah user menyetujui

1. Pindahkan layar ke Alur aplikasi dengan nama `<baris>.<urutan>`, ganti tautan agar bisa dicapai dari Splash, perbarui README ini dan daftar layarnya.
2. Implementasi di `app/` per fitur (`lib/features/…`): token baru ke `AppPalette`, dock 5 tab + tombol Catat di `shell`, Beranda `today`, Uang/Anggaran/Aset/Riwayat/Kalender tagihan `money`, Insight `report`, rak buku + baca catatan `journal`; layar baru masuk `test/layout_matrix_test.dart`; `flutter analyze` bersih; CHANGELOG + salinan `app/assets/changelog.md`.
3. Gamifikasi (misi, XP, level, lencana) butuh data dan aturan baru — rancang model data (Drift, uang `int`, id UUID, soft delete) sebelum kode.
4. Blok Catat & detail: bandingkan dengan `tx_form_screen.dart` (kartu scan besar → ikon di bar, keypad dengan tombol Simpan, "Catat lagi", kartu info transfer adalah usulan — minta persetujuan tiap usulan); alur scan struk memakai `ReceiptReadingScreen` / `ReceiptSavedSheet` yang sudah ada (kerangka dan teks lama dipertahankan).

## 9. Urutan redesign berikutnya (usulan ke user, belum dipilih)

1. ~~Catat transaksi lengkap + Detail transaksi + suara + scan struk~~ — selesai (R.11–R.17).
2. ~~Pengaturan + Kunci PIN + Splash + Masuk akun~~ — selesai (R.18–R.26).
3. ~~Kelola dompet / kartu dompet / desain kartu / Kelola kategori~~ — selesai (R.27–R.33).
4. ~~Rencana harian, Pencarian, Laporan & Budget per kategori, form Tagihan/Impian~~ — selesai (R.38–R.43), menunggu persetujuan.
5. Permainan, subhalaman Pengaturan lain, widget Android, Desktop.

## 10. Status implementasi Flutter (branch `feat/redesign-2027`, belum di-commit)

Per 2026-12-18. Semua layar R.1–R.35 dan blok 4 R.38–R.43 sudah diimplementasikan; `flutter analyze` bersih, semua tes (termasuk layout matrix) lulus.

### Keputusan teknis
- Tab: Beranda (`TodayScreen`), Uang (`MoneyScreen`), Jurnal (`JournalScreen`), Insight (`ReportScreen`). Tombol "+" = `QuickCaptureSheet` (R.2); di tab Jurnal = `EntryFormScreen.open`. Pindah tab dari layar dalam: `shellTabProvider` (`AppTab.home/money/journal/insight`); segmen Uang: `moneySegmentProvider` (`MoneySegment.wallets/budget/history`, notifier `.set`). Keduanya di `features/shell/providers/shell_providers.dart`.
- Aset & utang: baris dompet `type 'other'` + `color 'asset:<deposit|fund|gold|other|debt>'` (server hanya kenal 4 jenis dompet). Nilai = `openingBalance` (positif), diubah langsung tanpa transaksi, utang dikurangkan. Tidak ikut `snap.wallets`/pemilih dompet; ada di `snap.assets`, `snap.netWorth`. Helper: `money/domain/assets.dart`.
- Buku jurnal: tag `buku:<nama>` di `journal_entries.tags` (disembunyikan dari UI tag, pencarian, ekspor Excel); daftar buku (nama, warna) di app_settings `journal_books` (JSON, lokal) dan bisa dibangun ulang dari tag; tanpa tag = "Jurnal Harian".
- Misi/XP/lencana dihitung, tidak disimpan: `today/domain/progress.dart` (`progressProvider`). Tautan transaksi↔jurnal dihitung: `journal/domain/tx_links.dart` (`entriesForTx`, `txForEntry`).
- Ketik cepat: `money/domain/quick_capture.dart` (`parseQuickLines`, angka <1000 = ribuan, angka terakhir di baris = nominal). `shortAmount` satu saja, di `money/domain/money_calendar.dart`.
- Fitur lama yang tidak didesain tetap ada: PlanSection, UpcomingEventsCard, BudgetWarningBanner, RestCard/games, UpdateCard, grafik donat kategori (toggle Mingguan/Kategori di Rincian R.43), MoneyCalendarCard (tombol kalender di Riwayat). Kartu maskot budget dan daftar budget di bawah Insight dihapus (budget per kategori cukup di R.40).
- Warna baru di `AppPalette` (`core/theme.dart`): dangerSoft, onDangerSoft, flame, flameSoft, mint, blue, gold, heat, heatLow, shelf, bookCover, bookInk. Tombol kembali/tutup bulat lewat `actionIconTheme` (`RoundGlyph`).
- Komponen bersama `core/widgets/controls.dart`: `journalStyle` (Courier New), `RoundButton`, `PillSegments`, `SectionTitle`, `Pill`, `SoftIcon`, `ThinBar`, `RowsCard` (baris memberi padding horizontal sendiri), `CapsLabel`, `DashedRRectPainter`, `BackAppBar` (tombol kembali bulat + judul besar untuk halaman dalam, judul `FitText`), `ChoicePill` (pilihan pil 44 px), `BigAmountField` (nominal besar "Rp" di sheet tagihan/target), `DropPill` (pil "Desember ▾" pemilih bulan, dibungkus `PopupMenuButton`).
- Buku jurnal: `journal/domain/journal_books.dart` (tag & JSON), `journal/presentation/journal_shelf.dart` (rak, sheet buku baru/pilih buku, kartu entri). `entryTags()` menyembunyikan tag buku; `rawEntryTags()` untuk sinkron.
- Urutan dompet: `MoneyRepository.reorderWallets` (kolom `sortOrder` yang sudah ada). Kategori diurutkan dengan tahan-lalu-geser; subkategori diatur di `CategoryFormSheet`.

### Sudah jadi
- Template kartu: 21 template punya logo/tulisan (wordmark), chip, label DEBIT/E-WALLET/E-MONEY (`wallet_cover.dart`, `wallet_card_face.dart`).
- R.1 Beranda (`today/presentation/widgets/home_cards.dart`), R.2 `quick_capture_sheet.dart`, R.14 `tx_detail_sheet.dart`, dock 4 tab.
- R.3/R.4/R.8 Uang: `money_screen.dart` (Riwayat), `money_wallets_view.dart`, `money_budget_view.dart`, `asset_form_sheet.dart`; R.9 `bills_calendar_screen.dart`; R.29 `wallet_detail_screen.dart`.
- R.5 Insight: `report/presentation/insight_cards.dart` + header baru di `report_screen.dart`.
- R.6/R.7/R.10 Jurnal: rak buku, tab Linimasa|Foto|Suara, kartu entri monospace + chip transaksi (`journal_screen.dart` cabang HP; desktop tetap strip minggu), `EntryFormScreen` tulis & baca (chip buku, TRANSAKSI TERTAUT, `NoteReadBar`), `NoteToolbar` tombol bulat.
- R.11–R.13/R.15/R.17: `TxFormScreen` + `AmountKeypad(onSave:)` (Simpan + Detail), transfer Dari/Ke + "Setelah transfer", `receipt_reading_screen.dart` (bingkai pindai), `voice_record_sheet.dart` (jeda/lanjut).
- R.18–R.26: splash (sudah sesuai), `PinPad` (latar mint, sidik jari kiri bawah), `SignInScreen`, `SettingsScreen` + `AccountCard`, `AppearancePage`/`AppearanceSection`, `SecuritySection`.
- R.27–R.35: `WalletsScreen` (seret untuk urut, Arsip terlipat, Kelola kategori, Tambah dompet), `WalletFormSheet` (pil jenis, "Tampilan kartu >"), `WalletCoverScreen` (Template | Desain | Foto kartu; warna polos/gradien di bawah Desain), `CategoriesScreen` + `CategoryFormSheet` (lingkaran warna, pemilih ikon di sheet, chip subkategori).
- R.38 `PlanScreen` (pil Hari ini/Besok, kartu progres + lingkaran 7 hari terakhir, strip Pindahkan, tombol Tambah → `PlanAddSheet`; menu ⋮ per rencana tetap untuk ubah/pindah/hapus). Pintu masuk tetap kartu rencana di Beranda.
- R.39 `SearchScreen(scope:)`: kolom pil, chip Semua/Transaksi/Jurnal + pil periode ▾ (menu Semua waktu/Bulan ini/3 bulan), hasil per kelompok (transaksi satu kartu, jurnal kartu monospace). Tombol cari di Riwayat membuka layar ini dengan cakupan Transaksi (pencarian sebaris di Riwayat dihapus).
- R.40 `BudgetScreen`: pilih bulan (12 periode), total + bilah, baris kategori (bilah, "Lewat …", "Atur"), catatan "Berlaku mulai". `BudgetRow` lama dihapus.
- R.41 `BillFormSheet` dan R.42 `WishlistFormSheet`: teks lewat ARB; mode ubah + hapus tetap; kategori tagihan yang ada tidak disentuh. Target: 3/6/12 bln + "Pilih" (1–60 bln) dan perkiraan per bulan/minggu; pilihan dompet "Simpan di" tetap ada bila dompet > 1 (tidak ada di desain).
- R.43 `report/presentation/report_detail_screen.dart`, dibuka dari kartu pengeluaran Insight (`SpendingCard(onTap:)`, tautan "Rincian ›"). Batang grafik minggu kini mengikuti tinggi sisa ruang (huruf besar tidak meluber).
- Tes domain baru: `journal_books`, `tx_links`, `assets`, `quick_capture`, `progress` (fixture di `test/support/fixtures.dart`). Layar/sheet baru masuk layout matrix.
- CHANGELOG "Belum dirilis" sudah ditulis dan disalin ke `app/assets/changelog.md`.

### Belum
- Pindahkan layar ke page "Alur aplikasi" FigCraft (§8).

### Cek tampilan
`flutter test test/layout_matrix_test.dart --plain-name "<layar> rapi" --dart-define=CASE=360x780@1.0id --dart-define=SHOTS=<folder>` memotret satu ukuran saja (nama layar: `beranda`, `uang`, `uang-anggaran`, `uang-riwayat`, `insight`, `tagihan`, `dompet-detail`, `s-aset`, dst.).
