# blood-stt

Speech-to-text yang ditulis sepenuhnya dalam [Blood](https://github.com/anomalyco/blood). Model
[Whisper](https://github.com/openai/whisper) dijalankan langsung oleh kode di repo ini: tanpa C,
tanpa FFI, tanpa Python, tanpa library tambahan.

## Status

- Keluaran token **sama persis** dengan `openai-whisper` pada model seukuran `tiny` berbobot acak
  (bahasa tetap, deteksi otomatis, bobot f32 dan f16). Lihat `verify/compare.py`.
- **Belum diuji dengan model asli dan suara sungguhan.**
- Blood masih pre-alpha. Repo ini dibuat dengan Blood `0.0.26`; versi lain bisa saja tidak cocok.

## Pasang

Semua dipasang dari terminal. Skrip memasang Clang dan Blood 0.0.26 bila belum ada, membangun
program, lalu mengunduh model `tiny`.

**Windows** (64-bit, Command Prompt, butuh `git` dan `winget`):

```bat
git clone https://github.com/Ada9digit/blood-stt
cd blood-stt
install.cmd
```

Di Windows skrip juga memasang Visual Studio Build Tools (C++), ukurannya beberapa GB dan Windows
akan meminta izin administrator. Installer resmi Blood dijalankan lewat PowerShell dengan
`-ExecutionPolicy Bypass`, hanya untuk proses itu. Blood di Windows masih eksperimental.

**Linux** (x86-64 atau arm64) dan **macOS** Apple Silicon:

```sh
git clone https://github.com/Ada9digit/blood-stt && cd blood-stt
sh install.sh
```

Model lain: `install.cmd base` atau `sh install.sh small`. Tanpa unduh model: tambahkan `nomodel`.

## Pakai

```bat
stt.exe ggml-tiny.bin rekaman.wav --lang id
```

Di Linux dan macOS: `./stt ggml-tiny.bin rekaman.wav --lang id`

| Opsi | Arti |
|---|---|
| `--lang id`, `--lang en`, ... | Bahasa ucapan. Bawaan: `auto` (deteksi otomatis). |
| `--translate` | Terjemahkan ke bahasa Inggris. |
| `--tokens` | Cetak id token, bukan teks. |

Audio harus WAV (PCM 16-bit atau float 32-bit). Berapa pun jumlah kanal dan sample rate akan
diubah ke mono 16 kHz. Untuk format lain:

```sh
ffmpeg -i masukan.m4a -ar 16000 -ac 1 rekaman.wav
```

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
| `mel.blood` | Log-mel spectrogram |
| `tensor.blood` | Operasi matriks, paralel per baris |
| `net.blood` | Encoder dan decoder Whisper |
| `transcribe.blood` | Decoding dan token bahasa |
| `main.blood` | Perintah baris |

## Uji

```sh
blood test
pip install openai-whisper
blood build -o stt && python verify/compare.py ./stt
```
