#!/usr/bin/env python3
"""Build the certified Bryant model and the geometric classification on Lean 4.33.1."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess

ROOT = Path(__file__).resolve().parents[1]
GEOMETRY = ROOT / "geometry"
TARGET = "BryantModelComparison"
MEMBERSHIP = "BryantModelMembership"
CLASSIFICATION = "BryantModelClassification"
THEOREMS = {
    TARGET: ("BryantVerification.Symmetry.steady_noncollapsed_homothetic_bryant",),
    MEMBERSHIP: (
        "BryantVerification.Symmetry.certifiedBryantModel3_steady_noncollapsed",
        "BryantVerification.Symmetry.certifiedBryantModel3_membership",
    ),
    CLASSIFICATION: (
        "BryantVerification.Symmetry.steady_noncollapsed_faithful_action",
        "BryantVerification.Symmetry.steady_noncollapsed_homothetic_bryant",
        "BryantVerification.Symmetry.certifiedBryantModel3_membership",
        "BryantVerification.Symmetry.certifiedBryantModel3_existence_and_uniqueness",
    ),
}
# These geometric ports intentionally omit the numerical model from the ordinary
# symmetry build. The model consumer needs their full R11 declarations.
FULL_MODEL = {
    "BryantVerification.BryantProfileStrict",
    "BryantVerification.GeometricScalarProfile",
    "BryantVerification.GeometricSolitonAutomatic",
    "BryantVerification.GeometricSolitonHomothety",
    "BryantVerification.TipUniqueness",
}
IMPORT = re.compile(r"^\s*(?:(?:public|private|meta)\s+)*import\s+([\w.]+)", re.M)


def model_sources(target=TARGET):
    files = {}
    pending = [target]
    while pending:
        module = pending.pop()
        if module in files:
            continue
        rel = Path(*module.split(".")).with_suffix(".lean")
        roots = [GEOMETRY / "model", GEOMETRY / "src", ROOT]
        if module in FULL_MODEL:
            roots = [ROOT]
        path = next((base / rel for base in roots if (base / rel).is_file()), None)
        if path is None:
            if module.startswith("Bryant"):
                raise FileNotFoundError(module)
            continue
        files[module] = path
        pending.extend(IMPORT.findall(path.read_text(encoding="utf-8-sig")))
    return files


def copy_if_changed(source, dest):
    if not dest.is_file() or source.read_bytes() != dest.read_bytes():
        dest.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(source, dest)


def prepare(work, target=TARGET):
    if (work / "lakefile.lean").exists() and not (work / "MODEL_SOURCES.json").is_file():
        raise ValueError(f"{work} already contains a separate Lake project")
    src = work / "src"
    sources = model_sources(target)
    for module, path in sources.items():
        dest = src / Path(*module.split(".")).with_suffix(".lean")
        copy_if_changed(path, dest)
    for name in ("lean-toolchain", "lake-manifest.json"):
        copy_if_changed(GEOMETRY / name, work / name)
    # Keep both dependency pins and the package name identical to the geometry lock.
    dsl = (GEOMETRY / "lakefile.lean").read_text(encoding="utf-8").split("@[default_target]")[0]
    model_modules = [name for name, path in sources.items() if path.parent == GEOMETRY / "model"]
    model_globs = ", ".join(f".one `{module}" for module in model_modules)
    (work / "lakefile.lean").write_text(dsl + f"""@[default_target]
lean_lib BryantModel where
  srcDir := "src"
  roots := #[`{target}]
  globs := #[{model_globs}, .one `BryantKappa, .one `BryantEternalFlow,
    .submodules `BryantSymmetry,
    .submodules `BryantVerification, .submodules `BryantUpstreamAdapter,
    .submodules `BryantKappa, .submodules `BryantEternalFlow]
""", encoding="utf-8")
    inputs = {module: {"path": path.relative_to(ROOT).as_posix(),
                       "sha256": hashlib.sha256(path.read_bytes()).hexdigest()}
              for module, path in sorted(sources.items())}
    (work / "MODEL_SOURCES.json").write_text(json.dumps(inputs, indent=2) + "\n", encoding="utf-8")
    return len(inputs)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--work", type=Path)
    group = parser.add_mutually_exclusive_group()
    group.add_argument("--membership", dest="target", action="store_const", const=MEMBERSHIP,
                       help="verify that the certified metric and potential satisfy SteadyNoncollapsed3")
    group.add_argument("--classification", dest="target", action="store_const", const=CLASSIFICATION,
                       help="verify existence and intrinsic uniqueness up to scale in one theorem")
    parser.set_defaults(target=TARGET)
    parser.add_argument("--runtime", type=Path, help="directory of the pinned Lean toolchain")
    parser.add_argument("--prepare-only", action="store_true")
    parser.add_argument("--fetch-cache", action="store_true")
    args = parser.parse_args()
    target = args.target
    directory = {TARGET: "model-comparison", MEMBERSHIP: "model-membership", CLASSIFICATION: "model-classification"}
    work = (args.work or GEOMETRY / ".lake" / directory[target]).resolve()
    count = prepare(work, target)
    print(f"Prepared {count} local modules in {work}", flush=True)
    if args.prepare_only:
        return
    env = dict(os.environ)
    env.pop("LEAN_PATH", None)
    env.pop("LEAN_SYSROOT", None)
    version = (GEOMETRY / "lean-toolchain").read_text().strip()
    if args.runtime:
        bin_dir = args.runtime.resolve() / "bin"
        lake = [str(bin_dir / ("lake.exe" if os.name == "nt" else "lake"))]
        env["PATH"] = str(bin_dir) + os.pathsep + env.get("PATH", "")
    else:
        lake = ["elan", "run", version, "lake"]
    def run(*cmd):
        return subprocess.run(lake + list(cmd), cwd=work, env=env, check=True)
    info = subprocess.check_output(lake + ["env", "lean", "--version"], cwd=work, env=env, text=True)
    if "version 4.33.1," not in info:
        raise RuntimeError(info)
    if args.fetch_cache:
        run("exe", "cache", "get")
    run("build", f"+{target}:olean")
    result = subprocess.run(lake + ["env", "lean", "--trust=0", f"src/{target}.lean"],
                            cwd=work, env=env, check=True, stdout=subprocess.PIPE,
                            stderr=subprocess.STDOUT, text=True, encoding="utf-8")
    print(result.stdout)
    for theorem in THEOREMS[target]:
        ax = re.search(rf"'{re.escape(theorem)}' depends on axioms:\s*\[([^\]]*)\]", result.stdout)
        if not ax or {name.strip() for name in ax[1].split(",")} - {"propext", "Classical.choice", "Quot.sound"}:
            raise RuntimeError(f"Missing axiom report or unexpected axioms for {theorem}")


if __name__ == "__main__":
    main()
