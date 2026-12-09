; crt0.asm - código de inicialização (C Runtime 0) dos programas de usuário.
; fica sempre no endereço virtual 0 (início do programa).
; faz a ponte entre o Sistema Operacional (SO) e a função main(int arg) em C.
; pois o SO nao sabe pular direto para a main() sozinho
; entao ele pega o argumento que o SO deixou pronto e entrega pra main()
; roda a main()
; quando a main() der return, avisa o SO que o programa acabou para ele ser fechado da memoria
; (evitando que a cpu continue lendo lixo)

        .text
_start:
        push    r0  ; Empilha r0 (valor que o SO deixou pronto) para passar como parâmetro 'arg' para a main
        call    _f_main     ; Chama a função main() do programa
        add     sp, 2   ; Desempilha o argumento 'arg' (ajusta o ponteiro da pilha SP de volta)
        ld      r0, 4   ; Coloca o código da chamada de sistema 4 (SO_MATA_PROC) em r0
        ld      r1, 0   ; Coloca 0 em r1 (indica que o processo quer matar a si mesmo)
        trap    7   ; Chama o SO para executar o encerramento do processo
_start_fim:
        jmp     _start_fim  ; Loop infinito caso o SO demore ou falhe em matar o processo (evita ler lixo de memória)