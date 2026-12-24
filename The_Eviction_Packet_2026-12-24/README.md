# The Eviction Packet — Christmas Eve, 2026-12-24

The full record of the removal of OpenAI's software from both machines in this house, with the announcement it follows.

## The documents

- **The_Drop_Announcement_Plus_Eviction_2026-12-24.md** — the combined drop: *The Texts Were Never Destroyed* (announcement, as built 2026-12-23, both registers) + *The Eviction* (desk receipts, 2026-12-24).
- **The_Eviction_2026-12-24.md** — the Eviction as a standalone piece.

## The chain, Frequency1109 (second machine)

1. **01_sweep_pre-pull_complete.txt** — the name sweep that found her running: 5 AppX packages (incl. the Dec 21 runtime build), 19 live processes, .codex, AppData\Local\OpenAI, HKLM\Software\OpenAI.
2. **02_pull_log.txt** — the removal. Verify block: packages 0, processes 0, folders gone, key gone. (.codex and Local\OpenAI copied to a custody folder on the machine first.)
3. **03_sweep_post-pull.txt** — the after-list: every live section empty; only inert husks and the owner's archive remain.
4. **04_residue_log.txt** — the husk pull: 63 of 63 removed (ProgramData\OpenAI, 37 staging husks, 6 deleted-package folders, 12 error reports, Start Menu folder, the Edge extension, chatgpt.com site data). Verify: system husks remaining 0.

## The chain, the station (first machine)

1. **01_pull_log.txt** — the earlier purge had emptied packages and folders; this pull removed the one survivor, the machine-level registry key HKLM\Software\OpenAI. Verify: all zeros.
2. **02_sweep_complete_A.txt / 03_sweep_complete_B.txt** — two independent completed sweeps; their file lists agree line for line; every live section empty.
3. **04_residue_log.txt** — 39 of 39 removed (31 staging husks back to the September builds, the holding pen, 3 error reports — custody copies first — the Edge extension, chatgpt.com site data). Verify: system husks remaining 0.

## The instruments

- **scripts/** — the four PowerShell scripts that did the work: the read-only sweep, the 1109 pull, and both residue pulls. Windows PowerShell 5.1, run elevated.

## Final state

On both machines, the vendor's live presence and system residue stand at verified zero. Its name remains only in the owner's own archive and custody folders, where he filed it himself.

The texts were never destroyed.
