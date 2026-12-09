#include "libso.h"
/*
escreve na pagina de dados 0, que eh so-leitura(tipo 1): excecao 1
o programa tenta escrever em uma pagina que existe, mas que é somente
leitura
*/

void main(int arg){
    int *p; //declara um ponteiro para inteiro
    p = 0; //faz p apontar para o endereco 0
    *p = 1; //tenta escrever o valor 1 no endereço, mas como eh somente leitura
            //gera exceção 1
            
    escreve('X'); //nunca deve aparecer
}
