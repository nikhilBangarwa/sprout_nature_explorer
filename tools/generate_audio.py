"""Generate short preschool-friendly pop and celebration MP3 assets."""

import math
import struct
import wave
from io import BytesIO
from pathlib import Path

import lameenc

SAMPLE_RATE = 44100
OUTPUT_DIR = Path(__file__).resolve().parent.parent / "assets" / "audio"


def _encode_mp3(pcm_samples: list[int]) -> bytes:
    encoder = lameenc.Encoder()
    encoder.set_bit_rate(128)
    encoder.set_in_sample_rate(SAMPLE_RATE)
    encoder.set_channels(1)
    encoder.set_quality(2)

    pcm_bytes = struct.pack(f"<{len(pcm_samples)}h", *pcm_samples)
    mp3_data = encoder.encode(pcm_bytes)
    mp3_data += encoder.flush()
    return mp3_data


def _pop_samples() -> list[int]:
  """Short percussive pop with quick decay."""
  duration_s = 0.18
  count = int(SAMPLE_RATE * duration_s)
  samples: list[int] = []
  for i in range(count):
    t = i / SAMPLE_RATE
    envelope = math.exp(-t * 28)
    tone = math.sin(2 * math.pi * 520 * t) * 0.55
    noise = math.sin(2 * math.pi * (1800 + 400 * math.sin(t * 80)) * t) * 0.25
    value = int(32767 * envelope * (tone + noise))
    samples.append(max(-32767, min(32767, value)))
  return samples


def _celebration_samples() -> list[int]:
  """Gentle ascending chime for challenge completion."""
  notes = [523.25, 659.25, 783.99, 1046.50]  # C5, E5, G5, C6
  note_duration = 0.22
  gap = 0.04
  samples: list[int] = []

  for freq in notes:
    note_count = int(SAMPLE_RATE * note_duration)
    for i in range(note_count):
      t = i / SAMPLE_RATE
      envelope = math.exp(-t * 6) * (1 - math.exp(-t * 40))
      value = int(32767 * 0.45 * envelope * math.sin(2 * math.pi * freq * t))
      samples.append(max(-32767, min(32767, value)))
    silence_count = int(SAMPLE_RATE * gap)
    samples.extend([0] * silence_count)

  return samples


def main() -> None:
  OUTPUT_DIR.mkdir(parents=True, exist_ok=True)

  pop_path = OUTPUT_DIR / "pop.mp3"
  celebration_path = OUTPUT_DIR / "celebration.mp3"

  pop_mp3 = _encode_mp3(_pop_samples())
  celebration_mp3 = _encode_mp3(_celebration_samples())

  pop_path.write_bytes(pop_mp3)
  celebration_path.write_bytes(celebration_mp3)

  print(f"Wrote {pop_path} ({len(pop_mp3)} bytes)")
  print(f"Wrote {celebration_path} ({len(celebration_mp3)} bytes)")


if __name__ == "__main__":
  main()
