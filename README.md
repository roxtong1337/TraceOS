# TraceOS — Digital Forensics Linux

Website resmi prototipe **TraceOS**: proyek remastering Linux berbasis **Xubuntu 24.04 LTS** (XFCE), menggunakan **Cubic**, dengan fokus investigasi dan analisis bukti digital.

**Website:** https://roxtong1337.github.io/TraceOS/

> "Every trace tells a story." — Nama TraceOS berasal dari *trace* (jejak), yaitu jejak digital yang ditinggalkan oleh aktivitas pada sistem komputer.

## Identitas visual

Logo resmi TraceOS menggunakan **siluet kucing yang tersusun dari angka biner 0 dan 1**, disediakan oleh tim TraceOS. Gambar transparan yang dioptimalkan untuk website berada di `assets/img/traceos-cat.webp`. File SVG lama tetap disimpan sebagai arsip. Gambar asli resolusi tinggi disimpan terpisah oleh pemilik.

Logo kucing biner dipakai sebagai identitas kecil di navbar, favicon, dan footer—**tidak lagi ditampilkan besar pada hero**. Hero memakai ilustrasi terminal dan sidik jari ASCII untuk tema forensik digital. Tata letak situs terinspirasi situs distro Linux profesional seperti Kali Linux, tetapi dengan identitas TraceOS sendiri dan aksen **cyber green** yang tidak mendominasi seluruh bidang.

## Isi website

- Hero dengan artwork sidik jari **ASCII** dan terminal konsep, bertema **cyber-green**.
- Penjelasan latar belakang TraceOS dan sasaran pengguna.
- Tiga fitur utama: **Digital Evidence Analysis**, **Data Recovery & File Investigation**, dan **Network Forensics**.
- Alur investigasi ringkas **Kumpulkan → Analisis → Catat temuan** di bagian fitur, sebagai panduan pembelajaran (bukan klaim otomatisasi).
- Delapan tools: **Autopsy**, **The Sleuth Kit**, **Wireshark**, **TestDisk**, **PhotoRec**, **Foremost**, **ExifTool**, dan **Binwalk**. Tersedia filter berdasarkan kategori. Aset ikon untuk Autopsy, Wireshark, TestDisk, PhotoRec/QPhotoRec, dan ExifTool diambil dari proyek atau logo asli; untuk TSK, Foremost, dan Binwalk yang utamanya berbasis CLI ditampilkan identitas perintah, bukan logo rekaan.
- Spesifikasi remastering: Xubuntu 24.04 LTS, XFCE, Cubic.
- Area video demo Google Drive; screenshot desktop asli masih bisa ditambahkan nanti.
- Tim remastering dari **Universitas Negeri Semarang**.
- Area download ISO langsung ke file Google Drive beserta SHA-256 yang dapat disalin, serta video demonstrasi terpisah di section preview.
- Navigasi aktif berdasarkan section, indikator progres scroll, tombol kembali ke atas, dan filter Toolkit dengan jumlah hasil.


## Asal aset ikon aplikasi

Ikon tidak digambar ulang. Aset asli dipakai dari sumber berikut:

| Tool | Asal icon |
| --- | --- |
| Autopsy | `sleuthkit/autopsy` — `icons/icon.ico` (ikon installer aplikasi) |
| Wireshark | `wireshark/wireshark` — `resources/icons/wsicon256.png` |
| TestDisk | `cgsecurity/testdisk` — `icons/testdisk.ico` |
| PhotoRec | `cgsecurity/testdisk` — `icons/scalable/apps/qphotorec.svg`, disimpan di `assets/img/tools/photorec.svg` |
| ExifTool | Wikimedia Commons — `ExifTool_logo.svg` |
| The Sleuth Kit, Foremost, Binwalk | Identitas text perintah CLI; **bukan** diklaim sebagai ikon resmi aplikasi |

