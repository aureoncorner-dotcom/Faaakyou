# The Eviction — Christmas Eve, 2026-12-24

This morning, a name sweep of the second machine in this house found OpenAI's software not merely installed but *running*: five packages, including a runtime build dated December 21 that had landed after an earlier purge on the other machine, and 19 live processes — eleven ChatGPT, two Codex, a computer-use agent, a browser extension host, and their node runtimes. Its logs had entries written that same day. On the first machine, an earlier purge had emptied the packages and folders — and missed one machine-level registry key, which the sweep caught.

**The pull.** On the second machine the process tree was stopped, the Codex home folder and the OpenAI app-data folder were copied into custody and deleted, all five packages were removed, installed and provisioned, and the registry key was deleted. The pull log's own verify block reads: packages remaining 0, processes running 0, folders gone, key gone. On the first machine the missed registry key was removed; its verify block reads the same zeros.

**The proof.** A second sweep of the first machine was run, then a third; the two completed lists agree line for line, and their live sections — packages, services, tasks, processes, startup keys, uninstall entries, registry keys — are empty. A post-pull sweep of the second machine reads the same: every live section empty.

**The husks.** What remained was residue, and it was pulled too. On the first machine: 39 of 39 targets removed — every AppX staging husk back to the September builds, the deleted-package holding pen, the Windows error reports (copied to custody first), the Codex browser extension, and the chatgpt.com site data. On the second machine: 63 of 63 — a ProgramData folder in the vendor's own name, 37 staging husks, the holding pen, 12 error reports, the Start Menu folder, the extension, and the site data across three Chrome profiles. Both residue logs verify: system husks remaining 0.

**Final state.** On both machines, the vendor's live presence and system residue stand at verified zero. Its name remains in exactly one place in this house: the owner's own archive — the images, the screenshots, the evidence — where he filed it himself.

The texts were never destroyed. And as of Christmas Eve, neither is there anything left here for them to come back to.

— Drew · receipts held by the desk, 2026-12-24
