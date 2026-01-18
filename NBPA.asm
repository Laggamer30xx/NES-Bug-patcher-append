; NES Bug Patcher Append
; A simple NES ROM that disables the lockout chip and initializes the system.

    .inesprg 1        ; 1 PRG ROM bank (16KB)
    .ineschr 1        ; 1 CHR ROM bank (8KB)
    .inesmap 0        ; Mapper 0 (NROM)
    .inesmir 1        ; Vertical mirroring

    .org $C000        ; Start of PRG ROM

RESET:
    SEI               ; Disable interrupts
    CLD               ; Clear decimal mode
    LDX #$40          ; Set stack pointer
    TXS               ; Transfer X to stack pointer
    INX               ; Set X to 0x01 for later use

    ; Disable the lockout chip (CIC)
    LDA #$00
    STA $2000         ; Disable NMI
    STA $2001         ; Disable rendering
    STA $4010         ; Disable DMC IRQs
    LDA #$80
    STA $4017         ; Disable APU frame IRQs

    ; Wait for a few frames to stabilize
WaitLoop:
    BIT $2002         ; Read PPU status to reset the vblank flag
    BPL WaitLoop      ; Wait for vblank

    ; Clear RAM
    LDA #$00
    STA $0200         ; Clear a portion of RAM
    STA $0300         ; Clear another portion of RAM

    ; Infinite loop to keep the program running
ForeverLoop:
    JMP ForeverLoop

    .org $FFFA        ; Interrupt vectors
    .dw NMI           ; NMI vector
    .dw RESET         ; Reset vector
    .dw 0             ; IRQ/BRK vector

NMI:
    RTI               ; Return from NMI