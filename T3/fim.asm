; fim.asm - SEMPRE o ultimo arquivo do kernel: informa onde a imagem do kernel termina
        .text
_f_fim_kernel:
        ld      r0, _fim_kernel_marca
        ret
_fim_kernel_marca:
