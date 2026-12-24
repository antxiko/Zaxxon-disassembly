; ==========================================================================
; Zaxxon - ROM de 32 KB
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x04000


; ----------------------------------------------------------------------
; Direcciones que solo aparecen como VALOR -en un `ld`, no en
; un salto-: son punteros que el codigo se pasa o numeros que
; casualmente coinciden con una direccion. No hay nada que
; trazar en ellas; el equ existe para que el listado ensamble.
; ----------------------------------------------------------------------
l4a99h:	equ 0x04a99
l68edh:	equ 0x068ed

; ----------------------------------------------------------------------
; DATOS cabecera: "AB", la direccion de INIT (0x4010) y doce ceros: ni CALL,
;   ni DEVICE, ni BASIC
;   0x4000..0x4010  (16 bytes)
DATA_cabecera:
	defb 041h,042h	; 4000
	defw 04010h	; 4002  -> init
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4004  ............

; ======================================================================
; CODIGO 0x4010..0x4042  (50 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== ARRANQUE =====
; ----------------------------------------------------------------------
init:		; INIT: la BIOS salta aqui
	di			;4010   ; nada de interrupciones mientras se prepara todo
	ld sp,0e500h		;4011   ; la pila, justo debajo de las rutinas que iran a 0xE600
	im 1		;4014   ; las interrupciones, siempre a 0x0038
	call 00138h		;4016   ; BIOS RSLREG - Reads the primary slot register | en que ranura esta puesta la pagina 1, o sea, este cartucho
	and 00ch		;4019   ; los dos bits de la pagina 1
	rrca			;401b
	rrca			;401c
	ld h,080h		;401d   ; la otra mitad del cartucho, 0x8000-0xBFFF...
	call 00024h		;401f   ; BIOS ENASLT - Switches to specified slot and page definitively | ...se conecta en la misma ranura
	ld a,0c3h		;4022   ; el codigo de "jp"
	ld (0fd9ah),a		;4024   ; H.KEYI: el gancho de cada interrupcion
	ld hl,04290h		;4027   ; la rutina de cada cuadro
	ld (0fd9bh),hl		;402a   ; el salto queda en "jp 4290"
	jp prepara_todo		;402d   ; salta por encima de las dos tablas de registros
registros_juego:		; Los ocho registros del VDP para la partida: SCREEN 2 y sprites de 16 x 16
	ld hl,04042h		;4030   ; las ocho parejas de la partida
	ld b,010h		;4033   ; dieciseis bytes: valor y numero de registro
	ld a,(00006h)		;4035   ; el puerto del VDP, preguntado a la BIOS en 0x0006
	inc a			;4038   ; el de ordenes es el siguiente al de datos
	ld c,a			;4039
L_403A:
	ld a,(hl)			;403a
	out (c),a		;403b   ; valor y registro, uno detras de otro
	nop			;403d   ; un respiro para el VDP
	inc hl			;403e
	djnz L_403A		;403f   ; hasta los dieciseis
	ret			;4041

; ----------------------------------------------------------------------
; DATOS regs_juego: Ocho parejas (valor, registro + 80): R0=02 R1=82 R2=0E
;   R3=FF R4=03 R5=76 R6=03 R7=00
;   0x4042..0x4052  (16 bytes)
DATA_regs_juego:
	defb 002h,080h	; 4042
	defb 082h,081h	; 4044
	defb 00eh,082h	; 4046
	defb 0ffh,083h	; 4048
	defb 003h,084h	; 404a
	defb 076h,085h	; 404c
	defb 003h,086h	; 404e
	defb 000h,087h	; 4050

; ----------------------------------------------------------------------
; DATOS regs_titulo: Lo mismo para la presentacion, en SCREEN 1: R0=00 R1=82
;   R2=01 R3=1E R4=01 R5=0E R6=00 R7=00
;   0x4052..0x4062  (16 bytes)
DATA_regs_titulo:
	defb 000h,080h	; 4052
	defb 082h,081h	; 4054
	defb 001h,082h	; 4056
	defb 01eh,083h	; 4058
	defb 001h,084h	; 405a
	defb 00eh,085h	; 405c
	defb 000h,086h	; 405e
	defb 000h,087h	; 4060

; ======================================================================
; CODIGO 0x4062..0x4135  (211 bytes)
; ======================================================================


prepara_todo:		; Lo que se hace una sola vez al encender
	di			;4062
	ld hl,0e000h		;4063   ; 0x1A0 bytes de variables, a cero: tambien el record
	ld de,0e001h		;4066   ; 0xE001: el record
	ld bc,0019fh		;4069   ; 0x1A0 bytes
	ld (hl),000h		;406c
	ldir		;406e
	call rutinas_a_la_ram		;4070   ; las rutinas de VRAM, a la RAM
	call calla_canales		;4073   ; las tres voces, calladas
	ld a,082h		;4076   ; y la peticion de silencio
	ld (0e7b0h),a		;4078   ; suena: silencio
	call espera		;407b   ; una espera de dos vueltas
	ld hl,04135h		;407e   ; el sonido de los motores empieza en estos quince bytes
	ld de,0e7a0h		;4081   ; van a la RAM porque la altura de la nave los cambia
	ld bc,0000fh		;4084   ; 15 bytes
	ldir		;4087   ; a 0xE7A0
	di			;4089
	call registros_juego		;408a

; ----------------------------------------------------------------------
; ===== LA PRESENTACION =====
; ----------------------------------------------------------------------
a_la_presentacion:		; Vuelta al titulo: despues de cada partida y de cada demostracion
	call limpia_variables		;408d   ; todo a cero menos el record
	di			;4090
	ld hl,04052h		;4091   ; las ocho parejas de la presentacion
	ld b,010h		;4094
	ld a,(00006h)		;4096
	inc a			;4099
	ld c,a			;409a
L_409B:
	ld a,(hl)			;409b
	out (c),a		;409c   ; una pareja
	nop			;409e
	inc hl			;409f
	djnz L_409B		;40a0
	call carga_presentacion		;40a2   ; letras y logotipo
	call borra_presentacion		;40a5   ; la pantalla, en blanco
	call quita_sprites_presentacion		;40a8   ; los sprites, fuera
	push bc			;40ab
	ld a,(00006h)		;40ac   ; el puerto de ordenes del VDP
	inc a			;40af
	ld c,a			;40b0
	ld a,0e2h		;40b1   ; R1 = E2: pantalla encendida e interrupcion en marcha
	out (c),a		;40b3
	pop bc			;40b5
	push bc			;40b6
	ld a,(00006h)		;40b7   ; el puerto de ordenes del VDP
	inc a			;40ba
	ld c,a			;40bb
	ld a,081h		;40bc   ; al registro 1
	out (c),a		;40be
	pop bc			;40c0
	ei			;40c1
	call titulo		;40c2   ; el titulo; vuelve cuando se pulsa disparo o acaba la demostracion
	jr c,a_la_presentacion		;40c5   ; con acarreo, era la demostracion: otra vez el titulo

; ----------------------------------------------------------------------
; ===== EMPIEZA LA PARTIDA =====
; ----------------------------------------------------------------------
	call registros_juego		;40c7   ; el VDP, en SCREEN 2
	xor a			;40ca   ; cero
	ld (0e004h),a		;40cb   ; los puntos, a cero
	ld (0e005h),a		;40ce
	ld (0e006h),a		;40d1   ; 0xE006: los puntos, las dos cifras altas
	ld a,001h		;40d4   ; ronda 1
	ld (0e007h),a		;40d6   ; 0xE007: la ronda
	call carga_partida		;40d9   ; dibujos, colores y sprites de la partida
	xor a			;40dc
	ld (0e132h),a		;40dd   ; sin pausa
	ld a,003h		;40e0   ; fase 1 y ya preparada (bit 0): por eso la primera no pasa por 0x4A11
	ld (0e00ch),a		;40e2   ; 0xE00C: primera fortaleza, ya preparada
	ld hl,0e000h		;40e5   ; el bit 6 dice que hay partida
	set 6,(hl)		;40e8   ; bit 6: hay partida
	call pinta_marcadores		;40ea   ; los marcadores
	call letrero_game_start		;40ed   ; "GAME START"
	call empieza_partida		;40f0   ; naves, combustible y ritmos
	ld a,081h		;40f3   ; la musica de la fortaleza
	ld (0e7b0h),a		;40f5   ; suena: la musica de la fortaleza

; ----------------------------------------------------------------------
; ===== EL BUCLE DE LA PARTIDA =====
; Cada vuelta espera a la interrupcion siguiente. En el espacio sale una por cuadro; en las fortalezas, con tanto caracter que leer de la VRAM, dura dos o tres (2,4 de media, work/ritmo.py). La interrupcion (0x4290) lee el mando y mueve la nave; aqui van el terreno, los enemigos y los choques con el suelo.
; ----------------------------------------------------------------------
bucle_partida:
	ei			;40f8   ; con interrupciones: sin ellas no hay ni mando ni nave
	halt			;40f9   ; un cuadro
	ld a,(0e132h)		;40fa   ; 0xE132: la pausa
	or a			;40fd
	jp nz,en_pausa		;40fe   ; en pausa
sigue_la_partida:
	call mira_final		;4101   ; muerte o final de la ronda
	ld a,(0e000h)		;4104   ; 0xE000: el estado: 1 ronda acabada, 2 muerta, 3 ha salido, 4 quietos, 5 se va, 6 hay partida, 7 fin
	bit 1,a		;4107   ; bit 1: la ronda se ha acabado
	jr nz,bucle_partida		;4109
	bit 7,a		;410b   ; bit 7: sin naves
	jp nz,a_la_presentacion		;410d   ; al titulo
	call prepara_fase		;4110   ; si la fase es nueva, la prepara
	call barra_altura		;4113   ; la barra de la altura
	call combustible		;4116   ; la barra del combustible
	call fase_en_marcha		;4119   ; terreno y enemigos, segun la fase
	call choques_con_el_suelo		;411c   ; choques con lo que hay dibujado en el suelo
	jp bucle_partida		;411f   ; otro cuadro
espera:		; Dos veces 65.536 vueltas en vacio. No es por cuadros: es tiempo del procesador
	ld b,002h		;4122   ; dos tandas
espera_b:		; B tandas
	push bc			;4124
	ld bc,0ffffh		;4125
L_4128:
	xor a			;4128   ; y la pausa, anulada mientras dure
	ld (0e132h),a		;4129   ; 0xE132: la pausa
	dec bc			;412c   ; una vuelta menos
	ld a,b			;412d
	or c			;412e
	jr nz,L_4128		;412f   ; 65.536 veces
	pop bc			;4131
	djnz espera_b		;4132   ; otra tanda
	ret			;4134

; ----------------------------------------------------------------------
; DATOS motor_inicial: Los quince bytes que se copian a 0xE7A0: la partitura
;   del motor en el espacio, dos barridos de tono y un salto (86) a si misma
;   0x4135..0x4144  (15 bytes)
DATA_motor_inicial:
	defb 089h,000h,0c0h,000h,0bfh,003h,000h,0bfh,000h,0cfh,003h,08ah,086h,0a0h,0e7h	; 4135  ...............

; ======================================================================
; CODIGO 0x4144..0x4382  (574 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== DIBUJOS Y COLORES A LA VRAM =====
; ----------------------------------------------------------------------
carga_partida:		; Con la pantalla apagada: nombres a cero, dibujos, colores y sprites
	di			;4144
	push bc			;4145
	ld a,(00006h)		;4146   ; el puerto de ordenes del VDP
	inc a			;4149
	ld c,a			;414a
	ld a,082h		;414b   ; R1 = 82: pantalla apagada
	out (c),a		;414d
	pop bc			;414f
	push bc			;4150
	ld a,(00006h)		;4151   ; el puerto de ordenes del VDP
	inc a			;4154
	ld c,a			;4155
	ld a,081h		;4156   ; al registro 1
	out (c),a		;4158
	pop bc			;415a
	call borra_nombres		;415b   ; los nombres
	call carga_dibujos		;415e   ; los dibujos
	call borra_nombres		;4161   ; los nombres, otra vez
	call quita_sprites		;4164   ; los sprites, fuera
	push bc			;4167
	ld a,(00006h)		;4168   ; el puerto de ordenes del VDP
	inc a			;416b
	ld c,a			;416c
	ld a,0e2h		;416d   ; R1 = E2: pantalla encendida e interrupcion en marcha
	out (c),a		;416f
	pop bc			;4171
	push bc			;4172
	ld a,(00006h)		;4173   ; el puerto de ordenes del VDP
	inc a			;4176
	ld c,a			;4177
	ld a,081h		;4178   ; al registro 1
	out (c),a		;417a
	pop bc			;417c
	ei			;417d
	ret			;417e
carga_presentacion:		; Letras y logotipo, y el color
	ld de,00800h		;417f   ; el caracter 00, vacio
	ld bc,00008h		;4182   ; ocho bytes
	xor a			;4185   ; a cero
	call 0e63bh		;4186
	ld hl,06c71h		;4189   ; las letras y el logotipo
	ld de,00900h		;418c   ; desde el caracter 0x20
	ld bc,00708h		;418f   ; 1800 bytes
	call 0e600h		;4192   ; a la VRAM
	ld de,00780h		;4195   ; los 32 bytes de color de SCREEN 1
	ld bc,00020h		;4198   ; 32 bytes
	ld a,0f0h		;419b   ; blanco sobre transparente
	call 0e63bh		;419d   ; a la VRAM
	ret			;41a0
carga_dibujos:		; Los 256 dibujos y sus colores, repetidos en los tres tercios
	ld hl,07451h		;41a1   ; primer tercio
	ld de,00000h		;41a4
	ld bc,00800h		;41a7   ; 2048 bytes
	call 0e600h		;41aa   ; los 256 dibujos
	ld hl,07451h		;41ad   ; segundo
	ld de,00800h		;41b0
	ld bc,00800h		;41b3   ; 2048 bytes
	call 0e600h		;41b6
	ld hl,07451h		;41b9   ; tercero: el mismo dibujo en toda la pantalla, para que el terreno pueda correr
	ld de,01000h		;41bc
	ld bc,00800h		;41bf   ; 2048 bytes
	call 0e600h		;41c2
	ld hl,07c51h		;41c5   ; los colores, igual
	ld de,02000h		;41c8
	ld bc,00800h		;41cb   ; 2048 bytes
	call 0e600h		;41ce   ; 2.048 bytes de color
	ld hl,07c51h		;41d1
	ld de,02800h		;41d4
	ld bc,00800h		;41d7   ; 2048 bytes
	call 0e600h		;41da
	ld hl,07c51h		;41dd
	ld de,03000h		;41e0
	ld bc,00800h		;41e3   ; 2048 bytes
	call 0e600h		;41e6
	ld hl,08451h		;41e9   ; los 55 sprites
	ld de,01800h		;41ec
	ld bc,006e0h		;41ef   ; 0x6E0 bytes: 55 dibujos de 32
	call 0e600h		;41f2   ; a la tabla de dibujos de sprites, 0x1800
	ret			;41f5
borra_presentacion:
	xor a			;41f6
	ld de,00400h		;41f7   ; la tabla de nombres de la presentacion
	ld bc,00300h		;41fa   ; 768 casillas
	jp 0e63bh		;41fd
borra_nombres:
	xor a			;4200
	ld de,03800h		;4201   ; la tabla de nombres de la partida
	ld bc,00300h		;4204   ; 768 casillas
	jp 0e63bh		;4207
quita_sprites_presentacion:
	ld de,00700h		;420a   ; la tabla de sprites de la presentacion
	ld bc,00080h		;420d   ; 128 bytes
	ld a,0e0h		;4210   ; Y = E0: ninguno se ve
	jp 0e63bh		;4212
quita_sprites:
	ld de,03b00h		;4215   ; la tabla de sprites de la partida
	ld bc,00080h		;4218   ; los 32 sprites, cuatro bytes cada uno
	ld a,0e0h		;421b   ; Y = E0
	jp 0e63bh		;421d
pinta_recuadro:		; Un recuadro de B filas y C casillas, de HL a la direccion DE de la VRAM
	push bc			;4220   ; las filas que faltan
	ld b,c			;4221   ; las casillas de esta fila
	call 0e60eh		;4222   ; el principio de la fila
	call 0e618h		;4225   ; la fila
	push hl			;4228   ; por donde va el dibujo
	ld hl,00020h		;4229   ; la fila de debajo
	add hl,de			;422c   ; 32 casillas mas alla
	ex de,hl			;422d
	pop hl			;422e
	pop bc			;422f
	djnz pinta_recuadro		;4230   ; otra fila
	ret			;4232
sprites_a_la_vram:		; Los cuatro primeros bytes de cada una de las 17 fichas, tal cual, a la tabla de sprites
	ld de,03b00h		;4233
	call 0e60eh		;4236   ; ahi se escribe
	ld hl,0e010h		;4239   ; la primera ficha
	ld b,011h		;423c   ; diecisiete
	ld d,000h		;423e
	ld e,00ch		;4240   ; de los 16 bytes de la ficha se saltan los otros doce
L_4242:
	push bc			;4242   ; las fichas que faltan
	ld b,004h		;4243
	call 0e618h		;4245   ; Y, X, dibujo y color
	add hl,de			;4248   ; la ficha siguiente
	pop bc			;4249
	djnz L_4242		;424a   ; hasta la 17
	ld de,03b44h		;424c   ; los quince sprites que sobran
	ld bc,0003ch		;424f   ; 60 bytes
	ld a,0e0h		;4252   ; Y = E0: fuera de la pantalla
	jp 0e63bh		;4254   ; y fuera
lee_vram:		; A = el byte DE de la VRAM. Asi sabe el juego que hay debajo de cada cosa: mirando la pantalla
	push bc			;4257
	ld a,(00006h)		;4258
	inc a			;425b
	ld c,a			;425c
	ld a,e			;425d
	di			;425e
	out (c),a		;425f   ; la parte baja de la direccion
	nop			;4261
	nop			;4262
	push af			;4263   ; el VDP necesita su tiempo
	pop af			;4264
	ld a,d			;4265
	out (c),a		;4266   ; la alta, sin el bit 6: es para leer
	push af			;4268
	pop af			;4269
	push af			;426a
	pop af			;426b
	dec c			;426c   ; del puerto de ordenes al de datos
	in a,(c)		;426d   ; el byte
	ei			;426f
	pop bc			;4270
	ret			;4271
azar:		; Un numero al azar, con la semilla de 0xE130 y el registro R
	push hl			;4272
	ld hl,(0e130h)		;4273   ; la semilla
	rrca			;4276   ; mezcla los bits de la semilla
	rrca			;4277
	xor h			;4278
	rrca			;4279
	xor l			;427a
	rrca			;427b
	rrca			;427c
	rrca			;427d
	rrca			;427e
	xor l			;427f
	rra			;4280
	adc hl,hl		;4281   ; y la dobla
	jr nz,L_4288		;4283
	ld hl,0733ch		;4285   ; si se queda a cero, otra
L_4288:
	ld a,r		;4288   ; y el contador de refresco del Z80
	xor l			;428a   ; con lo que queda en L
	ld (0e130h),hl		;428b   ; la semilla nueva
	pop hl			;428e
	ret			;428f

; ----------------------------------------------------------------------
; ===== LA INTERRUPCION: SESENTA VECES POR SEGUNDO =====
; ----------------------------------------------------------------------
interrupcion:		; El gancho H.KEYI
	di			;4290
	ld a,(0e03ah)		;4291   ; 0xE03A: la nave, explotando
	or a			;4294
	jp z,L_42A6		;4295
	push bc			;4298   ; R1 = C3: con el bit 0, los sprites se ven al doble mientras explota
	ld a,(00006h)		;4299   ; el puerto de ordenes del VDP
	inc a			;429c
	ld c,a			;429d
	ld a,0c3h		;429e   ; R1 = C3: lo mismo, con los sprites al doble
	out (c),a		;42a0
	pop bc			;42a2
	jp L_42B1		;42a3
L_42A6:
	push bc			;42a6
	ld a,(00006h)		;42a7   ; el puerto de ordenes del VDP
	inc a			;42aa
	ld c,a			;42ab
	ld a,0c2h		;42ac   ; R1 = C2: sin interrupcion mientras se trabaja con la VRAM
	out (c),a		;42ae
	pop bc			;42b0
L_42B1:
	push bc			;42b1
	ld a,(00006h)		;42b2   ; el puerto de ordenes del VDP
	inc a			;42b5
	ld c,a			;42b6
	ld a,081h		;42b7   ; al registro 1
	out (c),a		;42b9
	pop bc			;42bb
	call 0013eh		;42bc   ; BIOS RDVDP - Reads VDP status register | lee el estado del VDP: el aviso queda atendido
	ld a,(0e133h)		;42bf   ; 0xE133: cuadros desde el ultimo STOP, hasta quince
	inc a			;42c2
	cp 00fh		;42c3   ; se queda en quince
	jr c,L_42C9		;42c5
	ld a,00fh		;42c7
L_42C9:
	ld (0e133h),a		;42c9   ; 0xE133: cuadros desde el ultimo STOP
	ld a,(0e132h)		;42cc   ; 0xE132: la pausa
	or a			;42cf
	jr z,int_sin_pausa		;42d0   ; en pausa solo se mira el mando
	call lee_mando		;42d2   ; solo el mando, por si es STOP
	jp int_acaba		;42d5
int_sin_pausa:
	ld a,(0e008h)		;42d8   ; 0xE008: los avisos: 0 pintando, 2 titulo, 3 congelado, 5 demostracion, 7 robot
	bit 5,a		;42db   ; bit 5: es la demostracion
	jr z,int_no_es_demo		;42dd
	call mando_de_la_demo		;42df   ; el mando sale de una tabla
	jr int_mueve		;42e2
int_no_es_demo:
	ld a,(0e008h)		;42e4   ; 0xE008: los avisos: 0 pintando, 2 titulo, 3 congelado, 5 demostracion, 7 robot
	bit 2,a		;42e7   ; bit 2: el titulo
	jr z,int_partida		;42e9
	call colores_del_titulo		;42eb   ; los colores del logotipo
	jr int_sonido		;42ee   ; ni nave ni choques en el titulo
int_partida:
	call lee_mando		;42f0   ; teclado y mando
int_mueve:
	ld a,(0e000h)		;42f3   ; 0xE000: el estado: 1 ronda acabada, 2 muerta, 3 ha salido, 4 quietos, 5 se va, 6 hay partida, 7 fin
	bit 4,a		;42f6   ; bit 4: un letrero en pantalla, nadie se mueve
	jr nz,int_pinta		;42f8
	call inercia		;42fa   ; la inercia del mando
	call nave		;42fd   ; la nave y sus disparos
	ld a,(0e035h)		;4300   ; la altura...
	ld (0e198h),a		;4303   ; ...para el tono del motor
	ld a,(0e000h)		;4306   ; 0xE000: el estado: 1 ronda acabada, 2 muerta, 3 ha salido, 4 quietos, 5 se va, 6 hay partida, 7 fin
	bit 6,a		;4309   ; bit 6: hay partida
	jr z,int_pinta		;430b
	ld a,(0e008h)		;430d   ; 0xE008: los avisos: 0 pintando, 2 titulo, 3 congelado, 5 demostracion, 7 robot
	bit 0,a		;4310   ; bit 0: el terreno a medio pintar
	jr nz,int_explosiones		;4312
	ld a,(0e008h)		;4314   ; 0xE008: los avisos: 0 pintando, 2 titulo, 3 congelado, 5 demostracion, 7 robot
	bit 3,a		;4317   ; bit 3: la nave acaba de estallar
	jr nz,int_explosiones		;4319
	call rayos		;431b   ; rayos y barreras
	call choques		;431e   ; choques entre sprites
	call pinta_puntos		;4321   ; el record y los puntos
	call limpia_bordes		;4324   ; limpia los bordes del terreno
int_explosiones:
	call explosiones		;4327   ; las explosiones, y lo que pasa al acabar
int_pinta:
	call sprites_a_la_vram		;432a   ; las fichas, a la pantalla
int_sonido:
	ld a,(0e008h)		;432d   ; 0xE008: los avisos: 0 pintando, 2 titulo, 3 congelado, 5 demostracion, 7 robot
	bit 5,a		;4330   ; bit 5: demostracion?
	call z,sonido		;4332   ; la demostracion es muda
int_acaba:
	ld a,(0e03ah)		;4335   ; 0xE03A: la nave: como estalla
	or a			;4338
	jp z,L_434A		;4339
	push bc			;433c   ; R1 = E3: sprites al doble, y la interrupcion otra vez en marcha
	ld a,(00006h)		;433d   ; el puerto de ordenes del VDP
	inc a			;4340
	ld c,a			;4341
	ld a,0e3h		;4342   ; R1 = E3: con los sprites al doble
	out (c),a		;4344
	pop bc			;4346
	jp L_4355		;4347
L_434A:
	push bc			;434a
	ld a,(00006h)		;434b   ; el puerto de ordenes del VDP
	inc a			;434e
	ld c,a			;434f
	ld a,0e2h		;4350   ; R1 = E2: pantalla encendida e interrupcion en marcha
	out (c),a		;4352
	pop bc			;4354
L_4355:
	push bc			;4355
	ld a,(00006h)		;4356   ; el puerto de ordenes del VDP
	inc a			;4359
	ld c,a			;435a
	ld a,081h		;435b   ; al registro 1
	out (c),a		;435d
	pop bc			;435f
	ret			;4360
tecla_stop:		; Pone o quita la pausa; no vuelve a mirar hasta quince cuadros despues
	ld a,(0e133h)		;4361   ; 0xE133: cuadros desde el ultimo STOP
	cp 00fh		;4364   ; quince cuadros sin mirar
	ret c			;4366   ; demasiado pronto
	xor a			;4367
	ld (0e133h),a		;4368   ; 0xE133: cuadros desde el ultimo STOP
	ld a,(0e132h)		;436b   ; 0xE132: la pausa
	cpl			;436e   ; la pausa, al reves de como estaba
	ld (0e132h),a		;436f   ; 0xE132: la pausa
	ret			;4372
en_pausa:		; Parado hasta que se vuelva a pulsar STOP
	ei			;4373
	halt			;4374   ; un cuadro
	call calla_canales		;4375   ; en silencio
	ld a,(0e132h)		;4378   ; 0xE132: la pausa
	or a			;437b
	jp z,sigue_la_partida		;437c
	jp en_pausa		;437f   ; sigue la pausa

; ----------------------------------------------------------------------
; DATOS puerto_ordenes: Ocho sitios de 0xE600-0xE656 donde va el puerto de
;   ordenes del VDP
;   0x4382..0x4392  (16 bytes)
DATA_puerto_ordenes:
	defw 0e611h	; 4382
	defw 0e616h	; 4384
	defw 0e626h	; 4386
	defw 0e62ah	; 4388
	defw 0e634h	; 438a
	defw 0e638h	; 438c
	defw 0e64ch	; 438e
	defw 0e651h	; 4390

; ----------------------------------------------------------------------
; DATOS puerto_datos: Cuatro sitios donde va el puerto de datos
;   0x4392..0x439a  (8 bytes)
DATA_puerto_datos:
	defw 0e606h	; 4392
	defw 0e61bh	; 4394
	defw 0e642h	; 4396
	defw 0e655h	; 4398

; ======================================================================
; CODIGO 0x439a..0x4509  (367 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LAS RUTINAS DE VRAM, EN LA RAM =====
; ----------------------------------------------------------------------
rutinas_a_la_ram:		; Copia 0x43C3-0x4419 a 0xE600 y les escribe el puerto del VDP de este ordenador
	ld de,0e600h		;439a   ; a la RAM
	ld hl,ram_copia		;439d   ; el molde
	ld bc,00057h		;43a0   ; 87 bytes
	ldir		;43a3
	ld a,(00006h)		;43a5   ; el puerto que dice la BIOS
	ld b,004h		;43a8   ; cuatro sitios
	ld hl,04392h		;43aa   ; los del puerto de datos
	call escribe_puerto		;43ad
	ld a,(00006h)		;43b0
	inc a			;43b3
	ld b,008h		;43b4   ; ocho sitios
	ld hl,04382h		;43b6   ; los del puerto de ordenes
escribe_puerto:		; El puerto A en las B direcciones de la lista HL
	ld e,(hl)			;43b9   ; la direccion
	inc hl			;43ba
	ld d,(hl)			;43bb
	ex de,hl			;43bc
	ld (hl),a			;43bd   ; el puerto, en su `out`
	ex de,hl			;43be
	inc hl			;43bf
	djnz escribe_puerto		;43c0   ; otro
	ret			;43c2
ram_copia:		; 0xE600: BC bytes de HL a la direccion DE de la VRAM
	call 0e60eh		;43c3   ; ahi se va a escribir
	di			;43c6
L_43C7:
	ld a,(hl)			;43c7   ; el byte
	out (000h),a		;43c8   ; el 00 lo cambia 0x43B0 por el puerto de verdad
	inc hl			;43ca
	dec bc			;43cb   ; uno menos
	ld a,b			;43cc
	or c			;43cd
	jr nz,L_43C7		;43ce   ; hasta el ultimo
	ret			;43d0
ram_direccion:		; 0xE60E: prepara el VDP para escribir en DE
	di			;43d1
	ld a,e			;43d2   ; la parte baja
	out (0ffh),a		;43d3
	ld a,040h		;43d5   ; el bit 6 es "voy a escribir"
	add a,d			;43d7
	out (0ffh),a		;43d8   ; y la alta, con el bit de escribir
	ret			;43da
ram_corta:		; 0xE618: B bytes de HL, seguidos
	di			;43db
L_43DC:
	ld a,(hl)			;43dc   ; el byte
	out (000h),a		;43dd
	inc hl			;43df
	push af			;43e0   ; tiempo para el VDP
	pop af			;43e1
	djnz L_43DC		;43e2   ; otro
	ret			;43e4
ram_carga:		; 0xE622: apaga la pantalla, vuelve a cargar los dibujos y la enciende. Nadie la llama
	di			;43e5   ; sin interrupciones
	ld a,0c2h		;43e6
	out (0ffh),a		;43e8
	ld a,081h		;43ea
	out (0ffh),a		;43ec
	call borra_nombres		;43ee   ; los nombres, en negro
	call carga_dibujos		;43f1   ; los dibujos
	ld a,0e2h		;43f4
	out (0ffh),a		;43f6
	ld a,081h		;43f8
	out (0ffh),a		;43fa
	ei			;43fc
	ret			;43fd
ram_rellena:		; 0xE63B: BC bytes de valor A desde DE
	ld h,a			;43fe   ; el valor, a salvo en H
	call 0e60eh		;43ff   ; ahi se va a escribir
	di			;4402
ram_sigue:		; 0xE640: sigue rellenando con H donde se quedo el VDP
	ld a,h			;4403
	out (000h),a		;4404   ; un byte
	dec bc			;4406
	ld a,b			;4407
	or c			;4408
	jp nz,0e640h		;4409   ; vuelve a 0xE640, no aqui
	ret			;440c
ram_lee:		; 0xE64A: A = byte DE de la VRAM. Tampoco la llama nadie: se usa 0x4257
	ld a,e			;440d
	out (0ffh),a		;440e
	push af			;4410
	pop af			;4411
	ld a,d			;4412
	out (0ffh),a		;4413
	push af			;4415
	pop af			;4416
	in a,(000h)		;4417   ; el byte leido
	ret			;4419

; ----------------------------------------------------------------------
; ===== EL TITULO =====
; ----------------------------------------------------------------------
titulo:		; Sube el logotipo, pone los letreros y espera. Acarreo a la vuelta: fue la demostracion
	ld de,006e4h		;441a   ; empieza al pie de la pantalla
	ld b,001h		;441d   ; una fila del logotipo
	ld c,018h		;441f   ; 24 casillas de ancho
titulo_sube:
	xor a			;4421
	ld (0e132h),a		;4422   ; 0xE132: la pausa
	ld hl,07379h		;4425   ; el logotipo, 9 x 24 caracteres
	push bc			;4428   ; filas y columnas
	push de			;4429
	call pinta_recuadro		;442a   ; lo que ya se ve del logotipo
	ei			;442d
	pop hl			;442e
	ld bc,00020h		;442f   ; una fila mas arriba
	or a			;4432
	sbc hl,bc		;4433
	ex de,hl			;4435
	call titulo_espera		;4436   ; y espera
	pop bc			;4439
	ld a,b			;443a
	cp 009h		;443b   ; ya se ve entero
	jr z,L_4440		;443d
	inc b			;443f   ; una fila mas del logotipo
L_4440:
	ld a,d			;4440
	cp 004h		;4441   ; hasta 0x04E4
	jr nz,titulo_sube		;4443   ; aun le falta
	ld a,e			;4445
	cp 0e4h		;4446
	jr nz,titulo_sube		;4448
	jr titulo_letreros		;444a   ; ya esta arriba
titulo_espera:		; Una espera corta, de tiempo de procesador
	push bc			;444c
	ld b,015h		;444d   ; 21 veces
L_444F:
	push bc			;444f
	ld b,0ffh		;4450   ; 255 vueltas
L_4452:
	xor a			;4452
	ld (0e132h),a		;4453   ; 0xE132: la pausa
	djnz L_4452		;4456
	pop bc			;4458
	djnz L_444F		;4459
	pop bc			;445b
	ret			;445c
titulo_letreros:
	ld hl,0456bh		;445d   ; "PUSH SPACE KEY"
	ld de,00647h		;4460   ; fila 18, columna 7
	ld bc,0000eh		;4463   ; 14 bytes
	call 0e600h		;4466
	ld hl,04579h		;4469   ; "ORIGINAL GAME: (c) SEGA 1981"
	ld de,00682h		;446c   ; fila 20, columna 2
	ld bc,00018h		;446f   ; 24 bytes
	call 0e600h		;4472
	ld hl,04591h		;4475   ; "REPROGRAMMED GAME: (c) SEGA 1985"
	ld de,006a2h		;4478   ; fila 21, columna 2
	ld bc,0001ch		;447b   ; 28 bytes
	call 0e600h		;447e
	ld hl,0e008h		;4481   ; 0xE008: los avisos: 0 pintando, 2 titulo, 3 congelado, 5 demostracion, 7 robot
	set 2,(hl)		;4484   ; desde ahora la interrupcion cambia los colores
	ei			;4486
	halt			;4487   ; un cuadro
titulo_bucle:
	xor a			;4488
	ld (0e132h),a		;4489   ; 0xE132: la pausa
	ld a,(0e17fh)		;448c   ; 0xE17F: vueltas del titulo
	cp 002h		;448f   ; dos veces la vuelta de colores sin que nadie pulse
	jp z,demostracion		;4491   ; la demostracion
	call mira_disparo		;4494
	bit 4,a		;4497   ; la barra
	jr z,titulo_fin		;4499   ; pulsada
	bit 5,a		;449b   ; GRAPH o un boton del mando
	jr nz,titulo_bucle		;449d   ; ninguna de las dos: sigue
titulo_fin:
	ld a,a			;449f
	ld hl,0e008h		;44a0   ; 0xE008: los avisos: 0 pintando, 2 titulo, 3 congelado, 5 demostracion, 7 robot
	res 2,(hl)		;44a3   ; bit 2, fuera: el titulo
	xor a			;44a5   ; sin acarreo: a jugar
	ret			;44a6
colores_del_titulo:		; En cada cuadro, un color de la tabla para las letras del logotipo
	ld a,(0e17ah)		;44a7   ; 0xE17A: el titulo se ha quedado quieto
	or a			;44aa   ; quieto en el ultimo color
	jr nz,titulo_quieto		;44ab
	ld a,(0e17bh)		;44ad   ; 0xE17B: puesto en la tabla de colores
	ld e,a			;44b0
	ld d,000h		;44b1
	ld hl,04509h		;44b3   ; los colores, uno por cuadro
	add hl,de			;44b6   ; el que toca
	ld a,(hl)			;44b7
	push af			;44b8
	ld de,0078ch		;44b9   ; los colores de los caracteres 60 a FF
	ld bc,00014h		;44bc   ; veinte bytes
	di			;44bf   ; nada de interrupciones con el VDP a medias
	ld h,a			;44c0
	push af			;44c1
	push bc			;44c2
	ld a,(00006h)		;44c3
	inc a			;44c6
	ld c,a			;44c7
	out (c),e		;44c8   ; la direccion, a mano
	ld a,d			;44ca
	and 03fh		;44cb
	or 040h		;44cd   ; el bit de escribir
	out (c),a		;44cf
	pop bc			;44d1
	pop af			;44d2
	ld d,b			;44d3
	ld e,c			;44d4
	ld a,(00006h)		;44d5
	ld c,a			;44d8
L_44D9:
	out (c),h		;44d9   ; los veinte bytes, del mismo color
	dec de			;44db
	ld a,d			;44dc
	or e			;44dd
	jp nz,L_44D9		;44de   ; hasta el ultimo
	pop af			;44e1
	cp 070h		;44e2   ; el 70 (azul claro) cierra la tabla
	jr nz,titulo_siguiente_color		;44e4
	ld a,001h		;44e6
	ld (0e17ah),a		;44e8   ; se queda ahi
	xor a			;44eb
	ld (0e17bh),a		;44ec   ; y la proxima vez, desde el principio
	ret			;44ef
titulo_siguiente_color:
	ld hl,0e17bh		;44f0   ; 0xE17B: puesto en la tabla de colores
	inc (hl)			;44f3   ; el siguiente, en el proximo cuadro
	ret			;44f4
titulo_quieto:
	ld hl,0e17ch		;44f5   ; 0xE17C: cuadros quieto
	inc (hl)			;44f8
	ld a,(hl)			;44f9
	cp 0b0h		;44fa   ; casi tres segundos
	ret nz			;44fc   ; todavia no
	xor a			;44fd
	ld (0e17ch),a		;44fe   ; 0xE17C: cuadros quieto
	ld (0e17ah),a		;4501   ; 0xE17A: el titulo se ha quedado quieto
	ld hl,0e17fh		;4504   ; 0xE17F: vueltas del titulo
	inc (hl)			;4507   ; una vuelta mas
	ret			;4508

; ----------------------------------------------------------------------
; DATOS colores_titulo: Los 49 pasos: E0, 90, B0 y 40 alternados con negro, y
;   al final 70, donde se queda
;   0x4509..0x453a  (49 bytes)
DATA_colores_titulo:
	defb 0e0h,000h,090h,000h,0b0h,000h,040h,000h,0e0h,000h,090h,000h,0b0h,000h,040h,000h	; 4509  ......@.......@.
	defb 0e0h,000h,090h,000h,0b0h,000h,040h,000h,0e0h,000h,090h,000h,0b0h,000h,040h,000h	; 4519  ......@.......@.
	defb 0e0h,000h,090h,000h,0b0h,000h,040h,000h,0e0h,000h,090h,000h,0b0h,000h,040h,000h	; 4529  ......@.......@.
	defb 070h	; 4539

; ----------------------------------------------------------------------
; DATOS colores_sin_uso: La misma tabla repetida: como el primer 70 devuelve
;   el indice a cero, aqui no se llega nunca
;   0x453a..0x456b  (49 bytes)
DATA_colores_sin_uso:
	defb 0e0h,000h,090h,000h,0b0h,000h,040h,000h,0e0h,000h,090h,000h,0b0h,000h,040h,000h	; 453a  ......@.......@.
	defb 0e0h,000h,090h,000h,0b0h,000h,040h,000h,0e0h,000h,090h,000h,0b0h,000h,040h,000h	; 454a  ......@.......@.
	defb 0e0h,000h,090h,000h,0b0h,000h,040h,000h,0e0h,000h,090h,000h,0b0h,000h,040h,000h	; 455a  ......@.......@.
	defb 070h	; 456a

; ----------------------------------------------------------------------
; DATOS t_push_space: "PUSH SPACE KEY"
;   0x456b..0x4579  (14 bytes)
DATA_t_push_space:
	defb 050h,055h,053h,048h,020h,053h,050h,041h,043h,045h,020h,04bh,045h,059h	; 456b  PUSH SPACE KEY

; ----------------------------------------------------------------------
; DATOS t_original: "ORIGINAL GAME:[\]^_ 1981": los caracteres 5B a 5F dibujan
;   (c) SEGA
;   0x4579..0x4591  (24 bytes)
DATA_t_original:
	defb 04fh,052h,049h,047h,049h,04eh,041h,04ch,020h,047h,041h,04dh,045h,03ah,05bh,05ch,05dh,05eh,05fh,020h,031h,039h,038h,031h	; 4579  ORIGINAL GAME:[\]^_ 1981

; ----------------------------------------------------------------------
; DATOS t_reprogramado: "REPROGRAMMED GAME:[\]^_ 1985"
;   0x4591..0x45ad  (28 bytes)
DATA_t_reprogramado:
	defb 052h,045h,050h,052h,04fh,047h,052h,041h,04dh,04dh,045h,044h,020h,047h,041h,04dh,045h,03ah,05bh,05ch,05dh,05eh,05fh,020h,031h,039h,038h,035h	; 4591  REPROGRAMMED GAME:[\]^_ 1985

; ======================================================================
; CODIGO 0x45ad..0x46b0  (259 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== PREPARAR Y LIMPIAR =====
; ----------------------------------------------------------------------
empieza_partida:		; Tres naves, combustible y ritmos de la primera ronda
	ld a,003h		;45ad   ; tres naves
	ld (0e00bh),a		;45af   ; 0xE00B: las naves
	ld a,020h		;45b2   ; 0xE175: vueltas del bucle por paso del robot, 32
	ld (0e175h),a		;45b4   ; 0xE175: vueltas por paso del robot
	ld a,0a0h		;45b7   ; 0xE173: vueltas por punto de combustible en la fortaleza, 160
	ld (0e173h),a		;45b9   ; 0xE173: vueltas por punto en la fortaleza
	ld (0e172h),a		;45bc   ; 0xE172: vueltas hasta gastar un punto
	ld a,0f0h		;45bf   ; 0xE174: y en el espacio, 240
	ld (0e174h),a		;45c1   ; 0xE174: vueltas por punto en el espacio
	ld a,010h		;45c4   ; el deposito, lleno: 16
	ld (0e176h),a		;45c6   ; 0xE176: el combustible, de 0 a 16
empieza_fase:
	xor a			;45c9
	ld (0e13ah),a		;45ca   ; enemigos que han salido
	ld (0e13bh),a		;45cd   ; enemigos derribados
	ld a,012h		;45d0   ; el terreno da un paso cada 18 vueltas del bucle (unos 42 cuadros). Se pone en CADA fase: lo que haya quitado 0x6B54 se pierde
	ld (0e134h),a		;45d2   ; 0xE134: vueltas por paso del terreno
	ld (0e13fh),a		;45d5   ; 0xE13F: vueltas que faltan para el paso
empieza_trozo:
	ld a,040h		;45d8   ; arriba del todo
	ld (0e139h),a		;45da   ; 0xE139: la altura: de 40 a 10
	ld a,016h		;45dd   ; 22 tiras hasta el trozo siguiente
	ld (0e142h),a		;45df   ; 0xE142: tiras que faltan, de 22 a 1
	ld hl,0e000h		;45e2   ; 0xE000: el estado: 1 ronda acabada, 2 muerta, 3 ha salido, 4 quietos, 5 se va, 6 hay partida, 7 fin
	res 5,(hl)		;45e5   ; la nave ya no se va
	ret			;45e7
deposito_lleno:
	ld a,010h		;45e8
	ld (0e176h),a		;45ea   ; 0xE176: el combustible, de 0 a 16
	jr empieza_trozo		;45ed
limpia_variables:		; De 0xE008 a 0xE19F: todo menos el record, los puntos y la ronda
	di			;45ef
	ld hl,0e008h		;45f0   ; desde los avisos
	ld de,0e009h		;45f3   ; 0xE009: el mando de ahora
	ld bc,00197h		;45f6   ; 0x198 bytes
	ld (hl),000h		;45f9
	ldir		;45fb
	ld a,(0e000h)		;45fd   ; 0xE000: el estado: 1 ronda acabada, 2 muerta, 3 ha salido, 4 quietos, 5 se va, 6 hay partida, 7 fin
	and 001h		;4600   ; y de los avisos solo queda el bit 0, que nadie usa
	ld (0e000h),a		;4602   ; 0xE000: el estado: 1 ronda acabada, 2 muerta, 3 ha salido, 4 quietos, 5 se va, 6 hay partida, 7 fin
	ei			;4605
	ret			;4606
borra_fichas:		; Todas menos la nave, que esta estallando
	ld iy,0e010h		;4607   ; las dos primeras
	ld b,002h		;460b   ; dos
L_460D:
	call borra_ficha		;460d
	call ficha_siguiente		;4610
	djnz L_460D		;4613
	ld iy,0e040h		;4615   ; y catorce desde la segunda de la nave
	ld b,00eh		;4619
L_461B:
	call borra_ficha		;461b
	call ficha_siguiente		;461e
	djnz L_461B		;4621
	ret			;4623
borra_ficha:		; Quita de la pantalla la ficha IY
	push bc			;4624
	push iy		;4625
	ld (iy+000h),0e0h		;4627   ; Y = E0 y X = E0: fuera
	inc iy		;462b
	ld (iy+000h),0e0h		;462d   ; la Y
	inc iy		;4631
	ld b,00eh		;4633   ; y lo demas, a cero
L_4635:
	ld (iy+000h),000h		;4635   ; a cero
	inc iy		;4639
	djnz L_4635		;463b
	pop iy		;463d
	pop bc			;463f
	ret			;4640
pinta_marcadores:		; Todo lo fijo de la pantalla
	ld de,03941h		;4641   ; la "H" de la altura
	call 0e60eh		;4644   ; ahi se va a escribir
	push bc			;4647
	ld a,(00006h)		;4648   ; el puerto de datos del VDP
	ld c,a			;464b
	ld a,048h		;464c   ; la H (48)
	out (c),a		;464e
	pop bc			;4650
	ld hl,046b0h		;4651   ; la regla: caracteres 21 a 29, uno debajo de otro
	ld de,03942h		;4654   ; fila 10, columna 2 de la pantalla
	ld b,009h		;4657
	ld c,001h		;4659   ; una casilla de ancho, nueve de alto
	call pinta_recuadro		;465b   ; la regla
	ld de,03a41h		;465e   ; la "L"
	call 0e60eh		;4661   ; ahi se va a escribir
	push bc			;4664
	ld a,(00006h)		;4665   ; el puerto de datos del VDP
	ld c,a			;4668
	ld a,04ch		;4669   ; la L (4C)
	out (c),a		;466b
	pop bc			;466d
	ld hl,046b9h		;466e   ; "RD": la ronda
	ld de,03a99h		;4671   ; fila 20, columna 25 de la pantalla
	ld bc,00002h		;4674   ; 2 bytes
	call 0e600h		;4677
	ld de,03a9ch		;467a   ; fila 20, columna 28 de la pantalla
	call 0e60eh		;467d   ; ahi se va a escribir
	ld a,(0e007h)		;4680   ; su numero
	call pinta_ronda		;4683   ; en dos cifras
	ld hl,046bbh		;4686   ; "HI SCORE" y "SCORE"
	ld de,03801h		;4689   ; fila 0, columna 1 de la pantalla
	ld b,004h		;468c
	ld c,008h		;468e
	call pinta_recuadro		;4690   ; los rotulos
	ld hl,046dbh		;4693   ; la barra del combustible, llena: E, ocho casillas y F
	ld de,038a1h		;4696   ; fila 5, columna 1 de la pantalla
	ld bc,0000ah		;4699   ; 10 bytes
	call 0e600h		;469c
	ld hl,046e5h		;469f   ; las naves que quedan
	ld de,03ad6h		;46a2   ; fila 22, columna 22 de la pantalla
	ld bc,00003h		;46a5   ; 3 bytes
	call 0e600h		;46a8
	call pinta_record		;46ab   ; el record
	ei			;46ae
	ret			;46af

; ----------------------------------------------------------------------
; DATOS regla: Caracteres 21 a 29: la regla de la altura, de 7 a 0
;   0x46b0..0x46b9  (9 bytes)
DATA_regla:
	defb 021h,022h,023h,024h,025h,026h,027h,028h,029h	; 46b0  !"#$%&'()

; ----------------------------------------------------------------------
; DATOS t_rd: "RD", de ROUND
;   0x46b9..0x46bb  (2 bytes)
DATA_t_rd:
	defb 052h,044h	; 46b9

; ----------------------------------------------------------------------
; DATOS t_marcador: Cuatro filas de ocho: "H1 SCORE", "0", "SCORE" y "0". El 1
;   hace de I
;   0x46bb..0x46db  (32 bytes)
DATA_t_marcador:
	defb 048h,031h,020h,053h,043h,04fh,052h,045h	; 46bb  H1 SCORE
	defb 020h,020h,020h,020h,020h,020h,020h,030h	; 46c3         0
	defb 053h,043h,04fh,052h,045h,020h,020h,020h	; 46cb  SCORE   
	defb 020h,020h,020h,020h,020h,020h,020h,030h	; 46d3         0

; ----------------------------------------------------------------------
; DATOS t_combustible: E, ocho casillas llenas (49) y F: de vacio a lleno
;   0x46db..0x46e5  (10 bytes)
DATA_t_combustible:
	defb 045h,049h,049h,049h,049h,049h,049h,049h,049h,046h	; 46db  EIIIIIIIIF

; ----------------------------------------------------------------------
; DATOS t_dos_naves: Dos naves (caracter 42)
;   0x46e5..0x46e8  (3 bytes)
DATA_t_dos_naves:
	defb 042h,020h,042h	; 46e5

; ======================================================================
; CODIGO 0x46e8..0x470a  (34 bytes)
; ======================================================================


letrero_game_start:
	ld a,08ah		;46e8   ; la entrada de la musica
	ld (0e7b0h),a		;46ea   ; suena: la musica de empezar
	ld hl,0e000h		;46ed   ; 0xE000: el estado: 1 ronda acabada, 2 muerta, 3 ha salido, 4 quietos, 5 se va, 6 hay partida, 7 fin
	set 4,(hl)		;46f0   ; todo quieto
	ld hl,0470ah		;46f2   ; "GAME START"
	ld bc,0000ah		;46f5   ; 10 bytes
	ld de,0392bh		;46f8   ; fila 9, columna 11 de la pantalla
	call 0e600h		;46fb
	ei			;46fe
	ld b,007h		;46ff   ; siete tandas de espera
	call espera_b		;4701   ; un segundo largo, segun el procesador
	ld hl,0e000h		;4704   ; 0xE000: el estado: 1 ronda acabada, 2 muerta, 3 ha salido, 4 quietos, 5 se va, 6 hay partida, 7 fin
	res 4,(hl)		;4707   ; bit 4, fuera: letrero: nadie se mueve
	ret			;4709

; ----------------------------------------------------------------------
; DATOS t_game: "GAME "
;   0x470a..0x470f  (5 bytes)
DATA_t_game:
	defb 047h,041h,04dh,045h,020h	; 470a

; ----------------------------------------------------------------------
; DATOS t_start: "START": la cola de "GAME START" sirve de letrero suelto
;   0x470f..0x4714  (5 bytes)
DATA_t_start:
	defb 053h,054h,041h,052h,054h	; 470f

; ======================================================================
; CODIGO 0x4714..0x480e  (250 bytes)
; ======================================================================


letrero_start:		; Despues de perder una nave
	ld hl,0e000h		;4714   ; 0xE000: el estado: 1 ronda acabada, 2 muerta, 3 ha salido, 4 quietos, 5 se va, 6 hay partida, 7 fin
	set 4,(hl)		;4717   ; bit 4: letrero: nadie se mueve
	ld hl,0470fh		;4719   ; "START"
	ld de,0392dh		;471c   ; fila 9, columna 13 de la pantalla
	ld bc,00005h		;471f   ; 5 bytes
	call 0e600h		;4722
	ei			;4725
	call espera		;4726   ; una espera
	xor a			;4729   ; y se borra
	ld de,0392dh		;472a   ; fila 9, columna 13 de la pantalla
	ld bc,00005h		;472d   ; 5 bytes
	call 0e63bh		;4730   ; cinco casillas en negro
	ei			;4733
	ld hl,0e000h		;4734   ; 0xE000: el estado: 1 ronda acabada, 2 muerta, 3 ha salido, 4 quietos, 5 se va, 6 hay partida, 7 fin
	res 4,(hl)		;4737   ; bit 4, fuera: letrero: nadie se mueve
	ret			;4739

; ----------------------------------------------------------------------
; ===== LA DEMOSTRACION =====
; ----------------------------------------------------------------------
demostracion:		; Una partida con el mando grabado. Acarreo a la vuelta si acaba sola
	ld hl,0e008h		;473a   ; 0xE008: los avisos: 0 pintando, 2 titulo, 3 congelado, 5 demostracion, 7 robot
	res 2,(hl)		;473d   ; bit 2, fuera: el titulo
	call registros_juego		;473f   ; SCREEN 2
	call carga_partida		;4742   ; dibujos y colores
	di			;4745
	call pinta_marcadores		;4746   ; los marcadores
	call empieza_partida		;4749   ; naves, combustible y ritmos
	ei			;474c
	xor a			;474d
	ld (0e132h),a		;474e   ; 0xE132: la pausa
	ld a,001h		;4751   ; empieza en el segundo trozo: se salta el espacio vacio
	ld (0e143h),a		;4753   ; 0xE143: puesto en la lista de trozos
	ld hl,0e000h		;4756   ; 0xE000: el estado: 1 ronda acabada, 2 muerta, 3 ha salido, 4 quietos, 5 se va, 6 hay partida, 7 fin
	set 6,(hl)		;4759   ; bit 6: hay partida
	ld a,003h		;475b
	ld (0e00ch),a		;475d   ; 0xE00C: la fase, un bit por fase
	ld hl,0e008h		;4760   ; 0xE008: los avisos: 0 pintando, 2 titulo, 3 congelado, 5 demostracion, 7 robot
	set 5,(hl)		;4763   ; bit 5: demostracion, muda y sin puntos
	ld a,0f7h		;4765   ; el mando, a la derecha
	ld (0e009h),a		;4767   ; 0xE009: el mando de ahora
	ld a,00ch		;476a   ; 12 vueltas por paso, mas deprisa que la partida
	ld (0e134h),a		;476c   ; 0xE134: vueltas por paso del terreno
	ld (0e13fh),a		;476f   ; 0xE13F: vueltas que faltan para el paso
bucle_demo:
	xor a			;4772
	ld (0e132h),a		;4773   ; 0xE132: la pausa
	call mira_disparo		;4776   ; alguien pulsa?
	bit 4,a		;4779
	jr z,demo_pulsada		;477b
	bit 5,a		;477d
	jr z,demo_pulsada		;477f
	ld a,(0e000h)		;4781   ; 0xE000: el estado: 1 ronda acabada, 2 muerta, 3 ha salido, 4 quietos, 5 se va, 6 hay partida, 7 fin
	bit 2,a		;4784   ; la nave ha muerto
	jr z,L_478E		;4786
	ld a,(0e03ah)		;4788   ; y la explosion ha acabado
	or a			;478b
	jr z,demo_acabada		;478c
L_478E:
	ei			;478e
	halt			;478f
	call barra_altura		;4790   ; lo mismo que en la partida, pero sin 0x490E ni 0x4A06
	call combustible		;4793   ; el combustible tambien se gasta
	call fase_en_marcha		;4796   ; el terreno y los enemigos
	call choques_con_el_suelo		;4799   ; choques con el suelo
	jr bucle_demo		;479c   ; otra vuelta
demo_pulsada:
	call limpia_variables		;479e
	xor a			;47a1
	ret			;47a2
demo_acabada:
	xor a			;47a3
	ld (0e008h),a		;47a4   ; 0xE008: los avisos: 0 pintando, 2 titulo, 3 congelado, 5 demostracion, 7 robot
	scf			;47a7   ; acarreo: acabo sola
	ret			;47a8
mira_disparo:		; B: bit 4 a cero, la barra; bit 5 a cero, GRAPH o un boton
	ld b,0ffh		;47a9
	ld a,008h		;47ab   ; fila 8 del teclado: cursores y barra
	call 00141h		;47ad   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 0,a		;47b0   ; la barra
	jr nz,L_47B6		;47b2   ; suelta
	res 4,b		;47b4
L_47B6:
	ld a,006h		;47b6   ; fila 6: GRAPH
	call 00141h		;47b8   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 2,a		;47bb
	jr nz,L_47C1		;47bd   ; suelto
	res 5,b		;47bf
L_47C1:
	ld e,08fh		;47c1   ; el mando del puerto 1
	ld a,00fh		;47c3
	call 00093h		;47c5   ; BIOS WRTPSG - Writes data to PSG-register | el PSG, para leer el puerto 1
	ld a,00eh		;47c8
	call 00096h		;47ca   ; BIOS RDPSG - Reads value from PSG-register | el registro 14: las palancas
	or 0c0h		;47cd
	bit 4,a		;47cf   ; boton 1
	jr z,mira_boton		;47d1
	bit 5,a		;47d3   ; boton 2
	jr z,mira_boton		;47d5
	jr mira_fin		;47d7
mira_boton:
	res 5,b		;47d9
mira_fin:
	ld a,b			;47db
	ret			;47dc
mando_de_la_demo:		; Un byte de la tabla cada cuatro cuadros
	ld hl,0e180h		;47dd   ; 0xE180: ritmo de la grabacion
	inc (hl)			;47e0
	ld a,(hl)			;47e1
	cp 004h		;47e2   ; cada cuatro cuadros
	ret nz			;47e4
	ld (hl),000h		;47e5
	ld hl,0e181h		;47e7   ; 0xE181: puesto en la grabacion
	ld a,(hl)			;47ea
	cp 0ffh		;47eb   ; se acabo la tabla
	jr z,demo_sin_mando		;47ed
	inc (hl)			;47ef   ; el siguiente, para la proxima
	ld d,000h		;47f0
	ld e,a			;47f2
	ld hl,0480eh		;47f3   ; la grabacion
	add hl,de			;47f6
	ld a,(hl)			;47f7
	ld b,a			;47f8
	and 003h		;47f9   ; los bits de arriba y abajo
	cp 003h		;47fb
	jr z,L_4803		;47fd
	ld a,b			;47ff
	xor 003h		;4800   ; cambiados uno por otro: la grabacion esta hecha con la palanca al reves
	ld b,a			;4802
L_4803:
	ld a,b			;4803
	ld (0e009h),a		;4804   ; como si lo hubiera leido 0x4B8C
	ret			;4807
demo_sin_mando:
	ld a,0feh		;4808   ; arriba, hasta que se estrelle
	ld (0e009h),a		;480a   ; 0xE009: el mando de ahora
	ret			;480d

; ----------------------------------------------------------------------
; DATOS grabacion: 256 bytes de mando, a cero lo apretado: arriba, abajo,
;   izquierda, derecha y los dos botones. Se leen 255
;   0x480e..0x490e  (256 bytes)
DATA_grabacion:
	defb 0ffh,0ffh,0ffh,0dfh,0ffh,0ffh,0ffh,0ffh,0ffh,0f7h,0f7h,0f7h,0f7h,0f7h,0f7h,0f7h	; 480e  ................
	defb 0f7h,0f7h,0f7h,0f7h,0f7h,0f7h,0f7h,0d7h,0d7h,0dfh,0ffh,0dbh,0dbh,0fbh,0dbh,0dfh	; 481e  ................
	defb 0ffh,0dfh,0dfh,0ffh,0ffh,0ffh,0dfh,0dfh,0ffh,0ffh,0dfh,0dfh,0f7h,0d6h,0f6h,0d6h	; 482e  ................
	defb 0d6h,0f6h,0deh,0deh,0feh,0deh,0f6h,0f6h,0d6h,0f6h,0d6h,0d6h,0f6h,0d6h,0f6h,0d6h	; 483e  ................
	defb 0d6h,0f6h,0d6h,0d6h,0f6h,0d6h,0d6h,0f6h,0f6h,0d6h,0f6h,0f6h,0d6h,0d6h,0f6h,0deh	; 484e  ................
	defb 0deh,0fah,0dbh,0dbh,0fbh,0dbh,0dbh,0fbh,0dbh,0dbh,0fbh,0fbh,0dfh,0dfh,0ffh,0d7h	; 485e  ................
	defb 0f7h,0f7h,0d7h,0f7h,0f7h,0d7h,0f7h,0d7h,0d7h,0f7h,0d7h,0d7h,0f7h,0d7h,0d7h,0f7h	; 486e  ................
	defb 0dfh,0dbh,0fbh,0dbh,0fbh,0fbh,0dbh,0fbh,0dbh,0dbh,0fbh,0dbh,0dbh,0fbh,0dbh,0fbh	; 487e  ................
	defb 0fbh,0dbh,0dfh,0fdh,0ddh,0fdh,0fdh,0ddh,0fdh,0fdh,0ddh,0f5h,0f7h,0d7h,0f7h,0d7h	; 488e  ................
	defb 0d7h,0d7h,0f7h,0d7h,0d7h,0f7h,0d7h,0f7h,0f6h,0d6h,0feh,0feh,0deh,0feh,0deh,0feh	; 489e  ................
	defb 0feh,0deh,0feh,0dah,0dah,0fah,0dah,0fah,0fah,0dah,0fah,0dah,0dah,0fah,0dah,0fah	; 48ae  ................
	defb 0fah,0dfh,0d7h,0f7h,0d7h,0f7h,0f7h,0d7h,0f7h,0d7h,0d7h,0f7h,0d7h,0d7h,0f7h,0d7h	; 48be  ................
	defb 0d7h,0f7h,0d7h,0d7h,0f7h,0d7h,0d7h,0ffh,0dfh,0fbh,0fbh,0dbh,0fbh,0dbh,0dbh,0fbh	; 48ce  ................
	defb 0dbh,0fbh,0ffh,0dfh,0dfh,0dfh,0fbh,0dbh,0dbh,0fbh,0dbh,0dfh,0d7h,0f7h,0d7h,0d7h	; 48de  ................
	defb 0f7h,0d7h,0d7h,0f7h,0f7h,0d7h,0f7h,0f7h,0d7h,0f7h,0d7h,0d7h,0f7h,0d7h,0f7h,0f7h	; 48ee  ................
	defb 0d7h,0d7h,0ffh,0dbh,0fbh,0fbh,0dbh,0fbh,0dbh,0dbh,0dbh,0dbh,0dbh,0dbh,0fbh,0ffh	; 48fe  ................

; ======================================================================
; CODIGO 0x490e..0x49c1  (179 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== MUERTE Y RONDA NUEVA =====
; ----------------------------------------------------------------------
mira_final:
	ld a,(0e000h)		;490e   ; 0xE000: el estado: 1 ronda acabada, 2 muerta, 3 ha salido, 4 quietos, 5 se va, 6 hay partida, 7 fin
	bit 1,a		;4911   ; bit 1: ronda terminada
	jr nz,ronda_nueva		;4913
	bit 2,a		;4915   ; bit 2: nave perdida
	jr nz,nave_perdida		;4917
	ret			;4919
ronda_nueva:
	res 1,a		;491a   ; bit 1, fuera: ronda acabada
	ld (0e000h),a		;491c   ; 0xE000: el estado: 1 ronda acabada, 2 muerta, 3 ha salido, 4 quietos, 5 se va, 6 hay partida, 7 fin
	ld de,03a9ch		;491f   ; fila 20, columna 28 de la pantalla
	call 0e60eh		;4922   ; ahi se va a escribir
	ld hl,0e007h		;4925   ; la ronda
	inc (hl)			;4928   ; la siguiente
	ld a,(hl)			;4929
	cp 064h		;492a   ; despues de la 99
	jr nz,L_4931		;492c
	ld a,001h		;492e   ; vuelve la 1
	ld (hl),a			;4930
L_4931:
	call pinta_ronda		;4931   ; su numero, a la pantalla
	ei			;4934
	ld a,002h		;4935   ; otra vez la primera fase
	ld (0e00ch),a		;4937   ; 0xE00C: la fase, un bit por fase
	call deposito_lleno		;493a   ; con el deposito lleno
	jp mas_dificil		;493d   ; y mas dificil
nave_perdida:
	ld a,(0e03ah)		;4940   ; 0xE03A: la nave: como estalla
	or a			;4943
	ret nz			;4944   ; todavia esta estallando
	call espera		;4945   ; una espera
	ld hl,0e00ch		;4948   ; 0xE00C: la fase, un bit por fase
	bit 6,(hl)		;494b   ; bit 6: en el tunel
	jr nz,L_4959		;494d
	ld a,(hl)			;494f
	and 0aah		;4950   ; en una fortaleza
	jr z,muerte_en_el_espacio		;4952
	call retrocede		;4954   ; vuelve al trozo de antes
	jr muerte_sigue		;4957
L_4959:
	call musica_de_nuevo		;4959   ; en el tunel solo cambia el sonido
	jr muerte_sigue		;495c
muerte_en_el_espacio:
	ld a,(hl)			;495e
	and 014h		;495f   ; las dos fases del espacio
	call nz,cielo_y_viento		;4961   ; otro cielo
muerte_sigue:
	call deposito_lleno		;4964   ; deposito lleno tambien aqui
	ld b,011h		;4967   ; las 17 fichas, a cero
	ld hl,0e010h		;4969   ; desde la primera
borra_todas:
	push bc			;496c
	ld b,010h		;496d   ; dieciseis bytes
L_496F:
	ld (hl),000h		;496f
	inc hl			;4971
	djnz L_496F		;4972
	pop bc			;4974
	djnz borra_todas		;4975
	ld hl,0e000h		;4977   ; 0xE000: el estado: 1 ronda acabada, 2 muerta, 3 ha salido, 4 quietos, 5 se va, 6 hay partida, 7 fin
	res 2,(hl)		;497a   ; bit 2, fuera: nave perdida
	ld hl,0e00bh		;497c   ; 0xE00B: las naves
	ld a,(hl)			;497f   ; las que habia
	dec (hl)			;4980   ; una nave menos
	jr z,$+89		;4981   ; era la ultima: 0x49DA
	call pinta_naves		;4983   ; las que quedan
	jp letrero_start		;4986   ; "START"
retrocede:		; Al principio del trozo anterior
	ld hl,0e143h		;4989   ; 0xE143: puesto en la lista de trozos
	ld a,(hl)			;498c
	or a			;498d
	jr z,L_4991		;498e
	dec (hl)			;4990   ; uno menos, si no era el primero
L_4991:
	ld a,016h		;4991
	ld (0e142h),a		;4993   ; 0xE142: tiras que faltan, de 22 a 1
	xor a			;4996
	ld (0e146h),a		;4997   ; 0xE146: pasos con prisa
	ld (0e147h),a		;499a   ; 0xE147: la prisa se ha acabado
	call borra_crateres		;499d   ; los crateres, borrados
sin_robot:
	ld hl,0e008h		;49a0   ; 0xE008: los avisos: 0 pintando, 2 titulo, 3 congelado, 5 demostracion, 7 robot
	res 7,(hl)		;49a3   ; el robot tendra que volver a salir
musica_de_nuevo:
	ld a,082h		;49a5
	ld (0e7b0h),a		;49a7   ; este silencio no llega a oirse: la peticion siguiente cae encima antes de que nadie la lea
	ld a,081h		;49aa
	ld (0e7b0h),a		;49ac   ; suena: la musica de la fortaleza
	ret			;49af
empieza_espacio:
	call sin_robot		;49b0
cielo_y_viento:
	ld a,082h		;49b3
	ld (0e7b0h),a		;49b5   ; suena: silencio
	call cielo_nuevo		;49b8   ; estrellas
	ld a,088h		;49bb
	ld (0e7b0h),a		;49bd   ; suena: el motor en el espacio
	ret			;49c0

; ----------------------------------------------------------------------
; DATOS enciende_sin_uso: Programa: R1 = E2 y a volver. Nadie salta aqui ni
;   hay ninguna palabra 49C1 en la ROM
;   0x49c1..0x49da  (25 bytes)
DATA_enciende_sin_uso:
	defb 0f3h,0c5h,03ah,006h,000h,03ch,04fh,03eh,0e2h,0edh,079h,0c1h,0c5h,03ah,006h,000h	; 49c1  ..:..<O>..y..:..
	defb 03ch,04fh,03eh,081h,0edh,079h,0c1h,0fbh,0c9h	; 49d1  <O>..y...

; ======================================================================
; CODIGO 0x49da..0x49fd  (35 bytes)
; ======================================================================


game_over:
	ld hl,0e000h		;49da   ; 0xE000: el estado: 1 ronda acabada, 2 muerta, 3 ha salido, 4 quietos, 5 se va, 6 hay partida, 7 fin
	set 4,(hl)		;49dd   ; bit 4: letrero: nadie se mueve
	ld a,082h		;49df
	ld (0e7b0h),a		;49e1   ; suena: silencio
	ld hl,049fdh		;49e4   ; "GAME OVER"
	ld de,0390ch		;49e7   ; fila 8, columna 12
	ld bc,00009h		;49ea   ; 9 bytes
	call 0e600h		;49ed
	ei			;49f0
	call espera		;49f1   ; una espera
	call limpia_variables		;49f4   ; todo a cero menos el record
	ld hl,0e000h		;49f7   ; 0xE000: el estado: 1 ronda acabada, 2 muerta, 3 ha salido, 4 quietos, 5 se va, 6 hay partida, 7 fin
	set 7,(hl)		;49fa   ; bit 7: al titulo
	ret			;49fc

; ----------------------------------------------------------------------
; DATOS t_game_over: "GAME OVER"
;   0x49fd..0x4a06  (9 bytes)
DATA_t_game_over:
	defb 047h,041h,04dh,045h,020h,04fh,056h,045h,052h	; 49fd  GAME OVER

; ======================================================================
; CODIGO 0x4a06..0x4a9b  (149 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== EMPIEZA UNA FASE =====
; ----------------------------------------------------------------------
prepara_fase:		; Solo si el bit 0 de la fase esta a cero
	ld hl,0e000h		;4a06   ; 0xE000: el estado: 1 ronda acabada, 2 muerta, 3 ha salido, 4 quietos, 5 se va, 6 hay partida, 7 fin
	res 1,(hl)		;4a09   ; bit 1, fuera: ronda acabada
	ld hl,0e00ch		;4a0b   ; 0xE00C: la fase, un bit por fase
	bit 0,(hl)		;4a0e   ; ya preparada
	ret nz			;4a10
	set 0,(hl)		;4a11
	xor a			;4a13
	ld (0e034h),a		;4a14   ; 0xE034: la nave: estado
	call borra_terreno		;4a17   ; el terreno, en negro
	call empieza_fase		;4a1a
	xor a			;4a1d
	ld (0e143h),a		;4a1e   ; desde el primer trozo
	ld (0e146h),a		;4a21   ; y con el arranque rapido (0x4B5D)
	ld (0e147h),a		;4a24   ; 0xE147: la prisa se ha acabado
	ld a,016h		;4a27
	ld (0e142h),a		;4a29   ; 0xE142: tiras que faltan, de 22 a 1
	ld a,082h		;4a2c
	ld (0e7b0h),a		;4a2e   ; suena: silencio
	ld hl,0e00ch		;4a31   ; 0xE00C: la fase, un bit por fase
	ld a,(hl)			;4a34
	and 014h		;4a35   ; espacio
	jp nz,empieza_espacio		;4a37
	ld a,081h		;4a3a
	ld (0e7b0h),a		;4a3c   ; suena: la musica de la fortaleza
	bit 6,(hl)		;4a3f   ; bit 6: el tunel
	jp nz,tunel_paredes		;4a41   ; sus paredes
borra_crateres:		; Los diez huecos de lo que se ha destruido
	ld iy,0e150h		;4a44   ; las diez, usadas o no: con las que estan a cero escribe en 0x0000 y 0x0020 de la VRAM, y rompe el dibujo del caracter 04, la punta de los tejados
	ld b,00ah		;4a48   ; diez
L_4A4A:
	push bc			;4a4a
	ld e,(iy+001h)		;4a4b   ; la X
	ld d,(iy+002h)		;4a4e   ; el dibujo
	ld hl,0525eh		;4a51   ; cuatro ceros
	ld bc,00202h		;4a54
	call pinta_recuadro		;4a57   ; cuatro casillas en negro
	call crater_libre		;4a5a   ; y la ficha, libre
	inc iy		;4a5d   ; la ficha siguiente
	inc iy		;4a5f
	inc iy		;4a61
	pop bc			;4a63
	djnz L_4A4A		;4a64
	ret			;4a66
borra_terreno:		; Las 22 tiras de la pantalla, a cero
	ld hl,05145h		;4a67
L_4A6A:
	call sitio		;4a6a   ; donde empieza la tira
	ret z			;4a6d   ; no hay mas tiras
	call 0e60eh		;4a6e   ; ahi se va a escribir
L_4A71:
	push bc			;4a71   ; una casilla vacia
	ld a,(00006h)		;4a72   ; el puerto de datos del VDP
	ld c,a			;4a75
	ld a,000h		;4a76   ; el caracter 00
	out (c),a		;4a78
	pop bc			;4a7a
	djnz L_4A71		;4a7b   ; toda la tira
	ei			;4a7d
	jr L_4A6A		;4a7e
pinta_naves:		; Las que quedan, sin contar la que vuela
	ld a,(hl)			;4a80
	cp 005h		;4a81   ; con cinco o mas no cambia nada
	ret nc			;4a83
	add a,a			;4a84   ; dos bytes por direccion
	ld e,a			;4a85
	ld d,000h		;4a86
	ld hl,l4a99h		;4a88   ; 0x4A99 es la direccion de la tabla menos dos: el cero no se pide
	add hl,de			;4a8b
	ld a,(hl)			;4a8c
	inc hl			;4a8d
	ld h,(hl)			;4a8e
	ld l,a			;4a8f
	ld de,03ad6h		;4a90   ; abajo a la derecha
	ld bc,00006h		;4a93   ; seis casillas
	call 0e600h		;4a96
L_4A99:
	ei			;4a99
	ret			;4a9a

; ----------------------------------------------------------------------
; DATOS dir_naves: Cuatro direcciones, para 1 a 4 naves
;   0x4a9b..0x4aa3  (8 bytes)
DATA_dir_naves:
	defw 04aa3h	; 4a9b  -> DATA_t_naves
	defw 04aa9h	; 4a9d
	defw 04aafh	; 4a9f
	defw 04ab5h	; 4aa1

; ----------------------------------------------------------------------
; DATOS t_naves: Los cuatro dibujos: ninguna, una, dos y tres naves de reserva
;   0x4aa3..0x4abb  (24 bytes)
DATA_t_naves:
	defb 020h,020h,020h,020h,020h,020h	; 4aa3
	defb 042h,020h,020h,020h,020h,020h	; 4aa9
	defb 042h,020h,042h,020h,020h,020h	; 4aaf
	defb 042h,020h,042h,020h,042h,020h	; 4ab5

; ======================================================================
; CODIGO 0x4abb..0x4c72  (439 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LO QUE PASA EN CADA FASE =====
; 0xE00C lleva la fase en un bit: 1, 3, 5 y 7 las fortalezas; 2 y 4 el espacio; 6 el tunel. Al acabar cada una, `rlc`. El bit 0 dice "ya preparada".
; ----------------------------------------------------------------------
fase_en_marcha:
	ld a,(0e000h)		;4abb   ; 0xE000: el estado: 1 ronda acabada, 2 muerta, 3 ha salido, 4 quietos, 5 se va, 6 hay partida, 7 fin
	bit 2,a		;4abe   ; la nave esta estallando
	ret nz			;4ac0
	ld a,(0e008h)		;4ac1   ; 0xE008: los avisos: 0 pintando, 2 titulo, 3 congelado, 5 demostracion, 7 robot
	bit 7,a		;4ac4   ; bit 7: el robot
	jp nz,robot		;4ac6
	ld hl,0e00ch		;4ac9   ; 0xE00C: la fase, un bit por fase
	ld a,(hl)			;4acc
	and 0aah		;4acd   ; AA = las cuatro fortalezas
	jr z,fase_espacio		;4acf
	call misil		;4ad1   ; el misil que persigue
	call balas_de_lado		;4ad4   ; las balas de lado
	call balas_de_frente		;4ad7   ; las balas de frente
	call cohetes		;4ada   ; los cohetes de los silos
	call cuenta_paso		;4add   ; cuando toca mover el terreno
	ld a,b			;4ae0
	ld (0e13fh),a		;4ae1   ; 0xE13F: vueltas que faltan para el paso
	or a			;4ae4
	ret nz			;4ae5   ; todavia no: en 0xE13F quedan vueltas
	ld a,(0e134h)		;4ae6   ; a contar otra vez
	ld (0e13fh),a		;4ae9   ; 0xE13F: vueltas que faltan para el paso
	call paso_del_terreno		;4aec   ; un paso del terreno
	call canones_de_lado		;4aef   ; cañones que miran de lado
	call canones_de_frente		;4af2   ; cañones que miran de frente
	call silos		;4af5   ; silos
	ld hl,0e000h		;4af8   ; 0xE000: el estado: 1 ronda acabada, 2 muerta, 3 ha salido, 4 quietos, 5 se va, 6 hay partida, 7 fin
	bit 3,(hl)		;4afb   ; bit 3: la nave ha salido por el fondo
	ret z			;4afd
	res 3,(hl)		;4afe
	res 5,(hl)		;4b00
	ld hl,0e00ch		;4b02   ; 0xE00C: la fase, un bit por fase
	res 0,(hl)		;4b05   ; bit 0, fuera: fase ya preparada
	rlc (hl)		;4b07   ; la fase siguiente, sin preparar
	ret			;4b09
fase_espacio:
	ld a,(hl)			;4b0a
	and 014h		;4b0b   ; 14 = las dos fases del espacio
	jr z,fase_tunel		;4b0d
	ld a,(0e177h)		;4b0f   ; 0xE177: ritmo del espacio
	inc a			;4b12
	ld (0e177h),a		;4b13   ; 0xE177: ritmo del espacio
	cp 002h		;4b16   ; todo va cada dos cuadros
	jr c,espacio_comun		;4b18   ; aun no
	xor a			;4b1a
	ld (0e177h),a		;4b1b   ; 0xE177: ritmo del espacio
	bit 4,(hl)		;4b1e   ; la segunda vez, los platillos
	jr nz,espacio_platillos		;4b20
	call cazas		;4b22   ; la primera, los cazas
	jr espacio_comun		;4b25
espacio_platillos:
	call platillos		;4b27
espacio_comun:
	call estrellas_parpadean		;4b2a   ; las estrellas que parpadean
	call satelite		;4b2d   ; el satelite
	ld hl,0e000h		;4b30   ; 0xE000: el estado: 1 ronda acabada, 2 muerta, 3 ha salido, 4 quietos, 5 se va, 6 hay partida, 7 fin
	bit 3,(hl)		;4b33   ; bit 3: la nave ha salido por el fondo?
	ret z			;4b35
	res 3,(hl)		;4b36
	res 5,(hl)		;4b38
	ld hl,0e00ch		;4b3a   ; 0xE00C: la fase, un bit por fase
	res 0,(hl)		;4b3d   ; bit 0, fuera: fase ya preparada
	rlc (hl)		;4b3f   ; a la fase siguiente
	ret			;4b41
fase_tunel:
	bit 6,(hl)		;4b42
	ret z			;4b44
	call cazas		;4b45   ; los mismos cazas, de otro color
	call tunel_corre		;4b48   ; las paredes que corren
	ld hl,0e000h		;4b4b   ; 0xE000: el estado: 1 ronda acabada, 2 muerta, 3 ha salido, 4 quietos, 5 se va, 6 hay partida, 7 fin
	bit 3,(hl)		;4b4e   ; bit 3: la nave ha salido por el fondo?
	ret z			;4b50
	res 3,(hl)		;4b51
	res 5,(hl)		;4b53
	ld hl,0e00ch		;4b55   ; 0xE00C: la fase, un bit por fase
	res 0,(hl)		;4b58   ; bit 0, fuera: fase ya preparada
	rlc (hl)		;4b5a
	ret			;4b5c
cuenta_paso:		; B = las vueltas que faltan para el paso siguiente
	ld a,(0e13fh)		;4b5d   ; 0xE13F: vueltas que faltan para el paso
	dec a			;4b60
	ld b,a			;4b61
	ld a,(0e008h)		;4b62   ; 0xE008: los avisos: 0 pintando, 2 titulo, 3 congelado, 5 demostracion, 7 robot
	bit 5,a		;4b65   ; en la demostracion no hay prisa
	ret nz			;4b67
	ld a,(0e144h)		;4b68   ; 0xE144: el trozo de abajo
	or a			;4b6b
	ret nz			;4b6c   ; el trozo de abajo no esta vacio
	ld a,(0e147h)		;4b6d   ; 0xE147: la prisa se ha acabado
	or a			;4b70
	ret nz			;4b71   ; ya no es el principio de la fase
	ld a,b			;4b72
	or a			;4b73
	jr z,prisa_un_paso		;4b74
	cp 001h		;4b76
	jr z,prisa_un_paso		;4b78
	dec b			;4b7a   ; en el vacio de antes de la fortaleza, el doble de deprisa
	ret			;4b7b
prisa_un_paso:
	ld hl,0e146h		;4b7c   ; 0xE146: pasos con prisa
	ld a,(hl)			;4b7f
	cp 014h		;4b80   ; veinte pasos con prisa
	jr z,prisa_se_acabo		;4b82
	inc (hl)			;4b84   ; un paso mas con prisa
	ret			;4b85
prisa_se_acabo:
	ld a,001h		;4b86
	ld (0e147h),a		;4b88   ; 0xE147: la prisa se ha acabado
	ret			;4b8b

; ----------------------------------------------------------------------
; ===== EL MANDO =====
; ----------------------------------------------------------------------
lee_mando:		; 0xE009: arriba, abajo, izquierda, derecha, barra y GRAPH, a cero si estan apretados. El mando del puerto 1 se suma
	ld a,008h		;4b8c   ; fila 8 del teclado
	call 00141h		;4b8e   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	ld b,0ffh		;4b91
	bit 5,a		;4b93   ; cursor arriba
	jp nz,L_4B9A		;4b95   ; suelto
	res 0,b		;4b98
L_4B9A:
	bit 6,a		;4b9a   ; cursor abajo
	jp nz,L_4BA1		;4b9c   ; suelto
	res 1,b		;4b9f
L_4BA1:
	bit 4,a		;4ba1   ; cursor izquierda
	jp nz,L_4BA8		;4ba3   ; suelto
	res 2,b		;4ba6
L_4BA8:
	bit 7,a		;4ba8   ; cursor derecha
	jp nz,L_4BAF		;4baa   ; suelto
	res 3,b		;4bad
L_4BAF:
	bit 0,a		;4baf   ; la barra
	jp nz,L_4BB6		;4bb1   ; suelta
	res 4,b		;4bb4
L_4BB6:
	ld a,006h		;4bb6   ; fila 6
	call 00141h		;4bb8   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 2,a		;4bbb   ; GRAPH
	jp nz,L_4BC2		;4bbd   ; suelto
	res 5,b		;4bc0
L_4BC2:
	ld e,08fh		;4bc2   ; el valor para el registro 15
	ld a,00fh		;4bc4   ; el puerto 1 del mando
	call 00093h		;4bc6   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,00eh		;4bc9   ; sus seis entradas
	call 00096h		;4bcb   ; BIOS RDPSG - Reads value from PSG-register
	or 0c0h		;4bce
	and b			;4bd0   ; las dos cosas juntas
	ld (0e009h),a		;4bd1   ; 0xE009: el mando de ahora
	ld a,007h		;4bd4   ; fila 7
	call 00141h		;4bd6   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 4,a		;4bd9   ; STOP
	call z,tecla_stop		;4bdb
	ret			;4bde
inercia:		; Cuanto mas tiempo se empuja hacia un lado, mas tarda la nave en obedecer al siguiente
	ld a,(0e009h)		;4bdf   ; 0xE009: el mando de ahora
	ld b,a			;4be2
	and 00fh		;4be3   ; solo las direcciones
	cp 00fh		;4be5   ; nada apretado
	jr z,inercia_a_cero		;4be7
	ld b,a			;4be9
	and 00fh		;4bea
	ld b,a			;4bec
	ld a,(0e00ah)		;4bed   ; 0xE00A: la direccion que se obedece
	and 00fh		;4bf0
	ld c,a			;4bf2
	cp b			;4bf3   ; la misma direccion que antes?
	jr z,misma_direccion		;4bf4
	ld a,(0e13eh)		;4bf6   ; 0xE13E: la inercia que queda
	or a			;4bf9
	ret nz			;4bfa   ; aun le queda inercia de la anterior
	ld a,(0e009h)		;4bfb   ; 0xE009: el mando de ahora
	ld (0e00ah),a		;4bfe   ; la direccion nueva
inercia_a_cero:
	xor a			;4c01
	ld (0e13dh),a		;4c02   ; 0xE13D: cuadros empujando hacia el mismo lado
	ret			;4c05
misma_direccion:
	ld hl,0e13eh		;4c06   ; 0xE13E: la inercia que queda
	ld a,(0e13dh)		;4c09   ; 0xE13D: cuadros empujando hacia el mismo lado
	inc a			;4c0c   ; un cuadro mas
	cp 028h		;4c0d   ; menos de 40 cuadros
	jr nc,inercia_media		;4c0f
	ld (hl),002h		;4c11   ; dos pasos de inercia
	jr inercia_apunta		;4c13
inercia_media:
	cp 050h		;4c15   ; hasta 80
	jr nc,inercia_larga		;4c17
	ld (hl),003h		;4c19
	jr inercia_apunta		;4c1b
inercia_larga:
	ld (hl),004h		;4c1d
inercia_apunta:
	ld (0e13dh),a		;4c1f   ; 0xE13D: cuadros empujando hacia el mismo lado
	ret			;4c22

; ----------------------------------------------------------------------
; ===== LA NAVE =====
; Fichas de 16 bytes desde 0xE010: +0 Y, +1 X, +2 dibujo, +3 color, +4 estado, +5 descenso (0 arriba, 30 abajo), +6 lado (0 a 20), +9 recorrido, +A como estalla, +B a +E la explosion, +F existe.
; ----------------------------------------------------------------------
nave:
	ld a,(0e000h)		;4c23   ; 0xE000: el estado: 1 ronda acabada, 2 muerta, 3 ha salido, 4 quietos, 5 se va, 6 hay partida, 7 fin
	bit 6,a		;4c26   ; bit 6: hay partida?
	ret z			;4c28
	bit 7,a		;4c29   ; bit 7: sin naves: al titulo?
	ret nz			;4c2b
	bit 2,a		;4c2c   ; estallando
	ret nz			;4c2e
	bit 3,a		;4c2f   ; saliendo
	ret nz			;4c31
	ld a,(0e008h)		;4c32   ; 0xE008: los avisos: 0 pintando, 2 titulo, 3 congelado, 5 demostracion, 7 robot
	bit 3,a		;4c35   ; bit 3: congelado al estallar la nave?
	ret nz			;4c37
	ld iy,0e030h		;4c38   ; la ficha de la nave
	ld a,(iy+004h)		;4c3c   ; su estado
	or a			;4c3f   ; ya hay nave
	jr nz,$+86		;4c40   ; si: 0x4C96
	ld de,0e030h		;4c42   ; 0xE030: la nave: Y
	ld hl,04c72h		;4c45   ; nave nueva: las tres fichas
	ld bc,00024h		;4c48   ; 36 bytes
	ldir		;4c4b   ; cuerpo, partes rojas y principio de la sombra
	ld a,(0e00ch)		;4c4d   ; 0xE00C: la fase, un bit por fase
	and 040h		;4c50   ; en el tunel
	jr z,nave_con_sombra		;4c52
	ld a,070h		;4c54   ; la nave en contraluz: solo su contorno
	ld (0e032h),a		;4c56
	ld a,074h		;4c59
	ld (0e042h),a		;4c5b
nave_con_sombra:
	ld a,001h		;4c5e   ; 0xE05F: la sombra existe
	ld (0e05fh),a		;4c60
	ld a,(0e00ch)		;4c63   ; 0xE00C: la fase, un bit por fase
	and 014h		;4c66   ; las dos fases del espacio
	ret z			;4c68   ; fuera del espacio
	ld a,0e0h		;4c69   ; en el espacio no hay sombra
	ld (0e050h),a		;4c6b   ; sin sombra
	ld (0e051h),a		;4c6e
	ret			;4c71

; ----------------------------------------------------------------------
; DATOS nave_nueva: Las 36 primeras casillas de sus tres fichas: cuerpo blanco
;   (dibujo 00), partes rojas (04) y sombra (18) negra, 0x38 puntos mas abajo
;   0x4c72..0x4c96  (36 bytes)
DATA_nave_nueva:
	defb 050h,020h,000h,00fh,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h	; 4c72  P ..............
	defb 050h,020h,004h,006h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h	; 4c82  P ..............
	defb 088h,020h,018h,001h	; 4c92

; ======================================================================
; CODIGO 0x4c96..0x50a9  (1043 bytes)
; ======================================================================


nave_en_marcha:
	ld a,(0e033h)		;4c96   ; sin color, la nave ya no se ve
	or a			;4c99
	jr nz,nave_mueve		;4c9a
	xor a			;4c9c
	ld (0e053h),a		;4c9d   ; y su sombra tampoco
nave_mueve:
	call nave_se_va		;4ca0   ; si la fase se acaba, se va sola
	call disparos_avanzan		;4ca3   ; sus disparos
	ld iy,0e030h		;4ca6   ; la ficha de la nave
	ld a,(0e00ch)		;4caa   ; 0xE00C: la fase, un bit por fase
	bit 6,a		;4cad   ; bit 6: el tunel?
	call nz,color_por_altura		;4caf   ; en el tunel cambia de color con la altura
	ld hl,0e135h		;4cb2   ; 0xE135: ritmo de la nave
	inc (hl)			;4cb5   ; un cuadro mas
	ld a,003h		;4cb6   ; un paso cada tres cuadros
	cp (hl)			;4cb8
	ret nz			;4cb9   ; aun no toca
	ld (hl),000h		;4cba
	ld a,(0e009h)		;4cbc   ; 0xE009: el mando de ahora
	ld c,a			;4cbf
	and 00fh		;4cc0   ; la direccion
	ld b,a			;4cc2
	ld a,(0e00ah)		;4cc3   ; 0xE00A: la direccion que se obedece
	and 00fh		;4cc6
	cp b			;4cc8
	jr z,nave_sin_combustible		;4cc9   ; la direccion no ha cambiado
	ld a,(0e13eh)		;4ccb   ; 0xE13E: la inercia que queda
	or a			;4cce
	jr z,nave_sin_combustible		;4ccf   ; ni queda inercia
	dec a			;4cd1   ; un paso menos de inercia
	ld (0e13eh),a		;4cd2   ; 0xE13E: la inercia que queda
	ld a,(0e00ah)		;4cd5   ; con inercia, la nave sigue la direccion de antes
	ld c,a			;4cd8
nave_sin_combustible:
	ld a,(0e176h)		;4cd9   ; 0xE176: el combustible, de 0 a 16
	cp 001h		;4cdc   ; le queda un punto
	jr nz,nave_obedece		;4cde
	res 1,c		;4ce0   ; abajo, apretado
	set 0,c		;4ce2   ; y arriba, suelto: la nave cae
nave_obedece:
	ld a,c			;4ce4
	cp 0ffh		;4ce5
	call z,nave_recta		;4ce7   ; sin tocar nada, la nave recta
	bit 1,c		;4cea   ; abajo
	call z,nave_baja		;4cec
	bit 0,c		;4cef   ; arriba
	call z,nave_sube		;4cf1
	bit 2,c		;4cf4   ; izquierda
	call z,nave_izquierda		;4cf6
	bit 3,c		;4cf9   ; derecha
	call z,nave_derecha		;4cfb
	ld a,(0e033h)		;4cfe   ; 0xE033: la nave: color
	or a			;4d01
	ret z			;4d02   ; invisible, no dispara
	bit 4,c		;4d03   ; la barra
	jp z,dispara		;4d05
	bit 5,c		;4d08   ; GRAPH o un boton
	jp z,dispara		;4d0a
	xor a			;4d0d
	ld (0e17dh),a		;4d0e   ; disparo suelto
	ret			;4d11
nave_baja:
	ld a,(iy+005h)		;4d12   ; cuanto ha bajado
	cp 030h		;4d15   ; ya esta abajo
	jp z,nave_recta		;4d17
	inc (iy+005h)		;4d1a   ; baja un punto
	inc (iy+000h)		;4d1d   ; en la pantalla y en la altura; la sombra no se mueve
	inc (iy+010h)		;4d20
	call nave_morro_abajo		;4d23   ; el morro hacia abajo
	ld a,(0e139h)		;4d26   ; 0xE139: la altura: de 40 a 10
	dec a			;4d29   ; un punto menos en la regla
	ld (0e139h),a		;4d2a   ; 0xE139: la altura: de 40 a 10
	ret			;4d2d
nave_sube:
	ld iy,0e030h		;4d2e   ; la ficha de la nave
	ld a,(iy+005h)		;4d32   ; cuanto ha bajado
	or a			;4d35
	jp z,nave_recta		;4d36   ; ya esta arriba
	dec (iy+005h)		;4d39   ; uno menos: cuanto ha bajado
	dec (iy+000h)		;4d3c   ; uno menos: la Y
	dec (iy+010h)		;4d3f
	call nave_morro_arriba		;4d42   ; el morro hacia arriba
	ld a,(0e139h)		;4d45   ; 0xE139: la altura: de 40 a 10
	inc a			;4d48
	ld (0e139h),a		;4d49   ; 0xE139: la altura: de 40 a 10
	ret			;4d4c
nave_izquierda:
	ld iy,0e030h		;4d4d   ; la ficha de la nave
	ld a,(iy+006h)		;4d51   ; su lado
	or a			;4d54
	ret z			;4d55   ; al borde
	call paso_izquierda		;4d56   ; el cuerpo
	call ficha_siguiente		;4d59   ; a la ficha de las partes rojas
	call paso_izquierda		;4d5c   ; las partes rojas
	call ficha_siguiente		;4d5f   ; a la de la sombra
	ld a,(0e00ch)		;4d62   ; 0xE00C: la fase, un bit por fase
	and 014h		;4d65   ; las dos fases del espacio
	ret nz			;4d67   ; en el espacio no hay sombra que mover
paso_izquierda:		; Ir de lado en esta perspectiva: dos puntos en X y uno en Y
	dec (iy+006h)		;4d68   ; uno menos: el lado
	dec (iy+001h)		;4d6b   ; uno menos: la X
	dec (iy+001h)		;4d6e   ; uno menos: la X
	dec (iy+000h)		;4d71   ; uno menos: la Y
	ret			;4d74
nave_derecha:
	ld iy,0e030h		;4d75   ; la ficha de la nave
	ld a,(iy+006h)		;4d79   ; su lado
	cp 020h		;4d7c   ; al borde: 32 pasos
	ret z			;4d7e
	call paso_derecha		;4d7f   ; el cuerpo
	call ficha_siguiente		;4d82
	call paso_derecha		;4d85   ; las partes rojas
	call ficha_siguiente		;4d88
	ld a,(0e00ch)		;4d8b   ; 0xE00C: la fase, un bit por fase
	and 014h		;4d8e   ; las dos fases del espacio
	ret nz			;4d90   ; en el espacio, nada mas
paso_derecha:
	inc (iy+006h)		;4d91   ; uno mas: el lado
	inc (iy+001h)		;4d94   ; uno mas: la X
	inc (iy+001h)		;4d97   ; uno mas: la X
	inc (iy+000h)		;4d9a   ; uno mas: la Y
	ret			;4d9d

; ----------------------------------------------------------------------
; ===== EL DISPARO =====
; ----------------------------------------------------------------------
dispara:		; Uno por cada vez que se aprieta, y cuando se han contado cuatro pasos de tres cuadros con el boton apretado
	ld a,(0e136h)		;4d9e   ; 0xE136: ritmo del disparo
	inc a			;4da1   ; un paso mas con el boton apretado
	ld (0e136h),a		;4da2   ; 0xE136: ritmo del disparo
	cp 004h		;4da5   ; el cuarto
	ret nz			;4da7
	xor a			;4da8
	ld (0e136h),a		;4da9   ; 0xE136: ritmo del disparo
	ld a,(0e17dh)		;4dac   ; 0xE17D: el disparo de este apreton ya ha salido
	or a			;4daf
	ret nz			;4db0   ; aun no ha soltado
	inc a			;4db1   ; desde ahora, hasta soltar
	ld (0e17dh),a		;4db2   ; 0xE17D: el disparo de este apreton ya ha salido
	ld iy,0e060h		;4db5   ; los cuatro disparos de la nave
	ld b,004h		;4db9   ; hasta cuatro en el aire
busca_disparo:
	ld a,(iy+00fh)		;4dbb   ; existe?
	or a			;4dbe
	jr z,disparo_nuevo		;4dbf
	call ficha_siguiente		;4dc1
	djnz busca_disparo		;4dc4   ; otra ficha
	ret			;4dc6   ; ya hay cuatro en el aire
disparo_nuevo:
	ld a,(0e030h)		;4dc7   ; sale de donde esta la nave
	ld (iy+000h),a		;4dca   ; la Y
	ld a,(0e031h)		;4dcd   ; 0xE031: la nave: X
	ld (iy+001h),a		;4dd0   ; la X
	ld (iy+002h),01ch		;4dd3   ; dibujo 1C, un trazo
	ld (iy+003h),00fh		;4dd7   ; color 15, blanco
	ld (iy+00fh),001h		;4ddb   ; ya existe
	ld a,(0e035h)		;4ddf   ; a su altura
	ld (iy+005h),a		;4de2   ; cuanto ha bajado
	ld a,(0e036h)		;4de5   ; 0xE036: la nave: lado, de 0 a 20
	ld (iy+006h),a		;4de8   ; el lado
	ld a,(0e039h)		;4deb   ; y con su recorrido
	ld (iy+009h),a		;4dee   ; lo que durara
	ld a,084h		;4df1
	ld (0e7b0h),a		;4df3   ; suena: el disparo
	ret			;4df6
disparos_avanzan:
	ld iy,0e060h		;4df7   ; los cuatro disparos de la nave
	ld b,004h		;4dfb   ; cuatro
L_4DFD:
	push bc			;4dfd
	ld a,(iy+00ah)		;4dfe   ; como estalla
	or a			;4e01   ; ha dado en algo
	jr nz,L_4E0B		;4e02
	ld a,(iy+00fh)		;4e04   ; existe?
	or a			;4e07
	call nz,disparo_avanza		;4e08
L_4E0B:
	call ficha_siguiente		;4e0b
	pop bc			;4e0e
	djnz L_4DFD		;4e0f
	ret			;4e11
disparo_avanza:
	call mira_si_sale		;4e12   ; fuera de la pantalla?
	ret nc			;4e15   ; ya no esta
	ld b,002h		;4e16   ; dos pasos por cuadro
adelante:		; B pasos hacia el fondo: X + 2, Y - 1
	inc (iy+009h)		;4e18   ; el recorrido
	dec (iy+000h)		;4e1b   ; uno menos: la Y
	inc (iy+001h)		;4e1e   ; uno mas: la X
	inc (iy+001h)		;4e21   ; uno mas: la X
	djnz adelante		;4e24
	ret			;4e26
mira_si_sale:		; Borra la ficha si llega al borde. Acarreo: sigue dentro
	ld a,(iy+000h)		;4e27   ; su Y
	or a			;4e2a
	jp z,borra_ficha		;4e2b   ; por arriba
	ld a,(iy+001h)		;4e2e   ; su X
	cp 0e8h		;4e31   ; por la derecha
	ret c			;4e33
	jp borra_ficha		;4e34
nave_se_va:		; Fin de fase: la nave vuela sola hasta salir por la derecha
	ld a,(0e000h)		;4e37   ; 0xE000: el estado: 1 ronda acabada, 2 muerta, 3 ha salido, 4 quietos, 5 se va, 6 hay partida, 7 fin
	bit 5,a		;4e3a   ; bit 5: el terreno se ha acabado
	ret z			;4e3c
	ld hl,0e138h		;4e3d   ; 0xE138: ritmo de la salida
	inc (hl)			;4e40
	ld a,004h		;4e41   ; cada cuatro cuadros
	cp (hl)			;4e43
	ret nz			;4e44
	ld (hl),000h		;4e45
	push iy		;4e47   ; el misil, fuera
	ld iy,0e100h		;4e49   ; el misil
	call borra_ficha		;4e4d
	ld iy,0e110h		;4e50   ; la segunda mitad del misil
	call borra_ficha		;4e54
	pop iy		;4e57
	ld iy,0e030h		;4e59   ; la ficha de la nave
	ld b,003h		;4e5d   ; cuerpo, partes rojas y sombra
	ld a,(0e00ch)		;4e5f   ; 0xE00C: la fase, un bit por fase
	and 014h		;4e62   ; las dos fases del espacio
	jr z,nave_se_va_ficha		;4e64
	ld b,002h		;4e66   ; en el espacio, sin sombra
nave_se_va_ficha:
	push bc			;4e68
	ld b,001h		;4e69   ; un solo paso
	call adelante		;4e6b   ; hacia el fondo
	call ficha_siguiente		;4e6e
	pop bc			;4e71
	djnz nave_se_va_ficha		;4e72
	ld iy,0e030h		;4e74   ; la ficha de la nave
	call mira_si_sale		;4e78   ; ha salido?
	ld a,(0e03fh)		;4e7b   ; aun se ve
	or a			;4e7e
	ret nz			;4e7f
	ld iy,0e040h		;4e80   ; las partes rojas de la nave
	call borra_ficha		;4e84
	ld iy,0e050h		;4e87   ; la sombra
	call borra_ficha		;4e8b
	ld hl,0e000h		;4e8e   ; 0xE000: el estado: 1 ronda acabada, 2 muerta, 3 ha salido, 4 quietos, 5 se va, 6 hay partida, 7 fin
	set 3,(hl)		;4e91   ; bit 3: a la fase siguiente
	ld a,082h		;4e93   ; silencio
	ld (0e7b0h),a		;4e95   ; suena: silencio
	ret			;4e98
ficha_siguiente:		; IY a la ficha siguiente (estropea DE)
	ld d,000h		;4e99   ; dieciseis bytes por ficha
	ld e,010h		;4e9b
	add iy,de		;4e9d
	ret			;4e9f

; ----------------------------------------------------------------------
; ===== EL DIBUJO DE LA NAVE =====
; ----------------------------------------------------------------------
nave_recta:		; El dibujo segun la fase: en el espacio, mas pequeña cuanto mas baja; en el tunel, su contorno
	ld iy,0e030h		;4ea0   ; la ficha de la nave
	ld a,(0e00ch)		;4ea4   ; 0xE00C: la fase, un bit por fase
	and 014h		;4ea7   ; en el espacio
	jr z,nave_recta_cerca		;4ea9
	ld iy,0e030h		;4eab   ; la ficha de la nave
	ld a,(iy+005h)		;4eaf   ; cuanto ha bajado
	cp 010h		;4eb2   ; cerca
	jr c,nave_recta_cerca		;4eb4
	cp 020h		;4eb6   ; a media altura
	jr c,nave_recta_media		;4eb8
	ld hl,0383ch		;4eba   ; lejos: dibujos 38 y 3C
	jr nave_recta_pone		;4ebd
nave_recta_cerca:
	ld hl,00004h		;4ebf   ; dibujos 00 y 04
	ld a,(0e00ch)		;4ec2   ; 0xE00C: la fase, un bit por fase
	and 040h		;4ec5   ; el tunel
	jr z,nave_recta_pone		;4ec7
	ld hl,07074h		;4ec9   ; dibujos 70 y 74
	jr nave_recta_pone		;4ecc
nave_recta_media:
	ld hl,02024h		;4ece   ; dibujos 20 y 24
nave_recta_pone:
	ld (iy+002h),h		;4ed1   ; el dibujo
	ld (iy+012h),l		;4ed4   ; el dibujo de su segunda ficha
	ret			;4ed7
nave_morro_arriba:		; Lo mismo, subiendo: 08 y 0C, 28 y 2C, 40 y 44, o 78 y 7C
	ld iy,0e030h		;4ed8   ; la ficha de la nave
	ld a,(0e00ch)		;4edc   ; 0xE00C: la fase, un bit por fase
	and 014h		;4edf   ; las dos fases del espacio
	jr z,nave_arriba_cerca		;4ee1
	ld a,(iy+005h)		;4ee3   ; cuanto ha bajado
	cp 010h		;4ee6
	jr c,nave_arriba_cerca		;4ee8
	cp 020h		;4eea
	jr c,nave_arriba_media		;4eec
	ld hl,04044h		;4eee   ; lejos
	jr nave_arriba_pone		;4ef1
nave_arriba_cerca:
	ld hl,0080ch		;4ef3
	ld a,(0e00ch)		;4ef6   ; 0xE00C: la fase, un bit por fase
	and 040h		;4ef9
	jr z,nave_arriba_pone		;4efb
	ld hl,0787ch		;4efd   ; en el tunel
	jr nave_arriba_pone		;4f00
nave_arriba_media:
	ld hl,0282ch		;4f02
nave_arriba_pone:
	ld (iy+002h),h		;4f05   ; el dibujo
	ld (iy+012h),l		;4f08   ; el dibujo de su segunda ficha
	ret			;4f0b
nave_morro_abajo:		; Bajando: 10 y 14, 30 y 34, 48 y 4C, u 80 y 84
	ld iy,0e030h		;4f0c   ; la ficha de la nave
	ld a,(0e00ch)		;4f10   ; 0xE00C: la fase, un bit por fase
	and 014h		;4f13   ; las dos fases del espacio
	jr z,nave_abajo_cerca		;4f15
	ld a,(iy+005h)		;4f17   ; cuanto ha bajado
	cp 010h		;4f1a
	jr c,nave_abajo_cerca		;4f1c
	cp 020h		;4f1e
	jr c,nave_abajo_media		;4f20
	ld hl,0484ch		;4f22   ; lejos
	jr nave_abajo_pone		;4f25
nave_abajo_cerca:
	ld hl,01014h		;4f27
	ld a,(0e00ch)		;4f2a   ; 0xE00C: la fase, un bit por fase
	and 040h		;4f2d
	jr z,nave_abajo_pone		;4f2f
	ld hl,08084h		;4f31   ; en el tunel
	jr nave_abajo_pone		;4f34
nave_abajo_media:
	ld hl,03034h		;4f36
nave_abajo_pone:
	ld (iy+002h),h		;4f39   ; el dibujo
	ld (iy+012h),l		;4f3c   ; el dibujo de su segunda ficha
	ret			;4f3f

; ----------------------------------------------------------------------
; ===== LAS DOS BARRAS =====
; ----------------------------------------------------------------------
barra_altura:		; La regla no cambia de caracteres: cambian los COLORES de los caracteres 21 a 29, linea a linea
	ld de,02108h		;4f40   ; los colores del caracter 21, primer tercio
	call barra_altura_tercio		;4f43
	ld de,02908h		;4f46   ; segundo tercio
	call barra_altura_tercio		;4f49
	ld de,03108h		;4f4c   ; tercero
barra_altura_tercio:
	ld a,(0e139h)		;4f4f   ; 0xE139: la altura: de 40 a 10
	ld b,a			;4f52
	ld a,040h		;4f53
	sub b			;4f55   ; lo que falta hasta arriba
	add a,008h		;4f56
	ld c,a			;4f58
	ld b,000h		;4f59
	ld a,00fh		;4f5b   ; en negro sobre blanco
	call 0e63bh		;4f5d
	ld a,(0e139h)		;4f60   ; la altura, leida otra vez: si la interrupcion la ha cambiado, se pinta un byte de mas, en el color del caracter 2A
	ld c,a			;4f63
	ld h,0f0h		;4f64   ; y el resto, en blanco sobre negro
	call 0e640h		;4f66   ; sigue por donde iba
	ei			;4f69
	ret			;4f6a
combustible:
	ld a,(0e000h)		;4f6b   ; 0xE000: el estado: 1 ronda acabada, 2 muerta, 3 ha salido, 4 quietos, 5 se va, 6 hay partida, 7 fin
	bit 5,a		;4f6e   ; la nave ya se va: no gasta
	ret nz			;4f70
	ld a,(0e03ah)		;4f71   ; 0xE03A: la nave: como estalla
	or a			;4f74
	ret nz			;4f75   ; ni estallando
	ld l,000h		;4f76
	ld a,(0e176h)		;4f78   ; 0xE176: el combustible, de 0 a 16
	rrca			;4f7b   ; dos puntos por casilla
	or a			;4f7c
	jr z,deposito_vacio		;4f7d
	bit 7,a		;4f7f   ; hay medio punto suelto
	jr z,barra_casillas		;4f81
	ld l,001h		;4f83   ; L: sobra medio
barra_casillas:
	and 07fh		;4f85
	jr z,deposito_vacio		;4f87
	ld c,a			;4f89   ; cuantas casillas
	ld de,038a2h		;4f8a   ; fila 5, columna 2 de la pantalla
	ld a,049h		;4f8d   ; casillas llenas
	call 0e63bh		;4f8f   ; las llenas
	ld a,l			;4f92
	or a			;4f93
	jr z,barra_sin_media		;4f94   ; y media, si toca
	push bc			;4f96
	ld a,(00006h)		;4f97   ; el puerto de datos del VDP
	ld c,a			;4f9a
	ld a,04ah		;4f9b   ; media casilla de combustible (4A)
	out (c),a		;4f9d
	pop bc			;4f9f
	jr barra_la_f		;4fa0
barra_sin_media:
	push bc			;4fa2
	ld a,(00006h)		;4fa3   ; el puerto de datos del VDP
	ld c,a			;4fa6
	ld a,020h		;4fa7   ; un hueco
	out (c),a		;4fa9
	pop bc			;4fab
barra_la_f:
	ld de,038aah		;4fac   ; la F del final
	call 0e60eh		;4faf   ; ahi se va a escribir
	push bc			;4fb2
	ld a,(00006h)		;4fb3   ; el puerto de datos del VDP
	ld c,a			;4fb6
	ld a,046h		;4fb7   ; la F (46)
	out (c),a		;4fb9
	pop bc			;4fbb
	ei			;4fbc
	ld hl,0e172h		;4fbd   ; 0xE172: vueltas hasta gastar un punto
	dec (hl)			;4fc0   ; vueltas hasta el punto siguiente
	ret nz			;4fc1   ; todavia no
	ld a,(0e00ch)		;4fc2   ; 0xE00C: la fase, un bit por fase
	and 054h		;4fc5   ; en el espacio y en el tunel
	jr nz,gasto_espacio		;4fc7
	ld a,(0e173h)		;4fc9   ; en la fortaleza, el ritmo de la ronda
	jr gasto_apunta		;4fcc
gasto_espacio:
	ld a,(0e174h)		;4fce   ; 0xE174: vueltas por punto en el espacio
gasto_apunta:
	ld (0e172h),a		;4fd1   ; 0xE172: vueltas hasta gastar un punto
	ld a,(0e00ch)		;4fd4   ; 0xE00C: la fase, un bit por fase
	and 054h		;4fd7   ; el espacio y el tunel
	jr nz,gasta_un_punto		;4fd9
	ld a,(0e144h)		;4fdb   ; 0xE144: el trozo de abajo
	or a			;4fde
	ret z			;4fdf   ; sobre el vacio no se gasta
gasta_un_punto:
	ld hl,0e176h		;4fe0   ; 0xE176: el combustible, de 0 a 16
	dec (hl)			;4fe3
	ld a,(hl)			;4fe4
	cp 006h		;4fe5   ; quedan menos de seis
	ret nc			;4fe7
	ld a,089h		;4fe8   ; la alarma
	ld (0e7b0h),a		;4fea   ; suena: la alarma del combustible
	ret			;4fed
deposito_vacio:		; Queda un punto: se cae, y al tocar el suelo estalla
	di			;4fee
	ld de,038a2h		;4fef   ; la primera casilla
	call 0e60eh		;4ff2   ; ahi se va a escribir
	push bc			;4ff5
	ld a,(00006h)		;4ff6   ; el puerto de datos del VDP
	ld c,a			;4ff9
	ld a,04ah		;4ffa   ; media casilla de combustible (4A)
	out (c),a		;4ffc
	pop bc			;4ffe
	ei			;4fff
	ld a,(0e035h)		;5000   ; 0xE035: la nave: cuanto ha bajado, de 0 a 30
	cp 030h		;5003   ; abajo del todo
	ret nz			;5005
	ld a,002h		;5006   ; estalla
	ld (0e03ah),a		;5008   ; 0xE03A: la nave: como estalla
	ret			;500b

; ----------------------------------------------------------------------
; ===== EL TERRENO =====
; El suelo son tiras de 41 casillas, y cada una se pinta una fila mas abajo y dos casillas mas a la izquierda que la anterior. Para correr no se desplaza nada: se vuelven a pintar las 22 tiras, empezando una mas adelante. De ahi salen los 16 puntos de lado y 8 de alto de cada paso.
; ----------------------------------------------------------------------
paso_del_terreno:
	ld a,(0e000h)		;500c   ; 0xE000: el estado: 1 ronda acabada, 2 muerta, 3 ha salido, 4 quietos, 5 se va, 6 hay partida, 7 fin
	bit 5,a		;500f   ; bit 5: la nave se va?
	ret nz			;5011   ; la nave se esta yendo
	ld a,(0e008h)		;5012   ; 0xE008: los avisos: 0 pintando, 2 titulo, 3 congelado, 5 demostracion, 7 robot
	bit 7,a		;5015   ; bit 7: el robot?
	ret nz			;5017   ; el robot manda
	call lista_de_la_fase		;5018   ; la lista de trozos de esta fase
	ld hl,0e008h		;501b   ; 0xE008: los avisos: 0 pintando, 2 titulo, 3 congelado, 5 demostracion, 7 robot
	set 0,(hl)		;501e   ; bit 0: que la interrupcion no mire una pantalla a medias
	ld ix,05145h		;5020   ; donde va cada tira
	call pinta_terreno		;5024   ; las pinta
	ld a,(0e142h)		;5027   ; 0xE142: tiras que faltan, de 22 a 1
	dec a			;502a   ; una tira menos
	ld (0e142h),a		;502b   ; 0xE142: tiras que faltan, de 22 a 1
	or a			;502e   ; se han pasado las 22
	jr z,trozo_acabado		;502f
	cp 015h		;5031   ; acaba de entrar un trozo
	ret nz			;5033
	call trozo_actual		;5034   ; la lista, otra vez
	ld a,(iy+001h)		;5037   ; su X
	cp 0ffh		;503a   ; FF: no hay mas
	call z,terreno_acabado		;503c
	ret			;503f
trozo_acabado:
	ld a,016h		;5040   ; 22 tiras otra vez
	ld (0e142h),a		;5042   ; 0xE142: tiras que faltan, de 22 a 1
	ld a,(0e143h)		;5045   ; 0xE143: puesto en la lista de trozos
	inc a			;5048   ; y el trozo siguiente
	ld (0e143h),a		;5049   ; 0xE143: puesto en la lista de trozos
	ret			;504c
pinta_terreno:
	call trozo_actual		;504d   ; IY: el trozo de abajo; detras va el de arriba
	ld a,(0e142h)		;5050   ; 0xE142: tiras que faltan, de 22 a 1
	cp 016h		;5053   ; solo se ve uno
	jr z,terreno_de_abajo		;5055
	ld b,(iy+001h)		;5057   ; el de arriba, que esta entrando
	ld a,b			;505a   ; el trozo que entra
	ld (0e144h),a		;505b   ; 0xE144: el trozo de abajo
	ld (0e145h),a		;505e   ; para saber que hay en pantalla (0x571C y 0x666D)
	call direccion_trozo		;5061   ; donde empieza en la ROM
	ld a,(0e142h)		;5064   ; 0xE142: tiras que faltan, de 22 a 1
	ld b,a			;5067
	ld de,00029h		;5068   ; 41 casillas por tira
salta_tiras:
	add hl,de			;506b
	djnz salta_tiras		;506c
	ld a,(0e142h)		;506e   ; 0xE142: tiras que faltan, de 22 a 1
	ld b,a			;5071
	ld a,016h		;5072   ; las que faltan hasta 22
	or a			;5074
	sbc a,b			;5075
	ld b,a			;5076
	call pinta_tiras		;5077   ; su parte
terreno_de_abajo:
	ld b,(iy+000h)		;507a   ; el trozo por el que se va pasando
	ld a,b			;507d   ; y se apunta el que se deja atras
	ld (0e144h),a		;507e   ; 0xE144: el trozo de abajo
	call direccion_trozo		;5081
	ld a,(0e142h)		;5084   ; 0xE142: tiras que faltan, de 22 a 1
	ld b,a			;5087
	call pinta_tiras		;5088   ; sus tiras, debajo de las otras
	call trampas_de_los_muros		;508b   ; rayos y barreras que salen con el terreno
	ld hl,0e008h		;508e   ; 0xE008: los avisos: 0 pintando, 2 titulo, 3 congelado, 5 demostracion, 7 robot
	res 0,(hl)		;5091   ; bit 0, fuera: el terreno a medio pintar
	jp crateres_corren		;5093   ; los crateres
terreno_acabado:
	ld a,(0e00ch)		;5096   ; 0xE00C: la fase, un bit por fase
	and 080h		;5099   ; la ultima fortaleza
	jr z,terreno_acabado_normal		;509b
	ld hl,0e008h		;509d   ; 0xE008: los avisos: 0 pintando, 2 titulo, 3 congelado, 5 demostracion, 7 robot
	set 7,(hl)		;50a0   ; sale el robot
	ret			;50a2
terreno_acabado_normal:
	ld hl,0e000h		;50a3   ; 0xE000: el estado: 1 ronda acabada, 2 muerta, 3 ha salido, 4 quietos, 5 se va, 6 hay partida, 7 fin
	set 5,(hl)		;50a6   ; la nave se va
	ret			;50a8

; ----------------------------------------------------------------------
; DATOS trozo_cero_sin_uso: Programa: quietos todos y al primer trozo. Nadie
;   salta aqui ni hay ninguna palabra 50A9 en la ROM
;   0x50a9..0x50bc  (19 bytes)
DATA_trozo_cero_sin_uso:
	defb 03ah,000h,0e0h,0cbh,0e7h,032h,000h,0e0h,03eh,000h,032h,043h,0e1h,03eh,016h,032h	; 50a9  :....2..>.2C.>.2
	defb 042h,0e1h,0c9h	; 50b9

; ======================================================================
; CODIGO 0x50bc..0x5145  (137 bytes)
; ======================================================================


lista_de_la_fase:
	ld a,(0e00ch)		;50bc   ; 0xE00C: la fase, un bit por fase
	bit 1,a		;50bf   ; primera fortaleza
	jr z,lista_segunda		;50c1
	ld hl,0519eh		;50c3
	ld (0e140h),hl		;50c6   ; 0xE140: la lista de trozos de la fase
	ret			;50c9
lista_segunda:
	bit 3,a		;50ca   ; bit 3: segunda fortaleza?
	jr z,lista_tercera		;50cc
	ld hl,051a6h		;50ce
	ld (0e140h),hl		;50d1   ; 0xE140: la lista de trozos de la fase
	ret			;50d4
lista_tercera:
	bit 5,a		;50d5   ; bit 5: tercera fortaleza, la de la puerta?
	jr z,lista_cuarta		;50d7
	ld hl,051aeh		;50d9
	ld (0e140h),hl		;50dc   ; 0xE140: la lista de trozos de la fase
	ret			;50df
lista_cuarta:
	bit 7,a		;50e0   ; bit 7: cuarta fortaleza, la del robot?
	ret z			;50e2
	ld hl,051b6h		;50e3
	ld (0e140h),hl		;50e6   ; 0xE140: la lista de trozos de la fase
	ret			;50e9
trozo_actual:		; IY = la lista mas el numero de trozo
	ld iy,(0e140h)		;50ea
	ld a,(0e143h)		;50ee   ; por que puesto va
	ld c,a			;50f1
	ld b,000h		;50f2
	add iy,bc		;50f4
	ret			;50f6
direccion_trozo:		; HL = las tiras del trozo B
	ld a,b			;50f7
	or a			;50f8
	jp nz,L_50FD		;50f9
	ret			;50fc   ; el cero es el vacio: da igual
L_50FD:
	cp 001h		;50fd
	jp nz,direccion_calcula		;50ff
	ld hl,08b32h		;5102   ; el primero
	ret			;5105
direccion_calcula:
	ld de,00386h		;5106   ; 902 bytes por trozo: 22 x 41
	ld hl,00000h		;5109   ; empieza en cero
	dec b			;510c   ; el trozo 1 esta al principio
direccion_suma:
	add hl,de			;510d
	djnz direccion_suma		;510e
	ex de,hl			;5110
	ld hl,08b32h		;5111
	add hl,de			;5114   ; mas el principio de los mapas
	ret			;5115
pinta_tiras:		; B tiras desde HL, en los sitios de IX
	push hl			;5116   ; la tira
	push bc			;5117
	ld e,(ix+000h)		;5118   ; la Y
	ld d,(ix+001h)		;511b   ; la X
	call 0e60eh		;511e   ; donde empieza en la pantalla
	ld b,000h		;5121
	ld c,(ix+002h)		;5123   ; casillas que quedan fuera por la izquierda
	add hl,bc			;5126
	ld b,(ix+003h)		;5127   ; y las que se ven
	ld a,(0e144h)		;512a   ; 0xE144: el trozo de abajo
	or a			;512d   ; trozo cero
	jp nz,L_5134		;512e
	ld hl,051bch		;5131   ; 28 espacios
L_5134:
	call 0e618h		;5134   ; la tira
	pop bc			;5137
	pop hl			;5138
	ld de,00004h		;5139   ; el sitio siguiente
	add ix,de		;513c
	ld de,00029h		;513e   ; y la tira siguiente
	add hl,de			;5141   ; 41 bytes mas alla
	djnz pinta_tiras		;5142   ; las que tocan
	ret			;5144

; ----------------------------------------------------------------------
; DATOS sitios: Los sitios de las 22 tiras: direccion en la VRAM, casillas que
;   se saltan y casillas que se ven
;   0x5145..0x519d  (88 bytes)
DATA_sitios:
	defw 03833h	; 5145
	defb 000h,00bh	; 5147
	defb 051h,038h	; 5149
	defb 000h,00dh	; 514b
	defb 06fh,038h	; 514d
	defb 000h,00fh	; 514f
	defb 08dh,038h	; 5151
	defb 000h,011h	; 5153
	defb 0abh,038h	; 5155
	defb 000h,013h	; 5157
	defb 0c9h,038h	; 5159
	defb 000h,015h	; 515b
	defb 0e7h,038h	; 515d
	defb 000h,017h	; 515f
	defb 005h,039h	; 5161
	defb 000h,019h	; 5163
	defb 023h,039h	; 5165
	defb 000h,01bh	; 5167
	defb 043h,039h	; 5169
	defb 002h,01bh	; 516b
	defb 063h,039h	; 516d
	defb 004h,01bh	; 516f
	defb 083h,039h	; 5171
	defb 006h,01bh	; 5173
	defb 0a3h,039h	; 5175
	defb 008h,01bh	; 5177
	defb 0c3h,039h	; 5179
	defb 00ah,01bh	; 517b
	defb 0e3h,039h	; 517d
	defb 00ch,01bh	; 517f
	defb 003h,03ah	; 5181
	defb 00eh,01bh	; 5183
	defb 023h,03ah	; 5185
	defb 010h,019h	; 5187
	defb 043h,03ah	; 5189
	defb 012h,017h	; 518b
	defb 063h,03ah	; 518d
	defb 014h,015h	; 518f
	defb 083h,03ah	; 5191
	defb 016h,013h	; 5193
	defb 0a3h,03ah	; 5195
	defb 018h,011h	; 5197
	defb 0c3h,03ah	; 5199
	defb 01ah,00fh	; 519b

; ----------------------------------------------------------------------
; DATOS sitios_fin: El cero que cierra la lista (0x5D8C)
;   0x519d..0x519e  (1 bytes)
DATA_sitios_fin:
	defb 000h	; 519d

; ----------------------------------------------------------------------
; DATOS fortaleza_1: Vacio, trozos 7, 2, 3, 4 y 8, y vacio. FF: no hay mas
;   0x519e..0x51a6  (8 bytes)
DATA_fortaleza_1:
	defb 000h,007h,002h,003h,004h,008h,000h,0ffh	; 519e  ........

; ----------------------------------------------------------------------
; DATOS fortaleza_2: Vacio, 7, 2, 5, 3 y 8, y vacio
;   0x51a6..0x51ae  (8 bytes)
DATA_fortaleza_2:
	defb 000h,007h,002h,005h,003h,008h,000h,0ffh	; 51a6  ........

; ----------------------------------------------------------------------
; DATOS fortaleza_3: Vacio, 7, 2, 4, 5, 3 y 1: acaba en el edificio rojo de la
;   puerta
;   0x51ae..0x51b6  (8 bytes)
DATA_fortaleza_3:
	defb 000h,007h,002h,004h,005h,003h,001h,0ffh	; 51ae  ........

; ----------------------------------------------------------------------
; DATOS fortaleza_4: Vacio, 7, 5, 4 y 6: acaba en el suelo de hexagonos, donde
;   espera el robot
;   0x51b6..0x51bc  (6 bytes)
DATA_fortaleza_4:
	defb 000h,007h,005h,004h,006h,0ffh	; 51b6

; ----------------------------------------------------------------------
; DATOS tira_vacia: 27 espacios: la tira mas larga que se ve
;   0x51bc..0x51d7  (27 bytes)
DATA_tira_vacia:
	defb 020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h	; 51bc                             

; ======================================================================
; CODIGO 0x51d7..0x525e  (135 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LOS CRATERES =====
; Lo destruido se tapa con cuatro casillas de crater. Como el terreno se vuelve a pintar entero desde la ROM en cada paso, hay que volver a taparlo cada vez: diez fichas de tres bytes en 0xE150.
; ----------------------------------------------------------------------
crateres_corren:
	ld iy,0e150h		;51d7   ; las diez
	ld b,00ah		;51db
L_51DD:
	ld a,(iy+000h)		;51dd   ; su Y
	or a			;51e0   ; en uso?
	push bc			;51e1
	call nz,crater_corre		;51e2   ; las que se usan
	pop bc			;51e5
	ld de,00003h		;51e6   ; tres bytes cada una
	add iy,de		;51e9
	djnz L_51DD		;51eb
	ret			;51ed
crater_corre:
	ld e,(iy+001h)		;51ee   ; la X
	ld d,(iy+002h)		;51f1   ; el dibujo
	ld hl,0001eh		;51f4   ; una fila mas abajo y dos casillas a la izquierda
	add hl,de			;51f7   ; 30 mas: una fila abajo y dos casillas atras
	ex de,hl			;51f8
	ld (iy+001h),e		;51f9   ; la X
	ld (iy+002h),d		;51fc   ; el dibujo
	ld a,d			;51ff
	cp 03ah		;5200   ; las ultimas filas de la pantalla
	jr nz,crater_entero		;5202   ; no
	ld a,e			;5204   ; la parte baja de la direccion
	cp 0c0h		;5205
	jr c,crater_entero		;5207   ; entero
	cp 0e0h		;5209
	jp nc,crater_libre		;520b   ; ya no se ve
	ld bc,00002h		;520e   ; solo le queda la fila de arriba
	ld hl,067e0h		;5211   ; las dos casillas de arriba
	call 0e600h		;5214
	ei			;5217
	jr crater_se_sale		;5218
crater_entero:
	ld hl,067e0h		;521a   ; las cuatro casillas del crater
	ld bc,00202h		;521d   ; dos por dos
L_5220:
	push bc			;5220
	ld b,c			;5221
	call 0e60eh		;5222   ; ahi se va a escribir
	nop			;5225   ; tiempo para el VDP
	nop			;5226
	call 0e618h		;5227   ; una fila
	push hl			;522a
	ld hl,00020h		;522b
	add hl,de			;522e   ; la de debajo
	ex de,hl			;522f
	pop hl			;5230
	pop bc			;5231
	djnz L_5220		;5232
crater_se_sale:
	ld e,(iy+001h)		;5234   ; la X
	ld d,(iy+002h)		;5237   ; el dibujo
	ld a,d			;523a
	cp 03ah		;523b
	ret nz			;523d   ; solo en las ocho filas de abajo
	ld a,e			;523e
	bit 4,a		;523f   ; en la mitad izquierda de la fila?
	ret nz			;5241   ; no: en la mitad derecha se deja
	and 00fh		;5242
	cp 002h		;5244
	ret nc			;5246   ; y en sus dos primeras casillas
	ld hl,0525eh		;5247   ; se borra: por ahi esta la regla de la altura
	ld bc,00202h		;524a
	call pinta_recuadro		;524d
	ei			;5250
crater_libre:
	ld (iy+000h),000h		;5251   ; la Y
	ld (iy+001h),000h		;5255   ; la X
	ld (iy+002h),000h		;5259   ; dibujo 00
	ret			;525d

; ----------------------------------------------------------------------
; DATOS ceros: Nueve ceros para tapar bordes
;   0x525e..0x5267  (9 bytes)
DATA_ceros:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h	; 525e  .........

; ======================================================================
; CODIGO 0x5267..0x561e  (951 bytes)
; ======================================================================


pinta_crater:
	ld hl,067e0h		;5267
	ld bc,00202h		;526a   ; dos por dos
	call pinta_recuadro		;526d
	ei			;5270
	ret			;5271
limpia_bordes:		; En las fortalezas, dos columnas en negro: por ellas asomarian las tiras
	ld a,(0e00ch)		;5272   ; 0xE00C: la fase, un bit por fase
	and 0aah		;5275   ; las cuatro fortalezas
	ret z			;5277   ; solo en las fortalezas
	ld hl,0525eh		;5278
	ld de,03a62h		;527b   ; abajo a la izquierda, una casilla de ancho y cinco de alto
	ld bc,00501h		;527e
	call pinta_recuadro		;5281   ; en negro
	ld hl,0525eh		;5284   ; y arriba a la derecha, nueve
	ld bc,00901h		;5287
	ld de,038beh		;528a   ; fila 5, columna 30 de la pantalla
	jp pinta_recuadro		;528d

; ----------------------------------------------------------------------
; ===== LOS CAÑONES =====
; Ningun cañon tiene ficha: el juego mira en unos sitios fijos de la pantalla si acaba de llegar alguno.
; ----------------------------------------------------------------------
canones_de_frente:		; Los que disparan hacia el jugador (caracteres AB y AD): tres zonas de 2 x 5 casillas
	ld a,058h		;5290   ; lo que se resta para saber su lado
	ld de,03990h		;5292   ; donde empieza la zona
	call canon_busca		;5295
	ld a,068h		;5298   ; la segunda
	ld de,039cch		;529a   ; fila 14, columna 12 de la pantalla
	call canon_busca		;529d
	ld a,078h		;52a0   ; y la tercera
	ld de,03a08h		;52a2   ; fila 16, columna 8 de la pantalla
canon_busca:
	ld (0e171h),a		;52a5   ; 0xE171: la referencia de la zona
	di			;52a8
	ld c,005h		;52a9   ; cinco filas
canon_fila:
	ld b,002h		;52ab   ; de dos casillas
canon_casilla:
	call lee_vram		;52ad   ; que hay
	cp 0abh		;52b0   ; la esquina de arriba del cañon
	jr z,canon_hueco		;52b2
	cp 0adh		;52b4   ; o la de abajo
	jr z,canon_por_abajo		;52b6
	inc de			;52b8   ; la casilla de al lado
	djnz canon_casilla		;52b9
	ld hl,00020h		;52bb   ; la fila siguiente
	add hl,de			;52be
	ex de,hl			;52bf
	dec c			;52c0
	jr nz,canon_fila		;52c1
	xor a			;52c3   ; no hay ninguno
	ret			;52c4
canon_por_abajo:
	ld hl,00020h		;52c5   ; la esquina de arriba esta una fila antes
	ex de,hl			;52c8
	xor a			;52c9
	sbc hl,de		;52ca
	ex de,hl			;52cc
canon_hueco:		; Una ficha libre entre las tres de las balas de frente
	ld iy,0e0d0h		;52cd   ; las tres balas de frente
	ld b,003h		;52d1
	ld c,000h		;52d3
L_52D5:
	ld a,(iy+00fh)		;52d5   ; existe?
	or a			;52d8
	jr z,canon_dispara		;52d9   ; libre
	push de			;52db
	call ficha_siguiente		;52dc
	pop de			;52df
	djnz L_52D5		;52e0
	ret			;52e2   ; las tres ocupadas
canon_dispara:
	call se_atreve		;52e3   ; segun la ronda, unas veces si y otras no
	ret c			;52e6
	ld a,08ch		;52e7   ; su ruido
	ld (0e7b0h),a		;52e9   ; suena: disparo del enemigo
	call casilla_a_puntos		;52ec   ; de casilla a puntos
	ld (iy+002h),01ch		;52ef   ; un trazo
	ld (iy+003h),00fh		;52f3   ; color 15, blanco
	ld (iy+00fh),001h		;52f7   ; ya existe
	ld (iy+005h),030h		;52fb   ; por el suelo
	jp calcula_lado		;52ff   ; y su lado
canones_de_lado:		; Los que disparan a los lados (5C y 5D, FC y FE): dos zonas de dos casillas
	call balas_con_el_terreno		;5302   ; las balas que hay, con el terreno
	ld iy,0e0a0h		;5305   ; los tres enemigos, o el robot
	ld de,03a09h		;5309   ; la zona de la izquierda
	ld c,000h		;530c   ; izquierda
	ld a,080h		;530e
	call lado_busca		;5310   ; mira
	ld de,03a27h		;5313   ; la de la derecha
	ld c,001h		;5316
	ld a,088h		;5318
lado_busca:
	ld (0e171h),a		;531a   ; 0xE171: la referencia de la zona
	ld b,002h		;531d   ; dos casillas
lado_casilla:
	call lee_vram		;531f   ; que hay
	cp 05ch		;5322   ; uno que apunta a la derecha
	jr z,lado_a_la_derecha		;5324
	cp 05dh		;5326
	jr z,lado_por_la_otra		;5328
	cp 0fch		;532a   ; uno que apunta a la izquierda
	jr z,lado_a_la_izquierda		;532c
	cp 0feh		;532e
	jr z,lado_por_la_otra_2		;5330
	ld hl,00067h		;5332   ; tres filas mas abajo y siete casillas mas alla
	add hl,de			;5335
	ex de,hl			;5336
	ld a,(0e171h)		;5337   ; 0xE171: la referencia de la zona
	sub 002h		;533a   ; y dos puntos menos de lado
	ld (0e171h),a		;533c   ; 0xE171: la referencia de la zona
	djnz lado_casilla		;533f
	ret			;5341   ; no hay ninguno
lado_por_la_otra:
	dec de			;5342   ; una casilla antes
	jr lado_a_la_derecha_mira		;5343
lado_a_la_derecha:
	ld a,(0e171h)		;5345   ; 0xE171: la referencia de la zona
	sub 002h		;5348
	ld (0e171h),a		;534a   ; 0xE171: la referencia de la zona
lado_a_la_derecha_mira:
	ld a,(0e036h)		;534d   ; donde esta la nave
	ld b,a			;5350
	ld a,c			;5351
	or a			;5352   ; en que zona se ha encontrado
	jr nz,lado_derecha_otra		;5353
	ld a,b			;5355
	cp 020h		;5356
	ret c			;5358   ; solo dispara si la nave esta hacia donde apunta
	jr lado_derecha_si		;5359
lado_derecha_otra:
	ld a,b			;535b
	cp 020h		;535c
	ret nc			;535e
lado_derecha_si:
	ld c,001h		;535f   ; 1: la bala va a la derecha
	jr lado_hueco		;5361
lado_por_la_otra_2:
	dec de			;5363
	jr lado_a_la_izquierda_mira		;5364
lado_a_la_izquierda:
	ld a,(0e171h)		;5366   ; 0xE171: la referencia de la zona
	sub 002h		;5369
	ld (0e171h),a		;536b   ; 0xE171: la referencia de la zona
lado_a_la_izquierda_mira:
	ld a,(0e036h)		;536e   ; donde esta la nave
	ld b,a			;5371
	ld a,c			;5372
	or a			;5373
	jr nz,lado_izquierda_otra		;5374
	ld a,b			;5376
	cp 020h		;5377
	ret nc			;5379
	jr lado_izquierda_si		;537a
lado_izquierda_otra:
	ld a,b			;537c
	cp 020h		;537d
	ret c			;537f
lado_izquierda_si:
	ld c,002h		;5380   ; 2: va a la izquierda
lado_hueco:		; Una ficha libre entre las tres de enemigos
	ld b,003h		;5382
L_5384:
	ld a,(iy+00fh)		;5384   ; existe?
	or a			;5387
	jr z,lado_dispara		;5388   ; libre
	push de			;538a
	call ficha_siguiente		;538b
	pop de			;538e
	djnz L_5384		;538f
	ret			;5391   ; las tres ocupadas
lado_dispara:
	call se_atreve		;5392   ; segun la ronda
	ret c			;5395
	ld (iy+007h),c		;5396   ; hacia donde va
	ld a,08ch		;5399
	ld (0e7b0h),a		;539b   ; suena: disparo del enemigo
	call casilla_a_puntos		;539e
	ld (iy+002h),06ch		;53a1   ; un trazo atravesado
	ld (iy+003h),00fh		;53a5   ; color 15, blanco
	ld (iy+00fh),001h		;53a9   ; ya existe
	ld (iy+005h),030h		;53ad   ; por el suelo
	ld (iy+00ch),000h		;53b1   ; la cuenta
	ld (iy+004h),002h		;53b5   ; estado 2: bala de lado
	jp calcula_lado		;53b9
balas_de_lado:
	ld iy,0e0a0h		;53bc   ; los tres enemigos, o el robot
	ld b,003h		;53c0
balas_de_lado_una:
	ld a,(iy+00fh)		;53c2   ; en uso?
	or a			;53c5
	call nz,bala_de_lado		;53c6
	call ficha_siguiente		;53c9
	djnz balas_de_lado_una		;53cc
	ret			;53ce
bala_de_lado:
	ld a,(iy+004h)		;53cf   ; su estado
	cp 002h		;53d2
	ret nz			;53d4   ; solo las de este tipo
	inc (iy+00ch)		;53d5   ; una vuelta mas
	ld a,(iy+00ch)		;53d8   ; la cuenta
	cp 002h		;53db   ; cada dos vueltas
	ret nz			;53dd
	ld (iy+00ch),000h		;53de   ; la cuenta
	ld a,(iy+007h)		;53e2   ; el rumbo o el ritmo
	dec a			;53e5   ; a la derecha?
	jr nz,bala_a_la_izquierda		;53e6
	call paso_derecha		;53e8   ; a la derecha
	ld a,(iy+006h)		;53eb   ; su lado
	cp 020h		;53ee   ; hasta el borde
	ret nz			;53f0
	jp borra_ficha		;53f1   ; se borra
bala_a_la_izquierda:
	call paso_izquierda		;53f4   ; a la izquierda
	ld a,(iy+006h)		;53f7   ; su lado
	or a			;53fa
	ret nz			;53fb   ; hasta el otro borde
	jp borra_ficha		;53fc
balas_con_el_terreno:		; Las balas de lado tambien se mueven con el suelo
	ld iy,0e0a0h		;53ff   ; los tres enemigos, o el robot
	ld b,003h		;5403
balas_con_el_terreno_una:
	ld a,(iy+004h)		;5405   ; su estado
	cp 002h		;5408
	jr nz,L_5413		;540a
	ld a,(iy+00fh)		;540c   ; existe?
	or a			;540f
	call nz,con_el_terreno		;5410
L_5413:
	call ficha_siguiente		;5413
	djnz balas_con_el_terreno_una		;5416
	ret			;5418

; ----------------------------------------------------------------------
; ===== LOS SILOS =====
; ----------------------------------------------------------------------
silos:		; Tres zonas de la pantalla; en cada una solo sale el cohete si la nave esta en ese tercio
	call cohetes_con_el_terreno		;5419   ; los cohetes que ya hay, con el terreno
	ld hl,0e035h		;541c   ; el lado de la nave
	ld a,070h		;541f
	ld de,039ebh		;5421   ; la zona de la izquierda
	call silo_busca		;5424   ; mira la zona
	call c,silo_izquierda		;5427   ; hay silo
	ld a,078h		;542a
	ld de,03a09h		;542c   ; la del centro
	call silo_busca		;542f
	call c,silo_centro		;5432
	ld a,080h		;5435
	ld de,03a27h		;5437   ; la de la derecha
	call silo_busca		;543a
	call c,silo_derecha		;543d
	ret			;5440
silo_busca:		; Acarreo: hay un silo (4B o 4E) en las 2 x 5 casillas desde DE
	ld (0e171h),a		;5441   ; 0xE171: la referencia de la zona
	di			;5444
	ld c,005h		;5445   ; cinco filas
silo_fila:
	ld b,002h		;5447   ; de dos casillas
silo_casilla:
	call lee_vram		;5449   ; que hay
	cp 04bh		;544c   ; su mitad izquierda
	jr z,silo_si		;544e
	cp 04eh		;5450   ; su mitad derecha
	jr z,silo_por_la_derecha		;5452
	inc de			;5454   ; la casilla de al lado
	djnz silo_casilla		;5455
	push hl			;5457
	ld hl,00020h		;5458   ; la fila siguiente
	add hl,de			;545b
	ex de,hl			;545c
	pop hl			;545d
	dec c			;545e
	ld a,c			;545f
	or a			;5460
	jr nz,silo_fila		;5461
	xor a			;5463   ; ninguno
	ei			;5464
	ret			;5465
silo_por_la_derecha:
	dec de			;5466
silo_si:
	scf			;5467
	ei			;5468   ; el silo
	ret			;5469
silo_izquierda:
	ld a,(hl)			;546a
	cp 010h		;546b
	ret nc			;546d   ; la nave no esta en este tercio
	jr silo_lanza		;546e
silo_centro:
	ld a,(hl)			;5470
	cp 010h		;5471
	ret c			;5473
	cp 020h		;5474
	ret nc			;5476
	jr silo_lanza		;5477
silo_derecha:
	ld a,(hl)			;5479
	cp 020h		;547a
	ret c			;547c
silo_lanza:
	ld iy,0e0a0h		;547d   ; los tres enemigos, o el robot
	ld b,003h		;5481
silo_hueco:
	ld a,(iy+00fh)		;5483   ; existe?
	or a			;5486
	jr z,silo_cohete		;5487   ; libre
	push de			;5489
	call ficha_siguiente		;548a
	pop de			;548d
	djnz silo_hueco		;548e
	ret			;5490
silo_cohete:
	call se_atreve		;5491   ; segun la ronda
	ret c			;5494   ; esta vez no
	call casilla_a_puntos		;5495   ; donde sale
	ld a,(iy+000h)		;5498   ; su Y
	sub 008h		;549b   ; ocho puntos mas arriba
	ld (iy+000h),a		;549d   ; la Y
	ld (iy+002h),088h		;54a0   ; primero, el polvo
	ld (iy+003h),00fh		;54a4   ; color 15, blanco
	ld (iy+005h),030h		;54a8   ; desde el suelo
	ld (iy+007h),002h		;54ac   ; un punto cada dos vueltas
	ld a,(0e134h)		;54b0   ; cuanto dura el polvo: 14 vueltas en la partida
	sub 004h		;54b3
	ld (iy+00ch),a		;54b5   ; la cuenta
	ld (iy+00dh),000h		;54b8   ; y con lo que se recarga
	ld (iy+00fh),001h		;54bc   ; ya existe
	ld (iy+004h),001h		;54c0   ; estado 1: cohete
calcula_lado:		; El lado (+6) desde la Y, la referencia de la zona y la X
	ld a,(0e171h)		;54c4   ; 0xE171: la referencia de la zona
	ld b,a			;54c7
	ld a,(iy+000h)		;54c8   ; su Y
	sub b			;54cb   ; cuanto mas abajo, mas a la derecha
	ld b,a			;54cc
	ld a,(iy+001h)		;54cd   ; el medio paso de las columnas impares
	and 008h		;54d0
	add a,b			;54d2
	cp 020h		;54d3   ; como mucho, el borde
	jr c,calcula_lado_pone		;54d5
	ld a,020h		;54d7
calcula_lado_pone:
	ld (iy+006h),a		;54d9   ; el lado
	ret			;54dc
casilla_a_puntos:		; De la direccion DE de la VRAM a la Y y la X de la ficha
	ld hl,03800h		;54dd   ; el principio de la tabla de nombres
	ex de,hl			;54e0
	xor a			;54e1   ; filas y columnas
	sbc hl,de		;54e2   ; la distancia
	ld b,l			;54e4
	xor a			;54e5
	rr h		;54e6   ; entre cuatro: ocho puntos por fila
	rr l		;54e8
	rr h		;54ea
	rr l		;54ec
	ld a,l			;54ee   ; quita los bits de la columna
	and 0f8h		;54ef
	ld (iy+000h),a		;54f1   ; la fila, por ocho
	ld a,b			;54f4
	rlca			;54f5   ; por ocho
	rlca			;54f6
	rlca			;54f7
	and 0f8h		;54f8
	ld (iy+001h),a		;54fa   ; la columna, por ocho
	ret			;54fd
cohetes:
	ld iy,0e0a0h		;54fe   ; los tres enemigos, o el robot
	ld b,003h		;5502
cohetes_uno:
	ld a,(iy+00fh)		;5504   ; existe?
	or a			;5507
	call nz,cohete		;5508
	call ficha_siguiente		;550b
	djnz cohetes_uno		;550e
	ret			;5510
cohete:
	ld a,(iy+004h)		;5511   ; su estado
	cp 001h		;5514
	ret nz			;5516   ; solo los cohetes
	ld a,(iy+00ah)		;5517   ; como estalla
	or a			;551a
	ret nz			;551b   ; ya le han dado
	ld a,(iy+00ch)		;551c   ; la cuenta
	or a			;551f   ; todavia es polvo?
	jr z,cohete_sube		;5520
	dec (iy+00ch)		;5522   ; menos polvo
	ld a,r		;5525   ; que cambia de color
	and 00fh		;5527
	ld (iy+003h),a		;5529   ; el color
	ret			;552c
cohete_sube:
	ld (iy+002h),08ch		;552d   ; el cohete
	ld a,r		;5531   ; tambien cambia de color
	and 00fh		;5533
	ld (iy+003h),a		;5535   ; el color
	inc (iy+00dh)		;5538   ; una vuelta mas
	ld a,(iy+00dh)		;553b   ; y con lo que se recarga
	cp (iy+007h)		;553e   ; el rumbo o el ritmo
	ret nz			;5541   ; cuando toca
	ld (iy+00dh),000h		;5542   ; y con lo que se recarga
	dec (iy+000h)		;5546   ; un punto hacia arriba
	dec (iy+005h)		;5549   ; uno menos: cuanto ha bajado
	ld a,(iy+005h)		;554c   ; cuanto ha bajado
	cp 0f4h		;554f   ; ha pasado por encima de todo
	ret nz			;5551
	ld (iy+00ah),01bh		;5552   ; se deshace solo
	ret			;5556
cohetes_con_el_terreno:
	ld iy,0e0a0h		;5557   ; los tres enemigos, o el robot
	ld b,003h		;555b
cohetes_con_el_terreno_uno:
	ld a,(iy+004h)		;555d   ; su estado
	cp 001h		;5560
	jr nz,L_556B		;5562
	ld a,(iy+00fh)		;5564   ; existe?
	or a			;5567
	call nz,con_el_terreno		;5568
L_556B:
	call ficha_siguiente		;556b
	djnz cohetes_con_el_terreno_uno		;556e
	ret			;5570
con_el_terreno:		; Mueve la ficha con el suelo y la borra si sale
	call ficha_corre		;5571
	ld a,(iy+000h)		;5574   ; su Y
	cp 0c0h		;5577   ; por abajo
	jp nc,borra_ficha		;5579
	ld a,(iy+001h)		;557c   ; su X
	cp 0f0h		;557f   ; por la izquierda
	jp nc,borra_ficha		;5581
	ret			;5584

; ----------------------------------------------------------------------
; ===== RAYOS Y BARRERAS DE LOS MUROS =====
; ----------------------------------------------------------------------
trampas_de_los_muros:		; Mira tres sitios de la pantalla por si acaba de entrar un muro
	ld a,(0e008h)		;5585   ; 0xE008: los avisos: 0 pintando, 2 titulo, 3 congelado, 5 demostracion, 7 robot
	bit 5,a		;5588   ; bit 5: demostracion?
	ret nz			;558a   ; en la demostracion no salen
	ld a,(0e014h)		;558b   ; 0xE014: estado de la primera ficha de trampas
	or a			;558e
	jr nz,trampas_corren		;558f   ; ya hay una
	ld de,039e9h		;5591   ; el muro partido del trozo 4 (caracter 50)
	call lee_vram		;5594   ; que hay ahi
	cp 050h		;5597
	jr z,trampa_hueco		;5599
	ld de,038f7h		;559b   ; el muro del trozo 5 (caracter E2)
	call lee_vram		;559e
	cp 0e2h		;55a1
	jr z,trampa_rayo_movil		;55a3
	ld de,03935h		;55a5   ; los muros de los trozos 7 y 8 (caracter E5): a la entrada y a la salida de la fortaleza
	call lee_vram		;55a8
	cp 0e5h		;55ab
	ret nz			;55ad
	di			;55ae
	ld a,(0e007h)		;55af   ; 0xE007: la ronda
	cp 003h		;55b2   ; en las rondas 1 y 2...
	jr c,trampa_muro_facil		;55b4
	ld de,0e010h		;55b6   ; desde la ronda 3, un rayo quieto
	ld hl,0565eh		;55b9
	ld bc,00010h		;55bc   ; 16 bytes
	ldir		;55bf   ; una sola ficha
	ret			;55c1
trampa_muro_facil:
	ld de,0e010h		;55c2   ; ...un bloque de muro
	ld hl,0561eh		;55c5
	ld bc,00020h		;55c8   ; 32 bytes
	ldir		;55cb   ; las dos fichas
	ei			;55cd
	ret			;55ce
trampa_rayo_movil:
	di			;55cf   ; los rayos que cruzan
	ld de,0e010h		;55d0   ; las dos fichas de trampas, o el satelite
	ld hl,0566eh		;55d3
	ld bc,00020h		;55d6   ; 32 bytes
	ldir		;55d9
	ei			;55db
	ld a,08dh		;55dc   ; su ruido
	ld (0e7b0h),a		;55de   ; suena: los rayos
	ret			;55e1
trampa_hueco:
	ld a,(0e035h)		;55e2   ; 0xE035: la nave: cuanto ha bajado, de 0 a 30
	cp 028h		;55e5
	ret c			;55e7   ; si no se vuela bajo, nada
	ld de,0e010h		;55e8   ; un bloque cierra el hueco
	ld hl,0563eh		;55eb
	ld bc,00020h		;55ee   ; 32 bytes
	ldir		;55f1
	ei			;55f3
	ret			;55f4
trampas_corren:
	ld iy,0e010h		;55f5   ; las dos fichas de trampas, o el satelite
	call ficha_corre		;55f9   ; la primera, con el terreno
	ld iy,0e020h		;55fc   ; la segunda ficha de trampas
	ld a,(iy+004h)		;5600   ; su estado
	or a			;5603
	ret z			;5604   ; solo tiene una ficha
ficha_corre:		; El paso del suelo: 8 puntos abajo y 16 a la izquierda
	ld a,(iy+000h)		;5605   ; su Y
	add a,008h		;5608
	ld (iy+000h),a		;560a   ; la Y
	ld a,(iy+001h)		;560d   ; su X
	sub 010h		;5610
	ld (iy+001h),a		;5612   ; la X
	ld a,(iy+001h)		;5615   ; su X
	cp 020h		;5618   ; al llegar a la regla
	jp c,borra_ficha		;561a   ; se borra
	ret			;561d

; ----------------------------------------------------------------------
; DATOS tr_muro: Dos fichas: el bloque de muro (dibujos A0 y A4), para el muro
;   0x561e..0x563e  (32 bytes)
DATA_tr_muro:
	defb 04bh,0a8h,0a0h,00bh,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h	; 561e  K...............
	defb 04fh,0a8h,0a4h,00ah,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h	; 562e  O...............

; ----------------------------------------------------------------------
; DATOS tr_hueco: El mismo bloque, en el hueco del muro partido
;   0x563e..0x565e  (32 bytes)
DATA_tr_hueco:
	defb 07bh,048h,0a0h,00bh,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h	; 563e  {H..............
	defb 07fh,048h,0a4h,00ah,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h	; 564e  .H..............

; ----------------------------------------------------------------------
; DATOS tr_rayo: Un rayo quieto (9C): +7 vale 1
;   0x565e..0x566e  (16 bytes)
DATA_tr_rayo:
	defb 048h,096h,09ch,00eh,001h,000h,015h,001h,000h,000h,000h,000h,000h,000h,000h,001h	; 565e  H...............

; ----------------------------------------------------------------------
; DATOS tr_rayo_movil: Dos rayos que cruzan (98 y 9C): +7 vale 2
;   0x566e..0x568e  (32 bytes)
DATA_tr_rayo_movil:
	defb 01ch,0ach,098h,00fh,001h,000h,008h,002h,000h,000h,000h,000h,000h,000h,000h,001h	; 566e  ................
	defb 028h,0ach,09ch,00fh,001h,005h,008h,002h,000h,000h,000h,000h,000h,000h,000h,001h	; 567e  (...............

; ======================================================================
; CODIGO 0x568e..0x5781  (243 bytes)
; ======================================================================


rayos:		; Se mueven en la interrupcion: tres pasos por cuadro
	ld a,(0e00ch)		;568e   ; 0xE00C: la fase, un bit por fase
	and 0aah		;5691   ; las cuatro fortalezas
	ret z			;5693   ; solo en las fortalezas
	ld iy,0e010h		;5694   ; las dos fichas de trampas, o el satelite
	call rayo		;5698
	ld iy,0e020h		;569b   ; la segunda ficha de trampas
rayo:
	ld a,(iy+004h)		;569f   ; su estado
	or a			;56a2
	ret z			;56a3
	ld a,(iy+007h)		;56a4   ; el rumbo o el ritmo
	or a			;56a7
	ret z			;56a8   ; un bloque de muro: quieto
	cp 001h		;56a9
	jr nz,rayo_cruza		;56ab   ; el que cruza
	ld a,r		;56ad   ; parpadea entre dos dibujos
	and 00fh		;56af   ; una de cada dos veces
	cp 008h		;56b1
	ld (iy+002h),098h		;56b3   ; dibujo 98
	ret c			;56b7
	ld (iy+002h),09ch		;56b8   ; dibujo 9C
	ret			;56bc
rayo_cruza:
	ld a,r		;56bd   ; de color al azar
	and 00fh		;56bf
	ld (iy+003h),a		;56c1   ; el color
	call paso_derecha		;56c4   ; tres pasos a la derecha
	call paso_derecha		;56c7
	call paso_derecha		;56ca
	ld a,(iy+006h)		;56cd   ; su lado
	cp 030h		;56d0   ; hasta el lado 30
	ret c			;56d2
	sub 008h		;56d3   ; y vuelve al 8
	ld b,a			;56d5
rayo_vuelve:
	call paso_izquierda		;56d6
	djnz rayo_vuelve		;56d9
	ld a,(iy+001h)		;56db   ; su X
	cp 030h		;56de   ; la nave ya lo ha pasado
	jp c,borra_ficha		;56e0
	ld a,(iy+001h)		;56e3   ; su X
	cp 0d0h		;56e6   ; fuera por la derecha
	ret c			;56e8
	jp borra_ficha		;56e9

; ----------------------------------------------------------------------
; ===== EL MISIL QUE PERSIGUE =====
; ----------------------------------------------------------------------
misil:
	ld iy,0e030h		;56ec   ; la nave
	ld ix,0e100h		;56f0   ; la ficha del misil
	ld a,(ix+00ah)		;56f4   ; como estalla
	and a			;56f7
	ret nz			;56f8   ; derribado
	ld a,(0e008h)		;56f9   ; 0xE008: los avisos: 0 pintando, 2 titulo, 3 congelado, 5 demostracion, 7 robot
	bit 7,a		;56fc   ; con el robot, sin contar: lo lanza el
	jr nz,misil_en_vuelo		;56fe
	call misil_cuenta		;5700   ; toca lanzarlo?
	bit 0,(ix+004h)		;5703   ; bit 0: sale
	call nz,misil_sale		;5707
misil_en_vuelo:
	bit 1,(ix+004h)		;570a   ; bit 1: persigue
	call nz,misil_persigue		;570e
	bit 2,(ix+004h)		;5711   ; bit 2: se va de largo
	call nz,misil_de_largo		;5715
	call misil_segunda_mitad		;5718   ; su segunda mitad
	ret			;571b
misil_cuenta:		; El castigo por volar alto: 111 vueltas seguidas arriba (unos cuatro segundos) y sale
	ld hl,0e148h		;571c   ; 0xE148: vueltas volando alto
	bit 1,(ix+004h)		;571f
	jr nz,misil_cuenta_cero		;5723   ; ya hay uno
	bit 2,(ix+004h)		;5725
	jr nz,misil_cuenta_cero		;5729
	ld a,(0e144h)		;572b   ; solo si los dos trozos en pantalla son 2, 3 o 4
	call misil_trozo		;572e
	jr z,misil_cuenta_cero		;5731
	ld a,(0e145h)		;5733   ; 0xE145: el trozo de arriba
	call misil_trozo		;5736
	jr z,misil_cuenta_cero		;5739
	ld a,(iy+005h)		;573b   ; cuanto ha bajado
	cp 01eh		;573e   ; ha bajado 30 puntos o mas, de 48: a salvo
	jr c,misil_cuenta_uno		;5740
misil_cuenta_cero:
	ld (hl),000h		;5742
	ret			;5744
misil_cuenta_uno:
	inc (hl)			;5745
	ld a,(hl)			;5746
	cp 06fh		;5747   ; 111
	ret c			;5749
	ld (hl),000h		;574a
	set 0,(ix+004h)		;574c   ; que salga
	ret			;5750
misil_trozo:		; Z: en este trozo no
	cp 000h		;5751
	ret z			;5753
	cp 001h		;5754
	ret z			;5756
	cp 005h		;5757
	ret z			;5759
	cp 006h		;575a
	ret z			;575c
	cp 008h		;575d
	ret z			;575f
	cp 007h		;5760
	ret			;5762
misil_sale:
	push ix		;5763
	pop de			;5765
	ld hl,05781h		;5766   ; sus dos fichas
	ld c,020h		;5769
	ld b,000h		;576b
	ldir		;576d
	xor a			;576f
	ld (0e178h),a		;5770   ; sin impactos
	res 0,(ix+004h)		;5773
	set 1,(ix+004h)		;5777
	ld a,08eh		;577b   ; su ruido
	ld (0e7b0h),a		;577d   ; suena: el misil
	ret			;5780

; ----------------------------------------------------------------------
; DATOS misil_nuevo: El misil (90) y su segunda mitad (94). Sale del suelo, al
;   fondo
;   0x5781..0x57a1  (32 bytes)
DATA_misil_nuevo:
	defb 0f0h,0e0h,090h,00eh,000h,000h,024h,040h,001h,001h,000h,000h,000h,000h,000h,001h	; 5781  ......$@........
	defb 0f0h,0e0h,094h,00fh,000h,000h,000h,000h,001h,002h,000h,000h,000h,000h,000h,001h	; 5791  ................

; ======================================================================
; CODIGO 0x57a1..0x588c  (235 bytes)
; ======================================================================


misil_persigue:
	set 1,(ix+004h)		;57a1
	ld a,(iy+005h)		;57a5   ; su blanco: la altura de la nave
	ld (ix+00ch),a		;57a8   ; 0xE10C
	ld a,(iy+006h)		;57ab   ; el lado de la nave
	ld (ix+00dh),a		;57ae   ; y con lo que se recarga
	ld (ix+00eh),000h		;57b1   ; y la distancia cero
	call un_paso_al_punto		;57b5   ; un paso hacia alli
	call misil_cerca		;57b8
	call proyecta		;57bb
	ret			;57be
misil_cerca:
	ld a,(ix+007h)		;57bf   ; el rumbo o el ritmo
	and a			;57c2   ; ha llegado a distancia cero?
	jr nz,misil_techo		;57c3   ; aun esta lejos
	res 1,(ix+004h)		;57c5   ; ya no gira: sigue recto
	set 2,(ix+004h)		;57c9
misil_techo:
	ld a,(0e008h)		;57cd   ; 0xE008: los avisos: 0 pintando, 2 titulo, 3 congelado, 5 demostracion, 7 robot
	bit 7,a		;57d0   ; bit 7: el robot?
	ret nz			;57d2   ; el del robot no
	ld a,(ix+005h)		;57d3   ; cuanto ha bajado
	cp 028h		;57d6   ; el otro no baja de 28
	ret c			;57d8
	ld (ix+005h),028h		;57d9   ; cuanto ha bajado
	ret			;57dd
misil_de_largo:
	inc (ix+000h)		;57de   ; hacia el jugador, sin girar
	dec (ix+001h)		;57e1   ; dos a la izquierda
	dec (ix+001h)		;57e4   ; y dos a la izquierda
	ret nz			;57e7   ; hasta llegar a la columna cero
	push ix		;57e8
	pop iy		;57ea
	call borra_ficha		;57ec   ; la primera ficha
	ld de,00010h		;57ef   ; y su segunda mitad
	add iy,de		;57f2
	jp borra_ficha		;57f4
misil_segunda_mitad:
	ld a,(ix+00fh)		;57f7   ; existe?
	or a			;57fa
	ret z			;57fb
	bit 3,(ix+004h)		;57fc   ; alterna dos colores
	jr nz,misil_color		;5800
	ld a,00fh		;5802   ; blanco
	set 3,(ix+004h)		;5804
	jr misil_color_pone		;5808
misil_color:
	ld a,006h		;580a   ; rojo
	res 3,(ix+004h)		;580c
misil_color_pone:
	ld (ix+013h),a		;5810   ; el color de su segunda ficha
	ld a,(ix+000h)		;5813   ; a la misma altura
	ld (ix+010h),a		;5816   ; la Y de la segunda ficha
	ld a,(ix+001h)		;5819   ; su X
	add a,010h		;581c   ; y 16 puntos a la derecha
	ld (ix+011h),a		;581e   ; la X de la segunda ficha
	ret			;5821

; ----------------------------------------------------------------------
; ===== LOS CAZAS DEL ESPACIO =====
; ----------------------------------------------------------------------
cazas:		; Primera fase del espacio y tunel: tres a la vez, dieciseis en total
	call caza_nuevo		;5822   ; si hay sitio y toca, uno nuevo
	jp cazas_mueven		;5825   ; y mueve los que hay
caza_nuevo:
	ld iy,0e0a0h		;5828   ; los tres enemigos, o el robot
	ld b,003h		;582c   ; tres fichas
L_582E:
	ld a,(iy+00fh)		;582e   ; existe?
	or a			;5831
	jr z,caza_sale		;5832   ; una libre
	call ficha_siguiente		;5834
	djnz L_582E		;5837
	ret			;5839   ; las tres ocupadas
caza_sale:
	ld hl,0e13ah		;583a   ; 0xE13A: enemigos que han salido en la fase
	ld a,(hl)			;583d
	cp 010h		;583e   ; ya han salido los dieciseis
	jp z,se_acabaron		;5840
	ld a,r		;5843   ; una de cada dieciseis veces, no sale
	and 00fh		;5845
	cp 00fh		;5847
	ret z			;5849
	inc (hl)			;584a   ; uno mas
	add a,a			;584b   ; por diez: los bytes de cada salida
	ld b,a			;584c
	add a,a			;584d   ; por diez: x 2, x 4, mas x 2
	add a,a			;584e
	add a,b			;584f
	ld e,a			;5850
	ld d,000h		;5851
	ld hl,0588ch		;5853   ; una de quince al azar
	add hl,de			;5856
	push iy		;5857
	pop de			;5859
	ld bc,0000ah		;585a   ; los diez bytes
	ldir		;585d
	ld (iy+00fh),001h		;585f   ; existe
	call dibujo_del_caza		;5863   ; su dibujo
	ld a,(0e00ch)		;5866   ; 0xE00C: la fase, un bit por fase
	bit 6,a		;5869   ; en el tunel el color va con la altura
	jr nz,caza_espera		;586b
	ld a,r		;586d   ; color al azar...
	and 00fh		;586f
	cp 002h		;5871   ; ...pero no transparente ni negro
	jr nc,caza_color		;5873
	ld a,00fh		;5875
caza_color:
	ld (iy+003h),a		;5877   ; el color
caza_espera:
	ld a,(iy+004h)		;587a   ; lo que tarda en girar
	or a			;587d
	ret nz			;587e   ; la salida ya lo trae
	ld a,r		;587f
	and 038h		;5881   ; 8, 16, 24... hasta 56
	or a			;5883
	jr nz,caza_espera_pone		;5884
	ld a,020h		;5886   ; y nunca cero
caza_espera_pone:
	ld (iy+004h),a		;5888   ; el estado
	ret			;588b

; ----------------------------------------------------------------------
; DATOS salidas: Quince salidas de diez bytes: Y, X, dibujo, color, espera,
;   descenso, lado, rumbos que quedan, descenso y lado de destino
;   0x588c..0x5922  (150 bytes)
DATA_salidas:
	defb 058h,0f0h,050h,00fh,000h,030h,020h,005h,00ch,004h	; 588c  X.P..0 ...
	defb 048h,0f0h,050h,00fh,000h,030h,018h,005h,014h,00ch	; 5896  H.P..0....
	defb 038h,0f0h,050h,00fh,000h,030h,010h,005h,000h,000h	; 58a0  8.P..0....
	defb 028h,0f0h,050h,00fh,000h,030h,008h,009h,014h,014h	; 58aa  (.P..0....
	defb 018h,0f0h,050h,00fh,028h,030h,000h,009h,00ch,01ch	; 58b4  ..P.(0....
	defb 010h,0f0h,050h,00fh,028h,018h,008h,00ah,020h,020h	; 58be  ..P.(...  
	defb 000h,0e0h,050h,00fh,000h,000h,008h,00ah,030h,010h	; 58c8  ..P.....0.
	defb 008h,0f0h,050h,00fh,028h,000h,010h,00ah,030h,020h	; 58d2  ..P.(...0 
	defb 018h,0f0h,050h,00fh,000h,000h,018h,006h,030h,000h	; 58dc  ..P.....0.
	defb 028h,0f0h,050h,00fh,000h,000h,020h,006h,028h,008h	; 58e6  (.P... .(.
	defb 000h,0f0h,050h,00fh,028h,018h,000h,009h,000h,018h	; 58f0  ..P.(.....
	defb 010h,0f0h,050h,00fh,028h,018h,008h,00ah,020h,020h	; 58fa  ..P.(...  
	defb 020h,0f0h,050h,00fh,000h,018h,010h,006h,030h,008h	; 5904   .P.....0.
	defb 030h,0f0h,050h,00fh,000h,018h,018h,006h,020h,000h	; 590e  0.P..... .
	defb 040h,0f0h,050h,00fh,000h,018h,020h,005h,000h,010h	; 5918  @.P... ...

; ======================================================================
; CODIGO 0x5922..0x5b71  (591 bytes)
; ======================================================================


se_acabaron:		; Han salido todos; si ya no queda ninguno, la nave se va
	ld iy,0e0a0h		;5922   ; los tres enemigos, o el robot
	ld b,003h		;5926
se_acabaron_mira:
	ld a,(iy+00fh)		;5928   ; existe?
	or a			;592b
	ret nz			;592c   ; aun queda alguno
	call ficha_siguiente		;592d
	djnz se_acabaron_mira		;5930
	ld hl,0e000h		;5932   ; 0xE000: el estado: 1 ronda acabada, 2 muerta, 3 ha salido, 4 quietos, 5 se va, 6 hay partida, 7 fin
	set 5,(hl)		;5935   ; bit 5: fin de la fase
	ret			;5937
cazas_mueven:
	call balas_de_frente		;5938   ; sus balas
	ld iy,0e0a0h		;593b   ; los tres enemigos, o el robot
	ld hl,0e137h		;593f   ; 0xE137: ritmo de los cazas
	inc (hl)			;5942   ; un cuadro mas
	ld a,(hl)			;5943
	cp 002h		;5944   ; cada dos vueltas
	ret nz			;5946
	ld (hl),000h		;5947
	ld b,003h		;5949
cazas_mueven_uno:
	push bc			;594b
	ld a,(iy+00fh)		;594c   ; existe?
	or a			;594f
	call nz,caza		;5950
	call ficha_siguiente		;5953
	pop bc			;5956
	djnz cazas_mueven_uno		;5957
	ret			;5959
caza:
	call tamano		;595a   ; su tamaño, segun la altura
	call color_del_caza		;595d   ; su color
	ld a,(iy+004h)		;5960   ; su estado
	or a			;5963
	jr z,caza_maniobra		;5964   ; ya ha esperado
	call viene_de_frente		;5966   ; mientras, viene de frente: dos pasos
	jp viene_de_frente		;5969   ; otro paso
caza_maniobra:		; Cumple sus rumbos de uno en uno
	bit 0,(iy+007h)		;596c   ; bit 0: subir
	jr nz,caza_sube		;5970
	bit 1,(iy+007h)		;5972   ; bit 1: bajar
	jr nz,caza_baja		;5976
	bit 2,(iy+007h)		;5978   ; bit 2: izquierda
	jr nz,caza_izquierda		;597c
	bit 3,(iy+007h)		;597e   ; bit 3: derecha
	jr nz,caza_derecha		;5982
viene_de_frente:
	dec (iy+004h)		;5984   ; uno menos: el estado
paso_al_frente:		; X - 2, Y + 1: hacia el jugador
	inc (iy+000h)		;5987   ; uno mas: la Y
	dec (iy+001h)		;598a   ; uno menos: la X
	dec (iy+001h)		;598d   ; uno menos: la X
	jp dentro_o_fuera		;5990   ; y si sale, se borra
caza_sube:
	ld a,(iy+005h)		;5993   ; cuanto ha bajado
	cp (iy+008h)		;5996   ; lo que falta
	jr z,caza_sube_fin		;5999   ; ha llegado
	dec (iy+005h)		;599b   ; uno menos: cuanto ha bajado
	dec (iy+000h)		;599e   ; uno menos: la Y
	ret			;59a1
caza_sube_fin:
	res 0,(iy+007h)		;59a2
	jr enemigo_dispara		;59a6   ; al cambiar de rumbo, dispara
caza_baja:
	ld a,(iy+005h)		;59a8   ; cuanto ha bajado
	cp (iy+008h)		;59ab   ; lo que falta
	jr z,caza_baja_fin		;59ae
	inc (iy+005h)		;59b0   ; uno mas: cuanto ha bajado
	inc (iy+000h)		;59b3   ; uno mas: la Y
	ret			;59b6
caza_baja_fin:
	res 1,(iy+007h)		;59b7
	jr enemigo_dispara		;59bb
caza_izquierda:
	ld a,(iy+006h)		;59bd   ; su lado
	cp (iy+009h)		;59c0   ; su recorrido
	jr z,caza_izquierda_fin		;59c3
	jp paso_izquierda		;59c5
caza_izquierda_fin:
	res 2,(iy+007h)		;59c8
	jr enemigo_dispara		;59cc
caza_derecha:
	ld a,(iy+006h)		;59ce   ; su lado
	cp (iy+009h)		;59d1   ; su recorrido
	jr z,caza_derecha_fin		;59d4
	jp paso_derecha		;59d6
caza_derecha_fin:
	res 3,(iy+007h)		;59d9
enemigo_dispara:		; IY, quien dispara
	ld b,003h		;59dd
	ld ix,0e0d0h		;59df   ; las tres balas de frente
	ld de,00010h		;59e3
enemigo_dispara_hueco:
	ld a,(ix+00fh)		;59e6   ; existe?
	or a			;59e9
	jr z,enemigo_dispara_si		;59ea
	add ix,de		;59ec   ; el hueco siguiente
	djnz enemigo_dispara_hueco		;59ee
	ret			;59f0   ; no quedan
enemigo_dispara_si:
	call se_atreve		;59f1   ; segun la ronda
	ret c			;59f4   ; esta vez no
	ld a,(iy+00ah)		;59f5   ; como estalla
	or a			;59f8
	ret nz			;59f9   ; esta estallando
	push iy		;59fa
	pop hl			;59fc
	push ix		;59fd
	pop de			;59ff
	ld bc,00007h		;5a00   ; sale de su sitio, a su altura y su lado
	ldir		;5a03   ; Y, X, dibujo, color, estado, altura y lado
	ld (ix+002h),01ch		;5a05   ; un trazo
	ld (ix+00fh),001h		;5a09   ; ya existe
	ld (ix+003h),00eh		;5a0d   ; gris
	ret			;5a11

; ----------------------------------------------------------------------
; ===== LAS BALAS DE FRENTE =====
; ----------------------------------------------------------------------
balas_de_frente:
	ld iy,0e0d0h		;5a12   ; las tres balas de frente
	ld b,003h		;5a16
balas_de_frente_una:
	ld a,(iy+00fh)		;5a18   ; existe?
	or a			;5a1b
	call nz,bala_de_frente		;5a1c
	call ficha_siguiente		;5a1f
	djnz balas_de_frente_una		;5a22
	ret			;5a24
bala_de_frente:
	call viene_de_frente		;5a25   ; dos pasos por vuelta
	jp viene_de_frente		;5a28   ; el segundo paso
dentro_o_fuera:
	ld a,(iy+000h)		;5a2b   ; su Y
	cp 0c0h		;5a2e   ; por abajo
	jr nc,fuera		;5a30
	ld a,(iy+001h)		;5a32   ; su X
	cp 001h		;5a35   ; por la izquierda
	ret nc			;5a37   ; dentro
fuera:
	jp borra_ficha		;5a38

; ----------------------------------------------------------------------
; ===== TAMAÑO Y COLOR SEGUN LA ALTURA =====
; ----------------------------------------------------------------------
tamano:		; Cuanto mas bajo vuela, mas pequeño: es lo que da la profundidad en el espacio
	ld a,(iy+00ah)		;5a3b   ; como estalla
	or a			;5a3e
	ret nz			;5a3f   ; esta estallando
	ld a,(0e00ch)		;5a40   ; 0xE00C: la fase, un bit por fase
	ld d,a			;5a43
	and 040h		;5a44
	ret nz			;5a46   ; en el tunel no cambia
	ld a,(iy+005h)		;5a47   ; su altura
	cp 010h		;5a4a   ; alto
	jr c,tamano_alto		;5a4c
	cp 020h		;5a4e   ; a medias
	jr c,tamano_medio		;5a50
	ld e,058h		;5a52   ; bajo: caza 58
	ld a,d			;5a54
	and 004h		;5a55
	jr nz,tamano_pone		;5a57
	ld e,064h		;5a59   ; o platillo 64
	jr tamano_pone		;5a5b
tamano_alto:
	ld e,050h		;5a5d   ; caza 50
	ld a,d			;5a5f
	and 004h		;5a60
	jr nz,tamano_pone		;5a62
	ld e,05ch		;5a64   ; platillo 5C
	jr tamano_pone		;5a66
tamano_medio:
	ld e,054h		;5a68   ; caza 54
	ld a,d			;5a6a
	and 004h		;5a6b
	jr nz,tamano_pone		;5a6d
	ld e,060h		;5a6f   ; platillo 60
tamano_pone:
	ld (iy+002h),e		;5a71   ; el dibujo
	ret			;5a74
dibujo_del_caza:
	ld a,(0e00ch)		;5a75   ; 0xE00C: la fase, un bit por fase
	ld c,a			;5a78
	and 004h		;5a79
	ret nz			;5a7b   ; en la primera fase vale el de la tabla
	ld a,c			;5a7c
	and 010h		;5a7d
	jr nz,dibujo_platillo		;5a7f
	ld (iy+002h),068h		;5a81   ; en el tunel, su contorno
	ret			;5a85
dibujo_platillo:
	ld (iy+002h),05ch		;5a86   ; dibujo 5C
	ret			;5a8a
color_del_caza:
	ld a,(0e00ch)		;5a8b   ; 0xE00C: la fase, un bit por fase
	bit 6,a		;5a8e   ; bit 6: el tunel?
	jr nz,color_por_altura		;5a90
	ld a,r		;5a92   ; en el espacio, uno nuevo cada vez: por eso centellean
	and 00fh		;5a94
	ld (iy+003h),a		;5a96   ; el color
	ret			;5a99
color_por_altura:		; En el tunel no hay sombra ni tamaños: el color dice la altura, la de la nave y la de los cazas
	ld a,(iy+005h)		;5a9a   ; cuanto ha bajado
	cp 010h		;5a9d   ; alto
	jr c,color_alto		;5a9f
	cp 020h		;5aa1   ; a medias
	jr c,color_medio		;5aa3
	ld a,008h		;5aa5   ; bajo: rojo
	jr color_pone		;5aa7
color_alto:
	ld a,00fh		;5aa9   ; blanco
	jr color_pone		;5aab
color_medio:
	ld a,00bh		;5aad   ; amarillo
color_pone:
	ld (iy+003h),a		;5aaf   ; el color
	ret			;5ab2

; ----------------------------------------------------------------------
; ===== LOS PLATILLOS =====
; ----------------------------------------------------------------------
platillos:		; Segunda fase del espacio. Cada uno tiene descenso (+5), lado (+6) y DISTANCIA (+7), y va hacia un punto (+C, +D, +E)
	ld ix,0e0a0h		;5ab3   ; los tres enemigos, o el robot
	call platillo		;5ab7   ; el primero
	ld ix,0e0b0h		;5aba   ; el segundo enemigo
	call platillo		;5abe   ; el segundo
	ld ix,0e0c0h		;5ac1   ; el tercero
	call platillo		;5ac5   ; el tercero
	ret			;5ac8
platillo:
	bit 0,(ix+004h)		;5ac9   ; bit 0: ha salido
	call z,platillo_nuevo		;5acd
	bit 1,(ix+004h)		;5ad0   ; bit 1: aparece parpadeando
	call nz,platillo_aparece		;5ad4
	bit 2,(ix+004h)		;5ad7   ; bit 2: vuela
	call nz,platillo_vuela		;5adb
	call platillo_dispara		;5ade   ; y dispara
	ret			;5ae1
platillo_dispara:
	ld a,(ix+004h)		;5ae2   ; su estado
	xor 040h		;5ae5   ; una vuelta si y otra no
	ld (ix+004h),a		;5ae7   ; el estado
	bit 6,a		;5aea
	ret z			;5aec
	ld iy,0e030h		;5aed   ; la ficha de la nave
	ld a,(iy+005h)		;5af1   ; cuanto ha bajado
	cp (ix+005h)		;5af4   ; a la misma altura que la nave
	push ix		;5af7
	push ix		;5af9
	pop iy		;5afb
	jr nz,platillo_no_dispara		;5afd
	call se_atreve		;5aff   ; segun la ronda
	jr c,platillo_no_dispara		;5b02
	ld a,(ix+00fh)		;5b04   ; existe?
	or a			;5b07
	jr z,platillo_no_dispara		;5b08
	bit 1,(ix+004h)		;5b0a   ; aun esta apareciendo
	jr nz,platillo_no_dispara		;5b0e
	call enemigo_dispara		;5b10   ; al hueco que haya
platillo_no_dispara:
	call balas_de_frente		;5b13   ; tres platillos, tres veces por vuelta: sus balas van al triple
	pop ix		;5b16
	ret			;5b18
platillo_nuevo:
	call azar		;5b19
	and 00fh		;5b1c
	or a			;5b1e
	ret nz			;5b1f   ; una vez de cada dieciseis
	ld hl,0e13ah		;5b20   ; 0xE13A: enemigos que han salido en la fase
	ld a,(hl)			;5b23
	cp 010h		;5b24   ; ya han salido los dieciseis
	jp z,se_acabaron		;5b26
	inc (hl)			;5b29   ; uno mas
	push ix		;5b2a
	pop de			;5b2c
	ld hl,05b71h		;5b2d   ; su ficha
	ld c,010h		;5b30   ; dieciseis bytes
	ld b,000h		;5b32
	ldir		;5b34
	call azar		;5b36   ; tres monedas al aire
	ld b,a			;5b39   ; un bit para cada medida
	srl b		;5b3a
	jr nc,platillo_lado		;5b3c
	ld a,012h		;5b3e   ; mas bajo
	add a,(ix+005h)		;5b40   ; 18 mas abajo
	ld (ix+005h),a		;5b43   ; cuanto ha bajado
platillo_lado:
	srl b		;5b46
	jr nc,platillo_distancia		;5b48
	ld a,014h		;5b4a   ; mas a la derecha
	add a,(ix+006h)		;5b4c   ; 20 a la derecha
	ld (ix+006h),a		;5b4f   ; el lado
platillo_distancia:
	srl b		;5b52
	jr nc,platillo_situa		;5b54
	ld a,014h		;5b56   ; mas lejos
	add a,(ix+007h)		;5b58   ; 20 mas lejos
	ld (ix+007h),a		;5b5b   ; el rumbo o el ritmo
platillo_situa:
	call proyecta		;5b5e
	set 0,(ix+004h)		;5b61
	set 1,(ix+004h)		;5b65   ; empieza a aparecer
	push ix		;5b69
	pop iy		;5b6b
	call tamano		;5b6d   ; su tamaño
	ret			;5b70

; ----------------------------------------------------------------------
; DATOS platillo_ficha: El platillo recien salido
;   0x5b71..0x5b81  (16 bytes)
DATA_platillo_ficha:
	defb 038h,0aah,05ch,000h,000h,00ah,00ah,035h,00ah,00ah,000h,000h,000h,000h,000h,001h	; 5b71  8.\....5........

; ======================================================================
; CODIGO 0x5b81..0x5dff  (638 bytes)
; ======================================================================


platillo_aparece:		; Cada vez parpadea mas deprisa
	dec (ix+008h)		;5b81   ; uno menos: lo que falta
	jr nz,platillo_no_se_ve		;5b84
	ld (ix+003h),00ah		;5b86   ; se ve
	dec (ix+009h)		;5b8a   ; uno menos: lo que durara
	jr nz,platillo_aparece_sigue		;5b8d   ; aun parpadea
	res 1,(ix+004h)		;5b8f   ; ya esta
	set 2,(ix+004h)		;5b93
platillo_aparece_sigue:
	ld a,(ix+009h)		;5b97   ; su recorrido
	ld (ix+008h),a		;5b9a   ; lo que falta
	ret			;5b9d
platillo_no_se_ve:
	ld (ix+003h),000h		;5b9e   ; color 0, transparente: no se ve
	ret			;5ba2
platillo_vuela:
	ld a,(ix+00ah)		;5ba3   ; como estalla
	and a			;5ba6
	ret nz			;5ba7   ; esta estallando
	bit 3,(ix+004h)		;5ba8
	jr nz,platillo_otro_color		;5bac
	ld (ix+003h),00ah		;5bae   ; dos colores que se alternan
	set 3,(ix+004h)		;5bb2
	jr platillo_rumbo		;5bb6
platillo_otro_color:
	ld (ix+003h),00fh		;5bb8   ; color 15, blanco
	res 3,(ix+004h)		;5bbc
platillo_rumbo:
	bit 5,(ix+004h)		;5bc0   ; bit 5: ha llegado a distancia cero
	jr z,platillo_decide		;5bc4
	inc (ix+000h)		;5bc6   ; sigue recto y se va
	dec (ix+001h)		;5bc9   ; a la izquierda
	dec (ix+001h)		;5bcc   ; uno menos: la X
	jr nz,platillo_sigue_recto		;5bcf
	push ix		;5bd1
	pop iy		;5bd3
	jp borra_ficha		;5bd5   ; llego al borde
platillo_sigue_recto:
	ret			;5bd8
platillo_decide:
	bit 4,(ix+004h)		;5bd9   ; aun no ha llegado a su punto
	jr nz,platillo_paso		;5bdd
	call azar		;5bdf
	srl a		;5be2   ; una de cada dos veces...
	jr c,platillo_a_por_la_nave		;5be4
	call punto_al_azar		;5be6   ; ...a un sitio al azar
	jr platillo_punto		;5be9
platillo_a_por_la_nave:
	call apunta_a_la_nave		;5beb   ; ...o hacia la nave
platillo_punto:
	call limites		;5bee   ; dentro de los limites
	call azar		;5bf1
	and 006h		;5bf4   ; a una velocidad sorteada: 1, 3, 5 o 7 vueltas por paso
	inc a			;5bf6   ; siempre impar
	ld (ix+008h),a		;5bf7   ; lo que falta
	ld (ix+009h),a		;5bfa   ; lo que durara
	set 4,(ix+004h)		;5bfd   ; ya tiene donde ir
platillo_paso:
	call un_paso_al_punto		;5c01   ; un paso
	call proyecta		;5c04   ; y su sitio en la pantalla
	push ix		;5c07
	pop iy		;5c09
	call tamano		;5c0b   ; su tamaño
	ret			;5c0e
apunta_a_la_nave:		; Diez pasos hacia la nave en altura y lado, y diez mas cerca
	ld iy,0e030h		;5c0f   ; la ficha de la nave
	ld a,(iy+005h)		;5c13   ; cuanto ha bajado
	cp (ix+005h)		;5c16   ; mas alta o mas baja?
	ld a,(ix+005h)		;5c19   ; cuanto ha bajado
	call diez_mas_o_menos		;5c1c
	ld (ix+00ch),a		;5c1f   ; la cuenta
	ld a,(iy+006h)		;5c22   ; su lado
	cp (ix+006h)		;5c25   ; su lado
	ld a,(ix+006h)		;5c28   ; su lado
	call diez_mas_o_menos		;5c2b
	ld (ix+00dh),a		;5c2e   ; y con lo que se recarga
	ld a,(ix+007h)		;5c31   ; el rumbo o el ritmo
	call diez_menos		;5c34   ; siempre se acerca
	ld (ix+00eh),a		;5c37   ; los pasos que quedan
	ret			;5c3a
diez_mas_o_menos:
	jr c,diez_menos		;5c3b
	add a,00ah		;5c3d   ; mas
	ret			;5c3f
diez_menos:
	sub 00ah		;5c40   ; menos
	ret nc			;5c42
	xor a			;5c43
	ret			;5c44
punto_al_azar:		; Hasta quince pasos en cada una de las tres medidas
	call azar		;5c45
	ld b,a			;5c48
	and 00fh		;5c49
	srl b		;5c4b   ; el bit bajo dice hacia donde
	jr c,azar_arriba		;5c4d
	add a,(ix+005h)		;5c4f   ; hacia abajo
	ld (ix+00ch),a		;5c52   ; la cuenta
	jr azar_lado		;5c55
azar_arriba:
	ld c,a			;5c57
	ld a,(ix+005h)		;5c58   ; cuanto ha bajado
	sub c			;5c5b
	jr nc,azar_arriba_pone		;5c5c
	ld (ix+00ch),000h		;5c5e   ; no menos de cero
	jr azar_lado		;5c62
azar_arriba_pone:
	ld (ix+00ch),a		;5c64   ; la cuenta
azar_lado:
	call azar		;5c67
	and 00fh		;5c6a   ; de 0 a 15
	srl b		;5c6c
	jr c,azar_izquierda		;5c6e
	add a,(ix+006h)		;5c70   ; a la derecha
	ld (ix+00dh),a		;5c73   ; y con lo que se recarga
	jr azar_distancia		;5c76
azar_izquierda:
	ld c,a			;5c78
	ld a,(ix+005h)		;5c79   ; el DESCENSO, no el lado: parece un error, porque la cuenta de la derecha usa +6. El platillo salta de lado segun lo alto que este
	sub c			;5c7c
	jr nc,azar_izquierda_pone		;5c7d
	ld (ix+00dh),000h		;5c7f   ; no menos de cero
	jr azar_distancia		;5c83
azar_izquierda_pone:
	ld (ix+00dh),a		;5c85   ; y con lo que se recarga
azar_distancia:
	call azar		;5c88
	and 00fh		;5c8b   ; de 0 a 15
	srl b		;5c8d
	jr c,azar_cerca		;5c8f
	add a,(ix+007h)		;5c91   ; mas lejos
	ld (ix+00eh),a		;5c94   ; los pasos que quedan
	jr azar_fin		;5c97
azar_cerca:
	ld c,a			;5c99
	ld a,(ix+007h)		;5c9a   ; el rumbo o el ritmo
	sub c			;5c9d
	jr nc,azar_cerca_pone		;5c9e
	ld (ix+00eh),000h		;5ca0   ; no menos de cero
	jr azar_fin		;5ca4
azar_cerca_pone:
	ld (ix+00eh),a		;5ca6   ; los pasos que quedan
azar_fin:
	ret			;5ca9
un_paso_al_punto:		; Un punto en cada medida, cada +9 vueltas. Tambien lo usa el misil
	dec (ix+008h)		;5caa   ; uno menos: lo que falta
	ret nz			;5cad   ; aun no toca
	ld a,(ix+009h)		;5cae   ; su recorrido
	ld (ix+008h),a		;5cb1   ; lo que falta
	ld a,(ix+00ch)		;5cb4   ; la altura
	cp (ix+005h)		;5cb7   ; cuanto ha bajado
	jr z,punto_lado		;5cba
	jr c,punto_sube		;5cbc
	inc (ix+005h)		;5cbe   ; baja
	jr punto_lado		;5cc1
punto_sube:
	dec (ix+005h)		;5cc3   ; sube
punto_lado:
	ld a,(ix+00dh)		;5cc6   ; el lado
	cp (ix+006h)		;5cc9   ; su lado
	jr z,punto_distancia		;5ccc
	jr c,punto_izquierda		;5cce
	inc (ix+006h)		;5cd0   ; uno mas: el lado
	jr punto_distancia		;5cd3
punto_izquierda:
	dec (ix+006h)		;5cd5   ; a la izquierda
punto_distancia:
	ld a,(ix+00eh)		;5cd8   ; la distancia
	cp (ix+007h)		;5cdb   ; el rumbo o el ritmo
	jr z,punto_llego		;5cde
	jr c,punto_cerca		;5ce0
	inc (ix+007h)		;5ce2   ; se aleja
	jr punto_llego		;5ce5
punto_cerca:
	dec (ix+007h)		;5ce7   ; se acerca
punto_llego:
	ld a,(ix+00ch)		;5cea   ; la cuenta
	cp (ix+005h)		;5ced   ; cuanto ha bajado
	ret nz			;5cf0
	ld a,(ix+00dh)		;5cf1   ; y con lo que se recarga
	cp (ix+006h)		;5cf4   ; su lado
	ret nz			;5cf7
	ld a,(ix+00eh)		;5cf8   ; los pasos que quedan
	cp (ix+007h)		;5cfb   ; el rumbo o el ritmo
	ret nz			;5cfe
	res 4,(ix+004h)		;5cff   ; ha llegado: que elija otro
	ret			;5d03
limites:		; Descenso hasta 40, lado hasta 28 y distancia hasta 40
	ld a,(ix+00ch)		;5d04   ; la cuenta
	cp 040h		;5d07
	jr c,limite_1		;5d09   ; cabe
	ld (ix+00ch),040h		;5d0b   ; el tope
limite_1:
	cp 000h		;5d0f   ; nunca se cumple: un numero sin signo no es menor que cero
	jr nc,limite_2		;5d11
	ld (ix+00ch),000h		;5d13   ; la cuenta
limite_2:
	ld a,(ix+00dh)		;5d17   ; y con lo que se recarga
	cp 028h		;5d1a
	jr c,limite_3		;5d1c   ; cabe
	ld (ix+00dh),028h		;5d1e   ; el tope
limite_3:
	cp 000h		;5d22   ; tampoco
	jr nc,limite_4		;5d24
	ld (ix+00dh),000h		;5d26   ; y con lo que se recarga
limite_4:
	ld a,(ix+00eh)		;5d2a   ; los pasos que quedan
	cp 040h		;5d2d
	jr c,limite_5		;5d2f   ; cabe
	ld (ix+00eh),040h		;5d31   ; el tope
limite_5:
	cp 000h		;5d35   ; distancia cero: a partir de ahora, recto
	jr nz,limite_fin		;5d37
	set 5,(ix+004h)		;5d39
limite_fin:
	ret			;5d3d
proyecta:		; LA PERSPECTIVA: Y = 50 + descenso + lado - distancia; X = 20 + 2 x (lado + distancia)
	ld a,(ix+005h)		;5d3e   ; cuanto ha bajado
	ld b,(ix+006h)		;5d41   ; el lado
	ld c,(ix+007h)		;5d44   ; la distancia
	add a,b			;5d47   ; baja y se va a la derecha: hacia abajo
	sub c			;5d48   ; mas lejos, mas arriba
	add a,050h		;5d49
	ld (ix+000h),a		;5d4b   ; la Y
	ld a,(ix+006h)		;5d4e   ; su lado
	ld b,(ix+007h)		;5d51   ; el rumbo o el ritmo
	add a,b			;5d54
	add a,a			;5d55   ; dos puntos por paso
	add a,020h		;5d56
	ld (ix+001h),a		;5d58   ; la X
	ret			;5d5b

; ----------------------------------------------------------------------
; ===== EL CIELO =====
; ----------------------------------------------------------------------
cielo_nuevo:		; Las 22 tiras, llenas de estrellas al azar
	ld hl,05145h		;5d5c
cielo_tira:
	call sitio		;5d5f
	ret z			;5d62   ; no hay mas tiras
	call 0e60eh		;5d63   ; ahi se va a escribir
	di			;5d66
cielo_casilla:
	call azar		;5d67   ; un numero
	and 00fh		;5d6a   ; de 0 a 15
	ld c,080h		;5d6c   ; la que parpadea (80)
	cp 00dh		;5d6e   ; una de cada dieciseis
	jr z,cielo_pone		;5d70
	ld c,08dh		;5d72   ; la fija (8D)
	cp 00eh		;5d74   ; dos de cada dieciseis
	jr z,cielo_pone		;5d76
	cp 00fh		;5d78
	jr z,cielo_pone		;5d7a
	ld c,020h		;5d7c   ; o nada
cielo_pone:
	push bc			;5d7e
	ld b,c			;5d7f
	ld a,(00006h)		;5d80
	ld c,a			;5d83
	out (c),b		;5d84   ; la estrella
	pop bc			;5d86
	djnz cielo_casilla		;5d87   ; toda la tira
	ei			;5d89
	jr cielo_tira		;5d8a   ; la tira siguiente
sitio:		; DE y B de la tabla de sitios (0x5145): donde empieza la tira y sus casillas. Z si no hay mas
	ld a,(hl)			;5d8c
	or a			;5d8d
	ret z			;5d8e
	ld e,a			;5d8f
	inc hl			;5d90
	ld d,(hl)			;5d91
	inc hl			;5d92
	inc hl			;5d93   ; las casillas que se saltan no hacen falta
	ld b,(hl)			;5d94
	inc hl			;5d95
	ret			;5d96
estrellas_parpadean:		; Cambia el color del caracter 80, no la pantalla
	ld hl,0e14ch		;5d97   ; 0xE14C: ritmo de las estrellas
	inc (hl)			;5d9a
	ld a,(hl)			;5d9b
	cp 030h		;5d9c   ; cada 48 vueltas
	ret nz			;5d9e
	ld (hl),000h		;5d9f
	ld de,02400h		;5da1   ; sus colores en los tres tercios
	call estrella_color		;5da4
	ld de,02c00h		;5da7
	call estrella_color		;5daa
	ld de,03400h		;5dad
	call estrella_color		;5db0
	ld a,(0e14dh)		;5db3   ; 0xE14D: estrellas en rojo o en blanco
	cpl			;5db6   ; la proxima, al reves
	ld (0e14dh),a		;5db7   ; 0xE14D: estrellas en rojo o en blanco
	ei			;5dba
	ret			;5dbb
estrella_color:
	push de			;5dbc
	ld bc,00008h		;5dbd   ; 8 bytes
	ld a,060h		;5dc0   ; rojo oscuro
	call 0e63bh		;5dc2
	pop de			;5dc5
	ld a,(0e14dh)		;5dc6   ; 0xE14D: estrellas en rojo o en blanco
	or a			;5dc9
	ret nz			;5dca
	ld bc,00008h		;5dcb   ; 8 bytes
	ld a,0f0h		;5dce   ; o blanco
	jp 0e63bh		;5dd0   ; a la VRAM

; ----------------------------------------------------------------------
; ===== EL SATELITE =====
; ----------------------------------------------------------------------
satelite:		; Cruza el espacio cuando van tres enemigos derribados, y otra vez con ocho. Es el unico deposito que hay alli
	ld iy,0e010h		;5dd3   ; las dos fichas de trampas, o el satelite
	ld a,(iy+004h)		;5dd7   ; su estado
	or a			;5dda
	jr nz,$+44		;5ddb   ; ya esta fuera: 0x5E07
	ld hl,0e13bh		;5ddd   ; 0xE13B: enemigos derribados en la fase
	ld a,(hl)			;5de0
	cp 003h		;5de1   ; tres
	jr z,satelite_sale		;5de3
	cp 008h		;5de5   ; u ocho
	ret nz			;5de7
satelite_sale:
	inc (hl)			;5de8   ; cuenta uno mas, para no repetir
	ld a,(0e000h)		;5de9   ; 0xE000: el estado: 1 ronda acabada, 2 muerta, 3 ha salido, 4 quietos, 5 se va, 6 hay partida, 7 fin
	bit 5,a		;5dec   ; bit 5: la nave se va?
	ret nz			;5dee   ; la nave se va
	ld hl,05dffh		;5def
	ld de,0e010h		;5df2   ; las dos fichas de trampas, o el satelite
	ld bc,00008h		;5df5   ; 8 bytes
	ldir		;5df8
	ld (iy+00fh),001h		;5dfa   ; ya existe
	ret			;5dfe

; ----------------------------------------------------------------------
; DATOS satelite_nuevo: Y, X, dibujo A8, color, estado, descenso, lado y su
;   ritmo
;   0x5dff..0x5e07  (8 bytes)
DATA_satelite_nuevo:
	defb 050h,0e0h,0a8h,00fh,001h,000h,030h,004h	; 5dff  P.....0.

; ======================================================================
; CODIGO 0x5e07..0x5f2a  (291 bytes)
; ======================================================================


satelite_va:
	dec (iy+007h)		;5e07   ; uno menos: el rumbo o el ritmo
	ret nz			;5e0a
	ld (iy+007h),004h		;5e0b   ; cada cuatro
	ld a,(iy+000h)		;5e0f   ; su Y
	cp 0e0h		;5e12   ; ha salido por arriba
	jp z,borra_ficha		;5e14
	call paso_izquierda		;5e17   ; dos pasos en diagonal
	jp paso_izquierda		;5e1a

; ----------------------------------------------------------------------
; ===== EL TUNEL =====
; ----------------------------------------------------------------------
tunel_paredes:		; Dos filas de marcas en diagonal, una a cada lado
	ld de,038bch		;5e1d   ; la de arriba, doce marcas
	ld b,00ch		;5e20   ; doce
	ld h,051h		;5e22   ; los dos caracteres de una marca
	ld l,055h		;5e24
	call tunel_marcas		;5e26
	ld de,039fch		;5e29   ; la de abajo, siete
	ld b,007h		;5e2c   ; siete
	ld h,051h		;5e2e
	ld l,055h		;5e30
	jr tunel_marcas		;5e32
tunel_corre:		; Cada seis vueltas las vuelve a pintar y borra una de cada seis, cada vez la siguiente: parece que corren
	ld hl,0e14bh		;5e34   ; 0xE14B: ritmo del tunel
	inc (hl)			;5e37
	ld a,(hl)			;5e38
	cp 006h		;5e39
	ret nz			;5e3b
	ld (hl),000h		;5e3c
	ld hl,0e149h		;5e3e   ; 0xE149: marca que falta en la pared de arriba
	inc (hl)			;5e41
	ld a,(hl)			;5e42
	ld c,a			;5e43
	cp 007h		;5e44   ; de 1 a 6
	jr nz,tunel_corre_pinta		;5e46
	ld (hl),001h		;5e48
tunel_corre_pinta:
	ld a,(hl)			;5e4a
	ld b,a			;5e4b
	push bc			;5e4c
	call tunel_paredes		;5e4d   ; todas
	pop bc			;5e50
	ld de,0389eh		;5e51   ; y un hueco cada seis
	call tunel_hueco		;5e54
	ld a,(0e149h)		;5e57   ; 0xE149: marca que falta en la pared de arriba
	cp 006h		;5e5a
	jr nz,tunel_abajo		;5e5c   ; el que hace doce
	sub 005h		;5e5e
	ld b,a			;5e60   ; una marca
	ld de,039deh		;5e61   ; fila 14, columna 30 de la pantalla
	call tunel_hueco		;5e64
tunel_abajo:
	ld hl,0e14ah		;5e67   ; 0xE14A: y en la de abajo
	inc (hl)			;5e6a
	ld a,(hl)			;5e6b
	ld c,a			;5e6c
	cp 007h		;5e6d   ; la de abajo lleva su cuenta
	jr nz,tunel_abajo_pone		;5e6f
	ld (hl),001h		;5e71
	ld c,001h		;5e73
tunel_abajo_pone:
	ld b,c			;5e75
	ld de,03952h		;5e76   ; fila 10, columna 18 de la pantalla
	call tunel_hueco		;5e79
	ld b,c			;5e7c
	ld de,039fch		;5e7d   ; fila 15, columna 28 de la pantalla
tunel_hueco:		; B marcas mas alla, un hueco
	call en_diagonal		;5e80   ; una marca mas alla
	djnz tunel_hueco		;5e83
	ld b,001h		;5e85
	ld h,020h		;5e87   ; dos espacios
	ld l,020h		;5e89
tunel_marcas:		; B marcas de dos caracteres (H y L)
	call 0e60eh		;5e8b   ; donde va
	di			;5e8e
	push bc			;5e8f
	ld a,(00006h)		;5e90
	ld c,a			;5e93
	out (c),h		;5e94   ; el primer caracter
	push af			;5e96
	pop af			;5e97
	ld a,(00006h)		;5e98
	ld c,a			;5e9b
	out (c),l		;5e9c   ; el segundo
	pop bc			;5e9e
	ei			;5e9f
	call en_diagonal		;5ea0   ; una fila abajo y dos casillas a la izquierda
	djnz tunel_marcas		;5ea3   ; otra marca
	ret			;5ea5
en_diagonal:		; DE + 30: la casilla siguiente en la diagonal
	push hl			;5ea6
	ld hl,0001eh		;5ea7   ; una fila mas, dos casillas menos
	add hl,de			;5eaa
	ex de,hl			;5eab
	pop hl			;5eac
	ret			;5ead

; ----------------------------------------------------------------------
; ===== EL ROBOT =====
; Son siete fichas: seis trozos de cuerpo y el misil que lleva encima. Mientras lo lleva, dispararle a cada trozo lo empuja hacia un lado.
; ----------------------------------------------------------------------
robot:
	ld hl,0e000h		;5eae   ; 0xE000: el estado: 1 ronda acabada, 2 muerta, 3 ha salido, 4 quietos, 5 se va, 6 hay partida, 7 fin
	bit 3,(hl)		;5eb1   ; la nave ya ha salido: ronda acabada
	jp nz,ronda_acabada		;5eb3
	bit 5,(hl)		;5eb6   ; la nave se esta yendo
	ret nz			;5eb8
	ld a,(0e0aah)		;5eb9   ; 0xE0AA: el robot: como estalla
	or a			;5ebc
	ret nz			;5ebd   ; el robot ha estallado
	ld a,(0e11fh)		;5ebe   ; su misil ya vuela
	or a			;5ec1
	call nz,misil		;5ec2
	ld iy,0e0a0h		;5ec5   ; el primer trozo
	ld a,(iy+004h)		;5ec9   ; su estado
	or a			;5ecc   ; ya esta en marcha
	jp nz,robot_en_marcha		;5ecd
	push iy		;5ed0   ; si quedaba un misil del camino, fuera
	ld iy,0e100h		;5ed2   ; el misil
	call borra_ficha		;5ed6
	ld iy,0e110h		;5ed9   ; la segunda mitad del misil
	call borra_ficha		;5edd
	pop iy		;5ee0
	ld de,05f2ah		;5ee2   ; los siete trozos
	ld hl,0e0a0h		;5ee5   ; desde la ficha del primer enemigo
	ld b,007h		;5ee8   ; siete
robot_trozo:
	push bc			;5eea
	ld b,007h		;5eeb   ; siete bytes cada uno
robot_copia:
	ld a,(de)			;5eed
	ld (hl),a			;5eee
	inc hl			;5eef
	inc de			;5ef0
	djnz robot_copia		;5ef1
	ld b,008h		;5ef3   ; y ocho ceros
robot_ceros:
	ld (hl),000h		;5ef5
	inc hl			;5ef7
	djnz robot_ceros		;5ef8
	ld (hl),001h		;5efa   ; existe
	inc hl			;5efc
	pop bc			;5efd
	djnz robot_trozo		;5efe   ; otro trozo
	ld ix,0e100h		;5f00   ; el septimo, 0xE100, es el misil
	ld (ix+007h),038h		;5f04   ; su distancia
	ld (ix+008h),001h		;5f08   ; lo que falta
	ld (ix+009h),002h		;5f0c   ; lo que durara
	ld a,010h		;5f10   ; los dieciseis parpadeos
	ld (0e0ach),a		;5f12
	ld (0e0adh),a		;5f15
	ld a,00ah		;5f18   ; un empujon dura diez vueltas
	ld (0e0a8h),a		;5f1a
	ld a,087h		;5f1d   ; su ruido
	ld (0e7b0h),a		;5f1f   ; suena: el robot
	xor a			;5f22
	ld (0e178h),a		;5f23   ; sin impactos en el misil
	ld (0e179h),a		;5f26   ; ni en el brazo
	ret			;5f29

; ----------------------------------------------------------------------
; DATOS robot_piezas: Siete piezas: Y, X, dibujo, color, estado, descenso y
;   lado. La ultima, el misil
;   0x5f2a..0x5f5b  (49 bytes)
DATA_robot_piezas:
	defb 020h,0c0h,0c0h,00fh,001h,010h,008h	; 5f2a
	defb 030h,0c0h,0c4h,00fh,001h,020h,008h	; 5f31
	defb 028h,0d0h,0c8h,00fh,001h,010h,010h	; 5f38
	defb 038h,0d0h,0cch,00fh,001h,020h,010h	; 5f3f
	defb 030h,0e0h,0d0h,00fh,001h,010h,018h	; 5f46
	defb 040h,0e0h,0d4h,00fh,001h,020h,018h	; 5f4d
	defb 035h,0cbh,090h,00fh,002h,01eh,00eh	; 5f54

; ======================================================================
; CODIGO 0x5f5b..0x6255  (762 bytes)
; ======================================================================


robot_en_marcha:		; +0E dice por donde va: bit 0, avanza; 1, ha disparado; 2, se va; 3, fuera
	bit 1,(iy+00eh)		;5f5b
	jp nz,robot_retrocede		;5f5f
	bit 0,(iy+00eh)		;5f62
	jr nz,robot_avanza		;5f66
	dec (iy+00ch)		;5f68   ; uno menos: la cuenta
	jr nz,robot_invisible		;5f6b   ; entre parpadeo y parpadeo
	dec (iy+00dh)		;5f6d   ; uno menos: y con lo que se recarga
	jr z,robot_aparece		;5f70   ; ya se ve entero
	ld a,(iy+00dh)		;5f72   ; cada vez mas deprisa
	ld (iy+00ch),a		;5f75   ; la cuenta
	jr robot_se_ve		;5f78
robot_invisible:
	xor a			;5f7a
	jr robot_color		;5f7b
robot_aparece:
	ld (iy+00eh),001h		;5f7d   ; bit 0: avanza
	ld (iy+00ch),010h		;5f81   ; dieciseis pasos hasta el disparo
	ld (iy+00dh),010h		;5f85   ; y con lo que se recarga
robot_se_ve:
	ld a,001h		;5f89   ; color 1: negro
robot_color:
	ld b,007h		;5f8b   ; los siete
robot_color_trozo:
	ld (iy+003h),a		;5f8d   ; el color
	call ficha_siguiente		;5f90
	djnz robot_color_trozo		;5f93
	ret			;5f95
robot_avanza:
	push iy		;5f96
	call robot_paso		;5f98   ; el paso, si toca
	pop iy		;5f9b
	jp robot_empujado		;5f9d   ; y el empujon, si le han dado
robot_paso:
	bit 1,(iy+00eh)		;5fa0
	ret nz			;5fa4
	ld a,r		;5fa5
	and 00fh		;5fa7   ; el misil, de color al azar
	ld (0e103h),a		;5fa9
	dec (iy+00ch)		;5fac   ; uno menos: la cuenta
	ret nz			;5faf
	dec (iy+00dh)		;5fb0   ; uno menos: y con lo que se recarga
	call z,robot_lanza		;5fb3   ; ya ha dado los dieciseis: dispara
	ld a,(0e175h)		;5fb6   ; el ritmo de la ronda: cada ronda, mas corto
	ld (iy+00ch),a		;5fb9   ; la cuenta
	ld b,007h		;5fbc   ; las siete fichas, un paso hacia el jugador
robot_paso_trozo:
	call paso_al_frente		;5fbe   ; un paso al frente
	call ficha_siguiente		;5fc1
	djnz robot_paso_trozo		;5fc4
	ret			;5fc6
robot_lanza:
	set 1,(iy+00eh)		;5fc7   ; bit 1: ha disparado
	di			;5fcb
	ld a,002h		;5fcc   ; 0xE10F a 2: el misil ya no esta con el
	ld (0e10fh),a		;5fce   ; 0xE10F: el misil: 1, encima del robot; 2, suelto
	ld hl,0e100h		;5fd1   ; la segunda mitad del misil, copiada
	ld de,0e110h		;5fd4   ; la segunda mitad del misil
	ld bc,00010h		;5fd7   ; dieciseis bytes
	ldir		;5fda
	ei			;5fdc
	ld a,094h		;5fdd   ; con su dibujo
	ld (0e112h),a		;5fdf
	ld a,(0e101h)		;5fe2
	add a,010h		;5fe5   ; 16 puntos a la derecha
	ld (0e111h),a		;5fe7
	ld a,00eh		;5fea
	ld (0e103h),a		;5fec
	ld a,001h		;5fef   ; los cuatro disparos de la nave, en estado 1
	ld (0e064h),a		;5ff1
	ld (0e074h),a		;5ff4
	ld (0e084h),a		;5ff7
	ld (0e094h),a		;5ffa
	ld a,08eh		;5ffd   ; su ruido
	ld (0e7b0h),a		;5fff   ; suena: el misil
	ret			;6002
robot_retrocede:
	bit 2,(iy+00eh)		;6003
	jr nz,robot_se_va		;6007
	dec (iy+00ch)		;6009   ; uno menos: la cuenta
	ret nz			;600c
	ld (iy+00ch),030h		;600d   ; cada 48 vueltas
	inc (iy+00dh)		;6011   ; un paso mas atras
	ld a,(iy+00dh)		;6014   ; y con lo que se recarga
	cp 010h		;6017   ; dieciseis pasos hacia el fondo
	jr nz,robot_retrocede_trozo		;6019
	set 2,(iy+00eh)		;601b   ; bit 2: a desaparecer
	ld (iy+00ch),010h		;601f   ; la cuenta
	ld (iy+00ch),010h		;6023   ; la misma orden dos veces: seria para 0D, que ya vale 10
robot_retrocede_trozo:
	ld b,006h		;6027   ; los seis trozos: el misil ya no esta
robot_retrocede_uno:
	dec (iy+000h)		;6029   ; uno arriba
	inc (iy+001h)		;602c   ; dos a la derecha
	inc (iy+001h)		;602f   ; uno mas: la X
	call ficha_siguiente		;6032
	djnz robot_retrocede_uno		;6035
	ret			;6037
robot_se_va:
	bit 3,(iy+00eh)		;6038
	jp nz,robot_fuera		;603c
	dec (iy+00ch)		;603f   ; uno menos: la cuenta
	jp nz,robot_se_ve		;6042   ; se ve
	dec (iy+00dh)		;6045   ; parpadea como al salir
	jr nz,robot_se_va_ritmo		;6048
	set 3,(iy+00eh)		;604a   ; bit 3: fuera
robot_se_va_ritmo:
	ld a,(iy+00dh)		;604e   ; cada vez mas despacio o mas deprisa, lo que quede
	ld (iy+00ch),a		;6051   ; la cuenta
	ld b,006h		;6054   ; seis
	xor a			;6056
	jp robot_color_trozo		;6057   ; invisible

; ----------------------------------------------------------------------
; ===== LOS EMPUJONES =====
; ----------------------------------------------------------------------
robot_empujado:		; Cada diez vueltas, un paso hacia donde diga +07
	dec (iy+008h)		;605a   ; uno menos: lo que falta
	ret nz			;605d
	ld (iy+008h),00ah		;605e   ; lo que falta
	ld b,006h		;6062   ; seis trozos
	ld a,(0e10fh)		;6064   ; 0xE10F: el misil: 1, encima del robot; 2, suelto
	cp 001h		;6067   ; y el misil, si aun lo lleva
	jr nz,robot_empujado_mira		;6069
	ld b,007h		;606b
robot_empujado_mira:
	ld a,(iy+007h)		;606d   ; el rumbo o el ritmo
	bit 0,a		;6070   ; bit 0: hacia arriba
	jr nz,empuja_arriba		;6072
	bit 1,a		;6074   ; bit 1: hacia abajo
	jr nz,empuja_abajo		;6076
	bit 2,a		;6078   ; bit 2: a la izquierda
	jr nz,empuja_izquierda		;607a
	bit 3,a		;607c   ; bit 3: a la derecha
	jr nz,empuja_derecha		;607e
	ret			;6080
empuja_arriba:
	ld a,(iy+005h)		;6081   ; cuanto ha bajado
	or a			;6084
	ret z			;6085   ; hasta el tope
empuja_arriba_uno:
	dec (iy+000h)		;6086   ; la Y
	dec (iy+005h)		;6089   ; uno menos: cuanto ha bajado
	call ficha_siguiente		;608c
	djnz empuja_arriba_uno		;608f
	ret			;6091
empuja_abajo:
	ld a,(iy+005h)		;6092   ; cuanto ha bajado
	cp 018h		;6095
	ret z			;6097
empuja_abajo_uno:
	inc (iy+000h)		;6098   ; uno mas: la Y
	inc (iy+005h)		;609b   ; uno mas: cuanto ha bajado
	call ficha_siguiente		;609e
	djnz empuja_abajo_uno		;60a1
	ret			;60a3
empuja_izquierda:
	ld a,(iy+006h)		;60a4   ; su lado
	or a			;60a7
	ret z			;60a8
empuja_izquierda_uno:
	call paso_izquierda		;60a9
	call ficha_siguiente		;60ac
	djnz empuja_izquierda_uno		;60af
	ret			;60b1
empuja_derecha:
	ld a,(iy+006h)		;60b2   ; su lado
	cp 010h		;60b5
	ret z			;60b7
empuja_derecha_uno:
	call paso_derecha		;60b8
	call ficha_siguiente		;60bb
	djnz empuja_derecha_uno		;60be
	ret			;60c0
robot_fuera:		; El robot se ha ido sin que lo mates: la ronda acaba igual
	ld b,006h		;60c1   ; seis
robot_fuera_trozo:
	push bc			;60c3
	call borra_ficha		;60c4   ; fuera
	call ficha_siguiente		;60c7
	pop bc			;60ca
	djnz robot_fuera_trozo		;60cb
	ld hl,0e000h		;60cd   ; 0xE000: el estado: 1 ronda acabada, 2 muerta, 3 ha salido, 4 quietos, 5 se va, 6 hay partida, 7 fin
	set 5,(hl)		;60d0   ; la nave se va
	ld a,08fh		;60d2   ; su musica
	ld (0e7b0h),a		;60d4   ; suena: la musica de la ronda
	push iy		;60d7
	ld iy,0e100h		;60d9   ; el misil
	call borra_ficha		;60dd   ; el misil
	ld iy,0e110h		;60e0   ; la segunda mitad del misil
	call borra_ficha		;60e4   ; y su segunda mitad
	pop iy		;60e7
	ret			;60e9
ronda_acabada:
	res 3,(hl)		;60ea
	res 5,(hl)		;60ec
	set 1,(hl)		;60ee   ; bit 1: ronda nueva
	xor a			;60f0   ; sin fase
	ld (0e00ch),a		;60f1   ; 0xE00C: la fase, un bit por fase
	ld (0e008h),a		;60f4   ; y sin robot
	ret			;60f7

; ----------------------------------------------------------------------
; ===== LOS CHOQUES ENTRE SPRITES =====
; Para dar, las dos cosas tienen que tocarse en la pantalla (0x6192) y ademas estar a la misma altura y al mismo lado (0x61FE).
; ----------------------------------------------------------------------
choques:
	ld hl,0e00ch		;60f8   ; 0xE00C: la fase, un bit por fase
	ld a,(hl)			;60fb
	and 0aah		;60fc   ; en una fortaleza
	jr nz,choques_fortaleza		;60fe
	ld a,(hl)			;6100
	and 014h		;6101   ; en el espacio
	jr nz,choques_espacio		;6103
	bit 6,(hl)		;6105   ; en el tunel
	jr nz,choques_tunel		;6107
	ret			;6109
choques_fortaleza:
	call misil_con_la_nave		;610a   ; el misil con la nave
	call disparos_con_el_misil		;610d   ; los disparos con el misil
	ld a,(0e008h)		;6110   ; 0xE008: los avisos: 0 pintando, 2 titulo, 3 congelado, 5 demostracion, 7 robot
	bit 7,a		;6113   ; con el robot
	jp nz,choques_robot		;6115
	call choques_trampas		;6118   ; rayos y bloques
	jr choques_comunes		;611b
choques_espacio:
	call aviso_a_tiro		;611d   ; el aviso de enemigo a tiro
	ld iy,0e060h		;6120   ; los disparos...
	ld b,004h		;6124   ; cuatro
choques_satelite:
	push bc			;6126
	ld ix,0e010h		;6127   ; ...con el satelite
	ld b,001h		;612b   ; solo la primera ficha
	call choca_con_varios		;612d   ; prueba
	pop bc			;6130
	call ficha_siguiente		;6131
	djnz choques_satelite		;6134
choques_tunel:
	call aviso_a_tiro		;6136   ; el aviso, tambien aqui
choques_comunes:
	ld a,(0e03ah)		;6139   ; 0xE03A: la nave: como estalla
	or a			;613c
	ret nz			;613d   ; la nave ya esta estallando
	ld iy,0e060h		;613e   ; los cuatro disparos
	ld b,004h		;6142   ; cuatro
choques_disparo:
	push bc			;6144
	ld ix,0e0a0h		;6145   ; con los tres enemigos
	ld b,003h		;6149   ; tres
	call choca_con_varios		;614b   ; prueba
	pop bc			;614e
	call ficha_siguiente		;614f
	djnz choques_disparo		;6152
	ld iy,0e0a0h		;6154   ; los tres enemigos y las tres balas
	ld b,006h		;6158   ; seis fichas seguidas: tres enemigos y tres balas
choques_con_la_nave:
	push bc			;615a
	ld ix,0e030h		;615b   ; con la nave
	ld b,001h		;615f   ; contra una
	call choca_con_varios		;6161   ; prueba
	pop bc			;6164
	call ficha_siguiente		;6165
	djnz choques_con_la_nave		;6168
	ret			;616a
choca_con_varios:		; IY contra B fichas desde IX
	push bc			;616b
	ld a,(ix+00ah)		;616c   ; como estalla
	or a			;616f
	jr nz,choca_siguiente		;6170   ; ya le han dado
	ld a,(iy+00ah)		;6172   ; como estalla
	or a			;6175
	jr nz,choca_siguiente		;6176
	ld a,(iy+00fh)		;6178   ; existe?
	or a			;617b   ; existe
	call nz,choca_y_estalla		;617c
choca_siguiente:
	pop bc			;617f
	ld de,00010h		;6180   ; la ficha siguiente
	add ix,de		;6183
	djnz choca_con_varios		;6185
	ret			;6187
choca_y_estalla:
	call se_tocan		;6188   ; se tocan en la pantalla
	call c,misma_altura		;618b   ; a la misma altura
	call c,estallan		;618e   ; pues los dos estallan
	ret			;6191
se_tocan:		; Acarreo: los recuadros de los dos dibujos se cruzan
	ld a,(ix+002h)		;6192   ; su dibujo
	rrca			;6195   ; dos bytes por dibujo: principio y fin a lo ancho
	ld c,a			;6196
	ld b,000h		;6197
	ld hl,062c6h		;6199   ; los anchos
	add hl,bc			;619c
	ld a,(ix+001h)		;619d   ; su X
	add a,(hl)			;61a0   ; donde empieza el primero
	ld d,a			;61a1
	inc hl			;61a2
	ld a,(ix+001h)		;61a3   ; su X
	add a,(hl)			;61a6   ; y donde acaba
	ld e,a			;61a7
	ld a,(iy+002h)		;61a8   ; el otro
	rrca			;61ab
	ld c,a			;61ac
	ld b,000h		;61ad
	ld hl,062c6h		;61af   ; los anchos
	add hl,bc			;61b2
	ld a,(iy+001h)		;61b3   ; su X
	add a,(hl)			;61b6
	cp d			;61b7   ; empieza despues
	jp nc,se_tocan_ancho		;61b8
	inc hl			;61bb
	ld a,(iy+001h)		;61bc   ; su X
	add a,(hl)			;61bf   ; donde acaba el segundo
	cp d			;61c0
	jr nc,se_tocan_alto		;61c1
	xor a			;61c3   ; ni se rozan
	ret			;61c4
se_tocan_ancho:
	cp e			;61c5
	ret nc			;61c6
se_tocan_alto:
	ld a,(ix+002h)		;61c7   ; y ahora a lo alto
	rrca			;61ca
	ld c,a			;61cb
	ld b,000h		;61cc
	ld hl,06336h		;61ce   ; los altos
	add hl,bc			;61d1
	ld a,(ix+000h)		;61d2   ; su Y
	add a,(hl)			;61d5
	ld d,a			;61d6
	inc hl			;61d7
	ld a,(ix+000h)		;61d8   ; su Y
	add a,(hl)			;61db
	ld e,a			;61dc
	ld a,(iy+002h)		;61dd   ; su dibujo
	rrca			;61e0
	ld c,a			;61e1
	ld b,000h		;61e2
	ld hl,06336h		;61e4   ; los altos
	add hl,bc			;61e7
	ld a,(iy+000h)		;61e8   ; su Y
	add a,(hl)			;61eb
	cp d			;61ec
	jp nc,se_tocan_fin		;61ed
	inc hl			;61f0
	ld a,(iy+000h)		;61f1   ; su Y
	add a,(hl)			;61f4
	cp d			;61f5
	jr nc,se_tocan_si		;61f6
	xor a			;61f8
	ret			;61f9
se_tocan_fin:
	cp e			;61fa
	ret			;61fb
se_tocan_si:
	scf			;61fc
	ret			;61fd
misma_altura:		; Acarreo: a menos de seis pasos en lado y en altura
	ld a,(ix+006h)		;61fe   ; el lado
	add a,005h		;6201
	ld d,a			;6203
	add a,006h		;6204   ; seis pasos de grueso
	ld e,a			;6206
	ld a,(iy+006h)		;6207   ; el del otro
	add a,005h		;620a
	cp d			;620c
	jr nc,misma_altura_lado		;620d
	add a,006h		;620f
	cp d			;6211
	jr nc,misma_altura_mira		;6212
	xor a			;6214
	ret			;6215
misma_altura_lado:
	cp e			;6216
	ret nc			;6217
misma_altura_mira:
	ld a,(ix+005h)		;6218   ; el descenso
	add a,005h		;621b
	ld d,a			;621d
	add a,006h		;621e
	ld e,a			;6220
	ld a,(iy+005h)		;6221   ; cuanto ha bajado
	add a,005h		;6224
	cp d			;6226
	jr nc,misma_altura_fin		;6227
	add a,006h		;6229
	cp d			;622b
	jr nc,misma_altura_si		;622c
	xor a			;622e
	ret			;622f
misma_altura_fin:
	cp e			;6230
	ret			;6231
misma_altura_si:
	scf			;6232
	ret			;6233
estallan:
	ld a,(iy+002h)		;6234   ; su dibujo
	cp 088h		;6237   ; el polvo del silo no cuenta
	ret z			;6239
	ld a,(ix+002h)		;623a   ; su dibujo
	cp 088h		;623d
	ret z			;623f
	rrca			;6240   ; un estado por dibujo
	rrca			;6241
	and 03fh		;6242
	ld hl,06255h		;6244
	ld e,a			;6247
	ld d,000h		;6248
	add hl,de			;624a
	ld a,(hl)			;624b   ; el estado que le toca
	ld (ix+00ah),a		;624c   ; como estalla
	cp 002h		;624f   ; 2: era la nave
	ret z			;6251   ; su ficha sigue: es la de la explosion
	jp borra_ficha		;6252

; ----------------------------------------------------------------------
; DATOS estado_al_chocar: 48 bytes: el estado (+0A) que le toca a cada dibujo,
;   de cuatro en cuatro. 02 la nave, 15 un enemigo, 1B un cohete, 08 el misil
;   0x6255..0x6285  (48 bytes)
DATA_estado_al_chocar:
	defb 002h,000h,002h,000h,002h,000h,000h,008h,002h,000h,002h,000h,002h,000h,002h,000h	; 6255  ................
	defb 002h,000h,002h,000h,015h,015h,015h,015h,015h,015h,015h,000h,002h,000h,002h,000h	; 6265  ................
	defb 002h,000h,000h,01bh,01bh,01bh,000h,000h,000h,000h,015h,000h,000h,000h,000h,000h	; 6275  ................

; ======================================================================
; CODIGO 0x6285..0x62be  (57 bytes)
; ======================================================================


aviso_a_tiro:		; En el espacio no hay sombra: cuando un enemigo esta a la altura y al lado de la nave, un letrero lo dice
	ld iy,0e030h		;6285   ; la ficha de la nave
	ld ix,0e0a0h		;6289   ; los tres enemigos, o el robot
	ld b,003h		;628d   ; los tres enemigos
aviso_a_tiro_uno:
	push bc			;628f
	ld a,(ix+00fh)		;6290   ; existe?
	or a			;6293
	call nz,misma_altura		;6294
	pop bc			;6297
	jr c,aviso_a_tiro_si		;6298
	ld de,00010h		;629a
	add ix,de		;629d   ; el siguiente
	djnz aviso_a_tiro_uno		;629f
	ld hl,062beh		;62a1   ; ninguno: en blanco
	jr aviso_a_tiro_pinta		;62a4
aviso_a_tiro_si:
	ld a,(iy+001h)		;62a6   ; su X
	cp (ix+001h)		;62a9   ; la nave, mas a la derecha que el
	ret nc			;62ac   ; ya la ha pasado
	ld a,08bh		;62ad   ; su pitido
	ld (0e7b0h),a		;62af   ; suena: enemigo a tiro
	ld hl,062c2h		;62b2   ; el letrero: caracteres 57 a 5A
aviso_a_tiro_pinta:
	ld de,0382ch		;62b5   ; fila 1, columna 12 de la pantalla
	ld bc,00202h		;62b8   ; dos por dos
	jp pinta_recuadro		;62bb

; ----------------------------------------------------------------------
; DATOS t_aviso: Cuatro blancos y los cuatro caracteres del aviso
;   0x62be..0x62c6  (8 bytes)
DATA_t_aviso:
	defb 020h,020h,020h,020h	; 62be
	defb 057h,058h,059h,05ah	; 62c2

; ----------------------------------------------------------------------
; DATOS anchos: Principio y fin a lo ancho de cada dibujo: 56 parejas
;   0x62c6..0x6336  (112 bytes)
DATA_anchos:
	defb 005h,00ah,005h,00ah,005h,00ah,005h,00ah,005h,00ah,005h,00ah,000h,00fh,004h,00bh	; 62c6  ................
	defb 006h,009h,006h,009h,006h,009h,006h,009h,006h,009h,006h,009h,006h,009h,006h,009h	; 62d6  ................
	defb 006h,009h,006h,009h,006h,009h,006h,009h,004h,00ah,004h,00ah,005h,009h,003h,00ah	; 62e6  ................
	defb 005h,00ah,006h,009h,004h,00ah,006h,009h,005h,00ah,005h,00ah,005h,00ah,005h,00ah	; 62f6  ................
	defb 005h,00ah,005h,00ah,000h,001h,005h,00ah,004h,00dh,002h,006h,000h,00fh,000h,00fh	; 6306  ................
	defb 000h,00fh,000h,00fh,004h,00bh,000h,00fh,000h,00fh,000h,00fh,000h,00fh,000h,00fh	; 6316  ................
	defb 006h,00fh,006h,00fh,000h,00fh,000h,00fh,000h,008h,000h,008h,000h,00fh,000h,00fh	; 6326  ................

; ----------------------------------------------------------------------
; DATOS altos: Y a lo alto
;   0x6336..0x63a6  (112 bytes)
DATA_altos:
	defb 005h,00ah,005h,00ah,005h,00ah,005h,00ah,005h,00ah,005h,00ah,000h,00fh,005h,00ah	; 6336  ................
	defb 007h,00ah,007h,00ah,007h,00ah,007h,00ah,007h,00ah,007h,00ah,008h,00ah,008h,00ah	; 6346  ................
	defb 008h,00ah,008h,00ah,008h,00ah,008h,00ah,005h,00ah,006h,009h,006h,008h,006h,00bh	; 6356  ................
	defb 006h,00ah,007h,00ah,004h,009h,007h,008h,005h,00ah,005h,00ah,005h,00ah,005h,00ah	; 6366  ................
	defb 005h,00ah,005h,00ah,000h,001h,000h,00fh,007h,00bh,003h,007h,000h,00fh,000h,00fh	; 6376  ................
	defb 000h,00fh,000h,00fh,002h,00ch,000h,00fh,000h,00fh,000h,00fh,000h,00fh,000h,00fh	; 6386  ................
	defb 00dh,00fh,000h,008h,008h,00fh,000h,009h,003h,00fh,000h,006h,000h,00fh,000h,00fh	; 6396  ................

; ======================================================================
; CODIGO 0x63a6..0x6409  (99 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== RAYOS Y BLOQUES =====
; ----------------------------------------------------------------------
choques_trampas:
	ld a,(0e03ah)		;63a6   ; 0xE03A: la nave: como estalla
	or a			;63a9
	ret nz			;63aa
	ld ix,0e010h		;63ab   ; las dos fichas de trampas, o el satelite
	ld a,(ix+00fh)		;63af   ; existe?
	or a			;63b2
	ret z			;63b3   ; no hay ninguna
	ld a,(ix+007h)		;63b4   ; el rumbo o el ritmo
	cp 002h		;63b7
	jr nz,$+83		;63b9   ; los demas tipos, en 0x640C
	ld iy,0e060h		;63bb   ; los rayos que cruzan: los disparos no los rompen, chocan con el muro
	ld b,004h		;63bf
trampa_disparo:
	ld a,030h		;63c1   ; donde estaria en el suelo
	sub (iy+005h)		;63c3   ; cuanto ha bajado
	add a,(iy+000h)		;63c6   ; la Y
	ld (0e14eh),a		;63c9   ; 0xE14E: la Y desde la que se mira el suelo
	ld de,00d02h		;63cc   ; que tiene debajo
	push bc			;63cf
	call toca_muro_disparo		;63d0
	call c,trampa_disparo_alto		;63d3
	pop bc			;63d6
	call ficha_siguiente		;63d7
	djnz trampa_disparo		;63da
	ld iy,0e050h		;63dc   ; y la nave, por su sombra
	ld a,(iy+000h)		;63e0   ; su Y
	ld (0e14eh),a		;63e3   ; 0xE14E: la Y desde la que se mira el suelo
	ld de,0030dh		;63e6
	ld hl,06409h		;63e9   ; tres caracteres de muro
	ld b,003h		;63ec
	call toca		;63ee
	ret nc			;63f1   ; no hay muro bajo la sombra
	ld a,(0e035h)		;63f2   ; 0xE035: la nave: cuanto ha bajado, de 0 a 30
	cp 016h		;63f5   ; va baja
	ret nc			;63f7
	ld iy,0e030h		;63f8   ; alta: el rayo le da
	jr $+67		;63fc
trampa_disparo_alto:
	ld a,(iy+005h)		;63fe   ; cuanto ha bajado
	cp 016h		;6401
	ret nc			;6403
disparo_gastado:
	ld (iy+00ah),008h		;6404   ; estado 08: el disparo se gasta
	ret			;6408

; ----------------------------------------------------------------------
; DATOS canto_de_muro: Los tres caracteres del canto de arriba de un muro
;   0x6409..0x640c  (3 bytes)
DATA_canto_de_muro:
	defb 0ddh,0deh,0e1h	; 6409

; ======================================================================
; CODIGO 0x640c..0x64c6  (186 bytes)
; ======================================================================


trampa_quieta:
	cp 001h		;640c
	ret nz			;640e   ; el bloque no hace nada
	ld c,002h		;640f   ; las dos fichas
trampa_quieta_ficha:
	ld iy,0e060h		;6411   ; los cuatro disparos de la nave
	ld b,004h		;6415
trampa_quieta_disparo:
	push bc			;6417
	ld b,001h		;6418
	call se_tocan_si_existen		;641a
	call c,disparo_gastado		;641d   ; el rayo se come el disparo
	pop bc			;6420
	call ficha_siguiente		;6421
	djnz trampa_quieta_disparo		;6424
	ld ix,0e020h		;6426   ; la segunda ficha de trampas
	dec c			;642a
	jr nz,trampa_quieta_ficha		;642b
	ld iy,0e030h		;642d   ; y la nave con el rayo
	ld ix,0e010h		;6431   ; las dos fichas de trampas, o el satelite
	call se_tocan_si_existen		;6435
	ret nc			;6438
	ld a,(iy+006h)		;6439   ; su lado
	cp 017h		;643c   ; por la izquierda se puede pasar
	ret c			;643e
mata_a_la_nave:
	ld a,002h		;643f
	ld (iy+00ah),a		;6441   ; como estalla
	ret			;6444
se_tocan_si_existen:
	ld a,(iy+00fh)		;6445   ; existe?
	or a			;6448
	jr z,no_se_tocan		;6449
	ld a,(ix+00fh)		;644b   ; existe?
	or a			;644e
	jp nz,se_tocan		;644f
no_se_tocan:
	xor a			;6452
	ret			;6453

; ----------------------------------------------------------------------
; ===== DISPAROS CONTRA EL ROBOT =====
; ----------------------------------------------------------------------
choques_robot:
	ld iy,0e060h		;6454   ; los cuatro disparos de la nave
	ld c,004h		;6458   ; los cuatro disparos
robot_disparo:
	ld ix,0e0a0h		;645a   ; los tres enemigos, o el robot
	ld b,006h		;645e   ; con sus seis trozos
robot_disparo_trozo:
	push bc			;6460
	ld a,(iy+00fh)		;6461   ; existe?
	or a			;6464
	jr z,robot_disparo_siguiente		;6465
	ld a,(iy+00ah)		;6467   ; como estalla
	or a			;646a
	jr nz,robot_disparo_siguiente		;646b
	ld a,(ix+003h)		;646d   ; su color
	or a			;6470
	jr z,robot_disparo_siguiente		;6471   ; invisible: no se le da
	ld a,(0e0aah)		;6473   ; 0xE0AA: el robot: como estalla
	or a			;6476
	jr nz,robot_disparo_siguiente		;6477   ; ya ha estallado
	call se_tocan		;6479
	call c,misma_altura_15		;647c   ; y a la misma altura, con mas margen
	jr nc,robot_disparo_siguiente		;647f
	call robot_alcanzado		;6481   ; le ha dado
robot_disparo_siguiente:
	pop bc			;6484
	ld de,00010h		;6485
	add ix,de		;6488
	djnz robot_disparo_trozo		;648a
	call ficha_siguiente		;648c
	dec c			;648f
	jr nz,robot_disparo		;6490   ; otro disparo
	ret			;6492
robot_alcanzado:
	ld (iy+00ah),008h		;6493   ; el disparo se gasta
	ld a,(0e06ah)		;6497   ; 0xE06A es el estado del PRIMER disparo de los cuatro: si le ha dado otro y el primero no esta estallando, ni empujon ni cuenta
	or a			;649a
	ret z			;649b
	ld a,(ix+002h)		;649c   ; su dibujo
	push af			;649f
	cp 0cch		;64a0   ; el trozo CC, el hueco del brazo
	call z,brazo_alcanzado		;64a2
	pop af			;64a5
	and 03fh		;64a6   ; el dibujo, de C0 a D4
	rrca			;64a8
	rrca			;64a9
	ld d,000h		;64aa
	ld e,a			;64ac
	ld hl,064c6h		;64ad
	add hl,de			;64b0
	ld a,(hl)			;64b1
	ld (0e0a7h),a		;64b2   ; hacia donde lo empuja ese trozo
	cp 001h		;64b5   ; 1 quiere decir "a sorteo"
	ret nz			;64b7
	ld a,r		;64b8
	and 007h		;64ba   ; uno de ocho
	ld e,a			;64bc
	ld hl,064cch		;64bd
	add hl,de			;64c0
	ld a,(hl)			;64c1
	ld (0e0a7h),a		;64c2   ; 0xE0A7: el robot: hacia donde lo empujan
	ret			;64c5

; ----------------------------------------------------------------------
; DATOS empujones: Uno por trozo, de C0 a D4: 8 derecha, 2 abajo, 1 a sorteo y
;   4 izquierda
;   0x64c6..0x64cc  (6 bytes)
DATA_empujones:
	defb 008h,008h,002h,001h,004h,004h	; 64c6

; ----------------------------------------------------------------------
; DATOS empujon_a_sorteo: 4 izquierda, 8 derecha, 2 abajo o 1 arriba
;   0x64cc..0x64d4  (8 bytes)
DATA_empujon_a_sorteo:
	defb 008h,002h,001h,004h,008h,002h,001h,004h	; 64cc  ........

; ======================================================================
; CODIGO 0x64d4..0x66d9  (517 bytes)
; ======================================================================


misma_altura_15:		; Como 0x61FE, con quince pasos de margen
	ld d,(ix+006h)		;64d4   ; el lado
	ld a,00fh		;64d7
	add a,d			;64d9
	ld e,a			;64da
	ld a,(iy+006h)		;64db   ; su lado
	cp d			;64de
	jr nc,misma_altura_15_lado		;64df
	add a,00fh		;64e1
	cp d			;64e3
	jr nc,misma_altura_15_mira		;64e4
	xor a			;64e6
	ret			;64e7
misma_altura_15_lado:
	cp e			;64e8
	ret nc			;64e9
misma_altura_15_mira:
	ld d,(ix+005h)		;64ea   ; cuanto ha bajado
	ld a,00fh		;64ed
	add a,d			;64ef
	ld e,a			;64f0
	ld a,(iy+005h)		;64f1   ; cuanto ha bajado
	cp d			;64f4
	jr nc,misma_altura_15_fin		;64f5
	add a,00fh		;64f7
	cp d			;64f9
	jr nc,misma_altura_15_si		;64fa
	xor a			;64fc
	ret			;64fd
misma_altura_15_fin:
	cp e			;64fe
	ret			;64ff
misma_altura_15_si:
	scf			;6500
	ret			;6501
brazo_alcanzado:
	ld hl,0e179h		;6502   ; 0xE179: impactos en el brazo del robot
	inc (hl)			;6505   ; uno mas
	ld a,(hl)			;6506
	cp 016h		;6507   ; el 22.º impacto en el hueco del brazo
	ret c			;6509
	ld a,017h		;650a   ; 17: el robot estalla
	ld (0e0aah),a		;650c   ; 0xE0AA: el robot: como estalla
	ret			;650f

; ----------------------------------------------------------------------
; ===== EL MISIL =====
; ----------------------------------------------------------------------
misil_con_la_nave:
	ld ix,0e030h		;6510   ; la ficha de la nave
	ld iy,0e100h		;6514   ; el misil
	ld a,(iy+00fh)		;6518   ; existe?
	or a			;651b
	ret z			;651c   ; no hay misil
	call se_tocan		;651d
	call c,misma_altura		;6520
	ret nc			;6523
	ld (ix+00ah),002h		;6524   ; la nave estalla
	ret			;6528
disparos_con_el_misil:
	ld iy,0e060h		;6529   ; los cuatro disparos de la nave
	ld b,004h		;652d
disparo_con_el_misil:
	push bc			;652f
	ld ix,0e100h		;6530   ; el misil
	ld a,(ix+00fh)		;6534   ; existe?
	or a			;6537
	jr z,disparo_con_el_misil_otro		;6538   ; no hay misil
	ld a,(iy+004h)		;653a   ; su estado
	cp 002h		;653d   ; este ya le dio
	jr z,disparo_con_el_misil_otro		;653f
	ld a,(ix+00ah)		;6541   ; como estalla
	or a			;6544
	jr nz,disparo_con_el_misil_otro		;6545
	ld a,(iy+00fh)		;6547   ; existe?
	or a			;654a
	jr z,disparo_con_el_misil_otro		;654b
	ld a,(iy+00ah)		;654d   ; como estalla
	or a			;6550
	jr nz,disparo_con_el_misil_otro		;6551
	call se_tocan		;6553
	call c,misma_altura		;6556
	jr nc,disparo_con_el_misil_otro		;6559
	ld hl,0e178h		;655b   ; un impacto mas
	inc (hl)			;655e
	ld c,(hl)			;655f
	ld a,(0e008h)		;6560   ; 0xE008: los avisos: 0 pintando, 2 titulo, 3 congelado, 5 demostracion, 7 robot
	bit 7,a		;6563   ; bit 7: el robot?
	jr nz,misil_del_robot		;6565   ; con el robot delante
	ld a,c			;6567
	cp 007h		;6568   ; el del camino aguanta siete
	call nc,misil_cae		;656a
	jr misil_aguanta		;656d
misil_del_robot:
	ld a,c			;656f
	cp 00fh		;6570   ; el del robot, quince
	call nc,misil_del_robot_cae		;6572
misil_aguanta:
	ld a,(ix+01fh)		;6575   ; 0xE11F: ya va suelto
	or a			;6578
	jr nz,disparo_se_gasta		;6579
	ld a,(0e008h)		;657b   ; 0xE008: los avisos: 0 pintando, 2 titulo, 3 congelado, 5 demostracion, 7 robot
	bit 7,a		;657e   ; bit 7: el robot?
	jr nz,disparo_marcado		;6580
disparo_se_gasta:
	ld (iy+00ah),008h		;6582   ; estado 08: el disparo se gasta
	jr disparo_con_el_misil_otro		;6586
disparo_marcado:
	ld (iy+004h),002h		;6588   ; encima del robot, el disparo sigue pero ya no cuenta
disparo_con_el_misil_otro:
	pop bc			;658c
	call ficha_siguiente		;658d
	djnz disparo_con_el_misil		;6590
	ret			;6592
misil_del_robot_cae:
	ld a,(0e10fh)		;6593   ; 0xE10F: el misil: 1, encima del robot; 2, suelto
	cp 001h		;6596   ; aun lo llevaba encima
	jr nz,misil_cae		;6598
	ld a,017h		;659a   ; pues revienta el robot entero
	ld (0e0aah),a		;659c   ; 0xE0AA: el robot: como estalla
misil_cae:
	ld (ix+00ah),016h		;659f   ; 16: estalla
	push iy		;65a3
	ld iy,0e110h		;65a5   ; y su segunda mitad, fuera
	call borra_ficha		;65a9
	pop iy		;65ac
	ret			;65ae

; ----------------------------------------------------------------------
; ===== LO QUE HAY DIBUJADO EN EL SUELO =====
; Muros, depositos y cañones no son objetos: son caracteres. El juego lee de la VRAM el caracter que hay debajo de cada cosa y lo busca en una lista.
; ----------------------------------------------------------------------
choques_con_el_suelo:
	ld a,(0e00ch)		;65af   ; 0xE00C: la fase, un bit por fase
	and 0aah		;65b2   ; las cuatro fortalezas
	ret z			;65b4   ; en el espacio no hay suelo
	call sombra_y_muros		;65b5   ; la sombra y los muros
	ld a,(0e00ch)		;65b8   ; 0xE00C: la fase, un bit por fase
	bit 5,a		;65bb   ; la tercera fortaleza
	jr z,choques_objetos		;65bd
	ld a,(0e000h)		;65bf   ; 0xE000: el estado: 1 ronda acabada, 2 muerta, 3 ha salido, 4 quietos, 5 se va, 6 hay partida, 7 fin
	bit 5,a		;65c2   ; y ya se va: el edificio rojo
	call nz,edificio_rojo		;65c4
choques_objetos:
	jp objetos_y_nave		;65c7   ; los objetos
sombra_y_muros:
	ld iy,0e050h		;65ca   ; la sombra
	ld a,(iy+000h)		;65ce   ; su Y
	ld (0e14eh),a		;65d1   ; 0xE14E: la Y desde la que se mira el suelo
	call punto_de_la_sombra		;65d4   ; tres puntos de la sombra, uno por vuelta
	call toca_muro		;65d7   ; hay muro debajo?
	jr nc,sombra_en_el_suelo		;65da
	ld (iy+003h),000h		;65dc   ; la sombra desaparece dentro del muro
	jr sombra_en_el_canto		;65e0
sombra_en_el_suelo:
	ld (iy+003h),001h		;65e2   ; y si no, negra
	jr sombra_otro_punto		;65e6
sombra_en_el_canto:
	call punto_de_la_sombra		;65e8
	call toca_canto		;65eb   ; justo en el canto de arriba?
	jr nc,sombra_otro_punto		;65ee
	xor a			;65f0
	ld (0e16eh),a		;65f1   ; 0xE16E: punto de la sombra que se mira
	jr nave_y_muros		;65f4
sombra_otro_punto:
	ld hl,0e16eh		;65f6   ; 0xE16E: punto de la sombra que se mira
	inc (hl)			;65f9
	ld a,(hl)			;65fa
	cp 003h		;65fb   ; los tres
	jr nz,sombra_y_muros		;65fd
	ld (hl),000h		;65ff
	jr disparos_y_muros		;6601
nave_y_muros:
	ld iy,0e030h		;6603   ; la ficha de la nave
	ld a,(iy+000h)		;6607   ; su Y
	ld (0e14eh),a		;660a   ; 0xE14E: la Y desde la que se mira el suelo
	ld de,00708h		;660d   ; el morro de la nave
	call toca_muro_de_frente		;6610   ; hay muro?
	jr nc,disparos_y_muros		;6613
	ld (iy+00ah),002h		;6615   ; se ha estrellado
	jr disparos_y_muros		;6619
disparos_y_muros:
	xor a			;661b
	ld (0e16eh),a		;661c   ; 0xE16E: punto de la sombra que se mira
	ld iy,0e060h		;661f   ; los cuatro disparos de la nave
	ld b,004h		;6623   ; los cuatro disparos
disparo_y_muro:
	push bc			;6625
	di			;6626
	ld a,030h		;6627   ; donde estaria su sombra
	sub (iy+005h)		;6629   ; cuanto ha bajado
	add a,(iy+000h)		;662c   ; la Y
	ld (0e14eh),a		;662f   ; 0xE14E: la Y desde la que se mira el suelo
	ld de,00905h		;6632
	call toca_muro_disparo		;6635
	jr nc,disparo_y_muro_otro		;6638
	ld a,(iy+000h)		;663a   ; y donde esta el
	ld (0e14eh),a		;663d   ; 0xE14E: la Y desde la que se mira el suelo
	ld de,0050bh		;6640
	call toca_muro_disparo		;6643
	jr c,disparo_en_el_muro		;6646
	call punto_del_disparo		;6648   ; otro punto, segun el trozo
	call toca_muro_disparo		;664b
	jr nc,disparo_y_muro_otro		;664e
disparo_en_el_muro:
	ld (iy+00ah),008h		;6650   ; se gasta
disparo_y_muro_otro:
	call ficha_siguiente		;6654
	ei			;6657
	pop bc			;6658
	djnz disparo_y_muro		;6659
	ret			;665b
punto_de_la_sombra:
	ld de,00609h		;665c
	ld a,(0e16eh)		;665f   ; 0xE16E: punto de la sombra que se mira
	or a			;6662
	ret z			;6663   ; el primero
	ld de,00a08h		;6664   ; el segundo
	dec a			;6667
	ret z			;6668
	ld de,00707h		;6669   ; el tercero
	ret			;666c
punto_del_disparo:
	ld de,00708h		;666d
	ld a,(0e144h)		;6670   ; 0xE144: el trozo de abajo
	cp 005h		;6673   ; en el trozo 5, el muro es mas alto
	jr z,punto_del_disparo_5		;6675
	ld a,(0e145h)		;6677   ; 0xE145: el trozo de arriba
	cp 005h		;667a
	ret nz			;667c
punto_del_disparo_5:
	ld de,00905h		;667d
	ret			;6680
toca_canto:
	ld hl,066dch		;6681
	ld b,003h		;6684   ; dd, de y e1
	jr toca		;6686
toca_objeto:
	ld hl,066e3h		;6688
	ld b,010h		;668b   ; los dieciseis caracteres de cañones y depositos
	jr toca		;668d
toca_muro_de_frente:
	ld hl,066dch		;668f
	ld b,007h		;6692
	jr toca		;6694
toca_muro:
	ld hl,066dch		;6696
	ld b,020h		;6699   ; 32: los siete de muro, los objetos y lo que sigue
	jr toca		;669b
toca_muro_disparo:
	ld hl,066d9h		;669d
	ld b,00ah		;66a0
toca:		; Acarreo: el caracter que hay a (D, E) puntos de la ficha IY esta entre los B de la lista HL. La Y sale de 0xE14E
	ld a,(iy+00fh)		;66a2   ; existe?
	or a			;66a5
	ret z			;66a6   ; no existe
	ld a,(iy+00ah)		;66a7   ; como estalla
	or a			;66aa
	ret nz			;66ab   ; esta estallando
	push hl			;66ac
	push bc			;66ad
	ld a,(iy+001h)		;66ae   ; la X, mas lo que diga E
	add a,e			;66b1   ; la X del punto
	rrca			;66b2   ; de puntos a casillas
	rrca			;66b3
	rrca			;66b4
	and 01fh		;66b5
	ld e,a			;66b7
	ld a,(0e14eh)		;66b8   ; 0xE14E: la Y desde la que se mira el suelo
	add a,d			;66bb   ; la fila
	and 0f8h		;66bc
	ld l,a			;66be
	ld h,000h		;66bf
	ld d,h			;66c1
	add hl,hl			;66c2   ; por 32
	add hl,hl			;66c3
	add hl,de			;66c4   ; fila por 32, mas columna
	ld de,03800h		;66c5   ; la tabla de nombres
	add hl,de			;66c8   ; la direccion
	ex de,hl			;66c9
	call lee_vram		;66ca   ; que hay ahi
	pop bc			;66cd
	pop hl			;66ce
toca_busca:
	cp (hl)			;66cf   ; es este?
	jr z,toca_si		;66d0
	inc hl			;66d2
	djnz toca_busca		;66d3
	xor a			;66d5
	ret			;66d6
toca_si:
	scf			;66d7
	ret			;66d8

; ----------------------------------------------------------------------
; DATOS l_muro_disparo: Caracteres de muro: los diez que paran un disparo.
;   Desde el cuarto, los siete que paran la nave
;   0x66d9..0x66e3  (10 bytes)
DATA_l_muro_disparo:
	defb 0dfh,0e0h,0d9h,0ddh,0deh,0e1h,0e5h,0dfh,0e2h,0e3h	; 66d9  ..........

; ----------------------------------------------------------------------
; DATOS l_objetos: Depositos (A7 a AA), cañones de frente (AB a AE) y de lado
;   (FC a FF y 5C a 5F); detras, mas caracteres de muro
;   0x66e3..0x66fc  (25 bytes)
DATA_l_objetos:
	defb 0a7h,0a8h,0a9h,0aah,0abh,0ach,0adh,0aeh,0fch,0fdh,0feh,0ffh,05ch,05dh,05eh,05fh	; 66e3  ............\]^_
	defb 0e3h,0d9h,0dah,0e2h,0e4h,0e5h,0e0h,0dbh,0dbh	; 66f3  .........

; ======================================================================
; CODIGO 0x66fc..0x67d8  (220 bytes)
; ======================================================================


objetos_y_nave:
	di			;66fc
	ld iy,0e030h		;66fd   ; la nave, en tres puntos
	ld de,00509h		;6701
	ld a,(iy+000h)		;6704   ; su Y
	ld (0e14eh),a		;6707   ; 0xE14E: la Y desde la que se mira el suelo
	call toca_objeto		;670a
	jr c,nave_en_objeto		;670d
	ld de,00a0ah		;670f   ; el centro
	call toca_objeto		;6712
	jr c,nave_en_objeto		;6715
	ld de,00505h		;6717   ; y otro mas
	call toca_objeto		;671a
	jr nc,objetos_y_disparos		;671d
nave_en_objeto:
	call nave_choca_baja		;671f   ; ha tocado uno
objetos_y_disparos:
	ei			;6722
	ld iy,0e060h		;6723   ; los cuatro disparos, en cinco puntos cada uno
	ld b,004h		;6727
	di			;6729
disparo_en_objeto:
	push bc			;672a
	ld a,(iy+000h)		;672b   ; su Y
	ld (0e14eh),a		;672e   ; 0xE14E: la Y desde la que se mira el suelo
	ld de,0030ch		;6731   ; cinco puntos: en un cuadro el disparo avanza cuatro y no puede saltarse nada
	call toca_objeto		;6734
	jr c,disparo_da_en_objeto		;6737
	ld de,00807h		;6739
	call toca_objeto		;673c
	jr c,disparo_da_en_objeto		;673f
	ld de,00c03h		;6741
	call toca_objeto		;6744
	jr c,disparo_da_en_objeto		;6747
	ld de,00404h		;6749
	call toca_objeto		;674c
	jr c,disparo_da_en_objeto		;674f
	ld de,00b0bh		;6751
	call toca_objeto		;6754
	jr nc,disparo_en_silo		;6757
disparo_da_en_objeto:
	call destruye_objeto		;6759
disparo_en_silo:
	call disparo_en_la_puerta		;675c   ; y los silos
	pop bc			;675f
	call ficha_siguiente		;6760
	djnz disparo_en_objeto		;6763
	ei			;6765
	ret			;6766
nave_choca_baja:
	ld a,(iy+005h)		;6767   ; cuanto ha bajado
	cp 02ah		;676a   ; solo si vuela a ras de suelo: 42 o mas de 48
	ret c			;676c
	ld (iy+00ah),002h		;676d   ; estado 02: la nave estalla
	ret			;6771
destruye_objeto:		; HL, el sitio del caracter en la lista
	ld a,(iy+005h)		;6772   ; cuanto ha bajado
	cp 028h		;6775   ; el disparo va alto
	ret c			;6777
	push hl			;6778
	call era_deposito		;6779   ; si era un deposito, combustible
	pop hl			;677c
	ld a,(hl)			;677d   ; que esquina del objeto es?
	and 0f0h		;677e
	cp 050h		;6780
	jr z,esquina_5c		;6782   ; cañon de lado que mira a la derecha
	cp 0f0h		;6784
	jr z,esquina_fc		;6786   ; y el que mira a la izquierda
	ld a,(hl)			;6788
	cp 0abh		;6789
	jr nc,esquina_ab		;678b   ; cañon de frente
	sub 0a7h		;678d   ; deposito
	ld hl,067d8h		;678f
	jr esquina		;6792
esquina_5c:
	ld a,(hl)			;6794   ; 5C a 5F
	sub 05ch		;6795   ; su numero, de 0 a 3
	ld hl,067dch		;6797
	jr esquina		;679a
esquina_fc:
	ld a,(hl)			;679c   ; FC a FF
	sub 0fch		;679d   ; su numero, de 0 a 3
	ld hl,067dch		;679f
	jr esquina		;67a2
esquina_ab:
	sub 0abh		;67a4   ; AB a AE
	ld hl,067d8h		;67a6
esquina:
	ld c,a			;67a9
	ld b,000h		;67aa
	add hl,bc			;67ac
	ld c,(hl)			;67ad   ; lo que hay que restar para ir a la de arriba a la izquierda
	xor a			;67ae
	ex de,hl			;67af
	sbc hl,bc		;67b0
	ex de,hl			;67b2
	ld hl,0e150h		;67b3   ; un crater libre
	ld b,00ah		;67b6
crater_busca:
	ld a,(hl)			;67b8   ; libre?
	or a			;67b9
	jr z,crater_nuevo		;67ba
	inc hl			;67bc
	inc hl			;67bd
	inc hl			;67be
	djnz crater_busca		;67bf
	ret			;67c1   ; no queda: no pasa nada, ni puntos
crater_nuevo:
	push hl			;67c2
	push de			;67c3
	ld c,000h		;67c4   ; 150 puntos, sea lo que sea
	call suma_puntos		;67c6   ; suma
	pop de			;67c9
	pop hl			;67ca
	ld (hl),001h		;67cb   ; usado, y donde
	inc hl			;67cd   ; su direccion en la pantalla
	ld (hl),e			;67ce
	inc hl			;67cf
	ld (hl),d			;67d0
	ld (iy+00ah),008h		;67d1   ; el disparo se gasta
	jp pinta_crater		;67d5   ; el crater, a la pantalla

; ----------------------------------------------------------------------
; DATOS esquinas: Cuatro bytes por clase: casillas hasta la esquina
;   0x67d8..0x67e0  (8 bytes)
DATA_esquinas:
	defb 000h,001h,020h,021h	; 67d8
	defb 000h,020h,001h,021h	; 67dc

; ----------------------------------------------------------------------
; DATOS t_crater: Los cuatro caracteres del crater
;   0x67e0..0x67e4  (4 bytes)
DATA_t_crater:
	defb 089h,08bh,08ah,08ch	; 67e0

; ======================================================================
; CODIGO 0x67e4..0x67ff  (27 bytes)
; ======================================================================


era_deposito:
	ld a,(hl)			;67e4
	ld hl,067ffh		;67e5   ; los cuatro caracteres del deposito
	ld b,004h		;67e8
era_deposito_mira:
	cp (hl)			;67ea
	jr z,mas_combustible		;67eb
	inc hl			;67ed
	djnz era_deposito_mira		;67ee
	ret			;67f0
mas_combustible:		; Dos puntos mas, hasta 16
	ld hl,0e176h		;67f1   ; 0xE176: el combustible, de 0 a 16
	ld a,002h		;67f4   ; dos
	add a,(hl)			;67f6
	cp 010h		;67f7   ; lleno
	jr c,mas_combustible_pone		;67f9
	ld a,010h		;67fb   ; no caben mas de 16
mas_combustible_pone:
	ld (hl),a			;67fd
	ret			;67fe

; ----------------------------------------------------------------------
; DATOS l_deposito
;   0x67ff..0x6803  (4 bytes)
DATA_l_deposito:
	defb 0a7h,0a8h,0a9h,0aah	; 67ff

; ======================================================================
; CODIGO 0x6803..0x6894  (145 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== EL EDIFICIO ROJO =====
; ----------------------------------------------------------------------
edificio_rojo:		; Al irse de la tercera fortaleza hay que pasar por la puerta: la nave y los disparos
	ld iy,0e030h		;6803   ; la ficha de la nave
	ld a,(iy+00ah)		;6807   ; como estalla
	or a			;680a
	ret nz			;680b
	ld a,(iy+003h)		;680c   ; la nave se ve?
	or a			;680f
	ret z			;6810   ; ya esta dentro
	call edificio_ficha		;6811
	ld iy,0e060h		;6814   ; los cuatro disparos de la nave
	ld b,004h		;6818
edificio_disparo:
	push bc			;681a
	ld a,(iy+00fh)		;681b   ; existe?
	or a			;681e
	jr z,edificio_disparo_otro		;681f
	call edificio_ficha		;6821
edificio_disparo_otro:
	call ficha_siguiente		;6824
	pop bc			;6827
	djnz edificio_disparo		;6828
	ret			;682a
edificio_ficha:
	ld a,(iy+00ah)		;682b   ; como estalla
	or a			;682e
	ret nz			;682f
	ld a,(iy+003h)		;6830   ; su color
	or a			;6833
	ret z			;6834
	ld a,(iy+008h)		;6835   ; ya se sabe si pasa
	or a			;6838
	jr nz,edificio_entra		;6839
	ld a,(iy+009h)		;683b   ; su recorrido
	cp 038h		;683e   ; 56 pasos: esta en la fachada
	ret c			;6840
	ld hl,06894h		;6841   ; es pared?
	ld b,017h		;6844   ; los caracteres de la pared
	ld a,(iy+000h)		;6846   ; su Y
	ld (0e14eh),a		;6849   ; 0xE14E: la Y desde la que se mira el suelo
	ld de,0040ch		;684c
	call toca		;684f
	jr nc,edificio_pasa		;6852   ; no: por la puerta
	ld a,(iy+002h)		;6854   ; su dibujo
	cp 01ch		;6857   ; un disparo
	jr z,edificio_gasta		;6859
	ld (iy+00ah),002h		;685b   ; la nave, contra la pared
	ld (iy+008h),001h		;685f   ; lo que falta
	ret			;6863
edificio_gasta:
	ld (iy+00ah),008h		;6864   ; el disparo se queda en la pared
	ld (iy+008h),001h		;6868   ; lo que falta
	ret			;686c
edificio_pasa:
	ld (iy+008h),002h		;686d   ; 2: esta pasando
	ret			;6871
edificio_entra:
	cp 001h		;6872
	ret z			;6874   ; 1: se ha estrellado
	ld a,(iy+009h)		;6875   ; su recorrido
	cp 03ch		;6878   ; cuatro pasos mas
	ret c			;687a
	ld a,(iy+002h)		;687b   ; su dibujo
	cp 01ch		;687e
	jr z,edificio_disparo_dentro		;6880
	ld (iy+003h),000h		;6882   ; dentro: ya no se ven el cuerpo, las partes rojas ni la sombra
	ld (iy+013h),000h		;6886   ; el color de su segunda ficha
	ld (iy+023h),000h		;688a   ; el color de la tercera
	ret			;688e
edificio_disparo_dentro:
	ld (iy+003h),000h		;688f   ; color 0, transparente: no se ve
	ret			;6893

; ----------------------------------------------------------------------
; DATOS l_pared: Los 22 caracteres de la fachada. El programa mira 23: el
;   ultimo es el primer byte de la rutina siguiente (3A)
;   0x6894..0x68aa  (22 bytes)
DATA_l_pared:
	defb 094h,095h,099h,0b3h,09eh,09fh,0f6h,0a4h,097h,098h,09ch,09dh,0a2h,096h,09ah,09bh,0afh,0b0h,0b1h,091h,092h,090h	; 6894  ......................

; ======================================================================
; CODIGO 0x68aa..0x68c7  (29 bytes)
; ======================================================================


disparo_en_la_puerta:		; Los disparos contra el marco de la puerta, solo en la tercera fortaleza
	ld a,(0e00ch)		;68aa   ; 0xE00C: la fase, un bit por fase
	bit 5,a		;68ad   ; bit 5: tercera fortaleza, la de la puerta?
	ret z			;68af
	ld a,(0e000h)		;68b0   ; 0xE000: el estado: 1 ronda acabada, 2 muerta, 3 ha salido, 4 quietos, 5 se va, 6 hay partida, 7 fin
	bit 5,a		;68b3   ; bit 5: la nave se va?
	ret nz			;68b5
	ld de,0050ah		;68b6
	ld b,002h		;68b9   ; dos caracteres
	ld hl,068c7h		;68bb   ; el marco
	call toca		;68be
	ret nc			;68c1
	ld (iy+00ah),008h		;68c2   ; estado 08: el disparo se gasta
	ret			;68c6

; ----------------------------------------------------------------------
; DATOS l_marco: 95 y 90
;   0x68c7..0x68c9  (2 bytes)
DATA_l_marco:
	defb 095h,090h	; 68c7

; ======================================================================
; CODIGO 0x68c9..0x68ef  (38 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LAS EXPLOSIONES =====
; ----------------------------------------------------------------------
explosiones:		; Las 17 fichas, por lo que diga su estado (+0A)
	ld b,011h		;68c9   ; diecisiete
	ld iy,0e010h		;68cb   ; las dos fichas de trampas, o el satelite
explosiones_una:
	push bc			;68cf
	push iy		;68d0
	ld a,(iy+00ah)		;68d2   ; como estalla
	or a			;68d5   ; cero: entera
	call nz,explosion		;68d6
	pop iy		;68d9
	call ficha_siguiente		;68db
	pop bc			;68de
	djnz explosiones_una		;68df
	ret			;68e1
explosion:
	add a,a			;68e2
	ld e,a			;68e3
	ld d,000h		;68e4
	ld hl,l68edh		;68e6   ; dos bytes antes de la tabla: el estado cero no se pide
	add hl,de			;68e9
	ld e,(hl)			;68ea
	inc hl			;68eb
	ld d,(hl)			;68ec
L_68ED:
	ex de,hl			;68ed
	jp (hl)			;68ee   ; a la rutina de su estado

; ----------------------------------------------------------------------
; DATOS t_estados: Treinta y dos rutinas, para los estados 1 a 32. Solo se
;   usan 2, 8, 15, 16, 17 y 1B; las demas son un `ret`
;   0x68ef..0x692f  (64 bytes)
DATA_t_estados:
	defw 0692fh,06930h,069c6h,069c6h,069c6h,069c6h,069c6h,069c7h	; 68ef
	defw 069e9h,069e9h,069e9h,069e9h,069e9h,069e9h,069e9h,069e9h	; 68ff
	defw 069e9h,069e9h,069e9h,069e9h,069eah,069eah,06a3dh,06ad5h	; 690f
	defw 06ad5h,06ad5h,06ad6h,06af6h,06af6h,06af6h,06af6h,06af6h	; 691f

; ======================================================================
; CODIGO 0x692f..0x6b1a  (491 bytes)
; ======================================================================


estado_1:
	ret			;692f
estalla_nave:		; Estado 2
	ld a,(iy+00bh)		;6930   ; la explosion, empezada
	or a			;6933
	jp nz,estalla_nave_sigue		;6934   ; ya ha empezado
	ld hl,0e008h		;6937   ; 0xE008: los avisos: 0 pintando, 2 titulo, 3 congelado, 5 demostracion, 7 robot
	bit 5,(hl)		;693a   ; en la demostracion, sin mas
	jr nz,estalla_nave_empieza		;693c
	set 3,(hl)		;693e   ; bit 3: congela la partida...
	ld hl,0e182h		;6940   ; 0xE182: cuadros congelados
	inc (hl)			;6943
	ld a,(hl)			;6944
	cp 002h		;6945   ; ...dos cuadros
	ret nz			;6947   ; otro cuadro parado
	ld (hl),000h		;6948
	ld hl,0e008h		;694a   ; 0xE008: los avisos: 0 pintando, 2 titulo, 3 congelado, 5 demostracion, 7 robot
	res 3,(hl)		;694d   ; y la suelta
estalla_nave_empieza:
	ld (iy+00bh),001h		;694f   ; la explosion, empezada
	ld (iy+00ch),00bh		;6953   ; once cuadros por dibujo
	ld (iy+00dh),00bh		;6957   ; y con lo que se recarga
	ld (iy+00eh),007h		;695b   ; siete dibujos
	ld (iy+002h),0b4h		;695f   ; dibujo B4
	ld hl,0e000h		;6963   ; bit 2: nave perdida
	set 2,(hl)		;6966   ; bit 2: nave perdida
	ld a,(0e176h)		;6968   ; 0xE176: el combustible, de 0 a 16
	cp 001h		;696b   ; si ha caido por falta de combustible
	jr nz,estalla_nave_ruido		;696d
	ld de,038a2h		;696f   ; borra el medio punto que quedaba
	call 0e60eh		;6972   ; ahi se va a escribir
	push bc			;6975
	ld a,(00006h)		;6976   ; el puerto de datos del VDP
	ld c,a			;6979
	ld a,020h		;697a   ; un hueco
	out (c),a		;697c
	pop bc			;697e
estalla_nave_ruido:
	ld b,085h		;697f   ; el ruido
	ld a,(0e008h)		;6981   ; 0xE008: los avisos: 0 pintando, 2 titulo, 3 congelado, 5 demostracion, 7 robot
	bit 5,a		;6984   ; bit 5: demostracion?
	jr z,estalla_nave_pide		;6986
	ld b,082h		;6988   ; en la demostracion, silencio
estalla_nave_pide:
	ld a,b			;698a
	ld (0e7b0h),a		;698b   ; 0xE7B0: se pide un sonido
	ld iy,0e0a0h		;698e   ; los enemigos en pantalla no cuentan: volveran a salir
	ld b,003h		;6992
	ld hl,0e13ah		;6994   ; 0xE13A: enemigos que han salido en la fase
estalla_nave_enemigos:
	ld a,(iy+00fh)		;6997   ; existe?
	or a			;699a
	jr z,estalla_nave_enemigos_otro		;699b
	dec (hl)			;699d
estalla_nave_enemigos_otro:
	call ficha_siguiente		;699e
	djnz estalla_nave_enemigos		;69a1
	call borra_fichas		;69a3   ; todo lo demas, fuera
	ld hl,05145h		;69a6   ; y el terreno, en negro
estalla_nave_terreno:
	call sitio		;69a9
	ret z			;69ac
	ld c,b			;69ad
	ld b,000h		;69ae
	push hl			;69b0
	xor a			;69b1
	call 0e63bh		;69b2   ; en negro
	pop hl			;69b5
	jp estalla_nave_terreno		;69b6   ; otra tira
estalla_nave_sigue:
	ld a,r		;69b9
	and 00fh		;69bb   ; de color al azar
	ld (iy+003h),a		;69bd   ; el color
	ld hl,06b1ah		;69c0
	jp dibujo_siguiente		;69c3   ; y su dibujo
estados_3_a_7:
	ret			;69c6
estalla_disparo:		; Estado 8
	ld a,(iy+00bh)		;69c7   ; la explosion, empezada
	or a			;69ca
	jr nz,estalla_disparo_sigue		;69cb
	ld (iy+00bh),001h		;69cd   ; un cuadro y se va
	ld (iy+00ch),001h		;69d1   ; la cuenta
	ld (iy+00dh),001h		;69d5   ; y con lo que se recarga
	ld (iy+00eh),001h		;69d9   ; los pasos que quedan
	ld a,086h		;69dd   ; su ruido
	ld (0e7b0h),a		;69df   ; suena: una explosion
	ret			;69e2
estalla_disparo_sigue:
	ld hl,06b24h		;69e3
	jp dibujo_siguiente		;69e6
estados_9_a_20:
	ret			;69e9
estalla_enemigo:		; Estados 15 y 16
	ld a,a			;69ea
	ld a,(iy+00bh)		;69eb   ; la explosion, empezada
	or a			;69ee
	jr nz,estalla_enemigo_sigue		;69ef
	ld (iy+00bh),001h		;69f1   ; siete cuadros por dibujo, tres dibujos
	ld (iy+00ch),007h		;69f5   ; la cuenta
	ld (iy+00dh),007h		;69f9   ; y con lo que se recarga
	ld (iy+00eh),003h		;69fd   ; los pasos que quedan
	ld c,002h		;6a01   ; 200 puntos
	ld a,(iy+002h)		;6a03   ; el satelite
	cp 0a8h		;6a06
	jr nz,estalla_enemigo_puntos		;6a08
	call mas_combustible		;6a0a   ; llena dos puntos de combustible
	ld c,001h		;6a0d   ; y vale 1.000
estalla_enemigo_puntos:
	call suma_puntos		;6a0f
	ld a,(iy+002h)		;6a12   ; el misil
	cp 090h		;6a15
	jr nz,estalla_enemigo_ruido		;6a17
	ld iy,0e110h		;6a19   ; su segunda mitad, fuera
	call borra_ficha		;6a1d
	ld a,090h		;6a20   ; y otro ruido
	ld (0e7b0h),a		;6a22   ; suena: el misil, derribado
	jr estalla_enemigo_cuenta		;6a25
estalla_enemigo_ruido:
	ld a,086h		;6a27
	ld (0e7b0h),a		;6a29   ; suena: una explosion
estalla_enemigo_cuenta:
	ld a,(0e00ch)		;6a2c   ; 0xE00C: la fase, un bit por fase
	and 014h		;6a2f   ; las dos fases del espacio
	ret z			;6a31   ; en el espacio...
	ld hl,0e13bh		;6a32   ; ...uno menos para el satelite
	inc (hl)			;6a35
	ret			;6a36
estalla_enemigo_sigue:
	ld hl,06b25h		;6a37
	jp dibujo_siguiente		;6a3a
estalla_robot:		; Estado 17
	ld ix,0e0b0h		;6a3d   ; el segundo trozo lleva la cuenta
	ld a,(ix+00bh)		;6a41   ; la explosion, empezada
	or a			;6a44
	jr nz,estalla_robot_colores		;6a45
	ld (ix+00bh),001h		;6a47   ; la explosion, empezada
	ld (ix+007h),020h		;6a4b   ; 32 cuadros de colores
	ld (ix+00ch),020h		;6a4f   ; la cuenta
	ld (ix+00dh),020h		;6a53   ; y con lo que se recarga
	ld a,087h		;6a57   ; su ruido
	ld (0e7b0h),a		;6a59   ; suena: el robot
	ld c,001h		;6a5c   ; 1.000 puntos
	call suma_puntos		;6a5e
	ld iy,0e100h		;6a61   ; si el misil aun va suelto y buscando...
	bit 1,(iy+004h)		;6a65
	ret z			;6a69
	bit 2,(iy+004h)		;6a6a
	ret z			;6a6e
	call borra_ficha		;6a6f   ; ...fuera
	ret			;6a72
estalla_robot_colores:
	ld a,(ix+007h)		;6a73   ; el rumbo o el ritmo
	or a			;6a76
	jr z,estalla_robot_nube		;6a77
	dec (ix+007h)		;6a79   ; uno menos: el rumbo o el ritmo
	ld a,r		;6a7c
	and 00fh		;6a7e   ; todos los trozos, del mismo color
	ld b,006h		;6a80
estalla_robot_color:
	ld (iy+003h),a		;6a82   ; el color
	call ficha_siguiente		;6a85
	djnz estalla_robot_color		;6a88
	ret			;6a8a
estalla_robot_nube:
	push iy		;6a8b
	ld b,006h		;6a8d
	ld a,r		;6a8f
	and 00fh		;6a91
estalla_robot_nube_color:
	ld (iy+003h),a		;6a93   ; el color
	call ficha_siguiente		;6a96
	djnz estalla_robot_nube_color		;6a99
	pop iy		;6a9b
	ld a,(ix+00eh)		;6a9d   ; los pasos que quedan
	or a			;6aa0
	jr nz,estalla_robot_fin		;6aa1
	dec (ix+00ch)		;6aa3   ; uno menos: la cuenta
	ret nz			;6aa6   ; otros 32
	ld a,(ix+00dh)		;6aa7   ; y con lo que se recarga
	ld (ix+00ch),a		;6aaa   ; la cuenta
	ld b,006h		;6aad
	ld a,0b8h		;6aaf   ; la nube, B8, en los seis
estalla_robot_nube_pone:
	ld (iy+002h),a		;6ab1   ; el dibujo
	call ficha_siguiente		;6ab4
	djnz estalla_robot_nube_pone		;6ab7
	ld (ix+00eh),001h		;6ab9   ; los pasos que quedan
	ret			;6abd
estalla_robot_fin:
	ld b,006h		;6abe
estalla_robot_fin_trozo:
	push bc			;6ac0
	call borra_ficha		;6ac1   ; fuera
	call ficha_siguiente		;6ac4
	pop bc			;6ac7
	djnz estalla_robot_fin_trozo		;6ac8
	ld hl,0e000h		;6aca   ; 0xE000: el estado: 1 ronda acabada, 2 muerta, 3 ha salido, 4 quietos, 5 se va, 6 hay partida, 7 fin
	set 5,(hl)		;6acd   ; la nave se va
	ld a,08fh		;6acf   ; la musica de la ronda
	ld (0e7b0h),a		;6ad1   ; suena: la musica de la ronda
	ret			;6ad4
estados_24_a_26:
	ret			;6ad5
estalla_cohete:		; Estado 1B: ha subido hasta arriba sin dar a nadie. Sin puntos ni ruido
	ld a,(iy+00bh)		;6ad6   ; la explosion, empezada
	or a			;6ad9
	jr nz,estalla_cohete_sigue		;6ada
	ld (iy+00bh),001h		;6adc   ; la explosion, empezada
	ld (iy+00ch),007h		;6ae0   ; la cuenta
	ld (iy+00dh),007h		;6ae4   ; y con lo que se recarga
	ld (iy+00eh),003h		;6ae8   ; los pasos que quedan
	ld (iy+003h),00fh		;6aec   ; color 15, blanco
	ret			;6af0
estalla_cohete_sigue:
	ld hl,06b25h		;6af1
	jr dibujo_siguiente		;6af4
estados_28_a_32:
	ret			;6af6
dibujo_siguiente:		; El dibujo siguiente de la lista HL, contada al reves; al acabar, borra la ficha
	dec (iy+00ch)		;6af7   ; uno menos: la cuenta
	ld a,(iy+00ch)		;6afa   ; la cuenta
	or a			;6afd
	ret nz			;6afe   ; aun no toca
	ld a,(iy+00dh)		;6aff   ; y con lo que se recarga
	ld (iy+00ch),a		;6b02   ; la cuenta
	ld a,(iy+00eh)		;6b05   ; los pasos que quedan
	or a			;6b08   ; era el ultimo
	jp z,borra_ficha		;6b09
	dec (iy+00eh)		;6b0c   ; uno menos: los pasos que quedan
	ld e,(iy+00eh)		;6b0f   ; los pasos que quedan
	ld d,000h		;6b12
	add hl,de			;6b14
	ld a,(hl)			;6b15   ; el dibujo
	ld (iy+002h),a		;6b16   ; el nuevo dibujo
	ret			;6b19

; ----------------------------------------------------------------------
; DATOS d_nave: Los siete dibujos de la nave, del ultimo al primero
;   0x6b1a..0x6b21  (7 bytes)
DATA_d_nave:
	defb 0d8h,0b4h,0b8h,0bch,0b8h,0b4h,0d8h	; 6b1a

; ----------------------------------------------------------------------
; DATOS resto_dibujos: 20, 1C, 20: ninguna instruccion apunta aqui
;   0x6b21..0x6b24  (3 bytes)
DATA_resto_dibujos:
	defb 020h,01ch,020h	; 6b21

; ----------------------------------------------------------------------
; DATOS d_disparo
;   0x6b24..0x6b25  (1 bytes)
DATA_d_disparo:
	defb 0ach	; 6b24

; ----------------------------------------------------------------------
; DATOS d_enemigo: Tres dibujos: B0, AC y B0
;   0x6b25..0x6b28  (3 bytes)
DATA_d_enemigo:
	defb 0b0h,0ach,0b0h	; 6b25

; ======================================================================
; CODIGO 0x6b28..0x6bbc  (148 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LA DIFICULTAD =====
; ----------------------------------------------------------------------
se_atreve:		; Sin acarreo: dispara. Decide todos los disparos del enemigo segun la ronda
	call azar		;6b28
	and 00fh		;6b2b   ; de 0 a 15
	ld b,a			;6b2d
	ld a,(0e007h)		;6b2e   ; 0xE007: la ronda
	cp 002h		;6b31   ; ronda 1
	jr c,ronda_1		;6b33
	cp 004h		;6b35   ; rondas 2 y 3
	jr c,rondas_2_y_3		;6b37
	cp 007h		;6b39   ; rondas 4 a 6
	jr c,rondas_4_a_6		;6b3b
se_atreve_si:		; Desde la ronda 7, siempre
	xor a			;6b3d
	ret			;6b3e
ronda_1:
	ld a,b			;6b3f
	cp 005h		;6b40   ; cinco de cada dieciseis
	jr c,se_atreve_si		;6b42   ; dispara
	scf			;6b44   ; no dispara
	ret			;6b45
rondas_2_y_3:
	ld a,b			;6b46
	cp 007h		;6b47   ; siete
	jr c,se_atreve_si		;6b49   ; dispara
	scf			;6b4b   ; no
	ret			;6b4c
rondas_4_a_6:
	ld a,b			;6b4d
	cp 009h		;6b4e   ; nueve
	jr c,se_atreve_si		;6b50   ; dispara
	scf			;6b52   ; no
	ret			;6b53
mas_dificil:		; Al empezar cada ronda
	ld a,(0e173h)		;6b54   ; 0xE173: vueltas por punto en la fortaleza
	cp 050h		;6b57   ; hasta que baja de 80
	jr c,mas_dificil_robot		;6b59   ; ya no baja mas
	sub 008h		;6b5b   ; la fortaleza gasta combustible ocho vueltas antes
	ld (0e173h),a		;6b5d   ; 0xE173: vueltas por punto en la fortaleza
mas_dificil_robot:
	ld a,(0e175h)		;6b60   ; 0xE175: vueltas por paso del robot
	cp 010h		;6b63   ; hasta 16
	jr z,mas_dificil_terreno		;6b65
	dec a			;6b67   ; el robot, una vuelta mas rapido
	ld (0e175h),a		;6b68   ; 0xE175: vueltas por paso del robot
mas_dificil_terreno:
	ld a,(0e007h)		;6b6b   ; 0xE007: la ronda
	cp 00ah		;6b6e   ; de la ronda 10...
	ret c			;6b70
	cp 010h		;6b71   ; ...a la 15
	ret nc			;6b73
	ld hl,0e134h		;6b74   ; el terreno, dos vueltas mas rapido. Pero 0x45C9 vuelve a poner 18 antes de que se use: no tiene efecto
	dec (hl)			;6b77
	dec (hl)			;6b78
	ret			;6b79

; ----------------------------------------------------------------------
; ===== LOS PUNTOS =====
; ----------------------------------------------------------------------
suma_puntos:		; C: 0, 150; 1, 1.000; 2, 200
	ld a,(0e008h)		;6b7a   ; 0xE008: los avisos: 0 pintando, 2 titulo, 3 congelado, 5 demostracion, 7 robot
	bit 5,a		;6b7d   ; bit 5: demostracion?
	ret nz			;6b7f   ; en la demostracion no se cuentan
	ld b,000h		;6b80
	ld hl,06bbch		;6b82
	ld de,0e004h		;6b85   ; 0xE004: los puntos
	ld a,c			;6b88   ; C por tres
	add a,a			;6b89   ; tres bytes por premio
	add a,c			;6b8a
	ld c,a			;6b8b
	ld b,000h		;6b8c
	add hl,bc			;6b8e
	ld a,(de)			;6b8f   ; las dos cifras de abajo
	add a,(hl)			;6b90
	daa			;6b91   ; en decimal
	ld (de),a			;6b92
	inc hl			;6b93
	inc de			;6b94
	ld a,(de)			;6b95   ; las del medio
	adc a,(hl)			;6b96   ; con lo que lleva
	daa			;6b97
	ld (de),a			;6b98
	inc hl			;6b99
	inc de			;6b9a
	ld a,(de)			;6b9b   ; y las de arriba
	adc a,(hl)			;6b9c
	daa			;6b9d
	ld (de),a			;6b9e
	ld a,(0e17eh)		;6b9f   ; la nave de regalo ya se ha dado
	or a			;6ba2
	ret nz			;6ba3
	ld hl,0e006h		;6ba4   ; las dos cifras de arriba
	ld a,(hl)			;6ba7
	cp 002h		;6ba8   ; 20.000
	ret c			;6baa   ; aun no ha llegado
	ld hl,0e00bh		;6bab   ; 0xE00B: las naves
	inc (hl)			;6bae   ; una nave mas
	ld a,(hl)			;6baf
	cp 005h		;6bb0   ; con mas de cuatro no se pintan
	ret nc			;6bb2
	call pinta_naves		;6bb3   ; una nave mas en la pantalla
	ld a,001h		;6bb6   ; solo una vez por partida
	ld (0e17eh),a		;6bb8   ; 0xE17E: la nave de regalo ya se ha dado
	ret			;6bbb

; ----------------------------------------------------------------------
; DATOS premios: Tres premios de seis cifras, del reves: 150, 1.000 y 200
;   0x6bbc..0x6bc5  (9 bytes)
DATA_premios:
	defb 050h,001h,000h	; 6bbc
	defb 000h,010h,000h	; 6bbf
	defb 000h,002h,000h	; 6bc2

; ======================================================================
; CODIGO 0x6bc5..0x6c71  (172 bytes)
; ======================================================================


pinta_puntos:
	call mira_record		;6bc5   ; el record, si toca
	ld hl,0e006h		;6bc8   ; desde las dos cifras de arriba
	ld de,03863h		;6bcb   ; fila 3
	ld b,006h		;6bce   ; seis cifras
	xor a			;6bd0
	jp pinta_cifras		;6bd1
mira_record:
	ld de,0e004h		;6bd4   ; 0xE004: los puntos
	ld hl,0e001h		;6bd7   ; el record
	ld b,003h		;6bda   ; tres bytes
	and a			;6bdc
mira_record_byte:
	ld a,(de)			;6bdd
	sbc a,(hl)			;6bde   ; menos el record
	inc hl			;6bdf
	inc de			;6be0
	djnz mira_record_byte		;6be1
	ret c			;6be3   ; los puntos son menos
	ld hl,0e004h		;6be4   ; el record es lo que se lleva
	ld de,0e001h		;6be7   ; 0xE001: el record
	ld bc,00003h		;6bea   ; tres bytes
	ldir		;6bed
pinta_record:
	ld hl,0e003h		;6bef
	ld de,03823h		;6bf2   ; fila 1
	ld b,006h		;6bf5   ; seis cifras
	xor a			;6bf7
	jp pinta_cifras		;6bf8
pinta_cifras:		; B cifras desde (HL) hacia atras; con A a cero, sin ceros delante
	ex af,af'			;6bfb
	call 0e60eh		;6bfc   ; ahi se va a escribir
	ex de,hl			;6bff
	srl b		;6c00
	jr nc,cifra_alta		;6c02   ; cuantas son
	inc b			;6c04
	jr cifra_baja		;6c05
cifra_alta:
	ld a,(de)			;6c07   ; la cifra alta del byte
	rrca			;6c08
	rrca			;6c09
	rrca			;6c0a
	rrca			;6c0b
	call cifra		;6c0c
cifra_baja:
	ld a,(de)			;6c0f   ; la baja
	call cifra		;6c10
	dec de			;6c13   ; el byte de antes
	djnz cifra_alta		;6c14
	ex af,af'			;6c16
	ret nz			;6c17
	dec hl			;6c18   ; todo eran ceros: uno solo, al final
	ex de,hl			;6c19
	call 0e60eh		;6c1a   ; ahi se va a escribir
	ex de,hl			;6c1d
	xor a			;6c1e   ; un cero
	jr cifra_escribe		;6c1f
cifra:
	and 00fh		;6c21   ; una cifra
	push bc			;6c23
	ld c,a			;6c24
	ex af,af'			;6c25
	or c			;6c26   ; aun no ha salido ninguna que no sea cero
	pop bc			;6c27
	jr z,cifra_en_blanco		;6c28
	ex af,af'			;6c2a   ; ya no hay que mirar mas ceros
cifra_escribe:
	add a,030h		;6c2b   ; el caracter del cero
	push bc			;6c2d
	ld b,a			;6c2e
	ld a,(00006h)		;6c2f
	ld c,a			;6c32
	out (c),b		;6c33   ; a la pantalla
	pop bc			;6c35
	inc hl			;6c36   ; la casilla siguiente
	ret			;6c37
cifra_en_blanco:
	ex af,af'			;6c38
	push af			;6c39
	push bc			;6c3a
	ld a,(00006h)		;6c3b   ; el puerto de datos del VDP
	ld c,a			;6c3e
	ld a,020h		;6c3f   ; un hueco
	out (c),a		;6c41
	pop bc			;6c43
	inc hl			;6c44
	pop af			;6c45
	ret			;6c46
pinta_ronda:		; A, de 1 a 99, en dos caracteres
	ld b,0ffh		;6c47   ; dividir entre diez, restando
	ld c,00ah		;6c49   ; de diez en diez
pinta_ronda_resta:
	sub c			;6c4b   ; una decena menos
	inc b			;6c4c   ; una decena mas
	jr nc,pinta_ronda_resta		;6c4d
	add a,c			;6c4f   ; lo que ha quedado: las unidades
	ld c,a			;6c50
	ld a,b			;6c51   ; las decenas
	and a			;6c52
	jr nz,pinta_ronda_decenas		;6c53
	ld a,0f0h		;6c55   ; sin decenas, un hueco: F0 + 30 da 20
pinta_ronda_decenas:
	add a,030h		;6c57
	push bc			;6c59
	ld b,a			;6c5a
	ld a,(00006h)		;6c5b
	ld c,a			;6c5e
	out (c),b		;6c5f   ; la primera cifra
	pop bc			;6c61
	push af			;6c62
	pop af			;6c63
	ld a,c			;6c64   ; y las unidades
	add a,030h		;6c65
	push bc			;6c67
	ld b,a			;6c68
	ld a,(00006h)		;6c69
	ld c,a			;6c6c
	out (c),b		;6c6d   ; la segunda
	pop bc			;6c6f
	ret			;6c70

; ----------------------------------------------------------------------
; DATOS letras_y_logotipo: La presentacion, desde el caracter 20: las letras y
;   los trozos del logotipo
;   0x6c71..0x7379  (1800 bytes)
DATA_letras_y_logotipo:
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 6c71  ........
	defb 000h,03ch,07eh,07eh,03ch,018h,000h,018h	; 6c79  .<~~<...
	defb 000h,01bh,01bh,01bh,000h,000h,000h,000h	; 6c81  ........
	defb 000h,000h,014h,03fh,014h,014h,07eh,014h	; 6c89  ...?..~.
	defb 000h,014h,03fh,074h,03eh,017h,07eh,014h	; 6c91  ..?t>.~.
	defb 000h,021h,053h,026h,00ch,01ah,035h,062h	; 6c99  .!S&..5b
	defb 000h,038h,064h,038h,01bh,02ch,04eh,033h	; 6ca1  .8d8.,N3
	defb 000h,020h,040h,060h,070h,020h,000h,000h	; 6ca9  . @`p ..
	defb 000h,018h,030h,060h,060h,060h,030h,018h	; 6cb1  ..0```0.
	defb 000h,00ch,006h,003h,003h,003h,006h,00ch	; 6cb9  ........
	defb 000h,000h,05ah,03ch,018h,03ch,05ah,000h	; 6cc1  ..Z<.<Z.
	defb 000h,000h,018h,018h,07eh,018h,018h,000h	; 6cc9  ....~...
	defb 000h,000h,000h,000h,018h,01ch,004h,008h	; 6cd1  ........
	defb 000h,000h,000h,000h,03eh,03eh,000h,000h	; 6cd9  ....>>..
	defb 000h,000h,000h,000h,000h,000h,006h,006h	; 6ce1  ........
	defb 000h,002h,006h,00ch,018h,030h,060h,040h	; 6ce9  .....0`@
	defb 000h,000h,000h,0fch,0cch,0cch,0cch,0fch	; 6cf1  ........
	defb 000h,000h,000h,030h,030h,030h,030h,030h	; 6cf9  ...00000
	defb 000h,000h,000h,0fch,00ch,0fch,0c0h,0fch	; 6d01  ........
	defb 000h,000h,000h,0fch,00ch,0fch,00ch,0fch	; 6d09  ........
	defb 000h,000h,000h,0d8h,0d8h,0d8h,0fch,018h	; 6d11  ........
	defb 000h,000h,000h,0fch,0c0h,0fch,00ch,0fch	; 6d19  ........
	defb 000h,000h,000h,0fch,0c0h,0fch,0cch,0fch	; 6d21  ........
	defb 000h,000h,000h,0fch,00ch,00ch,00ch,00ch	; 6d29  ........
	defb 000h,000h,000h,0fch,0cch,0fch,0cch,0fch	; 6d31  ........
	defb 000h,000h,000h,0fch,0cch,0fch,00ch,0fch	; 6d39  ........
	defb 000h,000h,030h,030h,000h,030h,030h,000h	; 6d41  ..00.00.
	defb 000h,030h,030h,000h,030h,038h,008h,010h	; 6d49  .00.08..
	defb 000h,00ch,01ch,038h,030h,010h,008h,004h	; 6d51  ...80...
	defb 000h,000h,000h,07ch,000h,07ch,07ch,000h	; 6d59  ...|.||.
	defb 000h,0c0h,0e0h,070h,030h,020h,040h,080h	; 6d61  ...p0 @.
	defb 000h,07ch,086h,086h,01ch,030h,000h,030h	; 6d69  .|...0.0
	defb 000h,038h,004h,006h,026h,056h,056h,02ch	; 6d71  .8..&VV,
	defb 000h,000h,000h,078h,0cch,0fch,0cch,0cch	; 6d79  ...x....
	defb 000h,000h,000h,0f8h,0cch,0f8h,0cch,0f8h	; 6d81  ........
	defb 000h,000h,000h,078h,0cch,0c0h,0cch,078h	; 6d89  ...x...x
	defb 000h,000h,000h,0f8h,0cch,0cch,0cch,0f8h	; 6d91  ........
	defb 000h,000h,000h,0fch,0c0h,0f8h,0c0h,0fch	; 6d99  ........
	defb 000h,000h,000h,0fch,0c0h,0f8h,0c0h,0c0h	; 6da1  ........
	defb 000h,000h,000h,078h,0cch,0d0h,0dch,078h	; 6da9  ...x...x
	defb 000h,000h,000h,0cch,0cch,0fch,0cch,0cch	; 6db1  ........
	defb 000h,000h,000h,078h,030h,030h,030h,078h	; 6db9  ...x000x
	defb 000h,000h,000h,03ch,018h,018h,0d8h,070h	; 6dc1  ...<...p
	defb 000h,000h,000h,0cch,0d8h,0f0h,0d8h,0cch	; 6dc9  ........
	defb 000h,000h,000h,0c0h,0c0h,0c0h,0cch,0fch	; 6dd1  ........
	defb 000h,000h,000h,0c4h,0ech,0d4h,0c4h,0cch	; 6dd9  ........
	defb 000h,000h,000h,0cch,0ech,0dch,0cch,0cch	; 6de1  ........
	defb 000h,000h,000h,078h,0cch,0cch,0cch,078h	; 6de9  ...x...x
	defb 000h,000h,000h,0f8h,0cch,0cch,0f8h,0c0h	; 6df1  ........
	defb 000h,000h,000h,078h,0cch,0dch,0ech,07ah	; 6df9  ...x...z
	defb 000h,000h,000h,0f8h,0cch,0cch,0f8h,0cch	; 6e01  ........
	defb 000h,000h,000h,07ch,0e0h,078h,01ch,0f8h	; 6e09  ...|.x..
	defb 000h,000h,000h,0fch,030h,030h,030h,030h	; 6e11  ....0000
	defb 000h,000h,000h,0cch,0cch,0cch,0cch,078h	; 6e19  .......x
	defb 000h,000h,000h,0cch,0cch,0cch,078h,030h	; 6e21  ......x0
	defb 000h,000h,000h,0cch,0c4h,0d4h,0ech,0c4h	; 6e29  ........
	defb 000h,000h,000h,0cch,078h,030h,078h,0cch	; 6e31  ....x0x.
	defb 000h,000h,000h,0cch,0cch,078h,030h,030h	; 6e39  .....x00
	defb 000h,000h,000h,0fch,01ch,078h,0e0h,0fch	; 6e41  .....x..
	defb 000h,078h,084h,0b4h,0a4h,0b4h,084h,078h	; 6e49  .x.....x
	defb 000h,0fch,0fch,0c0h,0fch,00ch,0fch,0fch	; 6e51  ........
	defb 000h,0fch,0fch,0c0h,0fch,0c0h,0fch,0fch	; 6e59  ........
	defb 000h,0fch,0fch,0c0h,0dch,0cch,0fch,0fch	; 6e61  ........
	defb 000h,0fch,0fch,0cch,0cch,0dch,0dch,0dch	; 6e69  ........
	defb 001h,001h,003h,003h,006h,006h,00dh,00dh	; 6e71  ........
	defb 000h,000h,080h,080h,0c0h,0c0h,060h,060h	; 6e79  ......``
	defb 000h,000h,000h,001h,003h,007h,00eh,01dh	; 6e81  ........
	defb 020h,060h,0e0h,0e0h,0e0h,060h,060h,060h	; 6e89   `...```
	defb 000h,000h,000h,000h,000h,000h,001h,003h	; 6e91  ........
	defb 004h,00ch,01ch,03ch,07ch,0ech,0cch,0ach	; 6e99  ...<|...
	defb 000h,000h,000h,000h,000h,000h,040h,0e0h	; 6ea1  ......@.
	defb 080h,0c0h,0e0h,0f0h,0f8h,0dch,0ceh,0d7h	; 6ea9  ........
	defb 000h,0ffh,07fh,060h,037h,037h,01bh,01bh	; 6eb1  ...`77..
	defb 000h,0ffh,0ffh,000h,0ffh,0ffh,0ffh,0ffh	; 6eb9  ........
	defb 000h,0ffh,0ffh,000h,0ffh,0ffh,0feh,0feh	; 6ec1  ........
	defb 01bh,0fbh,0f7h,077h,06fh,06fh,0dfh,0dfh	; 6ec9  ...woo..
	defb 0b0h,0b0h,0d8h,0d8h,0ech,0ech,0f6h,0f6h	; 6ed1  ........
	defb 000h,000h,000h,000h,000h,000h,001h,003h	; 6ed9  ........
	defb 000h,008h,01ch,03eh,077h,0ebh,0ddh,0beh	; 6ee1  ...>w...
	defb 000h,000h,000h,000h,000h,080h,0c0h,0e0h	; 6ee9  ........
	defb 000h,000h,000h,001h,003h,007h,00eh,01dh	; 6ef1  ........
	defb 03bh,077h,0efh,0dfh,0bfh,07fh,0ffh,0ffh	; 6ef9  ;w......
	defb 060h,061h,063h,067h,06eh,07dh,07bh,077h	; 6f01  `acgn}{w
	defb 000h,000h,080h,0c0h,0e0h,070h,0b8h,0dch	; 6f09  .....p..
	defb 007h,00eh,01dh,03bh,077h,0efh,0dfh,0bfh	; 6f11  ...;w...
	defb 06ch,0ech,0ech,0ech,0ech,0ech,0ech,0ech	; 6f19  l.......
	defb 001h,003h,007h,00eh,01dh,03bh,077h,0efh	; 6f21  .....;w.
	defb 0f0h,0b8h,05ch,0eeh,0f7h,0fbh,0fdh,0feh	; 6f29  ..\.....
	defb 000h,000h,000h,000h,000h,080h,0c0h,0e0h	; 6f31  ........
	defb 0dbh,0ddh,0deh,0dfh,0dfh,0dfh,0dfh,0dfh	; 6f39  ........
	defb 080h,0c0h,0e0h,070h,0b8h,0dch,0eeh,0f7h	; 6f41  ...p....
	defb 000h,03fh,03fh,030h,037h,037h,037h,037h	; 6f49  .??07777
	defb 000h,0ffh,0ffh,003h,0fbh,0fbh,0fbh,0fbh	; 6f51  ........
	defb 00dh,00dh,006h,006h,003h,003h,001h,000h	; 6f59  ........
	defb 0ffh,0ffh,0ffh,0ffh,000h,0ffh,0ffh,003h	; 6f61  ........
	defb 0ffh,0ffh,0ffh,0ffh,01fh,0bfh,0bfh,07fh	; 6f69  ........
	defb 0fdh,0fdh,0fbh,0fbh,0f6h,0f6h,0edh,0edh	; 6f71  ........
	defb 0bfh,0bfh,07fh,07fh,0ffh,0ffh,0ffh,0ffh	; 6f79  ........
	defb 0fbh,0fbh,0fdh,0fdh,0feh,0feh,0ffh,0ffh	; 6f81  ........
	defb 007h,00eh,09dh,0bbh,0ddh,0ceh,067h,063h	; 6f89  ......gc
	defb 07fh,0ffh,0ffh,0ffh,0ffh,0ffh,07fh,0bfh	; 6f91  ........
	defb 070h,0b8h,0dch,0efh,0f7h,0fbh,0fch,0ffh	; 6f99  p.......
	defb 03bh,077h,0efh,0dfh,0bfh,07fh,0ffh,0ffh	; 6fa1  ;w......
	defb 0ffh,0ffh,0ffh,0ffh,0feh,0fdh,0fbh,0f7h	; 6fa9  ........
	defb 06fh,05fh,03fh,07fh,0bfh,0dfh,0efh,077h	; 6fb1  o_?....w
	defb 0eeh,0f7h,0fbh,0fdh,0feh,0ffh,0ffh,0ffh	; 6fb9  ........
	defb 007h,00eh,09dh,0fbh,0f7h,06fh,09fh,0ffh	; 6fc1  .....o..
	defb 07fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0feh	; 6fc9  ........
	defb 0efh,0efh,0efh,0eeh,0ddh,0bbh,077h,0efh	; 6fd1  ......w.
	defb 0dfh,0bfh,07fh,0ffh,0ffh,0ffh,0ffh,0ffh	; 6fd9  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0bfh,05fh	; 6fe1  ......._
	defb 070h,0b8h,0dch,0eeh,0f7h,0fbh,0fdh,0feh	; 6fe9  p.......
	defb 0dfh,0dfh,0dfh,0dfh,0dfh,0dfh,0dfh,0efh	; 6ff1  ........
	defb 0fbh,0fdh,0feh,0ffh,0ffh,0ffh,0ffh,0ffh	; 6ff9  ........
	defb 080h,0c0h,0e0h,070h,0b8h,0dch,0eeh,0f7h	; 7001  ...p....
	defb 037h,037h,037h,037h,037h,037h,037h,037h	; 7009  77777777
	defb 0fbh,0fbh,0fbh,0fbh,0fbh,0fbh,0fbh,0fbh	; 7011  ........
	defb 003h,006h,006h,00dh,00dh,01bh,01bh,037h	; 7019  .......7
	defb 07fh,0ffh,0ffh,0ffh,0ffh,0ffh,0feh,0feh	; 7021  ........
	defb 0dbh,0dbh,0b7h,0b7h,06fh,06fh,0dfh,0dfh	; 7029  ....oo..
	defb 0ffh,0ffh,0fch,0fch,0fbh,0fbh,0f7h,0f7h	; 7031  ........
	defb 0ffh,0ffh,0ffh,0ffh,07fh,07fh,0bfh,0bfh	; 7039  ........
	defb 0b1h,0b0h,0d8h,0d8h,0ech,0ech,0f6h,0f6h	; 7041  ........
	defb 0dfh,0efh,077h,03bh,01dh,00eh,00eh,01dh	; 7049  ..w;....
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7051  ........
	defb 0ffh,0ffh,0ffh,0ffh,0feh,0fdh,0fdh,0feh	; 7059  ........
	defb 0eeh,0dch,0b8h,070h,0e0h,0c0h,0c0h,0e0h	; 7061  ...p....
	defb 03bh,01dh,00eh,007h,003h,001h,001h,003h	; 7069  ;.......
	defb 0ffh,0ffh,0ffh,07fh,0bfh,0dfh,0dfh,0bfh	; 7071  ........
	defb 0fdh,0fbh,0f7h,0eeh,0ddh,0bbh,0bbh,0ddh	; 7079  ........
	defb 0dfh,0bfh,07fh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7081  ........
	defb 0feh,0fdh,0fbh,0f7h,0eeh,0dch,0dch,0eeh	; 7089  ........
	defb 0efh,0f7h,0bbh,01dh,00eh,007h,003h,003h	; 7091  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,07fh,0bfh,0bfh	; 7099  ........
	defb 077h,0bbh,0ddh,0eeh,0f7h,0fbh,0fdh,0fdh	; 70a1  w.......
	defb 0ffh,0ffh,0ffh,0ffh,06fh,0a7h,0cbh,0cdh	; 70a9  ....o...
	defb 0fbh,0fdh,0feh,0ffh,0ffh,0ffh,0ffh,0ffh	; 70b1  ........
	defb 0b7h,0f7h,0f7h,077h,0b7h,0d7h,0e7h,0f7h	; 70b9  ...w....
	defb 000h,000h,000h,000h,000h,001h,001h,003h	; 70c1  ........
	defb 037h,06fh,06fh,0dfh,0dfh,0bfh,0bfh,07fh	; 70c9  7oo.....
	defb 0fdh,0fdh,0fbh,0fbh,0f0h,0ffh,0ffh,0ffh	; 70d1  ........
	defb 0bfh,080h,0ffh,0ffh,000h,0ffh,0ffh,0ffh	; 70d9  ........
	defb 0efh,00fh,0ffh,0ffh,000h,0ffh,0ffh,0ffh	; 70e1  ........
	defb 0dfh,0dfh,0efh,0efh,037h,0b7h,0dbh,0dbh	; 70e9  ....7...
	defb 0fbh,0fbh,0fdh,0fdh,0feh,0feh,0ffh,0ffh	; 70f1  ........
	defb 03bh,077h,0efh,0dfh,0bfh,07fh,0ffh,0ffh	; 70f9  ;w......
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0fch,0fbh,0f7h	; 7101  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,07fh,0bfh	; 7109  ........
	defb 070h,0b8h,0dch,0eeh,0f7h,0fbh,0fdh,0feh	; 7111  p.......
	defb 007h,00eh,01dh,03bh,077h,0efh,0dfh,0bfh	; 7119  ...;w...
	defb 07fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0feh	; 7121  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,09fh,06fh,0f7h	; 7129  ......o.
	defb 0eeh,0f7h,0fbh,0fdh,0feh,0ffh,0ffh,0ffh	; 7131  ........
	defb 0ffh,07fh,0bfh,0dfh,0efh,077h,0bbh,0ddh	; 7139  .....w..
	defb 0f7h,0fbh,0fdh,0feh,0ffh,0ffh,0ffh,0ffh	; 7141  ........
	defb 007h,08eh,0ddh,0fbh,077h,0afh,0dfh,0ffh	; 7149  ....w...
	defb 07fh,0ffh,0ffh,0ffh,0ffh,0ffh,0feh,0fdh	; 7151  ........
	defb 0fbh,0f7h,0eeh,0ddh,0bbh,077h,0efh,0dfh	; 7159  .....w..
	defb 0aeh,06fh,0efh,0edh,0ech,0ech,0ech,0ech	; 7161  .o......
	defb 0ffh,07fh,0bfh,0dfh,0efh,077h,03bh,01dh	; 7169  .....w;.
	defb 003h,006h,006h,00dh,00dh,018h,01fh,03fh	; 7171  .......?
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,000h,0ffh,0ffh	; 7179  ........
	defb 0edh,0edh,0f6h,0f6h,0fbh,003h,0ffh,0ffh	; 7181  ........
	defb 0ffh,0ffh,0ffh,0ffh,07fh,07fh,0bfh,0bfh	; 7189  ........
	defb 0ffh,0ffh,0ffh,0ffh,0feh,0fdh,0fbh,0f7h	; 7191  ........
	defb 0efh,0dch,0b8h,070h,0e0h,0c0h,080h,000h	; 7199  ...p....
	defb 0dfh,0efh,077h,03bh,01dh,00eh,007h,003h	; 71a1  ..w;....
	defb 0ffh,0feh,0fdh,0fbh,0f7h,0efh,05fh,0bbh	; 71a9  ......_.
	defb 07fh,07fh,07fh,07fh,07fh,07fh,07fh,07eh	; 71b1  .......~
	defb 0fdh,0fbh,0f7h,0eeh,0dch,0b8h,070h,0e0h	; 71b9  ......p.
	defb 0fbh,09dh,00eh,007h,003h,001h,000h,000h	; 71c1  ........
	defb 0ffh,0ffh,0ffh,07fh,0beh,0ddh,0ebh,077h	; 71c9  .......w
	defb 0eeh,0dfh,0bbh,071h,0e0h,0c0h,080h,000h	; 71d1  ...q....
	defb 0ffh,07fh,0bfh,0dfh,0efh,077h,03bh,01dh	; 71d9  .....w;.
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0feh,0fdh	; 71e1  ........
	defb 0fbh,0f7h,0eeh,0dch,0b8h,070h,0e0h,0c0h	; 71e9  .....p..
	defb 0dfh,0dfh,0dfh,0dfh,0dfh,0dfh,0c0h,0ffh	; 71f1  ........
	defb 0ech,0ech,0ech,0ech,0ech,0ech,00ch,0fch	; 71f9  ........
	defb 00eh,007h,003h,001h,000h,000h,000h,000h	; 7201  ........
	defb 0ffh,07fh,0bfh,0dfh,0efh,077h,03bh,01dh	; 7209  .....w;.
	defb 0dfh,0dfh,06fh,06fh,036h,035h,01bh,01fh	; 7211  ..oo65..
	defb 0eeh,0dch,0b8h,070h,0e0h,0c0h,080h,000h	; 7219  ...p....
	defb 001h,000h,000h,000h,000h,000h,000h,000h	; 7221  ........
	defb 0f3h,0e3h,043h,003h,003h,003h,003h,003h	; 7229  ..C.....
	defb 07dh,07bh,077h,06eh,05ch,038h,070h,0e0h	; 7231  }{wn\8p.
	defb 0c0h,080h,000h,000h,000h,000h,000h,000h	; 7239  ........
	defb 03eh,01ch,008h,000h,000h,000h,000h,000h	; 7241  >.......
	defb 00eh,007h,003h,001h,000h,000h,000h,000h	; 7249  ........
	defb 0fbh,077h,0aeh,0dch,0f8h,070h,020h,000h	; 7251  .w...p .
	defb 080h,000h,000h,000h,000h,000h,000h,000h	; 7259  ........
	defb 0ffh,000h,000h,000h,000h,000h,000h,000h	; 7261  ........
	defb 0fch,000h,000h,000h,000h,000h,000h,000h	; 7269  ........
	defb 00eh,007h,003h,001h,000h,000h,000h,000h	; 7271  ........
	defb 0fbh,07bh,0bbh,0dbh,0ebh,073h,03bh,01fh	; 7279  .{...s;.
	defb 00eh,00ch,008h,000h,000h,000h,000h,000h	; 7281  ........
	defb 003h,003h,003h,002h,000h,000h,000h,000h	; 7289  ........
	defb 0c0h,080h,000h,000h,000h,000h,000h,000h	; 7291  ........
	defb 00fh,007h,003h,001h,000h,000h,000h,000h	; 7299  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 72a1  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 72a9  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 72b1  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 72b9  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 72c1  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 72c9  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 72d1  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 72d9  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 72e1  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 72e9  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 72f1  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 72f9  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 7301  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 7309  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 7311  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 7319  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 7321  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 7329  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 7331  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 7339  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 7341  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 7349  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 7351  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 7359  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 7361  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 7369  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 7371  ........

; ----------------------------------------------------------------------
; DATOS logotipo: El logotipo: nueve filas de 24 caracteres
;   0x7379..0x7451  (216 bytes)
DATA_logotipo:
	defb 020h,020h,020h,020h,060h,061h,020h,020h,020h,020h,062h,063h,020h,020h,064h,065h,020h,066h,020h,067h,020h,020h,020h,020h	; 7379      `a    bc  de f g    
	defb 068h,069h,069h,06ah,06bh,06ch,06dh,06eh,06fh,070h,071h,072h,073h,064h,074h,075h,076h,077h,078h,079h,07ah,020h,07bh,07ch	; 7391  hiijklmnopqrsdtuvwxyz {|
	defb 07dh,07eh,07fh,080h,081h,082h,083h,084h,085h,086h,087h,088h,089h,08ah,08bh,08ch,08dh,08eh,08fh,090h,091h,092h,093h,094h	; 73a9  }~......................
	defb 020h,095h,096h,097h,098h,099h,09ah,09bh,09ch,09dh,09eh,09fh,0a0h,09ch,0a1h,0a2h,0a3h,0a4h,0a5h,0a6h,0a7h,0a8h,0a9h,094h	; 73c1   .......................
	defb 0aah,0abh,0ach,0adh,0aeh,0afh,0b0h,0b1h,0b2h,0b3h,0b4h,0b5h,0b6h,0b7h,0b8h,0b9h,0bah,0bbh,0bch,0bdh,0beh,0bfh,09ch,094h	; 73d9  ........................
	defb 0c0h,0c1h,0c1h,0c1h,0c1h,0c2h,0c3h,0c4h,0c5h,0c6h,0c7h,0c8h,0c9h,0cah,0cbh,0cch,0cdh,0ceh,0cfh,0d0h,0d1h,0d2h,0d3h,094h	; 73f1  ........................
	defb 020h,020h,020h,020h,020h,020h,0d4h,0d5h,020h,0d6h,0d7h,0d8h,0d9h,020h,0dah,020h,0dbh,0dch,0ddh,0deh,0dfh,020h,0e0h,0e1h	; 7409        .. .... . ..... ..
	defb 020h,020h,020h,020h,020h,020h,0e2h,020h,020h,020h,0e3h,0e4h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,0e5h	; 7421        .   ..           .
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7439  ........................

; ----------------------------------------------------------------------
; DATOS dibujos: Los 256 caracteres de la partida: el terreno entero y las
;   letras
;   0x7451..0x7c51  (2048 bytes)
DATA_dibujos:
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 7451  ........
	defb 0ffh,0ffh,0ffh,0ffh,003h,00fh,03ch,0f0h	; 7459  ......<.
	defb 003h,00fh,03ch,0f0h,0c0h,003h,00fh,03fh	; 7461  ..<....?
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,00ch,03fh,00fh	; 7469  ......?.
	defb 003h,0ffh,030h,0fch,03fh,00fh,003h,0c0h	; 7471  ..0.?...
	defb 0c0h,003h,00fh,03fh,0fch,0f0h,0c0h,003h	; 7479  ...?....
	defb 0fch,0f0h,0c0h,003h,00fh,03fh,0fch,0f0h	; 7481  .....?..
	defb 000h,000h,000h,000h,003h,00fh,03fh,001h	; 7489  ......?.
	defb 003h,00fh,03fh,0ffh,006h,01eh,078h,0e0h	; 7491  ..?...x.
	defb 003h,0c0h,0f0h,0fch,0ffh,0ffh,0ffh,0ffh	; 7499  ........
	defb 0f0h,0fch,03fh,00fh,003h,0c0h,0f0h,0fch	; 74a1  ..?.....
	defb 00fh,03fh,0fch,0f0h,0c0h,003h,00fh,03fh	; 74a9  .?.....?
	defb 0c0h,003h,00fh,03fh,0ffh,0ffh,0ffh,0ffh	; 74b1  ...?....
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,030h,0fch	; 74b9  ......0.
	defb 003h,00fh,03fh,0ffh,0ffh,03fh,00fh,003h	; 74c1  ..?..?..
	defb 007h,01eh,078h,060h,0ffh,0fch,0f0h,0c0h	; 74c9  ..x`....
	defb 080h,0fch,0f0h,0c0h,03fh,00fh,003h,0ffh	; 74d1  ....?...
	defb 0ffh,0c0h,0f0h,0fch,0ffh,0ffh,0ffh,0ffh	; 74d9  ........
	defb 0ffh,0c0h,0f0h,0fch,0ffh,0c0h,0f0h,0fch	; 74e1  ........
	defb 0ffh,003h,00fh,03fh,0ffh,003h,00fh,03fh	; 74e9  ...?...?
	defb 0ffh,003h,00fh,03fh,0ffh,0ffh,0ffh,0ffh	; 74f1  ...?....
	defb 080h,080h,0c0h,0c0h,0e0h,0e0h,0f0h,0f0h	; 74f9  ........
	defb 0ffh,003h,0ffh,030h,0ffh,0fch,0f0h,0c0h	; 7501  ...0....
	defb 0ffh,0cfh,0ffh,0fch,0ffh,03fh,00fh,003h	; 7509  .....?..
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0cfh,0ffh,0fch	; 7511  ........
	defb 080h,080h,0c0h,0c0h,0e0h,0e0h,0f0h,0f0h	; 7519  ........
	defb 0fch,0f0h,0c1h,007h,09fh,09fh,0cfh,0cfh	; 7521  ........
	defb 07fh,07fh,03fh,03fh,09fh,09fh,0cfh,0cfh	; 7529  ..??....
	defb 0ffh,03fh,00fh,003h,0ffh,0ffh,0ffh,0ffh	; 7531  .?......
	defb 0f8h,0f8h,0fch,0fch,0feh,03fh,00fh,003h	; 7539  .....?..
	defb 0e7h,0e7h,0f3h,0f3h,0f9h,0fbh,0f0h,0c0h	; 7541  ........
	defb 0e7h,0e7h,0f0h,0c0h,0ffh,0ffh,0ffh,0ffh	; 7549  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 7551  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,08fh,0efh,0e9h	; 7559  ........
	defb 0eeh,0efh,0ffh,0ffh,0ffh,08fh,0bfh,089h	; 7561  ........
	defb 0aeh,08fh,0ffh,0ffh,0ffh,08fh,0bfh,089h	; 7569  ........
	defb 0eeh,08fh,0ffh,0ffh,0ffh,0bfh,0afh,089h	; 7571  ........
	defb 0eeh,0efh,0ffh,0ffh,0ffh,08fh,0efh,089h	; 7579  ........
	defb 0eeh,08fh,0ffh,0ffh,0ffh,08fh,0efh,089h	; 7581  ........
	defb 0beh,08fh,0ffh,0ffh,0ffh,0dfh,0dfh,0d9h	; 7589  ........
	defb 0deh,0dfh,0ffh,0ffh,0ffh,08fh,0afh,0a9h	; 7591  ........
	defb 0aeh,08fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7599  ........
	defb 0ffh,0ffh,0ffh,0ffh,003h,00fh,03fh,0ffh	; 75a1  ......?.
	defb 0ffh,0ffh,0ffh,0ffh,0c0h,0f0h,0fch,0ffh	; 75a9  ........
	defb 0ffh,03fh,00fh,003h,0ffh,0ffh,0ffh,0ffh	; 75b1  .?......
	defb 0ffh,0fch,0f0h,0c0h,0ffh,0ffh,0ffh,0ffh	; 75b9  ........
	defb 0c0h,0f0h,0fch,0ffh,0ffh,0ffh,0ffh,0ffh	; 75c1  ........
	defb 0f8h,0f8h,0fch,0fch,0feh,0feh,0ffh,030h	; 75c9  .......0
	defb 000h,000h,000h,0fch,0cch,0cch,0cch,0fch	; 75d1  ........
	defb 000h,000h,000h,030h,030h,030h,030h,030h	; 75d9  ...00000
	defb 000h,000h,000h,0fch,00ch,0fch,0c0h,0fch	; 75e1  ........
	defb 000h,000h,000h,0fch,00ch,0fch,00ch,0fch	; 75e9  ........
	defb 000h,000h,000h,0d8h,0d8h,0d8h,0fch,018h	; 75f1  ........
	defb 000h,000h,000h,0fch,0c0h,0fch,00ch,0fch	; 75f9  ........
	defb 000h,000h,000h,0fch,0c0h,0fch,0cch,0fch	; 7601  ........
	defb 000h,000h,000h,0fch,00ch,00ch,00ch,00ch	; 7609  ........
	defb 000h,000h,000h,0fch,0cch,0fch,0cch,0fch	; 7611  ........
	defb 000h,000h,000h,0fch,0cch,0fch,00ch,0fch	; 7619  ........
	defb 003h,00fh,03fh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7621  ..?.....
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,03fh,00fh,003h	; 7629  .....?..
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0fch,0f0h,0c0h	; 7631  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,003h,00fh	; 7639  ........
	defb 0ffh,0ffh,003h,00fh,03fh,0fch,0f0h,0c0h	; 7641  ....?...
	defb 03fh,0fch,0f0h,0c0h,0ffh,0ffh,0ffh,0ffh	; 7649  ?.......
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7651  ........
	defb 000h,000h,000h,078h,0cch,0fch,0cch,0cch	; 7659  ...x....
	defb 000h,010h,010h,028h,06ch,0feh,010h,038h	; 7661  ...(l..8
	defb 000h,000h,000h,078h,0cch,0c0h,0cch,078h	; 7669  ...x...x
	defb 000h,000h,000h,0f8h,0cch,0cch,0cch,0f8h	; 7671  ........
	defb 000h,000h,000h,0fch,0c0h,0f8h,0c0h,0fch	; 7679  ........
	defb 000h,000h,000h,0fch,0c0h,0f8h,0c0h,0c0h	; 7681  ........
	defb 000h,000h,000h,078h,0cch,0d0h,0dch,078h	; 7689  ...x...x
	defb 000h,000h,000h,0cch,0cch,0fch,0cch,0cch	; 7691  ........
	defb 000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,000h	; 7699  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 76a1  ........
	defb 03fh,0feh,0f8h,0f0h,0f8h,0feh,03ch,038h	; 76a9  ?.....<8
	defb 000h,000h,000h,0c0h,0c0h,0c0h,0cch,0fch	; 76b1  ........
	defb 000h,000h,000h,0c4h,0ech,0d4h,0c4h,0cch	; 76b9  ........
	defb 0fch,07fh,01fh,00fh,01fh,07fh,03eh,01ch	; 76c1  ......>.
	defb 000h,000h,000h,078h,0cch,0cch,0cch,078h	; 76c9  ...x...x
	defb 0ffh,0ffh,0ffh,0ffh,003h,00fh,03fh,0ffh	; 76d1  ......?.
	defb 000h,000h,000h,000h,000h,01ch,038h,000h	; 76d9  ......8.
	defb 000h,000h,000h,0f8h,0cch,0cch,0f8h,0cch	; 76e1  ........
	defb 000h,000h,000h,07ch,0e0h,078h,01ch,0f8h	; 76e9  ...|.x..
	defb 000h,000h,000h,0fch,030h,030h,030h,030h	; 76f1  ....0000
	defb 000h,01ch,038h,000h,000h,000h,000h,000h	; 76f9  ..8.....
	defb 000h,000h,000h,0cch,0cch,0cch,078h,030h	; 7701  ......x0
	defb 01eh,07eh,07eh,000h,000h,0fch,0fch,01ch	; 7709  .~~.....
	defb 078h,07eh,07eh,000h,000h,01fh,0ffh,0f8h	; 7711  x~~.....
	defb 01ch,0fch,0fch,000h,000h,07eh,07eh,01eh	; 7719  .....~~.
	defb 038h,0ffh,0ffh,000h,000h,07eh,07eh,078h	; 7721  8....~~x
	defb 001h,001h,001h,001h,001h,001h,001h,001h	; 7729  ........
	defb 000h,000h,000h,000h,00eh,01fh,03fh,07fh	; 7731  ......?.
	defb 0fch,0fch,0f8h,0f9h,0feh,03fh,000h,000h	; 7739  .....?..
	defb 000h,000h,000h,000h,000h,000h,080h,0c0h	; 7741  ........
	defb 0c0h,0f0h,0fch,080h,062h,006h,000h,000h	; 7749  ....b...
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0c0h,0f0h	; 7751  ........
	defb 0fch,03fh,00fh,003h,0ffh,0ffh,0ffh,0ffh	; 7759  .?......
	defb 0ffh,0ffh,0c0h,0f0h,0fch,03fh,00fh,003h	; 7761  .....?..
	defb 003h,00fh,03fh,0ffh,0ffh,03fh,00fh,003h	; 7769  ..?..?..
	defb 0c0h,0f0h,0fch,0ffh,0ffh,0fch,0f0h,0c0h	; 7771  ........
	defb 0ffh,0fch,0f0h,0c0h,0ffh,0ffh,0ffh,0ffh	; 7779  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,00fh,0ffh	; 7781  ........
	defb 0ffh,0ffh,0ffh,0ffh,00fh,0ffh,0ffh,0ffh	; 7789  ........
	defb 0ffh,0ffh,00fh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7791  ........
	defb 00fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7799  ........
	defb 0ffh,0fch,0f0h,0f0h,0e1h,0e1h,0e7h,0efh	; 77a1  ........
	defb 0ffh,0ffh,00fh,0ffh,0ffh,0ffh,0ffh,0ffh	; 77a9  ........
	defb 00fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 77b1  ........
	defb 0ffh,0c0h,0f0h,0fch,0ffh,0ffh,0ffh,0ffh	; 77b9  ........
	defb 0ffh,0fch,0f0h,0c0h,0ffh,003h,09fh,0ffh	; 77c1  ........
	defb 0ffh,0ffh,0ffh,0ffh,0c0h,0f0h,0fch,0ffh	; 77c9  ........
	defb 0ffh,0feh,0fch,0f8h,0f0h,0e0h,0c0h,080h	; 77d1  ........
	defb 0ffh,0c0h,0f0h,0fch,0ffh,0ffh,0ffh,0ffh	; 77d9  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 77e1  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 77e9  ........
	defb 0ffh,0fch,0f0h,0c0h,0c0h,0c0h,0c0h,080h	; 77f1  ........
	defb 0ffh,0feh,0fch,0f8h,0f8h,0f8h,0f8h,0f8h	; 77f9  ........
	defb 0f8h,0f8h,0f8h,0f0h,0c0h,007h,03fh,0ffh	; 7801  ......?.
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0fch,0f0h,0c0h	; 7809  ........
	defb 003h,003h,001h,001h,0c0h,0f0h,0fch,0ffh	; 7811  ........
	defb 000h,000h,000h,000h,003h,00fh,03fh,0ffh	; 7819  ......?.
	defb 003h,00fh,03fh,0ffh,0ffh,00ch,0ffh,0ffh	; 7821  ..?.....
	defb 003h,00fh,03fh,0ffh,0ffh,03fh,00fh,003h	; 7829  ..?..?..
	defb 003h,0ffh,030h,0ffh,0ffh,0fch,0f0h,0c0h	; 7831  ..0.....
	defb 0ffh,0fch,0f0h,0c0h,0ffh,003h,00fh,03fh	; 7839  .......?
	defb 000h,000h,000h,000h,003h,00fh,03fh,0ffh	; 7841  ......?.
	defb 003h,00fh,03fh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7849  ..?.....
	defb 000h,000h,040h,000h,000h,000h,000h,001h	; 7851  ..@.....
	defb 000h,000h,000h,000h,003h,000h,030h,000h	; 7859  ......0.
	defb 0ffh,03fh,00fh,003h,0ffh,0c0h,0f0h,0fch	; 7861  .?......
	defb 0ffh,0cfh,0ffh,0fch,0ffh,03fh,00fh,003h	; 7869  .....?..
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7871  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7879  ........
	defb 0ffh,0c0h,0f0h,0fch,0ffh,0ffh,0ffh,0ffh	; 7881  ........
	defb 0ffh,0fch,0f0h,0c0h,0ffh,003h,00fh,03fh	; 7889  .......?
	defb 0ffh,003h,00fh,03fh,0ffh,0ffh,0ffh,0ffh	; 7891  ...?....
	defb 000h,000h,000h,000h,000h,000h,000h,001h	; 7899  ........
	defb 00bh,01fh,019h,074h,03ah,01fh,015h,001h	; 78a1  ...t:...
	defb 000h,000h,000h,000h,000h,000h,000h,0c0h	; 78a9  ........
	defb 0c8h,07ah,01ch,014h,00eh,078h,0d0h,000h	; 78b1  .z...x..
	defb 000h,000h,004h,000h,000h,010h,000h,000h	; 78b9  ........
	defb 000h,000h,000h,000h,003h,00fh,03fh,0ffh	; 78c1  ......?.
	defb 003h,00fh,03fh,0ffh,0ffh,0ffh,0ffh,0ffh	; 78c9  ..?.....
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 78d1  ........
	defb 03fh,00fh,003h,0ffh,0ffh,0ffh,0ffh,0ffh	; 78d9  ?.......
	defb 0ffh,0ffh,0ffh,0ffh,03fh,00fh,003h,0ffh	; 78e1  ....?...
	defb 000h,000h,000h,000h,003h,00fh,03fh,0ffh	; 78e9  ......?.
	defb 003h,00fh,03fh,0ffh,0ffh,0ffh,0ffh,0ffh	; 78f1  ..?.....
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 78f9  ........
	defb 0ffh,0ffh,004h,007h,003h,003h,001h,001h	; 7901  ........
	defb 0ffh,0ffh,0ffh,0ffh,0c0h,0f0h,0fch,0ffh	; 7909  ........
	defb 0ffh,0ffh,0ffh,080h,080h,0c0h,0c0h,0e0h	; 7911  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7919  ........
	defb 0ffh,0ffh,07fh,07fh,03fh,03fh,01ch,010h	; 7921  ....??..
	defb 080h,0e0h,0f8h,0f0h,0c0h,0ffh,0ffh,0ffh	; 7929  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,03fh,00fh,003h	; 7931  .....?..
	defb 0e0h,0f0h,0f0h,0f8h,0f8h,0fch,0fch,0f8h	; 7939  ........
	defb 0ffh,03fh,00fh,003h,0ffh,0ffh,0ffh,0ffh	; 7941  .?......
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,03fh,00fh,003h	; 7949  .....?..
	defb 0ffh,03fh,00fh,003h,0ffh,0ffh,0ffh,0ffh	; 7951  .?......
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,03fh,00fh,003h	; 7959  .....?..
	defb 0f0h,0e0h,0c0h,080h,0ffh,0ffh,0ffh,0ffh	; 7961  ........
	defb 0ffh,03fh,00fh,003h,0ffh,0ffh,0ffh,0ffh	; 7969  .?......
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,03fh,00fh,003h	; 7971  .....?..
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0fch,0f0h,0c0h	; 7979  ........
	defb 0ffh,0fch,0f0h,0c0h,0ffh,0ffh,0ffh,0ffh	; 7981  ........
	defb 00fh,03fh,070h,0cfh,0bfh,0cfh,070h,03fh	; 7989  .?p...p?
	defb 0f0h,0fch,00eh,0f3h,0fdh,0f3h,00eh,0fch	; 7991  ........
	defb 04fh,076h,076h,036h,016h,07fh,03fh,00fh	; 7999  Ovv6..?.
	defb 0feh,0feh,0feh,0feh,0feh,0feh,0fch,0f0h	; 79a1  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,001h,001h	; 79a9  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0f0h,0f8h,0f8h	; 79b1  ........
	defb 0fch,003h,00fh,03fh,0fch,073h,0cfh,003h	; 79b9  ...?.s..
	defb 003h,003h,001h,001h,080h,080h,001h,003h	; 79c1  ........
	defb 0ffh,0ffh,0ffh,0ffh,002h,006h,006h,00eh	; 79c9  ........
	defb 00eh,01eh,01eh,03fh,07fh,07fh,03fh,03fh	; 79d1  ...?..??
	defb 01fh,01fh,00fh,00fh,006h,006h,002h,002h	; 79d9  ........
	defb 0ffh,0ffh,0ffh,0ffh,0fch,0f0h,0c0h,0ffh	; 79e1  ........
	defb 0c0h,0f0h,0fch,0ffh,0ffh,0ffh,0ffh,0ffh	; 79e9  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 79f1  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0fch,0f0h,0c0h	; 79f9  ........
	defb 0ffh,0fch,0f0h,0c0h,000h,000h,000h,000h	; 7a01  ........
	defb 0ffh,0ffh,0ffh,0ffh,003h,00fh,03fh,0ffh	; 7a09  ......?.
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7a11  ........
	defb 0ffh,0ffh,0ffh,0ffh,0feh,0feh,0feh,0feh	; 7a19  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7a21  ........
	defb 0feh,0feh,0feh,0feh,0fch,0f3h,0cfh,03fh	; 7a29  .......?
	defb 003h,00fh,03fh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7a31  ..?.....
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7a39  ........
	defb 0fch,0f0h,0c0h,0ffh,0ffh,0ffh,0ffh,0ffh	; 7a41  ........
	defb 0feh,0feh,0feh,0feh,0feh,0fch,0f0h,0c0h	; 7a49  ........
	defb 003h,00fh,03fh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7a51  ..?.....
	defb 0ffh,0ffh,0ffh,0ffh,003h,00fh,03fh,0ffh	; 7a59  ......?.
	defb 001h,001h,003h,003h,007h,007h,00fh,00fh	; 7a61  ........
	defb 00fh,00fh,007h,007h,003h,003h,003h,003h	; 7a69  ........
	defb 0ffh,0ffh,0ffh,0ffh,01fh,07fh,01fh,00fh	; 7a71  ........
	defb 0ffh,0ffh,0ffh,00ch,03eh,0feh,0fch,0f8h	; 7a79  ....>...
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,007h,03fh,0ffh	; 7a81  ......?.
	defb 003h,003h,003h,003h,003h,003h,001h,0ffh	; 7a89  ........
	defb 01fh,01fh,01fh,01fh,00fh,00fh,007h,07fh	; 7a91  ........
	defb 007h,007h,007h,003h,0fch,0f0h,0c0h,0ffh	; 7a99  ........
	defb 0fch,0f0h,0c0h,0ffh,0ffh,0ffh,0ffh,0ffh	; 7aa1  ........
	defb 0f8h,0f8h,0fch,0fch,007h,007h,007h,007h	; 7aa9  ........
	defb 0ffh,07fh,03fh,01fh,00fh,007h,003h,001h	; 7ab1  ..?.....
	defb 007h,007h,007h,007h,003h,003h,003h,001h	; 7ab9  ........
	defb 0fch,0f0h,0c0h,0ffh,0ffh,0ffh,0ffh,0ffh	; 7ac1  ........
	defb 0ffh,03fh,00fh,003h,0ffh,0ffh,0ffh,0ffh	; 7ac9  .?......
	defb 0feh,0ffh,0ffh,0ffh,0fch,0f0h,0c0h,0ffh	; 7ad1  ........
	defb 00fh,00fh,00fh,00fh,00fh,007h,007h,003h	; 7ad9  ........
	defb 01fh,01fh,01fh,01fh,00fh,03fh,00fh,003h	; 7ae1  .....?..
	defb 0ffh,0ffh,0ffh,0ffh,0feh,0ffh,0ffh,0ffh	; 7ae9  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0fch,0f0h,0c0h	; 7af1  ........
	defb 0ffh,0fch,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 7af9  ........
	defb 01fh,01fh,01fh,01fh,01fh,01fh,01fh,01fh	; 7b01  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7b09  ........
	defb 0ffh,0ffh,0ffh,0ffh,003h,00fh,03fh,0ffh	; 7b11  ......?.
	defb 003h,00fh,03fh,0ffh,03fh,00fh,003h,0ffh	; 7b19  ..?.?...
	defb 0c0h,0f0h,0fch,0ffh,0fch,0f3h,0cfh,03fh	; 7b21  .......?
	defb 0ffh,0ffh,0ffh,0ffh,0c0h,0f0h,0fch,0ffh	; 7b29  ........
	defb 003h,00fh,03fh,0ffh,03fh,0cfh,0f3h,0fch	; 7b31  ..?.?...
	defb 03fh,0cfh,0f3h,0fch,0ffh,0ffh,0ffh,0ffh	; 7b39  ?.......
	defb 0feh,0feh,0feh,0feh,03eh,04eh,072h,07ch	; 7b41  ....>Nr|
	defb 03fh,00fh,003h,0ffh,0ffh,0ffh,0ffh,0ffh	; 7b49  ?.......
	defb 0ffh,0ffh,0ffh,0ffh,03fh,00fh,003h,0ffh	; 7b51  ....?...
	defb 07fh,07fh,07fh,07fh,03fh,0cfh,0f3h,0fch	; 7b59  ....?...
	defb 0c0h,0f0h,0fch,0ffh,003h,00fh,03fh,0ffh	; 7b61  ......?.
	defb 0ffh,0ffh,0ffh,0ffh,0fch,0f3h,0cfh,03fh	; 7b69  .......?
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0fch,0f0h,0c0h	; 7b71  ........
	defb 0ffh,0ffh,0ffh,0ffh,003h,00fh,03fh,0ffh	; 7b79  ......?.
	defb 03fh,0cch,0f0h,0c0h,0ffh,0ffh,0ffh,0ffh	; 7b81  ?.......
	defb 0feh,0feh,0feh,0feh,03eh,04ch,070h,040h	; 7b89  ....>Lp@
	defb 03fh,0fch,0f0h,0c0h,0ffh,0ffh,0ffh,0ffh	; 7b91  ?.......
	defb 0ffh,0ffh,0ffh,0ffh,0c0h,0fch,0f0h,0c0h	; 7b99  ........
	defb 0ffh,03fh,00fh,003h,0ffh,0ffh,0ffh,0ffh	; 7ba1  .?......
	defb 07fh,07fh,07fh,07fh,07fh,03fh,00fh,003h	; 7ba9  .....?..
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7bb1  ........
	defb 0ffh,0fch,0f0h,0c0h,000h,000h,000h,000h	; 7bb9  ........
	defb 000h,000h,000h,000h,003h,00fh,03fh,0ffh	; 7bc1  ......?.
	defb 003h,00fh,03fh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7bc9  ..?.....
	defb 0c0h,0f0h,0fch,0ffh,0ffh,0ffh,0ffh,0ffh	; 7bd1  ........
	defb 000h,000h,000h,000h,0c0h,0f0h,0fch,0ffh	; 7bd9  ........
	defb 0ffh,03fh,00fh,003h,000h,000h,000h,000h	; 7be1  .?......
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,03fh,00fh,003h	; 7be9  .....?..
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0fch,0f0h,0c0h	; 7bf1  ........
	defb 0ffh,0fch,0f0h,0c0h,000h,000h,000h,000h	; 7bf9  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7c01  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7c09  ........
	defb 003h,006h,030h,0c0h,000h,000h,000h,000h	; 7c11  ..0.....
	defb 000h,0c0h,0f0h,0fch,0ffh,03fh,00fh,003h	; 7c19  .....?..
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0fch,0f0h,0c0h	; 7c21  ........
	defb 0ffh,0fch,0f0h,0c0h,000h,000h,000h,000h	; 7c29  ........
	defb 000h,000h,030h,07ch,03fh,00fh,003h,003h	; 7c31  ..0|?...
	defb 007h,007h,00fh,00fh,007h,003h,000h,000h	; 7c39  ........
	defb 000h,000h,000h,000h,070h,0f8h,0fch,0fch	; 7c41  ....p...
	defb 0feh,0feh,0ffh,0ffh,0feh,0fch,000h,000h	; 7c49  ........

; ----------------------------------------------------------------------
; DATOS colores: Y sus colores, ocho bytes por caracter
;   0x7c51..0x8451  (2048 bytes)
DATA_colores:
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 7c51  ........
	defb 011h,011h,011h,011h,061h,061h,061h,061h	; 7c59  ....aaaa
	defb 061h,061h,061h,061h,061h,061h,061h,061h	; 7c61  aaaaaaaa
	defb 011h,011h,011h,011h,011h,091h,091h,091h	; 7c69  ........
	defb 091h,011h,091h,091h,091h,091h,091h,091h	; 7c71  ........
	defb 061h,061h,061h,061h,061h,061h,061h,061h	; 7c79  aaaaaaaa
	defb 061h,061h,061h,061h,061h,061h,061h,061h	; 7c81  aaaaaaaa
	defb 000h,000h,000h,000h,050h,050h,050h,0b5h	; 7c89  ....PPP.
	defb 050h,050h,050h,055h,0b5h,0b5h,0b5h,0b5h	; 7c91  PPPU....
	defb 091h,0f1h,0f1h,0f1h,0ffh,0ffh,0ffh,0ffh	; 7c99  ........
	defb 091h,091h,091h,091h,091h,0f1h,0f1h,0f1h	; 7ca1  ........
	defb 061h,061h,061h,061h,061h,051h,051h,051h	; 7ca9  aaaaaQQQ
	defb 061h,051h,051h,051h,055h,055h,055h,055h	; 7cb1  aQQQUUUU
	defb 011h,011h,011h,011h,011h,011h,021h,021h	; 7cb9  ......!!
	defb 070h,070h,070h,077h,077h,071h,071h,071h	; 7cc1  pppwwqqq
	defb 0b5h,0b5h,0b5h,0b5h,055h,051h,051h,051h	; 7cc9  ....UQQQ
	defb 0b5h,054h,054h,054h,042h,042h,042h,022h	; 7cd1  .TTTBBB"
	defb 022h,0f2h,0f2h,0f2h,0ffh,0ffh,0ffh,0ffh	; 7cd9  ".......
	defb 011h,021h,021h,021h,022h,0f2h,0f2h,0f2h	; 7ce1  .!!!"...
	defb 011h,021h,021h,021h,022h,052h,052h,052h	; 7ce9  .!!!"RRR
	defb 022h,052h,052h,052h,055h,055h,055h,055h	; 7cf1  "RRRUUUU
	defb 054h,054h,054h,054h,054h,054h,054h,054h	; 7cf9  TTTTTTTT
	defb 055h,095h,055h,095h,055h,054h,054h,054h	; 7d01  U.U.UTTT
	defb 0ffh,0f9h,0ffh,0f9h,0ffh,0f4h,0f4h,0f4h	; 7d09  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0f9h,0ffh,0f9h	; 7d11  ........
	defb 0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h	; 7d19  ........
	defb 051h,051h,051h,051h,051h,051h,051h,051h	; 7d21  QQQQQQQQ
	defb 041h,041h,041h,041h,041h,041h,051h,051h	; 7d29  AAAAAAQQ
	defb 0ffh,0f4h,0f4h,0f4h,044h,044h,044h,044h	; 7d31  ....DDDD
	defb 0f5h,0f5h,0f5h,0f5h,0f5h,0f4h,0f4h,0f4h	; 7d39  ........
	defb 051h,051h,051h,051h,051h,051h,054h,054h	; 7d41  QQQQQQTT
	defb 051h,041h,054h,054h,044h,044h,044h,044h	; 7d49  QATTDDDD
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 7d51  ........
	defb 00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh	; 7d59  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 7d61  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 7d69  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 7d71  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 7d79  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 7d81  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 7d89  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 7d91  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 7d99  ........
	defb 044h,044h,044h,044h,074h,074h,074h,077h	; 7da1  DDDDtttw
	defb 044h,044h,044h,044h,074h,074h,074h,077h	; 7da9  DDDDtttw
	defb 077h,074h,074h,074h,044h,044h,044h,044h	; 7db1  wtttDDDD
	defb 077h,074h,074h,074h,044h,044h,044h,044h	; 7db9  wtttDDDD
	defb 074h,074h,074h,077h,077h,077h,077h,077h	; 7dc1  tttwwwww
	defb 054h,054h,054h,054h,054h,054h,055h,095h	; 7dc9  TTTTTTU.
	defb 000h,000h,000h,0f0h,0f0h,0f0h,0f0h,0f0h	; 7dd1  ........
	defb 000h,000h,000h,0f0h,0f0h,0f0h,0f0h,0f0h	; 7dd9  ........
	defb 000h,000h,000h,0f0h,0f0h,0f0h,0f0h,0f0h	; 7de1  ........
	defb 000h,000h,000h,0f0h,0f0h,0f0h,0f0h,0f0h	; 7de9  ........
	defb 000h,000h,000h,0f0h,0f0h,0f0h,0f0h,0f0h	; 7df1  ........
	defb 000h,000h,000h,0f0h,0f0h,0f0h,0f0h,0f0h	; 7df9  ........
	defb 000h,000h,000h,0f0h,0f0h,0f0h,0f0h,0f0h	; 7e01  ........
	defb 000h,000h,000h,0f0h,0f0h,0f0h,0f0h,0f0h	; 7e09  ........
	defb 000h,000h,000h,0f0h,0f0h,0f0h,0f0h,0f0h	; 7e11  ........
	defb 000h,000h,000h,0f0h,0f0h,0f0h,0f0h,0f0h	; 7e19  ........
	defb 074h,074h,074h,077h,077h,077h,077h,077h	; 7e21  tttwwwww
	defb 077h,077h,077h,077h,077h,074h,074h,074h	; 7e29  wwwwwttt
	defb 077h,077h,077h,077h,077h,074h,074h,074h	; 7e31  wwwwwttt
	defb 044h,044h,044h,044h,044h,044h,0e4h,0e4h	; 7e39  DDDDDD..
	defb 044h,044h,0e4h,0e4h,0e4h,0e4h,0e4h,0e4h	; 7e41  DD......
	defb 0e4h,0e4h,0e4h,0e4h,044h,044h,044h,044h	; 7e49  ....DDDD
	defb 040h,040h,040h,040h,040h,040h,040h,040h	; 7e51  @@@@@@@@
	defb 000h,000h,000h,0f0h,0f0h,0f0h,0f0h,0f0h	; 7e59  ........
	defb 070h,070h,070h,070h,070h,070h,070h,070h	; 7e61  pppppppp
	defb 000h,000h,000h,0f0h,0f0h,0f0h,0f0h,0f0h	; 7e69  ........
	defb 000h,000h,000h,0f0h,0f0h,0f0h,0f0h,0f0h	; 7e71  ........
	defb 000h,000h,000h,0f0h,0f0h,0f0h,0f0h,0f0h	; 7e79  ........
	defb 000h,000h,000h,0f0h,0f0h,0f0h,0f0h,0f0h	; 7e81  ........
	defb 000h,000h,000h,0f0h,0f0h,0f0h,0f0h,0f0h	; 7e89  ........
	defb 000h,000h,000h,0f0h,0f0h,0f0h,0f0h,0f0h	; 7e91  ........
	defb 0ffh,0d0h,0d0h,0d0h,0d0h,0d0h,0d0h,0ffh	; 7e99  ........
	defb 0f0h,0d0h,0d0h,0d0h,0d0h,0d0h,0d0h,0f0h	; 7ea1  ........
	defb 024h,021h,021h,061h,031h,031h,036h,026h	; 7ea9  $!!a116&
	defb 000h,000h,000h,0f0h,0f0h,0f0h,0f0h,0f0h	; 7eb1  ........
	defb 000h,000h,000h,0f0h,0f0h,0f0h,0f0h,0f0h	; 7eb9  ........
	defb 024h,021h,021h,061h,031h,031h,036h,026h	; 7ec1  $!!a116&
	defb 000h,000h,000h,0f0h,0f0h,0f0h,0f0h,0f0h	; 7ec9  ........
	defb 044h,044h,044h,044h,0b4h,0b4h,0b4h,0bbh	; 7ed1  DDDD....
	defb 090h,090h,090h,090h,090h,090h,090h,090h	; 7ed9  ........
	defb 000h,000h,000h,0f0h,0f0h,0f0h,0f0h,0f0h	; 7ee1  ........
	defb 000h,000h,000h,0f0h,0f0h,0f0h,0f0h,0f0h	; 7ee9  ........
	defb 000h,000h,000h,0f0h,0f0h,0f0h,0f0h,0f0h	; 7ef1  ........
	defb 090h,090h,090h,090h,090h,090h,090h,090h	; 7ef9  ........
	defb 000h,000h,000h,0f0h,0f0h,0f0h,0f0h,0f0h	; 7f01  ........
	defb 009h,009h,009h,000h,000h,009h,009h,009h	; 7f09  ........
	defb 009h,009h,009h,000h,000h,009h,009h,009h	; 7f11  ........
	defb 009h,009h,009h,000h,000h,009h,009h,009h	; 7f19  ........
	defb 009h,009h,009h,000h,000h,009h,009h,009h	; 7f21  ........
	defb 047h,047h,047h,047h,047h,047h,047h,047h	; 7f29  GGGGGGGG
	defb 044h,044h,044h,044h,094h,094h,034h,034h	; 7f31  DDDD..44
	defb 03eh,03eh,03eh,03eh,03eh,034h,034h,034h	; 7f39  >>>>>444
	defb 044h,044h,044h,044h,044h,044h,034h,034h	; 7f41  DDDDDD44
	defb 0e4h,0e4h,0e4h,03eh,03eh,0e4h,0e4h,0e4h	; 7f49  ...>>...
	defb 044h,044h,044h,044h,044h,044h,0e4h,0e4h	; 7f51  DDDDDD..
	defb 0e4h,0e4h,0e4h,0e4h,044h,044h,044h,044h	; 7f59  ....DDDD
	defb 044h,044h,0e4h,0e4h,0e4h,0e4h,0e4h,0e4h	; 7f61  DD......
	defb 074h,074h,074h,074h,074h,074h,074h,074h	; 7f69  tttttttt
	defb 074h,074h,074h,074h,074h,074h,074h,074h	; 7f71  tttttttt
	defb 0eeh,0e4h,0e4h,0e4h,044h,044h,044h,044h	; 7f79  ....DDDD
	defb 011h,011h,011h,011h,011h,011h,041h,044h	; 7f81  ......AD
	defb 011h,011h,011h,011h,041h,044h,044h,044h	; 7f89  ....ADDD
	defb 011h,011h,041h,044h,044h,044h,044h,044h	; 7f91  ..ADDDDD
	defb 041h,044h,044h,044h,044h,044h,044h,044h	; 7f99  ADDDDDDD
	defb 044h,042h,042h,042h,042h,042h,042h,042h	; 7fa1  DBBBBBBB
	defb 011h,011h,041h,044h,044h,044h,044h,044h	; 7fa9  ..ADDDDD
	defb 041h,044h,044h,044h,044h,044h,044h,044h	; 7fb1  ADDDDDDD
	defb 011h,041h,041h,041h,044h,044h,044h,044h	; 7fb9  .AAADDDD
	defb 044h,042h,042h,042h,022h,042h,042h,044h	; 7fc1  DBBB"BBD
	defb 011h,011h,011h,011h,041h,041h,041h,044h	; 7fc9  ....AAAD
	defb 044h,042h,042h,042h,042h,042h,042h,042h	; 7fd1  DBBBBBBB
	defb 022h,042h,042h,042h,044h,044h,044h,044h	; 7fd9  "BBBDDDD
	defb 044h,044h,044h,044h,077h,077h,077h,077h	; 7fe1  DDDDwwww
	defb 077h,077h,077h,077h,044h,044h,044h,044h	; 7fe9  wwwwDDDD
	defb 044h,042h,042h,042h,072h,072h,072h,072h	; 7ff1  DBBBrrrr
	defb 044h,042h,042h,042h,072h,072h,072h,072h	; 7ff9  DBBBrrrr
	defb 072h,072h,072h,072h,072h,042h,042h,044h	; 8001  rrrrrBBD
	defb 022h,022h,022h,022h,022h,021h,021h,021h	; 8009  """""!!!
	defb 071h,071h,071h,071h,041h,041h,041h,044h	; 8011  qqqqAAAD
	defb 000h,000h,000h,000h,050h,050h,050h,055h	; 8019  ....PPPU
	defb 050h,050h,050h,055h,055h,085h,055h,055h	; 8021  PPPUU.UU
	defb 0f0h,0f0h,0f0h,0ffh,0ffh,0f1h,0f1h,0f1h	; 8029  ........
	defb 085h,055h,085h,055h,055h,051h,051h,051h	; 8031  .U.UUQQQ
	defb 055h,051h,051h,051h,011h,021h,021h,021h	; 8039  UQQQ.!!!
	defb 000h,000h,000h,000h,0f0h,0f0h,0f0h,0ffh	; 8041  ........
	defb 0f0h,0f0h,0f0h,0ffh,0ffh,0ffh,0ffh,0ffh	; 8049  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8051  ........
	defb 055h,055h,055h,055h,085h,055h,085h,055h	; 8059  UUUU.U.U
	defb 0ffh,0f1h,0f1h,0f1h,011h,041h,041h,041h	; 8061  .....AAA
	defb 0ffh,0f9h,0ffh,0f9h,0ffh,0f1h,0f1h,0f1h	; 8069  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 8071  ........
	defb 055h,055h,055h,055h,055h,055h,055h,055h	; 8079  UUUUUUUU
	defb 011h,041h,041h,041h,044h,044h,044h,044h	; 8081  .AAADDDD
	defb 055h,051h,051h,051h,011h,041h,041h,041h	; 8089  UQQQ.AAA
	defb 011h,041h,041h,041h,044h,044h,044h,044h	; 8091  .AAADDDD
	defb 074h,074h,074h,074h,074h,074h,074h,074h	; 8099  tttttttt
	defb 074h,074h,074h,074h,074h,074h,074h,074h	; 80a1  tttttttt
	defb 074h,074h,074h,074h,074h,074h,074h,074h	; 80a9  tttttttt
	defb 074h,074h,074h,074h,074h,074h,074h,074h	; 80b1  tttttttt
	defb 0b0h,0b0h,0b0h,0b0h,070h,070h,070h,070h	; 80b9  ....pppp
	defb 000h,000h,000h,000h,090h,090h,090h,099h	; 80c1  ........
	defb 090h,090h,090h,099h,099h,099h,099h,099h	; 80c9  ........
	defb 099h,099h,099h,099h,099h,099h,099h,099h	; 80d1  ........
	defb 098h,098h,098h,088h,088h,088h,088h,088h	; 80d9  ........
	defb 099h,099h,099h,099h,098h,098h,098h,088h	; 80e1  ........
	defb 000h,000h,000h,000h,080h,080h,080h,088h	; 80e9  ........
	defb 080h,080h,080h,088h,088h,088h,088h,088h	; 80f1  ........
	defb 088h,088h,088h,088h,088h,088h,088h,088h	; 80f9  ........
	defb 088h,088h,0b8h,0b8h,0b8h,0b8h,0b8h,0b8h	; 8101  ........
	defb 088h,088h,088h,088h,0b8h,0b8h,0b8h,0bbh	; 8109  ........
	defb 088h,088h,088h,0b8h,0b8h,0b8h,0b8h,0b8h	; 8111  ........
	defb 0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh	; 8119  ........
	defb 0bbh,0bbh,0b8h,0b8h,0b8h,0b8h,0b8h,0b8h	; 8121  ........
	defb 0b8h,0b8h,0b8h,0b8h,0b8h,088h,088h,088h	; 8129  ........
	defb 0bbh,0bbh,0bbh,0bbh,0bbh,0b8h,0b8h,0b8h	; 8131  ........
	defb 0b8h,0b8h,0b8h,0b8h,0b8h,0b8h,0b8h,0b8h	; 8139  ........
	defb 0bbh,0b6h,0b6h,0b6h,066h,066h,066h,066h	; 8141  ....ffff
	defb 0bbh,0bbh,0bbh,0bbh,0bbh,0b6h,0b6h,0b6h	; 8149  ........
	defb 088h,084h,084h,084h,044h,044h,044h,044h	; 8151  ....DDDD
	defb 088h,088h,088h,088h,088h,084h,084h,084h	; 8159  ........
	defb 0b8h,0b8h,0b8h,0b8h,088h,088h,088h,088h	; 8161  ........
	defb 0bbh,0b4h,0b4h,0b4h,044h,044h,044h,044h	; 8169  ....DDDD
	defb 0bbh,0bbh,0bbh,0bbh,0bbh,0b4h,0b4h,0b4h	; 8171  ........
	defb 066h,066h,066h,066h,066h,064h,064h,064h	; 8179  fffffddd
	defb 066h,064h,064h,064h,044h,044h,044h,044h	; 8181  fdddDDDD
	defb 0a4h,0a4h,0a6h,0a6h,0a6h,0a6h,0a8h,0a8h	; 8189  ........
	defb 0a4h,0a4h,0a6h,0a6h,0a6h,0a6h,0a8h,0a8h	; 8191  ........
	defb 0a8h,098h,098h,098h,098h,084h,084h,064h	; 8199  .......d
	defb 086h,086h,086h,086h,086h,084h,084h,064h	; 81a1  .......d
	defb 044h,044h,044h,044h,044h,044h,094h,094h	; 81a9  DDDDDD..
	defb 044h,044h,044h,044h,044h,084h,084h,084h	; 81b1  DDDDD...
	defb 043h,0e4h,0e4h,0e4h,0e1h,0e1h,0e4h,0c4h	; 81b9  C.......
	defb 042h,042h,042h,042h,0e2h,0e2h,042h,042h	; 81c1  BBBB..BB
	defb 088h,088h,088h,088h,0b8h,0b8h,0b8h,0b8h	; 81c9  ........
	defb 0b8h,0b8h,0b8h,0b8h,0b8h,0b8h,0b8h,0b8h	; 81d1  ........
	defb 0b8h,0b8h,0b8h,0b8h,0b8h,0b8h,0b8h,0b8h	; 81d9  ........
	defb 099h,099h,099h,099h,096h,096h,096h,066h	; 81e1  .......f
	defb 0b8h,0b8h,0b8h,0b8h,0b8h,0b8h,0b8h,0b8h	; 81e9  ........
	defb 066h,066h,066h,066h,066h,066h,066h,066h	; 81f1  ffffffff
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 81f9  ........
	defb 066h,060h,060h,060h,000h,000h,000h,000h	; 8201  f```....
	defb 044h,044h,044h,044h,074h,074h,074h,077h	; 8209  DDDDtttw
	defb 077h,077h,077h,044h,077h,077h,077h,077h	; 8211  wwwDwwww
	defb 077h,077h,077h,044h,074h,074h,074h,074h	; 8219  wwwDtttt
	defb 077h,077h,077h,077h,077h,077h,077h,044h	; 8221  wwwwwwwD
	defb 074h,074h,074h,074h,074h,074h,074h,074h	; 8229  tttttttt
	defb 074h,074h,074h,077h,077h,077h,077h,077h	; 8231  tttwwwww
	defb 077h,077h,077h,077h,044h,044h,044h,044h	; 8239  wwwwDDDD
	defb 074h,074h,074h,044h,044h,044h,044h,044h	; 8241  tttDDDDD
	defb 074h,074h,074h,074h,074h,074h,074h,074h	; 8249  tttttttt
	defb 041h,041h,041h,044h,044h,044h,044h,044h	; 8251  AAADDDDD
	defb 011h,011h,011h,011h,041h,041h,041h,044h	; 8259  ....AAAD
	defb 041h,041h,041h,041h,041h,041h,041h,041h	; 8261  AAAAAAAA
	defb 041h,041h,041h,041h,041h,041h,071h,071h	; 8269  AAAAAAqq
	defb 044h,044h,044h,044h,074h,074h,075h,075h	; 8271  DDDDttuu
	defb 044h,044h,044h,054h,054h,054h,054h,054h	; 8279  DDDTTTTT
	defb 044h,044h,044h,044h,044h,054h,054h,055h	; 8281  DDDDDTTU
	defb 071h,071h,071h,071h,071h,071h,071h,011h	; 8289  qqqqqqq.
	defb 075h,075h,075h,075h,075h,075h,075h,051h	; 8291  uuuuuuuQ
	defb 075h,075h,075h,075h,054h,054h,054h,044h	; 8299  uuuuTTTD
	defb 054h,054h,054h,044h,044h,044h,044h,044h	; 82a1  TTTDDDDD
	defb 054h,054h,054h,054h,075h,075h,075h,075h	; 82a9  TTTTuuuu
	defb 055h,051h,051h,051h,051h,051h,051h,051h	; 82b1  UQQQQQQQ
	defb 075h,075h,075h,075h,075h,075h,075h,075h	; 82b9  uuuuuuuu
	defb 054h,054h,054h,044h,044h,044h,044h,044h	; 82c1  TTTDDDDD
	defb 055h,051h,051h,051h,011h,011h,011h,011h	; 82c9  UQQQ....
	defb 074h,077h,077h,077h,074h,074h,074h,044h	; 82d1  twwwtttD
	defb 071h,071h,071h,071h,071h,071h,071h,071h	; 82d9  qqqqqqqq
	defb 075h,075h,075h,075h,075h,051h,051h,051h	; 82e1  uuuuuQQQ
	defb 044h,044h,044h,044h,054h,055h,055h,055h	; 82e9  DDDDTUUU
	defb 077h,077h,077h,077h,077h,071h,071h,071h	; 82f1  wwwwwqqq
	defb 077h,070h,070h,010h,010h,010h,010h,010h	; 82f9  wpp.....
	defb 075h,075h,075h,075h,075h,075h,075h,075h	; 8301  uuuuuuuu
	defb 055h,055h,055h,055h,055h,055h,055h,055h	; 8309  UUUUUUUU
	defb 011h,011h,011h,011h,0a1h,0a1h,0a1h,0aah	; 8311  ........
	defb 0b1h,0b1h,0b1h,0bbh,0bah,0bah,0bah,0aah	; 8319  ........
	defb 0b4h,0b4h,0b4h,0bbh,0b1h,0b1h,0b1h,0b1h	; 8321  ........
	defb 044h,044h,044h,044h,0b4h,0b4h,0b4h,0bbh	; 8329  DDDD....
	defb 0a1h,0a1h,0a1h,0aah,0a1h,0a1h,0a1h,0a1h	; 8331  ........
	defb 0a1h,0a1h,0a1h,0a1h,0aah,0aah,0aah,0aah	; 8339  ........
	defb 0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h	; 8341  ........
	defb 0bah,0bah,0bah,0aah,0aah,0aah,0aah,0aah	; 8349  ........
	defb 0bbh,0bbh,0bbh,0bbh,0bah,0bah,0bah,0aah	; 8351  ........
	defb 0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h	; 8359  ........
	defb 0b4h,0b4h,0b4h,0bbh,0ebh,0ebh,0ebh,0eeh	; 8361  ........
	defb 0eeh,0eeh,0eeh,0eeh,0e1h,0e1h,0e1h,0e1h	; 8369  ........
	defb 0eeh,0eeh,0eeh,0eeh,0eeh,0ebh,0ebh,0ebh	; 8371  ........
	defb 044h,044h,044h,044h,0b4h,0b4h,0b4h,0bbh	; 8379  DDDD....
	defb 0a1h,0a1h,0a1h,0a1h,011h,011h,011h,011h	; 8381  ........
	defb 0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h	; 8389  ........
	defb 0bah,0b1h,0a1h,0a1h,011h,011h,011h,011h	; 8391  ........
	defb 044h,044h,044h,044h,0b4h,041h,0b1h,0b1h	; 8399  DDDD.A..
	defb 0aah,0a4h,0a4h,0a4h,044h,044h,044h,044h	; 83a1  ....DDDD
	defb 0a1h,0a1h,0a1h,0a1h,0a1h,0a4h,0a4h,0a4h	; 83a9  ........
	defb 070h,070h,070h,070h,070h,070h,070h,070h	; 83b1  pppppppp
	defb 054h,054h,054h,054h,054h,054h,054h,054h	; 83b9  TTTTTTTT
	defb 0d4h,0d4h,0d4h,0d4h,0d4h,0d4h,0d4h,0d4h	; 83c1  ........
	defb 0d4h,0d4h,0d4h,0d4h,0d4h,0d4h,0d4h,0d4h	; 83c9  ........
	defb 0d4h,0d4h,0d4h,0d4h,0d4h,0d4h,0d4h,0d4h	; 83d1  ........
	defb 0d4h,0d4h,0d4h,0d4h,0d4h,0d4h,0d4h,0d4h	; 83d9  ........
	defb 0d4h,0d4h,0d4h,0d4h,0d4h,0d4h,0d4h,0d4h	; 83e1  ........
	defb 0d4h,0d4h,0d4h,0d4h,0d4h,0d4h,0d4h,0d4h	; 83e9  ........
	defb 0d4h,0d4h,0d4h,0d4h,0d4h,0d4h,0d4h,0d4h	; 83f1  ........
	defb 0d4h,0d4h,0d4h,0d4h,0d4h,0d4h,0d4h,0d4h	; 83f9  ........
	defb 0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh	; 8401  ........
	defb 0ddh,0ddh,0ddh,0ddh,0ddh,0ddh,0ddh,0ddh	; 8409  ........
	defb 047h,047h,047h,047h,047h,047h,047h,047h	; 8411  GGGGGGGG
	defb 0ffh,01fh,01fh,01fh,01fh,012h,012h,012h	; 8419  ........
	defb 040h,040h,040h,040h,040h,040h,040h,040h	; 8421  @@@@@@@@
	defb 040h,040h,040h,040h,040h,040h,040h,040h	; 8429  @@@@@@@@
	defb 044h,044h,0e4h,0e4h,0e4h,0e4h,034h,034h	; 8431  DD....44
	defb 034h,034h,034h,034h,034h,034h,044h,044h	; 8439  444444DD
	defb 044h,044h,044h,044h,094h,094h,024h,024h	; 8441  DDDD..$$
	defb 024h,024h,024h,024h,024h,024h,024h,024h	; 8449  $$$$$$$$

; ----------------------------------------------------------------------
; DATOS sprites: 55 sprites de 16 x 16
;   0x8451..0x8b31  (1760 bytes)
DATA_sprites:
	defb 000h,000h,000h,010h,018h,01ch,01eh,01fh,09fh,03eh,008h,002h,000h,000h,000h,000h	; 8451  .........>......
	defb 000h,000h,000h,000h,000h,006h,0ech,0f8h,0c0h,000h,000h,000h,000h,020h,000h,000h	; 8461  ............. ..
	defb 000h,000h,000h,000h,000h,000h,000h,0e0h,060h,001h,007h,001h,000h,000h,000h,000h	; 8471  ........`.......
	defb 000h,000h,000h,000h,000h,038h,010h,000h,030h,0f0h,0f0h,0f0h,070h,010h,000h,000h	; 8481  .....8..0...p...
	defb 000h,000h,000h,000h,000h,000h,000h,001h,03fh,05fh,00fh,007h,001h,000h,000h,000h	; 8491  ........?_......
	defb 000h,000h,000h,008h,008h,040h,0d0h,0f0h,0e0h,0c0h,0c0h,080h,080h,000h,000h,020h	; 84a1  .....@......... 
	defb 000h,000h,000h,000h,000h,000h,001h,00eh,040h,020h,010h,000h,000h,000h,000h,000h	; 84b1  ........@ ......
	defb 000h,000h,000h,000h,010h,030h,020h,000h,010h,030h,030h,070h,070h,070h,030h,010h	; 84c1  .....0 ..00ppp0.
	defb 000h,000h,000h,000h,008h,00ch,04eh,00fh,00fh,01fh,00fh,000h,004h,000h,000h,000h	; 84d1  ......N.........
	defb 000h,000h,000h,000h,000h,000h,073h,0f6h,0fch,0e0h,000h,000h,000h,000h,000h,080h	; 84e1  ......s.........
	defb 000h,000h,000h,000h,000h,070h,031h,030h,010h,000h,000h,007h,003h,001h,000h,000h	; 84f1  .....p10........
	defb 000h,000h,000h,000h,000h,000h,08ch,008h,000h,018h,0f0h,0f0h,0e0h,0e0h,0c0h,040h	; 8501  ...............@
	defb 000h,000h,000h,000h,00fh,0ffh,0ffh,03fh,00fh,003h,000h,000h,000h,000h,000h,000h	; 8511  .......?........
	defb 000h,000h,006h,03eh,0fch,0f8h,0f8h,0f8h,0f8h,0f8h,078h,018h,000h,000h,000h,000h	; 8521  ...>......x.....
	defb 000h,000h,000h,000h,000h,000h,000h,001h,003h,004h,000h,000h,000h,000h,000h,000h	; 8531  ................
	defb 000h,000h,000h,000h,000h,000h,020h,0c0h,080h,000h,000h,000h,000h,000h,000h,000h	; 8541  ...... .........
	defb 000h,000h,000h,000h,008h,00ch,00eh,00fh,04fh,01fh,004h,001h,000h,000h,000h,000h	; 8551  ........O.......
	defb 000h,000h,000h,000h,000h,00ch,0f8h,0f0h,0c0h,000h,000h,000h,020h,000h,000h,000h	; 8561  ............ ...
	defb 000h,000h,000h,000h,000h,000h,000h,070h,030h,000h,003h,000h,000h,000h,000h,000h	; 8571  .......p0.......
	defb 000h,000h,000h,000h,000h,030h,000h,000h,030h,0f0h,0f0h,0f0h,010h,000h,000h,000h	; 8581  .....0..0.......
	defb 000h,000h,000h,000h,000h,000h,000h,003h,01fh,02fh,007h,003h,000h,000h,000h,000h	; 8591  ........./......
	defb 000h,000h,000h,000h,010h,010h,080h,0a0h,0e0h,0c0h,080h,080h,000h,000h,040h,000h	; 85a1  ..............@.
	defb 000h,000h,000h,000h,000h,000h,003h,00ch,020h,010h,000h,000h,000h,000h,000h,000h	; 85b1  ........ .......
	defb 000h,000h,000h,000h,000h,020h,060h,040h,000h,020h,060h,060h,0e0h,060h,020h,000h	; 85c1  ..... `@. ``.` .
	defb 000h,000h,000h,000h,000h,004h,026h,007h,017h,00fh,004h,000h,002h,000h,000h,000h	; 85d1  ......&.........
	defb 000h,000h,000h,000h,000h,000h,066h,0ech,0f8h,080h,000h,000h,000h,000h,080h,000h	; 85e1  ......f.........
	defb 000h,000h,000h,000h,000h,038h,019h,018h,008h,000h,003h,003h,001h,000h,000h,000h	; 85f1  .....8..........
	defb 000h,000h,000h,000h,000h,000h,098h,010h,000h,070h,0f0h,0e0h,0e0h,0c0h,040h,000h	; 8601  .........p....@.
	defb 000h,000h,000h,000h,000h,008h,00ch,00eh,02fh,00fh,004h,001h,000h,000h,000h,000h	; 8611  ......../.......
	defb 000h,000h,000h,000h,000h,000h,018h,0f0h,0c0h,000h,000h,000h,040h,000h,000h,000h	; 8621  ............@...
	defb 000h,000h,000h,000h,000h,000h,000h,030h,010h,000h,003h,000h,000h,000h,000h,000h	; 8631  .......0........
	defb 000h,000h,000h,000h,000h,000h,060h,000h,020h,0e0h,0e0h,0e0h,020h,000h,000h,000h	; 8641  ......`. ... ...
	defb 000h,000h,000h,000h,000h,000h,000h,001h,003h,01fh,02fh,007h,000h,000h,000h,000h	; 8651  ........../.....
	defb 000h,000h,000h,000h,000h,020h,020h,000h,0c0h,080h,000h,000h,000h,080h,000h,000h	; 8661  .....  .........
	defb 000h,000h,000h,000h,000h,000h,000h,002h,00ch,020h,010h,000h,001h,000h,000h,000h	; 8671  ......... ......
	defb 000h,000h,000h,000h,000h,000h,040h,0c0h,000h,040h,0c0h,0c0h,0c0h,040h,000h,000h	; 8681  ......@..@...@..
	defb 000h,000h,000h,000h,000h,000h,004h,016h,007h,00fh,004h,000h,000h,001h,000h,000h	; 8691  ................
	defb 000h,000h,000h,000h,000h,000h,000h,04ch,0f8h,090h,000h,000h,000h,000h,000h,000h	; 86a1  .......L........
	defb 000h,000h,000h,000h,000h,000h,018h,009h,008h,000h,003h,003h,001h,000h,000h,000h	; 86b1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,0b0h,000h,060h,0e0h,0c0h,0c0h,080h,000h,000h	; 86c1  .........`......
	defb 000h,000h,000h,008h,00fh,01eh,01ch,039h,03fh,04fh,0bfh,0c0h,000h,000h,000h,000h	; 86d1  .......9?O......
	defb 000h,020h,060h,0a0h,020h,020h,060h,0f8h,0feh,0ffh,0c0h,000h,000h,000h,000h,000h	; 86e1  . `.  `.........
	defb 000h,000h,000h,000h,009h,00eh,01ch,01fh,027h,05fh,060h,000h,000h,000h,000h,000h	; 86f1  ........'_`.....
	defb 000h,000h,040h,0c0h,040h,040h,0c0h,0e0h,0f8h,0feh,000h,000h,000h,000h,000h,000h	; 8701  ..@.@@..........
	defb 000h,000h,000h,000h,001h,00ah,00ch,01fh,02fh,030h,000h,000h,000h,000h,000h,000h	; 8711  ......../0......
	defb 000h,000h,000h,080h,080h,080h,080h,0e0h,0f8h,000h,000h,000h,000h,000h,000h,000h	; 8721  ................
	defb 000h,000h,002h,007h,008h,010h,010h,020h,060h,0f0h,0ffh,0feh,078h,00fh,002h,000h	; 8731  ....... `...x...
	defb 000h,000h,000h,000h,0f0h,038h,03ch,038h,078h,0f0h,0e0h,040h,080h,000h,000h,000h	; 8741  .....8<8x..@....
	defb 000h,000h,000h,001h,003h,004h,008h,008h,018h,03fh,03fh,01eh,003h,001h,000h,000h	; 8751  .........??.....
	defb 000h,000h,000h,000h,0e0h,078h,03ch,038h,078h,0f0h,020h,040h,080h,000h,000h,000h	; 8761  .....x<8x. @....
	defb 000h,000h,000h,000h,001h,003h,004h,008h,018h,01fh,00eh,003h,001h,000h,000h,000h	; 8771  ................
	defb 000h,000h,000h,000h,000h,0e0h,070h,038h,070h,0a0h,040h,080h,000h,000h,000h,000h	; 8781  ......p8p.@.....
	defb 000h,000h,000h,008h,009h,012h,010h,020h,020h,040h,0bfh,0c0h,000h,000h,000h,000h	; 8791  .......  @......
	defb 000h,020h,060h,080h,020h,000h,020h,018h,002h,03fh,0c0h,000h,000h,000h,000h,000h	; 87a1  . `. . ..?......
	defb 000h,000h,000h,000h,000h,000h,002h,001h,000h,000h,000h,000h,000h,000h,000h,000h	; 87b1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,0c0h,0e0h,010h,000h,000h,000h,000h,000h,000h	; 87c1  ................
	defb 000h,000h,010h,008h,004h,002h,001h,080h,020h,000h,002h,000h,000h,000h,000h,000h	; 87d1  ........ .......
	defb 000h,000h,000h,000h,006h,0c4h,008h,008h,008h,008h,008h,008h,028h,000h,000h,000h	; 87e1  ............(...
	defb 000h,000h,000h,010h,010h,010h,0f0h,070h,000h,003h,001h,000h,000h,000h,000h,000h	; 87f1  .......p........
	defb 000h,000h,000h,000h,038h,010h,000h,030h,0f0h,0f0h,0f0h,070h,010h,000h,000h,000h	; 8801  ....8..0...p....
	defb 000h,000h,000h,000h,000h,000h,000h,001h,03eh,040h,000h,004h,001h,000h,000h,000h	; 8811  ........>@......
	defb 000h,000h,000h,008h,008h,040h,090h,010h,010h,010h,010h,010h,010h,010h,010h,030h	; 8821  .....@.........0
	defb 000h,000h,000h,000h,000h,000h,001h,00eh,040h,020h,010h,000h,000h,000h,000h,000h	; 8831  ........@ ......
	defb 000h,000h,000h,000h,010h,030h,020h,000h,000h,020h,020h,060h,060h,060h,020h,000h	; 8841  .....0 ..  ``` .
	defb 000h,000h,000h,000h,008h,004h,042h,001h,000h,010h,000h,000h,004h,000h,000h,000h	; 8851  ......B.........
	defb 000h,000h,000h,000h,000h,000h,073h,082h,004h,008h,010h,010h,020h,020h,040h,0c0h	; 8861  ......s.....  @.
	defb 000h,000h,000h,000h,000h,070h,031h,030h,010h,000h,000h,007h,003h,001h,000h,000h	; 8871  .....p10........
	defb 000h,000h,000h,000h,000h,000h,08ch,008h,000h,010h,0e0h,0e0h,0c0h,0c0h,080h,000h	; 8881  ................
	defb 000h,000h,000h,000h,000h,018h,04ah,0a0h,064h,084h,014h,032h,04eh,083h,049h,042h	; 8891  ......J.d..2N.IB
	defb 000h,000h,000h,000h,000h,00ch,034h,040h,02eh,02bh,042h,034h,051h,08ah,0c1h,092h	; 88a1  ......4@.+B4Q...
	defb 001h,001h,001h,003h,003h,003h,007h,00bh,00bh,00bh,00bh,009h,00bh,00bh,00dh,00dh	; 88b1  ................
	defb 080h,080h,080h,0c0h,0c0h,0c0h,0e0h,0d0h,0d0h,0d0h,0d0h,090h,0d0h,0d0h,0b0h,0b0h	; 88c1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,009h,017h,01fh,03ch,06eh,000h,000h	; 88d1  ............<n..
	defb 000h,000h,001h,003h,005h,009h,016h,03eh,07eh,0f9h,0ffh,080h,000h,000h,000h,000h	; 88e1  .......>~.......
	defb 000h,003h,00ch,032h,049h,022h,04ch,070h,000h,000h,000h,000h,000h,000h,000h,000h	; 88f1  ...2I"Lp........
	defb 000h,0e0h,040h,080h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8901  ..@.............
	defb 040h,0a0h,014h,00ah,041h,0a0h,014h,00ah,041h,0a0h,014h,00ah,001h,000h,000h,000h	; 8911  @...A...A.......
	defb 000h,000h,000h,000h,040h,0a0h,014h,00ah,041h,0a0h,014h,00ah,041h,0a0h,014h,00ah	; 8921  ....@...A...A...
	defb 080h,040h,028h,014h,082h,041h,028h,014h,082h,041h,028h,014h,002h,001h,000h,000h	; 8931  .@(..A(..A(.....
	defb 000h,000h,000h,000h,080h,040h,028h,014h,082h,041h,028h,014h,082h,041h,028h,014h	; 8941  .....@(..A(..A(.
	defb 003h,00fh,03fh,0ffh,03fh,00fh,003h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8951  ..?.?...........
	defb 0c0h,0f0h,0fch,0ffh,0fch,0f3h,0cfh,03fh,03fh,00fh,003h,000h,000h,000h,000h,000h	; 8961  .......??.......
	defb 0c0h,0f0h,0fch,0ffh,0feh,0feh,0feh,0feh,03eh,0ceh,0f2h,0ech,000h,000h,000h,000h	; 8971  ........>.......
	defb 000h,000h,000h,000h,0c0h,0f0h,0fch,0ffh,0ffh,0ffh,0ffh,0ffh,03fh,0cfh,0f3h,0fch	; 8981  ............?...
	defb 000h,001h,003h,003h,001h,002h,00bh,033h,01fh,043h,021h,01fh,001h,002h,004h,004h	; 8991  .......3.C!.....
	defb 000h,080h,0c0h,0c0h,080h,058h,0c6h,0feh,0c6h,0cch,030h,0c0h,0b0h,048h,020h,020h	; 89a1  .....X....0..H  
	defb 000h,000h,002h,002h,021h,019h,026h,01ch,000h,046h,018h,062h,08ah,024h,024h,010h	; 89b1  ....!.&..F.b.$$.
	defb 000h,000h,028h,021h,046h,018h,062h,000h,038h,065h,098h,084h,050h,040h,000h,000h	; 89c1  ..(!F.b.8e..P@..
	defb 000h,000h,000h,000h,001h,015h,000h,014h,020h,006h,018h,002h,00ah,000h,000h,000h	; 89d1  ........ .......
	defb 000h,000h,000h,000h,040h,010h,060h,008h,028h,060h,098h,080h,040h,000h,000h,000h	; 89e1  ....@.`.(`..@...
	defb 000h,000h,000h,00ah,004h,023h,016h,005h,02ah,00ah,012h,00ch,008h,000h,000h,000h	; 89f1  .....#..*.......
	defb 000h,000h,000h,020h,0c0h,058h,060h,0a8h,0c0h,020h,090h,080h,060h,000h,000h,000h	; 8a01  ... .X`.. ..`...
	defb 000h,000h,012h,00bh,004h,02ah,01ch,018h,028h,05ah,057h,02ch,028h,002h,000h,000h	; 8a11  .....*..(ZW,(...
	defb 000h,000h,010h,020h,0e4h,098h,068h,038h,040h,076h,0d0h,088h,028h,0a0h,000h,000h	; 8a21  ... ..h8@v..(...
	defb 000h,00ch,033h,0aah,044h,022h,0dch,000h,0a8h,0eah,072h,0ach,02ch,0aeh,04ah,000h	; 8a31  ..3.D"....r.,.J.
	defb 050h,0c2h,01ch,02dh,0c7h,018h,063h,00ch,041h,026h,092h,08ah,06dh,068h,088h,060h	; 8a41  P..-..c.A&..mh.`
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h	; 8a51  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,03dh,0fbh	; 8a61  ..............=.
	defb 007h,01fh,03fh,02fh,02bh,02ah,01ah,006h,001h,000h,000h,000h,000h,000h,000h,000h	; 8a71  ..?/+*..........
	defb 0f7h,0ffh,0ffh,0fbh,0f7h,0efh,0bfh,0afh,0a3h,070h,01ch,007h,001h,000h,000h,000h	; 8a81  .........p......
	defb 000h,000h,000h,000h,000h,00eh,0dfh,0bfh,07dh,0fbh,03fh,00eh,0cdh,0fbh,0f7h,0eeh	; 8a91  ........}.?.....
	defb 000h,000h,000h,000h,000h,000h,080h,0e2h,0d6h,0adh,05bh,0b6h,0cdh,0f3h,0fch,07fh	; 8aa1  ..........[.....
	defb 0dfh,0ffh,077h,061h,0e0h,060h,020h,030h,018h,00eh,003h,000h,000h,000h,000h,000h	; 8ab1  ..wa.` 0........
	defb 09fh,0e6h,0fdh,0fbh,077h,03fh,01fh,01fh,01bh,01ah,0bah,0f6h,001h,000h,000h,000h	; 8ac1  ....w?..........
	defb 080h,0a0h,068h,0d8h,0b8h,06bh,0dch,03eh,07fh,0ffh,0feh,0fdh,0fbh,0f7h,0ffh,0ffh	; 8ad1  ..h..k.>........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,0c0h,0c0h,0e0h,0e0h,0e0h	; 8ae1  ................
	defb 0ffh,0ffh,0beh,0afh,0abh,06bh,01bh,006h,000h,000h,000h,000h,000h,000h,000h,000h	; 8af1  .....k..........
	defb 0a0h,060h,0e0h,0c0h,0c0h,080h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8b01  .`..............
	defb 000h,000h,000h,000h,004h,001h,002h,008h,002h,001h,004h,001h,000h,000h,000h,000h	; 8b11  ................
	defb 000h,000h,000h,000h,040h,000h,0a0h,040h,000h,040h,020h,000h,000h,000h,000h,000h	; 8b21  ....@..@.@ .....

; ----------------------------------------------------------------------
; DATOS resto_8b31: Un cero: el programa copia 0x6E0 bytes y los mapas
;   empiezan uno despues
;   0x8b31..0x8b32  (1 bytes)
DATA_resto_8b31:
	defb 07fh	; 8b31

; ----------------------------------------------------------------------
; DATOS trozo_1: 22 tiras de 41 casillas: el edificio rojo con su puerta
;   0x8b32..0x8eb8  (902 bytes)
DATA_trozo_1:
	defb 08eh,08fh,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,0b2h,0b3h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b5h,0b6h	; 8b32  .........................................
	defb 093h,094h,091h,092h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,0b2h,0b3h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b5h,0b6h	; 8b5b  .........................................
	defb 093h,094h,095h,095h,095h,095h,091h,092h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,0b2h,0b3h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b5h,0b6h	; 8b84  .........................................
	defb 0c1h,094h,095h,095h,095h,095h,095h,095h,095h,097h,091h,092h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,090h,0b2h,0b3h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b5h,0b6h	; 8bad  .........................................
	defb 0c1h,0c0h,040h,095h,095h,095h,095h,095h,097h,095h,096h,099h,095h,095h,091h,092h,090h,090h,090h,090h,090h,090h,090h,090h,0b2h,0b3h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b5h,0b6h	; 8bd6  ..@......................................
	defb 0c1h,0c0h,040h,040h,040h,095h,095h,095h,097h,098h,099h,0b3h,097h,09ah,09bh,095h,095h,095h,091h,092h,090h,090h,090h,090h,0b2h,0b3h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b5h,0b6h	; 8bff  ..@@@....................................
	defb 0c1h,0c0h,040h,040h,040h,040h,040h,095h,095h,095h,09ch,09dh,099h,09eh,09fh,0b3h,097h,095h,095h,095h,095h,095h,091h,092h,0b2h,0b3h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b5h,0b6h	; 8c28  ..@@@@@..................................
	defb 0c1h,0c0h,040h,040h,040h,040h,040h,040h,040h,0a0h,0a1h,095h,095h,0a2h,099h,0b4h,0b4h,09eh,09fh,0b3h,097h,095h,095h,095h,095h,095h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b5h,0b6h	; 8c51  ..@@@@@@@................................
	defb 0c1h,0c0h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,0a0h,0a1h,095h,099h,0b4h,0b4h,0a5h,0a6h,0a3h,0f6h,095h,095h,095h,095h,095h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b5h,0b6h	; 8c7a  ..@@@@@@@@@@@............................
	defb 0c1h,0c0h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,0a0h,0a4h,0a5h,0a6h,040h,040h,03dh,0f6h,0afh,095h,095h,095h,095h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b5h,0b6h	; 8ca3  ..@@@@@@@@@@@@@@@....@@=.................
	defb 0c1h,0c0h,040h,040h,040h,03dh,03eh,062h,060h,040h,040h,040h,040h,040h,040h,040h,040h,040h,0a7h,0a8h,040h,040h,040h,03dh,03eh,03fh,0f6h,0b0h,097h,095h,095h,095h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b5h,0b6h	; 8ccc  ..@@@=>b`@@@@@@@@@..@@@=>?...............
	defb 0c1h,0c0h,040h,040h,040h,03dh,03eh,03fh,040h,040h,061h,062h,060h,040h,040h,040h,040h,040h,0abh,0ach,0a9h,0aah,040h,03dh,03eh,03fh,040h,040h,0f6h,0b1h,09ch,095h,095h,095h,0b4h,0b4h,0b4h,0b4h,0b4h,0b5h,0b6h	; 8cf5  ..@@@=>?@@ab`@@@@@....@=>?@@.............
	defb 001h,002h,040h,040h,040h,03dh,03eh,03fh,040h,040h,040h,040h,040h,040h,061h,062h,060h,040h,040h,040h,0adh,0aeh,040h,03dh,03eh,03fh,040h,040h,040h,040h,0a4h,095h,095h,095h,095h,095h,0b4h,0b4h,0b4h,0b5h,0b6h	; 8d1e  ..@@@=>?@@@@@@ab`@@@..@=>?@@@@...........
	defb 003h,004h,005h,006h,040h,03dh,03eh,03fh,040h,040h,040h,040h,040h,040h,040h,040h,02ah,02bh,061h,062h,060h,040h,040h,03dh,03eh,03fh,0abh,0ach,040h,040h,0a7h,0a8h,040h,0a0h,0a1h,095h,095h,095h,0b4h,0b5h,0b6h	; 8d47  ....@=>?@@@@@@@@*+ab`@@=>?..@@..@........
	defb 0c1h,0c0h,009h,00ah,00bh,00ch,015h,040h,061h,062h,040h,040h,040h,040h,02ah,02bh,02ah,03ah,03ch,02dh,040h,040h,061h,062h,03eh,03fh,040h,040h,0adh,0aeh,040h,040h,0a9h,0aah,040h,040h,040h,0a0h,0a1h,0b5h,0b6h	; 8d70  .......@ab@@@@*+*:<-@@ab>?@@..@@..@@@....
	defb 0c1h,0c0h,040h,040h,017h,018h,019h,0d7h,02fh,040h,040h,040h,061h,062h,040h,063h,0ech,0ech,03ch,02dh,02ah,02bh,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,0fah,0fbh	; 8d99  ..@@..../@@@ab@c..<-*+@@@@@@@@@@@@@@@@@..
	defb 0c1h,0c0h,040h,040h,040h,03dh,060h,01ch,01dh,016h,0edh,040h,040h,03dh,03eh,03fh,040h,040h,02ch,02dh,02ah,03ah,03ch,02dh,02ah,03ah,064h,040h,02ah,02bh,040h,040h,040h,040h,040h,040h,040h,040h,040h,0fah,0fbh	; 8dc2  ..@@@=`....@@=>?@@,-*:<-*:d@*+@@@@@@@@@..
	defb 0c1h,0c0h,040h,040h,040h,03dh,03eh,03fh,061h,062h,060h,040h,040h,03dh,03eh,03fh,040h,02ah,03ah,02eh,02bh,040h,02ch,02dh,02ah,03ah,03ch,02dh,02ah,03ah,03ch,02dh,02ah,03ah,02eh,02bh,040h,040h,040h,0fah,0fbh	; 8deb  ..@@@=>?ab`@@=>?@*:.+@,-*:<-*:<-*:.+@@@..
	defb 0c1h,0c0h,040h,040h,040h,03dh,03eh,03fh,040h,040h,040h,040h,061h,062h,03eh,03fh,040h,040h,040h,02ch,03bh,0ech,0ech,02eh,02bh,040h,02ch,03bh,02eh,02bh,02ch,03bh,02eh,02bh,02ch,03bh,03ch,02dh,040h,0fah,0fbh	; 8e14  ..@@@=>?@@@@ab>?@@@,;...+@,;.+,;.+,;<-@..
	defb 0c1h,0c0h,040h,040h,040h,03dh,03eh,03fh,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,02ah,03ah,02eh,02bh,02ch,03bh,0ech,0ech,02eh,02bh,040h,02ch,02dh,02ah,03ah,03ch,02dh,040h,040h,040h,0fah,0fbh	; 8e3d  ..@@@=>?@@@@@@@@@@@*:.+,;...+@,-*:<-@@@..
	defb 0c1h,0c0h,040h,040h,040h,03dh,03eh,03fh,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,02ch,03bh,03ch,02dh,040h,040h,02ch,03bh,03ch,02dh,040h,040h,040h,02ch,02dh,040h,040h,040h,0fah,0fbh	; 8e66  ..@@@=>?@@@@@@@@@@@@@,;<-@@,;<-@@@,-@@@..
	defb 0c1h,0c0h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,0fah,0fbh	; 8e8f  ..@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@..

; ----------------------------------------------------------------------
; DATOS trozo_2: Depositos, cañones de las dos clases y tres silos
;   0x8eb8..0x923e  (902 bytes)
DATA_trozo_2:
	defb 0c1h,0c0h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,0a7h,0a8h,040h,040h,040h,040h,040h,040h,0abh,0ach,040h,040h,040h,040h,040h,040h,040h,0fah,0fbh	; 8eb8  ..@@@@@@@@@@@@@@@@@@@@..@@@@@@..@@@@@@@..
	defb 001h,002h,040h,040h,040h,0eeh,0efh,0f0h,0f1h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,0a9h,0aah,040h,040h,040h,040h,040h,040h,0adh,0aeh,02ah,02bh,040h,040h,040h,0fah,0fbh	; 8ee1  ..@@@....@@@@@@@@@@@@@@@..@@@@@@..*+@@@..
	defb 003h,004h,005h,006h,040h,0eeh,0efh,0f7h,0f7h,0f4h,0f5h,040h,02ah,03ah,02eh,02bh,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,02ah,03ah,02eh,02bh,02ah,03ah,03ch,02dh,040h,0fah,0fbh	; 8f0a  ....@......@*:.+@@@@@@@@@@@@@@*:.+*:<-@..
	defb 001h,002h,009h,00ah,00bh,00ch,015h,0f2h,0f3h,0f7h,0f7h,0f0h,0f1h,040h,02ch,03bh,0ech,0ech,02eh,02bh,040h,040h,040h,0abh,0ach,040h,040h,040h,040h,040h,02ah,03ah,03ch,02dh,02ch,03bh,03ch,02dh,040h,0fah,0fbh	; 8f33  .............@,;...+@@@..@@@@@*:<-,;<-@..
	defb 003h,004h,005h,006h,017h,018h,019h,0d7h,02fh,040h,040h,0f2h,0f3h,0f4h,0f5h,040h,040h,040h,02ch,03bh,0ech,0ech,02eh,02bh,040h,0adh,0aeh,040h,040h,040h,0a7h,0a8h,02ch,03bh,02eh,02bh,040h,040h,040h,0fah,0fbh	; 8f5c  ......../@@....@@@,;...+@..@@@..,;.+@@@..
	defb 007h,008h,009h,00ah,00bh,00ch,015h,01ch,01dh,016h,0edh,040h,040h,040h,040h,040h,02ah,03ah,02eh,02bh,04bh,04eh,02ch,03bh,0ech,0ech,02eh,02bh,040h,040h,040h,040h,0a9h,0aah,02ah,03ah,03ch,02dh,040h,0fah,0fbh	; 8f85  ...........@@@@@*:.+KN,;...+@@@@..*:<-@..
	defb 00dh,00eh,00fh,010h,017h,018h,019h,0d7h,02fh,040h,040h,0efh,0f0h,0f1h,040h,040h,02ah,03ah,0ech,0ech,0ech,0ech,02eh,02bh,040h,040h,02ch,03bh,0ech,0ech,02eh,02bh,040h,040h,02ah,03ah,03ch,02dh,040h,0fah,0fbh	; 8fae  ......../@@...@@*:.....+@@,;...+@@*:<-@..
	defb 0c1h,0c0h,011h,012h,013h,014h,015h,01ch,01dh,016h,0edh,040h,0eeh,0f7h,0f4h,0f5h,040h,040h,02ch,03bh,03ch,02dh,02ch,03bh,0ech,0ech,02eh,02bh,040h,040h,02ch,03bh,0ech,0ech,02eh,02bh,02ch,02dh,040h,0fah,0fbh	; 8fd7  ...........@....@@,;<-,;...+@@,;...+,-@..
	defb 0c1h,0c0h,040h,040h,017h,018h,019h,01ah,01bh,040h,040h,040h,0eeh,0efh,0f4h,0f5h,040h,040h,040h,0a7h,0a8h,040h,040h,040h,04bh,04eh,02ch,03bh,0ech,0ech,02eh,02bh,02ah,03ah,0ech,0ech,03ch,02dh,040h,0fah,0fbh	; 9000  ..@@.....@@@....@@@..@@@KN,;...+*:..<-@..
	defb 0c1h,0c0h,040h,040h,040h,040h,040h,01ch,01dh,01eh,01fh,040h,0eeh,0efh,0f4h,0f5h,040h,040h,040h,02ah,03ah,0a9h,0aah,040h,040h,040h,040h,040h,040h,040h,02ch,03bh,0ech,0ech,0ech,0ech,03ch,02dh,040h,0fah,0fbh	; 9029  ..@@@@@....@....@@@*:..@@@@@@@,;....<-@..
	defb 0c1h,0c0h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,0f2h,0f5h,040h,040h,040h,02ah,03ah,0ech,0ech,0ech,02dh,040h,040h,0a7h,0a8h,040h,040h,040h,02ah,03ah,0ech,0ech,03ch,02dh,040h,0fah,0fbh	; 9052  ..@@@@@@@@@@@@..@@@*:...-@@..@@@*:..<-@..
	defb 001h,002h,040h,040h,040h,02ah,03ah,02eh,02bh,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,02ah,03ah,0ech,0ech,0ech,03ch,02dh,040h,040h,040h,0a9h,0aah,040h,040h,040h,02ch,03bh,03ch,02dh,040h,0fah,0fbh	; 907b  ..@@@*:.+@@@@@@@@@@*:...<-@@@..@@@,;<-@..
	defb 003h,004h,005h,006h,040h,040h,040h,02ch,03bh,0ech,0ech,02eh,02bh,040h,040h,02ah,03ah,02eh,02bh,02ah,03ah,0ech,0ech,0ech,03ch,02dh,0abh,0ach,0eeh,0efh,0f0h,0f1h,0eeh,0efh,0f0h,0f1h,040h,040h,040h,0fah,0fbh	; 90a4  ....@@@,;...+@@*:.+*:...<-..........@@@..
	defb 007h,008h,009h,00ah,00bh,00ch,015h,040h,040h,040h,040h,02ch,03bh,0ech,0ech,02eh,03ah,0ech,0ech,03ch,03bh,0ech,0ech,0ech,0ech,0ech,02eh,02bh,0adh,0aeh,0f2h,0f3h,0f7h,0f7h,0f7h,0f7h,0f4h,0f5h,040h,0fah,0fbh	; 90cd  .......@@@@,;...:..<;......+..........@..
	defb 00dh,00eh,00fh,010h,017h,018h,019h,0d7h,02fh,040h,040h,040h,040h,02ah,03ah,0ech,0ech,0ech,0ech,03ch,02dh,040h,040h,02ch,03bh,0ech,0ech,0ech,0ech,0ech,02eh,02bh,040h,040h,0f2h,0f3h,0f4h,0f5h,040h,0fah,0fbh	; 90f6  ......../@@@@*:....<-@@,;......+@@....@..
	defb 0c1h,0c0h,011h,012h,013h,014h,015h,01ch,01dh,016h,0edh,040h,040h,040h,040h,0ech,0ech,0ech,0ech,03ch,02dh,040h,040h,0eeh,0efh,0f0h,0f1h,02ch,03bh,0ech,0ech,0ech,0ech,0ech,02bh,040h,040h,040h,040h,0fah,0fbh	; 911f  ...........@@@@....<-@@....,;.....+@@@@..
	defb 0c1h,0c0h,040h,040h,017h,018h,019h,01ah,01bh,040h,040h,040h,040h,040h,040h,02ah,03ah,0ech,0ech,03ch,05ch,05eh,040h,040h,040h,0f2h,0f3h,0f7h,0f7h,0f0h,0f1h,02ch,03bh,0ech,0ech,03ch,02dh,040h,040h,0fah,0fbh	; 9148  ..@@.....@@@@@@*:..<\^@@@......,;..<-@@..
	defb 0c1h,0c0h,040h,040h,040h,040h,040h,01ch,01dh,01eh,01fh,040h,040h,040h,040h,02ah,03ah,0ech,0ech,03ch,02dh,040h,05dh,05fh,040h,040h,040h,040h,040h,0f2h,0f3h,0f7h,0f7h,0f0h,0f1h,02ch,02dh,040h,040h,0fah,0fbh	; 9171  ..@@@@@....@@@@*:..<-@]_@@@@@......,-@@..
	defb 0c1h,0c0h,040h,0eeh,0efh,0f0h,0f1h,040h,040h,040h,040h,040h,02ah,02bh,040h,02ah,03ah,0ech,0ech,03ch,040h,040h,040h,040h,040h,040h,040h,040h,04bh,04eh,040h,040h,0fch,0feh,0f3h,0f4h,0f5h,040h,040h,0fah,0fbh	; 919a  ..@....@@@@@*+@*:..<@@@@@@@@KN@@.....@@..
	defb 0c1h,0c0h,040h,040h,040h,0f2h,0f3h,0f7h,0f7h,0f0h,0f1h,040h,040h,040h,02ch,02dh,040h,02ch,03bh,03ch,02dh,040h,040h,040h,040h,0a7h,0a8h,040h,040h,040h,040h,040h,040h,040h,0fdh,0ffh,040h,040h,040h,0fah,0fbh	; 91c3  ..@@@......@@@,-@,;<-@@@@..@@@@@@@..@@@..
	defb 0c1h,0c0h,040h,040h,040h,040h,040h,040h,040h,0f2h,0f3h,0f4h,0f5h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,0a9h,0aah,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,0fah,0fbh	; 91ec  ..@@@@@@@....@@@@@@@@@@@@@@..@@@@@@@@@@..
	defb 0c1h,0c0h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,0fah,0fbh	; 9215  ..@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@..

; ----------------------------------------------------------------------
; DATOS trozo_3: El edificio blanco y negro de pisos, a la izquierda
;   0x923e..0x95c4  (902 bytes)
DATA_trozo_3:
	defb 0c1h,0c0h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,0fah,0fbh	; 923e  ..@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@..
	defb 0c1h,0c0h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,03dh,03eh,03fh,040h,040h,040h,040h,040h,040h,03dh,03eh,03fh,03dh,03eh,03fh,040h,040h,040h,040h,0fah,0fbh	; 9267  ..@@@@@@@@@@@@@@@@@@=>?@@@@@@=>?=>?@@@@..
	defb 0c1h,0c0h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,03dh,03eh,03fh,040h,040h,040h,040h,040h,040h,03dh,03eh,03fh,03dh,03eh,03fh,040h,040h,040h,040h,0fah,0fbh	; 9290  ..@@@@@@@@@@@@@@@@@@=>?@@@@@@=>?=>?@@@@..
	defb 007h,07ah,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,03dh,03eh,03fh,0a7h,0a8h,040h,040h,040h,040h,03dh,03eh,03fh,03dh,03eh,03fh,040h,040h,040h,040h,0fah,0fbh	; 92b9  .z@@@@@@@@@@@@@@@@@@=>?..@@@@=>?=>?@@@@..
	defb 007h,07ah,0d7h,0d7h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,03dh,03eh,03fh,040h,040h,0a9h,0aah,040h,040h,03dh,03eh,03fh,03dh,03eh,03fh,040h,040h,040h,040h,0fah,0fbh	; 92e2  .z..@@@@@@@@@@@@@@@@=>?@@..@@=>?=>?@@@@..
	defb 07eh,07fh,0d7h,0d7h,07ch,07dh,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,03dh,03eh,03fh,04bh,04eh,040h,040h,040h,040h,040h,040h,03fh,03dh,03eh,03fh,040h,040h,040h,040h,0fah,0fbh	; 930b  ~...|}@@@@@@@@@@@@@@=>?KN@@@@@@?=>?@@@@..
	defb 07eh,012h,0f9h,083h,07ch,07dh,013h,014h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,05ch,05eh,040h,061h,062h,040h,040h,040h,040h,040h,040h,0a7h,0a8h,040h,040h,061h,062h,040h,040h,0fah,0fbh	; 9334  ~...|}..@@@@@@@@@@@@\^@ab@@@@@@..@@ab@@..
	defb 079h,07ah,018h,084h,011h,012h,013h,014h,0d7h,0d7h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,05dh,05fh,03dh,03eh,03fh,040h,04bh,04eh,040h,040h,040h,0a9h,0aah,040h,03dh,03eh,03fh,0fah,0fbh	; 935d  yz........@@@@@@@@@@@@]_=>?@KN@@@..@=>?..
	defb 079h,07ah,07ch,07dh,0f9h,083h,018h,084h,0d7h,0d7h,07ch,07dh,040h,040h,040h,040h,040h,040h,040h,040h,040h,03dh,03eh,03fh,061h,03eh,03fh,040h,0eeh,0efh,0f0h,0f1h,040h,040h,040h,040h,03dh,03eh,03fh,0fah,0fbh	; 9386  yz|}......|}@@@@@@@@@=>?a>?@....@@@@=>?..
	defb 00dh,07bh,07ch,07dh,013h,014h,011h,012h,0f9h,083h,07ch,07dh,013h,014h,0efh,0f0h,0f1h,040h,040h,040h,040h,03dh,03eh,03fh,0eeh,0f1h,040h,040h,040h,040h,0f2h,0f3h,0f4h,0f5h,040h,040h,040h,040h,03fh,0fah,0fbh	; 93af  .{|}......|}.....@@@@=>?..@@@@....@@@@?..
	defb 07eh,07fh,011h,012h,013h,014h,0d7h,081h,018h,084h,011h,012h,013h,014h,0d7h,0d7h,0f3h,0f4h,0f5h,040h,040h,03dh,03eh,03fh,0eeh,0efh,0f4h,0f5h,0eeh,0efh,0f0h,0f1h,0a7h,0a8h,040h,040h,040h,040h,040h,0fah,0fbh	; 93d8  ~..................@@=>?..........@@@@@..
	defb 001h,002h,082h,083h,018h,084h,085h,081h,07ch,087h,082h,083h,018h,084h,0d7h,0d7h,07ch,0edh,040h,040h,040h,03dh,03eh,03fh,0eeh,0efh,0f4h,0f5h,0eeh,0efh,0f7h,0f7h,0f4h,0f5h,0a9h,0aah,040h,040h,040h,0fah,0fbh	; 9401  ........|.......|.@@@=>?............@@@..
	defb 003h,004h,005h,006h,040h,086h,082h,083h,07ch,087h,088h,0eeh,0f1h,086h,082h,083h,07ch,087h,088h,0eeh,0efh,0f0h,0f1h,040h,061h,062h,0f2h,0f5h,0eeh,0efh,0f7h,0f7h,0f4h,0f5h,040h,040h,040h,040h,040h,0fah,0fbh	; 942a  ....@...|.......|......@ab........@@@@@..
	defb 001h,002h,009h,00ah,00bh,00ch,015h,040h,040h,086h,088h,0eeh,0f1h,0f2h,0f3h,0f0h,0f1h,086h,088h,040h,040h,0f2h,0f3h,0f4h,0f5h,03dh,03eh,03fh,040h,040h,0f2h,0f3h,0f4h,0f5h,040h,040h,040h,040h,040h,0fah,0fbh	; 9453  .......@@..........@@....=>?@@....@@@@@..
	defb 003h,004h,005h,006h,017h,018h,019h,0d7h,02fh,040h,040h,040h,040h,0f2h,0f3h,0f0h,0f1h,0f2h,0f5h,040h,040h,0a7h,0a8h,040h,040h,040h,03eh,03fh,0eeh,0efh,0f0h,0f1h,0abh,0ach,040h,040h,040h,040h,040h,0fah,0fbh	; 947c  ......../@@@@......@@..@@@>?......@@@@@..
	defb 007h,008h,009h,00ah,00bh,00ch,015h,01ch,01dh,016h,0edh,040h,040h,040h,040h,040h,040h,0f2h,0f5h,03dh,03eh,062h,060h,0a9h,0aah,03dh,03eh,03fh,040h,040h,0f2h,0f3h,0f4h,0f5h,0adh,0aeh,040h,040h,040h,0fah,0fbh	; 94a5  ...........@@@@@@..=>b`..=>?@@......@@@..
	defb 00dh,00eh,00fh,010h,017h,018h,019h,0d7h,02fh,040h,040h,040h,040h,03dh,060h,040h,040h,040h,040h,03dh,03eh,03fh,0a7h,0a8h,061h,062h,03eh,03fh,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,0fah,0fbh	; 94ce  ......../@@@@=`@@@@=>?..ab>?@@@@@@@@@@@..
	defb 07eh,07fh,011h,012h,013h,014h,015h,01ch,01dh,016h,0edh,040h,040h,03dh,03eh,03fh,061h,062h,060h,03dh,03eh,03fh,040h,040h,0a9h,0aah,040h,040h,040h,040h,040h,0a7h,0a8h,040h,040h,040h,040h,040h,040h,0fah,0fbh	; 94f7  ~..........@@=>?ab`=>?@@..@@@@@..@@@@@@..
	defb 0c1h,0c0h,040h,01ch,017h,018h,019h,01ah,01bh,040h,040h,040h,040h,03dh,03eh,03fh,040h,040h,040h,040h,061h,03fh,040h,040h,04bh,04eh,040h,040h,040h,040h,040h,040h,040h,0a9h,0aah,040h,040h,040h,040h,0fah,0fbh	; 9520  ..@......@@@@=>?@@@@a?@@KN@@@@@@@..@@@@..
	defb 0c1h,0c0h,040h,040h,040h,040h,040h,01ch,01dh,01eh,01fh,040h,040h,03dh,03eh,03fh,040h,040h,040h,040h,040h,0a7h,0a8h,040h,040h,040h,040h,040h,040h,040h,040h,040h,0fch,0feh,040h,040h,040h,040h,040h,0fah,0fbh	; 9549  ..@@@@@....@@=>?@@@@@..@@@@@@@@@..@@@@@..
	defb 0c1h,0c0h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,03dh,03eh,03fh,040h,040h,040h,040h,040h,040h,040h,0a9h,0aah,040h,040h,040h,040h,040h,040h,040h,040h,040h,0fdh,0ffh,040h,040h,040h,0fah,0fbh	; 9572  ..@@@@@@@@@@@=>?@@@@@@@..@@@@@@@@@..@@@..
	defb 0c1h,0c0h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,0fah,0fbh	; 959b  ..@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@..

; ----------------------------------------------------------------------
; DATOS trozo_4: El muro partido
;   0x95c4..0x994a  (902 bytes)
DATA_trozo_4:
	defb 0c1h,0c0h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,0fah,0fbh	; 95c4  ..@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@..
	defb 007h,008h,040h,040h,040h,040h,02ah,02bh,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,02ah,02bh,040h,040h,040h,0fah,0fbh	; 95ed  ..@@@@*+@@@@@@@@@@@@@@@@@@@@@@@@@@*+@@@..
	defb 00dh,00eh,00fh,010h,040h,040h,02ah,03ah,03ch,02dh,040h,040h,040h,040h,040h,040h,040h,040h,040h,0abh,0ach,040h,040h,040h,02ah,03ah,02eh,02bh,040h,040h,040h,040h,040h,040h,02ah,02bh,02ch,02dh,040h,0fah,0fbh	; 9616  ....@@*:<-@@@@@@@@@..@@@*:.+@@@@@@*+,-@..
	defb 0c1h,0c0h,011h,012h,013h,014h,015h,040h,02ch,02dh,02ah,03ah,02eh,02bh,040h,040h,040h,040h,040h,040h,040h,0adh,0aeh,040h,0a7h,0a8h,02ch,03bh,0ech,0ech,02eh,02bh,040h,040h,02ah,03ah,03ch,02dh,040h,0fah,0fbh	; 963f  .......@,-*:.+@@@@@@@..@..,;...+@@*:<-@..
	defb 0c1h,0c0h,040h,040h,017h,018h,019h,01ah,01bh,040h,040h,040h,02ch,03bh,03ch,02dh,0eeh,0efh,0f0h,0f1h,040h,040h,040h,040h,040h,040h,0a9h,0aah,02ah,02bh,02ch,03bh,03ch,02dh,040h,040h,02ch,02dh,040h,0fah,0fbh	; 9668  ..@@.....@@@,;<-....@@@@@@..*+,;<-@@,-@..
	defb 0d8h,0d9h,0dah,0dbh,040h,040h,040h,01ch,01dh,01eh,01fh,040h,040h,040h,040h,040h,040h,040h,0f2h,0f3h,0f4h,0f5h,02ah,02bh,040h,040h,040h,040h,02ah,03ah,0ech,0ech,02eh,02bh,02ah,03ah,02eh,040h,040h,0fah,0fbh	; 9691  ....@@@....@@@@@@@....*+@@@@*:...+*:.@@..
	defb 0d8h,0dch,0ddh,0deh,0dfh,0e0h,0dah,0dbh,040h,040h,040h,040h,0eeh,0f1h,040h,040h,0eeh,0f1h,050h,0dbh,040h,040h,02ah,03ah,0ech,0ech,02eh,02bh,02ah,03ah,0ech,0ech,0ech,0ech,0ech,0ech,0ech,03ch,02dh,0fah,0fbh	; 96ba  ........@@@@..@@..P.@@*:...+*:.......<-..
	defb 0c1h,0c0h,0eah,0ebh,0ddh,0deh,0ddh,0deh,0dfh,0e0h,0dah,0dbh,040h,040h,0f2h,0f3h,0f0h,0efh,0f7h,0f7h,0dfh,0e0h,0dah,0dbh,02ch,03bh,0ech,0ech,0ech,0ech,0ech,0ech,0ech,0ech,0ech,0ech,0ech,03ch,02dh,0fah,0fbh	; 96e3  ............@@..........,;...........<-..
	defb 001h,002h,062h,060h,040h,040h,0eah,0ebh,0ddh,0deh,0ddh,0deh,0dfh,0e0h,0e2h,040h,0eeh,0efh,0f7h,0f7h,0f4h,0f5h,0ddh,0deh,0dfh,0e0h,0dah,0dbh,02ch,03bh,0ech,0ech,0ech,0ech,0ech,0ech,0ech,03ch,02dh,0fah,0fbh	; 970c  ..b`@@.........@............,;.......<-..
	defb 003h,004h,005h,006h,040h,061h,062h,060h,040h,040h,0eah,0ebh,0ddh,0deh,0ddh,0deh,0e3h,0efh,0f7h,0f7h,0f4h,0f5h,040h,040h,0ddh,0deh,0ddh,0deh,0dfh,0e0h,0dah,0dbh,02ch,03bh,0ech,0ech,0ech,03ch,02dh,0fah,0fbh	; 9735  ....@ab`@@............@@........,;...<-..
	defb 001h,002h,009h,00ah,00bh,00ch,015h,040h,040h,061h,062h,060h,040h,040h,0eah,0ebh,0ddh,0deh,0e3h,0f3h,0f7h,0f7h,0f0h,0f1h,040h,040h,0eah,0ebh,0ddh,0deh,0ddh,0deh,0dfh,0e0h,0dah,0dbh,040h,040h,040h,0fah,0fbh	; 975e  .......@@ab`@@..........@@..........@@@..
	defb 003h,004h,005h,006h,017h,018h,019h,0d7h,02fh,062h,060h,040h,040h,061h,062h,060h,040h,040h,0eah,0ebh,065h,040h,0f2h,0f3h,0f7h,0f7h,0f0h,0f1h,040h,040h,0eah,0ebh,0ddh,0deh,0ddh,0deh,0dfh,0e0h,0dah,0e9h,0fbh	; 9787  ......../b`@@ab`@@..e@......@@...........
	defb 007h,008h,009h,00ah,00bh,00ch,015h,01ch,01dh,016h,0edh,040h,061h,062h,060h,040h,040h,061h,062h,060h,040h,040h,040h,040h,0abh,0ach,0f2h,0f3h,0f7h,0f7h,0f0h,0f1h,0a7h,0a8h,0eah,0ebh,0ddh,0deh,0ddh,0e7h,0e8h	; 97b0  ...........@ab`@@ab`@@@@.................
	defb 00dh,00eh,00fh,010h,017h,018h,019h,0d7h,02fh,040h,040h,040h,040h,040h,040h,040h,061h,062h,060h,040h,040h,061h,062h,060h,040h,040h,0adh,0aeh,0eeh,0efh,0f7h,0f7h,0f4h,0f5h,0a9h,0aah,040h,040h,0eah,0ebh,0e6h	; 97d9  ......../@@@@@@@ab`@@ab`@@..........@@...
	defb 007h,008h,011h,012h,013h,014h,015h,01ch,01dh,016h,0edh,040h,040h,040h,040h,040h,040h,040h,03dh,03eh,03fh,040h,040h,03dh,03eh,03fh,040h,040h,0eeh,0efh,0f7h,0f7h,0f4h,0f5h,040h,040h,040h,040h,040h,0fah,0fbh	; 9802  ...........@@@@@@@=>?@@=>?@@......@@@@@..
	defb 00dh,00eh,00fh,010h,017h,018h,019h,01ah,01bh,040h,040h,040h,03dh,03eh,03fh,061h,062h,060h,03dh,03eh,03fh,040h,040h,03dh,03eh,03fh,040h,040h,0eeh,0efh,0f7h,0f7h,0f4h,0f5h,040h,040h,040h,040h,040h,0fah,0fbh	; 982b  .........@@@=>?ab`=>?@@=>?@@......@@@@@..
	defb 001h,002h,011h,012h,013h,014h,015h,01ch,01dh,01eh,01fh,040h,03dh,03eh,03fh,040h,040h,040h,040h,061h,03fh,040h,040h,03dh,03eh,03fh,040h,040h,040h,040h,0f2h,0f3h,0f4h,0f5h,040h,040h,040h,040h,040h,0fah,0fbh	; 9854  ...........@=>?@@@@a?@@=>?@@@@....@@@@@..
	defb 003h,004h,005h,006h,017h,018h,019h,01ah,01bh,040h,040h,040h,03dh,03eh,03fh,040h,040h,03dh,060h,040h,040h,040h,040h,03dh,03eh,03fh,040h,040h,0eeh,0efh,0f0h,0f1h,0a7h,0a8h,040h,040h,040h,040h,040h,0fah,0fbh	; 987d  .........@@@=>?@@=`@@@@=>?@@......@@@@@..
	defb 0c1h,0c0h,009h,00ah,00bh,00ch,015h,01ch,01dh,01eh,01fh,040h,03dh,03eh,03fh,040h,040h,03dh,03eh,03fh,061h,062h,060h,03dh,03eh,03fh,040h,040h,040h,040h,0f2h,0f3h,0f4h,0f5h,0a9h,0aah,040h,040h,040h,0fah,0fbh	; 98a6  ...........@=>?@@=>?ab`=>?@@@@......@@@..
	defb 0c1h,0c0h,040h,040h,017h,018h,019h,0d7h,02fh,040h,040h,040h,03dh,03eh,03fh,040h,040h,03dh,03eh,03fh,040h,040h,040h,040h,061h,03fh,0a7h,0a8h,0eeh,0efh,0f0h,0f1h,040h,040h,040h,040h,040h,040h,040h,0fah,0fbh	; 98cf  ..@@..../@@@=>?@@=>?@@@@a?......@@@@@@@..
	defb 0c1h,0c0h,040h,040h,040h,040h,040h,01ch,01dh,016h,0edh,040h,03dh,03eh,03fh,040h,040h,03dh,03eh,03fh,040h,040h,040h,040h,040h,040h,040h,040h,0a9h,0aah,0f2h,0f3h,0f4h,0f5h,040h,040h,040h,040h,040h,0fah,0fbh	; 98f8  ..@@@@@....@=>?@@=>?@@@@@@@@......@@@@@..
	defb 0c1h,0c0h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,0fah,0fbh	; 9921  ..@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@..

; ----------------------------------------------------------------------
; DATOS trozo_5: El muro de dos alturas
;   0x994a..0x9cd0  (902 bytes)
DATA_trozo_5:
	defb 0c1h,0c0h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,0fah,0fbh	; 994a  ..@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@..
	defb 0c1h,0c0h,040h,040h,040h,040h,0eeh,0f1h,040h,040h,0eeh,0f1h,040h,040h,0eeh,0f1h,040h,040h,040h,040h,02ah,02bh,040h,040h,040h,0eeh,0efh,0f0h,0f1h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,0fah,0fbh	; 9973  ..@@@@..@@..@@..@@@@*+@@@....@@@@@@@@@@..
	defb 0c1h,0c0h,040h,040h,040h,040h,040h,040h,0f2h,0f3h,0f0h,0efh,0f4h,0f5h,0eeh,0efh,0f4h,0f5h,040h,040h,02ah,03ah,0ech,0ech,02eh,02bh,040h,0f2h,0f3h,0f7h,0f7h,0f0h,0f1h,040h,040h,040h,040h,040h,040h,0fah,0fbh	; 999c  ..@@@@@@..........@@*:...+@......@@@@@@..
	defb 0c1h,0c0h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,0f2h,0f5h,0eeh,0efh,0f4h,0f5h,040h,040h,02ah,03ah,0ech,0ech,0ech,0ech,0ech,0ech,040h,0eeh,0f1h,0f2h,0f3h,0f7h,0f7h,0f0h,0f1h,040h,040h,0fah,0fbh	; 99c5  ..@@@@@@@@@@......@@*:......@........@@..
	defb 0c1h,0c0h,040h,040h,0ech,0ech,02eh,02bh,040h,040h,040h,040h,040h,040h,040h,040h,0f2h,0f5h,040h,040h,02ah,03ah,0ech,0ech,0ech,0ech,0ech,0ech,0ech,0ech,040h,0f2h,0f5h,0eeh,0efh,0f7h,0f7h,0f4h,0f5h,0fah,0fbh	; 99ee  ..@@...+@@@@@@@@..@@*:........@..........
	defb 0d8h,0d9h,0dah,0dbh,040h,040h,0ech,0ech,0ech,0ech,02eh,02bh,040h,040h,040h,040h,040h,040h,040h,040h,02ah,03ah,0ech,0ech,0ech,0ech,0ech,0ech,03ch,0ech,0ech,0ech,040h,0eeh,0efh,0f7h,0f7h,0f4h,0f5h,0fah,0fbh	; 9a17  ....@@.....+@@@@@@@@*:......<...@........
	defb 0d8h,0dch,0ddh,0deh,0dfh,0e0h,0e2h,040h,02ch,03bh,0ech,0ech,0ech,0ech,02eh,02bh,040h,040h,040h,040h,02ah,03ah,0ech,0ech,0ech,0ech,0ech,0ech,03ch,02dh,040h,0ech,0ech,0ech,040h,0f2h,0f3h,0f4h,0f5h,0fah,0fbh	; 9a40  .......@,;.....+@@@@*:......<-@...@......
	defb 0d8h,0dch,0ddh,0deh,0ddh,0e1h,0ddh,0deh,0e3h,040h,040h,040h,02ch,03bh,0ech,0ech,0ech,0ech,02eh,02bh,02ah,03ah,0ech,0ech,0ech,0ech,0ech,0ech,03ch,02dh,040h,040h,02ah,0ech,0ech,0ech,040h,040h,040h,0fah,0fbh	; 9a69  .........@@@,;.....+*:......<-@@*...@@@..
	defb 0d8h,0dch,0ddh,0deh,0ddh,0e1h,0ddh,0deh,0ddh,0e1h,0e3h,040h,040h,040h,040h,040h,02ch,03bh,0ech,0ech,0ech,0ech,0ech,0ech,0ech,0ech,0ech,0ech,03ch,02dh,040h,040h,02ah,03ah,0ech,0ech,03ch,02dh,040h,0fah,0fbh	; 9a92  ...........@@@@@,;..........<-@@*:..<-@..
	defb 0c1h,0c0h,0ddh,0deh,0ddh,0e1h,0ddh,0deh,0ddh,0e1h,0ddh,0deh,0e4h,0dbh,040h,040h,040h,040h,040h,040h,0ech,0ech,0ech,0ech,0ech,0ech,0ech,0ech,03ch,02dh,040h,040h,02ah,03ah,0ech,0ech,03ch,02dh,040h,0fah,0fbh	; 9abb  ..............@@@@@@........<-@@*:..<-@..
	defb 0c1h,0c0h,040h,040h,0eah,0ebh,0ddh,0deh,0ddh,0e1h,0ddh,0deh,0ddh,0e1h,0dfh,0e0h,0e2h,040h,040h,040h,02ah,03ah,0ech,0ech,0ech,0ech,0ech,0ech,03ch,02dh,040h,040h,02ah,03ah,0ech,0ech,03ch,02dh,040h,0fah,0fbh	; 9ae4  ..@@.............@@@*:......<-@@*:..<-@..
	defb 0c1h,0c0h,040h,040h,040h,040h,040h,040h,0eah,0ebh,0ddh,0deh,0ddh,0e1h,0ddh,0deh,0ddh,0e1h,0e3h,040h,02ah,03ah,0ech,0ech,0ech,0ech,0ech,0ech,03ch,02dh,040h,040h,02ah,03ah,0ech,0ech,03ch,02dh,040h,0fah,0fbh	; 9b0d  ..@@@@@@...........@*:......<-@@*:..<-@..
	defb 0c1h,0c0h,040h,040h,040h,0eeh,0efh,0f0h,0f1h,040h,040h,040h,0eah,0ebh,0ddh,0deh,0ddh,0e1h,0ddh,0deh,0e4h,0dbh,02ch,03bh,0ech,0ech,0ech,0ech,03ch,02dh,040h,040h,02ah,03ah,0ech,0ech,03ch,02dh,040h,0fah,0fbh	; 9b36  ..@@@....@@@..........,;....<-@@*:..<-@..
	defb 0c1h,0c0h,040h,040h,040h,0eeh,0efh,0f7h,0f7h,0f4h,0f5h,040h,040h,040h,040h,040h,0eah,0ebh,0ddh,0deh,0ddh,0e1h,0dfh,0e0h,0dah,0dbh,02ch,03bh,03ch,02dh,040h,040h,02ah,03ah,0ech,0ech,03ch,02dh,040h,0fah,0fbh	; 9b5f  ..@@@......@@@@@..........,;<-@@*:..<-@..
	defb 0c1h,0c0h,040h,040h,040h,040h,040h,0f2h,0f3h,0f4h,0f5h,040h,040h,0eeh,0efh,0f0h,0f1h,040h,040h,040h,0eah,0ebh,0ddh,0deh,0ddh,0e1h,0dfh,0e0h,0dah,0dbh,040h,040h,02ah,03ah,0ech,0ech,03ch,02dh,040h,0fah,0fbh	; 9b88  ..@@@@@....@@....@@@..........@@*:..<-@..
	defb 0c1h,0c0h,040h,040h,040h,0eeh,0efh,0f0h,0f1h,040h,040h,040h,040h,040h,040h,0f2h,0f3h,0f7h,0f7h,0f0h,0f1h,040h,040h,040h,0eah,0ebh,0ddh,0deh,0ddh,0e1h,0dfh,0e0h,0dah,0dbh,02ch,03bh,03ch,02dh,040h,0fah,0fbh	; 9bb1  ..@@@....@@@@@@......@@@..........,;<-@..
	defb 0c1h,0c0h,040h,040h,040h,0eeh,0efh,0f7h,0f7h,0f4h,0f5h,040h,0eeh,0f1h,040h,040h,040h,0eeh,0efh,0f7h,0f7h,0f7h,0f7h,0f0h,0f1h,040h,040h,040h,0eah,0ebh,0ddh,0deh,0ddh,0e1h,0dfh,0e0h,0e2h,040h,040h,0fah,0fbh	; 9bda  ..@@@......@..@@@........@@@.........@@..
	defb 0c1h,0c0h,040h,040h,040h,0eeh,0efh,0f7h,0f7h,0f4h,0f5h,040h,0eeh,0efh,0f4h,0f5h,040h,0eeh,0efh,0f7h,0f7h,0f4h,0f5h,0f2h,0f3h,0f4h,0f5h,0eeh,0efh,0f0h,0f1h,040h,0eah,0ebh,0ddh,0deh,0ddh,0e1h,0e3h,0fah,0fbh	; 9c03  ..@@@......@....@..............@.........
	defb 0c1h,0c0h,040h,040h,040h,040h,040h,0f2h,0f3h,0f4h,0f5h,040h,0eeh,0efh,0f4h,0f5h,040h,0eeh,0efh,0f7h,0f7h,0f4h,0f5h,0eeh,0efh,0f0h,0f1h,040h,040h,0f2h,0f3h,0f7h,0f7h,0f0h,0f1h,040h,0eah,0ebh,0ddh,0e7h,0e6h	; 9c2c  ..@@@@@....@....@..........@@......@.....
	defb 0c1h,0c0h,040h,040h,040h,0eeh,0efh,0f0h,0f1h,040h,040h,040h,0eeh,0efh,0f4h,0f5h,040h,040h,040h,0f2h,0f3h,0f4h,0f5h,0abh,0ach,0f2h,0f3h,0f7h,0f7h,0f0h,0f1h,0a7h,0a8h,0f2h,0f3h,0f4h,0f5h,040h,040h,0fah,0e6h	; 9c55  ..@@@....@@@....@@@..................@@..
	defb 0c1h,0c0h,040h,040h,040h,040h,040h,0f2h,0f3h,0f4h,0f5h,040h,040h,040h,0f2h,0f5h,040h,040h,040h,0a7h,0a8h,040h,040h,040h,040h,0adh,0aeh,040h,040h,0f2h,0f3h,0f4h,0f5h,0a9h,0aah,040h,040h,040h,040h,0fah,0fbh	; 9c7e  ..@@@@@....@@@..@@@..@@@@..@@......@@@@..
	defb 0c1h,0c0h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,0a9h,0aah,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,0fah,0fbh	; 9ca7  ..@@@@@@@@@@@@@@@@@@@..@@@@@@@@@@@@@@@@..

; ----------------------------------------------------------------------
; DATOS trozo_6: El suelo de hexagonos del robot
;   0x9cd0..0xa056  (902 bytes)
DATA_trozo_6:
	defb 0c1h,0c0h,040h,040h,0bch,0ech,05bh,0bah,0bah,0bbh,0b8h,0b9h,0f8h,0ech,05bh,0bah,0bah,0bbh,0b8h,0b9h,0f8h,0ech,05bh,0bah,0bah,0bbh,0b8h,0b9h,0f8h,0ech,05bh,0bah,0bah,0bbh,0b8h,0b9h,0beh,040h,040h,0fah,0fbh	; 9cd0  ..@@..[.......[.......[.......[......@@..
	defb 0c1h,0c0h,040h,040h,040h,0b7h,0b8h,0b9h,0f8h,0ech,05bh,0bah,0bah,0bbh,0b8h,0b9h,0f8h,0ech,05bh,0bah,0bah,0bbh,0b8h,0b9h,0f8h,0ech,05bh,0bah,0bah,0bbh,0b8h,0b9h,0f8h,0ech,05bh,0bah,0bah,0bfh,040h,0fah,0fbh	; 9cf9  ..@@@.....[.......[.......[.......[...@..
	defb 0c1h,0c0h,040h,040h,0bch,0ech,05bh,0bah,0bah,0bbh,0b8h,0b9h,0f8h,0ech,05bh,0bah,0bah,0bbh,0b8h,0b9h,0f8h,0ech,05bh,0bah,0bah,0bbh,0b8h,0b9h,0f8h,0ech,05bh,0bah,0bah,0bbh,0b8h,0b9h,0beh,040h,040h,0fah,0fbh	; 9d22  ..@@..[.......[.......[.......[......@@..
	defb 0c1h,0c0h,040h,040h,040h,0b7h,0b8h,0b9h,0f8h,0ech,05bh,0bah,0bah,0bbh,0b8h,0b9h,0f8h,0ech,05bh,0bah,0bah,0bbh,0b8h,0b9h,0f8h,0ech,05bh,0bah,0bah,0bbh,0b8h,0b9h,0f8h,0ech,05bh,0bah,0bah,0bfh,040h,0fah,0fbh	; 9d4b  ..@@@.....[.......[.......[.......[...@..
	defb 0c1h,0c0h,040h,040h,0bch,0ech,05bh,0bah,0bah,0bbh,0b8h,0b9h,0f8h,0ech,05bh,0bah,0bah,0bbh,0b8h,0b9h,0f8h,0ech,05bh,0bah,0bah,0bbh,0b8h,0b9h,0f8h,0ech,05bh,0bah,0bah,0bbh,0b8h,0b9h,0beh,040h,040h,0fah,0fbh	; 9d74  ..@@..[.......[.......[.......[......@@..
	defb 0c1h,0c0h,040h,040h,040h,0b7h,0b8h,0b9h,0f8h,0ech,05bh,0bah,0bah,0bbh,0b8h,0b9h,0f8h,0ech,05bh,0bah,0bah,0bbh,0b8h,0b9h,0f8h,0ech,05bh,0bah,0bah,0bbh,0b8h,0b9h,0f8h,0ech,05bh,0bah,0bah,0bfh,040h,0fah,0fbh	; 9d9d  ..@@@.....[.......[.......[.......[...@..
	defb 0c1h,0c0h,040h,040h,0bch,0ech,05bh,0bah,0bah,0bbh,0b8h,0b9h,0f8h,0ech,05bh,0bah,0bah,0bbh,0b8h,0b9h,0f8h,0ech,05bh,0bah,0bah,0bbh,0b8h,0b9h,0f8h,0ech,05bh,0bah,0bah,0bbh,0b8h,0b9h,0beh,040h,040h,0fah,0fbh	; 9dc6  ..@@..[.......[.......[.......[......@@..
	defb 0c1h,0c0h,040h,040h,040h,0b7h,0b8h,0b9h,0f8h,0ech,05bh,0bah,0bah,0bbh,0b8h,0b9h,0f8h,0ech,05bh,0bah,0bah,0bbh,0b8h,0b9h,0f8h,0ech,05bh,0bah,0bah,0bbh,0b8h,0b9h,0f8h,0ech,05bh,0bah,0bah,0bfh,040h,0fah,0fbh	; 9def  ..@@@.....[.......[.......[.......[...@..
	defb 0c1h,0c0h,040h,040h,0bch,0ech,05bh,0bah,0bah,0bbh,0b8h,0b9h,0f8h,0ech,05bh,0bah,0bah,0bbh,0b8h,0b9h,0f8h,0ech,05bh,0bah,0bah,0bbh,0b8h,0b9h,0f8h,0ech,05bh,0bah,0bah,0bbh,0b8h,0b9h,0beh,040h,040h,0fah,0fbh	; 9e18  ..@@..[.......[.......[.......[......@@..
	defb 0c1h,0c0h,040h,040h,040h,0b7h,0b8h,0b9h,0f8h,0ech,05bh,0bah,0bah,0bbh,0b8h,0b9h,0f8h,0ech,05bh,0bah,0bah,0bbh,0b8h,0b9h,0f8h,0ech,05bh,0bah,0bah,0bbh,0b8h,0b9h,0f8h,0ech,05bh,0bah,0bah,0bfh,040h,0fah,0fbh	; 9e41  ..@@@.....[.......[.......[.......[...@..
	defb 0c1h,0c0h,040h,040h,0bch,0ech,05bh,0bah,0bah,0bbh,0b8h,0b9h,0f8h,0ech,05bh,0bah,0bah,0bbh,0b8h,0b9h,0f8h,0ech,05bh,0bah,0bah,0bbh,0b8h,0b9h,0f8h,0ech,05bh,0bah,0bah,0bbh,0b8h,0b9h,0beh,040h,040h,0fah,0fbh	; 9e6a  ..@@..[.......[.......[.......[......@@..
	defb 0c1h,0c0h,040h,040h,040h,040h,040h,040h,0bch,0ech,05bh,0bah,0bah,0bbh,0b8h,0b9h,0f8h,0ech,05bh,0bah,0bah,0bbh,0b8h,0b9h,0f8h,0ech,05bh,0bah,0bah,0bbh,0b8h,0b9h,0f8h,0ech,05bh,0bah,0bah,0bfh,040h,0fah,0fbh	; 9e93  ..@@@@@@..[.......[.......[.......[...@..
	defb 0c1h,0c0h,040h,040h,040h,040h,040h,040h,040h,040h,0bdh,0bdh,0f8h,0ech,05bh,0bah,0bah,0bbh,0b8h,0b9h,0f8h,0ech,05bh,0bah,0bah,0bbh,0b8h,0b9h,0f8h,0ech,05bh,0bah,0bah,0bbh,0b8h,0b9h,0beh,040h,040h,0fah,0fbh	; 9ebc  ..@@@@@@@@....[.......[.......[......@@..
	defb 001h,002h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,0bdh,0bdh,0f8h,0ech,05bh,0bah,0bah,0bbh,0b8h,0b9h,0f8h,0ech,05bh,0bah,0bah,0bbh,0b8h,0b9h,0f8h,0ech,05bh,0bah,0bah,0bfh,040h,0fah,0fbh	; 9ee5  ..@@@@@@@@@@@@....[.......[.......[...@..
	defb 003h,004h,005h,006h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,0b7h,0b8h,0b9h,0beh,040h,040h,0bah,0bah,0bbh,0b8h,0b9h,0f8h,0ech,05bh,0bah,0bah,0bbh,0b8h,0b9h,0beh,040h,040h,0fah,0fbh	; 9f0e  ....@@@@@@@@@@@@@....@@.......[......@@..
	defb 001h,002h,009h,00ah,00bh,00ch,015h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,0ech,0ech,0bfh,040h,040h,040h,040h,040h,0bah,0bah,0bbh,0b8h,0b9h,0f8h,0ech,05bh,0bah,0bah,0bfh,040h,0fah,0fbh	; 9f37  .......@@@@@@@@@@@@...@@@@@.......[...@..
	defb 003h,004h,005h,006h,017h,018h,019h,0d7h,02fh,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,0ech,0ech,0bfh,0bdh,0bdh,0beh,040h,040h,0fah,0fbh	; 9f60  ......../@@@@@@@@@@@@@@@@@@@@@@......@@..
	defb 0c1h,0c0h,009h,00ah,00bh,00ch,015h,01ch,01dh,016h,0edh,040h,040h,040h,040h,040h,040h,0eeh,0f1h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,0fah,0fbh	; 9f89  ...........@@@@@@..@@@@@@@@@@@@@@@@@@@@..
	defb 0c1h,0c0h,040h,040h,017h,018h,019h,0d7h,02fh,040h,040h,040h,040h,040h,040h,040h,040h,0eeh,0efh,0f4h,0f3h,0f0h,0f1h,040h,040h,040h,040h,0eeh,0f1h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,0fah,0fbh	; 9fb2  ..@@..../@@@@@@@@......@@@@..@@@@@@@@@@..
	defb 0c1h,0c0h,040h,040h,040h,040h,040h,01ch,01dh,016h,0edh,040h,040h,040h,040h,040h,040h,040h,040h,0f2h,0f5h,040h,040h,0f2h,0f3h,0f0h,0f1h,0eeh,0efh,0f4h,0f5h,040h,040h,040h,040h,040h,040h,040h,040h,0fah,0fbh	; 9fdb  ..@@@@@....@@@@@@@@..@@........@@@@@@@@..
	defb 0c1h,0c0h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,0f2h,0f3h,0f4h,0f5h,040h,040h,040h,040h,040h,040h,040h,040h,0fah,0fbh	; a004  ..@@@@@@@@@@@@@@@@@@@@@@@@@....@@@@@@@@..
	defb 0c1h,0c0h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,0fah,0fbh	; a02d  ..@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@..

; ----------------------------------------------------------------------
; DATOS trozo_7: La orilla y el muro de la entrada
;   0xa056..0xa3dc  (902 bytes)
DATA_trozo_7:
	defb 0c1h,0c0h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,0fah,0fbh	; a056  ..@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@..
	defb 0c1h,0c0h,040h,040h,040h,040h,040h,0eeh,0efh,0f0h,0f1h,040h,040h,040h,040h,040h,040h,040h,0a7h,0a8h,040h,040h,040h,040h,040h,040h,040h,040h,0efh,0f1h,040h,040h,040h,040h,040h,040h,040h,040h,040h,0fah,0fbh	; a07f  ..@@@@@....@@@@@@@..@@@@@@@@..@@@@@@@@@..
	defb 0c1h,0c0h,040h,040h,040h,040h,040h,040h,040h,0f2h,0f3h,0f7h,0f7h,0f4h,040h,040h,040h,040h,0eeh,0efh,0a9h,0aah,040h,040h,040h,040h,040h,040h,0eeh,0efh,0f4h,0f5h,040h,040h,040h,040h,040h,040h,040h,0fah,0fbh	; a0a8  ..@@@@@@@.....@@@@....@@@@@@....@@@@@@@..
	defb 0c1h,0c0h,040h,040h,040h,040h,040h,040h,040h,040h,040h,0eeh,0efh,0f7h,0f7h,0f0h,0f1h,040h,0a7h,0a8h,0f7h,0f7h,0f7h,0f7h,0f0h,0f1h,040h,040h,0eeh,0efh,0f7h,0f5h,040h,040h,040h,040h,040h,040h,040h,0fah,0fbh	; a0d1  ..@@@@@@@@@......@........@@....@@@@@@@..
	defb 0d8h,0d9h,0dah,0dbh,040h,040h,040h,040h,040h,040h,040h,040h,040h,0f2h,0f3h,0f7h,0f7h,0f4h,0f5h,040h,0a9h,0aah,0f4h,0f3h,0f7h,0f7h,0f7h,0f7h,0f0h,0f1h,0f2h,0f3h,0f7h,0f7h,0f0h,0f1h,040h,040h,040h,0fah,0fbh	; a0fa  ....@@@@@@@@@......@................@@@..
	defb 000h,0dch,0ddh,0deh,0dfh,0e0h,0e2h,040h,040h,040h,040h,040h,040h,040h,040h,0eeh,0efh,0f4h,0f5h,040h,040h,040h,040h,040h,040h,040h,0f2h,0f3h,0f7h,0f7h,0f7h,0f7h,0f0h,0f1h,0f2h,0f3h,0f4h,0f5h,040h,0fah,0fbh	; a123  .......@@@@@@@@....@@@@@@@............@..
	defb 000h,000h,000h,0deh,0ddh,0e1h,0ddh,0deh,0e3h,040h,040h,040h,040h,040h,040h,040h,040h,0f2h,0f5h,040h,040h,040h,0eeh,0f1h,040h,040h,040h,040h,0eeh,0efh,0f7h,0f7h,0f7h,0f7h,0f7h,0f7h,040h,040h,040h,0fah,0fbh	; a14c  .........@@@@@@@@..@@@..@@@@........@@@..
	defb 000h,000h,000h,000h,000h,0e1h,0ddh,0deh,0ddh,0e1h,0e4h,0dbh,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,0eeh,0efh,0f7h,0f4h,0eeh,0efh,0f0h,0f1h,0f2h,0f3h,0f7h,0f7h,0f7h,0f7h,0f4h,0f5h,040h,0fah,0fbh	; a175  ............@@@@@@@@@@................@..
	defb 000h,000h,000h,000h,000h,000h,0c0h,0deh,0ddh,0e1h,0ddh,0deh,0dfh,0e0h,0dah,0dbh,040h,040h,0e5h,0dbh,040h,040h,0eeh,0efh,0f4h,0f5h,0f7h,0f7h,0f7h,0f7h,0f4h,0f5h,0eeh,0efh,0f7h,0f7h,0f4h,0f5h,040h,0fah,0fbh	; a19e  ................@@..@@................@..
	defb 000h,000h,000h,000h,000h,000h,0c1h,0c0h,040h,0e1h,0ddh,0deh,0ddh,0e1h,0ddh,0deh,0dfh,0e0h,0dah,0dbh,0dfh,0e0h,0dah,0dbh,0f2h,0f3h,0f0h,0efh,0f7h,0f7h,0f4h,0f3h,0f0h,0f1h,0f2h,0f3h,0f4h,0f5h,040h,0fah,0fbh	; a1c7  ........@.............................@..
	defb 000h,000h,000h,000h,000h,000h,000h,0c2h,040h,040h,040h,0deh,0ddh,0e1h,0ddh,0deh,0ddh,0e1h,0ddh,0deh,0dfh,0e0h,0ddh,0deh,0dfh,0e0h,0dah,0dbh,0f2h,0f3h,0f4h,0f5h,040h,040h,0f2h,0f3h,0f0h,0f1h,040h,0fah,0fbh	; a1f0  ........@@@.....................@@....@..
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,0c3h,0c4h,0c5h,0c6h,0ebh,0ddh,0deh,0ddh,0e1h,0ddh,0deh,0ddh,0e1h,0ddh,0deh,0ddh,0e1h,0ddh,0deh,0dfh,0e0h,0dah,0dbh,040h,040h,040h,040h,040h,040h,0f2h,0fah,0fbh	; a219  ................................@@@@@@...
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0c7h,0c8h,0c9h,0cah,040h,0eah,0ebh,0ddh,0deh,0ddh,0e1h,0ddh,0deh,0ddh,0e1h,0ddh,0deh,0ddh,0e1h,0ddh,0deh,0dfh,0e0h,0dah,0dbh,040h,040h,040h,0fah,0fbh	; a242  ...............@....................@@@..
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0c2h,040h,040h,040h,040h,040h,0eah,0ebh,0ddh,0deh,0ddh,0e1h,0ddh,0deh,0ddh,0e1h,0ddh,0deh,0ddh,0e1h,0ddh,0deh,0dfh,0e0h,0dah,0e9h,0fbh	; a26b  ...............@@@@@.....................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0c3h,0c4h,0c5h,040h,040h,040h,040h,040h,0eah,0ebh,0ddh,0deh,0ddh,0e1h,0ddh,0deh,0ddh,0e1h,0ddh,0deh,0ddh,0e1h,0ddh,0e7h,0e8h	; a294  ...................@@@@@.................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0c7h,0c8h,0cbh,0c4h,040h,040h,040h,040h,040h,040h,0eah,0ebh,0ddh,0deh,0ddh,0e1h,0ddh,0deh,0ddh,0e1h,0ddh,0e7h,0e6h	; a2bd  ......................@@@@@@.............
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0cch,0cdh,0ceh,040h,040h,040h,040h,040h,040h,040h,040h,0eah,0ebh,0ddh,0deh,0ddh,0e1h,0ddh,0e7h,0e6h	; a2e6  ........................@@@@@@@@.........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0cfh,0d0h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,0eah,0ebh,0ddh,0e7h,0e6h	; a30f  ..........................@@@@@@@@@@.....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0c2h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,0fah,000h	; a338  ...........................@@@@@@@@@@@@..
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0d1h,0d7h,0cbh,0c4h,0d3h,040h,040h,040h,040h,040h,040h,0fah,0fbh	; a361  .................................@@@@@@..
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0cch,0cdh,0d6h,0d7h,0cbh,0c5h,040h,040h,0fah,0fbh	; a38a  .....................................@@..
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0cfh,0d2h,0d7h,0cdh,0cdh,0d4h,0d5h	; a3b3  .........................................

; ----------------------------------------------------------------------
; DATOS trozo_8: El muro de la salida y la otra orilla
;   0xa3dc..0xa762  (902 bytes)
DATA_trozo_8:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0c1h,06bh,06ch,06dh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a3dc  .............klm.........................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0c2h,040h,040h,040h,040h,06dh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a405  ..............@@@@m......................
	defb 000h,000h,000h,000h,0c1h,06bh,06ch,040h,06dh,000h,0c1h,06bh,0c0h,040h,06fh,0c3h,0c5h,040h,040h,040h,075h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a42e  .....kl@m..k.@o..@@@u....................
	defb 066h,067h,068h,069h,06ah,0c0h,040h,040h,040h,040h,06eh,0c0h,040h,040h,040h,040h,06ah,078h,0cbh,0c6h,072h,074h,076h,06fh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a457  fghij.@@@@n.@@@@jx..rtvo.................
	defb 0c1h,0c0h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,070h,0c7h,0d0h,073h,0ceh,040h,040h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a480  ..@@@@@@@@@@@@@@@@@p..s.@@...............
	defb 0d8h,0d9h,0dah,0dbh,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,071h,0c0h,040h,040h,0a7h,0a8h,040h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a4a9  ....@@@@@@@@@@@@@@@@@q.@@..@.............
	defb 0d8h,0dch,0ddh,0deh,0dfh,0e0h,0e2h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,0a9h,0aah,070h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a4d2  .......@@@@@@@@@@@@@@@@@@@@..p...........
	defb 0d8h,0dch,0ddh,0deh,0ddh,0e1h,0ddh,0deh,0e3h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,0a7h,0a8h,040h,040h,040h,040h,040h,040h,0ceh,06dh,000h,000h,000h,000h,000h,000h,000h,000h	; a4fb  .........@@@@@@@@@@@@@@..@@@@@@.m........
	defb 0d8h,0dch,0ddh,0deh,0ddh,0e1h,0ddh,0deh,0ddh,0e1h,0e4h,0dbh,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,0a9h,0aah,040h,040h,040h,040h,040h,040h,040h,040h,06dh,000h,000h,000h,000h,000h	; a524  ............@@@@@@@@@@@@@..@@@@@@@@m.....
	defb 0c1h,0c0h,0ddh,0deh,0ddh,0e1h,0ddh,0deh,0ddh,0e1h,0ddh,0deh,0dfh,0e0h,0dah,0dbh,040h,040h,0e5h,0dbh,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,070h,000h,000h,000h	; a54d  ................@@..@@@@@@@@@@@@@@@@@p...
	defb 001h,002h,040h,040h,0eah,0ebh,0ddh,0deh,0ddh,0e1h,0ddh,0deh,0ddh,0e1h,0ddh,0deh,0dfh,0e0h,0dah,0dbh,0dfh,0e0h,0dah,0dbh,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,077h,000h	; a576  ..@@....................@@@@@@@@@@@@@@@w.
	defb 003h,004h,005h,006h,040h,040h,040h,040h,0eah,0ebh,0ddh,0deh,0ddh,0e1h,0ddh,0deh,0ddh,0e1h,0ddh,0deh,0dfh,0e0h,0ddh,0deh,0dfh,0e0h,0dah,0dbh,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,0fah,0fbh	; a59f  ....@@@@....................@@@@@@@@@@@..
	defb 001h,002h,009h,00ah,00bh,00ch,015h,0eeh,0f1h,040h,040h,040h,0eah,0ebh,0ddh,0deh,0ddh,0e1h,0ddh,0deh,0ddh,0e1h,0ddh,0deh,0ddh,0e1h,0ddh,0deh,0dfh,0e0h,0dah,0dbh,040h,040h,040h,040h,040h,040h,040h,0fah,0fbh	; a5c8  .........@@@....................@@@@@@@..
	defb 003h,004h,005h,006h,017h,018h,019h,0d7h,02fh,0f2h,0f3h,0f0h,0f1h,040h,040h,040h,0eah,0ebh,0ddh,0deh,0ddh,0e1h,0ddh,0deh,0ddh,0e1h,0ddh,0deh,0ddh,0e1h,0ddh,0deh,0dfh,0e0h,0dah,0dbh,040h,040h,040h,0fah,0fbh	; a5f1  ......../....@@@....................@@@..
	defb 001h,002h,009h,00ah,00bh,00ch,015h,01ch,01dh,016h,0edh,040h,040h,0f2h,0f7h,040h,040h,040h,040h,040h,0eah,0ebh,0ddh,0deh,0ddh,0e1h,0ddh,0deh,0ddh,0e1h,0ddh,0deh,0ddh,0e1h,0ddh,0deh,0dfh,0e0h,0dah,0e9h,0fbh	; a61a  ...........@@..@@@@@.....................
	defb 003h,004h,005h,006h,017h,018h,019h,0d7h,02fh,040h,040h,040h,040h,0eeh,0efh,0f4h,0f5h,040h,040h,040h,0a7h,0a8h,040h,040h,0eah,0ebh,0ddh,0deh,0ddh,0e1h,0ddh,0deh,0ddh,0e1h,0ddh,0deh,0ddh,0e1h,0ddh,0e7h,0e8h	; a643  ......../@@@@....@@@..@@.................
	defb 001h,002h,009h,00ah,00bh,00ch,015h,01ch,01dh,016h,0edh,0eeh,0efh,0f0h,0efh,0f4h,0f5h,040h,040h,040h,040h,040h,0a9h,0aah,0eeh,0efh,0f7h,0f7h,0eah,0ebh,0ddh,0deh,0ddh,0e1h,0ddh,0deh,0ddh,0e1h,0ddh,0e7h,0e6h	; a66c  .................@@@@@...................
	defb 003h,004h,005h,006h,017h,018h,019h,0d7h,02fh,040h,040h,0eeh,0efh,0f7h,0f7h,0f4h,0f5h,040h,040h,040h,040h,040h,040h,040h,0eeh,0efh,0f7h,0f7h,0f7h,0f7h,040h,040h,0eah,0ebh,0ddh,0deh,0ddh,0e1h,0ddh,0e7h,0e6h	; a695  ......../@@......@@@@@@@......@@.........
	defb 0c1h,0c0h,009h,00ah,00bh,00ch,015h,01ch,01dh,016h,0edh,0eeh,0efh,0f7h,0f7h,0f4h,0f5h,040h,040h,040h,0f2h,0f3h,0f0h,0f1h,0eeh,0efh,0f7h,0f7h,0f7h,0f7h,0f4h,0f5h,040h,0a7h,0a8h,040h,0eah,0ebh,0ddh,0e7h,0e6h	; a6be  .................@@@............@..@.....
	defb 0c1h,0c0h,040h,040h,017h,018h,019h,0d7h,02fh,040h,040h,0eeh,0efh,0f4h,0f3h,0f4h,0f5h,040h,040h,05ch,05eh,040h,040h,040h,0f2h,0f3h,0f7h,0f7h,0f7h,0f7h,0f4h,0f5h,040h,040h,040h,0a9h,0aah,040h,040h,0fah,000h	; a6e7  ..@@..../@@......@@\^@@@........@@@..@@..
	defb 0c1h,0c0h,040h,040h,040h,040h,040h,01ch,01dh,016h,0edh,040h,040h,0f4h,0f5h,040h,040h,040h,040h,040h,040h,05dh,05fh,040h,040h,040h,040h,040h,0f2h,0f3h,0f4h,0f5h,040h,040h,040h,040h,040h,040h,040h,0fah,0fbh	; a710  ..@@@@@....@@..@@@@@@]_@@@@@....@@@@@@@..
	defb 0c1h,0c0h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,0fah,0fbh	; a739  ..@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@..

; ----------------------------------------------------------------------
; DATOS entradas_sonido: Un 7F y dos saltos, a 0xA769 y a 0xADA7: serian las
;   entradas del sonido. Nadie las usa, se llama directamente
;   0xa762..0xa769  (7 bytes)
DATA_entradas_sonido:
	defb 07fh	; a762
	defb 0c3h,069h,0a7h	; a763
	defb 0c3h,0a7h,0adh	; a766

; ======================================================================
; CODIGO 0xa769..0xa7a8  (63 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== EL SONIDO =====
; Siete voces de 32 bytes desde 0xE7B5 para los tres canales del PSG. Cada sonido usa las suyas, y al empezar tapa (bit 2) las que comparten canal; al acabar las destapa.
; ----------------------------------------------------------------------
sonido:		; Lo que toca en cada cuadro
	call sonido_peticion		;a769   ; hay algo nuevo?
	ld ix,0e7b5h		;a76c   ; la primera
	ld b,007h		;a770   ; las siete voces
sonido_voz:
	push bc			;a772
	bit 7,(ix+000h)		;a773   ; bit 7: en marcha
	call nz,voz		;a777
	ld de,00020h		;a77a   ; 32 bytes por voz
	add ix,de		;a77d
	pop bc			;a77f
	djnz sonido_voz		;a780   ; otra voz
	ret			;a782
sonido_peticion:		; 0xE7B0: 80, nada nuevo; de 81 a 90, un sonido
	ld a,(0e7b0h)		;a783   ; 0xE7B0: se pide un sonido
	bit 7,a		;a786
	jp z,calla_todo		;a788   ; sin el bit 7, todo callado
	cp 000h		;a78b
	jp z,calla_todo		;a78d
	cp 0ffh		;a790
	jp z,calla_todo		;a792
	ld hl,0a7b7h		;a795   ; de atras adelante
	ld bc,00010h		;a798   ; dieciseis
	cpdr		;a79b   ; el numero, en la lista
	ret nz			;a79d   ; no existe
	ld hl,0a7b8h		;a79e   ; BC es el puesto que ocupa
	add hl,bc			;a7a1
	add hl,bc			;a7a2
	ld a,(hl)			;a7a3
	inc hl			;a7a4
	ld h,(hl)			;a7a5
	ld l,a			;a7a6
	jp (hl)			;a7a7   ; a su arranque

; ----------------------------------------------------------------------
; DATOS numeros: Los dieciseis numeros, en el orden de los arranques
;   0xa7a8..0xa7b8  (16 bytes)
DATA_numeros:
	defb 081h,082h,08ch,084h,085h,086h,087h,088h,089h,08ah,08bh,083h,08dh,08eh,08fh,090h	; a7a8  ................

; ----------------------------------------------------------------------
; DATOS arranques: Donde empieza cada uno
;   0xa7b8..0xa7d8  (32 bytes)
DATA_arranques:
	defw 0a7d8h,0a7fch,0a80fh,0a830h,0a856h,0a869h,0a88fh,0a8b0h	; a7b8
	defw 0a8ceh,0a8f0h,0a903h,0a93ch,0a95ch,0a97dh,0a99eh,0a9b1h	; a7c8

; ======================================================================
; CODIGO 0xa7d8..0xab10  (824 bytes)
; ======================================================================


son_81:		; La musica de la fortaleza
	ld hl,0e7b3h		;a7d8   ; 0xE7B3: lo que esta sonando
	ld a,(hl)			;a7db
	and 040h		;a7dc   ; con el robot estallando, no
	jp nz,peticion_atendida		;a7de   ; pues nada
	ld c,0b8h		;a7e1   ; los tres canales, con tono y sin ruido
	call mezclador		;a7e3   ; el registro 7
	ld hl,0e7b1h		;a7e6   ; 0xE7B1: voces que se tapan o destapan
	ld (hl),007h		;a7e9   ; tapa las tres primeras
	call tapa_voces		;a7eb   ; las que comparten los canales A, B y C
	call calla_canales		;a7ee   ; callados hasta el proximo cuadro
	ld hl,0af11h		;a7f1   ; sus tres voces, desde la quinta
	ld de,0e835h		;a7f4   ; la quinta
	xor a			;a7f7
	ex af,af'			;a7f8
	jp carga_voces		;a7f9   ; a su sitio
son_82:		; Silencio: borra las siete voces
	call calla_todo		;a7fc
	ld c,0b8h		;a7ff   ; B8: tono en los tres canales, sin ruido
	call mezclador		;a801
	ld hl,0b097h		;a804   ; una pieza que solo dice "fin"
	ld de,0e7b5h		;a807
	xor a			;a80a
	ex af,af'			;a80b
	jp carga_voces		;a80c
son_8C:		; Disparo del enemigo
	ld hl,0e7b3h		;a80f   ; 0xE7B3: lo que esta sonando
	ld a,(hl)			;a812
	and 06ch		;a813   ; si suena algo mas importante, no
	jp nz,peticion_atendida		;a815   ; pues nada
	set 4,(hl)		;a818
	ld hl,0e7b2h		;a81a   ; 0xE7B2: voces que se tapan o destapan (ruido)
	ld (hl),010h		;a81d   ; la quinta
	call tapa_voces		;a81f
	call calla_canales		;a822
	ld hl,0b0abh		;a825   ; una voz
	ld de,0e7b5h		;a828   ; en la primera
	xor a			;a82b
	ex af,af'			;a82c
	jp carga_voces		;a82d
son_84:		; Disparo de la nave
	ld hl,0e7b3h		;a830   ; 0xE7B3: lo que esta sonando
	ld a,(hl)			;a833
	and 011h		;a834
	jp nz,peticion_atendida		;a836   ; pues nada
	set 1,(hl)		;a839
	ld c,09ch		;a83b   ; 9C: tono en A y B, y ruido en C
	call mezclador		;a83d
	ld hl,0e7b2h		;a840   ; 0xE7B2: voces que se tapan o destapan (ruido)
	ld (hl),040h		;a843   ; la septima
	call tapa_voces		;a845
	call calla_canales		;a848
	ld hl,0b435h		;a84b   ; una voz de ruido
	ld de,0e815h		;a84e   ; en la cuarta
	xor a			;a851
	ex af,af'			;a852
	jp carga_voces		;a853
son_85:		; La nave estalla
	call calla_todo		;a856   ; calla todo lo demas
	ld c,09ch		;a859   ; 9C: ruido en el canal C
	call mezclador		;a85b
	ld hl,0b12fh		;a85e   ; una voz de ruido
	ld de,0e815h		;a861   ; en la cuarta
	xor a			;a864
	ex af,af'			;a865
	jp carga_voces		;a866
son_86:		; Explosion
	ld hl,0e7b3h		;a869   ; 0xE7B3: lo que esta sonando
	ld a,(hl)			;a86c
	and 010h		;a86d
	jp nz,peticion_atendida		;a86f   ; pues nada
	set 0,(hl)		;a872
	ld c,09ch		;a874
	call mezclador		;a876
	ld hl,0e7b2h		;a879   ; 0xE7B2: voces que se tapan o destapan (ruido)
	ld (hl),040h		;a87c   ; la septima
	call tapa_voces		;a87e
	call calla_canales		;a881
	ld hl,0b179h		;a884   ; una voz de ruido
	ld de,0e815h		;a887   ; en la cuarta
	xor a			;a88a
	ex af,af'			;a88b
	jp carga_voces		;a88c
son_87:		; El robot aparece o estalla
	ld hl,0e7b3h		;a88f   ; 0xE7B3: lo que esta sonando
	ld a,(hl)			;a892
	and 008h		;a893
	jp nz,peticion_atendida		;a895   ; pues nada
	set 6,(hl)		;a898
	ld hl,0e7b1h		;a89a   ; 0xE7B1: voces que se tapan o destapan
	ld (hl),030h		;a89d   ; la quinta y la sexta
	call tapa_voces		;a89f
	call calla_canales		;a8a2
	ld hl,0b1aeh		;a8a5   ; dos voces
	ld de,0e7b5h		;a8a8   ; en la primera y la segunda
	xor a			;a8ab
	ex af,af'			;a8ac
	jp carga_voces		;a8ad
son_88:		; El motor en el espacio
	call tono_del_motor		;a8b0   ; el tono sale de la altura
	ld hl,0e7b3h		;a8b3   ; 0xE7B3: lo que esta sonando
	set 2,(hl)		;a8b6   ; bit 2: motor o rayos
	ld hl,0e7b1h		;a8b8   ; 0xE7B1: voces que se tapan o destapan
	ld (hl),001h		;a8bb   ; la primera
	call tapa_voces		;a8bd
	call calla_canales		;a8c0
	ld hl,0b23bh		;a8c3   ; una voz, que enseguida salta a la partitura de la RAM
	ld de,0e835h		;a8c6   ; en la quinta
	xor a			;a8c9
	ex af,af'			;a8ca
	jp carga_voces		;a8cb
son_89:		; La alarma del combustible
	ld hl,0e7b3h		;a8ce   ; 0xE7B3: lo que esta sonando
	set 5,(hl)		;a8d1   ; bit 5: alarma del combustible
	ld hl,0e7b1h		;a8d3   ; 0xE7B1: voces que se tapan o destapan
	ld (hl),020h		;a8d6   ; la sexta
	call tapa_voces		;a8d8
	call calla_canales		;a8db
	ld c,001h		;a8de
	ld b,000h		;a8e0
	call borra_voz		;a8e2   ; calla la segunda voz antes
	ld hl,0b25eh		;a8e5   ; una voz
	ld de,0e7d5h		;a8e8   ; en la segunda
	xor a			;a8eb
	ex af,af'			;a8ec
	jp carga_voces		;a8ed
son_8A:		; "GAME START"
	call calla_todo		;a8f0
	ld c,0b8h		;a8f3   ; sin ruido
	call mezclador		;a8f5
	ld hl,0b2b0h		;a8f8   ; tres voces
	ld de,0e7b5h		;a8fb   ; desde la primera
	xor a			;a8fe
	ex af,af'			;a8ff
	jp carga_voces		;a900
son_8B:		; Enemigo a tiro
	ld hl,0e7b3h		;a903   ; 0xE7B3: lo que esta sonando
	ld a,(hl)			;a906
	and 084h		;a907   ; ya suena
	push hl			;a909
	jp z,son_8B_empieza		;a90a
	xor a			;a90d
	ld ix,0e7b5h		;a90e   ; alarga la nota en vez de empezar otra vez
	ld (ix+003h),a		;a912   ; la cuenta de la nota, parte baja
	ld (ix+004h),a		;a915   ; la cuenta, parte alta
	pop hl			;a918
	res 2,(hl)		;a919
	ld a,080h		;a91b
	ld (0e7b0h),a		;a91d   ; suena: nada
	jp peticion_atendida		;a920   ; y no carga nada
son_8B_empieza:
	pop hl			;a923
	set 7,(hl)		;a924
	ld hl,0e7b1h		;a926   ; 0xE7B1: voces que se tapan o destapan
	ld (hl),010h		;a929   ; la quinta
	call tapa_voces		;a92b
	call calla_canales		;a92e
	ld hl,0b28eh		;a931   ; una voz
	ld de,0e7b5h		;a934   ; en la primera
	xor a			;a937
	ex af,af'			;a938
	jp carga_voces		;a939
son_83:		; Un ruido que nadie pide: ningun programa pone 83 en 0xE7B0
	ld c,09ch		;a93c
	call mezclador		;a93e
	ld hl,0e7b3h		;a941   ; 0xE7B3: lo que esta sonando
	set 4,(hl)		;a944   ; bit 4: ruido que manda
	ld hl,0e7b2h		;a946   ; 0xE7B2: voces que se tapan o destapan (ruido)
	ld (hl),040h		;a949   ; la septima
	call tapa_voces		;a94b
	call calla_canales		;a94e
	ld hl,0b0f7h		;a951   ; una voz de ruido
	ld de,0e815h		;a954   ; en la cuarta
	xor a			;a957
	ex af,af'			;a958
	jp carga_voces		;a959
son_8D:		; Los rayos que cruzan
	ld hl,0e7b3h		;a95c   ; 0xE7B3: lo que esta sonando
	ld a,(hl)			;a95f
	and 028h		;a960
	jp nz,peticion_atendida		;a962   ; pues nada
	set 2,(hl)		;a965
	ld hl,0e7b1h		;a967   ; 0xE7B1: voces que se tapan o destapan
	ld (hl),030h		;a96a   ; la quinta y la sexta
	call tapa_voces		;a96c
	call calla_canales		;a96f
	ld hl,0b470h		;a972   ; dos voces
	ld de,0e7b5h		;a975   ; en la primera y la segunda
	xor a			;a978
	ex af,af'			;a979
	jp carga_voces		;a97a
son_8E:		; El misil
	ld hl,0e7b3h		;a97d   ; 0xE7B3: lo que esta sonando
	set 3,(hl)		;a980   ; bit 3: misil
	bit 5,(hl)		;a982   ; si suena la alarma...
	ld hl,0e7b1h		;a984   ; 0xE7B1: voces que se tapan o destapan
	ld (hl),030h		;a987   ; la quinta y la sexta
	jr z,son_8E_sigue		;a989
	set 6,(hl)		;a98b   ; ...se respeta
son_8E_sigue:
	call tapa_voces		;a98d
	call calla_canales		;a990
	ld hl,0b52dh		;a993   ; dos voces
	ld de,0e7b5h		;a996   ; en la primera y la segunda
	xor a			;a999
	ex af,af'			;a99a
	jp carga_voces		;a99b
son_8F:		; Ronda acabada
	call calla_todo		;a99e
	ld c,0b8h		;a9a1
	call mezclador		;a9a3
	ld hl,0b5c2h		;a9a6   ; dos voces
	ld de,0e7b5h		;a9a9   ; en la primera y la segunda
	xor a			;a9ac
	ex af,af'			;a9ad
	jp carga_voces		;a9ae
son_90:		; El misil, derribado
	ld hl,0e7b3h		;a9b1   ; 0xE7B3: lo que esta sonando
	ld a,(hl)			;a9b4
	and 010h		;a9b5
	jp nz,peticion_atendida		;a9b7   ; pues nada
	ld c,09ch		;a9ba   ; ruido
	call mezclador		;a9bc
	set 0,(hl)		;a9bf
	ld hl,0e7b2h		;a9c1   ; 0xE7B2: voces que se tapan o destapan (ruido)
	ld (hl),040h		;a9c4   ; la septima
	call tapa_voces		;a9c6
	call calla_canales		;a9c9
	ld c,000h		;a9cc
	ld b,000h		;a9ce
	call borra_voz		;a9d0   ; calla el misil
	ld c,001h		;a9d3   ; y su segunda voz
	call borra_voz		;a9d5
	ld hl,0e7b1h		;a9d8   ; 0xE7B1: voces que se tapan o destapan
	ld (hl),030h		;a9db   ; devuelve la quinta y la sexta
	call destapa_voces		;a9dd
	ld hl,0b179h		;a9e0   ; la misma explosion que 86
	ld de,0e815h		;a9e3   ; en la cuarta
	xor a			;a9e6
	ex af,af'			;a9e7
	jp carga_voces		;a9e8
carga_voces:		; HL, la pieza; DE, la primera voz
	ld a,(hl)			;a9eb   ; su cabecera
	inc hl			;a9ec
	ld h,(hl)			;a9ed
	ld l,a			;a9ee
	ld b,(hl)			;a9ef   ; cuantas voces
	inc hl			;a9f0
carga_voz:
	push bc			;a9f1   ; las voces que faltan
	ld a,(hl)			;a9f2
	inc hl			;a9f3
	push hl			;a9f4
	ld h,(hl)			;a9f5
	ld l,a			;a9f6
	ld bc,0000eh		;a9f7   ; catorce bytes de la ROM
	ldir		;a9fa   ; a la ficha de la voz
	ex af,af'			;a9fc
	ld (de),a			;a9fd   ; el numero de pieza: siempre 0
	ex af,af'			;a9fe
	inc de			;a9ff
	xor a			;aa00
	ld b,011h		;aa01   ; y diecisiete a cero
carga_voz_ceros:
	ld (de),a			;aa03
	inc de			;aa04
	djnz carga_voz_ceros		;aa05
	pop hl			;aa07
	inc hl			;aa08
	pop bc			;aa09
	djnz carga_voz		;aa0a   ; otra voz
peticion_atendida:
	ld a,080h		;aa0c   ; 80: nada pendiente
	ld (0e7b0h),a		;aa0e   ; suena: nada
	ret			;aa11

; ----------------------------------------------------------------------
; ===== UNA VOZ =====
; +0 avisos, +1 canal, +2 lo que dura la unidad, +3 cuenta, +5 fin de la nota, +7 por donde va, +9 transporte, +A pila, +B ondulacion, +C envolvente, +D volumen, +11 tono, +13 tono que suena, +15 tono al que va, +17 volumen que suena.
; ----------------------------------------------------------------------
voz:
	ld e,(ix+003h)		;aa12   ; la cuenta de la nota, parte baja
	ld d,(ix+004h)		;aa15   ; la cuenta, parte alta
	inc de			;aa18   ; un cuadro mas
	ld (ix+003h),e		;aa19   ; la cuenta de la nota, parte baja
	ld (ix+004h),d		;aa1c   ; la cuenta, parte alta
	ld l,(ix+005h)		;aa1f   ; el final de la nota, parte baja
	ld h,(ix+006h)		;aa22   ; el final, parte alta
	or a			;aa25
	sbc hl,de		;aa26   ; la nota se acaba
	call z,nota_siguiente		;aa28   ; la siguiente
	ld e,(ix+011h)		;aa2b   ; su tono
	ld d,(ix+012h)		;aa2e   ; el tono de la nota, parte alta
	ld a,e			;aa31
	or d			;aa32
	jr nz,voz_tono		;aa33   ; cero es silencio
	ld (ix+017h),000h		;aa35   ; el volumen que va a sonar
	jp voz_al_psg_volumen		;aa39   ; solo el volumen
voz_tono:
	bit 5,(ix+000h)		;aa3c   ; bit 5: barrido
	jr nz,voz_barrido		;aa40
	ld a,(ix+00bh)		;aa42   ; con ondulacion?
	or a			;aa45
	jr nz,voz_ondula		;aa46
	ld (ix+013h),e		;aa48   ; tal cual
	ld (ix+014h),d		;aa4b   ; el tono que va a sonar, parte alta
	jr voz_volumen		;aa4e
voz_ondula:
	dec a			;aa50
	ld hl,0aef0h		;aa51   ; la tabla de piezas...
	inc hl			;aa54
	ld c,(ix+00eh)		;aa55   ; su pieza
	ld b,000h		;aa58
	add hl,bc			;aa5a
	add hl,bc			;aa5b
	ld c,(hl)			;aa5c   ; la pieza
	inc hl			;aa5d
	ld h,(hl)			;aa5e
	ld l,c			;aa5f
	ld c,004h		;aa60   ; ...y la quinta palabra de la cabecera: las ondulaciones
	add hl,bc			;aa62
	ld c,(hl)			;aa63
	inc hl			;aa64
	ld h,(hl)			;aa65
	ld l,c			;aa66
	ld c,a			;aa67   ; cual de las cinco
	ld b,000h		;aa68
	add hl,bc			;aa6a
	add hl,bc			;aa6b
	ld a,(hl)			;aa6c   ; donde empieza
	inc hl			;aa6d
	ld h,(hl)			;aa6e
	ld l,a			;aa6f
	call ondulacion		;aa70   ; un paso
	jr voz_volumen		;aa73
voz_barrido:		; El tono va de uno a otro durante la nota
	push de			;aa75
	ld l,(ix+015h)		;aa76   ; a donde va
	ld h,(ix+016h)		;aa79   ; el tono de llegada, parte alta
	or a			;aa7c
	sbc hl,de		;aa7d   ; cuanto hay de diferencia
	push af			;aa7f
	ld a,l			;aa80
	jp p,voz_barrido_cuenta		;aa81
	neg		;aa84
voz_barrido_cuenta:
	ld h,a			;aa86
	ld e,(ix+003h)		;aa87   ; la cuenta de la nota, parte baja
	call por		;aa8a   ; por lo que lleva
	ld e,(ix+005h)		;aa8d   ; el final de la nota, parte baja
	call entre		;aa90   ; entre lo que dura
	ld e,a			;aa93
	ld d,000h		;aa94
	pop af			;aa96
	ld a,e			;aa97
	jp p,voz_barrido_suma		;aa98   ; hacia arriba o hacia abajo
	neg		;aa9b
	jr z,voz_barrido_suma		;aa9d
	dec d			;aa9f
	ld e,a			;aaa0
voz_barrido_suma:
	pop hl			;aaa1
	add hl,de			;aaa2   ; el tono de ahora
	ld (ix+013h),l		;aaa3   ; el tono que va a sonar, parte baja
	ld (ix+014h),h		;aaa6   ; el tono que va a sonar, parte alta
voz_volumen:
	ld a,(ix+00ch)		;aaa9   ; su envolvente
	or a			;aaac
	jr nz,voz_envolvente		;aaad   ; con envolvente
	ld a,(ix+00dh)		;aaaf   ; fijo
	and 00fh		;aab2   ; de 0 a 15
	ld (ix+017h),a		;aab4   ; el volumen que va a sonar
	jr voz_al_psg		;aab7
voz_envolvente:
	dec a			;aab9
	ld hl,0aef0h		;aaba   ; siempre por la pieza 0: la tabla es la misma para todas
	inc hl			;aabd
	ld b,000h		;aabe
	ld c,(hl)			;aac0
	inc hl			;aac1
	ld h,(hl)			;aac2
	ld l,c			;aac3
	ld c,002h		;aac4   ; la tercera palabra de la cabecera: las envolventes
	add hl,bc			;aac6
	ld c,(hl)			;aac7
	inc hl			;aac8
	ld h,(hl)			;aac9
	ld l,c			;aaca
	ld c,a			;aacb   ; cual de las ocho
	ld b,000h		;aacc
	add hl,bc			;aace
	add hl,bc			;aacf
	ld a,(hl)			;aad0   ; donde empieza
	inc hl			;aad1
	ld h,(hl)			;aad2
	ld l,a			;aad3
	call envolvente		;aad4   ; un paso
voz_al_psg:
	bit 6,(ix+000h)		;aad7   ; bit 6: sin tono
	jr nz,voz_al_psg_volumen		;aadb
	ld hl,0ab10h		;aadd   ; el registro del tono de este canal
	call registro_del_canal		;aae0   ; cual es el suyo
	ld a,(ix+013h)		;aae3   ; el tono que va a sonar, parte baja
	ld e,a			;aae6
	ld a,c			;aae7
	call escribe_psg		;aae8   ; la parte baja
	ld hl,0ab14h		;aaeb   ; y el de la parte alta
	call registro_del_canal		;aaee
	ld a,c			;aaf1
	cp 006h		;aaf2   ; el tercer canal con ruido
	jr z,voz_al_psg_volumen		;aaf4
	ld a,(ix+014h)		;aaf6   ; el tono que va a sonar, parte alta
	and 00fh		;aaf9   ; solo hay cuatro bits
	ld e,a			;aafb
	ld a,c			;aafc
	call escribe_psg		;aafd   ; la parte alta
voz_al_psg_volumen:
	ld hl,0ab18h		;ab00
	call registro_del_canal		;ab03   ; cual es el suyo
	ld a,(ix+017h)		;ab06   ; el volumen que va a sonar
	and 01fh		;ab09
	ld e,a			;ab0b
	ld a,c			;ab0c
	jp escribe_psg		;ab0d   ; el volumen

; ----------------------------------------------------------------------
; DATOS reg_tono: Registro de la parte baja del tono: A, B, C y 6 (el ruido)
;   0xab10..0xab14  (4 bytes)
DATA_reg_tono:
	defb 000h,002h,004h,006h	; ab10

; ----------------------------------------------------------------------
; DATOS reg_tono_alto: Y el de la parte alta
;   0xab14..0xab18  (4 bytes)
DATA_reg_tono_alto:
	defb 001h,003h,005h,006h	; ab14

; ----------------------------------------------------------------------
; DATOS reg_volumen
;   0xab18..0xab1c  (4 bytes)
DATA_reg_volumen:
	defb 008h,009h,00ah,00ah	; ab18

; ======================================================================
; CODIGO 0xab1c..0xac25  (265 bytes)
; ======================================================================


envolvente_repite:
	ld (ix+00fh),a		;ab1c   ; el paso de la envolvente
envolvente:		; Medio byte por paso; los pasos 0 a 2 son ordenes
	push hl			;ab1f
	ld a,(ix+00fh)		;ab20   ; el paso de la envolvente
	srl a		;ab23   ; dos pasos por byte
	push af			;ab25
	ld c,a			;ab26
	ld b,000h		;ab27
	add hl,bc			;ab29   ; su byte
	pop af			;ab2a
	ld a,(hl)			;ab2b
	pop hl			;ab2c
	jr c,envolvente_paso		;ab2d   ; el medio byte de abajo
	rrca			;ab2f   ; el de arriba
	rrca			;ab30
	rrca			;ab31
	rrca			;ab32
	or a			;ab33
	jr z,envolvente_repite		;ab34   ; 0: desde el principio
	cp 010h		;ab36   ; 1: se queda en el anterior
	jr nz,envolvente_silencio		;ab38
	dec (ix+00fh)		;ab3a   ; un paso atras
	jr envolvente		;ab3d
envolvente_silencio:
	cp 020h		;ab3f   ; 2: silencio
	jr z,envolvente_cero		;ab41
envolvente_paso:
	inc (ix+00fh)		;ab43   ; uno mas: el paso de la envolvente
	or 0f0h		;ab46   ; el paso, con unos delante: es negativo
	add a,(ix+00dh)		;ab48   ; menos lo que falte para quince
	inc a			;ab4b
	jr c,envolvente_pone		;ab4c   ; no baja de cero
envolvente_cero:
	xor a			;ab4e
envolvente_pone:
	ld (ix+017h),a		;ab4f   ; el volumen que va a sonar
	ret			;ab52
ondulacion_repite:
	ld (ix+010h),a		;ab53   ; el paso de la ondulacion
ondulacion:		; Lo mismo, sumado al tono
	push hl			;ab56
	ld a,(ix+010h)		;ab57   ; el paso de la ondulacion
	srl a		;ab5a
	push af			;ab5c
	ld c,a			;ab5d
	ld b,000h		;ab5e
	add hl,bc			;ab60   ; su byte
	pop af			;ab61
	ld a,(hl)			;ab62
	pop hl			;ab63
	jr c,ondulacion_paso		;ab64
	rrca			;ab66   ; el medio byte de arriba
	rrca			;ab67
	rrca			;ab68
	rrca			;ab69
	or a			;ab6a
	jp z,ondulacion_repite		;ab6b
	cp 010h		;ab6e
	jr nz,ondulacion_paso		;ab70
	dec (ix+010h)		;ab72   ; un paso atras
	jr ondulacion		;ab75
ondulacion_paso:
	inc (ix+010h)		;ab77   ; uno mas: el paso de la ondulacion
	cpl			;ab7a   ; quince menos el paso
	and 00fh		;ab7b
	ld l,a			;ab7d
	ld h,000h		;ab7e
	ex de,hl			;ab80
	add hl,de			;ab81   ; el tono, un poco mas grave
	ld (ix+013h),l		;ab82   ; el tono que va a sonar, parte baja
	ld (ix+014h),h		;ab85   ; el tono que va a sonar, parte alta
	ret			;ab88
nota_siguiente:
	call tono_del_motor		;ab89   ; el tono del motor, al dia
	ld e,(ix+007h)		;ab8c   ; por donde va en la partitura, parte baja
	ld d,(ix+008h)		;ab8f   ; por donde va, parte alta
lee_partitura:
	ld a,(de)			;ab92   ; un byte
	inc de			;ab93
	or a			;ab94
	jp m,orden		;ab95   ; 80 o mas: una orden
	bit 3,(ix+000h)		;ab98   ; bit 3: tonos sin tabla
	jr nz,nota_directa		;ab9c
	or a			;ab9e
	jr z,nota_de_la_tabla		;ab9f   ; cero: silencio
	add a,(ix+009h)		;aba1   ; el transporte
nota_de_la_tabla:
	ld hl,0ae76h		;aba4   ; la tabla de notas
	ld c,a			;aba7
	ld b,000h		;aba8
	add hl,bc			;abaa   ; dos bytes por nota
	add hl,bc			;abab
	ld a,(hl)			;abac
	ld (ix+011h),a		;abad   ; el tono de la nota, parte baja
	inc hl			;abb0
	ld a,(hl)			;abb1
	ld (ix+012h),a		;abb2   ; el tono de la nota, parte alta
	bit 5,(ix+000h)		;abb5   ; con barrido hay otra nota: la de llegada
	jr z,nota_duracion		;abb9
	ld a,(de)			;abbb   ; la nota de llegada
	inc de			;abbc
	add a,(ix+009h)		;abbd   ; con el mismo transporte
	ld hl,0ae76h		;abc0
	ld c,a			;abc3
	ld b,000h		;abc4
	add hl,bc			;abc6
	add hl,bc			;abc7
	ld a,(hl)			;abc8
	ld (ix+015h),a		;abc9   ; el tono de llegada, parte baja
	inc hl			;abcc
	ld a,(hl)			;abcd
	ld (ix+016h),a		;abce   ; el tono de llegada, parte alta
nota_duracion:
	push de			;abd1
	ld a,(de)			;abd2   ; cuanto dura
	ld h,a			;abd3
	ld e,(ix+002h)		;abd4   ; cuanto dura la unidad
	call por		;abd7   ; por la unidad
	pop de			;abda
	ld (ix+005h),l		;abdb   ; el final de la nota, parte baja
	ld (ix+006h),h		;abde   ; el final, parte alta
	xor a			;abe1
	ld (ix+00fh),a		;abe2   ; la envolvente, desde el principio
	inc de			;abe5   ; el byte siguiente
	ld (ix+007h),e		;abe6   ; por donde va en la partitura, parte baja
	ld (ix+008h),d		;abe9   ; por donde va, parte alta
	xor a			;abec   ; la cuenta, a cero
	ld (ix+003h),a		;abed   ; la cuenta de la nota, parte baja
	ld (ix+004h),a		;abf0   ; la cuenta, parte alta
	ret			;abf3
nota_directa:		; Dos bytes de tono, el alto primero
	ld (ix+012h),a		;abf4   ; el tono de la nota, parte alta
	ld a,(de)			;abf7   ; la parte baja
	inc de			;abf8
	ld (ix+011h),a		;abf9   ; el tono de la nota, parte baja
	bit 5,(ix+000h)		;abfc
	jr z,nota_duracion		;ac00
	ld a,(de)			;ac02   ; el tono de llegada, tambien directo
	inc de			;ac03
	ld (ix+016h),a		;ac04   ; el tono de llegada, parte alta
	ld a,(de)			;ac07
	inc de			;ac08
	ld (ix+015h),a		;ac09   ; el tono de llegada, parte baja
	jr nota_duracion		;ac0c   ; y la duracion
orden:
	ld hl,orden_hecha		;ac0e   ; a la vuelta, 0xAC21
	push hl			;ac11
	and 03fh		;ac12   ; su numero
	ld hl,0ac25h		;ac14   ; la tabla de ordenes
	ld c,a			;ac17
	ld b,000h		;ac18
	add hl,bc			;ac1a
	add hl,bc			;ac1b
	ld a,(hl)			;ac1c
	inc hl			;ac1d
	ld h,(hl)			;ac1e
	ld l,a			;ac1f
	jp (hl)			;ac20   ; a su rutina, con el byte siguiente en DE
orden_hecha:
	inc de			;ac21   ; se salta su dato
	jp lee_partitura		;ac22   ; y sigue leyendo

; ----------------------------------------------------------------------
; DATOS ordenes: Dieciocho rutinas, para las ordenes 80 a 91
;   0xac25..0xac49  (36 bytes)
DATA_ordenes:
	defw 0ac49h,0ac4eh,0acc0h,0ac63h,0ac6ah,0ac6fh,0ac74h,0ac7ah,0ac95h	; ac25
	defw 0aca8h,0acaeh,0acb4h,0acbah,0acd3h,0acfch,0ad1eh,0ad3eh,0ad58h	; ac37

; ======================================================================
; CODIGO 0xac49..0xac53  (10 bytes)
; ======================================================================


orden_80:		; Lo que dura la unidad, en cuadros
	ld a,(de)			;ac49   ; su dato
	ld (ix+002h),a		;ac4a   ; cuanto dura la unidad
	ret			;ac4d
orden_81:		; Volumen
	ld a,(de)			;ac4e   ; su dato
	ld (ix+00dh),a		;ac4f   ; su volumen
	ret			;ac52

; ----------------------------------------------------------------------
; DATOS volumenes_sin_uso: Dieciseis volumenes, de 0F a 00, con el 07 delante
;   del 08. No hay ninguna palabra AC53 en la ROM
;   0xac53..0xac63  (16 bytes)
DATA_volumenes_sin_uso:
	defb 00fh,00eh,00dh,00ch,00bh,00ah,009h,007h,008h,006h,005h,004h,003h,002h,001h,000h	; ac53  ................

; ======================================================================
; CODIGO 0xac63..0xad72  (271 bytes)
; ======================================================================


orden_83:		; Ruido
	ld c,09ch		;ac63
	call mezclador		;ac65   ; a los tres canales
	dec de			;ac68   ; no lleva dato: deshace el salto de 0xAC21
	ret			;ac69
orden_84:		; Envolvente
	ld a,(de)			;ac6a   ; cual, de 1 en adelante; 0, ninguna
	ld (ix+00ch),a		;ac6b   ; su envolvente
	ret			;ac6e
orden_85:		; Ondulacion
	ld a,(de)			;ac6f   ; cual
	ld (ix+00bh),a		;ac70   ; su ondulacion
	ret			;ac73
orden_86:		; Salta a otro sitio
	ex de,hl			;ac74
	ld e,(hl)			;ac75   ; la direccion nueva
	inc hl			;ac76
	ld d,(hl)			;ac77
	dec de			;ac78   ; deshace el salto de 0xAC21
	ret			;ac79
orden_87:		; Va y vuelve
	ld a,(de)			;ac7a   ; adonde va
	ld c,a			;ac7b
	inc de			;ac7c
	ld a,(de)			;ac7d
	ld b,a			;ac7e
	push bc			;ac7f
	push ix		;ac80   ; la ficha de la voz
	pop hl			;ac82
	dec (ix+00ah)		;ac83   ; la pila esta en la propia voz
	ld c,(ix+00ah)		;ac86   ; la pila de la voz
	dec (ix+00ah)		;ac89   ; uno menos: la pila de la voz
	ld b,000h		;ac8c
	add hl,bc			;ac8e
	ld (hl),d			;ac8f   ; por donde seguir a la vuelta
	dec hl			;ac90
	ld (hl),e			;ac91
	pop de			;ac92   ; el sitio nuevo
	dec de			;ac93
	ret			;ac94
orden_88:		; Vuelve
	push ix		;ac95   ; la ficha de la voz
	pop hl			;ac97
	ld c,(ix+00ah)		;ac98   ; la pila de la voz
	ld b,000h		;ac9b
	add hl,bc			;ac9d
	ld e,(hl)			;ac9e   ; por donde iba
	inc hl			;ac9f
	ld d,(hl)			;aca0
	inc (ix+00ah)		;aca1   ; uno mas: la pila de la voz
	inc (ix+00ah)		;aca4   ; uno mas: la pila de la voz
	ret			;aca7
orden_89:		; Empiezan los barridos
	set 5,(ix+000h)		;aca8
	dec de			;acac   ; sin dato
	ret			;acad
orden_8A:		; Se acaban
	res 5,(ix+000h)		;acae
	dec de			;acb2   ; sin dato
	ret			;acb3
orden_8B:		; Tonos directos
	set 3,(ix+000h)		;acb4
	dec de			;acb8   ; sin dato
	ret			;acb9
orden_8C:		; Notas de la tabla
	res 3,(ix+000h)		;acba
	dec de			;acbe   ; sin dato
	ret			;acbf
orden_82:		; Fin
	call calla_canal		;acc0   ; su canal, callado
	xor a			;acc3   ; la voz, parada
	ld (ix+000h),a		;acc4   ; los avisos de la voz
	pop hl			;acc7   ; no vuelve: tira las dos direcciones de vuelta
	pop hl			;acc8
	ld (0e7b3h),a		;acc9   ; 0xE7B3: lo que esta sonando
	ld hl,0e7b1h		;accc   ; destapa las voces
	call destapa_voces		;accf
	ret			;acd2
orden_8D:		; Fin de los rayos
	call calla_canal		;acd3
	xor a			;acd6   ; la voz, parada
	ld (ix+000h),a		;acd7   ; los avisos de la voz
	pop hl			;acda   ; dos direcciones fuera
	pop hl			;acdb
	ld a,(0e7b3h)		;acdc   ; 0xE7B3: lo que esta sonando
	bit 5,a		;acdf   ; habia alarma
	jr z,orden_8D_sin_alarma		;ace1
	ld hl,0e7b1h		;ace3   ; 0xE7B1: voces que se tapan o destapan
	set 5,(hl)		;ace6
	ld a,089h		;ace8   ; que siga
	ld (0e7b0h),a		;acea   ; suena: la alarma del combustible
	ret			;aced
orden_8D_sin_alarma:
	xor a			;acee
	ld (0e7b3h),a		;acef   ; 0xE7B3: lo que esta sonando
	ld a,030h		;acf2   ; la quinta y la sexta
	ld hl,0e7b1h		;acf4   ; 0xE7B1: voces que se tapan o destapan
	ld (hl),a			;acf7
	call destapa_voces		;acf8
	ret			;acfb
orden_8E:		; Fin de los disparos
	call calla_canal		;acfc
	xor a			;acff   ; la voz, parada
	ld (ix+000h),a		;ad00   ; los avisos de la voz
	pop hl			;ad03   ; dos direcciones fuera
	pop hl			;ad04
	ld hl,0e7b3h		;ad05   ; 0xE7B3: lo que esta sonando
	bit 4,(hl)		;ad08   ; bit 4: ruido que manda?
	jr nz,orden_8E_sigue		;ad0a
	ld (0e7b3h),a		;ad0c   ; 0xE7B3: lo que esta sonando
	ld hl,0e7b2h		;ad0f   ; 0xE7B2: voces que se tapan o destapan (ruido)
	call destapa_voces		;ad12
	ld c,0b8h		;ad15   ; sin ruido
	call mezclador		;ad17   ; el mezclador
	ret			;ad1a
orden_8E_sigue:
	ld (hl),010h		;ad1b
	ret			;ad1d
orden_8F:		; Fin de las explosiones
	call calla_canal		;ad1e
	xor a			;ad21   ; la voz, parada
	ld (ix+000h),a		;ad22   ; los avisos de la voz
	pop hl			;ad25   ; dos direcciones fuera
	pop hl			;ad26
	ld a,(0e7b3h)		;ad27   ; 0xE7B3: lo que esta sonando
	res 4,a		;ad2a   ; bit 4, fuera: ruido que manda
	ld (0e7b3h),a		;ad2c   ; 0xE7B3: lo que esta sonando
	ld hl,0e7b2h		;ad2f   ; 0xE7B2: voces que se tapan o destapan (ruido)
	ld a,050h		;ad32   ; la quinta y la septima
	ld (hl),a			;ad34
	call destapa_voces		;ad35
	ld c,0b8h		;ad38
	call mezclador		;ad3a   ; el mezclador
	ret			;ad3d
orden_90:		; Fin de la alarma
	call calla_canal		;ad3e
	xor a			;ad41   ; la voz, parada
	ld (ix+000h),a		;ad42   ; los avisos de la voz
	pop hl			;ad45   ; dos direcciones fuera
	pop hl			;ad46
	ld a,(0e7b3h)		;ad47   ; 0xE7B3: lo que esta sonando
	res 5,a		;ad4a   ; bit 5, fuera: alarma del combustible
	ld (0e7b3h),a		;ad4c   ; 0xE7B3: lo que esta sonando
	ld hl,0e7b1h		;ad4f   ; 0xE7B1: voces que se tapan o destapan
	ld (hl),020h		;ad52   ; la sexta
	call destapa_voces		;ad54
	ret			;ad57
orden_91:		; Fin del misil
	call calla_canal		;ad58
	xor a			;ad5b   ; la voz, parada
	ld (ix+000h),a		;ad5c   ; los avisos de la voz
	pop hl			;ad5f   ; dos direcciones fuera
	pop hl			;ad60
	ld a,(0e7b3h)		;ad61   ; 0xE7B3: lo que esta sonando
	res 3,a		;ad64   ; bit 3, fuera: misil
	ld (0e7b3h),a		;ad66   ; 0xE7B3: lo que esta sonando
	ld hl,0e7b1h		;ad69   ; 0xE7B1: voces que se tapan o destapan
	ld (hl),030h		;ad6c   ; la quinta y la sexta
	call destapa_voces		;ad6e
	ret			;ad71

; ----------------------------------------------------------------------
; DATOS resto_ad72: Un `ret` suelto detras de otro
;   0xad72..0xad73  (1 bytes)
DATA_resto_ad72:
	defb 0c9h	; ad72

; ======================================================================
; CODIGO 0xad73..0xadc9  (86 bytes)
; ======================================================================


mezclador:		; El registro 7 del PSG
	push de			;ad73
	ld a,007h		;ad74   ; el mezclador
	ld e,c			;ad76
	call escribe_psg_siempre		;ad77
	pop de			;ad7a
	ret			;ad7b
registro_del_canal:		; C = el registro que le toca, de la tabla HL
	ld a,(ix+001h)		;ad7c   ; su canal
	and 00fh		;ad7f   ; canal 0, 1, 2 o 3
	ld c,a			;ad81
	ld b,000h		;ad82
	add hl,bc			;ad84
	ld c,(hl)			;ad85
	ret			;ad86
calla_canal:
	ld hl,0ab18h		;ad87   ; los registros de volumen
	call registro_del_canal		;ad8a
	ld a,c			;ad8d
	ld e,000h		;ad8e   ; volumen cero
escribe_psg:		; Si la voz no esta tapada
	bit 2,(ix+000h)		;ad90   ; bit 2: tapada
	ret nz			;ad94
escribe_psg_siempre:
	call 00093h		;ad95   ; BIOS WRTPSG - Writes data to PSG-register
	di			;ad98   ; la BIOS habilita las interrupciones: fuera otra vez
	ret			;ad99
calla_todo:		; Las siete voces, borradas
	ld hl,0e7b5h		;ad9a
	ld de,0e7b6h		;ad9d
	ld bc,000dfh		;ada0   ; 223 bytes
	ld (hl),000h		;ada3
	ldir		;ada5
calla_canales:		; Los tres volumenes, a cero
	ld b,003h		;ada7   ; tres canales
	ld a,008h		;ada9   ; desde el registro 8
calla_canales_uno:
	ld e,000h		;adab   ; volumen cero
	push af			;adad
	call escribe_psg_siempre		;adae
	pop af			;adb1
	inc a			;adb2   ; el canal siguiente
	djnz calla_canales_uno		;adb3
	ret			;adb5
borra_voz:		; La voz BC
	ld hl,0adc9h		;adb6   ; donde empieza cada una
	add hl,bc			;adb9
	ld c,(hl)			;adba
	ld b,000h		;adbb
	ld hl,0e7b5h		;adbd
	add hl,bc			;adc0
	ld b,020h		;adc1   ; 32 bytes
borra_voz_cero:
	ld (hl),000h		;adc3
	inc hl			;adc5
	djnz borra_voz_cero		;adc6
	ret			;adc8

; ----------------------------------------------------------------------
; DATOS sitio_de_voz: Ocho desplazamientos de 32 en 32 (0 a E0), y tres
;   volumenes sueltos: 9F, BF y DF, FF
;   0xadc9..0xadd4  (11 bytes)
DATA_sitio_de_voz:
	defb 000h,020h,040h,060h,080h,0a0h,0c0h	; adc9
	defb 09fh,0bfh,0dfh,0ffh	; add0

; ======================================================================
; CODIGO 0xadd4..0xadff  (43 bytes)
; ======================================================================


tono_del_motor:		; Escribe en la partitura de 0xE7A0 el tono de la altura actual
	ld hl,0adffh		;add4   ; dos bytes por tono
	ld a,(0e198h)		;add7   ; la altura de la nave
	srl a		;adda   ; dos pasos por tono
	ld c,a			;addc
	ld b,000h		;addd
	add hl,bc			;addf
	add hl,bc			;ade0
	ld c,(hl)			;ade1   ; el tono
	inc hl			;ade2
	ld b,(hl)			;ade3
	ld hl,(0e7a6h)		;ade4   ; el tono de antes: el barrido sale de el
	ld (0e7a3h),hl		;ade7
	ld hl,(0e7a8h)		;adea   ; y su segunda mitad
	ld (0e7a1h),hl		;aded
	ld (0e7a6h),bc		;adf0   ; y llega a este
	ld a,0a0h		;adf4   ; la segunda mitad del barrido, 160 mas
	add a,b			;adf6
	ld c,000h		;adf7
	ld b,a			;adf9
	ld (0e7a8h),bc		;adfa   ; a la partitura
	ret			;adfe

; ----------------------------------------------------------------------
; DATOS tonos_motor: 26 tonos, el alto y el bajo: de 0040 a 008D
;   0xadff..0xae33  (52 bytes)
DATA_tonos_motor:
	defb 000h,040h	; adff
	defb 000h,043h	; ae01
	defb 000h,046h	; ae03
	defb 000h,049h	; ae05
	defb 000h,04ch	; ae07
	defb 000h,04fh	; ae09
	defb 000h,051h	; ae0b
	defb 000h,054h	; ae0d
	defb 000h,057h	; ae0f
	defb 000h,05ah	; ae11
	defb 000h,05dh	; ae13
	defb 000h,061h	; ae15
	defb 000h,065h	; ae17
	defb 000h,068h	; ae19
	defb 000h,06bh	; ae1b
	defb 000h,06eh	; ae1d
	defb 000h,071h	; ae1f
	defb 000h,074h	; ae21
	defb 000h,078h	; ae23
	defb 000h,07bh	; ae25
	defb 000h,07eh	; ae27
	defb 000h,081h	; ae29
	defb 000h,084h	; ae2b
	defb 000h,087h	; ae2d
	defb 000h,08ah	; ae2f
	defb 000h,08dh	; ae31

; ======================================================================
; CODIGO 0xae33..0xae76  (67 bytes)
; ======================================================================


por:		; HL = H x E
	ld d,000h		;ae33
	ld l,d			;ae35
	ld b,008h		;ae36   ; ocho bits
por_bit:
	add hl,hl			;ae38   ; a la izquierda
	jr nc,por_sigue		;ae39
	add hl,de			;ae3b   ; si salio un uno, suma
por_sigue:
	djnz por_bit		;ae3c
	ret			;ae3e
entre:		; L y H, la division de HL entre E
	ld b,008h		;ae3f   ; ocho bits
entre_bit:
	adc hl,hl		;ae41   ; a la izquierda
	ld a,h			;ae43
	jr c,entre_cabe		;ae44
	cp e			;ae46   ; cabe?
	jr c,entre_sigue		;ae47
entre_cabe:
	sub e			;ae49   ; si: lo resta
	ld h,a			;ae4a
	or a			;ae4b
entre_sigue:
	djnz entre_bit		;ae4c
	ld a,l			;ae4e   ; cociente
	rla			;ae4f
	cpl			;ae50   ; los unos salieron al reves
	ret			;ae51
tapa_voces:		; Las voces que diga (HL), un bit por voz
	ld a,(hl)			;ae52
	ld b,007h		;ae53   ; siete
	ld de,00020h		;ae55   ; 32 bytes por voz
	ld hl,0e7b5h		;ae58   ; desde la primera
tapa_voces_una:
	rrca			;ae5b   ; su bit
	jr nc,tapa_voces_otra		;ae5c
	set 2,(hl)		;ae5e   ; bit 2: tapada
tapa_voces_otra:
	add hl,de			;ae60   ; la siguiente
	djnz tapa_voces_una		;ae61
	ret			;ae63
destapa_voces:		; Mira ocho, y voces hay siete
	ld a,(hl)			;ae64
	ld b,008h		;ae65   ; ocho: una de mas
	ld hl,0e7b5h		;ae67   ; desde la primera
	ld de,00020h		;ae6a
destapa_voces_una:
	rrca			;ae6d   ; su bit
	jr nc,destapa_voces_otra		;ae6e
	res 2,(hl)		;ae70
destapa_voces_otra:
	add hl,de			;ae72   ; la siguiente
	djnz destapa_voces_una		;ae73
	ret			;ae75

; ----------------------------------------------------------------------
; DATOS notas: 61 tonos: el silencio y cinco octavas
;   0xae76..0xaef0  (122 bytes)
DATA_notas:
	defw 00000h	; ae76
	defw 003ffh,003c7h,00390h,0035dh,0032dh,002ffh,002d4h,002abh,00285h,00261h,0023fh,0021eh	; ae78
	defw 00200h,001e3h,001c8h,001afh,00196h,00180h,0016ah,00156h,00143h,00130h,0011fh,0010fh	; ae90
	defw 00100h,000f2h,000e4h,000d7h,000cbh,000c0h,000b5h,000abh,000a1h,00098h,00090h,00088h	; aea8
	defw 00080h,00079h,00072h,0006ch,00066h,00060h,0005bh,00055h,00051h,0004ch,00048h,00044h	; aec0
	defw 00040h,0003ch,00039h,00036h,00033h,00030h,0002dh,0002bh,00028h,00026h,00024h,00022h	; aed8

; ----------------------------------------------------------------------
; DATOS cuantas_piezas: 16
;   0xaef0..0xaef1  (1 bytes)
DATA_cuantas_piezas:
	defb 010h	; aef0

; ----------------------------------------------------------------------
; DATOS piezas: Donde esta cada pieza, en el orden de los numeros 81, 82, 8C,
;   83, 85, 86, 87, 88, 89, 8A, 8B, 84, 8D, 8E, 8F y 90
;   0xaef1..0xaf11  (32 bytes)
DATA_piezas:
	defw 0af11h,0b097h,0b0abh,0b0f7h,0b12fh,0b179h,0b1aeh,0b23bh	; aef1
	defw 0b25eh,0b2b0h,0b28eh,0b435h,0b470h,0b52dh,0b5c2h,0b179h	; af01

; ----------------------------------------------------------------------
; DATOS musica_fortaleza: Pieza 81: la cabecera, las envolventes y las
;   ondulaciones
;   0xaf11..0xaf17  (6 bytes)
DATA_musica_fortaleza:
	defw 0af17h,0b6ebh,0b769h	; af11  -> DATA_musica_fortaleza_voces DATA_dir_envolventes DATA_dir_ondulaciones

; ----------------------------------------------------------------------
; DATOS musica_fortaleza_voces: Cuantas voces y donde
;   0xaf17..0xaf1e  (7 bytes)
DATA_musica_fortaleza_voces:
	defb 003h	; af17
	defw 0af1eh,0af2ch,0af3ah	; af18  -> DATA_musica_fortaleza_fichas 0xaf2c 0xaf3a

; ----------------------------------------------------------------------
; DATOS musica_fortaleza_fichas: Los catorce primeros bytes de cada voz
;   0xaf1e..0xaf48  (42 bytes)
DATA_musica_fortaleza_fichas:
	defb 080h,020h,000h,000h,000h,001h,000h,048h,0afh,003h,020h,000h,000h,000h	; af1e  . .....H.. ...
	defb 080h,021h,000h,000h,000h,001h,000h,09ah,0afh,003h,020h,000h,000h,000h	; af2c  .!........ ...
	defb 080h,022h,000h,000h,000h,001h,000h,016h,0b0h,003h,020h,000h,000h,000h	; af3a  ."........ ...

; ----------------------------------------------------------------------
; DATOS musica_fortaleza_partitura
;   0xaf48..0xb097  (335 bytes)
DATA_musica_fortaleza_partitura:
	defb 081h,009h,084h,004h,080h,006h,087h,05bh,0afh,01eh,001h,081h,007h,087h,05bh,0afh	; af48  .......[......[.
	defb 086h,055h,0afh,01ch,002h,019h,002h,01bh,002h,01ch,002h,01eh,002h,01bh,002h,01ch	; af58  .U..............
	defb 002h,01eh,002h,01ch,002h,019h,002h,01bh,002h,01ch,002h,01eh,002h,01bh,002h,01ch	; af68  ................
	defb 002h,01eh,002h,01ch,002h,019h,002h,01bh,002h,01ch,002h,01eh,002h,01bh,002h,01ch	; af78  ................
	defb 002h,01eh,002h,01ch,002h,019h,002h,01bh,002h,01ch,002h,01eh,002h,01bh,002h,01ch	; af88  ................
	defb 002h,088h,081h,008h,084h,004h,080h,006h,085h,001h,000h,001h,087h,05bh,0afh,081h	; af98  .............[..
	defb 008h,00dh,001h,00dh,001h,00dh,001h,00dh,001h,00dh,001h,00dh,001h,00dh,001h,00dh	; afa8  ................
	defb 001h,020h,002h,014h,001h,01eh,002h,012h,001h,01ch,001h,000h,001h,00dh,001h,00dh	; afb8  . ..............
	defb 001h,00dh,001h,00dh,001h,00dh,001h,00dh,001h,00dh,001h,00dh,001h,020h,002h,014h	; afc8  ............. ..
	defb 001h,01eh,002h,012h,001h,01ch,002h,00bh,001h,00bh,001h,00bh,001h,00bh,001h,00bh	; afd8  ................
	defb 001h,00bh,001h,00bh,001h,00bh,001h,01eh,002h,012h,001h,01ch,002h,010h,001h,01bh	; afe8  ................
	defb 002h,00bh,001h,00bh,001h,00bh,001h,00bh,001h,00bh,001h,00bh,001h,00bh,001h,00bh	; aff8  ................
	defb 001h,01eh,002h,012h,001h,01ch,002h,010h,001h,01bh,002h,086h,0a9h,0afh,081h,007h	; b008  ................
	defb 084h,004h,080h,006h,000h,010h,000h,010h,000h,010h,000h,010h,000h,010h,000h,010h	; b018  ................
	defb 000h,010h,000h,00fh,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h	; b028  ................
	defb 001h,001h,001h,001h,01ch,002h,010h,001h,01bh,002h,00fh,001h,019h,002h,001h,001h	; b038  ................
	defb 001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,01ch,002h	; b048  ................
	defb 010h,001h,01bh,002h,00fh,001h,019h,002h,00bh,001h,00bh,001h,00bh,001h,00bh,001h	; b058  ................
	defb 00bh,001h,00bh,001h,00bh,001h,00bh,001h,01bh,002h,00fh,001h,019h,002h,00dh,001h	; b068  ................
	defb 017h,002h,00bh,001h,00bh,001h,00bh,001h,00bh,001h,00bh,001h,00bh,001h,00bh,001h	; b078  ................
	defb 00bh,001h,01bh,002h,00fh,001h,019h,002h,00dh,001h,017h,002h,086h,02ch,0b0h	; b088  .............,.

; ----------------------------------------------------------------------
; DATOS silencio: Pieza 82: la cabecera
;   0xb097..0xb099  (2 bytes)
DATA_silencio:
	defw 0b099h	; b097  -> DATA_silencio_voces

; ----------------------------------------------------------------------
; DATOS silencio_voces: Cuantas voces y donde
;   0xb099..0xb09c  (3 bytes)
DATA_silencio_voces:
	defb 001h	; b099
	defw 0b09ch	; b09a  -> DATA_silencio_fichas

; ----------------------------------------------------------------------
; DATOS silencio_fichas: Los catorce primeros bytes de cada voz
;   0xb09c..0xb0aa  (14 bytes)
DATA_silencio_fichas:
	defb 080h,020h,000h,000h,000h,001h,000h,0aah,0b0h,003h,020h,000h,000h,000h	; b09c  . ........ ...

; ----------------------------------------------------------------------
; DATOS silencio_partitura
;   0xb0aa..0xb0ab  (1 bytes)
DATA_silencio_partitura:
	defb 082h	; b0aa

; ----------------------------------------------------------------------
; DATOS fx_disparo_enemigo: Pieza 8C: la cabecera, las envolventes y las
;   ondulaciones
;   0xb0ab..0xb0b1  (6 bytes)
DATA_fx_disparo_enemigo:
	defw 0b0b1h,0b6ebh,0b769h	; b0ab  -> DATA_fx_disparo_enemigo_voces DATA_dir_envolventes DATA_dir_ondulaciones

; ----------------------------------------------------------------------
; DATOS fx_disparo_enemigo_voces: Cuantas voces y donde
;   0xb0b1..0xb0b4  (3 bytes)
DATA_fx_disparo_enemigo_voces:
	defb 001h	; b0b1
	defw 0b0b4h	; b0b2  -> DATA_fx_disparo_enemigo_fichas

; ----------------------------------------------------------------------
; DATOS fx_disparo_enemigo_fichas: Los catorce primeros bytes de cada voz
;   0xb0b4..0xb0c2  (14 bytes)
DATA_fx_disparo_enemigo_fichas:
	defb 080h,020h,000h,000h,000h,001h,000h,0c2h,0b0h,003h,020h,000h,000h,000h	; b0b4  . ........ ...

; ----------------------------------------------------------------------
; DATOS fx_disparo_enemigo_partitura
;   0xb0c2..0xb0f7  (53 bytes)
DATA_fx_disparo_enemigo_partitura:
	defb 081h,009h,084h,005h,080h,001h,085h,004h,08bh,000h,020h,001h,000h,023h,001h,000h	; b0c2  .......... ..#..
	defb 026h,001h,000h,026h,001h,000h,02ah,001h,000h,02ah,001h,000h,02fh,001h,000h,02fh	; b0d2  &..&..*..*../../
	defb 001h,000h,035h,001h,000h,035h,001h,000h,038h,001h,089h,084h,004h,000h,03ah,000h	; b0e2  ..5..5..8.....:.
	defb 02ah,010h,08ah,08ch,08fh	; b0f2

; ----------------------------------------------------------------------
; DATOS fx_83_sin_uso: Pieza 83, que nadie pide: la cabecera, las envolventes
;   y las ondulaciones
;   0xb0f7..0xb0fd  (6 bytes)
DATA_fx_83_sin_uso:
	defw 0b0fdh,0b6ebh,0b769h	; b0f7  -> DATA_fx_83_sin_uso_voces DATA_dir_envolventes DATA_dir_ondulaciones

; ----------------------------------------------------------------------
; DATOS fx_83_sin_uso_voces: Cuantas voces y donde
;   0xb0fd..0xb100  (3 bytes)
DATA_fx_83_sin_uso_voces:
	defb 001h	; b0fd
	defw 0b100h	; b0fe  -> DATA_fx_83_sin_uso_fichas

; ----------------------------------------------------------------------
; DATOS fx_83_sin_uso_fichas: Los catorce primeros bytes de cada voz
;   0xb100..0xb10e  (14 bytes)
DATA_fx_83_sin_uso_fichas:
	defb 080h,023h,000h,000h,000h,001h,000h,00eh,0b1h,003h,020h,000h,000h,000h	; b100  .#........ ...

; ----------------------------------------------------------------------
; DATOS fx_83_sin_uso_partitura
;   0xb10e..0xb12f  (33 bytes)
DATA_fx_83_sin_uso_partitura:
	defb 081h,00ch,084h,005h,080h,001h,085h,001h,08bh,089h,000h,002h,000h,005h,001h,000h	; b10e  ................
	defb 005h,000h,009h,001h,000h,009h,000h,00ah,002h,000h,00ah,000h,014h,016h,08ah,08ch	; b11e  ................
	defb 08fh	; b12e

; ----------------------------------------------------------------------
; DATOS fx_nave_estalla: Pieza 85: la cabecera, las envolventes y las
;   ondulaciones
;   0xb12f..0xb135  (6 bytes)
DATA_fx_nave_estalla:
	defw 0b135h,0b6ebh,0b769h	; b12f  -> DATA_fx_nave_estalla_voces DATA_dir_envolventes DATA_dir_ondulaciones

; ----------------------------------------------------------------------
; DATOS fx_nave_estalla_voces: Cuantas voces y donde
;   0xb135..0xb138  (3 bytes)
DATA_fx_nave_estalla_voces:
	defb 001h	; b135
	defw 0b138h	; b136  -> DATA_fx_nave_estalla_fichas

; ----------------------------------------------------------------------
; DATOS fx_nave_estalla_fichas: Los catorce primeros bytes de cada voz
;   0xb138..0xb146  (14 bytes)
DATA_fx_nave_estalla_fichas:
	defb 080h,023h,000h,000h,000h,001h,000h,046h,0b1h,003h,020h,000h,000h,000h	; b138  .#.....F.. ...

; ----------------------------------------------------------------------
; DATOS fx_nave_estalla_partitura
;   0xb146..0xb179  (51 bytes)
DATA_fx_nave_estalla_partitura:
	defb 081h,00fh,084h,000h,080h,002h,085h,003h,08bh,089h,000h,004h,000h,00dh,003h,081h	; b146  ................
	defb 00eh,000h,004h,000h,00dh,006h,081h,00ch,000h,00ch,000h,008h,004h,081h,00ah,000h	; b156  ................
	defb 00dh,000h,00bh,006h,081h,008h,000h,00bh,000h,01ah,00ah,084h,005h,000h,01ah,000h	; b166  ................
	defb 01fh,01ch,082h	; b176

; ----------------------------------------------------------------------
; DATOS fx_explosion: Pieza 86 y 90: la cabecera, las envolventes y las
;   ondulaciones
;   0xb179..0xb17f  (6 bytes)
DATA_fx_explosion:
	defw 0b17fh,0b6ebh,0b769h	; b179  -> DATA_fx_explosion_voces DATA_dir_envolventes DATA_dir_ondulaciones

; ----------------------------------------------------------------------
; DATOS fx_explosion_voces: Cuantas voces y donde
;   0xb17f..0xb182  (3 bytes)
DATA_fx_explosion_voces:
	defb 001h	; b17f
	defw 0b182h	; b180  -> DATA_fx_explosion_fichas

; ----------------------------------------------------------------------
; DATOS fx_explosion_fichas: Los catorce primeros bytes de cada voz
;   0xb182..0xb190  (14 bytes)
DATA_fx_explosion_fichas:
	defb 080h,023h,000h,000h,000h,001h,000h,090h,0b1h,003h,020h,000h,000h,000h	; b182  .#........ ...

; ----------------------------------------------------------------------
; DATOS fx_explosion_partitura
;   0xb190..0xb1ae  (30 bytes)
DATA_fx_explosion_partitura:
	defb 081h,00ch,084h,000h,080h,001h,085h,000h,08bh,089h,000h,002h,000h,010h,003h,081h	; b190  ................
	defb 00bh,000h,010h,000h,014h,004h,08ah,084h,004h,000h,01ah,01eh,08ch,08eh	; b1a0  ..............

; ----------------------------------------------------------------------
; DATOS fx_robot: Pieza 87: la cabecera, las envolventes y las ondulaciones
;   0xb1ae..0xb1b4  (6 bytes)
DATA_fx_robot:
	defw 0b1b4h,0b6ebh,0b769h	; b1ae  -> DATA_fx_robot_voces DATA_dir_envolventes DATA_dir_ondulaciones

; ----------------------------------------------------------------------
; DATOS fx_robot_voces: Cuantas voces y donde
;   0xb1b4..0xb1b9  (5 bytes)
DATA_fx_robot_voces:
	defb 002h	; b1b4
	defw 0b1b9h,0b1c7h	; b1b5  -> DATA_fx_robot_fichas 0xb1c7

; ----------------------------------------------------------------------
; DATOS fx_robot_fichas: Los catorce primeros bytes de cada voz
;   0xb1b9..0xb1d5  (28 bytes)
DATA_fx_robot_fichas:
	defb 080h,020h,000h,000h,000h,001h,000h,0d5h,0b1h,003h,020h,000h,000h,000h	; b1b9  . ........ ...
	defb 080h,021h,000h,000h,000h,001h,000h,02ah,0b2h,003h,020h,000h,000h,000h	; b1c7  .!.....*.. ...

; ----------------------------------------------------------------------
; DATOS fx_robot_partitura
;   0xb1d5..0xb23b  (102 bytes)
DATA_fx_robot_partitura:
	defb 081h,00ah,084h,005h,080h,001h,085h,004h,08bh,087h,0e4h,0b1h,086h,0deh,0b1h,003h	; b1d5  ................
	defb 0ffh,007h,002h,085h,007h,002h,05dh,007h,002h,010h,007h,002h,068h,007h,001h,0dch	; b1e5  ......].....h...
	defb 006h,001h,0f5h,006h,001h,081h,006h,001h,0e4h,006h,001h,02fh,006h,001h,066h,006h	; b1f5  .........../..f.
	defb 000h,0fbh,004h,001h,047h,005h,000h,0dch,004h,001h,005h,003h,000h,0b7h,004h,000h	; b205  ....G...........
	defb 0eeh,003h,000h,090h,003h,000h,0b4h,003h,000h,046h,003h,000h,048h,002h,000h,07eh	; b215  .........F..H..~
	defb 003h,000h,030h,002h,088h,081h,009h,084h,003h,080h,001h,000h,008h,085h,005h,08bh	; b225  ..0.............
	defb 087h,0e4h,0b1h,086h,035h,0b2h	; b235

; ----------------------------------------------------------------------
; DATOS motor_espacio: Pieza 88: la cabecera, las envolventes y las
;   ondulaciones
;   0xb23b..0xb241  (6 bytes)
DATA_motor_espacio:
	defw 0b241h,0b6ebh,0b769h	; b23b  -> DATA_motor_espacio_voces DATA_dir_envolventes DATA_dir_ondulaciones

; ----------------------------------------------------------------------
; DATOS motor_espacio_voces: Cuantas voces y donde
;   0xb241..0xb244  (3 bytes)
DATA_motor_espacio_voces:
	defb 001h	; b241
	defw 0b244h	; b242  -> DATA_motor_espacio_fichas

; ----------------------------------------------------------------------
; DATOS motor_espacio_fichas: Los catorce primeros bytes de cada voz
;   0xb244..0xb252  (14 bytes)
DATA_motor_espacio_fichas:
	defb 080h,020h,000h,000h,000h,001h,000h,052h,0b2h,003h,020h,000h,000h,000h	; b244  . .....R.. ...

; ----------------------------------------------------------------------
; DATOS motor_espacio_partitura
;   0xb252..0xb25e  (12 bytes)
DATA_motor_espacio_partitura:
	defb 081h,007h,084h,005h,085h,004h,080h,001h,08bh,086h,0a0h,0e7h	; b252  ............

; ----------------------------------------------------------------------
; DATOS alarma: Pieza 89: la cabecera, las envolventes y las ondulaciones
;   0xb25e..0xb264  (6 bytes)
DATA_alarma:
	defw 0b264h,0b6ebh,0b769h	; b25e  -> DATA_alarma_voces DATA_dir_envolventes DATA_dir_ondulaciones

; ----------------------------------------------------------------------
; DATOS alarma_voces: Cuantas voces y donde
;   0xb264..0xb267  (3 bytes)
DATA_alarma_voces:
	defb 001h	; b264
	defw 0b267h	; b265  -> DATA_alarma_fichas

; ----------------------------------------------------------------------
; DATOS alarma_fichas: Los catorce primeros bytes de cada voz
;   0xb267..0xb275  (14 bytes)
DATA_alarma_fichas:
	defb 080h,021h,000h,000h,000h,001h,000h,075h,0b2h,003h,020h,000h,000h,000h	; b267  .!.....u.. ...

; ----------------------------------------------------------------------
; DATOS alarma_partitura
;   0xb275..0xb28e  (25 bytes)
DATA_alarma_partitura:
	defb 081h,00ah,084h,000h,080h,001h,085h,001h,089h,024h,029h,01eh,024h,029h,01eh,024h	; b275  .........$).$).$
	defb 029h,01eh,024h,029h,01eh,024h,029h,01eh,090h	; b285  ).$).$)..

; ----------------------------------------------------------------------
; DATOS son_a_tiro: Pieza 8B: la cabecera, las envolventes y las ondulaciones
;   0xb28e..0xb294  (6 bytes)
DATA_son_a_tiro:
	defw 0b294h,0b6ebh,0b769h	; b28e  -> DATA_son_a_tiro_voces DATA_dir_envolventes DATA_dir_ondulaciones

; ----------------------------------------------------------------------
; DATOS son_a_tiro_voces: Cuantas voces y donde
;   0xb294..0xb297  (3 bytes)
DATA_son_a_tiro_voces:
	defb 001h	; b294
	defw 0b297h	; b295  -> DATA_son_a_tiro_fichas

; ----------------------------------------------------------------------
; DATOS son_a_tiro_fichas: Los catorce primeros bytes de cada voz
;   0xb297..0xb2a5  (14 bytes)
DATA_son_a_tiro_fichas:
	defb 080h,020h,000h,000h,000h,001h,000h,0a5h,0b2h,003h,020h,000h,000h,000h	; b297  . ........ ...

; ----------------------------------------------------------------------
; DATOS son_a_tiro_partitura
;   0xb2a5..0xb2b0  (11 bytes)
DATA_son_a_tiro_partitura:
	defb 081h,00ch,084h,000h,080h,001h,085h,000h,02ch,005h,082h	; b2a5  ........,..

; ----------------------------------------------------------------------
; DATOS musica_game_start: Pieza 8A: la cabecera, las envolventes y las
;   ondulaciones
;   0xb2b0..0xb2b6  (6 bytes)
DATA_musica_game_start:
	defw 0b2b6h,0b6ebh,0b769h	; b2b0  -> DATA_musica_game_start_voces DATA_dir_envolventes DATA_dir_ondulaciones

; ----------------------------------------------------------------------
; DATOS musica_game_start_voces: Cuantas voces y donde
;   0xb2b6..0xb2bd  (7 bytes)
DATA_musica_game_start_voces:
	defb 003h	; b2b6
	defw 0b2bdh,0b2cbh,0b2d9h	; b2b7  -> DATA_musica_game_start_fichas 0xb2cb 0xb2d9

; ----------------------------------------------------------------------
; DATOS musica_game_start_fichas: Los catorce primeros bytes de cada voz
;   0xb2bd..0xb2e7  (42 bytes)
DATA_musica_game_start_fichas:
	defb 080h,020h,000h,000h,000h,001h,000h,0e7h,0b2h,003h,020h,000h,000h,000h	; b2bd  . ........ ...
	defb 080h,021h,000h,000h,000h,001h,000h,068h,0b3h,003h,020h,000h,000h,000h	; b2cb  .!.....h.. ...
	defb 080h,022h,000h,000h,000h,001h,000h,0b6h,0b3h,003h,020h,000h,000h,000h	; b2d9  ."........ ...

; ----------------------------------------------------------------------
; DATOS musica_game_start_partitura
;   0xb2e7..0xb435  (334 bytes)
DATA_musica_game_start_partitura:
	defb 081h,00ch,084h,007h,080h,003h,018h,002h,000h,002h,018h,002h,018h,002h,018h,002h	; b2e7  ................
	defb 018h,002h,000h,002h,018h,002h,084h,004h,027h,006h,026h,006h,02bh,004h,084h,007h	; b2f7  ........'.&.+...
	defb 018h,002h,018h,002h,018h,002h,018h,002h,018h,002h,018h,002h,000h,002h,018h,002h	; b307  ................
	defb 027h,002h,000h,002h,027h,002h,026h,002h,000h,002h,026h,002h,02bh,004h,087h,029h	; b317  '...'.&...&.+..)
	defb 0b3h,082h,01fh,002h,01dh,002h,01bh,002h,01dh,002h,01bh,002h,01ah,002h,01bh,002h	; b327  ................
	defb 01ah,002h,018h,002h,01ah,002h,018h,002h,016h,002h,018h,002h,016h,002h,014h,002h	; b337  ................
	defb 016h,002h,014h,002h,013h,002h,014h,002h,013h,002h,011h,002h,013h,002h,011h,002h	; b347  ................
	defb 00fh,002h,018h,002h,000h,002h,016h,002h,000h,002h,016h,002h,000h,002h,018h,004h	; b357  ................
	defb 088h,081h,009h,084h,007h,080h,001h,085h,001h,000h,001h,018h,006h,000h,006h,018h	; b367  ................
	defb 006h,018h,006h,018h,006h,018h,006h,000h,006h,018h,005h,084h,004h,020h,012h,029h	; b377  ............. .)
	defb 012h,018h,00ch,084h,007h,000h,001h,018h,006h,018h,006h,018h,006h,018h,006h,018h	; b387  ................
	defb 006h,018h,006h,000h,006h,018h,005h,080h,003h,084h,005h,020h,002h,000h,002h,020h	; b397  ........... ... 
	defb 002h,01dh,002h,000h,002h,01dh,002h,024h,004h,000h,001h,087h,029h,0b3h,082h,081h	; b3a7  .......$....)...
	defb 009h,084h,007h,080h,003h,00ch,002h,000h,002h,00ch,002h,018h,002h,00ch,002h,018h	; b3b7  ................
	defb 002h,000h,002h,018h,002h,084h,004h,00ch,006h,00ah,006h,00fh,004h,084h,007h,00ch	; b3c7  ................
	defb 002h,018h,002h,00eh,002h,01ah,002h,00fh,002h,01bh,002h,000h,002h,018h,002h,00ch	; b3d7  ................
	defb 002h,000h,002h,00ch,002h,00ah,002h,000h,002h,00ah,002h,00fh,004h,084h,004h,013h	; b3e7  ................
	defb 002h,011h,002h,00fh,002h,011h,002h,00fh,002h,00eh,002h,00fh,002h,00eh,002h,00ch	; b3f7  ................
	defb 002h,00eh,002h,00ch,002h,00ah,002h,00ch,002h,00ah,002h,008h,002h,00ah,002h,008h	; b407  ................
	defb 002h,007h,002h,008h,002h,007h,002h,005h,002h,007h,002h,005h,002h,003h,002h,013h	; b417  ................
	defb 002h,000h,002h,011h,002h,000h,002h,011h,002h,000h,002h,013h,004h,082h	; b427  ..............

; ----------------------------------------------------------------------
; DATOS fx_disparo: Pieza 84: la cabecera, las envolventes y las ondulaciones
;   0xb435..0xb43b  (6 bytes)
DATA_fx_disparo:
	defw 0b43bh,0b6ebh,0b769h	; b435  -> DATA_fx_disparo_voces DATA_dir_envolventes DATA_dir_ondulaciones

; ----------------------------------------------------------------------
; DATOS fx_disparo_voces: Cuantas voces y donde
;   0xb43b..0xb43e  (3 bytes)
DATA_fx_disparo_voces:
	defb 001h	; b43b
	defw 0b43eh	; b43c  -> DATA_fx_disparo_fichas

; ----------------------------------------------------------------------
; DATOS fx_disparo_fichas: Los catorce primeros bytes de cada voz
;   0xb43e..0xb44c  (14 bytes)
DATA_fx_disparo_fichas:
	defb 080h,023h,000h,000h,000h,001h,000h,04ch,0b4h,003h,020h,000h,000h,000h	; b43e  .#.....L.. ...

; ----------------------------------------------------------------------
; DATOS fx_disparo_partitura
;   0xb44c..0xb470  (36 bytes)
DATA_fx_disparo_partitura:
	defb 081h,00bh,080h,002h,084h,000h,085h,004h,08bh,089h,000h,002h,000h,011h,006h,084h	; b44c  ................
	defb 005h,081h,009h,000h,012h,000h,015h,00eh,084h,000h,081h,003h,000h,015h,000h,012h	; b45c  ................
	defb 00eh,08ah,08ch,08eh	; b46c

; ----------------------------------------------------------------------
; DATOS fx_rayos: Pieza 8D: la cabecera, las envolventes y las ondulaciones
;   0xb470..0xb476  (6 bytes)
DATA_fx_rayos:
	defw 0b476h,0b6ebh,0b769h	; b470  -> DATA_fx_rayos_voces DATA_dir_envolventes DATA_dir_ondulaciones

; ----------------------------------------------------------------------
; DATOS fx_rayos_voces: Cuantas voces y donde
;   0xb476..0xb47b  (5 bytes)
DATA_fx_rayos_voces:
	defb 002h	; b476
	defw 0b47bh,0b489h	; b477  -> DATA_fx_rayos_fichas 0xb489

; ----------------------------------------------------------------------
; DATOS fx_rayos_fichas: Los catorce primeros bytes de cada voz
;   0xb47b..0xb497  (28 bytes)
DATA_fx_rayos_fichas:
	defb 080h,020h,000h,000h,000h,001h,000h,097h,0b4h,003h,020h,000h,000h,000h	; b47b  . ........ ...
	defb 080h,021h,000h,000h,000h,001h,000h,0e0h,0b4h,003h,020h,000h,000h,000h	; b489  .!........ ...

; ----------------------------------------------------------------------
; DATOS fx_rayos_partitura
;   0xb497..0xb52d  (150 bytes)
DATA_fx_rayos_partitura:
	defb 081h,00bh,080h,002h,084h,005h,087h,0b3h,0b4h,087h,0b3h,0b4h,087h,0b3h,0b4h,087h	; b497  ................
	defb 0b3h,0b4h,087h,0b3h,0b4h,087h,0b3h,0b4h,087h,0b3h,0b4h,08dh,08bh,089h,000h,088h	; b4a7  ................
	defb 000h,0b4h,003h,000h,0b6h,000h,086h,002h,000h,088h,000h,0b4h,003h,000h,0b6h,000h	; b4b7  ................
	defb 086h,002h,000h,088h,000h,0b4h,003h,000h,0b6h,000h,086h,002h,000h,088h,000h,0b4h	; b4c7  ................
	defb 003h,000h,0b6h,000h,086h,002h,08ah,08ch,088h,081h,009h,080h,001h,000h,001h,084h	; b4d7  ................
	defb 005h,080h,002h,087h,000h,0b5h,087h,000h,0b5h,087h,000h,0b5h,087h,000h,0b5h,087h	; b4e7  ................
	defb 000h,0b5h,087h,000h,0b5h,087h,000h,0b5h,08dh,08bh,089h,001h,011h,001h,058h,003h	; b4f7  ..............X.
	defb 001h,065h,001h,012h,002h,001h,011h,001h,058h,003h,001h,065h,001h,012h,002h,001h	; b507  .e......X..e....
	defb 011h,001h,058h,003h,001h,065h,001h,012h,002h,001h,011h,001h,058h,003h,001h,065h	; b517  ..X..e......X..e
	defb 001h,012h,002h,08ah,08ch,088h	; b527

; ----------------------------------------------------------------------
; DATOS fx_misil: Pieza 8E: la cabecera, las envolventes y las ondulaciones
;   0xb52d..0xb533  (6 bytes)
DATA_fx_misil:
	defw 0b533h,0b6ebh,0b769h	; b52d  -> DATA_fx_misil_voces DATA_dir_envolventes DATA_dir_ondulaciones

; ----------------------------------------------------------------------
; DATOS fx_misil_voces: Cuantas voces y donde
;   0xb533..0xb538  (5 bytes)
DATA_fx_misil_voces:
	defb 002h	; b533
	defw 0b538h,0b546h	; b534  -> DATA_fx_misil_fichas 0xb546

; ----------------------------------------------------------------------
; DATOS fx_misil_fichas: Los catorce primeros bytes de cada voz
;   0xb538..0xb554  (28 bytes)
DATA_fx_misil_fichas:
	defb 080h,020h,000h,000h,000h,001h,000h,054h,0b5h,003h,020h,000h,000h,000h	; b538  . .....T.. ...
	defb 080h,021h,000h,000h,000h,001h,000h,0a7h,0b5h,003h,020h,000h,000h,000h	; b546  .!........ ...

; ----------------------------------------------------------------------
; DATOS fx_misil_partitura
;   0xb554..0xb5c2  (110 bytes)
DATA_fx_misil_partitura:
	defb 081h,00bh,084h,005h,080h,001h,08bh,089h,087h,06bh,0b5h,087h,06bh,0b5h,087h,06bh	; b554  .........k..k..k
	defb 0b5h,087h,06bh,0b5h,08ah,08ch,091h,087h,07eh,0b5h,087h,07eh,0b5h,087h,07eh,0b5h	; b564  ..k.....~..~..~.
	defb 087h,07eh,0b5h,087h,07eh,0b5h,087h,07eh,0b5h,088h,000h,080h,000h,0abh,001h,000h	; b574  .~..~..~........
	defb 0abh,000h,090h,001h,000h,090h,000h,088h,001h,000h,088h,000h,080h,001h,000h,080h	; b584  ................
	defb 000h,0abh,001h,000h,0abh,000h,090h,001h,000h,090h,000h,088h,001h,000h,088h,000h	; b594  ................
	defb 080h,001h,088h,081h,009h,084h,005h,080h,001h,085h,005h,000h,006h,08bh,089h,087h	; b5a4  ................
	defb 06bh,0b5h,087h,06bh,0b5h,087h,06bh,0b5h,087h,06bh,0b5h,08ah,08ch,091h	; b5b4  k..k..k..k....

; ----------------------------------------------------------------------
; DATOS musica_ronda: Pieza 8F: la cabecera, las envolventes y las
;   ondulaciones
;   0xb5c2..0xb5c8  (6 bytes)
DATA_musica_ronda:
	defw 0b5c8h,0b6ebh,0b769h	; b5c2  -> DATA_musica_ronda_voces DATA_dir_envolventes DATA_dir_ondulaciones

; ----------------------------------------------------------------------
; DATOS musica_ronda_voces: Cuantas voces y donde
;   0xb5c8..0xb5cd  (5 bytes)
DATA_musica_ronda_voces:
	defb 002h	; b5c8
	defw 0b5cdh,0b5dbh	; b5c9  -> DATA_musica_ronda_fichas 0xb5db

; ----------------------------------------------------------------------
; DATOS musica_ronda_fichas: Los catorce primeros bytes de cada voz
;   0xb5cd..0xb5e9  (28 bytes)
DATA_musica_ronda_fichas:
	defb 080h,020h,000h,000h,000h,001h,000h,0e9h,0b5h,003h,020h,000h,000h,000h	; b5cd  . ........ ...
	defb 080h,021h,000h,000h,000h,001h,000h,060h,0b6h,003h,020h,000h,000h,000h	; b5db  .!.....`.. ...

; ----------------------------------------------------------------------
; DATOS musica_ronda_partitura
;   0xb5e9..0xb673  (138 bytes)
DATA_musica_ronda_partitura:
	defb 081h,00ch,084h,005h,080h,002h,087h,0f8h,0b5h,080h,002h,087h,05fh,0b6h,082h,01fh	; b5e9  ............_...
	defb 003h,01bh,003h,018h,003h,01dh,003h,01ah,003h,016h,003h,01bh,003h,018h,003h,014h	; b5f9  ................
	defb 003h,01dh,003h,01ah,003h,016h,003h,01fh,003h,01bh,003h,018h,003h,01dh,003h,01ah	; b609  ................
	defb 003h,016h,003h,01bh,003h,018h,003h,014h,003h,01dh,003h,01ah,003h,016h,003h,014h	; b619  ................
	defb 003h,018h,003h,01bh,003h,016h,003h,01ah,003h,01dh,003h,018h,003h,01bh,003h,01fh	; b629  ................
	defb 003h,024h,003h,022h,003h,020h,003h,01fh,003h,020h,003h,022h,003h,020h,003h,01dh	; b639  .$.". ... .". ..
	defb 003h,01ah,003h,01bh,003h,01dh,003h,01bh,003h,01ah,003h,016h,003h,084h,000h,018h	; b649  ................
	defb 02dh,084h,005h,018h,018h,088h,088h,081h,009h,084h,005h,080h,002h,085h,001h,000h	; b659  -...............
	defb 001h,087h,0f8h,0b5h,080h,002h,087h,05fh,0b6h,082h	; b669  ......._..

; ----------------------------------------------------------------------
; DATOS resto_pieza: Pieza sin numero: no esta en la tabla 0xAEF1 y nadie
;   apunta aqui. Es un barrido parecido al motor de 0x4135: la cabecera, las
;   envolventes y las ondulaciones
;   0xb673..0xb679  (6 bytes)
DATA_resto_pieza:
	defw 0b679h,0b6ebh,0b769h	; b673  -> DATA_resto_pieza_voces DATA_dir_envolventes DATA_dir_ondulaciones

; ----------------------------------------------------------------------
; DATOS resto_pieza_voces: Cuantas voces y donde
;   0xb679..0xb67c  (3 bytes)
DATA_resto_pieza_voces:
	defb 001h	; b679
	defw 0b67ch	; b67a  -> DATA_resto_pieza_fichas

; ----------------------------------------------------------------------
; DATOS resto_pieza_fichas: Los catorce primeros bytes de cada voz
;   0xb67c..0xb68a  (14 bytes)
DATA_resto_pieza_fichas:
	defb 080h,020h,000h,000h,000h,001h,000h,08ah,0b6h,003h,020h,000h,000h,000h	; b67c  . ........ ...

; ----------------------------------------------------------------------
; DATOS resto_pieza_partitura
;   0xb68a..0xb6eb  (97 bytes)
DATA_resto_pieza_partitura:
	defb 081h,00bh,084h,005h,080h,001h,087h,096h,0b6h,086h,090h,0b6h,08bh,089h,000h,0c0h	; b68a  ................
	defb 000h,0bfh,002h,000h,0bfh,000h,0cfh,002h,000h,0beh,000h,0bdh,002h,000h,0bdh,000h	; b69a  ................
	defb 0cdh,002h,000h,0bch,000h,0bbh,002h,000h,0bbh,000h,0cbh,002h,000h,0bah,000h,0b9h	; b6aa  ................
	defb 002h,000h,0b9h,000h,0c9h,002h,000h,0b8h,000h,0b7h,002h,000h,0b7h,000h,0c7h,002h	; b6ba  ................
	defb 000h,0b6h,000h,0b5h,002h,000h,0b5h,000h,0c5h,002h,000h,0b4h,000h,0b3h,002h,000h	; b6ca  ................
	defb 0b3h,000h,0c3h,002h,000h,0b2h,000h,0b1h,002h,000h,0b1h,000h,0c1h,002h,08ah,08ch	; b6da  ................
	defb 088h	; b6ea

; ----------------------------------------------------------------------
; DATOS dir_envolventes: Las ocho envolventes de volumen
;   0xb6eb..0xb6fb  (16 bytes)
DATA_dir_envolventes:
	defw 0b6fbh,0b6ffh,0b704h,0b713h,0b722h,0b742h,0b75ah,0b761h	; b6eb

; ----------------------------------------------------------------------
; DATOS envolventes: Medio byte por paso: 0 repite, 1 se queda, 2 se calla
;   0xb6fb..0xb769  (110 bytes)
DATA_envolventes:
	defb 0adh,0efh,0ffh,001h,0ffh,0edh,0cbh,0a9h,001h,0deh,0ffh,0ffh,0eeh,0ddh,0cch,0bbh	; b6fb  ................
	defb 0aah,099h,088h,077h,066h,055h,044h,001h,0ffh,0eeh,0ddh,0cch,0bbh,0aah,099h,088h	; b70b  ...wfUD.........
	defb 077h,066h,066h,054h,032h,021h,002h,0ffh,0ffh,0ffh,0eeh,0eeh,0ddh,0ddh,0cch,0cch	; b71b  wffT2!..........
	defb 0bbh,0bbh,0aah,0aah,099h,099h,088h,088h,077h,077h,077h,066h,066h,066h,055h,055h	; b72b  ........wwwfffUU
	defb 055h,044h,043h,033h,032h,022h,002h,0ffh,0edh,0dch,0bbh,0a9h,098h,077h,0ddh,0cch	; b73b  UDC32".......w..
	defb 0bbh,0aah,099h,088h,077h,0aah,0a9h,099h,077h,075h,055h,033h,022h,011h,002h,0feh	; b74b  ....w...wuU3"...
	defb 0dch,0bah,086h,042h,010h,002h,0feh,0dch,0bah,098h,076h,054h,032h,002h	; b75b  ...B......vT2.

; ----------------------------------------------------------------------
; DATOS dir_ondulaciones: Las cinco ondulaciones del tono
;   0xb769..0xb773  (10 bytes)
DATA_dir_ondulaciones:
	defw 0b773h,0b777h,0b786h,0b78bh,0b78fh	; b769

; ----------------------------------------------------------------------
; DATOS ondulaciones: Medio byte por paso
;   0xb773..0xb792  (31 bytes)
DATA_ondulaciones:
	defb 0eeh,0eeh,0eeh,000h,0eeh,0ddh,0cch,0bbh,0aah,099h,088h,077h,066h,055h,044h,033h	; b773  ...........wfUD3
	defb 022h,011h,002h,0ech,096h,046h,09ch,000h,0f1h,048h,0beh,000h,0ddh,0ddh,000h	; b783  "....F...H.....

; ----------------------------------------------------------------------
; DATOS relleno_ff: El resto del cartucho, 2.158 bytes a FF
;   0xb792..0xc000  (2158 bytes)
DATA_relleno_ff:
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b792  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b7a2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b7b2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b7c2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b7d2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b7e2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b7f2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b802  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b812  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b822  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b832  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b842  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b852  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b862  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b872  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b882  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b892  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b8a2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b8b2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b8c2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b8d2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b8e2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b8f2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b902  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b912  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b922  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b932  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b942  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b952  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b962  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b972  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b982  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b992  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b9a2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b9b2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b9c2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b9d2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b9e2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b9f2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ba02  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ba12  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ba22  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ba32  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ba42  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ba52  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ba62  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ba72  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ba82  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ba92  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; baa2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bab2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bac2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bad2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bae2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; baf2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bb02  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bb12  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bb22  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bb32  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bb42  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bb52  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bb62  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bb72  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bb82  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bb92  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bba2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bbb2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bbc2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bbd2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bbe2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bbf2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bc02  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bc12  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bc22  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bc32  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bc42  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bc52  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bc62  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bc72  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bc82  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bc92  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bca2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bcb2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bcc2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bcd2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bce2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bcf2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bd02  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bd12  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bd22  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bd32  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bd42  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bd52  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bd62  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bd72  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bd82  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bd92  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bda2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bdb2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bdc2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bdd2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bde2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bdf2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; be02  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; be12  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; be22  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; be32  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; be42  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; be52  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; be62  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; be72  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; be82  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; be92  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bea2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; beb2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bec2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bed2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bee2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bef2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bf02  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bf12  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bf22  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bf32  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bf42  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bf52  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bf62  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bf72  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bf82  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bf92  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bfa2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bfb2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bfc2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bfd2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bfe2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bff2  ..............
