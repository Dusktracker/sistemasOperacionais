#include <stdio.h>
#include <stdlib.h>

#include "cpu.h"
#include "dispositivos.h"
#include "memoria.h"
#include "objeto.h"

#define LIMITE_INSTRUCOES 20000000L

int main(int argc, char **argv)
{
    mem_t *mem;
    disp_t *disp;
    cpu_t *cpu;
    simbolo_t *simbolos = NULL;
    char erro[256];
    int tamanho_saida = 0;
    long instrucoes;
    const char *saida;
    int parada;

    if (argc != 3) {
        fprintf(stderr, "uso: %s kernel.mob disco.img\n", argv[0]);
        return 1;
    }

    mem = mem_cria();
    if (mem == NULL) {
        fprintf(stderr, "erro: nao foi possivel alocar a memoria\n");
        return 1;
    }

    disp = disp_cria(mem);
    if (disp == NULL) {
        fprintf(stderr, "erro: nao foi possivel criar os dispositivos\n");
        mem_destroi(mem);
        return 1;
    }
    if (!disp_monta_disco(disp, 0, argv[2], erro, sizeof(erro))) {
        fprintf(stderr, "erro ao montar o disco: %s\n", erro);
        disp_destroi(disp);
        mem_destroi(mem);
        return 1;
    }
    if (!obj_carrega(argv[1], mem, &simbolos, erro, sizeof(erro))) {
        fprintf(stderr, "erro ao carregar o kernel: %s\n", erro);
        disp_destroi(disp);
        mem_destroi(mem);
        return 1;
    }
    obj_libera_simbolos(simbolos);

    cpu = cpu_cria(mem, disp);
    if (cpu == NULL) {
        fprintf(stderr, "erro: nao foi possivel criar a CPU\n");
        disp_destroi(disp);
        mem_destroi(mem);
        return 1;
    }

    cpu_liga(cpu);
    while (!cpu_parada(cpu) && cpu_num_instrucoes(cpu) < LIMITE_INSTRUCOES) {
        cpu_executa_1(cpu);
    }

    instrucoes = cpu_num_instrucoes(cpu);
    saida = console_saida(disp, &tamanho_saida);
    if (tamanho_saida > 0) {
        fwrite(saida, 1, (size_t) tamanho_saida, stdout);
    }
    printf("\n[SIMULADOR] instrucoes executadas: %ld\n", instrucoes);

    if (!cpu_parada(cpu)) {
        fprintf(stderr, "aviso: simulacao atingiu o limite de %ld instrucoes\n",
                LIMITE_INSTRUCOES);
    }
    parada = cpu_parada(cpu);

    cpu_destroi(cpu);
    disp_destroi(disp);
    mem_destroi(mem);
    return parada ? 0 : 2;
}
