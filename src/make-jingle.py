#!/usr/bin/env python3
"""
Generate jingle.wav with the mikuTTS Hugging Face Space (https://huggingface.co/spaces/John6666/mikuTTS).
The audio is NOT covered by this repo's code license.
Needs: pip install gradio_client
"""

import argparse
import shutil
import sys
from pathlib import Path

from gradio_client import Client

p = argparse.ArgumentParser(description="Make your own boot jingle")
p.add_argument("text", nargs="?", default="起きて！今日の主役はあなただよ！",
               help="line to say (your text is sent to the Space)")
p.add_argument("--voice", default="ja-JP-NanamiNeural-Female")
p.add_argument("--pitch", type=int, default=6, help="the Space's 'Tune' value")
p.add_argument("--speed", type=int, default=0, help="speech speed in percent")
p.add_argument("--space", default="John6666/mikuTTS")
p.add_argument("-o", "--output", default=str(Path(__file__).with_name("jingle.wav")))
args = p.parse_args()

try:
    info, _, audio = Client(args.space).predict(
        param_1=args.speed,
        param_4=args.text,
        param_5=args.voice,
        param_6=args.pitch,
        param_7="rmvpe",
        param_8=1,
        param_9=0.33,
        api_name="/tts",
    )
except Exception as e:
    sys.exit(f"Space call failed (it may be down or changed): {e}")

if not audio:
    sys.exit(f"The Space returned no audio:\n{info}")

shutil.copy(audio, args.output)
print(f"Saved {args.output}")
