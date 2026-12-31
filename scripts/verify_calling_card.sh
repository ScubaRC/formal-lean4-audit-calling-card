#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
if [ -n "${HOME:-}" ] && [ -d "${HOME}/.elan/bin" ]; then
  export PATH="${PATH}:${HOME}/.elan/bin"
fi
export LEAN_NUM_THREADS="${LEAN_NUM_THREADS:-2}"
export MIT_P11_JOBS="${MIT_P11_JOBS:-3}"

run_timed() {
  local label="$1"
  shift
  python3 - "${label}" "$@" <<'PY'
import resource, subprocess, sys, time
label, cmd = sys.argv[1], sys.argv[2:]
t0 = time.monotonic()
rc = subprocess.call(cmd)
dt = time.monotonic() - t0
rss_kb = resource.getrusage(resource.RUSAGE_CHILDREN).ru_maxrss
if rc != 0:
    sys.stderr.write(f"  [TIMING] {label}: FAILED rc={rc}, elapsed={dt:.2f}s, max_rss_kb={rss_kb}\n")
    sys.exit(rc)
print(f"  [TIMING] {label}: rc=0, elapsed={dt:.2f}s, max_rss_kb={rss_kb}", flush=True)
PY
}

EXPECTED_LEAN_COMMIT="5045d0056413266e57c625dcd7c365b10e377c52"
EXPECTED_MATHLIB_REV="d13f23b723b8a846827a245b89c10fc7d3f11612"
EXPECTED_ANTHROPICS_COMMIT="6bb031d7ecd6f25331359cd20e5d4333f389da9b"
EXPECTED_ANTHROPICS_GIT_TAR_SHA256="8927432fe803fe9fc21ea427fa62b5b4084ce24a9c5e004b1c46739083dbdacf"
EXPECTED_MIT_P11_TAR_GZ_SHA256="d2cef27a4339fd50c92153af5da89cd0a80a2a4b7ee61324eca3b7dd3fbc1d62"
EXPECTED_MIT_P11_MANIFEST_SHA256="81b9a5b633d3738f3076d5db208e8c39ed5e77eae53daef264a70852fae99359"

MODE="full"
ANTHROPICS_DIR=""
MIT_P11_DIR=""
MATHLIB_PACKAGES_DIR=""
ANTHROPICS_BASE_BUILD=""
ANTHROPICS_BASE_PROVENANCE=""
MIT_P11_BASE_LIB=""
MIT_P11_BASE_MANIFEST=""
ANTHROPICS_GIT_TAR=""
MIT_P11_TAR_GZ=""
REQUIRE_ORIGINAL_ARCHIVES=0

usage() {
  cat <<USAGE >&2
Usage:
  Full end-to-end verification (default, fail-closed):
    bash scripts/verify_calling_card.sh \\
      --anthropics-dir <clean_anthropics_formal_math_checkout> \\
      --mit-p11-dir <clean_stock_mit_project11_src_dir> \\
      [--mathlib-packages-dir <clean_git_mathlib_d13f23b7_lake_packages>] \\
      [--anthropics-base-build <unmodified_lattices_lake_build_dir>] \\
      [--anthropics-base-provenance <base_build_provenance_json_or_sha256_manifest>] \\
      [--mit-p11-base-lib <prebuilt_p11_lib_dir> --mit-p11-base-manifest <p11_base_olean_sha256_manifest>] \\
      [--anthropics-git-tar <anthropics_formal_math_6bb031d7_git_archive.tar>] \\
      [--mit-p11-tar-gz <Arithmetic_part11of14.tar.gz>] \\
      [--require-original-archives]

  Partial standalone arithmetic check (skips upstream witness replay):
    bash scripts/verify_calling_card.sh --standalone-arithmetic-only
USAGE
  exit 1
}

