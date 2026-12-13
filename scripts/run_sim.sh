#!/usr/bin/env bash
# Simulate the buffer with the IHP SG13G2 PDK and check the result.

# Stop on the first error, on unset variables, and on failed pipes.
set -euo pipefail

# The PDK location comes from the image. Fail early with a clear message.
: "${PDK_ROOT:?PDK_ROOT is not set}"
: "${PDK:?PDK is not set}"
SPICEINIT="$PDK_ROOT/$PDK/libs.tech/ngspice/.spiceinit"
[[ -f "$SPICEINIT" ]] || { echo "ERROR: $SPICEINIT not found" >&2; exit 1; }

# Work in the sim folder, wherever the script is called from.
cd "$(dirname "$0")/../sim"
mkdir -p results

# Load the compiled PSP models and the model search path.
cp "$SPICEINIT" .spiceinit

# Simulate in batch mode and keep the log.
ngspice -b buffer_tb.spice | tee results/ngspice.log

# Decide PASS or FAIL. Its exit code becomes the exit code of this script.
python3 ../scripts/check_buffer.py results/vtc.txt
