# Upstream License Attribution & Repository Licensing (`v1.0.0`)

No upstream source archives, git repositories, or compiled `.olean` binaries are redistributed in this repository. However, the two unified-diff patch files under `patches/` contain surrounding diff-hunk context lines derived from two open-source December 2026 Lean 4.34.1 developments. Full copyright, mathematical credit, and license notices for those upstream works are preserved below alongside the licenses governing original files authored for this audit.

---

## 1. Original Contributions in This Repository (`Scuba Research Collective`)

**Author:** Timothy Herbin (*Scuba Research Collective*, ORCID [`https://orcid.org/0009-0003-3707-1216`](https://orcid.org/0009-0003-3707-1216))  
**Copyright:** Copyright (c) 2026 Timothy Herbin / Scuba Research Collective (`https://scubaresearchcollective.com`)

- **Original Lean 4.34.1 Companion, Bridge, and Axiom-Audit Modules (`lean/*.lean`) & Verification Scripts (`scripts/*`):**  
  Dual-licensed under the **MIT License** and the **Apache License, Version 2.0** (see [`LICENSE`](LICENSE) for the full Apache-2.0 text and Section 3 below for the full MIT License text), at the recipient's option, ensuring seamless compatibility with both Apache-2.0 (`anthropics/formal-math`) and MIT (`alpoge-anon-claude`) upstream trees.
- **Technical Engineering Note (`paper/formal_lean4_audit_engineering_note.tex`, `paper/formal_lean4_audit_engineering_note.pdf`) & Documentation (`README.md`):**  
  Licensed under the **Creative Commons Attribution 4.0 International License (`CC-BY-4.0`)** (and code listings therein additionally available under the **MIT License**).

---

## 2. Upstream Attribution: `anthropics/formal-math` (`Apache-2.0`)

- **Affected Patch Overlay:** [`patches/anthropics_formal_math_lattices_p01_tightening.patch`](patches/anthropics_formal_math_lattices_p01_tightening.patch)
- **Upstream Repository:** [`https://github.com/anthropics/formal-math`](https://github.com/anthropics/formal-math) (`lattices/`, pinned commit `6bb031d7ecd6f25331359cd20e5d4333f389da9b`; initial `lattices/` merge commit `487d55985d80f85f6b749248c513ec43eae38336`)
- **Upstream Copyright & License:** Copyright Anthropic. Licensed under the **Apache License, Version 2.0**.
- **Notice:** Unmodified diff-context lines in `patches/anthropics_formal_math_lattices_p01_tightening.patch` originate from `anthropics/formal-math` under the Apache License, Version 2.0 (full license text included in [`LICENSE`](LICENSE)). Under Apache-2.0 Section 4(b), all files modified when applying that patch carry prominent modification notices and additions authored for this audit.

---

## 3. Upstream Attribution: MIT `project-11` / `alpoge-anon-claude` (`MIT License`)

- **Affected Patch Overlay:** [`patches/p11_r5_carry_pump_tightening.patch`](patches/p11_r5_carry_pump_tightening.patch)
- **Upstream Repository:** [`https://github.com/AndrewVSutherland/alpoge-anon-claude`](https://github.com/AndrewVSutherland/alpoge-anon-claude) (`project-11/src`, pinned commit `d4095ece07abc1a29b3b774a14932f72dc158b13`; alternate mirror commit `91ea0fd9`)
- **Upstream Authors:** Levent Alpöge, Anonymous, and Claude (public archival distribution by Andrew V. Sutherland).
- **Upstream License:** **MIT License** (preserved verbatim below for all diff-context lines in `patches/p11_r5_carry_pump_tightening.patch` and for MIT-licensed original scripts and code in this repository):

```text
MIT License

Copyright (c) 2026 Levent Alpöge, Anonymous, Claude, and Andrew V. Sutherland
Copyright (c) 2026 Timothy Herbin / Scuba Research Collective

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```
