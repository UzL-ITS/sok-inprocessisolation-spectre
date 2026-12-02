#!/bin/bash

# Runs the Spectre-PHT PoC in all configurations, see run_poc.sh.
# Usage: ./run_pht.sh [CPU]  (CPU core to pin the PoC to, default: 1)
exec "$(dirname "$0")/run_poc.sh" pht test_application_pht "${1:-1}"
