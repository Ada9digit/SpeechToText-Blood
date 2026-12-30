"""16 kHz mono 16-bit WAV to MP3, for the CI check of non-WAV input. Needs: pip install lameenc"""

import sys
import wave

import lameenc

with wave.open(sys.argv[1], "rb") as w:
    pcm = w.readframes(w.getnframes())
enc = lameenc.Encoder()
enc.set_bit_rate(64)
enc.set_in_sample_rate(16000)
enc.set_channels(1)
with open(sys.argv[2], "wb") as f:
    f.write(enc.encode(pcm) + enc.flush())
