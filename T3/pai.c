#include "libso.h"

/*
programa de usuario que cria um processo filho
e realiza seu proprio trabalho enquanto o filho executa

depois, aguarda a finalizacao do flho e escreve um caractere na
tela para indicar que terminou
*/
void main(int arg){

    /*
    cria um novo processo utilizando o programa worker

    PROG_WORKER identifica qual programa sera executado
    'f' | (3<<8) representa o argumento enviado ao worker
    - caractere 'f'
    - 3 rodadas de trabalho.

    a funcao retorna o PID do processo criado
    */
    int p = cria_proc(PROG_WORKER, 'f' | (3 << 8));


    /*
    o processo pai realiza seu proprio trabalho: uma rodada
    de trabalho utilizando o caractere P

    enquanto isso, o processo filho tambem pode executar, conforme
    o escalonamento do SO
    */
    trabalha('P', 1);

    /*
    aguarda a finalizacao do processo filho
    */
    espera_proc(p);

    /*
    dps que o filho termina o processo pai escreve na tela
    */
    escreve('p');
}