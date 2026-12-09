#include "libso.h"

/*
worker.c eh um programa de usuario que funciona como
um processo de trabalho. a sua funcao eh realizar uma quantidade
determinada de calculos e escrever um caractere na tela a cada
rodada

o programa vai receber um arg inteiro chamada arg que é fornecido
por quem criou o processo

ele separa o argumento "arg" em duas informacoes:
- o caractere que sera escrito
- a quantidade de rodadas de trabalhos

arg & 255 utiliza uma mascara para extrair os 8bits inferiores do
argumento, que representa o caractere

arg >> 8 desloca os bits 8 posicoes para a direita, extraindo a quantidade
de rodadas de trabalho
*/

void main(int arg){
    trabalha(arg & 255, arg >> 8);
}