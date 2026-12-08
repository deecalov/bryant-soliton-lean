"""Verify the English source closure and its correspondence to the December kernel record."""
import hashlib
import json
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))
from build_model_comparison import CLASSIFICATION, model_sources


def sha256(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def sources_hash(sources):
    encoded = json.dumps(sources, sort_keys=True, separators=(",", ":")).encode("utf-8")
    return hashlib.sha256(encoded).hexdigest()


def check_comment_translation(path, record):
    data = path.read_bytes()
    if hashlib.sha256(data).hexdigest() != record["english_sha256"]:
        raise SystemExit(f"Translated source differs from its verified bytes: {path.name}")
    digest = hashlib.sha256()
    end = 0
    for start, stop in record["english_comment_byte_ranges"]:
        if not (end <= start < stop <= len(data)) or data[start:start+2] != b"/-" or data[stop-2:stop] != b"-/":
            raise SystemExit(f"Invalid comment boundary in {path.name}")
        segment = data[end:start]
        digest.update(len(segment).to_bytes(8, "big"))
        digest.update(segment)
        end = stop
    tail = data[end:]
    digest.update(len(tail).to_bytes(8, "big"))
    digest.update(tail)
    if digest.hexdigest() != record["unchanged_segments_sha256"]:
        raise SystemExit(f"Content outside translated comments differs in {path.name}")


def main():
    record = json.loads((ROOT / "geometry/provenance/R24_MODEL_CLASSIFICATION_20261205.json").read_bytes())
    verified = record["model_sources"]
    sources = {
        module: {"path": path.relative_to(ROOT).as_posix(), "sha256": sha256(path)}
        for module, path in model_sources(CLASSIFICATION).items()
    }
    edition = json.loads((ROOT / "materials/english-source-map.json").read_bytes())
    if len(sources) != verified["local_modules"] or sources_hash(sources) != edition["english_classification_sources_sha256"]:
        raise SystemExit("The English classification sources differ from their verification record")
    changes = edition["files"]
    for path, change in changes.items():
        check_comment_translation(ROOT / path, change)
    historical = {
        module: {"path": row["path"], "sha256": changes[row["path"]]["historical_sha256"]}
        if row["path"] in changes else row
        for module, row in sources.items()
    }
    if sources_hash(historical) != verified["sha256_sorted_compact_json"]:
        raise SystemExit("The reconstructed source manifest differs from the original kernel record")
    if sha256(ROOT / "geometry/lake-manifest.json") != verified["geometry_dependency_lock_sha256"]:
        raise SystemExit("The geometry dependency lock differs from the verified lock")
    geometry_record = json.loads((ROOT / "geometry/provenance/R24_CLASSIFICATION_20261203.json").read_bytes())
    registered = geometry_record["geometry_inputs"]["registry"]
    inventory = json.loads((ROOT / registered["path"]).read_bytes())
    archived = inventory["historical_registry"]
    if sha256(ROOT / archived["path"]) != archived["sha256"] or archived["sha256"] != registered["sha256"]:
        raise SystemExit("The archived geometry registry differs from the December verification record")
    for path, digest in record["prior_receipts"].items():
        if sha256(ROOT / path) != digest:
            raise SystemExit(f"Historical record differs: {path}")
    print(f"Matched {len(sources)} classification sources in both editions, "
          f"the dependency lock and {len(record['prior_receipts'])} historical records.")


if __name__ == "__main__":
    main()
