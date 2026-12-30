"""Puts a random-weight ggml-tiny.bin and a 75 s tone in the folder given, for window screenshots."""

import sys
from pathlib import Path

import numpy as np
import torch
import whisper

from compare import DIMS, write_ggml, write_wav

out = Path(sys.argv[1])
torch.manual_seed(0)
write_ggml(out / "ggml-tiny.bin", whisper.model.Whisper(DIMS).eval(), False)
t = np.arange(16000 * 75) / 16000
write_wav(out / "rekaman.wav", 0.4 * np.sin(2 * np.pi * 440 * t))
