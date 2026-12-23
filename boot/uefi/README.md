# UEFI boot

- 海力士盘 ESP（S:）: Windows 11 BCD; entries: Win11, Win10, Win8.1, Windows 7 (CSM).
- 西数盘 ESP（I:）: Win7 BCD; `bootmgfw.efi` 811,520 B (11.1.7601.27515, NotSigned) replaced from Win11 original (backup .bak); user reports no-CSM works — 用户确认 12-23：CSM 关启动就是 I: 的魔改 EFI，不是 UefiSeven。归档见 `boot/efi/win7-esp/`。
- 细节见 `docs/bios-uefi-csm.md`。
