#!/bin/bash

# Usage: ./run.sh [CPU]
CPU=${1:-1}

# rebuild
{ make clean && make SGX_DEBUG=0; } || { echo "ERROR: build failed" >&2; exit 1; }

cp Enclave_private_test.pem Enclave/Enclave_private_test.pem || { echo "ERROR: signing key missing, run setup.sh first" >&2; exit 1; }
$SGX_SIGN sign -key Enclave/Enclave_private_test.pem -enclave enclave.so -out enclave.signed.so -config Enclave/Enclave.config.xml || { echo "ERROR: signing the enclave failed (is SGX_SIGN set?)" >&2; exit 1; }

# clear output file
echo "" > out.txt

# run multiple times
N=100  # Set the number of executions
for i in $(seq 1 $N); do
    taskset -c "$CPU" ./app < /dev/null >> out.txt || { echo "ERROR: run $i of ./app failed, see out.txt" >&2; exit 1; }
done