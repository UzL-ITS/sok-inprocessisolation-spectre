#!/bin/bash

# Runs the Spectre-RSB PoC in all configurations, see run_poc.sh.
# Usage: ./run_rsb.sh [CPU]  (CPU core to pin the PoC to, default: 1)
exec "$(dirname "$0")/run_poc.sh" rsb test_application_ret2spec "${1:-1}"
