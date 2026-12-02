#!/bin/bash

# Runs the Spectre-BTB PoC in all configurations, see run_poc.sh.
# Usage: ./run_btb.sh [CPU]  (CPU core to pin the PoC to, default: 1)
exec "$(dirname "$0")/run_poc.sh" btb test_application_btb "${1:-1}"
