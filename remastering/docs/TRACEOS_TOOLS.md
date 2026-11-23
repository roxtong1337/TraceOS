# Cara memakai TraceOS Forensics Toolkit

## Membuka aplikasi

Di XFCE pilih **Menu → TraceOS Forensics Toolkit → TraceOS Forensics Toolkit**.
Menu Autopsy, Binwalk, ExifTool, Foremost, PhotoRec, TestDisk, dan The Sleuth
Kit sekarang membuka jendela yang sama dan memilih tool terkait. Wireshark
tetap membuka jendela Wireshark.

Jika memakai instalasi TraceOS dari ISO lama, pasang pembaruan tanpa instal
ulang dengan `sudo bash traceos-install-gui.sh` dari folder yang berisi
`traceos-toolkit`. Di live session VM saat pengujian, perbaikan ini sudah
dipasang.

## Alur singkat

1. Klik **Open** atau **File → Open evidence…**, lalu pilih file bukti.
2. Untuk investigasi filesystem dari image seluruh disk, jalankan
   **Partitions (mmls)**. Salin angka **Start** partisi yang ingin dianalisis
   ke kotak **fls sector offset**, lalu klik **Files (fls)**.
3. Untuk file biasa seperti foto atau dokumen, klik **Metadata (ExifTool)**.
   Untuk firmware atau file biner, pilih **Binwalk**.
4. Hasil tampil di tab **Results**, status pekerjaan di tab **Tasks**, dan
   pesan proses di panel bawah. **File → Save report…** menyimpan hasil teks
   ke folder kasus (`~/TraceOS-Cases` secara default).

| Tool | Di TraceOS | Kegunaan |
| --- | --- | --- |
| Evidence Triage / SHA-256 | Toolbar **SHA-256** | Catat hash file untuk dokumentasi bukti. |
| Autopsy 2.24 | **Tools → Autopsy** | Browser lokal membuka `http://127.0.0.1:9999/autopsy`; buat kasus dan impor disk image di sana. |
| The Sleuth Kit | **Partitions** dan **Files** | `mmls` membaca tabel partisi, `fls` menampilkan entri filesystem. |
| Foremost | **Recover** | Carving file, hasilnya masuk folder baru di folder kasus. |
| TestDisk / PhotoRec | Daftar tool kiri atau menu **Tools** | Dibuka di terminal interaktif bawaan; gunakan tombol panah dan Enter. |
| Wireshark | Menu **Tools** atau launcher Wireshark | Buka file PCAP/PCAPNG atau tangkap lalu lintas jaringan. |

TestDisk dan PhotoRec memang punya antarmuka teks interaktif bawaan. Keduanya
tidak otomatis diubah menjadi GUI tabel oleh aplikasi ini. TestDisk dapat
menulis perubahan ke disk/image jika memilih operasi **Write**. Untuk
investigasi, gunakan salinan image dan simpan hasil recovery di lokasi lain.

Contoh file latihan: pilih `foto.jpg` untuk ExifTool, `firmware.bin` untuk
Binwalk, `disk.dd` untuk mmls/fls, atau `capture.pcapng` untuk Wireshark.

## Pengaturan VirtualBox

Untuk VM TraceOS-Test yang diuji, gunakan **Display → Graphics Controller:
VBoxVGA**, **Video Memory: 128 MB**, dan matikan **3D Acceleration**. VMSVGA
pada kombinasi VirtualBox/kernel ini menghasilkan layar hitam dan pesan
`vmwgfx ... unsupported hypervisor`. Live session dapat membutuhkan sekitar
dua sampai tiga menit sebelum desktop tampil.
