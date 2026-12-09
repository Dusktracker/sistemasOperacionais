#include "libso.h"
/* 
acessa pagina nao mapeada (tipo 0): excecao 5 
provocando uma exceção de pagina para testar o tratamento
de memória virtual do SO
*/
void main(int arg)
{
    int *p;             //declara um ponteiro para inteiro
    p = (int *) 0x4000; //faz p apontar para o endereco 0x4000
    *p = 1;             //tenta escrever o valor 1 nesse endereco, mas como
                        //a pagina nao esta mapeada, gera excecao 5
                        
    escreve('Y');   /* nunca deve aparecer */
}
