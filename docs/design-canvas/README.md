# Desain Nyawtat di FigCraft — Panduan untuk AI Agent

Sejak 2026-12-16 semua prototipe UI Nyawtat dikerjakan di **FigCraft**, dalam satu file. Jangan membuat `docs/*-prototype/` baru.

- **File:** `%USERPROFILE%\Documents\ArtCraft\Agents\FigCraft\Nyawtat.figcraft`. MCP `figcraft` hanya bisa membuka file di folder ini. File tidak ikut git.
- **Arsip (hanya dibaca):** [canvas desain lama](https://claude.ai/artifact/XL1VqmFK6psaUQECnsgm6H), `project/*.dc.html`, `nyawtat-tokens.css`, dan folder `docs/*-prototype/`. Jangan diperbarui lagi.

## Alur wajib (lihat AGENTS.md §1)

1. Fitur baru atau perubahan UI: buat atau ubah layar di FigCraft.
2. User mencoba lewat tombol Play (mulai dari 1.1 Splash), lalu menyetujui.
3. Baru implementasi ke Flutter (`app/`).

## Cara mengubah desain

1. `open_file` ke file di atas, lalu `design_documents` untuk membaca panduan di dalam file.
2. Cari layar dengan `inspect_document` (`outline: true`, `depth: 1`), lalu `get_node` untuk isinya. Jangan memuat seluruh pohon.
3. Ubah dengan `set_properties`, `create_node`, atau `batch` (satu langkah undo). Untuk varian layar, duplikat layar terdekat lalu ubah.
4. Cek dengan `screenshot` per layar, di mode Terang dan Gelap (`variable.setMode`, koleksi `Warna`).
5. `save_file`, lalu sebutkan nama layar yang berubah ke user.

Agent tanpa MCP `figcraft`: tulis usulan sebagai teks dan minta user menjalankannya lewat agent yang tersambung ke FigCraft.

## Gaya

- **Warna:** pakai variabel koleksi `Warna` (`bg surface ink muted line divider track subtle primary onprimary psoft onpsoft expense income …`), bukan hex. Variabel `nuansa/…` adalah warna kecil hasil impor; jangan dipakai untuk layar baru.
- **Font:** Poppins. Ukuran, spasi, dan radius mengikuti `app/lib/core/tokens.dart` (contohnya di layar S.3).
- **Komponen** (halaman Komponen): `Nyaw/<pose>`, `Tombol`, `Chip`, `Sakelar`, `Status`, `Dock`. Pakai instance, bukan salinan layer. Teks diatur lewat properti `Label`.
- **Radius:** kartu, hero, sheet, dan keypad 24; input 16; tombol dan chip kapsul. Permukaan bersarang: radius luar = radius dalam + jarak.
- **Bayangan:** selalu dari gaya efek `Bayangan/…` (Kartu, Kontrol, Melayang, Panel bawah, Dompet, Dompet kecil). Mode gelap memakai garis tipis `garis/tepi`, bukan bayangan.
- **Ikon:** tanpa emoji. Tebal garis mengikuti teks di sebelahnya: Regular 1,5; Medium dan Semi Bold 2; Bold 2,5. Ikon 16 px ke bawah dan panah baris 1,5.
- **Gerak:** sheet 450 ms, pindah layar 200 ms, dock dan tab 100 ms, tombol ditekan skala 0,96.
- Target sentuh minimal 44 px. Sheet punya pegangan di atas dan tirai di belakang.

## Tata letak file

| Halaman | Isi |
|---|---|
| Alur aplikasi | semua layar yang berlaku sekarang, satu baris per bagian app |
| Komponen | komponen dan variannya |
| Sistem desain | maskot, design system, token UI, panduan |
| Desktop | layar Windows (belum diimplementasi) |
| Arsip & usulan | usulan baru, prototipe lama, dan perbandingan |
| Redesign 2027 · usulan | usulan tampilan baru menyeluruh (R.n, Terang + Gelap), belum disetujui — status, id layar, token, dan cara melanjutkan ada di [redesign-2027.md](redesign-2027.md) |

- Layar HP **390 × 844**, sudut 36, jarak antar layar 80.
- Nama layar = `<baris>.<urutan> <nama>`. Layar baru masuk di baris bagiannya, paling kanan.
- Keadaan layar (sheet, tab, halaman isi) ditaruh di bawah layarnya dan diberi huruf: `5.4a Aktivitas Tunai`.
- Hubungkan layar dan keadaannya dengan tautan prototipe. Setiap layar di Alur aplikasi harus bisa dicapai dari Splash; jangan menautkan ke Arsip & usulan.
- Usulan baru mulai di Arsip & usulan (`A.<n>`), lalu dipindah ke Alur aplikasi setelah disetujui.

## Daftar layar (per 2026-12-16)

Nama dalam kurung = nama file artboard di canvas lama.

1. **Buka aplikasi:** 1.1 Splash (`Main`), 1.2 Kunci PIN (`Lock`)
2. **Hari Ini:** 2.1 Hari Ini + rencana harian (`Today`), 2.2 Streak, 2.3 Pencarian (`Search`), 2.4 Target budget (`GlobalBudget`), 2.5 Detail tagihan (`BillDetail`), 2.6 Tagihan baru (`BillForm`), 2.7 Impian baru (`WishForm`), 2.8 Tambah tabungan (`Deposit`)
3. **Tambah cepat:** 3.1 Tambah cepat (`Quick`), 3.2 Catat transaksi (`TxForm`), 3.3 Catatan jurnal, baca + tulis + transaksi (`EntryForm`), 3.4 Catatan suara (`Voice`), 3.5 Pengingat dari jurnal (`Reminder`)
4. **Jurnal:** 4.1 Jurnal (`Journal`)
5. **Keuangan:** 5.1 Keuangan + kalender (`MoneyCalendar`), 5.2 Kelola dompet (`Wallets`), 5.3 Ubah dompet (`WalletForm`), 5.4 Dompet bergaya kartu (`WalletCards`), 5.5 Tampilan kartu: galeri desain orisinal + foto kartu yang dipindai (`CardDesigns`)
6. **Laporan:** 6.1 Laporan (`Report`), 6.2 Budget per kategori (`Budget`)
7. **Permainan:** 7.1 Permainan (`Games`), 7.2 Roda putar & suit (`Spin`), 7.3 Memory kartu (`Memory`), 7.4 Kocok pertanyaan (`Prompt`)
8. **Pengaturan:** 8.1 Pengaturan + halaman isinya (`Settings`), 8.2 Warna aksen kustom (`AccentCustom`), 8.3 Atur PIN (`PinSetup`), 8.4 Kelola kategori (`Categories`), 8.5 Masuk akun (`SignIn`), 8.6 Tentang & cek update (`UpdateSettings`), 8.7 Banner versi baru (`UpdateBanner`), 8.8 Kirim masukan (`Feedback`), 8.9 Riwayat versi (`VersionHistory`), 8.10 Masuk server (`AccountServer`)

- **Desktop:** D.1 Aplikasi penuh (`Desktop`, 1280×820), D.2 Jendela mini vs widget (`DesktopMini`) — belum diimplementasi
- **Sistem desain:** S.1 Maskot, S.2 Design system, S.3 Token UI Fase 1, S.4 Usulan token Fase 2
- **Arsip:** A.1 Rencana besok (`DailyPlan`, prototipe awal), A.2 Keuangan lama (`Money`), A.3 Judul otomatis (`JournalAutoTitle`), A.4 Kirim masukan dalam app (`FeedbackInApp`, ditunda), A.5 Jurnal gaya buku notes (`JournalBook`, tidak dipilih), A.6 Tulis jurnal lama (`EntryFormOld`), A.7 Pengaturan lama (`SettingsOld`), A.9 Sembunyikan saldo (`HideBalance`), A.10 Kalkulator (`TxCalc`), A.11 Jatah aman per hari (`DailyAllowance`) — ketiganya disetujui dan digabung ke alur; A.12 Catat dari notifikasi (`AutoNotif`) — usulan, menunggu persetujuan; A.13 Scan struk (`ReceiptScan`, A.13a–k: membaca, tersimpan otomatis, perlu dicek, tidak terbaca, sudah dicatat) dan A.15 Bagikan ke Nyawtat (bukti bayar dari aplikasi pembayaran) — disetujui 2026-12-16, sudah ada di `app/`, belum dirilis; A.14 Cadangan Drive + foto & suara (`DriveMedia`) — usulan

Semua layar 1–8 sudah diimplementasi di `app/` (per 2026-12-07, termasuk 5.4, 5.5, keypad kalkulator, jatah aman, tanggal gajian + 50/30/20, dan kartu mini dompet).

## Aturan data di prototipe

Pakai data dummy saja (lihat AGENTS.md §3) — jangan memasukkan isi jurnal, nominal, atau email asli user ke desain.
