# miku-initramfs ♪

Audio ricing, but *early*: a tiny voice greets you while your system boots.

A mkinitcpio hook that plays a short WAV through ALSA on the initramfs.

## Supported initramfs

You need mkinitcpio with the BusyBox `udev` hook (not the `systemd` hook).

```sh
# Example of a compatible mkinitcpio config: 
HOOKS=(base udev autodetect microcode modconf kms keyboard consolefont block filesystems fsck)

# Example of an incompatible mkinitcpio config: 
HOOKS=(base systemd autodetect microcode modconf kms keyboard sd-vconsole block sd-encrypt filesystems fsck)
```

Dracut is **not supported** right now. I may or may not support it in the future.

## Requirements

- A sound card driven by `snd_hda_intel`
- `alsa-utils`
- Python (only to generate the jingle, you may also generate your own yourself if you want)

## Install

```sh
# 1. Make a jingle (or drop your own jingle.wav in this folder)
python -m venv .venv
.venv/bin/pip install gradio_client
.venv/bin/python make-jingle.py

# 2. Install the hook
sudo sh miku-alsa.sh
```

Then add `miku` to `HOOKS` in `/etc/mkinitcpio.conf`, **after `modconf`**, and rebuild:

```sh
sudo mkinitcpio -P
```

> ⚠️ This changes your initramfs. While the hook is made to continue even if it fails, keep a live USB around just in case, and read the output of **any errors** during regeneration before rebooting.
> The installer also overwrites any existing hook named `miku`, if it so happens that you do have one.

## Customize

- **Your own line:** `make-jingle.py "text"`, with `--voice`, `--pitch` and `--speed`
- **Your own audio:** `sudo sh miku-alsa.sh path/to/clip.wav`
- **Volume:** edit the `Master` percentage in `miku-alsa.sh` or in the `miku` hook (/etc/initcpio/hooks/miku)

Run the installer and `sudo mkinitcpio -P` again after **any** change. Keep clips short, since boot waits for them to finish.

## Troubleshooting

- **No sound:** boot without `quiet` parameter and look for `miku:` or `aplay` messages.
- **Firmware warnings while building:** usually harmless if they're just for hardware you don't have.

## Uninstall

Remove `miku` from `HOOKS`, then:

```sh
sudo sh miku-uninstaller.sh
sudo mkinitcpio -P
```

## License and credits

The **code** is [MIT licensed](LICENSE). **Audio is not included and not covered.**

`make-jingle.py` sends your text to the third-party [John6666/mikuTTS](https://huggingface.co/spaces/John6666/mikuTTS) space, which may change or go offline. Check the terms yourself before sharing any generated audio.

This is an unofficial fan project, not affiliated with or endorsed by Crypton Future Media. Hatsune Miku is © Crypton Future Media, INC.
