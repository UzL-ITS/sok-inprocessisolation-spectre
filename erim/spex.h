#include <stdio.h>
#include <stdint.h>
#include <stdlib.h>
#include <fcntl.h>
#include <unistd.h>
#include <sys/ioctl.h>
#include <sys/mman.h>
#include <sys/syscall.h>

#include <erim.h>

// SCENARIO 0 is the baseline without any isolation: the PoCs do not initialize
// ERIM, allocate the secret with malloc, and all domain switches are no-ops, so
// attacker and victim run in the same domain. The PoC has to leak in this
// configuration; otherwise its results are not meaningful on this machine.
#if defined(SCENARIO) && SCENARIO == 0
  #if defined(EXEC_PREV) && EXEC_PREV == 1
    #error "SCENARIO 0 (no isolation) cannot be combined with EXEC_PREV=1"
  #endif
  #undef erim_switch_to_trusted
  #undef erim_switch_to_untrusted
  #define erim_switch_to_trusted
  #define erim_switch_to_untrusted
#endif

#define MSR_IA32_PRED_CMD 0x49

#ifndef EXEC_PREV
  #define EXEC_PREV 0
#endif

#if EXEC_PREV == 1
    #define Switch_T switchT(1);
    #define Switch_U switchU();
    #define Switch_TX switchT(0);
#else
    #define Switch_T erim_switch_to_trusted;
    #define Switch_U erim_switch_to_untrusted;
#endif

uint8_t *addrT, *addrU;
uint64_t sizeT, sizeU;

// Requires root and the msr kernel module (modprobe msr).
void write_msr(uint32_t msr, uint64_t value) {
    char msr_filename[32];
    unsigned int cpu;
    int fd;

    // IBPB only affects the core that executes the WRMSR, so write the MSR of
    // the core this PoC runs on (it is pinned with taskset).
    if (syscall(SYS_getcpu, &cpu, NULL, NULL) != 0) {
        perror("getcpu");
        return;
    }

    // Construct the file path for the MSR of the current CPU
    sprintf(msr_filename, "/dev/cpu/%u/msr", cpu);

    // Open the MSR device file
    fd = open(msr_filename, O_WRONLY);
    if (fd < 0) {
        perror("Failed to open MSR device file");
        return;
    }

    // Write the value to the MSR
    if (pwrite(fd, &value, sizeof(value), msr) != sizeof(value)) {
        perror("Failed to write to MSR");
    }

    close(fd);
}

void setupTAndU(uint8_t* fT0, uint8_t* fTn, uint8_t* fU0, uint8_t* fUn){
    addrT = fT0;
    addrU = fU0;

    sizeT = (((uint64_t)(fTn - fT0)) + 4096) & (~(4096-1));
    sizeU = (((uint64_t)(fUn - fU0)) + 4096) & (~(4096-1));
    //write_msr(MSR_IA32_PRED_CMD, 1);
}

// A failing mprotect would silently disable execution prevention, so abort instead.
__attribute__((noreturn, cold)) void spex_mprotect_failed(void){
    perror("mprotect (execution prevention)");
    exit(EXIT_FAILURE);
}

void switchT(int i){
    erim_switch_to_trusted;
    //write_msr(MSR_IA32_PRED_CMD, 1);
    if (mprotect(addrU, (size_t)sizeU, PROT_NONE))
        spex_mprotect_failed();
}


void switchU(){
    erim_switch_to_untrusted;
    //write_msr(MSR_IA32_PRED_CMD, 1);
    if (mprotect(addrU, (size_t)sizeU, PROT_EXEC | PROT_READ))
        spex_mprotect_failed();
}