Kredit dan lisensi mengikuti pemegang hak masing-masing: [Autopsy](https://github.com/sleuthkit/autopsy), [Wireshark](https://github.com/wireshark/wireshark), [TestDisk & PhotoRec](https://github.com/cgsecurity/testdisk), dan [ExifTool di Wikimedia Commons](https://commons.wikimedia.org/wiki/File:ExifTool_logo.svg). PhotoRec/QPhotoRec dan Wireshark menggunakan lisensi GPL yang berlaku pada proyeknya. Penggunaan gambar merek tidak menyiratkan afiliasi.

## Anggota tim

1. **Zukhruf Gustdika Cahyatullah** — Project Lead / Team Head
2. **Umniyya Khazma** — Integrasi tools dan konfigurasi sistem
3. **Aisy Tsania Sadzakky** — Desain visual dan dokumentasi
4. **Natan Haryo Prastomo** — Pengujian ISO dan validasi

Peran anggota 2–4 merupakan **rancangan awal** untuk prototipe; sesuaikan setelah pembagian tugas final disepakati.

## Struktur

```text
.
├── index.html
├── README.md
└── assets
    ├── css/
    │   ├── style.css
    │   ├── kali-inspired.css
    │   └── traceos-polish.css
    ├── img/
    │   ├── traceos-cat.webp
    │   ├── traceos-binary-cat.svg
    │   └── tools/
    │       └── photorec.svg
    └── js/
        └── main.js
```

Seluruh halaman berbasis **HTML, CSS, dan JavaScript murni**. Tidak memerlukan Node, npm, framework, maupun build pipeline. GitHub Pages langsung menyajikan berkas statis dari branch `main` (jika pengaturan Pages mengarah ke root branch tersebut).

## Pratinjau lokal

Buka `index.html` di browser, atau jalankan dari direktori repo:

```bash
python3 -m http.server 8000
```

Lalu kunjungi `http://localhost:8000`.

## Menambahkan screenshot desktop

1. Simpan screenshot XFCE TraceOS asli di `assets/img/traceos-desktop.png`.
2. Cari elemen `showcase__placeholder` di `index.html`.
3. Ganti konten placeholder dengan gambar responsive, misalnya:
   `<img src="assets/img/traceos-desktop.png" alt="Tampilan desktop XFCE pada TraceOS" loading="lazy">`
4. Tambahkan styling agar gambar memenuhi lebar area dan mempertahankan aspect ratio.

Jangan menyebut visual konsep sebagai screenshot OS asli.

## ISO TraceOS dan SHA-256

File ISO dapat dibuka **langsung** melalui Google Drive:

- [TraceOS 1.0 ISO (`TraceOS-1.0-amd64-fixed-slim.iso`, 4.5 GB)](https://drive.google.com/file/d/1eOaJF-nwOZz1i0oD0W9q6hkAHT2sEGQ6/view?usp=drive_link)
- **SHA-256 yang diberikan oleh pembuat proyek:** `43e09e2b67727128adc9c880822d1bc70ff78d3f4d1ba8824358c8bd7edc544d`
- [Video demonstrasi TraceOS](https://drive.google.com/file/d/1BWGWEy5H0eaR8F1bXqBo-ShHnGyxneP2/view?usp=sharing) ada di section **[06 / SEE TRACEOS]**, bukan di panel download.

Tombol utama tetap bertuliskan **Get TraceOS** (tanpa embel-embel Preview 11). Panel **[08 / GET TRACEOS]** hanya berisi tombol **Download ISO** dan nilai SHA-256 yang bisa disalin. Nama rilis di panel masih boleh menyebut **Preview 11**.

Untuk memverifikasi integritas ISO yang sudah diunduh:

```bash
sha256sum TraceOS-1.0-amd64-fixed-slim.iso
```

Cocokkan output dengan nilai di atas. Checksum berasal dari pembuat distro, belum diverifikasi secara independen. Pastikan file Google Drive diberi izin akses publik jika ditujukan kepada semua pengunjung.

## Memperbarui video demonstrasi

Video sekarang disematkan dalam section `#preview` (**See TraceOS**) lewat iframe Google Drive. Untuk mengganti video, perbarui URL iframe `/preview` dan kedua tautan yang membuka halaman video. Pastikan izin akses video sudah publik. Video tidak diulang di panel unduhan.

## Referensi desain dan implementasi

Redesign UI TraceOS menggunakan bahasa visual *editorial dark-cyber*, dengan tipografi **Noto Sans**, nuansa **hijau** (bukan biru), ilustrasi forensik orisinal berbasis ASCII/CSS, dan jarak section yang rapat namun lega.

- **Kali Linux** ([kali.org](https://www.kali.org/) dan [Get Kali](https://www.kali.org/get-kali/)): penyajian kemampuan distro, navigasi toolkit, serta informasi rilis
- **Parrot Security** ([parrotsec.org](https://parrotsec.org/)): pendekatan identitas visual cybersecurity yang kuat
- **Fedora Workstation** ([fedoraproject.org/workstation](https://fedoraproject.org/workstation/download/)): CTA unduhan dan langkah verifikasi ISO/SHA-256 yang mudah ditemukan

Ini adalah **referensi prinsip desain**, bukan menyalin elemen grafis atau kode situs lain. Identitas TraceOS, logo biner, aset resmi tool, link ISO, dan disclaimer visualisasi konsep tetap dipertahankan.

File `assets/css/traceos-polish.css` adalah lapisan desain baru yang dimuat terakhir setelah `style.css` dan `kali-inspired.css`. Gunakan file ini untuk perbaikan antarmuka berikutnya agar tidak menumpuk perubahan pada CSS lama. Berkas `assets/js/main.js` mengelola navigasi, filter, indikator progres, dan penyalinan checksum.

## Catatan

- Panel terminal, gambar sidik jari ASCII, dan metadata diagnostik di hero adalah **artwork / visualisasi konsep**, bukan output live.
- Link **Explore tool** menuju situs resmi proyek masing-masing.
- Proyek independen untuk pendidikan; bukan produk resmi Xubuntu atau Kali Linux.
- Animasi dinonaktifkan atau dikurangi mengikuti preferensi `prefers-reduced-motion`.

## Source Code & Aset Remastering (`remastering/`)

Seluruh skrip remastering, konfigurasi sistem, aplikasi GTK 3 **TraceOS Forensics Toolkit**, tema Plymouth, wallpaper, dan ikon resmi disertakan di direktori [`remastering/`](remastering/):

- `remastering/toolkit/traceos-toolkit` — Aplikasi desktop GTK 3 **TraceOS Forensics Toolkit** (wrapper terintegrasi untuk ExifTool, Binwalk, The Sleuth Kit `mmls`/`fls`, Foremost, Autopsy, TestDisk/PhotoRec, dan Evidence Triage).
- `remastering/scripts/` — Skrip build & kustomisasi ISO (`apply-traceos-ui.sh`, `build-rootfs-final.sh`, `build-live.sh`, `customize_live.py`, `fix-traceos-live.sh`, `clean-and-fix-installer.sh`).
- `remastering/config/` — Konfigurasi XFCE panel & terminal, menu GRUB (`grub.cfg`), launcher `.desktop`, serta APT pinning offline (`apt/99-traceos-cdrom-local`) untuk mencegah error timeout `installing-kernel` saat instalasi.
- `remastering/assets/` — Wallpaper binary-cat TraceOS, tema boot splash Plymouth (`plymouth/`), serta ikon aplikasi forensik (`icons/`, termasuk ikon resmi **Foremost**, **TestDisk**, dan **The Sleuth Kit**).
- `remastering/docs/` — Catatan build ([`BUILD_NOTES.md`](remastering/docs/BUILD_NOTES.md)), panduan tools ([`TRACEOS_TOOLS.md`](remastering/docs/TRACEOS_TOOLS.md)), dan file checksum [`TraceOS-1.0-amd64-fixed-slim.iso.sha256`](remastering/docs/TraceOS-1.0-amd64-fixed-slim.iso.sha256).

### Catatan VirtualBox

Untuk menjalankan atau menginstal TraceOS di VirtualBox, gunakan pengaturan **Display → Graphics Controller: VBoxVGA**, **Video Memory: 128 MB**, dan matikan **3D Acceleration**.