if [[ $# -eq 0 ]]; then
  echo "ERROR: explicit mode or upstream directories required (default full mode is fail-closed)." >&2
  usage
fi

while [[ $# -gt 0 ]]; do
  case "$1" in
    --standalone-arithmetic-only)
      MODE="standalone"
      shift
      ;;
    --anthropics-dir)
      [[ $# -ge 2 ]] || usage
      ANTHROPICS_DIR="$2"
      shift 2
      ;;
    --mit-p11-dir)
      [[ $# -ge 2 ]] || usage
      MIT_P11_DIR="$2"
      shift 2
      ;;
    --mathlib-packages-dir)
      [[ $# -ge 2 ]] || usage
      MATHLIB_PACKAGES_DIR="$2"
      shift 2
      ;;
    --anthropics-base-build)
      [[ $# -ge 2 ]] || usage
      ANTHROPICS_BASE_BUILD="$2"
      shift 2
      ;;
    --anthropics-base-provenance)
      [[ $# -ge 2 ]] || usage
      ANTHROPICS_BASE_PROVENANCE="$2"
      shift 2
      ;;
    --mit-p11-base-lib)
      [[ $# -ge 2 ]] || usage
      MIT_P11_BASE_LIB="$2"
      shift 2
      ;;
    --mit-p11-base-manifest)
      [[ $# -ge 2 ]] || usage
      MIT_P11_BASE_MANIFEST="$2"
      shift 2
      ;;
    --anthropics-git-tar)
      [[ $# -ge 2 ]] || usage
      ANTHROPICS_GIT_TAR="$2"
      shift 2
      ;;
    --mit-p11-tar-gz)
      [[ $# -ge 2 ]] || usage
      MIT_P11_TAR_GZ="$2"
      shift 2
      ;;
    --require-original-archives)
      REQUIRE_ORIGINAL_ARCHIVES=1
      shift
      ;;
    -h|--help)
      usage
      ;;
    *)
      echo "ERROR: unknown argument: $1" >&2
      usage
      ;;
  esac
done

if [[ "${MODE}" == "standalone" ]]; then
  if [[ -n "${ANTHROPICS_DIR}" || -n "${MIT_P11_DIR}" || -n "${MATHLIB_PACKAGES_DIR}" || \
        -n "${ANTHROPICS_BASE_BUILD}" || -n "${ANTHROPICS_BASE_PROVENANCE}" || \
        -n "${MIT_P11_BASE_LIB}" || -n "${MIT_P11_BASE_MANIFEST}" || \
        -n "${ANTHROPICS_GIT_TAR}" || -n "${MIT_P11_TAR_GZ}" || \
        "${REQUIRE_ORIGINAL_ARCHIVES}" -eq 1 ]]; then
    echo "ERROR: --standalone-arithmetic-only cannot be combined with upstream full-mode flags." >&2
    exit 1
  fi
else
  if [[ -z "${ANTHROPICS_DIR}" || -z "${MIT_P11_DIR}" ]]; then
    echo "ERROR: default full verification requires BOTH --anthropics-dir and --mit-p11-dir." >&2
    usage
  fi
  [[ -d "${ANTHROPICS_DIR}" ]] || { echo "ERROR: --anthropics-dir does not exist: ${ANTHROPICS_DIR}" >&2; exit 1; }
  [[ -d "${MIT_P11_DIR}" ]] || { echo "ERROR: --mit-p11-dir does not exist: ${MIT_P11_DIR}" >&2; exit 1; }
fi

verify_lake_manifest_mathlib_rev() {
  local manifest_json="$1"
  local label="$2"
  [[ -f "${manifest_json}" ]] || {
    echo "ERROR: missing ${label} lake-manifest.json at ${manifest_json}" >&2
    exit 1
  }
  python3 - "${manifest_json}" "${EXPECTED_MATHLIB_REV}" "${label}" <<'PY'
import json, sys
mpath, expected_rev, label = sys.argv[1], sys.argv[2], sys.argv[3]
try:
    doc = json.load(open(mpath, "r", encoding="utf-8"))
except Exception as exc:
    sys.exit(f"ERROR: failed to parse {label} lake-manifest.json ({mpath}): {exc}")
pkgs = doc.get("packages", [])
ml = [p for p in pkgs if isinstance(p, dict) and p.get("name") == "mathlib"]
if len(ml) != 1:
    sys.exit(f"ERROR: {label} lake-manifest.json must contain exactly one mathlib entry (found {len(ml)})")
actual_rev = ml[0].get("rev", "")
if actual_rev != expected_rev:
    sys.exit(f"ERROR: {label} lake-manifest.json mathlib rev mismatch: expected {expected_rev}, got {actual_rev!r}")
PY
}

verify_mathlib_packages_provenance() {
  local pkg_dir="$1"
  local label="$2"
  command -v git >/dev/null 2>&1 || {
    echo "ERROR: git is required for mandatory Mathlib provenance verification (${label})" >&2
    exit 1
  }
  [[ -d "${pkg_dir}/mathlib/.lake/build/lib/lean" ]] || {
    echo "ERROR: ${label} missing prebuilt mathlib/.lake/build/lib/lean: ${pkg_dir}" >&2
    exit 1
  }
  [[ -e "${pkg_dir}/mathlib/.git" ]] || {
    echo "ERROR: ${label} missing mathlib/.git metadata (unverified Mathlib package cache rejected): ${pkg_dir}/mathlib" >&2
    exit 1
  }
  git -C "${pkg_dir}/mathlib" rev-parse --is-inside-work-tree >/dev/null 2>&1 || {
    echo "ERROR: ${label} mathlib directory is not a valid git worktree: ${pkg_dir}/mathlib" >&2
    exit 1
  }
  local actual_ml_rev
  actual_ml_rev="$(git -C "${pkg_dir}/mathlib" rev-parse HEAD)"
  if [[ "${actual_ml_rev}" != "${EXPECTED_MATHLIB_REV}" ]]; then
    echo "ERROR: ${label} Mathlib HEAD mismatch: expected ${EXPECTED_MATHLIB_REV}, got ${actual_ml_rev}" >&2
    exit 1
  fi
  if [[ -n "$(git -C "${pkg_dir}/mathlib" status --porcelain)" ]]; then
    echo "ERROR: ${label} Mathlib git worktree is dirty; clean ${EXPECTED_MATHLIB_REV} checkout required." >&2
    exit 1
  fi
}

verify_olean_tree_against_manifest() {
  local olean_root="$1"
  local manifest_file="$2"
  local label="$3"
  local allow_json="$4"
  python3 - "${olean_root}" "${manifest_file}" "${label}" "${allow_json}" \
    "${EXPECTED_ANTHROPICS_COMMIT}" "${EXPECTED_MATHLIB_REV}" "${EXPECTED_LEAN_COMMIT}" <<'PY'
import hashlib, json, os, re, sys

olean_root, manifest_file, label, allow_json = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4] == "1"
exp_anth, exp_ml, exp_lean = sys.argv[5], sys.argv[6], sys.argv[7]

if not os.path.isdir(olean_root):
    sys.exit(f"ERROR: {label} directory does not exist: {olean_root}")
if not os.path.isfile(manifest_file):
    sys.exit(f"ERROR: {label} provenance manifest does not exist: {manifest_file}")

raw_text = open(manifest_file, "r", encoding="utf-8").read().strip()
if not raw_text:
    sys.exit(f"ERROR: {label} provenance manifest is empty: {manifest_file}")

expected: dict[str, str] = {}
if allow_json and raw_text.startswith("{"):
    try:
        doc = json.loads(raw_text)
    except Exception as exc:
        sys.exit(f"ERROR: invalid JSON in {label} provenance file: {exc}")
    if doc.get("upstream_main_commit") != exp_anth:
        sys.exit(f"ERROR: {label} JSON provenance upstream_main_commit != {exp_anth}")
    if doc.get("mathlib_rev") != exp_ml:
        sys.exit(f"ERROR: {label} JSON provenance mathlib_rev != {exp_ml}")
    if doc.get("lean_commit") != exp_lean:
        sys.exit(f"ERROR: {label} JSON provenance lean_commit != {exp_lean}")
    olean_map = doc.get("olean_sha256")
    if not isinstance(olean_map, dict) or not olean_map:
        sys.exit(f"ERROR: {label} JSON provenance must contain non-empty olean_sha256 map")
    for rel, sha in olean_map.items():
        norm = os.path.normpath(rel).replace("\\", "/")
        if norm.startswith("../") or norm.startswith("/") or not norm.endswith(".olean"):
            sys.exit(f"ERROR: invalid relative .olean entry in {label} JSON provenance: {rel!r}")
        if not isinstance(sha, str) or not re.fullmatch(r"[0-9a-fA-F]{64}", sha):
            sys.exit(f"ERROR: invalid SHA-256 digest for {rel!r} in {label} JSON provenance")
        expected[norm] = sha.lower()
else:
    for lineno, line in enumerate(raw_text.splitlines(), start=1):
        s = line.strip()
        if not s or s.startswith("#"):
            continue
        parts = re.split(r"\s+\*?", s, maxsplit=1)
        if len(parts) != 2:
            sys.exit(f"ERROR: malformed line {lineno} in {label} manifest {manifest_file}")
        sha, rel = parts[0], parts[1].strip()
        norm = os.path.normpath(rel).replace("\\", "/")
        if norm.startswith("../") or norm.startswith("/") or not norm.endswith(".olean"):
            sys.exit(f"ERROR: invalid relative .olean path on line {lineno} of {label} manifest: {rel!r}")
        if not re.fullmatch(r"[0-9a-fA-F]{64}", sha):
            sys.exit(f"ERROR: invalid SHA-256 on line {lineno} of {label} manifest: {sha!r}")
        if norm in expected:
            sys.exit(f"ERROR: duplicate .olean path {norm!r} in {label} manifest")
        expected[norm] = sha.lower()

if not expected:
    sys.exit(f"ERROR: {label} manifest contains zero .olean entries")

actual: dict[str, str] = {}
for root, _, fns in os.walk(olean_root):
    for fn in fns:
        if fn.endswith(".olean"):
            full = os.path.join(root, fn)
            rel = os.path.normpath(os.path.relpath(full, olean_root)).replace("\\", "/")
            h = hashlib.sha256()
            with open(full, "rb") as bf:
                while chunk := bf.read(65536):
                    h.update(chunk)
            actual[rel] = h.hexdigest()

if set(actual.keys()) != set(expected.keys()):
    missing = sorted(set(expected.keys()) - set(actual.keys()))[:5]
    extra = sorted(set(actual.keys()) - set(expected.keys()))[:5]
    sys.exit(
        f"ERROR: {label} .olean file set mismatch (expected {len(expected)}, found {len(actual)}; "
        f"missing={missing}, unexpected_extra={extra})"
    )

mismatched = [rel for rel, h in sorted(expected.items()) if actual[rel] != h]
if mismatched:
    sys.exit(f"ERROR: {label} .olean SHA-256 mismatch on {len(mismatched)} file(s) (first: {mismatched[0]})")

print(f"Verified {len(expected)} prebuilt .olean file(s) for {label} against pinned provenance manifest.")
PY
}

verify_anthropics_checkout_provenance() {
  local checkout_dir="$1"
  local label="$2"
  command -v git >/dev/null 2>&1 || {
    echo "ERROR: git is required to verify ${label}" >&2
    exit 1
  }
  git -C "${checkout_dir}" rev-parse --is-inside-work-tree >/dev/null 2>&1 || {
    echo "ERROR: ${label} is not a git repository: ${checkout_dir}" >&2
    exit 1
  }
  local actual_commit
  actual_commit="$(git -C "${checkout_dir}" rev-parse HEAD)"
  if [[ "${actual_commit}" != "${EXPECTED_ANTHROPICS_COMMIT}" ]]; then
    echo "ERROR: expected ${label} HEAD ${EXPECTED_ANTHROPICS_COMMIT}, got ${actual_commit}" >&2
    exit 1
  fi
  if [[ -n "$(git -C "${checkout_dir}" status --porcelain --untracked-files=no)" ]]; then
    echo "ERROR: ${label} has modified tracked files; provide a clean checkout at ${EXPECTED_ANTHROPICS_COMMIT}." >&2
    exit 1
  fi
  if [[ -n "$(git -C "${checkout_dir}" status --porcelain -- lattices)" ]]; then
    echo "ERROR: ${label} lattices/ working tree is dirty or has untracked files; provide a clean checkout." >&2
    exit 1
  fi
  verify_lake_manifest_mathlib_rev "${checkout_dir}/lattices/lake-manifest.json" "${label}"
}

verify_anthropics_base_build_provenance() {
  if [[ -n "${ANTHROPICS_BASE_PROVENANCE}" && -z "${ANTHROPICS_BASE_BUILD}" ]]; then
    echo "ERROR: --anthropics-base-provenance cannot be used without --anthropics-base-build." >&2
    exit 1
  fi
  [[ -n "${ANTHROPICS_BASE_BUILD}" ]] || return 0
  [[ -d "${ANTHROPICS_BASE_BUILD}/lib/lean" ]] || {
    echo "ERROR: invalid --anthropics-base-build (missing lib/lean): ${ANTHROPICS_BASE_BUILD}" >&2
    exit 1
  }
  if [[ -n "${ANTHROPICS_BASE_PROVENANCE}" ]]; then
    verify_olean_tree_against_manifest \
      "${ANTHROPICS_BASE_BUILD}/lib/lean" \
      "${ANTHROPICS_BASE_PROVENANCE}" \
      "--anthropics-base-build" \
      "1"
  else
    local real_build enclosing_repo expected_build_path
    real_build="$(python3 -c 'import os,sys; print(os.path.realpath(sys.argv[1]))' "${ANTHROPICS_BASE_BUILD}")"
    enclosing_repo="$(python3 -c 'import os,sys; print(os.path.realpath(os.path.join(sys.argv[1], "../../..")))' "${real_build}")"
    expected_build_path="${enclosing_repo}/lattices/.lake/build"
    if [[ "${real_build}" != "${expected_build_path}" || ! -e "${enclosing_repo}/.git" ]]; then
      echo "ERROR: unpinned --anthropics-base-build rejected (${ANTHROPICS_BASE_BUILD}); supply --anthropics-base-provenance or a build inside a clean anthropics/formal-math (${EXPECTED_ANTHROPICS_COMMIT}) checkout." >&2
      exit 1
    fi
    verify_anthropics_checkout_provenance "${enclosing_repo}" "enclosing checkout of --anthropics-base-build"
    verify_mathlib_packages_provenance "${enclosing_repo}/lattices/.lake/packages" "enclosing checkout mathlib packages of --anthropics-base-build"
  fi
}

verify_mit_p11_base_lib_provenance() {
  if [[ -n "${MIT_P11_BASE_MANIFEST}" && -z "${MIT_P11_BASE_LIB}" ]]; then
    echo "ERROR: --mit-p11-base-manifest cannot be used without --mit-p11-base-lib." >&2
    exit 1
  fi
  [[ -n "${MIT_P11_BASE_LIB}" ]] || return 0
  if [[ -z "${MIT_P11_BASE_MANIFEST}" ]]; then
    echo "ERROR: --mit-p11-base-lib requires an explicit --mit-p11-base-manifest <sha256_manifest>." >&2
    exit 1
  fi
  [[ -d "${MIT_P11_BASE_LIB}/Statements" && -d "${MIT_P11_BASE_LIB}/P" ]] || {
    echo "ERROR: invalid --mit-p11-base-lib (missing Statements/ or P/): ${MIT_P11_BASE_LIB}" >&2
    exit 1
  }
  if compgen -G "${MIT_P11_BASE_LIB}/P/Zone1ToZone2*" >/dev/null; then
    echo "ERROR: --mit-p11-base-lib contains non-stock adapter artifacts; provide a clean p11 build." >&2
    exit 1
  fi
  verify_olean_tree_against_manifest \
    "${MIT_P11_BASE_LIB}" \
    "${MIT_P11_BASE_MANIFEST}" \
    "--mit-p11-base-lib" \
    "0"
}

verify_archive_digest() {
  local archive_path="$1"
  local expected_sha="$2"
  local label="$3"
  [[ -f "${archive_path}" ]] || {
    echo "ERROR: ${label} archive file does not exist: ${archive_path}" >&2
    exit 1
  }
  local actual_sha
  actual_sha="$(sha256sum "${archive_path}" | awk '{print tolower($1)}')"
  if [[ "${actual_sha}" != "${expected_sha}" ]]; then
    echo "ERROR: ${label} SHA-256 mismatch: expected ${expected_sha}, got ${actual_sha}" >&2
    exit 1
  fi
  echo "Verified original archive ${label}: SHA-256 ${actual_sha}"
}

echo "=== [Gate 1] Verifying SHA-256 Artifact Integrity, Release Hygiene & Pinned Lean 4.34.1 Toolchain ==="
(cd "${ROOT_DIR}" && sha256sum -c receipts/SHA256SUMS.txt)
python3 "${ROOT_DIR}/scripts/verify_release_hygiene.py" --selftest >/dev/null
python3 "${ROOT_DIR}/scripts/verify_release_hygiene.py" --manifest "${ROOT_DIR}/receipts/SHA256SUMS.txt" "${ROOT_DIR}"

command -v lean >/dev/null 2>&1 || { echo "ERROR: lean binary not found on PATH" >&2; exit 1; }
LEAN_SYSROOT="$(lean --print-prefix)"
LEAN_BIN="${LEAN_SYSROOT}/bin/lean"
LEANCHECKER_BIN="${LEAN_SYSROOT}/bin/leanchecker"
[[ -x "${LEAN_BIN}" ]] || { echo "ERROR: pinned toolchain lean binary missing at ${LEAN_BIN}" >&2; exit 1; }
[[ -x "${LEANCHECKER_BIN}" ]] || {
  echo "ERROR: sibling leanchecker binary missing in active toolchain bin/ directory (${LEANCHECKER_BIN})" >&2
  exit 1
}
export PATH="${LEAN_SYSROOT}/bin:${PATH}"

LEAN_VER_OUT="$("${LEAN_BIN}" --version)"
echo "${LEAN_VER_OUT}"
if [[ "${LEAN_VER_OUT}" != *"version 4.34.1"* || "${LEAN_VER_OUT}" != *"${EXPECTED_LEAN_COMMIT}"* ]]; then
  echo "ERROR: expected Lean 4.34.1 (${EXPECTED_LEAN_COMMIT}), got: ${LEAN_VER_OUT}" >&2
  exit 1
fi

if [[ "${MODE}" == "full" ]]; then
  if [[ "${REQUIRE_ORIGINAL_ARCHIVES}" -eq 1 ]]; then
    if [[ -z "${ANTHROPICS_GIT_TAR}" || -z "${MIT_P11_TAR_GZ}" ]]; then
      echo "ERROR: --require-original-archives requires BOTH --anthropics-git-tar and --mit-p11-tar-gz." >&2
      exit 1
    fi
  fi
  ANTH_TAR_STATUS="NOT_SUPPLIED (source-tree git checkout pin only)"
  MIT_TAR_STATUS="NOT_SUPPLIED (3435-file .lean SHA-256 source manifest pin only)"
  if [[ -n "${ANTHROPICS_GIT_TAR}" ]]; then
    verify_archive_digest "${ANTHROPICS_GIT_TAR}" "${EXPECTED_ANTHROPICS_GIT_TAR_SHA256}" "--anthropics-git-tar"
    ANTH_TAR_STATUS="VERIFIED (${EXPECTED_ANTHROPICS_GIT_TAR_SHA256})"
  fi
  if [[ -n "${MIT_P11_TAR_GZ}" ]]; then
    verify_archive_digest "${MIT_P11_TAR_GZ}" "${EXPECTED_MIT_P11_TAR_GZ_SHA256}" "--mit-p11-tar-gz"
    MIT_TAR_STATUS="VERIFIED (${EXPECTED_MIT_P11_TAR_GZ_SHA256})"
  fi
  if [[ -n "${ANTHROPICS_GIT_TAR}" && -n "${MIT_P11_TAR_GZ}" ]]; then
    echo "[PROVENANCE MODE: SOURCE-TREE PINS + BOTH ORIGINAL ARCHIVE TARBALL SHA-256 DIGESTS VERIFIED]"
  else
    echo "[PROVENANCE MODE: SOURCE-TREE PINS VERIFIED; ORIGINAL ARCHIVES: anthropics_git_tar=${ANTH_TAR_STATUS}, mit_p11_tar_gz=${MIT_TAR_STATUS}]"
  fi

  if [[ -n "${MATHLIB_PACKAGES_DIR}" ]]; then
    verify_mathlib_packages_provenance "${MATHLIB_PACKAGES_DIR}" "--mathlib-packages-dir"
  fi
  verify_anthropics_base_build_provenance
  verify_mit_p11_base_lib_provenance

  verify_anthropics_checkout_provenance "${ANTHROPICS_DIR}" "--anthropics-dir"
  if [[ -z "${MATHLIB_PACKAGES_DIR}" ]]; then
    [[ -d "${ANTHROPICS_DIR}/lattices/.lake/packages" ]] || {
      echo "ERROR: missing lattices/.lake/packages in --anthropics-dir and no --mathlib-packages-dir supplied (unverified network fetch refused)." >&2
      exit 1
    }
    verify_mathlib_packages_provenance "${ANTHROPICS_DIR}/lattices/.lake/packages" "inherited lattices/.lake/packages"
  fi

  ACTUAL_P11_MANIFEST_SHA="$(sha256sum "${ROOT_DIR}/receipts/mit_project11_stock_manifest.sha256" | awk '{print tolower($1)}')"
  if [[ "${ACTUAL_P11_MANIFEST_SHA}" != "${EXPECTED_MIT_P11_MANIFEST_SHA256}" ]]; then
    echo "ERROR: mit_project11_stock_manifest.sha256 digest mismatch (${ACTUAL_P11_MANIFEST_SHA})" >&2
    exit 1
  fi
  python3 - "${MIT_P11_DIR}" "${ROOT_DIR}/receipts/mit_project11_stock_manifest.sha256" <<'PY'
import hashlib, os, sys
p11_dir, manifest_path = sys.argv[1], sys.argv[2]
expected = {}
with open(manifest_path, "r", encoding="utf-8") as f:
    for line in f:
        line = line.strip()
        if not line:
            continue
        sha, rel = line.split("  ", 1)
        expected[rel] = sha
actual = {}
for root, _, fns in os.walk(p11_dir):
    for fn in fns:
        if fn.endswith(".lean"):
            full = os.path.join(root, fn)
            rel = os.path.relpath(full, p11_dir).replace("\\", "/")
            actual[rel] = hashlib.sha256(open(full, "rb").read()).hexdigest()
if set(actual.keys()) != set(expected.keys()):
    missing = sorted(set(expected.keys()) - set(actual.keys()))[:5]
    extra = sorted(set(actual.keys()) - set(expected.keys()))[:5]
    sys.exit(f"ERROR: MIT project-11 .lean source set mismatch (expected {len(expected)}, got {len(actual)}; missing={missing}, extra={extra})")
bad = [rel for rel, h in expected.items() if actual[rel] != h]
if bad:
    sys.exit(f"ERROR: MIT project-11 .lean SHA-256 mismatch on {len(bad)} files (first: {bad[0]})")
print(f"Verified all {len(expected)} stock MIT project-11 .lean source files against pinned SHA-256 manifest.")
PY
fi

TMP_ROOT="$(mktemp -d)"
cleanup() {
  if [[ -n "${ANTHROPICS_DIR}" && -e "${ANTHROPICS_DIR}/.git" && -d "${TMP_ROOT}/anthropics_wt" ]]; then
    git -C "${ANTHROPICS_DIR}" worktree remove --force "${TMP_ROOT}/anthropics_wt" >/dev/null 2>&1 || true
    git -C "${ANTHROPICS_DIR}" worktree prune >/dev/null 2>&1 || true
  fi
  rm -rf "${TMP_ROOT}"
}
trap cleanup EXIT

echo "=== [Gate 2] Cold-Compiling Standalone Zero-Choice Arithmetic Certificates & leanchecker --fresh ==="
mkdir -p "${TMP_ROOT}/standalone"
run_timed "compile NarrowWaistAndLatticeConstantAudit.lean" \
  "${LEAN_BIN}" -j 2 -R "${ROOT_DIR}/lean" \
    -DautoImplicit=false -DrelaxedAutoImplicit=false -DwarningAsError=true \
    "${ROOT_DIR}/lean/NarrowWaistAndLatticeConstantAudit.lean" \
    -o "${TMP_ROOT}/standalone/NarrowWaistAndLatticeConstantAudit.olean"

LEAN_PATH="${TMP_ROOT}/standalone" run_timed "leanchecker --fresh NarrowWaistAndLatticeConstantAudit" \
  "${LEANCHECKER_BIN}" --fresh NarrowWaistAndLatticeConstantAudit
LEAN_PATH="${TMP_ROOT}/standalone" run_timed "CheckStandaloneAxioms.lean" \
  "${LEAN_BIN}" -j 2 -DwarningAsError=true "${ROOT_DIR}/lean/CheckStandaloneAxioms.lean"

if [[ "${MODE}" == "standalone" ]]; then
  echo "[PARTIAL: STANDALONE ARITHMETIC CHECKS ONLY — UPSTREAM WITNESS REPLAY SKIPPED] (rc=0)"
  exit 0
fi

echo "=== [Gate 3] End-to-End anthropics/formal-math/lattices Witness Compilation, leanchecker --fresh & collectAxioms ==="
git -C "${ANTHROPICS_DIR}" worktree prune
git -C "${ANTHROPICS_DIR}" worktree add --detach "${TMP_ROOT}/anthropics_wt" "${EXPECTED_ANTHROPICS_COMMIT}" >/dev/null
verify_lake_manifest_mathlib_rev "${TMP_ROOT}/anthropics_wt/lattices/lake-manifest.json" "worktree lattices"

ACTIVE_MATHLIB_PACKAGES="${MATHLIB_PACKAGES_DIR:-${ANTHROPICS_DIR}/lattices/.lake/packages}"
verify_mathlib_packages_provenance "${ACTIVE_MATHLIB_PACKAGES}" "active lattices Lake packages"
mkdir -p "${TMP_ROOT}/anthropics_wt/lattices/.lake"
ln -sfn "${ACTIVE_MATHLIB_PACKAGES}" "${TMP_ROOT}/anthropics_wt/lattices/.lake/packages"

if [[ -n "${ANTHROPICS_BASE_BUILD}" ]]; then
  cp -a "${ANTHROPICS_BASE_BUILD}" "${TMP_ROOT}/anthropics_wt/lattices/.lake/build"
fi

# Validate patch targets (strict .lean-only unified-diff guard, stripping trailing diff metadata),
# snapshot pre-patch lattices/ import graph, apply patch, re-scan post-patch import graph, assert
# at runtime that the static 22-entry target-cone list covers 100% of dynamically computed target
# reverse dependents, and purge (static_22 U full_repo_reverse_cone) from .lake/build if present.
python3 - "${TMP_ROOT}/anthropics_wt" "${ROOT_DIR}/patches/anthropics_formal_math_lattices_p01_tightening.patch" "${ANTHROPICS_BASE_BUILD:+1}" <<'PY'
import os, re, subprocess, sys
from collections import defaultdict, deque

wt_root, patch_path, has_base_build = sys.argv[1], sys.argv[2], sys.argv[3] == "1"
lat_root = os.path.join(wt_root, "lattices")

def parse_strict_lean_patch_targets(txt, required_prefix=""):
    seen = []
    for lineno, raw in enumerate(txt.splitlines(), start=1):
        if not (raw.startswith("+++ ") or raw.startswith("--- ")):
            continue
        hdr_kind = raw[:3]
        rest = raw[4:]
        tok = rest.split("\t", 1)[0].strip()
        if tok == "/dev/null":
            continue
        expected_lead = "b/" if hdr_kind == "+++" else "a/"
        if not tok.startswith(expected_lead):
            sys.exit(f"ERROR: malformed unified-diff header on line {lineno} of {patch_path}: {raw!r}")
        rel = os.path.normpath(tok[2:]).replace("\\", "/")
        if rel.startswith("../") or rel.startswith("/") or rel in ("", "."):
            sys.exit(f"ERROR: invalid relative path in patch header on line {lineno}: {rel!r}")
        if required_prefix and not rel.startswith(required_prefix):
            sys.exit(f"ERROR: patch target {rel!r} outside expected prefix {required_prefix!r}")
        if not rel.endswith(".lean"):
            sys.exit(
                f"ERROR: patch touches non-.lean build/config file {rel!r} on line {lineno} "
                "(lakefile/toolchain/manifest mutations are forbidden)"
            )
        trimmed = rel[len(required_prefix):] if required_prefix else rel
        if trimmed not in seen:
            seen.append(trimmed)
    if not seen:
        sys.exit(f"ERROR: patch {patch_path} matched zero .lean target files (fail-closed)")
    return seen

imp_re = re.compile(r"^(?:public\s+|private\s+)?(?:meta\s+)?import(?:\s+all)?\s+(.+)$")

def strip_lean_comments_and_parse_imports(path):
    text = open(path, "r", encoding="utf-8").read()
    out = []
    i, n = 0, len(text)
    in_blk = 0
    in_str = False
    while i < n:
        ch = text[i]
        nxt = text[i + 1] if i + 1 < n else ""
        if in_blk > 0:
            if ch == "/" and nxt == "-":
                in_blk += 1
                i += 2
                continue
            if ch == "-" and nxt == "/":
                in_blk -= 1
                i += 2
                continue
            if ch == "\n":
                out.append("\n")
            i += 1
            continue
        if in_str:
            if ch == "\\" and i + 1 < n:
                i += 2
                continue
            if ch == '"':
                in_str = False
            i += 1
            continue
        if ch == '"':
            in_str = True
            i += 1
            continue
        if ch == "-" and nxt == "-":
            while i < n and text[i] != "\n":
                i += 1
            continue
        if ch == "/" and nxt == "-":
            in_blk += 1
            i += 2
            continue
        out.append(ch)
        i += 1
    imps = []
    for line in "".join(out).splitlines():
        m = imp_re.match(line.strip())
        if m:
            imps.extend(m.group(1).split())
    return imps

def rel_to_lattices_mod(rel_from_lat):
    norm = rel_from_lat.replace("\\", "/")
    if norm.startswith("proof/"):
        norm = norm[len("proof/"):]
    return norm[:-5].replace("/", ".")

def scan_lattices_graph():
    mods = set()
    deps = defaultdict(set)
    rdeps = defaultdict(set)
    for root, dirs, fns in os.walk(lat_root):
        dirs[:] = [d for d in dirs if d not in (".lake", "scripts", "docs", "papers")]
        for fn in fns:
            if not fn.endswith(".lean"):
                continue
            full = os.path.join(root, fn)
            rel = os.path.relpath(full, lat_root)
            mod = rel_to_lattices_mod(rel)
            mods.add(mod)
            for im in strip_lean_comments_and_parse_imports(full):
                deps[mod].add(im)
                rdeps[im].add(mod)
    return mods, deps, rdeps

patch_txt = open(patch_path, "r", encoding="utf-8").read()
patched_lat_rels = parse_strict_lean_patch_targets(patch_txt, required_prefix="lattices/")
patched_mods = {rel_to_lattices_mod(r) for r in patched_lat_rels}

pre_mods, pre_deps, pre_rdeps = scan_lattices_graph()

res = subprocess.run(["git", "-C", wt_root, "apply", patch_path], capture_output=True, text=True)
if res.returncode != 0:
    sys.exit(f"ERROR: git apply failed on {patch_path} (rc={res.returncode}):\n{(res.stderr or res.stdout).strip()}")

post_mods, post_deps, post_rdeps = scan_lattices_graph()

all_mods = pre_mods | post_mods
union_deps = defaultdict(set)
union_rdeps = defaultdict(set)
for m in all_mods:
    union_deps[m] = pre_deps.get(m, set()) | post_deps.get(m, set())
for k in set(pre_rdeps.keys()) | set(post_rdeps.keys()):
    union_rdeps[k] = pre_rdeps.get(k, set()) | post_rdeps.get(k, set())

full_reverse_cone = set(patched_mods)
rq = deque(patched_mods)
while rq:
    cur = rq.popleft()
    for dep in union_rdeps.get(cur, ()):
        if dep not in full_reverse_cone:
            full_reverse_cone.add(dep)
            rq.append(dep)

target_roots = {"QL.Papers.P01.Cases", "QL.Papers.P01.Signing"}
missing_targets = sorted(target_roots - post_mods)
if missing_targets:
    sys.exit(f"ERROR: missing Gate-3 Anthropic target module(s) in lattices/: {missing_targets}")

target_forward_cone = set(target_roots)
fq = deque(target_roots)
while fq:
    cur = fq.popleft()
    for im in union_deps.get(cur, ()):
        if im in all_mods and im not in target_forward_cone:
            target_forward_cone.add(im)
            fq.append(im)

target_reverse_cone = full_reverse_cone & target_forward_cone

static_22 = {
    "PaperDefs.P01.Cases",
    "PaperDetails.P01.Cases",
    "QLStatement.P01.Witnesses",
    "QL.P01.KEM.Table",
    "QL.P01.KEM.Key",
    "QL.P01.KEM.Message",
    "QL.Minimal.Compression",
    "QL.Minimal.Executes",
    "QL.Minimal.Lift",
    "QL.Minimal.Rows",
    "QL.Minimal.Secret",
    "QL.Minimal.MLDSALike",
    "QL.Minimal.MLKEMLike",
    "QL.Minimal.MLKEMLikeMessage",
    "QL.Minimal.ModuleLWE",
    "QL.Minimal.ModuleLWEGeneral",
    "QL.Minimal.ModuleSIS",
    "QL.Minimal.Rotation",
    "QL.Minimal.UnitVectorsFromGram",
    "QL.Minimal.Units",
    "QL.Papers.P01.Cases",
    "QL.Papers.P01.Signing",
}

uncovered = sorted(target_reverse_cone - static_22)
if uncovered:
    sys.exit(
        f"ERROR: Anthropic dynamic target reverse cone contains {len(uncovered)} module(s) "
        f"not covered by static 22-entry purge list: {uncovered}"
    )

purge_union = static_22 | full_reverse_cone
if has_base_build:
    build_root = os.path.join(lat_root, ".lake", "build")
    for mod in sorted(purge_union):
        rel_mod = mod.replace(".", "/")
        lib_base = os.path.join(build_root, "lib", "lean", rel_mod)
        for ext in (".olean", ".olean.server", ".olean.private", ".ilean", ".trace"):
            p = lib_base + ext
            if os.path.exists(p):
                os.remove(p)
        ir_base = os.path.join(build_root, "ir", rel_mod)
        for ext in (".c", ".c.o", ".c.o.export", ".c.o.noexport", ".ilean", ".ir", ".setup.json", ".trace"):
            p = ir_base + ext
            if os.path.exists(p):
                os.remove(p)

print(
    f"Verified Anthropic patch ({len(patched_mods)} .lean targets) and pre+post dynamic reverse cone: "
    f"{len(target_reverse_cone)} target-cone modules (100% covered by static 22-entry list; "
    f"{len(purge_union)} total repo-wide reverse-cone modules purged)."
)
PY

# Note: Upstream unmodified anthropics/formal-math modules emit pre-existing linter/deprecation
# warnings, so `lake build` runs without global warningAsError while our patched definitions carry
# local `set_option warningAsError true` and our bridge/axiom-audit files enforce `-DwarningAsError=true`.
(
  cd "${TMP_ROOT}/anthropics_wt/lattices"
  run_timed "lake build QL.Papers.P01.Cases QL.Papers.P01.Signing" \
    lake build QL.Papers.P01.Cases QL.Papers.P01.Signing
)

ANTH_LIB="${TMP_ROOT}/anthropics_wt/lattices/.lake/build/lib/lean"
[[ -f "${ANTH_LIB}/QL/Papers/P01/Cases.olean" && -f "${ANTH_LIB}/QL/Papers/P01/Signing.olean" ]] || {
  echo "ERROR: QL.Papers.P01.{Cases,Signing}.olean missing after lake build" >&2
  exit 1
}

PKG_SEARCH_PATH="$(python3 - "${TMP_ROOT}/anthropics_wt/lattices/.lake/packages" <<'PY'
import glob, os, sys
pkg_root = sys.argv[1]
dirs = sorted(glob.glob(os.path.join(pkg_root, "*", ".lake/build/lib/lean")))
if not dirs:
    sys.exit("ERROR: no prebuilt package lib dirs under " + pkg_root)
print(":".join(dirs))
PY
)"

mkdir -p "${TMP_ROOT}/anth_bridge"
LEAN_PATH="${ANTH_LIB}:${PKG_SEARCH_PATH}" run_timed "compile AnthropicLatticesCasesBridge.lean" \
  "${LEAN_BIN}" -j 2 -R "${ROOT_DIR}/lean" \
    -DautoImplicit=false -DrelaxedAutoImplicit=false -DwarningAsError=true \
    "${ROOT_DIR}/lean/AnthropicLatticesCasesBridge.lean" \
    -o "${TMP_ROOT}/anth_bridge/AnthropicLatticesCasesBridge.olean"

echo "  -> Running leanchecker --fresh on QL.Papers.P01.Cases, QL.Papers.P01.Signing, and AnthropicLatticesCasesBridge"
LEAN_PATH="${TMP_ROOT}/anth_bridge:${ANTH_LIB}:${PKG_SEARCH_PATH}" run_timed "leanchecker --fresh QL.Papers.P01.Cases" \
  "${LEANCHECKER_BIN}" --fresh QL.Papers.P01.Cases
LEAN_PATH="${TMP_ROOT}/anth_bridge:${ANTH_LIB}:${PKG_SEARCH_PATH}" run_timed "leanchecker --fresh QL.Papers.P01.Signing" \
  "${LEANCHECKER_BIN}" --fresh QL.Papers.P01.Signing
LEAN_PATH="${TMP_ROOT}/anth_bridge:${ANTH_LIB}:${PKG_SEARCH_PATH}" run_timed "leanchecker --fresh AnthropicLatticesCasesBridge" \
  "${LEANCHECKER_BIN}" --fresh AnthropicLatticesCasesBridge
LEAN_PATH="${TMP_ROOT}/anth_bridge:${ANTH_LIB}:${PKG_SEARCH_PATH}" run_timed "CheckAnthropicsWitnessAxioms.lean" \
  "${LEAN_BIN}" -j 2 -DwarningAsError=true \
    "${ROOT_DIR}/lean/CheckAnthropicsWitnessAxioms.lean"

echo "=== [Gate 4] End-to-End MIT project-11 Patch Application, Recompilation, leanchecker --fresh & collectAxioms ==="
mkdir -p "${TMP_ROOT}/p11_src" "${TMP_ROOT}/p11_lib"
cp -a "${MIT_P11_DIR}/." "${TMP_ROOT}/p11_src/"

# Strict fail-closed validation of MIT unified diff BEFORE and AFTER patch application:
# strips trailing diff metadata, rejects any non-.lean build/config target, and fails on 0 targets.
python3 - "${ROOT_DIR}/patches/p11_r5_carry_pump_tightening.patch" <<'PY'
import os, sys

patch_path = sys.argv[1]
txt = open(patch_path, "r", encoding="utf-8").read()
seen = []
for lineno, raw in enumerate(txt.splitlines(), start=1):
    if not (raw.startswith("+++ ") or raw.startswith("--- ")):
        continue
    hdr_kind = raw[:3]
    tok = raw[4:].split("\t", 1)[0].strip()
    if tok == "/dev/null":
        continue
    expected_lead = "b/" if hdr_kind == "+++" else "a/"
    if not tok.startswith(expected_lead):
        sys.exit(f"ERROR: malformed unified-diff header on line {lineno} of {patch_path}: {raw!r}")
    rel = os.path.normpath(tok[2:]).replace("\\", "/")
    if rel.startswith("../") or rel.startswith("/") or rel in ("", "."):
        sys.exit(f"ERROR: invalid relative path in patch header on line {lineno}: {rel!r}")
    if not rel.endswith(".lean"):
        sys.exit(
            f"ERROR: MIT patch touches non-.lean build/config file {rel!r} on line {lineno} "
            "(lakefile/toolchain/manifest mutations are forbidden)"
        )
    if rel not in seen:
        seen.append(rel)
if not seen:
    sys.exit(f"ERROR: MIT patch {patch_path} matched zero .lean target files (fail-closed)")
PY

patch -p1 -d "${TMP_ROOT}/p11_src" --batch --forward < "${ROOT_DIR}/patches/p11_r5_carry_pump_tightening.patch" >/dev/null

if [[ -n "${MIT_P11_BASE_LIB}" ]]; then
  cp -a "${MIT_P11_BASE_LIB}/." "${TMP_ROOT}/p11_lib/"
  rm -f "${TMP_ROOT}/p11_lib/P/StatementStrengtheningBridge."* \
        "${TMP_ROOT}/p11_lib/MitProject11StatementBridge."*
  # Purge the 16 top-level patched statement definitions, carry-pump suppliers, and *Proved endpoints
  for mod_rel in \
    Statements/AbcInequalityRationals \
    Statements/ClassGroupsAndFields \
    Statements/EffectiveRoth \
    Statements/EffectiveSubspace \
    Statements/MordellPlaneCurves \
    P/M00090 \
    P/M45653 \
    Statements/AbcInequalityRationalsProved \
    Statements/ClassGroupsAndFieldsProved \
    P/M21481 \
    Statements/EffectiveRothProved \
    P/M10611 \
    P/M00823 \
    Statements/EffectiveSubspaceProved \
    P/M09518 \
    Statements/MordellPlaneCurvesProved; do
    rm -f "${TMP_ROOT}/p11_lib/${mod_rel}".{olean,olean.server,olean.private,ilean}
  done
  # Purge every file touched by p11_r5_carry_pump_tightening.patch and its pre+post transitive reverse cone
  python3 - "${MIT_P11_DIR}" "${TMP_ROOT}/p11_src" "${TMP_ROOT}/p11_lib" "${ROOT_DIR}/patches/p11_r5_carry_pump_tightening.patch" <<'PY'
import os, re, sys
from collections import defaultdict, deque

pre_src_dir, post_src_dir, lib_dir, patch_path = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4]

def parse_strict_patch_mods(txt):
    mods = set()
    for lineno, raw in enumerate(txt.splitlines(), start=1):
        if not (raw.startswith("+++ ") or raw.startswith("--- ")):
            continue
        hdr_kind = raw[:3]
        tok = raw[4:].split("\t", 1)[0].strip()
        if tok == "/dev/null":
            continue
        expected_lead = "b/" if hdr_kind == "+++" else "a/"
        if not tok.startswith(expected_lead):
            sys.exit(f"ERROR: malformed diff header on line {lineno}: {raw!r}")
        rel = os.path.normpath(tok[2:]).replace("\\", "/")
        if rel.startswith("../") or rel.startswith("/") or not rel.endswith(".lean"):
            sys.exit(f"ERROR: invalid or non-.lean patch target on line {lineno}: {rel!r}")
        mods.add(rel[:-5].replace("/", "."))
    if not mods:
        sys.exit("ERROR: MIT patch matched zero .lean targets (fail-closed)")
    return mods

patched_mods = parse_strict_patch_mods(open(patch_path, "r", encoding="utf-8").read())
imp_re = re.compile(r"^(?:public\s+|private\s+)?(?:meta\s+)?import(?:\s+all)?\s+(.+)$")

def strip_lean_comments_and_parse_imports(path):
    text = open(path, "r", encoding="utf-8").read()
    out = []
    i, n = 0, len(text)
    in_blk = 0
    in_str = False
    while i < n:
        ch = text[i]
        nxt = text[i + 1] if i + 1 < n else ""
        if in_blk > 0:
            if ch == "/" and nxt == "-":
                in_blk += 1
                i += 2
                continue
            if ch == "-" and nxt == "/":
                in_blk -= 1
                i += 2
                continue
            if ch == "\n":
                out.append("\n")
            i += 1
            continue
        if in_str:
            if ch == "\\" and i + 1 < n:
                i += 2
                continue
            if ch == '"':
                in_str = False
            i += 1
            continue
        if ch == '"':
            in_str = True
            i += 1
            continue
        if ch == "-" and nxt == "-":
            while i < n and text[i] != "\n":
                i += 1
            continue
        if ch == "/" and nxt == "-":
            in_blk += 1
            i += 2
            continue
        out.append(ch)
        i += 1
    imps = []
    for line in "".join(out).splitlines():
        m = imp_re.match(line.strip())
        if m:
            imps.extend(m.group(1).split())
    return imps

rdeps = defaultdict(set)
for scan_root in (pre_src_dir, post_src_dir):
    for root, _, fns in os.walk(scan_root):
        for fn in fns:
            if not fn.endswith(".lean"):
                continue
            full = os.path.join(root, fn)
            mod = os.path.relpath(full, scan_root)[:-5].replace("\\", "/").replace("/", ".")
            for imp in strip_lean_comments_and_parse_imports(full):
                rdeps[imp].add(mod)

purge = set(patched_mods)
q = deque(patched_mods)
while q:
    cur = q.popleft()
    for dep in rdeps.get(cur, ()):
        if dep not in purge:
            purge.add(dep)
            q.append(dep)

for mod in sorted(purge):
    base = os.path.join(lib_dir, *mod.split("."))
    for ext in (".olean", ".olean.server", ".olean.private", ".ilean"):
        p = base + ext
        if os.path.exists(p):
            os.remove(p)
PY
fi

# Note: Just as in Gate 3, unmodified upstream MIT project-11 reverse-cone modules (e.g. P/M10703.lean)
# emit pre-existing upstream linter warnings (`linter.unusedSectionVars`), so unmodified reverse-cone
# modules and auxiliary upstream files compile with upstream lakefile.toml options while all 16 core
# patched statement/supplier/*Proved modules (plus MitProject11StatementBridge & CheckMitP11WitnessAxioms)
# enforce `-DwarningAsError=true` and all compiler warnings across the 1,302 freshly compiled modules are tallied.
python3 - "${TMP_ROOT}/p11_src" "${TMP_ROOT}/p11_lib" "${PKG_SEARCH_PATH}" "${LEAN_BIN}" "${MIT_P11_JOBS}" "${ROOT_DIR}/patches/p11_r5_carry_pump_tightening.patch" <<'PY'
import os, re, subprocess, sys, threading, time
from collections import defaultdict, deque

src_dir, lib_dir, pkg_path, lean_bin, jobs_raw, patch_path = sys.argv[1:7]
try:
    max_workers = int(jobs_raw)
    if max_workers < 1:
        raise ValueError("MIT_P11_JOBS must be >= 1")
except Exception as exc:
    sys.exit(f"ERROR: invalid MIT_P11_JOBS={jobs_raw!r}: {exc}")

def parse_strict_patch_mods(txt):
    mods = set()
    for lineno, raw in enumerate(txt.splitlines(), start=1):
        if not (raw.startswith("+++ ") or raw.startswith("--- ")):
            continue
        hdr_kind = raw[:3]
        tok = raw[4:].split("\t", 1)[0].strip()
        if tok == "/dev/null":
            continue
        expected_lead = "b/" if hdr_kind == "+++" else "a/"
        if not tok.startswith(expected_lead):
            sys.exit(f"ERROR: malformed diff header on line {lineno}: {raw!r}")
        rel = os.path.normpath(tok[2:]).replace("\\", "/")
        if rel.startswith("../") or rel.startswith("/") or not rel.endswith(".lean"):
            sys.exit(f"ERROR: invalid or non-.lean patch target on line {lineno}: {rel!r}")
        mods.add(rel[:-5].replace("/", "."))
    if not mods:
        sys.exit("ERROR: MIT patch matched zero .lean targets (fail-closed)")
    return mods

patched_mods = parse_strict_patch_mods(open(patch_path, "r", encoding="utf-8").read())
strict_werr_mods = {
    "Statements.AbcInequalityRationals",
    "Statements.ClassGroupsAndFields",
    "Statements.EffectiveRoth",
    "Statements.EffectiveSubspace",
    "Statements.MordellPlaneCurves",
    "P.M00090",
    "P.M45653",
    "Statements.AbcInequalityRationalsProved",
    "Statements.ClassGroupsAndFieldsProved",
    "P.M21481",
    "Statements.EffectiveRothProved",
    "P.M10611",
    "P.M00823",
    "Statements.EffectiveSubspaceProved",
    "P.M09518",
    "Statements.MordellPlaneCurvesProved",
}

imp_re = re.compile(r"^(?:public\s+|private\s+)?(?:meta\s+)?import(?:\s+all)?\s+(.+)$")

def parse_imports(path):
    text = open(path, "r", encoding="utf-8").read()
    out = []
    i, n = 0, len(text)
    in_blk = 0
    in_str = False
    while i < n:
        ch = text[i]
        nxt = text[i + 1] if i + 1 < n else ""
        if in_blk > 0:
            if ch == "/" and nxt == "-":
                in_blk += 1
                i += 2
                continue
            if ch == "-" and nxt == "/":
                in_blk -= 1
                i += 2
                continue
            if ch == "\n":
                out.append("\n")
            i += 1
            continue
        if in_str:
            if ch == "\\" and i + 1 < n:
                i += 2
                continue
            if ch == '"':
                in_str = False
            i += 1
            continue
        if ch == '"':
            in_str = True
            i += 1
            continue
        if ch == "-" and nxt == "-":
            while i < n and text[i] != "\n":
                i += 1
            continue
        if ch == "/" and nxt == "-":
            in_blk += 1
            i += 2
            continue
        out.append(ch)
        i += 1
    imps = []
    for line in "".join(out).splitlines():
        m = imp_re.match(line.strip())
        if m:
            imps.extend(m.group(1).split())
    return imps

roots = [
    "Statements.AbcInequalityRationalsProved",
    "Statements.ClassGroupsAndFieldsProved",
    "Statements.EffectiveRothProved",
    "Statements.EffectiveSubspaceProved",
    "Statements.MordellPlaneCurvesProved",
]

deps = {}
q = deque(roots)
while q:
    m = q.popleft()
    if m in deps:
        continue
    p = os.path.join(src_dir, m.replace(".", "/") + ".lean")
    if not os.path.exists(p):
        continue
    local_imps = [im for im in parse_imports(p) if os.path.exists(os.path.join(src_dir, im.replace(".", "/") + ".lean"))]
    deps[m] = local_imps
    for im in local_imps:
        if im not in deps:
            q.append(im)

indeg_check = {m: 0 for m in deps}
rdeps = defaultdict(list)
for m, imps in deps.items():
    for im in imps:
        if im in deps:
            indeg_check[m] += 1
            rdeps[im].append(m)

ready_check = deque(sorted([m for m, d in indeg_check.items() if d == 0]))
order = []
while ready_check:
    m = ready_check.popleft()
    order.append(m)
    for nxt in sorted(rdeps[m]):
        indeg_check[nxt] -= 1
        if indeg_check[nxt] == 0:
            ready_check.append(nxt)

if len(order) != len(deps):
    sys.exit(f"ERROR: cycle in MIT project-11 import graph ({len(order)} != {len(deps)})")

def olean_path(m):
    return os.path.join(lib_dir, m.replace(".", "/") + ".olean")

preexisting = {m for m in deps if os.path.exists(olean_path(m))}
need_compile = [m for m in order if m not in preexisting]
total_to_compile = len(need_compile)

t0 = time.monotonic()
env = dict(os.environ, LEAN_PATH=f"{lib_dir}:{pkg_path}")

def run_parallel_dag():
    if total_to_compile == 0:
        return 0, 0, {}, {}
    print(
        f"  -> Compiling {total_to_compile} purged reverse-cone MIT project-11 modules from patched source "
        f"(workers={max_workers}, -j 2; -DwarningAsError=true on 16 core statement/supplier/*Proved modules)...",
        flush=True,
    )
    indeg = {}
    for m in need_compile:
        indeg[m] = sum(1 for im in deps[m] if im in deps and im not in preexisting)

    cond = threading.Condition()
    ready = deque(sorted([m for m, d in indeg.items() if d == 0]))
    in_flight = 0
    retry_queue = deque()
    retrying_solo = False
    compiled = 0
    oom_retries = 0
    fatal_error = None
    patched_warnings = {}
    unmodified_warnings = {}

    def cleanup_olean_artifacts(olean):
        for ext in ("", ".server", ".private", ".ilean"):
            p = olean + ext
            if os.path.exists(p):
                try:
                    os.remove(p)
                except OSError:
                    pass

    def compile_one(m, threads_per_job):
        olean = olean_path(m)
        os.makedirs(os.path.dirname(olean), exist_ok=True)
        cleanup_olean_artifacts(olean)
        src = os.path.join(src_dir, m.replace(".", "/") + ".lean")
        extra_flags = (
            ["-DautoImplicit=true", "-DrelaxedAutoImplicit=true"]
            if m.startswith("Q.")
            else ["-DautoImplicit=false", "-DrelaxedAutoImplicit=false", "-DmaxSynthPendingDepth=3"]
        )
        if m in strict_werr_mods:
            extra_flags = [*extra_flags, "-DwarningAsError=true"]
        cmd = [
            lean_bin, "-j", str(threads_per_job), "-R", src_dir,
            *extra_flags,
            src, "-o", olean,
        ]
        res = subprocess.run(cmd, env=env, cwd=src_dir, capture_output=True, text=True)
        if res.returncode != 0 or not os.path.exists(olean):
            cleanup_olean_artifacts(olean)
        return res

    def record_warnings_locked(m, res):
        combined = (res.stdout + "\n" + res.stderr).strip()
        w_cnt = len(re.findall(r"(?m)^.*:\d+:\d+:\s+warning:", combined))
        if w_cnt > 0:
            if m in patched_mods:
                patched_warnings[m] = w_cnt
            else:
                unmodified_warnings[m] = w_cnt

    def mark_done_locked(m, res):
        nonlocal compiled
        record_warnings_locked(m, res)
        compiled += 1
        for nxt in sorted(rdeps[m]):
            if nxt in indeg:
                indeg[nxt] -= 1
                if indeg[nxt] == 0:
                    ready.append(nxt)
        if compiled % 100 == 0 or compiled == total_to_compile:
            dt = time.monotonic() - t0
            print(
                f"  [Gate 4] Compiled {compiled}/{total_to_compile} reverse-cone modules "
                f"(elapsed={dt:.1f}s, solo_retries={oom_retries}, "
                f"patched_warn_mods={len(patched_warnings)}, unmod_warn_mods={len(unmodified_warnings)})",
                flush=True,
            )

    def worker_loop(wid):
        nonlocal in_flight, retrying_solo, oom_retries, fatal_error
        while True:
            mode = None
            mod = None
            with cond:
                while True:
                    if fatal_error is not None:
                        return
                    if compiled == total_to_compile and in_flight == 0 and not retry_queue and not ready:
                        cond.notify_all()
                        return
                    # If any module hit a transient nonzero exit under concurrency, wait for all other
                    # workers to drain and run a solo 1-worker retry before dispatching new parallel jobs.
                    if retry_queue and not retrying_solo and in_flight == 0:
                        retrying_solo = True
                        mod = retry_queue.popleft()
                        mode = "solo_retry"
                        break
                    if not retry_queue and not retrying_solo and ready:
                        mod = ready.popleft()
                        in_flight += 1
                        mode = "parallel"
                        break
                    cond.wait()

            if mode == "parallel":
                res = compile_one(mod, 2)
                with cond:
                    in_flight -= 1
                    if res.returncode == 0:
                        mark_done_locked(mod, res)
                    elif max_workers > 1:
                        retry_queue.append(mod)
                    else:
                        detail = (res.stdout + "\n" + res.stderr).strip()
                        fatal_error = f"ERROR: failed compiling MIT project-11 module {mod} (rc={res.returncode}):\n{detail}"
                    cond.notify_all()
            else:
                res = compile_one(mod, 1)
                with cond:
                    retrying_solo = False
                    oom_retries += 1
                    if res.returncode == 0:
                        mark_done_locked(mod, res)
                    else:
                        detail = (res.stdout + "\n" + res.stderr).strip()
                        fatal_error = (
                            f"ERROR: solo 1-worker retry also failed on MIT project-11 module {mod} "
                            f"(rc={res.returncode}):\n{detail}"
                        )
                    cond.notify_all()

    threads = [threading.Thread(target=worker_loop, args=(i,), daemon=True) for i in range(max_workers)]
    for t in threads:
        t.start()
    for t in threads:
        t.join()

    if fatal_error is not None:
        sys.exit(fatal_error)
    if compiled != total_to_compile:
        sys.exit(f"ERROR: incomplete MIT project-11 compilation ({compiled}/{total_to_compile})")
    return compiled, oom_retries, patched_warnings, unmodified_warnings

compiled, oom_retries, patched_warnings, unmodified_warnings = run_parallel_dag()

missing_after = [m for m in deps if not os.path.exists(olean_path(m))]
if missing_after:
    sys.exit(f"ERROR: {len(missing_after)} cone .olean(s) missing after build (first: {missing_after[0]})")

dt_total = time.monotonic() - t0
print(
    f"MIT project-11 cone ready: {len(deps)} cone modules "
    f"({compiled} compiled fresh from patched source in this run, elapsed={dt_total:.2f}s, "
    f"workers={max_workers}, solo_retries={oom_retries}, "
    f"strict_warning_as_error_core_modules=16, "
    f"patched_warning_modules={len(patched_warnings)}/{sum(patched_warnings.values())}_warnings, "
    f"unmodified_upstream_warning_modules={len(unmodified_warnings)}/{sum(unmodified_warnings.values())}_warnings).",
    flush=True,
)
if patched_warnings:
    print(f"  [Gate 4 Warning Detail] Patched modules with warnings: {dict(sorted(patched_warnings.items()))}", flush=True)
if unmodified_warnings:
    print(f"  [Gate 4 Warning Detail] Unmodified upstream modules with warnings: {dict(sorted(unmodified_warnings.items()))}", flush=True)
PY

LEAN_PATH="${TMP_ROOT}/p11_lib:${PKG_SEARCH_PATH}" run_timed "compile MitProject11StatementBridge.lean" \
  "${LEAN_BIN}" -j 2 -R "${ROOT_DIR}/lean" \
    -DautoImplicit=false -DrelaxedAutoImplicit=false -DwarningAsError=true \
    "${ROOT_DIR}/lean/MitProject11StatementBridge.lean" \
    -o "${TMP_ROOT}/p11_lib/MitProject11StatementBridge.olean"

echo "  -> Running leanchecker --fresh MitProject11StatementBridge (full transitive environment kernel replay)"
LEAN_PATH="${TMP_ROOT}/p11_lib:${PKG_SEARCH_PATH}" run_timed "leanchecker --fresh MitProject11StatementBridge" \
  "${LEANCHECKER_BIN}" --fresh MitProject11StatementBridge
LEAN_PATH="${TMP_ROOT}/p11_lib:${PKG_SEARCH_PATH}" run_timed "CheckMitP11WitnessAxioms.lean" \
  "${LEAN_BIN}" -j 2 -DwarningAsError=true \
    "${ROOT_DIR}/lean/CheckMitP11WitnessAxioms.lean"

echo "ALL CALLING-CARD END-TO-END VERIFICATION GATES PASSED (rc=0)."
