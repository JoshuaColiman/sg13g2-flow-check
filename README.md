# sg13g2-flow-check

![SG13G2 regression](https://github.com/JoshuaColiman/sg13g2-flow-check/actions/workflows/regression.yml/badge.svg)

A small, versioned IC design environment for the IHP SG13G2 open PDK.
Every tool version is pinned, version drift is detected, and the environment is
validated with a test circuit (a CMOS buffer) on every change.

The circuit is deliberately simple. The point is the environment around it.

## How it works

| Step | File | What it does |
|---|---|---|
| Declare | `versions.env` | Image tag + digest and PDK, single source of truth |
| Lock | `versions.lock`, `scripts/versions.sh` | Exact tool versions of the last tested environment, drift check |
| Test | `sim/buffer_tb.spice`, `scripts/run_sim.sh`, `scripts/check_buffer.py` | DC sweep of a buffer, numeric PASS/FAIL |
| Automate | `.github/workflows/regression.yml` | Version check + test on every push, pull request and every Monday |

## Run it locally

```bash
source versions.env
docker run --rm -e PDK=$PDK -v "$PWD":/foss/designs/demo "$IMAGE@$IMAGE_DIGEST" --skip bash demo/scripts/versions.sh --check
docker run --rm -e PDK=$PDK -v "$PWD":/foss/designs/demo "$IMAGE@$IMAGE_DIGEST" --skip bash demo/scripts/run_sim.sh
```

## How to upgrade a tool or the image

1. Create a branch, for example `upgrade/iic-osic-tools-2026.12`.
2. Change `IMAGE_TAG` and `IMAGE_DIGEST` in `versions.env`.
3. Run the test circuit. If it passes, run `scripts/versions.sh --write`.
4. Commit `versions.env` and `versions.lock` together and open a pull request.
5. Merge only when CI is green, then tag the release (`git tag env-2026.12`).

## Findings

- The image ships newer tools than the PDK's `versions.txt` lists (for example ngspice 47 vs 43, KLayout 0.30.14 vs 0.30.5). The buffer test passes with the newer set. See `docs/version-check.md`.
- In SG13G2, `.spiceinit` loads the compiled PSP models (OSDI) and sets the model search path; the `.lib` line in the netlist loads the parameters for the chosen corner.
- The same image digest passes on Apple Silicon (arm64) and on GitHub runners (x86_64).

## Next steps

- Transient simulation (propagation delay) and process corners (ss, ff)
- KLayout DRC on a small layout
- A small digital block through LibreLane

## Change log

| Date | Problem | Cause | Fix |
|---|---|---|---|
| 2026-12-12 | `docker info` failed | Docker engine not running | Start Docker Desktop |
| 2026-12-13 | File created in container was missing on the host | Folder not mounted | Use `-v "$PWD":/foss/designs/demo` |
| 2026-12-13 | CI warning, Node 20 deprecated | Old action versions | Update actions to their latest major versions |
| 2026-12-13 | CI failed instantly, "workflow file issue" | A stray paste ended up inside the workflow file | `git diff` against the last green commit, restored the file with `git checkout 712ec41 -- <file>` |
