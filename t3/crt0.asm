; crt0.asm - SEMPRE o primeiro arquivo de um programa de usuario: fica no
; endereco virtual 0. O SO coloca o argumento em r0; main(int arg) o recebe.
; Quando main retorna, o programa pede a propria morte (SO_MATA_PROC, pid 0).
        .text
_start:
        push    r0
        call    _f_main
        add     sp, 2
        ld      r0, 4
        ld      r1, 0
        trap    7
_start_fim:
        jmp     _start_fim
