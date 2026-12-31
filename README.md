# Lean 4.34.1 Frontier Formal-Math Audit (`v1.0.0`): Unconditional Top-Level Witness Tightening and Transitive-Axiom Verification

**Offline `leanchecker --fresh` Kernel-Replay & Pinned Base-Cache Reverse-Cone Verification Receipts**

- **Author:** **Timothy Herbin** (*Scuba Research Collective* · ORCID: [`https://orcid.org/0009-0003-3707-1216`](https://orcid.org/0009-0003-3707-1216))
- **Technical & Research Contact:** [`research@scubaresearchcollective.com`](mailto:research@scubaresearchcollective.com) · **Commercial Audits:** [`information@scubaresearchcollective.com`](mailto:information@scubaresearchcollective.com) / [`https://scubaresearchcollective.com/services`](https://scubaresearchcollective.com/services)
- **Release & License Metadata:** `v1.0.0` · [`CITATION.cff`](CITATION.cff) · [`UPSTREAM_LICENSES.md`](UPSTREAM_LICENSES.md) · [`LICENSE`](LICENSE)

Independent formal-verification engineering note, unconditionally discharged top-level Lean 4.34.1 witness patches, statement-implication bridges, and **Offline `leanchecker --fresh` Kernel-Replay & Pinned Base-Cache Reverse-Cone Verification Receipts** auditing two December 2026 Lean 4.34.1 developments (both pinned to `leanprover/lean4:v4.34.1`, commit `5045d0056413266e57c625dcd7c365b10e377c52`, with sibling `leanchecker` and Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`). Across all verification passes, `-DwarningAsError=true` is enforced on all local audit, standalone, core statement/supplier, and bridge declarations while unmodified and auxiliary upstream reverse-cone modules retain upstream warning settings (`23` warnings across `16` unmodified Anthropic modules; `642` across `153` unmodified + `5` across `4` auxiliary MIT modules).

1. **Anthropic — [`anthropics/formal-math`](https://github.com/anthropics/formal-math) (`lattices/`, git commit `6bb031d7ecd6f25331359cd20e5d4333f389da9b`; reference `git archive --format=tar` SHA-256 `8927432fe803fe9fc21ea427fa62b5b4084ce24a9c5e004b1c46739083dbdacf`):** Machine-checked quantum word-RAM lattice algorithms and classical GapSVP PKE reductions (**`4,327` stock `.lean` files under `lattices/` (+ `1` local audit bridge module = `4,328` modules)**).
2. **Levent Alpöge, Anonymous, and Claude — Public MIT `project-11` Archive ([`AndrewVSutherland/alpoge-anon-claude`](https://github.com/AndrewVSutherland/alpoge-anon-claude), commit `d4095ece07abc1a29b3b774a14932f72dc158b13`; `3,435`-file `.lean` source manifest `receipts/mit_project11_stock_manifest.sha256` SHA-256 `81b9a5b633d3738f3076d5db208e8c39ed5e77eae53daef264a70852fae99359`; reference `original/Arithmetic_part11of14.tar.gz` SHA-256 `d2cef27a4339fd50c92153af5da89cd0a80a2a4b7ee61324eca3b7dd3fbc1d62`):** `3,435` stock Lean 4.34.1 files (`3,431` modules in the exported statement cone) formalizing effective Roth, Schmidt subspace, rational $abc$, Mordell plane-curve height bounds, and class-group torsion bounds.

> **Upstream Commit & Pre-Release Tag Context:** This audit pins `anthropics/formal-math` at main-branch commit `6bb031d7` (following the `lattices/` merge commit `487d5598` referenced in Issue `#70` and downstream mirrors) and `alpoge-anon-claude` at `d4095ece` (distributing the identical `Arithmetic_part11of14.tar.gz` archive `d2cef27a...` and `3,435`-file source manifest `81b9a5b6...` as alternate mirror commit `91ea0fd9`), while `v1.1.1` / `v1.1.2` inside `receipts/full_verify_calling_card_run.log` and `receipts/cold_build_and_audit_receipts.json` denote the preserved internal pre-release verification tags executed over byte-identical `.lean` proofs (`6/6`) and `.patch` overlays (`2/2`) for this **`v1.0.0`** initial public release.

Full credit for the mathematical results, underlying quantum and arithmetic algorithms, and primary Lean formalizations belongs to the upstream authors (and to A. Komissarov, [`anthropics/formal-math#70`](https://github.com/anthropics/formal-math/issues/70), for the prior $\mathrm{rank}^8 \to \mathrm{rank}^4$ step-bound tightening in `QL/Minimal/ToldDegree.lean:50`). Every sharpened proposition in this repository is **unconditionally discharged** as a kernel-checked top-level theorem (`0` `sorryAx`, standard axioms `[propext, Classical.choice, Quot.sound]`), replayed end-to-end under `leanchecker --fresh` (`rc = 0`), and formally proven to imply the verbatim upstream theorem statement.

---

## Summary of Unconditionally Discharged Top-Level Findings (`Lean 4.34.1`, `sorryAx = 0`)

All ratios in Tables 1A and 1B are **formalized failure-exponent denominator or threshold/exponent constant comparisons** between exported Lean theorem statements (not runtime, failure-probability, or practical cryptographic security claims). To keep program-preserving proof sharpenings distinct from compile-time parameter specializations, the two regimes are reported in separate tables:

### Table 1A — Unmodified-Program / Fixed-DAG Proof Constant Sharpenings

*(Same upstream quantum program, parameters, and proof DAG; tightens coarse intermediate proof bounds only.)*

| Upstream Target & Discharged Top-Level Theorem | Program / Proof Regime | Upstream Constant | Discharged Constant | Constant Ratio |
| :--- | :--- | :--- | :--- | ---: |
| `anthropics/formal-math`: `QL.Minimal.moduleLWE_exists_sharpened` (`Cases.lean`) | **Verbatim unmodified program** (`ExecutesSecretText`, $C = 5^{\mathrm{rank}}$) | Denom. $240\,\mathrm{rank}$ ($\mathrm{rank}\ge 4$); $480, 720$ ($\mathrm{rank}=2,3$) | Denom. $60\,\mathrm{rank}$ ($\mathrm{rank}\ge 4$); $214, 189$ ($\mathrm{rank}=2,3$) | **`4.00×`** ($2.24\times, 3.81\times$) |
| `anthropics/formal-math`: `QL.Minimal.moduleLWE_exists_sharpened` (`Cases.lean`) | **Verbatim unmodified program** (`ExecutesSecretText`, $C = 5^{\mathrm{rank}}$) | Modulus floor $11\,\mathrm{rank}\cdot\mathrm{noise}^2 n$ | $10\,\mathrm{rank}\cdot\mathrm{noise}^2 n + 1$ | **`1.10×`** (leading coeff.) |
| `anthropics/formal-math`: `MLDSALike.keyRecoveryInFamilies_unmodified_sharpened` (`Signing.lean`) | **Verbatim unmodified program** (`MLDSALike.ExecutesKeyText`, $\gamma_0=\tfrac{26}{25}, \eta=\tfrac{1}{100}$) | Denom. $k' = 2^{15} = 32,768$; degree $n \ge 2^{30}$ | Denom. $k' = 16,419$; degree $n \ge 2^{29}$ | **`1.996×` (`~2.00×`)** denom. (`2×` deg.) |
| MIT `project-11`: `Statements.EffectiveRothProved` (`w310549.w765667`) | Fixed-DAG carry-pump envelope (`3,431`-module cone) | Outer exp. coeff. $2^{64}$ in `rothExplicitThreshold` | Outer exp. coeff. $2^{56}$ (`leanchecker --fresh` `rc = 0`) | **`256×`** (outer exp.) |
| MIT `project-11`: `Statements.MordellPlaneCurvesProved` (`w363960.w765667`) | Fixed-DAG carry-pump envelope (`3,431`-module cone) | Height exp. coeff. $4 \times 10^{16}[K:\mathbb{Q}]$ | $433 \times 10^{13}[K:\mathbb{Q}]$ ($= 4.33 \times 10^{15}[K:\mathbb{Q}]$) | **`9.24×`** (exp. coeff.) |
| MIT `project-11`: `AbcInequalityRationals` / `EffectiveSubspace` / `ClassGroups` | Fixed-DAG carry-pump envelope (`3,431`-module cone) | $12n{+}90$; $3n{+}70$; $7(d{+}4)^4, (g{+}2)^{27}$ | $12n{+}85$; $3n{+}63$; $6(d{+}4)^4{+}12(d{+}4)^2{+}25, (g{+}2)^{25}$ | **All `5` roots** |

### Table 1B — Parameter-Retuned Formal Compiler Specializations (`k = 68`, `k = 284`, retuned `MLDSALike`)

*(Instantiates Anthropic's upstream `oracular_keyText` and `oracular_messageText` circuit compiler at retuned rational $(\gamma_0 = \tfrac{26}{25}, \varepsilon)$ tuples away from `Coefficients.lean`'s near-pole point $1271/1000$.)*

| Upstream Target & Discharged Top-Level Theorem | Formal Compiler Specialization | Upstream Constant | Discharged Constant | Constant Ratio |
| :--- | :--- | :--- | :--- | ---: |
| `anthropics/formal-math`: `MLKEMLike.keyRecoveryInFamilies_k68` (`Cases.lean`) | Upstream `oracular_keyText`, retuned $(\gamma_0=\tfrac{26}{25}, \varepsilon \in \{\tfrac{91}{200}, \tfrac{69}{250}\})$ | Denom. $k' = 2^{17} = 131,072$ ($n \ge 2^{29}$) | Denom. $k' = 68$ (`Meets` $\max(68,20,38)$) | **`1,927.5×`** |
| `anthropics/formal-math`: `MLKEMLike.messageRecoveryInFamilies_k284` (`Cases.lean`) | Upstream `oracular_messageText`, retuned $(\gamma_0=\tfrac{26}{25}, \varepsilon \in \{\tfrac{189}{500}, \tfrac{249}{1000}, \tfrac{21}{125}\})$ | Denom. $k' = 2^{19} = 524,288$ ($n \ge 2^{30}$) | Denom. $k' = 284$ ($\max(174,267,284)$) | **`1,846.1×`** |
| `anthropics/formal-math`: `MLDSALike.keyRecoveryInFamilies_sharpened` (`Signing.lean`) | Upstream `oracular_keyText`, retuned $(\gamma_0=\tfrac{26}{25}, \varepsilon \in \{\tfrac{17}{200}, \tfrac{1}{50}, \tfrac{21}{500}\})$ | Denom. $k' = 2^{15} = 32,768$; degree $n \ge 2^{30}$ | Denom. $k' = 2,985$ ($\max(228,2985,497)$); $n \ge 2^{29}$ | **`10.98×`** denom. (`2×` deg.) |

> **Scope Disclosure:** Consistent with Anthropic's `lattices/README.md`, all quantum lattice theorems in `PaperDefs/P01/Cases.lean` remain strictly asymptotic ($n \ge 2^{29}\text{--}2^{30}$) and do **not** affect the security of standardized FIPS 203 (`ML-KEM`) or FIPS 204 (`ML-DSA`) parameter sets at $n = 256$ (where `Table.lean:288` formally proves the Theorem C failure bound exceeds $1$). No upstream tarballs are redistributed in this repository.

---

## Receipt Accounting & Build/Replay Provenance Disclosures

To prevent any conflation between pinned base-cache reverse-cone recompilations, whole-Mathlib zero-cache rebuilds, full transitive `leanchecker --fresh` kernel replays, source-tree manifest checks, base-cache `.olean` manifest checks, and original compressed archive checks, the preserved offline (`unshare -n`) full-mode verification receipt (`receipts/full_verify_calling_card_run.log`, `19,967` bytes, SHA-256 `20407d8440298c058a885c3ffb16c115f7a40aa404234e4edb3937b351076f1a` — internal pre-release verification tag `v1.1.1` executed over `100%` byte-identical `.lean` proofs and `.patch` overlays for this `v1.0.0` release) and `receipts/cold_build_and_audit_receipts.json` record the exact execution regime:

1. **Dynamic Reverse-Cone Recompilation Over Pinned Base Caches (Not Whole-Mathlib Zero-Cache Rebuild) & Exact `.olean` Accounting:**
   - Both Gate 3 (`anthropics/formal-math/lattices`) and Gate 4 (MIT `project-11`) in `scripts/verify_calling_card.sh` enforce a strict `.lean`-only unified-diff target parser (stripping optional trailing `\t<timestamp>` headers, failing closed `exit 1` on empty target sets or any non-`.lean` build/config mutation such as `lakefile.toml`, `lean-toolchain`, or `lake-manifest.json`) and a nested block-comment-aware (`/- ... -/` and `--`) pre-patch $\cup$ post-patch import-graph scanner.
   - **Anthropic `lattices/` accounting (`4,327` stock `.lean` files under `lattices/` (+ `1` local audit bridge module = `4,328` modules)):** The pre-patch $\cup$ post-patch dynamic reverse cone of the `10` patched `.lean` files within the `QL.Papers.P01.{Cases,Signing}` target dependency cone contains **exactly `22` modules** (`0` modules outside the static `22`-entry purge list, asserted fail-closed at runtime, while all `77` repo-wide reverse-cone `.olean`s including `55` out-of-cone sibling modules are purged from `.lake/build`). Lake verified/compiled `6,938` build jobs over the manifest-verified `2,433`-`.olean` base build cache (`22` purged patched and target reverse-cone modules compiled fresh from source in `81.67s`; **not** a cold zero-cache rebuild of all Mathlib and upstream modules from scratch). Unmodified upstream `lattices/` modules emit `23` pre-existing compiler/linter warnings across `16` replayed upstream modules in `full_verify_calling_card_run.log`; our patched declarations carry local `set_option warningAsError true` and all standalone, bridge, and axiom-audit Lean files compile with `-DwarningAsError=true`.
   - **MIT `project-11` exact subtraction accounting (`3,431 − 1,302 = 2,129`):** Out of `3,435` stock `.lean` files and `3,434` manifest-verified base-cache `.olean`s, **`3,431` modules lie in the transitive cone of the five `Statements/*Proved.lean` endpoints; purging and freshly recompiling all `1,302` target reverse-cone modules (`53` patched + `1,249` reverse-dependent) retains `3,431 − 1,302 = 2,129` unpatched statement-cone base `.olean`s** (alongside `3` out-of-cone base `.olean`s [`3,434 − 3,431 = 3`] and `4` out-of-cone purged modules [`1,306 − 1,302 = 4`]). Those `1,302` reverse-cone modules were freshly compiled from source (`MIT_P11_JOBS=3`, `-j 2`, `0` solo retries, `31,111.70s` [`8.64 hr`]). All `16` core patched statement definitions, carry-pump suppliers, and `Statements/*Proved` endpoints (plus `MitProject11StatementBridge.lean` and `CheckMitP11WitnessAxioms.lean`) enforce `-DwarningAsError=true` (`0` warnings), while `4` auxiliary patched upstream modules emitted `5` pre-existing warnings in untouched sections and `153` unmodified upstream reverse-cone modules emitted `642` pre-existing linter warnings.
2. **Full Transitive `leanchecker --fresh` Kernel Replay Across All Five Endpoints (`rc = 0`, `8,997.28s` = `2.50 hr`):**
   - Executed offline (`unshare -n`) in a single uninterrupted 4-gate `scripts/verify_calling_card.sh` run with `leanchecker --fresh` (`rc = 0`) across all five standalone, Anthropic, and MIT roots:
     - `NarrowWaistAndLatticeConstantAudit`: `rc = 0` (`71.77s`, peak RSS `512,456` KB)
     - `QL.Papers.P01.Cases`: `rc = 0` (`1,753.44s`, peak RSS `6,331,644` KB [`~6.3 GB`])
     - `QL.Papers.P01.Signing`: `rc = 0` (`1,637.05s`, peak RSS `6,220,460` KB)
     - `AnthropicLatticesCasesBridge`: `rc = 0` (`1,727.47s`, peak RSS `6,279,932` KB)
     - `MitProject11StatementBridge`: `rc = 0` (`3,807.55s`, peak RSS `6,105,644` KB)
3. **Source-Tree Manifests, Base-Cache Manifests, and Reference Archive Digests:**
   - By default, `verify_calling_card.sh` verifies source-tree pins (a clean `anthropics/formal-math` git checkout at `6bb031d7ecd6f25331359cd20e5d4333f389da9b`, clean `lattices/lake-manifest.json` + active `mathlib/.git` HEAD at `d13f23b723b8a846827a245b89c10fc7d3f11612`, and all `3,435` stock MIT `project-11` `.lean` files against `receipts/mit_project11_stock_manifest.sha256`) and rejects any unpinned `--anthropics-base-build` or `--mit-p11-base-lib` lacking complete `.olean` SHA-256 provenance manifests.
   - Passing `--anthropics-git-tar <path>` and/or `--mit-p11-tar-gz <path>` (both supplied under `--require-original-archives` in `full_verify_calling_card_run.log`) machine-checks the exact reference archive SHA-256 digests (`8927432fe803fe9fc21ea427fa62b5b4084ce24a9c5e004b1c46739083dbdacf` and `d2cef27a4339fd50c92153af5da89cd0a80a2a4b7ee61324eca3b7dd3fbc1d62`) and prints the exact provenance mode in the Gate-1 banner.

---

## Repository Layout

- [`paper/formal_lean4_audit_engineering_note.pdf`](paper/formal_lean4_audit_engineering_note.pdf) ([`.tex`](paper/formal_lean4_audit_engineering_note.tex)) — Technical engineering note (`SOURCE_DATE_EPOCH=1797984000`, sanitized PDF trailer metadata).
- [`CITATION.cff`](CITATION.cff) & [`UPSTREAM_LICENSES.md`](UPSTREAM_LICENSES.md) — Citation metadata (`v1.0.0`) and upstream Apache-2.0 (`anthropics/formal-math`) + MIT (`alpoge-anon-claude`) attribution notices alongside MIT / Apache-2.0 / CC-BY-4.0 licensing for original contributions.
- [`patches/anthropics_formal_math_lattices_p01_tightening.patch`](patches/anthropics_formal_math_lattices_p01_tightening.patch) — Clean `git apply` patch against `anthropics/formal-math` @ `6bb031d7ecd6f25331359cd20e5d4333f389da9b` discharging unconditional top-level theorems `moduleLWE_exists_sharpened`, `MLKEMLike.keyRecoveryInFamilies_k68`, `MLKEMLike.messageRecoveryInFamilies_k284`, `MLDSALike.keyRecoveryInFamilies_unmodified_sharpened`, and `MLDSALike.keyRecoveryInFamilies_sharpened` in `lattices/proof/QL/Papers/P01/{Cases,Signing}.lean`.
- [`patches/p11_r5_carry_pump_tightening.patch`](patches/p11_r5_carry_pump_tightening.patch) — Clean `patch -p1` overlay against stock MIT `project-11/src` (`3,435` files pinned in `receipts/mit_project11_stock_manifest.sha256`, SHA-256 `81b9a5b6...`) tightening all five `Statements/*.lean` endpoints.
- [`lean/AnthropicLatticesCasesBridge.lean`](lean/AnthropicLatticesCasesBridge.lean) & [`lean/CheckAnthropicsWitnessAxioms.lean`](lean/CheckAnthropicsWitnessAxioms.lean) — Imports `QL.Papers.P01.Cases` and `QL.Papers.P01.Signing`, proves that every sharpened theorem implies Anthropic's verbatim `PaperDefs.P01.Cases` proposition, exports the zero-hypothesis conjunction `all_sharpened_and_stock_cases_proved_unconditionally`, and verifies `ConstantInfo.thmInfo` + `Lean.collectAxioms` (`sorryAx = 0`).
- [`lean/MitProject11StatementBridge.lean`](lean/MitProject11StatementBridge.lean) & [`lean/CheckMitP11WitnessAxioms.lean`](lean/CheckMitP11WitnessAxioms.lean) — Imports all five patched `Statements/*Proved` endpoints of MIT `project-11`, proves that they imply all five verbatim unmodified stock MIT statements (`all_five_stock_project11_statements_proved`), and verifies `ConstantInfo.thmInfo` + `Lean.collectAxioms` (`sorryAx = 0`).
- [`lean/NarrowWaistAndLatticeConstantAudit.lean`](lean/NarrowWaistAndLatticeConstantAudit.lean) & [`lean/CheckStandaloneAxioms.lean`](lean/CheckStandaloneAxioms.lean) — Zero-Mathlib, zero-`Classical.choice` (`[propext, Quot.sound]` only) Lean 4.34.1 companion arithmetic certificates for the exact rational/integer inequalities underlying Sections 1–3.
- [`receipts/`](receipts/) — `cold_build_and_audit_receipts.json`, `mit_project11_stock_manifest.sha256`, `full_verify_calling_card_run.log` (preserved internal `v1.1.1` full offline 4-gate `--fresh` execution log over byte-identical proofs/patches for this `v1.0.0` release), and `SHA256SUMS.txt`.
- [`scripts/`](scripts/) — `verify_calling_card.sh` (4-gate fail-closed reproducer) and `verify_release_hygiene.py` (pre-publication zero-`.olean`, SHA-256 bijection, and positive organization-email allowlist gate invoked automatically in Gate 1).

---

## Fail-Closed End-to-End Reproduction (`scripts/verify_calling_card.sh`)

Requires `leanprover/lean4:v4.34.1` (`5045d0056413266e57c625dcd7c365b10e377c52`) with sibling `leanchecker` in the exact same toolchain `bin/` directory (`exit 1` on version/commit mismatch or missing sibling binary).

### 1. Default Full End-to-End Witness & `--fresh` Kernel-Replay Mode (Fail-Closed)

By default, `verify_calling_card.sh` **requires** `--anthropics-dir` and `--mit-p11-dir` (`exit 1` if omitted or invalid), enforces clean `mathlib` git provenance at `d13f23b723b8a846827a245b89c10fc7d3f11612` on both `--mathlib-packages-dir` and inherited `lattices/.lake/packages`, rejects any unpinned `--anthropics-base-build` or `--mit-p11-base-lib` lacking verified provenance manifests, optionally verifies original archive tarballs (`--anthropics-git-tar`, `--mit-p11-tar-gz`, `--require-original-archives`), purges all patched and transitive reverse-cone `.olean`s before recompilation (`MIT_P11_JOBS` defaults to `3` topological workers with automatic 1-worker solo OOM retry), runs `leanchecker --fresh` across all five standalone, Anthropic, and MIT witness targets, and checks `Lean.collectAxioms` (`sorryAx = 0`).

> **Expected Full-Replay Compute Budget (Over Pinned Base Caches):** **`11.16 hr` total wall-clock** (`81.67s` Anthropic `22`-module `lake build` + `31,111.70s` [`8.64 hr`] MIT `1,302`-module reverse-cone compile across `3` workers + `8,997.28s` [`2.50 hr`] across all `5` `leanchecker --fresh` kernel replays) and **`~6.3 GB` (`6,331,644 KB`) peak `leanchecker --fresh` RSS** during `QL.Papers.P01.Cases` (up to `~6.6 GB` [`6,622,060 KB`] transient compile RSS on `MitProject11StatementBridge.lean`; `16+ GB` host RAM recommended when running `MIT_P11_JOBS=3`).

```bash
bash scripts/verify_calling_card.sh \
  --anthropics-dir /path/to/anthropics/formal-math \
  --mit-p11-dir /path/to/alpoge-anon-claude/project-11/src \
  [--mathlib-packages-dir /path/to/clean-git-mathlib-d13f23b7/.lake/packages] \
  [--anthropics-base-build /path/to/clean-checkout/lattices/.lake/build \
     --anthropics-base-provenance /path/to/anthropics_base_provenance.json] \
  [--mit-p11-base-lib /path/to/prebuilt/p11/lib \
     --mit-p11-base-manifest /path/to/p11_base_lib_oleans.sha256] \
  [--anthropics-git-tar /path/to/formal-math-6bb031d7.tar \
     --mit-p11-tar-gz /path/to/Arithmetic_part11of14.tar.gz \
     --require-original-archives]
```

### 2. Partial Standalone Arithmetic Mode (Not Full Upstream Witness Verification)

Users without the multi-GB upstream Mathlib `d13f23b7` build cache can run only the companion zero-Mathlib arithmetic inequality checks (`~82s` total, `~1.6 GB` peak RSS) via `--standalone-arithmetic-only`:

```bash
bash scripts/verify_calling_card.sh --standalone-arithmetic-only
```

> **Important CI / Verification Boundary:** `--standalone-arithmetic-only` prints `[PARTIAL: STANDALONE ARITHMETIC CHECKS ONLY — UPSTREAM WITNESS REPLAY SKIPPED] (rc=0)` and checks only `lean/NarrowWaistAndLatticeConstantAudit.lean`. Partial standalone checks or CI jobs running `--standalone-arithmetic-only` must **never** be presented or badged as full upstream witness verification.

---

## AI-Assistance & Human Accountability Declaration

*Gemini 4 Carbon and additional commercial large language models assisted with code development, analysis, review, and manuscript drafting under the direction of the human researcher. No artificial intelligence system is listed as an author. Timothy Herbin directed the audit design, verified all theorem-implication bridges and scope boundaries, and bears sole responsibility for validation, conclusions, and the final engineering note.*

---

## Authorship & Contact

- **Author:** **Timothy Herbin** — *Scuba Research Collective* (ORCID: [`https://orcid.org/0009-0003-3707-1216`](https://orcid.org/0009-0003-3707-1216))
- **Technical & Research Contact:** [`research@scubaresearchcollective.com`](mailto:research@scubaresearchcollective.com)
- **Commercial Formal-Methods & Cryptographic Specification Audits:** [`information@scubaresearchcollective.com`](mailto:information@scubaresearchcollective.com) · <https://scubaresearchcollective.com/services>
