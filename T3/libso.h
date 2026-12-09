/* libso.h - bibliotecas de system calls */
#include "so.h"

void escreve(int c);
int le(void);
int cria_proc(int prog, int arg);
int mata_proc(int pid);
int espera_proc(int pid);
void calcula(int n);
void trabalha(int c, int rodadas);
