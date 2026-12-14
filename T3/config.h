//define configuracoes escolhidas para a exec
#define CARGA_DEMANDA     1    /* 0 = Parte I (carrega tudo na criacao), 1 = Parte II (codigo por demanda) */
#define POLITICA          2    /* substituicao de pagina: 1 = FIFO, 2 = LRU por envelhecimento */
#define LIMITE_QUADROS    29    /* limite de quadros dos processos (0 = sem limite; pool total = 63) */
#define ENVELHECE_A_CADA  4    /* LRU: envelhece a cada N tiques */
#define ESCALONADOR       2    /* 1 = round-robin, 2 = prioridade */
#define QUANTUM           2
