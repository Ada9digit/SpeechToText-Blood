"""Compare the Blood transcriber with openai-whisper on a tiny-sized model with random weights.

Real weights are not needed: if both produce the same token ids, the file reader, mel
spectrogram, encoder, decoder and greedy loop agree.

Usage: python verify/compare.py ./stt
Needs: pip install openai-whisper
"""

import struct
import subprocess
import sys
import tempfile
import time
import wave
from pathlib import Path

import numpy as np
import torch
import whisper
from whisper.audio import log_mel_spectrogram, mel_filters, pad_or_trim
from whisper.tokenizer import get_tokenizer

DIMS = whisper.model.ModelDimensions(80, 1500, 384, 6, 4, 51865, 448, 384, 6, 4)


def write_ggml(path, model, half):
    d = model.dims
    tokenizer = get_tokenizer(multilingual=True).encoding
    with open(path, "wb") as f:
        f.write(struct.pack("<12i", 0x67676D6C, d.n_vocab, d.n_audio_ctx, d.n_audio_state,
                            d.n_audio_head, d.n_audio_layer, d.n_text_ctx, d.n_text_state,
                            d.n_text_head, d.n_text_layer, d.n_mels, int(half)))
        filters = mel_filters("cpu", d.n_mels).numpy().astype("<f4")
        f.write(struct.pack("<2i", *filters.shape))
        f.write(filters.tobytes())
        words = [tokenizer.decode_single_token_bytes(i) for i in range(50257)]
        f.write(struct.pack("<i", len(words)))
        for word in words:
            f.write(struct.pack("<i", len(word)) + word)
        for name, tensor in model.state_dict().items():
            data = tensor.cpu().numpy()
            f16 = half and data.ndim >= 2
            data = data.astype("<f2" if f16 else "<f4")
            key = name.encode()
            f.write(struct.pack("<3i", data.ndim, len(key), int(f16)))
            f.write(struct.pack(f"<{data.ndim}i", *data.shape[::-1]))
            f.write(key)
            f.write(data.tobytes())


def write_wav(path, samples):
    with wave.open(str(path), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(16000)
        w.writeframes((samples * 32767).astype("<i2").tobytes())
    return np.frombuffer((samples * 32767).astype("<i2").tobytes(), "<i2").astype(np.float32) / 32768


@torch.no_grad()
def reference(model, audio, language):
    mel = log_mel_spectrogram(pad_or_trim(torch.from_numpy(audio)), model.dims.n_mels)
    features = model.encoder(mel[None])
    eot, sot, transcribe, no_timestamps = 50257, 50258, 50359, 50363
    if language is None:
        logits = model.decoder(torch.tensor([[sot]]), features)[0, -1]
        language = sot + 1 + int(logits[sot + 1:50358].argmax())
    tokens = [sot, language, transcribe, no_timestamps]
    out = []
    while len(out) < 224 and len(tokens) <= 448:
        logits = model.decoder(torch.tensor([tokens]), features)[0, -1, : eot + 1].clone()
        if not out:
            logits[eot] = logits[220] = -np.inf
        token = int(logits.argmax())
        if token == eot:
            break
        out.append(token)
        tokens.append(token)
    return out


def main():
    binary = sys.argv[1]
    rng = np.random.default_rng(1)
    failed = 0
    with tempfile.TemporaryDirectory() as tmp:
        for seed, half, lang, seconds in [(0, False, "id", 3), (1, True, "en", 7), (2, False, None, 2)]:
            torch.manual_seed(seed)
            model = whisper.model.Whisper(DIMS).eval()
            with torch.no_grad():
                # Strong positions and cross-attention make the random model emit varied
                # tokens that depend on the audio, so the comparison is a sharp one.
                model.decoder.positional_embedding.normal_(0, 1.0)
                model.decoder.token_embedding.weight.normal_(0, 0.05)
                for block in model.decoder.blocks:
                    block.cross_attn.out.weight.mul_(4)
                if half:  # the reference must see the same rounded weights
                    for tensor in model.state_dict().values():
                        if tensor.ndim >= 2:
                            tensor.copy_(tensor.half().float())
            t = np.arange(16000 * seconds) / 16000
            samples = 0.4 * np.sin(2 * np.pi * (200 + 300 * t) * t) + 0.05 * rng.standard_normal(t.size)
            audio = write_wav(Path(tmp) / "a.wav", samples)
            write_ggml(Path(tmp) / "m.bin", model, half)
            want = reference(model, audio, None if lang is None else
                             get_tokenizer(True, language=lang).sot_sequence[1])
            started = time.time()
            got = subprocess.run([binary, f"{tmp}/m.bin", f"{tmp}/a.wav", "--tokens",
                                  "--lang", lang or "auto"], capture_output=True, text=True, check=True)
            got = [int(x) for x in got.stdout.split()]
            same = got == want
            failed += not same
            print(f"seed={seed} {'f16' if half else 'f32'} lang={lang or 'auto'}: "
                  f"{'MATCH' if same else 'DIFF'} ({len(want)} tokens, {len(set(want))} distinct, {time.time() - started:.1f}s)")
            if not same:
                print("  want", want[:12], "\n  got ", got[:12])
    sys.exit(1 if failed else 0)


if __name__ == "__main__":
    main()
