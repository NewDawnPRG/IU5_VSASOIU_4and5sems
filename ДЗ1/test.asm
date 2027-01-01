// ============================================================
// test.asm — Comprehensive test for Custom Assembler
// Group: ИУ5-56Б, Variant 10
// Demonstrates: labels, comments (// and ;), decimal+hex constants,
//               pseudo-instructions (MOV, NOP), forward references
// ============================================================

; Compute sum 1+2+...+10, store result to MMIO port 0xFF

    LDI R1, 10              // counter (decimal)
    LDI R2, 0               // sum
    LDI R3, 0x01            // decrement constant (hex)

LOOP_START:
    ADD R2, R2, R1
    SUB R1, R1, R3
    JNZ R1, LOOP_START

    // --- Pseudo-instruction demo ---
    MOV R4, R2              // MOV → ADD R4, R2, R0
    NOP                     // NOP → ADD R0, R0, R0

    // --- Forward reference demo ---
    JMP DONE

DEAD_CODE:
    LDI R5, 0xFF
    STORE R5, 0xFE

DONE:
    STORE R4, 0xFF          // write result to MMIO port 0xFF
    LOAD R6, 0x20           // demo LOAD
    JZ R0, FINISH           // R0 == 0 → jump
    LDI R7, 0xAA            // skipped
FINISH:
    HALT