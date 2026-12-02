#!/bin/bash

# Usage: ./run.sh [--testing] [CPU]
# --testing builds the TESTING variant (attack within a single domain, should leak)
# The script stops at the first failing build or run.
TESTING=0
OUT=out.txt
N=20  # Set the number of executions
if [ "$1" = "--testing" ]; then
    TESTING=1
    OUT=out_testing.txt
    N=3
    shift
fi
CPU=${1:-1}

# rebuild
{ make clean && make SGX_DEBUG=0 TESTING=$TESTING; } || { echo "ERROR: build failed" >&2; exit 1; }

# sign enclave
cp Enclave_private_test.pem Enclave/Enclave_private_test.pem || { echo "ERROR: signing key missing, run setup.sh first" >&2; exit 1; }
$SGX_SIGN sign -key Enclave/Enclave_private_test.pem -enclave enclave.so -out enclave.signed.so -config Enclave/Enclave.config.xml || { echo "ERROR: signing the enclave failed (is SGX_SIGN set?)" >&2; exit 1; }


# clear output file
echo "" > $OUT

dots=""
# run multiple times (on errors, the app waits for a key press, so it gets no input)
for i in $(seq 1 $N); do
    taskset -c "$CPU" ./app < /dev/null >> $OUT || { echo -e "\nERROR: run $i of ./app failed, see $OUT" >&2; exit 1; }
    dots+="."
    echo -ne "\rProgress$dots"
done
