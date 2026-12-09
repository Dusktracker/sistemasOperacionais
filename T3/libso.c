//é o mesmo usuario.c do t2
//basicamente permite os programas de usuário fazerem system calls ao SO
#include "libso.h"

/*
funcao implementada em ulib.asm
ela realiza a chamada de sistema usando o trap 7
*/
int so_chama(int num, int a1, int a2);

//funcoes de comunicacao com o sistema operacional

/*
solicita ao sistema operacional que escreva um caractere
no console
o numero SO_ESCREVE identifica qual chamada de sistema
é pra realizar. O caractere fica no primeior arg e o segundo
argumento não é utilizado nessa operação
*/
void escreve(int c){
    so_chama(SO_ESCREVE, c, 0);
}

/*
solicita ao sistema operacional a leitura de um caractere
digitado no console.
SO_LE identifica a chamada de leitura
os dois args sao passados como zero porque não é preciso
fornecer informações adicionais

retorna o caractere lido
*/
int le(void){
    return so_chama(SO_LE, 0, 0);
}

/*
solicita a criacao de um novo processo

prog identifica qual programa será executada
arg é um argumento inicial que será entregue ao processo

retorna o PID do processo criar. Se a criacao falhar o kernal
retorna -1.
*/
int cria_proc(int prog, int arg){
    return so_chama(SO_CRIA_PROC, prog, arg);
}

/*
solicita que o sistema operacional finalize um processo

pid identifica qual processo deve ser finalizado.
o 2o arg não eh utilizado

retorna o resultado da syscall
*/
int mata_proc(int pid){
    return so_chama(SO_MATA_PROC, pid, 0);
}

/*
solicita que o processo atual espere pelo término de outro
processo

pid identifica o processo pelo qual deseja esperar.
o 2o arg nao eé utilizado

o processo pode ficar bloqueado até o processo indicado terminar
o resultado é devolvido pelo kernel
*/
int espera_proc(int pid){
    return so_chama(SO_ESPERA_PROC, pid, 0);
}


//funções auxiliares para simular trabalho da cpu

/*
executa uma quantidade de operações aritmeticas

o parametro n determina quantas vezes o laço será repetido
a variavel x acumula a soma dos valores de i

essa funcao nao realiza chamadas de sistema nem acessa o 
console. o objetivo eh apenas consumir tempo de cpu
*/
void calcula(int n){
    int x = 0;
    for(int i = 0; i < n; i++){
        x = x + i;
    }
}

/*
simula um processo que alterna entre processamento e 
operacoes de saida

c eh o caractere que sera escrito no console
rodadas determina quantas vezes o ciclo será repetido

em cada rodada:
1. executa calculos para consumir tempo de cpu
2. solicita ao SO a escrita de c

assim eh possivel observar o comportamento dos processo
durante a execução e chamadas de sistema.
*/
void trabalha(int c, int rodadas){
    for(int i = 0; i < rodadas; i++){
        calcula(400);
        escreve(c);
    }
}