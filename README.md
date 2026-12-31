# SpeechToText-Blood

Speech-to-text yang ditulis sepenuhnya dalam [Blood](https://github.com/anomalyco/blood). Model
[Whisper](https://github.com/openai/whisper) dijalankan langsung oleh kode di repo ini: tanpa C,
tanpa FFI, tanpa Python, tanpa library tambahan.

## Status

- Keluaran token **sama persis** dengan `openai-whisper` pada model seukuran `tiny` berbobot acak
  (bahasa tetap, deteksi otomatis, bobot f32 dan f16). Lihat `verify/compare.py`.
- **Belum diuji dengan model asli dan suara sungguhan.**
- Blood masih pre-alpha. Repo ini dibuat dengan Blood `0.0.26`; versi lain bisa saja tidak cocok.

<p>
  <img src="docs/ui-idle.png" width="360" alt="Jendela SpeechToText-Blood: pilih file audio, bahasa, dan model">
  <img src="docs/ui-running.png" width="360" alt="Jendela SpeechToText-Blood saat menranskripsi">
</p>

## Pasang

**Windows** 10/11 64-bit. Buka **Command Prompt** (Win+R, ketik `cmd`), lalu tempel satu baris ini.
Ia membuat folder `SpeechToText-Blood` di folder pengguna, mengunduh program dan model `tiny` (sekitar
75 MB), lalu membuka jendelanya. Tidak perlu Git, compiler, atau hak administrator.

```cmd
mkdir "%USERPROFILE%\SpeechToText-Blood" & cd /d "%USERPROFILE%\SpeechToText-Blood" & curl.exe -f -L -O https://raw.githubusercontent.com/Ada9digit/SpeechToText-Blood/main/dist/stt-gui.exe & curl.exe -f -L -O https://raw.githubusercontent.com/Ada9digit/SpeechToText-Blood/main/dist/stt.exe & curl.exe -f -L -C - --retry 10 --retry-all-errors -O https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-tiny.bin && start "" stt-gui.exe
```

Kalau unduhan model terputus, jalankan baris yang sama lagi: unduhan dilanjutkan.
Berikutnya cukup klik dua kali `stt-gui.exe` di folder itu. File audio atau video juga bisa diseret ke atasnya.
Untuk memperbarui, tekan **Periksa pembaruan** di jendela (atau `stt.exe update`), lalu buka lagi. Model lain (`ggml-base.bin`,
`ggml-small.bin`) yang ditaruh di folder yang sama muncul sebagai pilihan.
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

## Pakai

```bat
stt.exe ggml-tiny.bin rekaman.mp3 --lang id
```

Di Linux dan macOS: `./stt ggml-tiny.bin rekaman.wav --lang id`

| Opsi | Arti |
|---|---|
| `--lang id`, `--lang en`, ... | Bahasa ucapan. Bawaan: `auto` (deteksi otomatis). |
| `--translate` | Terjemahkan ke bahasa Inggris. |
| `--tokens` | Cetak id token, bukan teks. |

File bisa berupa WAV, MP3, M4A, OGG/Opus (pesan suara), FLAC, atau video (MP4, MKV). WAV dibaca
langsung; format lain diubah dulu oleh FFmpeg. Di Windows, kalau FFmpeg belum ada (dan belum pernah
diunduh AnimeUp), program mengunduhnya sekali (85 MB) ke folder `ffmpeg` di sebelahnya. Di Linux
dan macOS pasang `ffmpeg` sendiri.

## Batasan

- Decoding greedy, tanpa beam search, timestamp, atau fallback temperature.
- Audio panjang dipotong per 30 detik, jadi kata di batas potongan bisa rusak.
- Resampling memakai interpolasi linear tanpa filter anti-alias. Rekaman 16 kHz paling akurat.
- Hanya model ggml f32 dan f16, bukan yang terkuantisasi.

## Susunan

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
| `gui.blood` | Jendela (Material 3 Expressive) |
| `updater.blood` | Pembaruan dari GitHub |

## Uji

```sh
blood test
pip install openai-whisper
blood build -o stt && python verify/compare.py ./stt
```
