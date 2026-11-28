; ===== código gerado por mcc =====
.text
_f_main:
	push bp
	ld bp, sp
	sub sp, 14
	ld r0, 0
	st r0, (bp+-2)
	ld r0, 2
	push r0
	call _f_mancha_in
	add sp, 2
	st r0, (bp+-4)
	ld r0, (bp+-4)
	push r0
	ld r0, 2
	ld r1, r0
	pop r0
	and r0, r1
	st r0, (bp+-8)
_L4beebd62_4:
	ld r0, (bp+-8)
	push r0
	ld r0, 0
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc eq, _L4beebd62_6
	ld r0, 0
	jmp _L4beebd62_7
_L4beebd62_6:
	ld r0, 1
_L4beebd62_7:
	cmp r0, 0
	jmpc eq, _L4beebd62_5
	ld r0, (bp+-2)
	push r0
	ld r0, 1
	ld r1, r0
	pop r0
	add r0, r1
	st r0, (bp+-2)
	ld r0, 2
	push r0
	call _f_mancha_in
	add sp, 2
	st r0, (bp+-4)
	ld r0, (bp+-4)
	push r0
	ld r0, 2
	ld r1, r0
	pop r0
	and r0, r1
	st r0, (bp+-8)
	jmp _L4beebd62_4
_L4beebd62_5:
	ld r0, 1
	push r0
	call _f_mancha_in
	add sp, 2
	st r0, (bp+-6)
	ld r0, (bp+-2)
	push r0
	ld r0, 25173
	ld r1, r0
	pop r0
	mul r0, r1
	st r0, (bp+-10)
	ld r0, (bp+-6)
	push r0
	ld r0, 97
	ld r1, r0
	pop r0
	mul r0, r1
	st r0, (bp+-12)
	ld r0, (bp+-10)
	push r0
	ld r0, (bp+-12)
	ld r1, r0
	pop r0
	add r0, r1
	st r0, (bp+-14)
	ld r0, (bp+-14)
	push r0
	ld r0, 13849
	ld r1, r0
	pop r0
	add r0, r1
	st r0, (bp+-14)
	ld r0, (bp+-6)
	push r0
	call _f_print_int
	add sp, 2
	ld r0, 10
	push r0
	call _f_putchar
	add sp, 2
	ld r0, (bp+-2)
	push r0
	call _f_print_int
	add sp, 2
	ld r0, 10
	push r0
	call _f_putchar
	add sp, 2
	ld r0, (bp+-14)
	push r0
	call _f_print_int
	add sp, 2
	ld r0, 10
	push r0
	call _f_putchar
	add sp, 2
	ld r0, 0
	ld sp, bp
	pop bp
	ret
	ld sp, bp
	pop bp
	ret

.data

; ----- literais de string -----
