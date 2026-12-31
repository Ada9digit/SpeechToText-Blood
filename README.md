# SpeechToText-Blood

Ubah ucapan di file audio atau video menjadi teks, **di komputer Anda sendiri**: tidak ada yang diunggah.
Ditulis dalam [Blood](https://github.com/anomalyco/blood); model [Whisper](https://github.com/openai/whisper)
dijalankan langsung oleh kode di repo ini, tanpa Python dan tanpa library AI tambahan.

<p align="center"><img src="docs/ui-idle.png" width="420" alt="Jendela SpeechToText-Blood: pilih file, bahasa, dan model"></p>

**Isi:** [Pasang](#pasang) · [Cara pakai](#cara-pakai) · [Memilih model](#memilih-model) · [Baris perintah](#baris-perintah) · [Kalau ada masalah](#kalau-ada-masalah) · [Privasi](#privasi) · [Batasan](#batasan) · [Untuk pengembang](#untuk-pengembang)

## Pasang

**Windows** 10/11 64-bit. Buka **Command Prompt** (Win+R, ketik `cmd`), lalu tempel satu baris ini.
Ia membuat folder `SpeechToText-Blood` di folder pengguna, mengunduh program dan model `tiny` (sekitar
75 MB), lalu membuka jendelanya. Tidak perlu Git, compiler, atau hak administrator.

```cmd
mkdir "%USERPROFILE%\SpeechToText-Blood" & cd /d "%USERPROFILE%\SpeechToText-Blood" & curl.exe -f -L -O https://raw.githubusercontent.com/Ada9digit/SpeechToText-Blood/main/dist/stt-gui.exe & curl.exe -f -L -O https://raw.githubusercontent.com/Ada9digit/SpeechToText-Blood/main/dist/stt.exe & curl.exe -f -L -C - --retry 10 --retry-all-errors -O https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-tiny.bin && start "" stt-gui.exe
```

Kalau unduhan model terputus, jalankan baris yang sama lagi: unduhan dilanjutkan.
Berikutnya cukup klik dua kali `stt-gui.exe` di folder itu. File audio atau video juga bisa diseret ke atasnya.
Untuk memperbarui, tekan **Periksa pembaruan** di jendela (atau `stt.exe update`), lalu buka lagi. Model yang lebih akurat diunduh dari dalam jendela.
`stt.exe` (untuk terminal) dan `stt-gui.exe` dibuat oleh GitHub Actions; checksum-nya ada di `dist/`.
Kalau muncul pesan `VCRUNTIME140.dll` tidak ada: `winget install -e --id Microsoft.VCRedist.2015+.x64`.

Membangun sendiri di Windows (opsional, butuh `git` dan `winget`): `git clone`, lalu `install.cmd`.
Skrip itu memasang Clang, Visual Studio Build Tools (beberapa GB, minta izin administrator) dan
Blood 0.0.26. Blood di Windows masih eksperimental.

**Linux** (x86-64 atau arm64) dan **macOS** Apple Silicon:

```sh
git clone https://github.com/Ada9digit/SpeechToText-Blood && cd SpeechToText-Blood
sh install.sh
```

Skrip memasang Clang dan Blood 0.0.26 bila belum ada, membangun program, lalu mengunduh model `tiny`.
Model lain: `sh install.sh small` atau `install.cmd base`. Tanpa unduh model: tambahkan `nomodel`.

## Cara pakai

1. **Pilih file** dengan tombol **Pilih...**, tempel lokasinya, atau seret file ke atas `stt-gui.exe`.
2. **Bahasa ucapan:** Indonesia, Inggris, atau Otomatis. Memilih bahasanya lebih aman daripada Otomatis.
3. **Hasil:** sesuai ucapan, atau diterjemahkan ke Inggris.
4. **Model:** klik **Unduh base** atau **Unduh small** bila belum ada. Model paling akurat yang tersedia dipilih saat dibuka.
5. Klik **Transkripsikan**. Selesai, tekan **Salin** atau **Simpan .txt** (disimpan di sebelah file asli, tidak menimpa file lama).

Selama proses berjalan ada tombol **Batal**. **Periksa pembaruan** ada di kiri bawah, **Tutup** di kanan bawah.

## Memilih model

| Model | Unduhan | Waktu uji | Hasil uji bahasa Indonesia |
|---|---|---|---|
| `tiny` | sekitar 75 MB | 8 detik | Bisa dipahami, cukup banyak kata salah |
| `base` | sekitar 148 MB | 10 detik | Lebih rapi, masih ada beberapa kata salah |
| `small` | sekitar 488 MB | 32 detik | Hampir tanpa salah. **Disarankan** |

Diukur pada komputer uji Windows 4 core dengan satu paragraf (sekitar 70 kata) yang dibacakan suara
komputer (Google TTS). Rekaman orang sungguhan, apalagi yang berisik atau jauh dari mikrofon, hasilnya
lebih rendah, dan komputer lain bisa lebih cepat atau lebih lambat.

File `ggml-medium.bin` yang Anda taruh sendiri di folder program juga muncul sebagai pilihan.

## Agar hasilnya bagus

- Rekam dekat mikrofon, di tempat tenang, satu orang bicara pada satu waktu.
- Pakai `small` untuk bahasa Indonesia bila sempat menunggu.
- Program melewati bagian yang benar-benar hening, memotong rekaman panjang di bagian paling sepi, dan
  mengulang bagian yang mulai berputar ("ini, ini, ini"). Ini mengurangi pengulangan, tetapi tidak
  menjamin model tidak pernah salah dengar.

## Baris perintah

```bat
stt.exe ggml-small.bin rekaman.mp3 --lang id
```

Di Linux dan macOS: `./stt ggml-small.bin rekaman.wav --lang id`

| Perintah atau opsi | Arti |
|---|---|
| `--lang id`, `--lang en`, ... | Bahasa ucapan. Bawaan: `auto`. |
| `--translate` | Terjemahkan ke bahasa Inggris. |
| `--tokens` | Cetak id token dari decoder dasar, untuk pengujian. |
| `stt gui [FILE]` | Buka jendela. |
| `stt update` | Periksa dan pasang versi baru (Windows). |

## Format file

WAV, MP3, M4A, AAC, OGG/Opus (pesan suara), FLAC, WMA, AMR, 3GP, atau video (MP4, MKV, MOV, WEBM).
WAV dibaca langsung; yang lain diubah dulu oleh FFmpeg. Di Windows, kalau FFmpeg belum ada (dan belum
diunduh AnimeUp), program mengunduhnya sekali (85 MB) ke folder `ffmpeg`. Di Linux dan macOS pasang
`ffmpeg` sendiri.

## Kalau ada masalah

| Masalah | Yang dilakukan |
|---|---|
| Banyak kata salah | Pakai `small`, pilih bahasanya, periksa kejernihan rekaman |
| "Belum ada file model" atau tombol model bertuliskan Unduh | Klik tombolnya untuk mengunduh |
| Unduhan model atau FFmpeg terputus | Klik lagi: dilanjutkan dari yang sudah ada |
| "the model file is damaged" | Hapus file `ggml-*.bin` itu lalu unduh lagi |
| `VCRUNTIME140.dll` tidak ada | `winget install -e --id Microsoft.VCRedist.2015+.x64` |
| Pembaruan gagal | Periksa internet. Program lama tidak diganti kalau checksum tidak cocok |

## Privasi

Transkripsi berjalan di komputer Anda. Internet hanya dipakai untuk mengunduh program, model, FFmpeg,
dan memeriksa pembaruan.

## Hapus

Tutup program, lalu hapus folder `%USERPROFILE%\SpeechToText-Blood`.

## Batasan

- Belum ada beam search dan timestamp, jadi tidak bisa membuat subtitle.
- Hanya teks dalam huruf; pembicara tidak dibedakan.
- Resampling WAV memakai interpolasi linear tanpa filter anti-alias. Rekaman 16 kHz paling akurat.
- Hanya model ggml f32 dan f16, bukan yang terkuantisasi.
- Blood masih pre-alpha; repo ini dibuat dengan Blood `0.0.26`.

## Untuk pengembang

| File | Isi |
|---|---|
| `ggml.blood` | Pembaca file model |
| `wav.blood` | Pembaca WAV dan resampling |
| `audio.blood` | Format lain lewat FFmpeg |
| `mel.blood` | Log-mel spectrogram |
| `tensor.blood` | Operasi matriks, paralel per baris |
| `net.blood` | Encoder dan decoder Whisper |
| `transcribe.blood` | Decoding dan token bahasa |
| `main.blood` | Perintah baris |
| `clean.blood` | Pencegah pengulangan, bagian hening, titik potong |
| `model_fetch.blood` | Unduhan model |
| `gui.blood` | Jendela (Material 3 Expressive) |
| `updater.blood` | Pembaruan dari GitHub |

### Uji

```sh
blood test
pip install openai-whisper
blood build -o stt && python verify/compare.py ./stt
```

Uji terakhir membandingkan token dengan `openai-whisper` pada model seukuran `tiny` berbobot acak
(`--tokens`, tanpa pencegah pengulangan); hasilnya harus sama persis.
