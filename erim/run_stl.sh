#!/bin/bash

# Runs the Spectre-STL PoC in all configurations, see run_poc.sh.
# Usage: ./run_stl.sh [CPU]  (CPU core to pin the PoC to, default: 1)
exec "$(dirname "$0")/run_poc.sh" stl test_application_stl "${1:-1}"
