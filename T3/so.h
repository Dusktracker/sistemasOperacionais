// so.h: n de system calls, dos programas e configuracao
#include "config.h" 
#define SO_LE          1
#define SO_ESCREVE     2
#define SO_CRIA_PROC   3
#define SO_MATA_PROC   4
#define SO_ESPERA_PROC 5

//No de cada programa no disco: e a ordem dada ao mkdisco no Makefile
#define PROG_INIT          0
#define PROG_WORKER        1
#define PROG_PAI           2
#define PROG_TESTE_ESCRITA 3
#define PROG_TESTE_PAGINA  4
#define PROG_VARRE         5

//config(cada #ifndef permite mudar sem editar o arquivo)
#ifndef ESCALONADOR
#define ESCALONADOR 2 //1 = circular, 2 = prioridade
#endif

#ifndef QUANTUM
#define QUANTUM 2 //em tiques
#endif

#ifndef TICKS
#define TICKS 10000 //instrucoes por tick (t3: 10000; COM 5000 o tratador do relogio com LRU nao cabe no periodo)
#endif

#define NPILHA 2 //paginas por pilha de processo(512 bytes cada)
#define PAG_PILHA   (128 - NPILHA)  /* 1a pagina virtual de dados da pilha (126) */
#define TOPO_PILHA  0xFFFE             /* endereco virtual do topo: ultima palavra da pagina 127
                                       (pilha cresce para baixo) */
#ifndef CARGA_DEMANDA
#define CARGA_DEMANDA 1 //0 = parte 1(carrega tudo na criacao); 1 = parte 2 (código por demanda)
#endif

#ifndef POLITICA
#define POLITICA 2 //substituicao de pagina: 1 = FIFO, 2 = LRU (envelhecimento)
#endif

#ifndef LIMITE_QUADROS
#define LIMITE_QUADROS 0 //limite artificial de quadros dos processos; 0 = sem limite
#endif

#ifndef ENVELHECE_A_CADA
#define ENVELHECE_A_CADA 1 //LRU: envelhece os contadores a cada N tiques
#endif
