import wave
import struct
#this is a simple script to convert a text file containing audio samples into a WAV file
SAMPLE_RATE = 48000

with open("audio.txt", "r") as f:
    samples = [int(line.strip()) for line in f if line.strip()]

with wave.open("output.wav", "w") as wav_file:
    wav_file.setnchannels(1)      # Mono
    wav_file.setsampwidth(2)      # 16-bit (2 bytes)
    wav_file.setframerate(SAMPLE_RATE)
    
    # Clamp to 16-bit signed range and pack as little-endian shorts
    packed = bytearray()
    for s in samples:
        s = max(-32768, min(32767, s))
        packed.extend(struct.pack("<h", s))
    wav_file.writeframes(packed)

print(f"Saved output.wav ({len(samples) / SAMPLE_RATE:.2f}s)")
