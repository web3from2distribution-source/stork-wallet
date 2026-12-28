import json
from pathlib import Path
import sys


ROOT = Path(__file__).resolve().parents[1]


def main():
    truth = json.loads((ROOT / "DEPLOYED_TRUTH.json").read_text())
    manifest = json.loads((ROOT / "PACK_MANIFEST.json").read_text())

    if truth.get("exactMatch") != "PENDING_AUTHORITATIVE_SOURCES_AND_ARTIFACTS":
        raise ValueError("deployment truth must not claim exact-match verification")
    if manifest.get("status") != "BLOCKED":
        raise ValueError("pack status must remain BLOCKED until current source/build inputs exist")
    for key in ("sourceRevision", "pack", "sourceHashes", "bytecodeHashes"):
        if manifest.get(key) is not None:
            raise ValueError(f"blocked manifest must not invent {key}")
    if manifest.get("sourceRepository") != "web3from2distribution-source/wots-post-quantum-evm-wallet":
        raise ValueError("unexpected authoritative source repository")
    if not manifest.get("reason"):
        raise ValueError("blocked manifest must explain the missing inputs")

    print("BLOCKED (expected): no current split-generation pack or bytecode is available to compare.")
    return 1


if __name__ == "__main__":
    try:
        sys.exit(main())
    except (OSError, ValueError, json.JSONDecodeError) as exc:
        print(f"FAIL: {exc}", file=sys.stderr)
        sys.exit(1)
