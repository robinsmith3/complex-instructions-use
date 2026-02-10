; simple_complex.s
; AArch64 example using some more advanced/complex instructions
; Assemble: as -o simple_complex.o simple_complex.s
; Link:     ld -o simple_complex simple_complex.o -lSystem \
;              -syslibroot `xcrun -sdk macosx --show-sdk-path` \
;              -e _start -arch arm64
; Run:      ./simple_complex

.global _start
.align 4

_start:
    ; 1. Load large 64-bit immediate with movz + movk (multi-part)
    movz    x0, #0xABCD, lsl #48
    movk    x0, #0x1234, lsl #32
    movk    x0, #0x5678, lsl #16
    movk    x0, #0x9ABC

    ; 2. Unsigned multiply high (upper 64 bits of 128-bit product)
    ;    Use movz/movk for large constants
    movz    x1, #0x01E2, lsl #48
    movk    x1, #0x40F0, lsl #32
    movk    x1, #0x3C1D, lsl #16
    movk    x1, #0x08B7                 ; ≈ 1234567890123

    movz    x2, #0x0900, lsl #48
    movk    x2, #0xE7E0, lsl #32
    movk    x2, #0xB6E1, lsl #16
    movk    x2, #0xA5CB                 ; ≈ 9876543210987

    umulh   x3, x1, x2                  ; x3 = high 64 bits of x1 × x2

    ; 3. Sign-extend word and zero-extend byte
    sxtw    x4, w3                      ; sign-extend 32-bit → 64-bit
    uxtb    x5, w0                      ; zero-extend lowest 8 bits

    ; 4. Bit reverse + count leading zeros
    rbit    x6, x0                      ; reverse all 64 bits
    clz     x7, x6                      ; count leading zeros in reversed value

    ; 5. Pair load/store demo
    stp     x6, x7, [sp, #-16]!         ; push two registers
    ldp     x8, x9, [sp], #16           ; pop them back

    ; 6. Conditional using subs
    subs    x10, x8, x9                 ; x10 = x8 - x9, set flags
    b.eq    equal_case
    b       not_equal

equal_case:
    mov     x0, #42
    b       exit

not_equal:
    mov     x0, #99

exit:
    mov     x16, #1                     ; sys_exit
    svc     #0x80
