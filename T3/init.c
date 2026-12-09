#include "libso.h"


/*
init.c eh o programa inicial do sistema

a funcao dele eh criaros demais processos que serao executados
durante os testes do SO

depois ele aguarda a finalizacao de todos eles e escreve uma quebra 
de linha na tela
*/

void main(int arg){
    /*
    variavel que armazenam os PIDs dos processos criados

    cada chamada de cria_proc retorna o PID do processo criado
    */
    int pa, pb, pc, pp, pe, pg, pv, pw;

    /*
    cria tres processos utilizando o mesmo programa(worker), mas
    passando argumentos !=

    o 1o argumento identifica qual programa sera executado, e o
    2o contem as informacoes que serao recebidas pelo processo
    */
    pa = cria_proc(PROG_WORKER, 'A' | (6 << 8));
    pb = cria_proc(PROG_WORKER, 'B' | (6 << 8));
    pc = cria_proc(PROG_WORKER, 'C' | (2 << 8));

    /*
    cria um processo que executa o programa pai.c
    */
    pp = cria_proc(PROG_PAI, 0);

    /*
    cria um processo de teste que tenta escrever em uma pagina
    de memoria somente leitura

    o comportamento esperado é a ocorrencia da excecao 1, que
    provoca a finalizacao do processo
    */
    pe = cria_proc(PROG_TESTE_ESCRITA, 0);

    /*
    cria um processo de teste que acessa uma pagina de memoria
    que nao esta mapeada

    o comportamento esperado é a ocorrencia da excecao 5, que
    provoca a finalizacao do processo
    */
    pg = cria_proc(PROG_TESTE_PAGINA, 0);

    /*
    cria dois processos que executam o programa varre.c

    eles recebem argumentos diferentes (3 e 5), utilizados 
    pelo programa para realizar seus testes de varredura
    de paginas de codigo
    */
    pv = cria_proc(PROG_VARRE, 3);
    pw = cria_proc(PROG_VARRE, 5);

    /*
    aguarda a finalizacao dos processos criados

    espera_proc recebe o PID de um processo e faz com
    que o processo atual espere enquanto aquele processo 
    estiver em execucao

    assim o init so continua depoisq ue todos os processos forem
    finalizados
    */
    espera_proc(pa);
    espera_proc(pb);
    espera_proc(pc);
    espera_proc(pp);
    espera_proc(pe);
    espera_proc(pg);
    espera_proc(pv);
    espera_proc(pw);
    escreve('\n');
}