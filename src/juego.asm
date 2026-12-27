; ==========================================================================
; THE LAST MISSION - MSX (Opera Soft) - el juego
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
lc308h:	equ 0x0c308

; ----------------------------------------------------------------------
; DATOS entrada: Un jp a 0x4003, que nadie usa: el cargador salta derecho alli
;   0x4000..0x4003  (3 bytes)
DATA_entrada:
	defb 0c3h,003h,040h	; 4000

; ======================================================================
; CODIGO 0x4003..0x450f  (1292 bytes)
; ======================================================================


arranque:		; Pone la pila y borra las variables
	di			;4003   ; sin interrupciones mientras: la pila, justo debajo de las variables
	ld sp,0dc39h		;4004   ; la pila, justo debajo de las variables
	ld hl,0dc3bh		;4007   ; las variables del juego
	ld de,0dc3ch		;400a   ; la ficha de la nave
	ld bc,00813h		;400d   ; 2067 bytes
	ld (hl),000h		;4010   ; 0, en las variables del juego
	ldir		;4012   ; copia las variables del juego en: la ficha de la nave
	call inicia_pantalla		;4014   ; SCREEN 2, la interrupcion y los sprites
a_empezar:		; El titulo y otra partida
	ld sp,0dc39h		;4017   ; la pila, desde el principio
	call borra_vram		;401a   ; dibujos y colores, a cero
	call borra_sala		;401d   ; quita todas las fichas y los disparos, menos la nave
	call borra_fichas		;4020   ; las doce fichas, a cero
	call olvida_pantalla		;4023   ; el mapa anterior a 0xFF, para que se pinte todo
	call partida_nueva		;4026   ; base en la sala 1, 5000 de fuerza y nivel 0
	call titulo		;4029   ; el titulo
	call borra_fichas		;402c   ; las doce fichas, a cero
	call olvida_pantalla		;402f   ; el mapa anterior a 0xFF, para que se pinte todo
	ld a,001h		;4032   ; 1, para la sala
	ld (0e08dh),a		;4034   ; guarda la sala
	ld a,003h		;4037   ; 3, para vueltas hasta que tire la gravedad
	ld (0de39h),a		;4039   ; guarda vueltas hasta que tire la gravedad
	ld (0de38h),a		;403c   ; guarda cuenta de la gravedad, que solo se escribe
	call monta_decorado		;403f   ; monta el decorado de la sala con sus piezas
	call pinta_cambios		;4042   ; pinta las losetas que han cambiado
	call crea_gente		;4045   ; crea a los enemigos de la sala
	ld a,031h		;4048   ; 0x31, para las decenas de las vidas
	ld (05d55h),a		;404a   ; guarda las decenas de las vidas
	ld a,030h		;404d   ; 0x30, para las unidades de las vidas
	ld (05d56h),a		;404f   ; guarda las unidades de las vidas
	ld hl,05d53h		;4052   ; el texto de las vidas
	call escribe_texto		;4055   ; escribe el texto HL
	ld hl,00000h		;4058   ; la semilla del azar, a cero
	ld (0e090h),hl		;405b   ; guarda la semilla del azar
vuelta:		; La vuelta principal
	call pinta_fichas		;405e   ; pinta las doce fichas
	call mueve_enemigos		;4061   ; los diez enemigos, uno a uno
	call mueve_al_jugador		;4064   ; lee el mando y mueve la nave, con la base o sin ella
	call rutinas_sala		;4067   ; ejecuta las rutinas propias de la sala
	call gasta_fuerza		;406a   ; con la nave suelta, cada 160 vueltas gasta 4 de fuerza
	call pinta_nivel		;406d   ; escribe el nivel
	ld a,004h		;4070   ; fila del teclado: 4
	ld e,010h		;4072   ; bit de la tecla: 0x10
	call mira_tecla		;4074   ; fila A del teclado, teclas E
	jr z,mira_s_y_pausa		;4077   ; si: S quita el truco y STOP para la partida
	ld a,004h		;4079   ; fila del teclado: 4
	ld e,020h		;407b   ; bit de la tecla: 0x20
	call mira_tecla		;407d   ; fila A del teclado, teclas E
	jr z,mira_s_y_pausa		;4080   ; si: S quita el truco y STOP para la partida
	ld a,003h		;4082   ; fila del teclado: 3
	ld e,004h		;4084   ; bit de la tecla: 4
	call mira_tecla		;4086   ; fila A del teclado, teclas E
	jr z,mira_s_y_pausa		;4089   ; si: S quita el truco y STOP para la partida
	ld a,004h		;408b   ; fila del teclado: 4
	ld e,080h		;408d   ; bit de la tecla: 0x80
	call mira_tecla		;408f   ; fila A del teclado, teclas E
	jr z,mira_s_y_pausa		;4092   ; si: S quita el truco y STOP para la partida
	ld a,002h		;4094   ; fila del teclado: 2
	ld e,040h		;4096   ; bit de la tecla: 0x40
	call mira_tecla		;4098   ; fila A del teclado, teclas E
	jr nz,pone_truco		;409b   ; no: O, P, E, R y A a la vez
mira_s_y_pausa:		; S quita el truco y STOP para la partida
	call tecla_s		;409d   ; fila 5, bit 0
	jr nz,quita_truco		;40a0   ; no: la S
	call tecla_pausa		;40a2   ; fila 7, bit 4
	jr z,mira_s_y_pausa_1		;40a5   ; si: adelante, a 0x40A9: el mando
	jr pausa		;40a7   ; espera a que suelten STOP, lo pulsen y lo suelten
mira_s_y_pausa_1:
	ld a,(0de51h)		;40a9   ; el mando
	bit 5,a		;40ac   ; ESC?
	jr z,vuelta		;40ae   ; si: la vuelta principal
acaba_partida:		; Guarda el record y vuelve al titulo
	ld de,0de40h		;40b0   ; el record, en BCD
	ld hl,0de3ch		;40b3   ; los puntos, en BCD
	ld b,004h		;40b6   ; cuantos bytes: 4
	call guarda_el_mayor		;40b8   ; copia HL en DE si es mayor
	jp a_empezar		;40bb   ; el titulo y otra partida
pone_truco:		; O, P, E, R y A a la vez: morir pasa a no hacer nada
	ld a,0c9h		;40be   ; 0xC9, para el principio de muere: nop o ret
	ld (04728h),a		;40c0   ; guarda el principio de muere: nop o ret
	ld (047f8h),a		;40c3   ; guarda el principio de base_perdida: nop o ret
	jr vuelta		;40c6   ; la vuelta principal
quita_truco:		; La S: se vuelve a morir
	ld a,000h		;40c8   ; 0, para el principio de muere: nop o ret
	ld (04728h),a		;40ca   ; guarda el principio de muere: nop o ret
	ld (047f8h),a		;40cd   ; guarda el principio de base_perdida: nop o ret
	jr vuelta		;40d0   ; la vuelta principal
pausa:		; Espera a que suelten STOP, lo pulsen y lo suelten
	call tecla_pausa		;40d2   ; espera a que la suelte
	jr nz,pausa		;40d5   ; no: espera a que suelten STOP, lo pulsen y lo suelten
pausa_1:
	call tecla_pausa		;40d7   ; a que la pulse otra vez
	jr z,pausa_1		;40da   ; si: atras, a 0x40D7: a que la pulse otra vez
pausa_2:
	call tecla_pausa		;40dc   ; y a que la suelte
	jr nz,pausa_2		;40df   ; no: atras, a 0x40DC: y a que la suelte
	jp vuelta		;40e1   ; la vuelta principal
mueve_al_jugador:		; Lee el mando y mueve la nave, con la base o sin ella
	ld ix,0dc3ch		;40e4   ; la ficha de la nave
	bit 0,(ix+000h)		;40e8   ; nave y base unidas?
	jr nz,mueve_al_jugador_1		;40ec   ; no: adelante, a 0x40FD: sin acarreo si la nave toca a un enemigo
	ld a,(05d58h)		;40ee   ; la sala donde esta la base
	ld c,a			;40f1   ; la sala donde esta la base, a C
	ld a,(0e08dh)		;40f2   ; la sala
	sub c			;40f5   ; la sala - la sala donde esta la base
	jr c,mueve_al_jugador_1		;40f6   ; si: adelante, a 0x40FD: sin acarreo si la nave toca a un enemigo
	cp 01eh		;40f8   ; la sala - la sala donde esta la base: 0x1E?
	jp nc,muere		;40fa   ; no: una vida menos
mueve_al_jugador_1:
	call choca_con_alguien		;40fd   ; sin acarreo si la nave toca a un enemigo
	call nc,muere		;4100   ; una vida menos
	call mueve_lasers		;4103   ; enfria el laser y mueve los disparos dos veces
	call lee_mando		;4106   ; 0xDE51
	call demo		;4109   ; en la demostracion, el mando sale de una grabacion
	call gravedad		;410c   ; cada cuatro vueltas, la nave baja como si se pulsara abajo
	ld a,(0de51h)		;410f   ; el mando
	bit 3,a		;4112   ; derecha?
	jr z,mueve_al_jugador_2		;4114   ; si: adelante, a 0x4126: el mando
	call derecha		;4116   ; un paso a la derecha
	call hay_pared_derecha		;4119   ; NZ si algo corta el paso por la derecha
	jr z,mueve_al_jugador_2		;411c   ; si: adelante, a 0x4126: el mando
	cp 0f5h		;411e   ; 0xF5?
	jp nc,muere		;4120   ; no: una vida menos
	call no_se_mueve_en_x		;4123   ; la nave y la base se quedan en su columna
mueve_al_jugador_2:
	ld a,(0de51h)		;4126   ; el mando
	bit 2,a		;4129   ; izquierda?
	jr z,mueve_al_jugador_3		;412b   ; si: adelante, a 0x413D: el mando
	call izquierda		;412d   ; un paso a la izquierda
	call hay_pared_izquierda		;4130   ; NZ si algo corta el paso por la izquierda
	jr z,mueve_al_jugador_3		;4133   ; si: adelante, a 0x413D: el mando
	cp 0f5h		;4135   ; 0xF5?
	jp nc,muere		;4137   ; no: una vida menos
	call no_se_mueve_en_x		;413a   ; la nave y la base se quedan en su columna
mueve_al_jugador_3:
	ld a,(0de51h)		;413d   ; el mando
	bit 1,a		;4140   ; abajo?
	jr z,mueve_al_jugador_4		;4142   ; si: adelante, a 0x4159: el mando
	call abajo		;4144   ; baja
	call sale_por_abajo		;4147   ; entra en la sala de abajo, y un nivel menos
	jr z,mueve_al_jugador_4		;414a   ; si: adelante, a 0x4159: el mando
	call hay_suelo		;414c   ; NZ si algo corta el paso por abajo
	jr z,mueve_al_jugador_4		;414f   ; si: adelante, a 0x4159: el mando
	cp 0f5h		;4151   ; 0xF5?
	jp nc,muere		;4153   ; no: una vida menos
	call no_se_mueve_en_y		;4156   ; la nave y la base se quedan en su linea
mueve_al_jugador_4:
	ld a,(0de51h)		;4159   ; el mando
	bit 0,a		;415c   ; arriba?
	jr z,mueve_al_jugador_5		;415e   ; si: adelante, a 0x4175: el mando
	call arriba		;4160   ; sube
	call sale_por_arriba		;4163   ; entra en la sala de arriba, y un nivel mas
	jr z,mueve_al_jugador_5		;4166   ; si: adelante, a 0x4175: el mando
	call hay_techo		;4168   ; NZ si algo corta el paso por arriba
	jr z,mueve_al_jugador_5		;416b   ; si: adelante, a 0x4175: el mando
	cp 0f5h		;416d   ; 0xF5?
	jp nc,muere		;416f   ; no: una vida menos
	call no_se_mueve_en_y		;4172   ; la nave y la base se quedan en su linea
mueve_al_jugador_5:
	ld a,(0de51h)		;4175   ; el mando
	bit 4,a		;4178   ; disparo?
	call nz,dispara		;417a   ; un laser mas, y sube la temperatura
	ret			;417d   ; fin de mueve_al_jugador
gravedad:		; Cada cuatro vueltas, la nave baja como si se pulsara abajo
	ld a,(0de39h)		;417e   ; vueltas hasta que tire la gravedad
	or a			;4181   ; vueltas hasta que tire la gravedad: es cero?
	jr z,gravedad_1		;4182   ; si: adelante, a 0x4189: vueltas hasta que tire la gravedad
	dec a			;4184   ; vueltas hasta que tire la gravedad - 1
	ld (0de39h),a		;4185   ; guarda vueltas hasta que tire la gravedad
	ret			;4188   ; fin de gravedad
gravedad_1:
	ld a,003h		;4189   ; 3, para vueltas hasta que tire la gravedad
	ld (0de39h),a		;418b   ; guarda vueltas hasta que tire la gravedad
	ld hl,0de51h		;418e   ; el mando
	set 1,(hl)		;4191   ; pone: abajo
	ret			;4193   ; fin de gravedad
derecha:		; Un paso a la derecha
	ld de,00021h		;4194   ; 33, lo que ocupa una ficha; aqui no se usa
	ld ix,0dc3ch		;4197   ; la ficha de la nave
	ld a,(ix+006h)		;419b   ; postura
	or a			;419e   ; postura: es cero?
	jr nz,derecha_4		;419f   ; no: adelante, a 0x41DC: postura nueva, uno menos
	ld a,(ix+001h)		;41a1   ; columna
	add a,001h		;41a4   ; columna + 1
	ld (ix+007h),a		;41a6   ; guarda columna nueva
	bit 0,(ix+000h)		;41a9   ; nave y base unidas?
	jr nz,derecha_2		;41ad   ; no: adelante, a 0x41C1: columna de la base
	call base_a_la_derecha		;41af   ; NZ si la base corta el paso por la derecha
	jr z,derecha_1		;41b2   ; si: adelante, a 0x41BC: si la nave esta justo encima de la base
	ld a,(ix+001h)		;41b4   ; columna
	ld (ix+007h),a		;41b7   ; guarda columna nueva
	jr derecha_3		;41ba   ; adelante, a 0x41D5: cuenta de la postura, uno menos
derecha_1:
	call se_posa		;41bc   ; si la nave esta justo encima de la base, queda unida
	jr nz,derecha_3		;41bf   ; no: adelante, a 0x41D5: cuenta de la postura, uno menos
derecha_2:
	ld a,(ix+022h)		;41c1   ; columna de la base
	add a,001h		;41c4   ; columna de la base + 1
	ld (ix+028h),a		;41c6   ; guarda columna nueva de la base
	ld a,(ix+027h)		;41c9   ; postura de la base
	cpl			;41cc   ; la otra postura de las orugas
	and 001h		;41cd   ; postura de la base: solo los bits de 1
	ld (ix+02dh),a		;41cf   ; guarda postura nueva de la base
	call apunta_base		;41d2   ; guarda la sala y el sitio de la base
derecha_3:
	dec (ix+01ch)		;41d5   ; cuenta de la postura, uno menos
	call sale_por_la_derecha		;41d8   ; si la nave pasa del borde, entra en la sala de la derecha
	ret			;41db   ; fin de derecha
derecha_4:
	dec (ix+00ch)		;41dc   ; postura nueva, uno menos
	ld a,000h		;41df   ; 0, para cuenta de la postura
	ld (ix+01ch),a		;41e1   ; guarda cuenta de la postura
	ret			;41e4   ; fin de derecha
izquierda:		; Un paso a la izquierda
	ld de,00021h		;41e5   ; 33, lo que ocupa una ficha; aqui no se usa
	ld ix,0dc3ch		;41e8   ; la ficha de la nave
	ld a,(ix+006h)		;41ec   ; postura
	cp 006h		;41ef   ; postura: 6?
	jr nz,izquierda_4		;41f1   ; no: adelante, a 0x422E: postura nueva, uno mas
	ld a,(ix+001h)		;41f3   ; columna
	add a,0ffh		;41f6   ; columna + 0xFF
	ld (ix+007h),a		;41f8   ; guarda columna nueva
	bit 0,(ix+000h)		;41fb   ; nave y base unidas?
	jr nz,izquierda_2		;41ff   ; no: adelante, a 0x4213: columna de la base
	call base_a_la_izquierda		;4201   ; NZ si la base corta el paso por la izquierda
	jr z,izquierda_1		;4204   ; si: adelante, a 0x420E: si la nave esta justo encima de la base
	ld a,(ix+001h)		;4206   ; columna
	ld (ix+007h),a		;4209   ; guarda columna nueva
	jr izquierda_3		;420c   ; adelante, a 0x4227: cuenta de la postura, uno menos
izquierda_1:
	call se_posa		;420e   ; si la nave esta justo encima de la base, queda unida
	jr nz,izquierda_3		;4211   ; no: adelante, a 0x4227: cuenta de la postura, uno menos
izquierda_2:
	ld a,(ix+022h)		;4213   ; columna de la base
	add a,0ffh		;4216   ; columna de la base + 0xFF
	ld (ix+028h),a		;4218   ; guarda columna nueva de la base
	ld a,(ix+027h)		;421b   ; postura de la base
	cpl			;421e   ; la otra postura de las orugas
	and 001h		;421f   ; postura de la base: solo los bits de 1
	ld (ix+02dh),a		;4221   ; guarda postura nueva de la base
	call apunta_base		;4224   ; guarda la sala y el sitio de la base
izquierda_3:
	dec (ix+01ch)		;4227   ; cuenta de la postura, uno menos
	call sale_por_la_izquierda		;422a   ; si la nave llega al borde, entra en la sala de la izquierda
	ret			;422d   ; fin de izquierda
izquierda_4:
	inc (ix+00ch)		;422e   ; postura nueva, uno mas
	ld a,000h		;4231   ; 0, para cuenta de la postura
	ld (ix+01ch),a		;4233   ; guarda cuenta de la postura
	ret			;4236   ; fin de izquierda
arriba:		; Sube; si estaba en la base, se separa
	ld a,003h		;4237   ; 3, para vueltas hasta que tire la gravedad
	ld (0de39h),a		;4239   ; guarda vueltas hasta que tire la gravedad
	ld (0de38h),a		;423c   ; guarda cuenta de la gravedad, que solo se escribe
	ld de,00021h		;423f   ; 33, lo que ocupa una ficha; aqui no se usa
	ld ix,0dc3ch		;4242   ; la ficha de la nave
	ld a,(ix+002h)		;4246   ; linea
	add a,0feh		;4249   ; linea + 0xFE
	ld (ix+008h),a		;424b   ; guarda linea nueva
	bit 0,(ix+000h)		;424e   ; nave y base unidas?
	jr z,arriba_2		;4252   ; si: adelante, a 0x4267: la ficha de la nave
	call en_la_trampilla		;4254   ; NZ si la base esta sobre la trampilla de la sala
	jr nz,arriba_1		;4257   ; no: adelante, a 0x4261: linea
	call suena_despegue		;4259   ; el sonido de separarse
	res 0,(ix+000h)		;425c   ; quita la marca: nave y base unidas
	ret			;4260   ; fin de arriba
arriba_1:
	ld a,(ix+002h)		;4261   ; linea
	ld (ix+008h),a		;4264   ; guarda linea nueva
arriba_2:
	ret			;4267   ; fin de arriba
abajo:		; Baja; si cae justo encima de la base, se posa
	ld ix,0dc3ch		;4268   ; la ficha de la nave
	ld de,00021h		;426c   ; 33, lo que ocupa una ficha; aqui no se usa
	bit 0,(ix+000h)		;426f   ; nave y base unidas?
	ret nz			;4273   ; si: sale de abajo
	call mira_base_debajo		;4274   ; mira si la base estorba a la nave
	jr nz,abajo_1		;4277   ; no: adelante, a 0x4285: si la nave esta justo encima de la base
	ld ix,0dc3ch		;4279   ; la ficha de la nave
	ld a,(ix+002h)		;427d   ; linea
	add a,002h		;4280   ; linea + 2
	ld (ix+008h),a		;4282   ; guarda linea nueva
abajo_1:
	call se_posa		;4285   ; si la nave esta justo encima de la base, queda unida
	ret			;4288   ; fin de abajo
dispara:		; Un laser mas, y sube la temperatura
	ld a,002h		;4289   ; 2, para vueltas sin que se enfrie el laser
	ld (0de37h),a		;428b   ; guarda vueltas sin que se enfrie el laser
	ld a,(0de32h)		;428e   ; retardo hasta el disparo siguiente
	or a			;4291   ; retardo hasta el disparo siguiente: es cero?
	jr nz,dispara_3		;4292   ; no: adelante, a 0x42B5: la temperatura del laser
	ld ix,0dc3ch		;4294   ; la ficha de la nave
	ld a,(ix+006h)		;4298   ; postura
	cp 000h		;429b   ; postura: 0?
	jr z,dispara_1		;429d   ; si: adelante, a 0x42A2: los siete disparos
	cp 006h		;429f   ; postura: 6?
	ret nz			;42a1   ; sale de dispara si no es igual
dispara_1:
	ld iy,0de01h		;42a2   ; los siete disparos
	ld de,00007h		;42a6   ; 7: para sumarlo
	ld b,007h		;42a9   ; 7 vueltas
dispara_2:
	ld a,(iy+000h)		;42ab   ; columna de la punta
	or a			;42ae   ; columna de la punta: es cero?
	jr z,dispara_4		;42af   ; si: adelante, a 0x42C0: el efecto del laser
	add iy,de		;42b1   ; IY, 7 mas: a lo que sigue
	djnz dispara_2		;42b3   ; repite desde 0x42AB, 7 vueltas: columna de la punta
dispara_3:
	ld hl,0de34h		;42b5   ; la temperatura del laser
	ld a,(hl)			;42b8   ; lee la temperatura del laser
	cp 0dfh		;42b9   ; la temperatura del laser: 0xDF?
	jp z,muere		;42bb   ; si: una vida menos
	inc (hl)			;42be   ; la temperatura del laser + 1
	ret			;42bf   ; fin de dispara
dispara_4:
	ld hl,0d6fch		;42c0   ; el efecto del laser
	ld a,001h		;42c3   ; en que canal: 1
	call pon_canal		;42c5   ; la partitura HL en el canal A
	ld ix,0dc3ch		;42c8   ; la ficha de la nave
	ld a,(ix+006h)		;42cc   ; postura
	cp 006h		;42cf   ; postura: 6?
	jr z,dispara_5		;42d1   ; si: adelante, a 0x42E5: columna nueva
	ld a,(ix+007h)		;42d3   ; columna nueva
	srl a		;42d6   ; entre 2: columna nueva
	add a,004h		;42d8   ; columna nueva + 4
	cp 01fh		;42da   ; columna nueva: 0x1F?
	ret nc			;42dc   ; sale de dispara si es mayor o igual
	ld (iy+000h),a		;42dd   ; guarda columna de la punta
	ld (iy+001h),a		;42e0   ; guarda columna de la cola
	jr dispara_6		;42e3   ; adelante, a 0x42F4: linea
dispara_5:
	ld a,(ix+007h)		;42e5   ; columna nueva
	srl a		;42e8   ; entre 2: columna nueva
	cp 003h		;42ea   ; columna nueva: 3?
	ret c			;42ec   ; sale de dispara si es menor
	dec a			;42ed   ; columna nueva - 1
	ld (iy+000h),a		;42ee   ; guarda columna de la punta
	ld (iy+001h),a		;42f1   ; guarda columna de la cola
dispara_6:
	ld a,(ix+002h)		;42f4   ; linea
	ld c,(ix+012h)		;42f7   ; alto, en lineas
	srl c		;42fa   ; entre 2: alto, en lineas
	add a,c			;42fc   ; linea + alto, en lineas
	ld (iy+006h),a		;42fd   ; guarda linea
	srl a		;4300   ; linea + alto, en lineas: entre 2
	srl a		;4302   ; linea + alto, en lineas: entre 2
	srl a		;4304   ; linea + alto, en lineas: entre 2
	ld h,a			;4306   ; linea + alto, en lineas, a H
	ld a,(iy+006h)		;4307   ; linea
	and 007h		;430a   ; linea: solo los bits de 7
	ld (iy+002h),a		;430c   ; guarda su sitio en la VRAM
	ld (iy+003h),h		;430f   ; guarda su sitio en la VRAM, byte alto
	xor a			;4312   ; A a cero, para 1 si ya solo se borra
	ld (iy+004h),a		;4313   ; guarda 1 si ya solo se borra
	ld a,014h		;4316   ; 0x14, para retardo hasta el disparo siguiente
	ld (0de32h),a		;4318   ; guarda retardo hasta el disparo siguiente
	ld a,(ix+006h)		;431b   ; postura
	ld (iy+005h),a		;431e   ; guarda 0 va a la derecha
	ret			;4321   ; fin de dispara
mueve_lasers:		; Enfria el laser y mueve los disparos dos veces
	call pinta_temperatura		;4322   ; la barra del laser en el marcador
	ld a,(0de37h)		;4325   ; vueltas sin que se enfrie el laser
	or a			;4328   ; vueltas sin que se enfrie el laser: es cero?
	jr nz,mueve_lasers_1		;4329   ; no: adelante, a 0x4335: retardo hasta el disparo siguiente
	ld a,(0de34h)		;432b   ; la temperatura del laser
	or a			;432e   ; la temperatura del laser: es cero?
	jr z,mueve_lasers_1		;432f   ; si: adelante, a 0x4335: retardo hasta el disparo siguiente
	ld hl,0de34h		;4331   ; la temperatura del laser
	dec (hl)			;4334   ; la temperatura del laser - 1
mueve_lasers_1:
	ld a,(0de32h)		;4335   ; retardo hasta el disparo siguiente
	or a			;4338   ; retardo hasta el disparo siguiente: es cero?
	jr z,mueve_lasers_2		;4339   ; si: adelante, a 0x433F: los siete disparos, un paso
	dec a			;433b   ; retardo hasta el disparo siguiente - 1
	ld (0de32h),a		;433c   ; guarda retardo hasta el disparo siguiente
mueve_lasers_2:
	call paso_de_lasers		;433f   ; los siete disparos, un paso
	call paso_de_lasers		;4342   ; los siete disparos, un paso
paso_de_lasers:		; Los siete disparos, un paso
	ld ix,0de01h		;4345   ; los siete disparos
	ld de,00007h		;4349   ; siete bytes por disparo
	ld b,007h		;434c   ; 7 vueltas
paso_de_lasers_1:
	ld a,(ix+000h)		;434e   ; columna de la punta
	or a			;4351   ; columna de la punta: es cero?
	jr z,paso_de_lasers_2		;4352   ; si: adelante, a 0x435F
	push de			;4354   ; guarda DE mientras llama a mueve_laser
	push bc			;4355   ; guarda BC mientras llama a mueve_laser
	push ix		;4356   ; guarda IX mientras llama a mueve_laser
	call mueve_laser		;4358   ; alarga la raya por delante y la borra por detras
	pop ix		;435b   ; IX otra vez, como en 0x4356
	pop bc			;435d   ; BC otra vez, como en 0x4355
	pop de			;435e   ; DE otra vez, como en 0x4354
paso_de_lasers_2:
	add ix,de		;435f   ; IX + DE
	djnz paso_de_lasers_1		;4361   ; repite desde 0x434E, 7 vueltas: columna de la punta
	ret			;4363   ; fin de paso_de_lasers
mueve_laser:		; Alarga la raya por delante y la borra por detras
	ld a,(ix+005h)		;4364   ; 0 va a la derecha
	or a			;4367   ; 0 va a la derecha: es cero?
	jp nz,mueve_laser_7		;4368   ; no: adelante, a 0x43DE: 1 si ya solo se borra
	ld a,(ix+004h)		;436b   ; 1 si ya solo se borra
	or a			;436e   ; 1 si ya solo se borra: es cero?
	jr nz,mueve_laser_3		;436f   ; no: adelante, a 0x43A8: su sitio en la VRAM
	ld l,(ix+002h)		;4371   ; su sitio en la VRAM
	ld h,(ix+003h)		;4374   ; su sitio en la VRAM, byte alto
	ld a,(ix+000h)		;4377   ; columna de la punta
	add a,a			;437a   ; x 8: columna de la punta
	add a,a			;437b   ; x 8: columna de la punta
	add a,a			;437c   ; x 8: columna de la punta
	ld c,a			;437d   ; columna de la punta + columna + columna de la, a C
	ld b,000h		;437e   ; B a cero: solo cuenta C
	add hl,bc			;4380   ; HL + BC
	call lee_vram		;4381   ; A, el byte HL de la VRAM
	or a			;4384   ; lo que hay pintado: es cero?
	jr nz,mueve_laser_1		;4385   ; no: adelante, a 0x4397: dato de paso 1
	ld a,0ffh		;4387   ; el byte: 0xFF
	call un_byte_a_vram		;4389   ; A en la direccion HL de la VRAM
	inc (ix+000h)		;438c   ; columna de la punta, uno mas
	ld a,(ix+000h)		;438f   ; columna de la punta
	cp 01fh		;4392   ; columna de la punta: 0x1F?
	jr z,mueve_laser_1		;4394   ; si: adelante, a 0x4397: dato de paso 1
	ret			;4396   ; fin de mueve_laser
mueve_laser_1:
	cp 0ffh		;4397   ; es 0xFF?
	jr z,mueve_laser_2		;4399   ; si: adelante, a 0x43A2: 1 si ya solo se borra
	xor a			;439b   ; A a cero, para dato de paso 1
	ld (0de44h),a		;439c   ; guarda dato de paso 1
	call laser_da_en_algo		;439f   ; mira si el disparo toca a alguien, y lo revienta
mueve_laser_2:
	ld a,001h		;43a2   ; 1, para 1 si ya solo se borra
	ld (ix+004h),a		;43a4   ; guarda 1 si ya solo se borra
	ret			;43a7   ; fin de mueve_laser
mueve_laser_3:
	ld l,(ix+002h)		;43a8   ; su sitio en la VRAM
	ld h,(ix+003h)		;43ab   ; su sitio en la VRAM, byte alto
	ld a,(ix+001h)		;43ae   ; columna de la cola
	add a,a			;43b1   ; x 8: columna de la cola
	add a,a			;43b2   ; x 8: columna de la cola
	add a,a			;43b3   ; x 8: columna de la cola
	ld e,a			;43b4   ; columna de la cola + columna + columna de la cola, a E
	ld d,000h		;43b5   ; D a cero: solo cuenta E
	add hl,de			;43b7   ; HL + DE
	call lee_vram		;43b8   ; A, el byte HL de la VRAM
	cp 0ffh		;43bb   ; es 0xFF? (A, el byte HL de la VRAM)
	jr nz,mueve_laser_4		;43bd   ; no: adelante, a 0x43C5: dato de paso 1
	xor a			;43bf   ; A a cero, para A en la direccion HL de la VRAM
	call un_byte_a_vram		;43c0   ; A en la direccion HL de la VRAM
	jr mueve_laser_5		;43c3   ; adelante, a 0x43CD: columna de la cola
mueve_laser_4:
	ld a,001h		;43c5   ; 1, para dato de paso 1
	ld (0de44h),a		;43c7   ; guarda dato de paso 1
	call laser_da_en_algo		;43ca   ; mira si el disparo toca a alguien, y lo revienta
mueve_laser_5:
	ld a,(ix+001h)		;43cd   ; columna de la cola
	cp (ix+000h)		;43d0   ; columna de la punta
	jr z,mueve_laser_6		;43d3   ; si: adelante, a 0x43D9: columna de la punta, a cero
	inc (ix+001h)		;43d5   ; columna de la cola, uno mas
	ret			;43d8   ; fin de mueve_laser
mueve_laser_6:
	ld (ix+000h),000h		;43d9   ; columna de la punta, a cero
	ret			;43dd   ; fin de mueve_laser
mueve_laser_7:
	ld a,(ix+004h)		;43de   ; 1 si ya solo se borra
	or a			;43e1   ; 1 si ya solo se borra: es cero?
	jr nz,mueve_laser_10		;43e2   ; no: adelante, a 0x441A: su sitio en la VRAM
	ld l,(ix+002h)		;43e4   ; su sitio en la VRAM
	ld h,(ix+003h)		;43e7   ; su sitio en la VRAM, byte alto
	ld a,(ix+000h)		;43ea   ; columna de la punta
	add a,a			;43ed   ; x 8: columna de la punta
	add a,a			;43ee   ; x 8: columna de la punta
	add a,a			;43ef   ; x 8: columna de la punta
	ld e,a			;43f0   ; columna de la punta + columna + columna de la, a E
	ld d,000h		;43f1   ; D a cero: solo cuenta E
	add hl,de			;43f3   ; HL + DE
	call lee_vram		;43f4   ; A, el byte HL de la VRAM
	or a			;43f7   ; lo que hay pintado: es cero?
	jr nz,mueve_laser_8		;43f8   ; no: adelante, a 0x4409: dato de paso 1
	dec a			;43fa   ; lo que hay pintado - 1
	call un_byte_a_vram		;43fb   ; A en la direccion HL de la VRAM
	dec (ix+000h)		;43fe   ; columna de la punta, uno menos
	ld a,(ix+000h)		;4401   ; columna de la punta
	cp 001h		;4404   ; columna de la punta: 1?
	jr z,mueve_laser_9		;4406   ; si: adelante, a 0x4414: 1 si ya solo se borra
	ret			;4408   ; fin de mueve_laser
mueve_laser_8:
	cp 0ffh		;4409   ; es 0xFF?
	jr z,mueve_laser_9		;440b   ; si: adelante, a 0x4414: 1 si ya solo se borra
	xor a			;440d   ; A a cero, para dato de paso 1
	ld (0de44h),a		;440e   ; guarda dato de paso 1
	call laser_da_en_algo		;4411   ; mira si el disparo toca a alguien, y lo revienta
mueve_laser_9:
	ld a,001h		;4414   ; 1, para 1 si ya solo se borra
	ld (ix+004h),a		;4416   ; guarda 1 si ya solo se borra
	ret			;4419   ; fin de mueve_laser
mueve_laser_10:
	ld l,(ix+002h)		;441a   ; su sitio en la VRAM
	ld h,(ix+003h)		;441d   ; su sitio en la VRAM, byte alto
	ld a,(ix+001h)		;4420   ; columna de la cola
	add a,a			;4423   ; x 8: columna de la cola
	add a,a			;4424   ; x 8: columna de la cola
	add a,a			;4425   ; x 8: columna de la cola
	ld e,a			;4426   ; columna de la cola + columna + columna de la cola, a E
	ld d,000h		;4427   ; D a cero: solo cuenta E
	add hl,de			;4429   ; HL + DE
	call lee_vram		;442a   ; A, el byte HL de la VRAM
	cp 0ffh		;442d   ; es 0xFF? (A, el byte HL de la VRAM)
	jr nz,mueve_laser_11		;442f   ; no: adelante, a 0x4437: dato de paso 1
	xor a			;4431   ; A a cero, para A en la direccion HL de la VRAM
	call un_byte_a_vram		;4432   ; A en la direccion HL de la VRAM
	jr mueve_laser_12		;4435   ; adelante, a 0x443F: columna de la cola
mueve_laser_11:
	ld a,001h		;4437   ; 1, para dato de paso 1
	ld (0de44h),a		;4439   ; guarda dato de paso 1
	call laser_da_en_algo		;443c   ; mira si el disparo toca a alguien, y lo revienta
mueve_laser_12:
	ld a,(ix+001h)		;443f   ; columna de la cola
	cp (ix+000h)		;4442   ; columna de la punta
	jr nz,mueve_laser_13		;4445   ; no: adelante, a 0x444C: columna de la cola, uno menos
	ld (ix+000h),000h		;4447   ; columna de la punta, a cero
	ret			;444b   ; fin de mueve_laser
mueve_laser_13:
	dec (ix+001h)		;444c   ; columna de la cola, uno menos
	ret			;444f   ; fin de mueve_laser
borra_lasers:		; Borra de la pantalla los siete disparos
	ld ix,0de01h		;4450   ; los siete disparos
	ld de,00007h		;4454   ; siete bytes por disparo
	ld b,007h		;4457   ; 7 vueltas
borra_lasers_1:
	call borra_laser		;4459   ; borra la raya entera de un disparo
	add ix,de		;445c   ; IX, 7 mas: a lo que sigue
	djnz borra_lasers_1		;445e   ; repite desde 0x4459, 7 vueltas: borra la raya entera de un disparo
	ret			;4460   ; fin de borra_lasers
borra_laser:		; Borra la raya entera de un disparo
	ld a,(ix+000h)		;4461   ; columna de la punta
	or a			;4464   ; columna de la punta: es cero?
	ret z			;4465   ; sale de borra_laser si es cero: columna de la punta
	push hl			;4466   ; guarda HL mientras llama a un_byte_a_vram
	push de			;4467   ; guarda DE mientras llama a un_byte_a_vram
	push bc			;4468   ; guarda BC mientras llama a un_byte_a_vram
	ld l,(ix+002h)		;4469   ; su sitio en la VRAM
	ld h,(ix+003h)		;446c   ; su sitio en la VRAM, byte alto
	ld a,(ix+000h)		;446f   ; columna de la punta
	add a,a			;4472   ; x 8: columna de la punta
	add a,a			;4473   ; x 8: columna de la punta
	add a,a			;4474   ; x 8: columna de la punta
	ld e,a			;4475   ; columna de la punta + columna + columna de la, a E
	ld d,000h		;4476   ; D a cero: solo cuenta E
	add hl,de			;4478   ; HL + DE
	ld a,(ix+005h)		;4479   ; 0 va a la derecha
	or a			;447c   ; 0 va a la derecha: es cero?
	jr z,borra_laser_3		;447d   ; si: adelante, a 0x4499: columna de la punta
	ld a,(ix+001h)		;447f   ; columna de la cola
	sub (ix+000h)		;4482   ; columna de la punta
	ld b,a			;4485   ; columna de la cola, a B
	inc b			;4486   ; columna de la cola + 1
	xor a			;4487   ; A a cero, para A en la direccion HL de la VRAM
	ld de,00008h		;4488   ; una columna a la derecha
borra_laser_1:
	call un_byte_a_vram		;448b   ; A en la direccion HL de la VRAM
	add hl,de			;448e   ; HL + DE
	djnz borra_laser_1		;448f   ; repite desde 0x448B, B vueltas: A en la direccion HL de la VRAM
borra_laser_2:
	ld (ix+000h),000h		;4491   ; columna de la punta, a cero
	pop bc			;4495   ; BC otra vez, como en 0x4468
	pop de			;4496   ; DE otra vez, como en 0x4467
	pop hl			;4497   ; HL otra vez, como en 0x4466
	ret			;4498   ; fin de borra_laser
borra_laser_3:
	ld a,(ix+000h)		;4499   ; columna de la punta
	sub (ix+001h)		;449c   ; columna de la cola
	ld b,a			;449f   ; columna de la punta, a B
	inc b			;44a0   ; columna de la punta + 1
	ld de,00008h		;44a1   ; una columna a la izquierda
	xor a			;44a4   ; A a cero, para A en la direccion HL de la VRAM
borra_laser_4:
	call un_byte_a_vram		;44a5   ; A en la direccion HL de la VRAM
	or a			;44a8   ; sin acarreo, para restar bien
	sbc hl,de		;44a9   ; HL - DE
	djnz borra_laser_4		;44ab   ; repite desde 0x44A5, B vueltas: A en la direccion HL de la VRAM
	jr borra_laser_2		;44ad   ; atras, a 0x4491: columna de la punta, a cero
pinta_temperatura:		; La barra del laser en el marcador
	ld hl,013c2h		;44af   ; fila 19, columna 24 y dos lineas: la barra del marcador
	ld a,(0de34h)		;44b2   ; la temperatura del laser
	srl a		;44b5   ; entre 32: la temperatura del laser
	srl a		;44b7   ; entre 32: la temperatura del laser
	srl a		;44b9   ; entre 32: la temperatura del laser
	srl a		;44bb   ; entre 32: la temperatura del laser
	srl a		;44bd   ; entre 32: la temperatura del laser
	or a			;44bf   ; la temperatura del laser: es cero?
	di			;44c0   ; sin interrupciones mientras: una loseta a la derecha
	jr z,pinta_temperatura_2		;44c1   ; si: adelante, a 0x44E6: la temperatura del laser
	ld b,a			;44c3   ; la temperatura del laser, a B
	ld de,00008h		;44c4   ; una loseta a la derecha
pinta_temperatura_1:
	ld a,l			;44c7   ; la direccion de la VRAM, byte bajo
	out (099h),a		;44c8   ; al VDP
	ld a,h			;44ca   ; la direccion de la VRAM, byte alto
	and 03fh		;44cb   ; solo 14 bits de direccion
	or 040h		;44cd   ; bit 6: es para escribir
	out (099h),a		;44cf   ; al VDP
	ld a,0ffh		;44d1   ; una linea llena
	ex (sp),hl			;44d3   ; tiempo muerto: el VDP no va mas deprisa
	ex (sp),hl			;44d4   ; tiempo muerto: el VDP no va mas deprisa
	out (098h),a		;44d5   ; a la VRAM
	ex (sp),hl			;44d7   ; tiempo muerto: el VDP no va mas deprisa
	ex (sp),hl			;44d8   ; tiempo muerto: el VDP no va mas deprisa
	out (098h),a		;44d9   ; a la VRAM
	ex (sp),hl			;44db   ; tiempo muerto: el VDP no va mas deprisa
	ex (sp),hl			;44dc   ; tiempo muerto: el VDP no va mas deprisa
	out (098h),a		;44dd   ; a la VRAM
	ex (sp),hl			;44df   ; tiempo muerto: el VDP no va mas deprisa
	ex (sp),hl			;44e0   ; tiempo muerto: el VDP no va mas deprisa
	out (098h),a		;44e1   ; a la VRAM
	add hl,de			;44e3   ; fila 19 + una loseta a la derecha
	djnz pinta_temperatura_1		;44e4   ; repite desde 0x44C7, B vueltas: la direccion de la VRAM, byte bajo
pinta_temperatura_2:
	ld a,(0de34h)		;44e6   ; la temperatura del laser
	and 01fh		;44e9   ; la temperatura del laser: solo los bits de 0x1F
	srl a		;44eb   ; la temperatura del laser: entre 2
	srl a		;44ed   ; la temperatura del laser: entre 2
	exx			;44ef   ; cambia al otro juego de registros: H a cero: solo cuenta L
	ld l,a			;44f0   ; la temperatura del laser, a L
	ld h,000h		;44f1   ; H a cero: solo cuenta L
	ld de,0450fh		;44f3   ; los dibujos de una barra a medio llenar
	add hl,de			;44f6   ; HL + los dibujos de una barra a medio llenar
	ld a,(hl)			;44f7   ; lee el byte que toca
	exx			;44f8   ; vuelve a los de antes: al VDP
	ld c,a			;44f9   ; los dibujos de una barra a medio llenar, a C
	ld a,l			;44fa   ; los dibujos de una barra a medio llenar, byte bajo, a A
	out (099h),a		;44fb   ; al VDP
	ld a,h			;44fd   ; los dibujos de una barra a medio llenar, byte alto, a A
	and 03fh		;44fe   ; solo 14 bits de direccion
	or 040h		;4500   ; bit 6: es para escribir
	out (099h),a		;4502   ; al VDP
	ld a,c			;4504   ; los dibujos de una barra a medio llenar, a A
	ld b,004h		;4505   ; 4 vueltas
pinta_temperatura_3:
	out (098h),a		;4507   ; a la VRAM
	ex (sp),hl			;4509   ; tiempo muerto: el VDP no va mas deprisa
	ex (sp),hl			;450a   ; tiempo muerto: el VDP no va mas deprisa
	djnz pinta_temperatura_3		;450b   ; repite desde 0x4507, 4 vueltas: a la VRAM
	ei			;450d   ; vuelven las interrupciones, y con ellas la musica
	ret			;450e   ; fin de pinta_temperatura

; ----------------------------------------------------------------------
; DATOS medias_barras: La linea de una loseta a medio llenar, de 0 a 7 puntos
;   0x450f..0x4517  (8 bytes)
DATA_medias_barras:
	defb 000h,080h,0c0h,0e0h,0f0h,0f8h,0fch,0feh	; 450f  ........

; ======================================================================
; CODIGO 0x4517..0x4525  (14 bytes)
; ======================================================================


borra_fichas:		; Las doce fichas, a cero
	ld hl,0dc3ch		;4517   ; la ficha de la nave
	ld de,0dc3dh		;451a   ; la columna de la nave
	ld bc,0018bh		;451d   ; 395 bytes
	ld (hl),000h		;4520   ; 0, en la ficha de la nave
	ldir		;4522   ; copia la ficha de la nave en: la columna de la nave
	ret			;4524   ; fin de borra_fichas

; ----------------------------------------------------------------------
; DATOS restos_borra: Codigo que nadie llama: el mapa de losetas y lo montado,
;   a cero
;   0x4525..0x4540  (27 bytes)
DATA_restos_borra:
	defb 021h,069h,0deh,011h,06ah,0deh,001h,01fh,002h,036h,000h,0edh,0b0h,021h,01fh,0e1h	; 4525  !i..j....6...!..
	defb 011h,020h,0e1h,001h,01fh,002h,036h,000h,0edh,0b0h,0c9h	; 4535  . ....6....

; ======================================================================
; CODIGO 0x4540..0x46a9  (361 bytes)
; ======================================================================


olvida_pantalla:		; El mapa anterior a 0xFF, para que se pinte todo
	ld hl,0de69h		;4540   ; el mapa de losetas de la sala
	ld de,0de6ah		;4543   ; el mapa de losetas de la sala, una despues
	ld bc,0021fh		;4546   ; 543 bytes
	ld (hl),0ffh		;4549   ; 0xFF, en el mapa de losetas de la sala
	ldir		;454b   ; copia el mapa de losetas de la sala en: el mapa de losetas de la sala
	ret			;454d   ; fin de olvida_pantalla
se_posa:		; Si la nave esta justo encima de la base, queda unida
	ld a,(05d58h)		;454e   ; la sala donde esta la base
	ld hl,0e08dh		;4551   ; la sala
	cp (hl)			;4554   ; la sala donde esta la base, contra la sala
	ret nz			;4555   ; sale de se_posa si no es igual (la sala donde esta la base)
	ld iy,0dc3ch		;4556   ; la ficha de la nave
	ld a,(iy+002h)		;455a   ; linea
	add a,(iy+012h)		;455d   ; alto, en lineas
	cp (iy+023h)		;4560   ; linea de la base
	ret nz			;4563   ; sale de se_posa si no es igual (linea de la base)
	ld a,(iy+001h)		;4564   ; columna
	dec a			;4567   ; columna - 1
	cp (iy+022h)		;4568   ; columna de la base
	ret nz			;456b   ; sale de se_posa si no es igual (columna de la base)
	bit 0,(ix+000h)		;456c   ; nave y base unidas?
	call z,se_abre_la_trampilla		;4570   ; al posarse en una sala con trampilla, la pone
	set 0,(iy+000h)		;4573   ; pone la marca: nave y base unidas
	ret			;4577   ; fin de se_posa
mira_base_debajo:		; Mira si la base estorba a la nave
	call a_la_altura_de_la_base		;4578   ; NZ si la nave llega a la altura de la base
	ret z			;457b   ; sale de mira_base_debajo si a_la_altura_de_la_base vuelve con Z
	ld a,(ix+007h)		;457c   ; columna nueva
	cp (ix+028h)		;457f   ; columna nueva de la base
	jp c,base_a_la_derecha_1		;4582   ; si: adelante, a 0x45BB: columna nueva de la base
	jp base_a_la_izquierda_1		;4585   ; adelante, a 0x45D6: columna nueva
a_la_altura_de_la_base:		; NZ si la nave llega a la altura de la base
	bit 7,(ix+021h)		;4588   ; la base esta en esta sala?
	ret z			;458c   ; no: sale de a_la_altura_de_la_base
	ld a,(ix+008h)		;458d   ; linea nueva
	add a,(ix+012h)		;4590   ; alto, en lineas
	inc a			;4593   ; linea nueva + 1
	cp (ix+029h)		;4594   ; linea nueva de la base
	jr c,a_la_altura_de_la_base_1		;4597   ; si: adelante, a 0x459D: A = 0: la nave pasa por encima
	ld a,001h		;4599   ; A = 1: la nave llega a la altura de la base
	or a			;459b   ; sin acarreo; Z si A es cero
	ret			;459c   ; fin de a_la_altura_de_la_base
a_la_altura_de_la_base_1:
	ld a,000h		;459d   ; A = 0: la nave pasa por encima
	or a			;459f   ; sin acarreo; Z si A es cero
	ret			;45a0   ; fin de a_la_altura_de_la_base
a_la_altura_de_la_base_2:		; Lo mismo, contando el borde
	bit 7,(ix+021h)		;45a1   ; la base esta en esta sala?
	ret z			;45a5   ; no: sale de a_la_altura_de_la_base_2
	ld a,(ix+008h)		;45a6   ; linea nueva
	add a,(ix+012h)		;45a9   ; alto, en lineas
	cp (ix+029h)		;45ac   ; linea nueva de la base
	jr c,a_la_altura_de_la_base_1		;45af   ; si: atras, a 0x459D: A = 0: la nave pasa por encima
	jr z,a_la_altura_de_la_base_1		;45b1   ; si: atras, a 0x459D: A = 0: la nave pasa por encima
	ld a,001h		;45b3   ; A = 1: la nave llega a la altura de la base
	or a			;45b5   ; sin acarreo; Z si A es cero
	ret			;45b6   ; fin de a_la_altura_de_la_base_2
base_a_la_derecha:		; NZ si la base corta el paso por la derecha
	call a_la_altura_de_la_base_2		;45b7   ; lo mismo, contando el borde
	ret z			;45ba   ; sale de base_a_la_derecha si a_la_altura_de_la_base_2 vuelve con Z
base_a_la_derecha_1:
	ld a,(ix+028h)		;45bb   ; columna nueva de la base
	sub (ix+007h)		;45be   ; columna nueva
	srl a		;45c1   ; entre 2: columna nueva
	cp (ix+011h)		;45c3   ; ancho, en columnas dobles
	jr c,base_a_la_derecha_2		;45c6   ; si: adelante, a 0x45CE: A = 1: la base corta el paso
	jr z,base_a_la_derecha_2		;45c8   ; si: adelante, a 0x45CE: A = 1: la base corta el paso
	ld a,000h		;45ca   ; A = 0: hay sitio
	or a			;45cc   ; sin acarreo; Z si A es cero
	ret			;45cd   ; fin de base_a_la_derecha
base_a_la_derecha_2:
	ld a,001h		;45ce   ; A = 1: la base corta el paso
	or a			;45d0   ; sin acarreo; Z si A es cero
	ret			;45d1   ; fin de base_a_la_derecha
base_a_la_izquierda:		; NZ si la base corta el paso por la izquierda
	call a_la_altura_de_la_base_2		;45d2   ; lo mismo, contando el borde
	ret z			;45d5   ; sale de base_a_la_izquierda si a_la_altura_de_la_base_2 vuelve con Z
base_a_la_izquierda_1:
	ld a,(ix+007h)		;45d6   ; columna nueva
	sub (ix+028h)		;45d9   ; columna nueva de la base
	srl a		;45dc   ; entre 2: columna nueva de la base
	cp (ix+032h)		;45de   ; ancho de la base
	jr c,base_a_la_izquierda_2		;45e1   ; si: adelante, a 0x45E9: A = 1: la base corta el paso
	jr z,base_a_la_izquierda_2		;45e3   ; si: adelante, a 0x45E9: A = 1: la base corta el paso
	ld a,000h		;45e5   ; A = 0: hay sitio
	or a			;45e7   ; sin acarreo; Z si A es cero
	ret			;45e8   ; fin de base_a_la_izquierda
base_a_la_izquierda_2:
	ld a,001h		;45e9   ; A = 1: la base corta el paso
	or a			;45eb   ; sin acarreo; Z si A es cero
	ret			;45ec   ; fin de base_a_la_izquierda
apunta_base:		; Guarda la sala y el sitio de la base
	push iy		;45ed   ; guarda IY mientras llama a nada_2
	push ix		;45ef   ; guarda IX mientras llama a nada_2
	ld iy,05d58h		;45f1   ; la sala donde esta la base
	ld a,(0e08dh)		;45f5   ; la sala
	ld (iy+000h),a		;45f8   ; guarda sala de la base
	ld a,(ix+026h)		;45fb   ; tipo de la base
	ld (iy+001h),a		;45fe   ; guarda tipo de la base
	ld a,(ix+027h)		;4601   ; postura de la base
	ld (iy+002h),a		;4604   ; guarda postura de la base
	ld a,(ix+028h)		;4607   ; columna nueva de la base
	ld (iy+003h),a		;460a   ; guarda columna de la base
	ld a,(ix+029h)		;460d   ; linea nueva de la base
	ld (iy+004h),a		;4610   ; guarda linea de la base
	ld a,(05d50h)		;4613   ; las decenas del nivel
	ld (iy+005h),a		;4616   ; guarda decenas del nivel de la base
	ld a,(05d51h)		;4619   ; las unidades del nivel
	ld (iy+006h),a		;461c   ; guarda unidades del nivel de la base
	call nada_2		;461f   ; un ret
	pop ix		;4622   ; IX otra vez, como en 0x45EF
	pop iy		;4624   ; IY otra vez, como en 0x45ED
	ret			;4626   ; fin de apunta_base
partida_nueva:		; Base en la sala 1, 5000 de fuerza y nivel 0
	ld ix,05d58h		;4627   ; la sala donde esta la base
	ld (ix+000h),001h		;462b   ; sala de la base: 1
	ld (ix+001h),001h		;462f   ; tipo de la base: 1
	ld (ix+002h),000h		;4633   ; postura de la base, a cero
	ld (ix+003h),01dh		;4637   ; columna de la base: 0x1D
	ld (ix+004h),068h		;463b   ; linea de la base: 0x68
	ld hl,00050h		;463f   ; los bytes 50 y 00: 5000 de fuerza
	ld (0de3ah),hl		;4642   ; guarda la fuerza, en BCD
	ld hl,0de3ch		;4645   ; los puntos, en BCD
	ld bc,00004h		;4648   ; cuantos bytes: 4
	call pon_a_cero		;464b   ; BC bytes a cero desde HL
	ld a,030h		;464e   ; 0x30, para guardarloa en las decenas del nivel
	ld hl,05d50h		;4650   ; las decenas del nivel
	ld (hl),a			;4653   ; lo guarda en las decenas del nivel
	inc hl			;4654   ; HL al byte siguiente de las decenas del nivel
	ld (hl),a			;4655   ; lo guarda en las decenas del nivel
	ret			;4656   ; fin de partida_nueva
borra_sala:		; Quita todas las fichas y los disparos, menos la nave
	ld ix,0dc3ch		;4657   ; la ficha de la nave
	ld a,(0dc3ch)		;465b   ; la ficha de la nave
	push af			;465e   ; guarda A y banderas mientras llama a pinta_fichas
	ld a,(0dc5dh)		;465f   ; la ficha de la base
	push af			;4662   ; guarda A y banderas mientras llama a pinta_fichas
	ld l,(ix+007h)		;4663   ; columna nueva
	ld h,(ix+008h)		;4666   ; linea nueva
	ld e,(ix+028h)		;4669   ; columna nueva de la base
	ld d,(ix+029h)		;466c   ; linea nueva de la base
	exx			;466f   ; cambia al otro juego de registros: 12 vueltas
	ld b,00ch		;4670   ; 12 vueltas
	ld de,00021h		;4672   ; 33: para sumarlo
borra_sala_1:
	bit 7,(ix+000h)		;4675   ; viva?
	jr z,borra_sala_2		;4679   ; si: adelante, a 0x467F: pinta las doce fichas
	set 4,(ix+000h)		;467b   ; pone la marca: para borrar
borra_sala_2:
	add ix,de		;467f   ; IX, 33 mas: a lo que sigue
	djnz borra_sala_1		;4681   ; repite desde 0x4675, 12 vueltas: viva
	call pinta_fichas		;4683   ; pinta las doce fichas
	exx			;4686   ; vuelve a los de antes: la ficha de la nave
	ld ix,0dc3ch		;4687   ; la ficha de la nave
	ld (ix+007h),l		;468b   ; guarda columna nueva
	ld (ix+008h),h		;468e   ; guarda linea nueva
	ld (ix+028h),e		;4691   ; guarda columna nueva de la base
	ld (ix+029h),d		;4694   ; guarda linea nueva de la base
	pop af			;4697   ; A y banderas otra vez: la ficha de la base
	or a			;4698   ; A es cero?
	jr z,borra_sala_3		;4699   ; si: adelante, a 0x46A0: la ficha de la nave
	set 6,a		;469b   ; pone el bit 6 de A
	ld (0dc5dh),a		;469d   ; guarda la ficha de la base
borra_sala_3:
	pop af			;46a0   ; A y banderas otra vez: la ficha de la nave
	set 6,a		;46a1   ; pone el bit 6 de A
	ld (0dc3ch),a		;46a3   ; guarda la ficha de la nave
	jp borra_lasers		;46a6   ; borra de la pantalla los siete disparos

; ----------------------------------------------------------------------
; DATOS restos_repinta: Codigo que nadie llama: borra de la pantalla la nave y
;   la base
;   0x46a9..0x46b8  (15 bytes)
DATA_restos_repinta:
	defb 0ddh,021h,03ch,0dch,0cdh,059h,0b4h,0ddh,021h,05dh,0dch,0cdh,059h,0b4h,0c9h	; 46a9  .!<..Y..!]..Y..

; ======================================================================
; CODIGO 0x46b8..0x4976  (702 bytes)
; ======================================================================


da_puntos:		; Suma los puntos del tipo B
	ld a,b			;46b8   ; tipo para puntos_de_tipo
	call puntos_de_tipo		;46b9   ; BC, los puntos del tipo A
	ld a,(05d49h)		;46bc   ; donde se escriben los puntos, columna
	ld (0e092h),a		;46bf   ; guarda columna donde se escribe
	ld a,(05d48h)		;46c2   ; donde se escriben los puntos
	ld (0e093h),a		;46c5   ; guarda fila donde se escribe
	ld hl,0de3ch		;46c8   ; los puntos, en BCD
	ld a,004h		;46cb   ; cuantos bytes tiene: 4
	call suma_y_escribe		;46cd   ; suma BC a la cifra BCD de HL y la escribe
	ret			;46d0   ; fin de da_puntos
pinta_record:		; Escribe el record
	ld bc,00000h		;46d1   ; lo que se suma, en BCD: 0
	ld a,(05d4ah)		;46d4   ; donde se escribe el record
	ld (0e092h),a		;46d7   ; guarda columna donde se escribe
	ld a,(05d4bh)		;46da   ; donde se escribe el record, fila
	ld (0e093h),a		;46dd   ; guarda fila donde se escribe
	ld hl,0de40h		;46e0   ; el record, en BCD
	ld a,004h		;46e3   ; cuantos bytes tiene: 4
	call suma_y_escribe		;46e5   ; suma BC a la cifra BCD de HL y la escribe
	ret			;46e8   ; fin de pinta_record
gasta_fuerza:		; Con la nave suelta, cada 160 vueltas gasta 4 de fuerza
	ld a,(0de4dh)		;46e9   ; vueltas hasta gastar fuerza
	inc a			;46ec   ; vueltas hasta gastar fuerza + 1
	ld (0de4dh),a		;46ed   ; guarda vueltas hasta gastar fuerza
	cp 0a0h		;46f0   ; vueltas hasta gastar fuerza: 0xA0?
	ret nz			;46f2   ; sale de gasta_fuerza si no es igual
	xor a			;46f3   ; A a cero, para vueltas hasta gastar fuerza
	ld (0de4dh),a		;46f4   ; guarda vueltas hasta gastar fuerza
	ld ix,0dc3ch		;46f7   ; la ficha de la nave
	bit 0,(ix+000h)		;46fb   ; nave y base unidas?
	jr z,gasta_fuerza_1		;46ff   ; si: adelante, a 0x4702: la fuerza, en BCD
	ret			;4701   ; fin de gasta_fuerza
gasta_fuerza_1:
	ld bc,09996h		;4702   ; lo que se suma, en BCD: 0x9996
	ld hl,(0de3ah)		;4705   ; la fuerza, en BCD
	ld a,h			;4708   ; HL es cero? (la fuerza, en BCD)
	or l			;4709   ; cero si los dos bytes de HL lo son
	jp z,muere		;470a   ; si: una vida menos
	ld hl,0de3ah		;470d   ; la fuerza, en BCD
	ld a,(05d4ch)		;4710   ; donde se escribe la fuerza
	ld (0e092h),a		;4713   ; guarda columna donde se escribe
	ld a,(05d4dh)		;4716   ; donde se escribe la fuerza, fila
	ld (0e093h),a		;4719   ; guarda fila donde se escribe
	ld a,002h		;471c   ; cuantos bytes tiene: 2
	jp suma_y_escribe		;471e   ; suma BC a la cifra BCD de HL y la escribe
pinta_nivel:		; Escribe el nivel
	ld hl,05d4eh		;4721   ; el texto del nivel
	call escribe_texto		;4724   ; escribe el texto HL
	ret			;4727   ; fin de pinta_nivel
muere:		; Una vida menos; sin vidas, al titulo
	nop			;4728   ; el truco pone aqui un ret
	ld a,(05d55h)		;4729   ; las decenas de las vidas
	cp 030h		;472c   ; las decenas de las vidas: 0x30?
	jr z,muere_1		;472e   ; si: adelante, a 0x4744: las unidades de las vidas
	ld a,(05d56h)		;4730   ; las unidades de las vidas
	cp 030h		;4733   ; las unidades de las vidas: 0x30?
	jr nz,muere_2		;4735   ; no: adelante, a 0x474C: las unidades de las vidas
	ld a,(05d55h)		;4737   ; las decenas de las vidas
	dec a			;473a   ; las decenas de las vidas - 1
	ld (05d55h),a		;473b   ; guarda las decenas de las vidas
	ld a,039h		;473e   ; un nueve: ha bajado la decena
	add a,001h		;4740   ; un nueve: ha bajado la decena + 1
	jr muere_2		;4742   ; adelante, a 0x474C: las unidades de las vidas
muere_1:
	ld a,(05d56h)		;4744   ; las unidades de las vidas
	cp 031h		;4747   ; las unidades de las vidas: 0x31?
	jp z,a_empezar		;4749   ; si: el titulo y otra partida
muere_2:
	dec a			;474c   ; las unidades de las vidas - 1
	ld (05d56h),a		;474d   ; guarda las unidades de las vidas
	ld hl,05d53h		;4750   ; el texto de las vidas
	call escribe_texto		;4753   ; escribe el texto HL
	call explota_la_nave		;4756   ; la nave revienta, en cuatro posturas
	call vuelve_a_salir		;4759   ; nave y base en la entrada de la ultima zona
	ret			;475c   ; fin de muere
explota_la_nave:		; La nave revienta, en cuatro posturas
	ld hl,0d6d8h		;475d   ; el efecto de reventar
	call pon_efecto		;4760   ; efecto en el canal que este libre
	ld ix,0dc3ch		;4763   ; la ficha de la nave
	ld (ix+00bh),017h		;4767   ; tipo nuevo: 0x17
	ld c,000h		;476b   ; 0, para postura nueva
explota_la_nave_1:
	push bc			;476d   ; guarda BC mientras llama a pinta_fichas y espera_16384
	ld ix,0dc3ch		;476e   ; la ficha de la nave
	ld (ix+00ch),c		;4772   ; guarda postura nueva
	call pinta_fichas		;4775   ; pinta las doce fichas
	call espera_16384		;4778   ; cuenta 16384
	pop bc			;477b   ; BC otra vez: la postura siguiente
	inc c			;477c   ; la postura siguiente
	ld a,c			;477d   ; cuantas van
	cp 004h		;477e   ; 4?
	jr nz,explota_la_nave_1		;4780   ; no: atras, a 0x476D: la ficha de la nave
	ret			;4782   ; fin de explota_la_nave
espera_16384:		; Cuenta 16384
	ld hl,04000h		;4783   ; 16384 vueltas
espera_16384_1:
	dec hl			;4786   ; HL, al byte de antes de un jp a 0x4003, que nadie usa
	ld a,h			;4787   ; queda algo en HL?
	or l			;4788   ; cero si los dos bytes de HL lo son
	jr nz,espera_16384_1		;4789   ; no: atras, a 0x4786
	ret			;478b   ; fin de espera_16384
vuelve_a_salir:		; Nave y base en la entrada de la ultima zona
	call borra_sala		;478c   ; quita todas las fichas y los disparos, menos la nave
	call borra_enemigos		;478f   ; las diez fichas de los demas, a cero
	call busca_entrada		;4792   ; A, la ultima entrada de zona por la que ha pasado la base
	ld (0e08dh),a		;4795   ; guarda la sala
	ld iy,05d58h		;4798   ; la sala donde esta la base
	ld (iy+000h),a		;479c   ; guarda sala de la base
	ld (iy+001h),001h		;479f   ; tipo de la base: 1
	ld (iy+002h),000h		;47a3   ; postura de la base, a cero
	ld (iy+003h),01dh		;47a7   ; columna de la base: 0x1D
	ld (iy+004h),068h		;47ab   ; linea de la base: 0x68
	ld a,(iy+005h)		;47af   ; decenas del nivel de la base
	ld (05d50h),a		;47b2   ; guarda las decenas del nivel
	ld a,(iy+006h)		;47b5   ; unidades del nivel de la base
	ld (05d51h),a		;47b8   ; guarda las unidades del nivel
	ld ix,0dc3ch		;47bb   ; la ficha de la nave
	ld (ix+007h),01eh		;47bf   ; columna nueva: 0x1E
	ld (ix+008h),028h		;47c3   ; linea nueva: 0x28
	ld (ix+001h),01eh		;47c7   ; columna: 0x1E
	ld (ix+002h),028h		;47cb   ; linea: 0x28
	ld (ix+00bh),000h		;47cf   ; tipo nuevo, a cero
	ld (ix+00ch),000h		;47d3   ; postura nueva, a cero
	ld (ix+006h),000h		;47d7   ; postura, a cero
	ld (ix+005h),000h		;47db   ; tipo, a cero
	ld (ix+000h),000h		;47df   ; estado, a cero
	set 7,(ix+000h)		;47e3   ; pone la marca: viva
	set 6,(ix+000h)		;47e7   ; pone la marca: recien puesta
	call olvida_pantalla		;47eb   ; el mapa anterior a 0xFF, para que se pinte todo
	call crea_gente		;47ee   ; crea a los enemigos de la sala
	call monta_decorado		;47f1   ; monta el decorado de la sala con sus piezas
	call pinta_cambios		;47f4   ; pinta las losetas que han cambiado
	ret			;47f7   ; fin de vuelve_a_salir
base_perdida:		; Un laser ha dado a la base: vuelve a la entrada de la zona
	nop			;47f8   ; el truco pone aqui un ret
	call busca_entrada		;47f9   ; A, la ultima entrada de zona por la que ha pasado la base
	ld iy,05d58h		;47fc   ; la sala donde esta la base
	ld (iy+000h),a		;4800   ; guarda sala de la base
	ld (iy+001h),001h		;4803   ; tipo de la base: 1
	ld (iy+002h),000h		;4807   ; postura de la base, a cero
	ld (iy+003h),01dh		;480b   ; columna de la base: 0x1D
	ld (iy+004h),068h		;480f   ; linea de la base: 0x68
	ld hl,0dc5dh		;4813   ; la ficha de la base
	set 4,(hl)		;4816   ; pone: para borrar
	ld hl,0dc3ch		;4818   ; la ficha de la nave
	res 0,(hl)		;481b   ; quita: unida a la base
	call pone_base		;481d   ; crea la base y la hace explotar donde estaba
	ret			;4820   ; fin de base_perdida
pone_base:		; Crea la base y la hace explotar donde estaba
	ld a,017h		;4821   ; tipo: la base reventando
	call busca_hueco		;4823   ; IX, una ficha libre para el tipo A
	ld iy,06905h		;4826   ; la base que revienta
	call ficha_de_sala		;482a   ; llena una ficha con los siete bytes de la sala
	ld a,(0dc64h)		;482d   ; la columna nueva de la base
	ld (ix+007h),a		;4830   ; guarda columna nueva
	ld (ix+001h),a		;4833   ; guarda columna
	ld a,(0dc65h)		;4836   ; la linea nueva de la base
	ld (ix+002h),a		;4839   ; guarda linea
	ld (ix+008h),a		;483c   ; guarda linea nueva
	ld hl,0d6d8h		;483f   ; el efecto de reventar
	call pon_efecto		;4842   ; efecto en el canal que este libre
	ret			;4845   ; fin de pone_base
busca_entrada:		; A, la ultima entrada de zona por la que ha pasado la base
	ld a,045h		;4846   ; la sala 69
	ld hl,0e08dh		;4848   ; la sala
	cp (hl)			;484b   ; la sala 69, contra la sala
	inc a			;484c   ; si es la 69, la entrada es la 70
	ret c			;484d   ; sale de busca_entrada si hay acarreo: si es la 69, la entrada es la 70
	ld a,(05d58h)		;484e   ; la sala donde esta la base
	ld hl,05d27h		;4851   ; las entradas de zona
busca_entrada_1:
	cp (hl)			;4854   ; la sala donde esta la base, contra las entradas de zona
	jr c,busca_entrada_2		;4855   ; si: adelante, a 0x485A
	inc hl			;4857   ; HL al byte siguiente de las entradas de zona
	jr busca_entrada_1		;4858   ; atras, a 0x4854
busca_entrada_2:
	dec hl			;485a   ; HL, al byte de antes de las entradas de zona
	ld a,(hl)			;485b   ; lee las entradas de zona
	ret			;485c   ; fin de busca_entrada
puntos_de_tipo:		; BC, los puntos del tipo A
	and 0feh		;485d   ; A: solo los bits de 0xFE
	ld e,a			;485f   ; dos bytes por tipo: el numero ya viene par
	ld d,000h		;4860   ; D a cero: solo cuenta E
	ld hl,05cefh		;4862   ; los puntos de cada tipo
	add hl,de			;4865   ; los puntos de cada tipo + DE
	ld c,(hl)			;4866   ; C, byte bajo de los puntos de cada tipo
	inc hl			;4867   ; HL al byte siguiente de los puntos de cada tipo
	ld b,(hl)			;4868   ; B, byte alto de los puntos de cada tipo
	ret			;4869   ; fin de puntos_de_tipo
se_abre_la_trampilla:		; Al posarse en una sala con trampilla, la pone
	ld hl,05d33h		;486a   ; las salas con trampilla
	ld c,(hl)			;486d   ; C, de las salas con trampilla
	ld b,000h		;486e   ; 0 vueltas
	inc hl			;4870   ; HL al byte siguiente de las salas con trampilla
	ld a,(0e08dh)		;4871   ; la sala
	cpir		;4874   ; busca la sala en la lista
	jr nz,se_abre_la_trampilla_1		;4876   ; no: adelante, a 0x4880: el efecto de posarse
	call ya_hay_trampilla		;4878   ; Z si la trampilla ya esta puesta
	jr z,se_abre_la_trampilla_1		;487b   ; si: adelante, a 0x4880: el efecto de posarse
	call pone_trampilla		;487d   ; crea la trampilla de la sala
se_abre_la_trampilla_1:
	ld hl,0d7a5h		;4880   ; el efecto de posarse
	jp pon_efecto		;4883   ; efecto en el canal que este libre
ya_hay_trampilla:		; Z si la trampilla ya esta puesta
	push ix		;4886   ; guarda IX: el bucle lo gasta
	push de			;4888   ; guarda DE: el bucle lo gasta
	push bc			;4889   ; guarda BC: el bucle lo gasta
	ld b,00ch		;488a   ; 12 vueltas
	ld de,00021h		;488c   ; 33 bytes por ficha
	ld ix,0dc3ch		;488f   ; la ficha de la nave
ya_hay_trampilla_1:
	bit 7,(ix+000h)		;4893   ; viva?
	jr z,ya_hay_trampilla_2		;4897   ; si: adelante, a 0x48A0: A = 1: no hay trampilla
	ld a,(ix+005h)		;4899   ; tipo
	cp 015h		;489c   ; tipo: montacargas o trampilla?
	jr z,ya_hay_trampilla_3		;489e   ; si: adelante, a 0x48A7
ya_hay_trampilla_2:
	add ix,de		;48a0   ; IX + DE
	djnz ya_hay_trampilla_1		;48a2   ; repite desde 0x4893, 12 vueltas: viva
	ld a,001h		;48a4   ; A = 1: no hay trampilla
	or a			;48a6   ; A = 1: no hay trampilla: es cero?
ya_hay_trampilla_3:
	pop bc			;48a7   ; BC otra vez, como en 0x4889
	pop de			;48a8   ; DE otra vez, como en 0x4888
	pop ix		;48a9   ; IX otra vez, como en 0x4886
	ret			;48ab   ; fin de ya_hay_trampilla
pone_trampilla:		; Crea la trampilla de la sala
	push ix		;48ac   ; guarda IX mientras llama a busca_hueco y abre_hueco
	push iy		;48ae   ; guarda IY mientras llama a busca_hueco y abre_hueco
	ld a,015h		;48b0   ; tipo: montacargas o trampilla
	call busca_hueco		;48b2   ; IX, una ficha libre para el tipo A
	ld a,(0e08dh)		;48b5   ; la sala
	add a,a			;48b8   ; x 2: la sala
	ld l,a			;48b9   ; la sala + la sala, a L
	ld h,000h		;48ba   ; H a cero: solo cuenta L
	ld de,05c27h		;48bc   ; las fichas de las 91 salas
	add hl,de			;48bf   ; HL + las fichas de las 91 salas
	ld e,(hl)			;48c0   ; E, byte bajo de la direccion leida
	inc hl			;48c1   ; HL al byte siguiente, que es el que toca
	ld d,(hl)			;48c2   ; D, byte alto de la direccion leida
	ex de,hl			;48c3   ; HL pasa a DE, y al reves
	ld de,00005h		;48c4   ; 5: para sumarlo
	add hl,de			;48c7   ; HL + 5: para sumarlo
	push hl			;48c8   ; HL pasa a IY
	pop iy		;48c9   ; y ya esta en IY
	call abre_hueco		;48cb   ; marca como suelo las cinco losetas de la trampilla
	call ficha_de_sala		;48ce   ; llena una ficha con los siete bytes de la sala
	pop iy		;48d1   ; IY otra vez, como en 0x48AE
	pop ix		;48d3   ; IX otra vez, como en 0x48AC
	ret			;48d5   ; fin de pone_trampilla
abre_hueco:		; Marca como suelo las cinco losetas de la trampilla
	ld hl,0e049h		;48d6   ; la fila 15 del mapa
	ld e,(iy+003h)		;48d9   ; columna
	srl e		;48dc   ; columna: entre 2
	ld d,000h		;48de   ; D a cero: solo cuenta E
	add hl,de			;48e0   ; la fila 15 del mapa + DE
	ld e,l			;48e1   ; la fila 15 del mapa, byte bajo, a E
	ld d,h			;48e2   ; la fila 15 del mapa, byte alto, a D
	inc de			;48e3   ; DE al byte siguiente, para la proxima
	ld bc,00004h		;48e4   ; 4 bytes
	ld (hl),0f5h		;48e7   ; 0xF5, en la fila 15 del mapa
	ldir		;48e9   ; copia la fila 15 del mapa
	ret			;48eb   ; fin de abre_hueco
suena_despegue:		; El sonido de separarse
	ld hl,0d7b1h		;48ec   ; el efecto de separarse
	jp pon_efecto		;48ef   ; efecto en el canal que este libre
en_la_trampilla:		; NZ si la base esta sobre la trampilla de la sala
	ld a,(0e08dh)		;48f2   ; la sala
	ld hl,05d33h		;48f5   ; las salas con trampilla
	ld c,(hl)			;48f8   ; C, de las salas con trampilla
	inc hl			;48f9   ; HL al byte siguiente de las salas con trampilla
	ld b,000h		;48fa   ; BC, cuantas salas hay en la lista
	cpir		;48fc   ; busca la sala en la lista
	jr nz,en_la_trampilla_1		;48fe   ; no: adelante, a 0x4923
	ld l,a			;4900   ; la sala, a L
	ld h,000h		;4901   ; H a cero, para multiplicar solo L
	add hl,hl			;4903   ; x 2: busca la sala en la lista
	ld de,05c27h		;4904   ; las fichas de las 91 salas
	add hl,de			;4907   ; HL + las fichas de las 91 salas
	ld e,(hl)			;4908   ; E, byte bajo de la direccion leida
	inc hl			;4909   ; HL al byte siguiente, que es el que toca
	ld d,(hl)			;490a   ; D, byte alto: la columna de la base
	ld hl,00008h		;490b   ; 8: a lo que se suma
	add hl,de			;490e   ; 8: a lo que se suma + DE
	ld b,(hl)			;490f   ; B, de 8: a lo que se suma
	ld a,(0dc5eh)		;4910   ; la columna de la base
	add a,00ah		;4913   ; la columna de la base + 0x0A
	cp b			;4915   ; la columna de la base, contra 8: a lo que se suma
	jr c,en_la_trampilla_1		;4916   ; si: adelante, a 0x4923
	ld a,b			;4918   ; 8: a lo que se suma, a A
	add a,00ah		;4919   ; 8: a lo que se suma + 0x0A
	ld b,a			;491b   ; 8: a lo que se suma, a B
	ld a,(0dc5eh)		;491c   ; la columna de la base
	cp b			;491f   ; la columna de la base, contra 8: a lo que se suma
	jr nc,en_la_trampilla_1		;4920   ; no: adelante, a 0x4923
	ret			;4922   ; fin de en_la_trampilla
en_la_trampilla_1:
	xor a			;4923   ; A a cero y Z
	ret			;4924   ; sale con A a cero y Z de en_la_trampilla
final:		; El mensaje a la nave Explorer, que corre por la pantalla
	ld hl,0ce5ch		;4925   ; la musica, canal A
	ld de,0d5fdh		;4928   ; la musica, canal B
	ld bc,0cecbh		;492b   ; la musica, canal C
	call pon_musica		;492e   ; HL, DE y BC, las tres partituras
	xor a			;4931   ; A a cero, para un dato que solo se borra
	ld (0ddffh),a		;4932   ; guarda un dato que solo se borra
	ld (0de00h),a		;4935   ; guarda cuantas veces ha pasado el mensaje
	call borra_dos_tercios		;4938   ; borra la banda del mensaje
	call pinta_fichas		;493b   ; pinta las doce fichas
final_1:
	ld hl,0d92bh		;493e   ; el mensaje final
	ld (0ddfdh),hl		;4941   ; guarda por donde va el mensaje final
final_2:
	call nada_3		;4944   ; un ret
	ld hl,0e127h		;4947   ; la banda del mensaje, una letra mas a la derecha
	ld de,0e11fh		;494a   ; el mapa anterior, y el sitio donde se montan las figuras
	ld bc,00100h		;494d   ; 256 bytes
	ldir		;4950   ; copia la banda del mensaje en: el mapa anterior
	ld hl,0e227h		;4952   ; los colores de la banda del mensaje
	ld de,0e21fh		;4955   ; los colores de lo que se monta
	ld bc,00100h		;4958   ; 256 bytes
	ldir		;495b   ; copia los colores de la banda del mensaje en: los colores de lo que se monta
	ld hl,(0ddfdh)		;495d   ; por donde va el mensaje final
	ld a,(hl)			;4960   ; lee por donde va el mensaje final
	cp 02fh		;4961   ; por donde va el mensaje final: 0x2F?
	jp z,final_3		;4963   ; si: adelante, a 0x4977: el record y vuelve al titulo
	or a			;4966   ; por donde va el mensaje final: es cero?
	jr z,final_1		;4967   ; si: atras, a 0x493E: el mensaje final
	inc hl			;4969   ; HL al byte siguiente de por donde va el mensaje final
	ld (0ddfdh),hl		;496a   ; guarda por donde va el mensaje final
	ld b,026h		;496d   ; corre_mensaje no lo mira
	ld c,016h		;496f   ; corre_mensaje tampoco lo mira
	call corre_mensaje		;4971   ; mete la letra A por la derecha y corre el texto
	jr final_2		;4974   ; atras, a 0x4944: un ret

; ----------------------------------------------------------------------
; DATOS suelto: Un ret que nadie ejecuta
;   0x4976..0x4977  (1 bytes)
DATA_suelto:
	defb 0c9h	; 4976

; ======================================================================
; CODIGO 0x4977..0x497a  (3 bytes)
; ======================================================================


final_3:
	jp acaba_partida		;4977   ; guarda el record y vuelve al titulo

; ----------------------------------------------------------------------
; DATOS restos_final: Codigo que nadie llama: el mensaje final se repetia y a
;   la segunda acababa
;   0x497a..0x498a  (16 bytes)
DATA_restos_final:
	defb 03ah,000h,0deh,0feh,001h,0cah,0b0h,040h,03ch,032h,000h,0deh,023h,07eh,018h,0dch	; 497a  :......@<2..#~..

; ======================================================================
; CODIGO 0x498a..0x4a30  (166 bytes)
; ======================================================================


borra_dos_tercios:		; Borra la banda del mensaje
	xor a			;498a   ; A a cero, para BC bytes de VRAM con A
	ld hl,01100h		;498b   ; direccion de la VRAM: 0x1100
	ld bc,00700h		;498e   ; cuantos bytes: 0x0700
	call llena_vram_a		;4991   ; BC bytes de VRAM con A
	xor a			;4994   ; A a cero, para BC bytes de VRAM con A
	ld hl,03100h		;4995   ; direccion de la VRAM: 0x3100
	ld bc,00700h		;4998   ; cuantos bytes: 0x0700
	call llena_vram_a		;499b   ; BC bytes de VRAM con A
	ld hl,0e11fh		;499e   ; el mapa anterior, y el sitio donde se montan las figuras
	ld de,0e120h		;49a1   ; el sitio donde se montan las figuras, una despues
	ld bc,00200h		;49a4   ; 512 bytes
	ld (hl),000h		;49a7   ; 0, en el mapa anterior
	ldir		;49a9   ; copia el mapa anterior en: el sitio donde se montan las figuras
	ret			;49ab   ; fin de borra_dos_tercios
corre_mensaje:		; Mete la letra A por la derecha y corre el texto
	cp 020h		;49ac   ; 0x20?
	jr nz,corre_mensaje_1		;49ae   ; no: adelante, a 0x49B2: que letra es
	ld a,040h		;49b0   ; el sitio del espacio en el juego de letras
corre_mensaje_1:
	sub 030h		;49b2   ; el sitio del espacio en el juego de letras - 0x30
	ld l,a			;49b4   ; que letra es
	ld h,000h		;49b5   ; H a cero, para multiplicar solo L
	add hl,hl			;49b7   ; HL x 2, y quedan 2
	add hl,hl			;49b8   ; x 8: que letra es
	add hl,hl			;49b9   ; x 8: que letra es
	ld bc,0c4e2h		;49ba   ; su dibujo
	add hl,bc			;49bd   ; HL + los dibujos de las letras
	ld bc,00008h		;49be   ; 8 bytes
	ld de,0e217h		;49c1   ; la ultima columna de la banda
	push hl			;49c4   ; guarda HL: el bucle lo gasta
	ldir		;49c5   ; copia BC bytes de HL a DE en: la ultima columna de la banda
	pop hl			;49c7   ; HL otra vez: los colores de la ultima columna
	ld bc,00160h		;49c8   ; 352: para sumarlo
	add hl,bc			;49cb   ; HL + 352: para sumarlo
	ld bc,00008h		;49cc   ; 8 bytes
	ld de,0e317h		;49cf   ; los colores de la ultima columna
	ldir		;49d2   ; copia BC bytes de HL a DE en: los colores de la ultima columna
	ld hl,0e11fh		;49d4   ; el mapa anterior, y el sitio donde se montan las figuras
	ld de,01600h		;49d7   ; direccion de la VRAM: 0x1600
	ld bc,00100h		;49da   ; cuantos bytes: 0x0100
	halt			;49dd   ; espera al cuadro siguiente
	halt			;49de   ; otro cuadro
	halt			;49df   ; otro mas
	halt			;49e0   ; cuatro
	halt			;49e1   ; cinco
	halt			;49e2   ; seis cuadros por letra
	call vuelca		;49e3   ; BC bytes de HL a la VRAM
	ld hl,0e21fh		;49e6   ; los colores de lo que se monta
	ld de,01600h		;49e9   ; direccion de la VRAM: 0x1600
	set 5,d		;49ec   ; pone el bit 5 de direccion de la VRAM: 0x1600, byte alto
	ld bc,00100h		;49ee   ; cuantos bytes: 0x0100
	call vuelca		;49f1   ; BC bytes de HL a la VRAM
	ret			;49f4   ; fin de corre_mensaje
demo:		; En la demostracion, el mando sale de una grabacion
	ld a,(0ddf6h)		;49f5   ; 1, es la demostracion
	or a			;49f8   ; 1, es la demostracion: es cero?
	ret z			;49f9   ; sale de demo si es cero: 1, es la demostracion
	ld a,008h		;49fa   ; fila del teclado: 8
	ld e,0ffh		;49fc   ; bit de la tecla: 0xFF
	call mira_tecla		;49fe   ; fila A del teclado, teclas E
	jr z,graba_demo		;4a01   ; si: lee de la grabacion cuanto dura cada mando
	xor a			;4a03   ; A a cero, para el mando
	set 5,a		;4a04   ; pone el bit 5 de A
	ld (0de51h),a		;4a06   ; guarda el mando
	ret			;4a09   ; fin de demo
graba_demo:		; Lee de la grabacion cuanto dura cada mando
	ld a,(0ddf7h)		;4a0a   ; cuanto queda de este mando grabado
	or a			;4a0d   ; cuanto queda de este mando grabado: es cero?
	jr z,graba_demo_1		;4a0e   ; si: adelante, a 0x4A1B: por donde va la grabacion
	dec a			;4a10   ; cuanto queda de este mando grabado - 1
	ld (0ddf7h),a		;4a11   ; guarda cuanto queda de este mando grabado
	ld a,(0ddf8h)		;4a14   ; el mando grabado
	ld (0de51h),a		;4a17   ; guarda el mando
	ret			;4a1a   ; fin de graba_demo
graba_demo_1:
	ld hl,(0ddf9h)		;4a1b   ; por donde va la grabacion
	ld a,(hl)			;4a1e   ; lee por donde va la grabacion
	dec a			;4a1f   ; por donde va la grabacion - 1
	ld (0ddf7h),a		;4a20   ; guarda cuanto queda de este mando grabado
	inc hl			;4a23   ; HL al byte siguiente de por donde va la grabacion
	ld a,(hl)			;4a24   ; lee por donde va la grabacion
	ld (0ddf8h),a		;4a25   ; guarda el mando grabado
	inc hl			;4a28   ; HL al byte siguiente de por donde va la grabacion
	ld (0ddf9h),hl		;4a29   ; guarda por donde va la grabacion
	ld (0de51h),a		;4a2c   ; guarda el mando
	ret			;4a2f   ; fin de graba_demo

; ----------------------------------------------------------------------
; DATOS restos_grabador: Codigo que nadie llama: grababa la demostracion
;   mientras se jugaba
;   0x4a30..0x4a5b  (43 bytes)
DATA_restos_grabador:
	defb 03ah,051h,0deh,021h,0f8h,0ddh,0beh,028h,022h,02ah,0f9h,0ddh,023h,023h,022h,0f9h	; 4a30  :Q.!...("*..##".
	defb 0ddh,011h,06ah,04ah,0b7h,0edh,052h,07ch,0feh,008h,020h,000h,03eh,001h,02ah,0f9h	; 4a40  ..jJ..R|.. .>.*.
	defb 0ddh,077h,03ah,051h,0deh,023h,032h,0f8h,0ddh,077h,0c9h	; 4a50  .w:Q.#2..w.

; ----------------------------------------------------------------------
; DATOS restos_grabador_2: Sigue: al cambiar el mando apunta el nuevo
;   0x4a5b..0x4a6a  (15 bytes)
DATA_restos_grabador_2:
	defb 02ah,0f9h,0ddh,07eh,03ch,0b7h,028h,0d6h,077h,023h,03ah,0f8h,0ddh,077h,0c9h	; 4a5b  *..~<.(.w#:..w.

; ----------------------------------------------------------------------
; DATOS demostracion: La demostracion: cuanto dura cada mando, y cual es
;   0x4a6a..0x526c  (2050 bytes)
DATA_demostracion:
	defb 0a6h,000h,010h,000h,02ah,002h,002h,000h,011h,008h,01eh,000h,008h,008h,007h,000h	; 4a6a  ....*...........
	defb 007h,001h,001h,011h,005h,010h,00eh,000h,005h,001h,002h,011h,007h,010h,00ch,000h	; 4a7a  ................
	defb 005h,001h,005h,011h,008h,010h,006h,000h,01ah,002h,001h,00ah,034h,008h,006h,000h	; 4a8a  ............4...
	defb 007h,001h,002h,000h,008h,010h,002h,000h,00ah,002h,01dh,008h,008h,004h,012h,001h	; 4a9a  ................
	defb 003h,011h,005h,010h,008h,000h,009h,001h,00ah,009h,009h,001h,003h,011h,007h,010h	; 4aaa  ................
	defb 004h,000h,01dh,002h,008h,000h,00fh,004h,003h,000h,025h,008h,014h,000h,014h,008h	; 4aba  ..........%.....
	defb 008h,004h,001h,000h,01ah,001h,006h,011h,005h,001h,003h,000h,015h,002h,002h,000h	; 4aca  ................
	defb 00dh,004h,001h,001h,005h,009h,009h,008h,002h,009h,00eh,001h,003h,009h,045h,001h	; 4ada  ..............E.
	defb 003h,009h,010h,001h,004h,009h,013h,001h,003h,009h,007h,001h,001h,009h,012h,008h	; 4aea  ................
	defb 001h,000h,008h,004h,001h,005h,011h,001h,008h,011h,002h,010h,009h,000h,009h,001h	; 4afa  ................
	defb 004h,011h,005h,010h,010h,000h,009h,010h,026h,000h,00bh,008h,006h,009h,006h,001h	; 4b0a  ........&.......
	defb 001h,000h,00ah,010h,015h,000h,008h,010h,03ah,000h,009h,010h,00bh,000h,00bh,008h	; 4b1a  ........:.......
	defb 014h,009h,00ah,008h,011h,009h,015h,008h,006h,004h,00ah,000h,005h,010h,003h,000h	; 4b2a  ................
	defb 008h,004h,002h,00ch,003h,008h,005h,009h,002h,001h,002h,011h,014h,010h,00bh,012h	; 4b3a  ................
	defb 014h,010h,008h,011h,026h,000h,006h,010h,003h,000h,007h,001h,003h,000h,009h,010h	; 4b4a  ....&...........
	defb 00dh,000h,011h,001h,001h,011h,009h,010h,012h,000h,012h,001h,001h,000h,00bh,010h	; 4b5a  ................
	defb 008h,000h,025h,008h,005h,009h,02ch,008h,00ah,000h,00ah,004h,02bh,002h,008h,00ah	; 4b6a  ..%...,.....+...
	defb 009h,008h,004h,004h,001h,006h,017h,002h,005h,006h,00dh,000h,009h,010h,005h,000h	; 4b7a  ................
	defb 004h,001h,005h,000h,008h,010h,011h,000h,00dh,004h,001h,005h,00ch,001h,004h,000h	; 4b8a  ................
	defb 009h,010h,020h,000h,016h,004h,00eh,005h,003h,001h,002h,000h,007h,010h,00dh,000h	; 4b9a  .. .............
	defb 007h,010h,00fh,000h,00dh,001h,007h,000h,00ah,010h,015h,000h,02ah,004h,010h,000h	; 4baa  ............*...
	defb 00ah,004h,017h,000h,006h,004h,004h,000h,007h,001h,004h,000h,006h,010h,00dh,000h	; 4bba  ................
	defb 005h,001h,001h,000h,005h,010h,00ah,000h,00eh,008h,001h,00ch,007h,004h,003h,000h	; 4bca  ................
	defb 01dh,001h,001h,000h,009h,010h,01fh,000h,018h,010h,011h,000h,02ch,004h,009h,005h	; 4bda  ............,...
	defb 004h,001h,001h,000h,007h,010h,019h,000h,005h,010h,001h,000h,01bh,004h,018h,001h	; 4bea  ................
	defb 006h,010h,002h,000h,014h,004h,004h,000h,00eh,002h,013h,008h,011h,000h,009h,010h	; 4bfa  ................
	defb 001h,000h,025h,008h,00eh,001h,006h,010h,00ah,000h,011h,001h,001h,000h,007h,010h	; 4c0a  ..%.............
	defb 00ch,000h,008h,010h,00fh,000h,00eh,002h,00ah,000h,01ch,001h,002h,000h,006h,010h	; 4c1a  ................
	defb 002h,012h,027h,002h,002h,000h,035h,008h,015h,001h,001h,000h,006h,010h,00dh,000h	; 4c2a  ..'...5.........
	defb 008h,010h,00ch,000h,008h,010h,008h,000h,00fh,002h,001h,00ah,034h,008h,002h,000h	; 4c3a  ............4...
	defb 016h,001h,008h,010h,00eh,000h,009h,010h,016h,000h,009h,002h,004h,000h,00ah,010h	; 4c4a  ................
	defb 006h,000h,005h,008h,009h,000h,00eh,001h,001h,000h,008h,010h,001h,000h,01fh,002h	; 4c5a  ................
	defb 002h,00ah,02ah,008h,03ah,004h,001h,00dh,004h,009h,008h,008h,00bh,009h,02ah,008h	; 4c6a  ..*.:.........*.
	defb 008h,004h,003h,000h,02ch,002h,001h,000h,009h,010h,003h,000h,003h,001h,008h,000h	; 4c7a  ....,...........
	defb 007h,010h,005h,000h,003h,001h,003h,000h,004h,001h,004h,000h,008h,010h,017h,000h	; 4c8a  ................
	defb 005h,001h,003h,000h,006h,010h,006h,000h,010h,004h,001h,000h,008h,001h,002h,000h	; 4c9a  ................
	defb 008h,010h,00eh,000h,005h,004h,002h,005h,012h,001h,027h,000h,008h,001h,037h,000h	; 4caa  ..........'...7.
	defb 00ah,001h,014h,000h,003h,001h,00fh,000h,005h,001h,00eh,000h,006h,001h,068h,000h	; 4cba  ..............h.
	defb 00bh,004h,005h,000h,006h,009h,00fh,008h,001h,00ch,007h,004h,002h,005h,021h,001h	; 4cca  ..............!.
	defb 00bh,010h,00fh,000h,00ch,001h,001h,000h,00bh,010h,01eh,000h,010h,002h,008h,000h	; 4cda  ................
	defb 011h,004h,014h,000h,008h,004h,007h,000h,013h,001h,004h,005h,001h,004h,004h,000h	; 4cea  ................
	defb 008h,010h,00bh,000h,008h,010h,008h,001h,004h,000h,006h,010h,028h,000h,027h,004h	; 4cfa  ............(.'.
	defb 00eh,000h,005h,004h,010h,000h,007h,004h,007h,000h,008h,001h,01eh,000h,00bh,008h	; 4d0a  ................
	defb 00eh,000h,018h,001h,002h,011h,005h,010h,00fh,000h,007h,010h,00ah,000h,007h,010h	; 4d1a  ................
	defb 00ch,000h,018h,008h,04ah,000h,039h,001h,006h,009h,007h,005h,00dh,001h,006h,011h	; 4d2a  ....J.9.........
	defb 00fh,001h,006h,009h,01fh,001h,006h,011h,00bh,001h,006h,011h,00fh,001h,02ch,000h	; 4d3a  ..............,.
	defb 006h,010h,01bh,000h,007h,010h,01ah,000h,007h,010h,013h,000h,007h,010h,004h,000h	; 4d4a  ................
	defb 00ah,001h,00bh,009h,008h,008h,015h,000h,01ch,002h,00fh,000h,002h,008h,016h,000h	; 4d5a  ................
	defb 039h,004h,00fh,000h,010h,001h,003h,011h,004h,010h,00ah,000h,007h,001h,002h,011h	; 4d6a  9...............
	defb 005h,010h,009h,000h,018h,002h,017h,000h,009h,010h,015h,000h,034h,004h,016h,000h	; 4d7a  ............4...
	defb 00ah,001h,003h,011h,003h,010h,005h,000h,006h,001h,006h,010h,029h,000h,00ah,010h	; 4d8a  ............)...
	defb 016h,000h,033h,004h,029h,000h,001h,004h,00dh,000h,007h,001h,00ah,000h,005h,001h	; 4d9a  ..3.)...........
	defb 003h,011h,007h,010h,007h,000h,003h,001h,003h,011h,005h,010h,007h,000h,00dh,001h	; 4daa  ................
	defb 002h,011h,005h,010h,00fh,000h,004h,001h,002h,011h,004h,010h,004h,000h,018h,002h	; 4dba  ................
	defb 001h,000h,00ah,010h,009h,000h,008h,001h,001h,000h,009h,010h,003h,000h,014h,002h	; 4dca  ................
	defb 001h,006h,033h,004h,00fh,000h,00bh,001h,003h,011h,004h,010h,009h,000h,010h,002h	; 4dda  ..3.............
	defb 002h,000h,019h,004h,02ah,000h,01ah,004h,00ah,000h,007h,010h,00eh,000h,001h,004h	; 4dea  ....*...........
	defb 00eh,000h,004h,010h,008h,000h,009h,001h,001h,000h,006h,010h,00dh,000h,009h,010h	; 4dfa  ................
	defb 004h,000h,00ah,001h,007h,000h,00bh,010h,001h,000h,00dh,002h,002h,006h,02dh,004h	; 4e0a  ..............-.
	defb 038h,008h,007h,010h,00dh,000h,00ch,001h,004h,010h,009h,000h,00fh,001h,006h,010h	; 4e1a  8...............
	defb 003h,000h,01ch,002h,012h,000h,011h,008h,01ah,001h,001h,000h,005h,010h,002h,012h	; 4e2a  ................
	defb 013h,002h,005h,000h,00ah,008h,004h,000h,00bh,008h,004h,009h,003h,00dh,005h,005h	; 4e3a  ................
	defb 004h,001h,003h,011h,008h,010h,004h,000h,002h,002h,004h,006h,013h,004h,00ah,000h	; 4e4a  ................
	defb 006h,004h,002h,000h,008h,008h,004h,000h,007h,010h,008h,000h,00ch,008h,002h,000h	; 4e5a  ................
	defb 01eh,001h,002h,011h,003h,010h,001h,012h,003h,002h,009h,000h,014h,002h,004h,000h	; 4e6a  ................
	defb 017h,001h,001h,011h,001h,010h,005h,012h,00ah,002h,001h,012h,007h,010h,00ah,000h	; 4e7a  ................
	defb 00ah,002h,020h,008h,005h,009h,015h,008h,002h,00ch,005h,004h,002h,005h,015h,001h	; 4e8a  .. .............
	defb 008h,010h,00fh,000h,007h,001h,003h,005h,006h,004h,00eh,000h,007h,001h,00bh,009h	; 4e9a  ................
	defb 021h,001h,001h,000h,008h,010h,003h,000h,015h,008h,001h,00ch,009h,004h,00ah,001h	; 4eaa  !...............
	defb 003h,011h,00ah,010h,00ch,000h,015h,001h,003h,005h,00bh,004h,014h,000h,00bh,008h	; 4eba  ................
	defb 005h,009h,008h,001h,00bh,005h,039h,001h,013h,000h,001h,001h,00dh,011h,007h,001h	; 4eca  ......9.........
	defb 00ah,000h,002h,010h,009h,011h,006h,001h,015h,000h,012h,001h,008h,011h,005h,000h	; 4eda  ................
	defb 012h,004h,001h,005h,014h,001h,001h,011h,00ah,010h,013h,000h,023h,002h,005h,000h	; 4eea  ............#...
	defb 019h,008h,009h,001h,001h,011h,005h,010h,005h,000h,013h,002h,041h,000h,001h,008h	; 4efa  ............A...
	defb 005h,000h,015h,008h,01fh,001h,008h,011h,00ah,001h,004h,000h,020h,002h,024h,008h	; 4f0a  ............ .$.
	defb 006h,009h,014h,008h,001h,00ch,003h,00dh,005h,005h,00bh,001h,004h,011h,008h,010h	; 4f1a  ................
	defb 005h,000h,00bh,004h,003h,001h,010h,009h,01ch,001h,002h,000h,00dh,004h,004h,000h	; 4f2a  ................
	defb 00ch,008h,00ah,000h,021h,001h,008h,000h,00bh,004h,005h,000h,009h,008h,00bh,000h	; 4f3a  ....!...........
	defb 01dh,001h,001h,009h,003h,008h,007h,000h,00bh,001h,008h,011h,009h,001h,006h,000h	; 4f4a  ................
	defb 00bh,008h,001h,000h,006h,004h,004h,005h,003h,011h,00ah,010h,049h,000h,002h,010h	; 4f5a  ............I...
	defb 006h,011h,00fh,001h,011h,000h,016h,001h,016h,009h,003h,000h,00ah,010h,00ah,000h	; 4f6a  ................
	defb 009h,010h,00eh,000h,001h,001h,003h,011h,008h,001h,002h,011h,007h,010h,017h,000h	; 4f7a  ................
	defb 016h,008h,005h,009h,034h,001h,00bh,011h,092h,001h,001h,000h,003h,008h,01ch,000h	; 4f8a  ....4...........
	defb 019h,008h,00eh,000h,013h,008h,005h,009h,00bh,001h,006h,011h,00dh,001h,006h,011h	; 4f9a  ................
	defb 014h,001h,006h,000h,02bh,008h,005h,018h,021h,008h,00fh,009h,028h,008h,001h,000h	; 4faa  ....+...!...(...
	defb 008h,004h,009h,000h,02bh,002h,004h,000h,00ch,010h,008h,000h,007h,010h,01dh,000h	; 4fba  ....+...........
	defb 007h,010h,003h,000h,00eh,001h,003h,000h,008h,010h,010h,000h,009h,010h,009h,000h	; 4fca  ................
	defb 00ch,004h,009h,006h,01dh,004h,014h,000h,030h,004h,002h,00ch,007h,008h,002h,000h	; 4fda  ........0.......
	defb 006h,001h,003h,000h,004h,010h,003h,000h,01eh,008h,001h,00ch,007h,004h,001h,005h	; 4fea  ................
	defb 024h,001h,008h,011h,004h,001h,003h,000h,009h,011h,00fh,001h,001h,005h,00dh,004h	; 4ffa  $...............
	defb 006h,008h,002h,009h,002h,008h,007h,000h,00ch,010h,017h,000h,00ah,010h,04dh,000h	; 500a  ..............M.
	defb 01dh,004h,013h,000h,00bh,001h,009h,010h,00ch,000h,00ah,010h,013h,000h,034h,004h	; 501a  ..............4.
	defb 01eh,000h,017h,004h,002h,005h,00ch,001h,001h,000h,007h,010h,006h,000h,001h,004h	; 502a  ................
	defb 00bh,000h,00eh,004h,00dh,008h,00ah,000h,00ah,001h,004h,000h,007h,010h,006h,000h	; 503a  ................
	defb 00ch,001h,004h,000h,007h,001h,003h,011h,00bh,010h,002h,000h,015h,008h,001h,00ch	; 504a  ................
	defb 00dh,004h,006h,000h,014h,010h,029h,000h,021h,004h,012h,000h,01fh,001h,001h,000h	; 505a  ......).!.......
	defb 00dh,010h,00ah,000h,009h,010h,011h,000h,008h,010h,019h,000h,007h,010h,011h,000h	; 506a  ................
	defb 009h,010h,004h,000h,016h,004h,00dh,005h,00bh,004h,009h,000h,00bh,002h,001h,000h	; 507a  ................
	defb 037h,008h,001h,000h,00bh,001h,00fh,000h,00ah,001h,001h,011h,006h,010h,005h,000h	; 508a  7...............
	defb 010h,002h,005h,000h,007h,010h,005h,000h,00dh,001h,008h,010h,002h,000h,019h,002h	; 509a  ................
	defb 001h,000h,035h,008h,013h,000h,00dh,001h,005h,000h,007h,010h,00bh,000h,007h,010h	; 50aa  ..5.............
	defb 00eh,000h,00ch,002h,001h,00ah,034h,008h,004h,000h,00bh,001h,003h,000h,005h,010h	; 50ba  ......4.........
	defb 009h,000h,003h,001h,008h,000h,010h,001h,00bh,000h,016h,002h,00ah,000h,017h,008h	; 50ca  ................
	defb 01ch,001h,004h,011h,002h,010h,004h,000h,020h,002h,004h,000h,00fh,008h,001h,000h	; 50da  ........ .......
	defb 009h,004h,001h,005h,023h,001h,00ch,011h,003h,001h,008h,005h,00dh,001h,00ch,011h	; 50ea  ....#...........
	defb 011h,001h,00bh,011h,00fh,001h,009h,011h,011h,001h,006h,000h,023h,002h,002h,00ah	; 50fa  ............#...
	defb 007h,008h,007h,009h,030h,000h,00fh,004h,002h,000h,020h,008h,00fh,001h,001h,000h	; 510a  ....0..... .....
	defb 005h,010h,00eh,000h,005h,010h,005h,000h,014h,002h,001h,00ah,02eh,008h,023h,000h	; 511a  ..............#.
	defb 008h,004h,005h,000h,003h,001h,005h,011h,00dh,010h,007h,011h,00eh,010h,002h,012h	; 512a  ................
	defb 00eh,002h,005h,000h,00ah,008h,039h,004h,004h,000h,006h,010h,007h,000h,00fh,004h	; 513a  ......9.........
	defb 003h,000h,008h,001h,005h,010h,004h,000h,00bh,002h,001h,006h,02eh,004h,002h,001h	; 514a  ................
	defb 004h,009h,00ah,008h,002h,009h,005h,019h,001h,009h,007h,000h,00ah,008h,004h,000h	; 515a  ................
	defb 007h,001h,001h,000h,006h,010h,004h,000h,022h,008h,00bh,009h,02dh,008h,008h,004h	; 516a  ........"...-...
	defb 006h,000h,02dh,002h,001h,000h,007h,010h,003h,000h,004h,001h,002h,000h,006h,010h	; 517a  ..-.............
	defb 01eh,000h,00ah,010h,006h,000h,00bh,001h,004h,000h,009h,010h,026h,000h,002h,001h	; 518a  ............&...
	defb 004h,011h,003h,010h,00dh,000h,00eh,004h,002h,005h,012h,001h,004h,000h,009h,010h	; 519a  ................
	defb 00bh,000h,015h,002h,008h,000h,023h,004h,004h,008h,015h,000h,00bh,008h,002h,000h	; 51aa  ......#.........
	defb 00ah,004h,013h,000h,001h,004h,016h,000h,001h,004h,024h,000h,00fh,001h,001h,011h	; 51ba  ..........$.....
	defb 007h,010h,006h,000h,005h,001h,001h,000h,007h,010h,008h,000h,007h,001h,002h,000h	; 51ca  ................
	defb 008h,010h,017h,000h,00fh,004h,007h,005h,002h,001h,009h,009h,010h,001h,003h,011h	; 51da  ................
	defb 007h,010h,014h,000h,00ah,008h,001h,000h,00dh,004h,001h,000h,027h,001h,00ah,011h	; 51ea  ............'...
	defb 00bh,001h,019h,000h,010h,002h,03bh,000h,007h,008h,013h,000h,013h,008h,020h,000h	; 51fa  ......;....... .
	defb 001h,008h,00fh,000h,00fh,001h,001h,000h,004h,010h,002h,000h,00ch,002h,001h,000h	; 520a  ................
	defb 008h,004h,01dh,000h,00dh,001h,007h,011h,001h,010h,008h,001h,007h,011h,00ch,000h	; 521a  ................
	defb 01ch,001h,002h,009h,009h,008h,00ch,000h,027h,002h,001h,000h,024h,004h,003h,001h	; 522a  ........'...$...
	defb 002h,011h,005h,010h,018h,000h,006h,010h,001h,000h,03ch,004h,002h,005h,006h,009h	; 523a  ..........<.....
	defb 00ah,008h,005h,009h,003h,001h,002h,011h,005h,010h,002h,000h,030h,008h,00dh,009h	; 524a  ............0...
	defb 029h,008h,002h,00ch,007h,004h,006h,000h,02fh,002h,001h,012h,005h,010h,004h,000h	; 525a  )......./.......
	defb 001h,020h	; 526a

; ----------------------------------------------------------------------
; DATOS restos_bios: Restos: dos saltos a la BIOS de otra version
;   0x526c..0x527b  (15 bytes)
DATA_restos_bios:
	defb 0ddh,021h,056h,000h,0c3h,061h,086h,0ddh,021h,05ch,000h,0c3h,061h,086h,021h	; 526c  .!V..a..!\..a.!

; ======================================================================
; CODIGO 0x527b..0x53ff  (388 bytes)
; ======================================================================


llena_vram:		; FILVRM
	ld ix,00056h		;527b   ; FILVRM: llena un trozo de VRAM
	jp salta_ix		;527f   ; jp
copia_a_vram:		; LDIRVM
	ld ix,0005ch		;5282   ; LDIRVM: de la RAM a la VRAM
	jp salta_ix		;5286   ; jp
colores_del_rotulo:		; Colores de la banda del rotulo del titulo
	ld hl,03138h		;5289   ; direccion de la VRAM: 0x3138
	ld bc,006c7h		;528c   ; cuantos bytes: 0x06C7
	ld a,0f0h		;528f   ; con que: 0xF0
	call llena_vram		;5291   ; FILVRM
	jp borra_montaje		;5294   ; el sitio donde se monta, a cero
rotulo_que_gira:		; El rotulo LAST MISSION da vueltas hasta que pulsan S
	ld a,001h		;5297   ; 1, para el rotulo esta girando
	ld (0de66h),a		;5299   ; guarda el rotulo esta girando
	xor a			;529c   ; A a cero, para el rotulo, del derecho o del reves
	ld (05459h),a		;529d   ; guarda el rotulo, del derecho o del reves
	ld (0545ah),a		;52a0   ; guarda vueltas que ha dado el rotulo
rotulo_que_gira_1:
	ld a,032h		;52a3   ; 0x32, para altura del rotulo ahora
	ld (05456h),a		;52a5   ; guarda altura del rotulo ahora
	ld b,019h		;52a8   ; 25 alturas, de grande a nada
	xor a			;52aa   ; A a cero, para el rotulo crece o mengua
	ld (05458h),a		;52ab   ; guarda el rotulo crece o mengua
rotulo_que_gira_2:
	push bc			;52ae   ; guarda BC mientras llama a borra_montaje y paso_de_escala
	call borra_montaje		;52af   ; el sitio donde se monta, a cero
	ld hl,00000h		;52b2   ; del derecho: empieza en la linea 0
	ld a,(05459h)		;52b5   ; el rotulo, del derecho o del reves
	or a			;52b8   ; el rotulo, del derecho o del reves: es cero?
	jr z,rotulo_que_gira_3		;52b9   ; si: adelante, a 0x52BF: linea del rotulo, con fraccion
	ld h,031h		;52bb   ; del reves: empieza en la 49
	ld l,000h		;52bd   ; sin fraccion
rotulo_que_gira_3:
	ld (05450h),hl		;52bf   ; guarda linea del rotulo, con fraccion
	ld hl,05456h		;52c2   ; altura del rotulo ahora
	dec (hl)			;52c5   ; altura del rotulo ahora - 1
	dec (hl)			;52c6   ; altura del rotulo ahora - 1
	ld a,032h		;52c7   ; 0x32 menos altura del rotulo ahora
	sub (hl)			;52c9   ; 0x32 menos altura del rotulo ahora - altura del rotulo ahora
	srl a		;52ca   ; 0x32 menos altura del rotulo - altura del rotulo: entre 2
	ld (05452h),a		;52cc   ; guarda linea donde se monta el rotulo
	call paso_de_escala		;52cf   ; cuantas lineas del rotulo se saltan
	call monta_rotulo		;52d2   ; monta el rotulo con la altura de este momento
	call vuelca_rotulo		;52d5   ; el rotulo montado, a la VRAM
	call tecla_s		;52d8   ; fila 5, bit 0
	jp nz,rotulo_que_gira_8		;52db   ; no: adelante, a 0x536B: el rotulo esta girando
	call nada		;52de   ; un ret
	pop bc			;52e1   ; BC otra vez: una altura menos
	dec b			;52e2   ; una altura menos
	ld a,b			;52e3   ; las que quedan
	cp 001h		;52e4   ; 1?
	call nada_3		;52e6   ; un ret
	jr nz,rotulo_que_gira_2		;52e9   ; no: atras, a 0x52AE: el sitio donde se monta, a cero
	ld b,019h		;52eb   ; 25 alturas, de nada a grande
	ld a,000h		;52ed   ; 0, para altura del rotulo ahora
	ld (05456h),a		;52ef   ; guarda altura del rotulo ahora
	ld a,001h		;52f2   ; 1, para el rotulo crece o mengua
	ld (05458h),a		;52f4   ; guarda el rotulo crece o mengua
rotulo_que_gira_4:
	push bc			;52f7   ; guarda BC mientras llama a paso_de_escala y monta_rotulo
	ld hl,00000h		;52f8   ; del derecho: empieza en la linea 0
	ld a,(05459h)		;52fb   ; el rotulo, del derecho o del reves
	or a			;52fe   ; el rotulo, del derecho o del reves: es cero?
	jr z,rotulo_que_gira_5		;52ff   ; si: adelante, a 0x5305: linea del rotulo, con fraccion
	ld h,031h		;5301   ; del reves: empieza en la 49
	ld l,000h		;5303   ; sin fraccion
rotulo_que_gira_5:
	ld (05450h),hl		;5305   ; guarda linea del rotulo, con fraccion
	ld hl,05456h		;5308   ; altura del rotulo ahora
	inc (hl)			;530b   ; altura del rotulo ahora + 1
	inc (hl)			;530c   ; altura del rotulo ahora + 1
	ld a,(hl)			;530d   ; lee altura del rotulo ahora
	srl a		;530e   ; entre 2: altura del rotulo ahora
	ld b,a			;5310   ; altura del rotulo ahora, a B
	ld a,019h		;5311   ; 0x19, para linea donde se monta el rotulo
	add a,b			;5313   ; 0x19 + altura del rotulo ahora
	ld (05452h),a		;5314   ; guarda linea donde se monta el rotulo
	call paso_de_escala		;5317   ; cuantas lineas del rotulo se saltan
	call monta_rotulo		;531a   ; monta el rotulo con la altura de este momento
	call vuelca_rotulo		;531d   ; el rotulo montado, a la VRAM
	call tecla_s		;5320   ; fila 5, bit 0
	jr nz,rotulo_que_gira_8		;5323   ; no: adelante, a 0x536B: el rotulo esta girando
	call nada		;5325   ; un ret
	pop bc			;5328   ; BC otra vez: una altura menos
	dec b			;5329   ; una altura menos
	ld a,b			;532a   ; las que quedan
	cp 001h		;532b   ; 1?
	jr nz,rotulo_que_gira_4		;532d   ; no: atras, a 0x52F7: del derecho: empieza en la linea 0
	ld a,(05459h)		;532f   ; el rotulo, del derecho o del reves
	xor 001h		;5332   ; el rotulo, del derecho o del reves, con los bits de 1 del reves
	ld (05459h),a		;5334   ; guarda el rotulo, del derecho o del reves
	or a			;5337   ; el rotulo, del derecho o del reves: es cero?
	jp nz,rotulo_que_gira_1		;5338   ; no: atras, a 0x52A3: altura del rotulo ahora
	ld hl,08000h		;533b   ; espera 32768, mirando si pulsan S
rotulo_que_gira_6:
	push hl			;533e   ; guarda HL mientras llama a tecla_s
	call tecla_s		;533f   ; fila 5, bit 0
	jr nz,rotulo_que_gira_8		;5342   ; no: adelante, a 0x536B: el rotulo esta girando
	pop hl			;5344   ; HL otra vez, como en 0x533E
	dec hl			;5345   ; HL, al byte de antes
	ld a,h			;5346   ; queda algo en HL?
	or l			;5347   ; cero si los dos bytes de HL lo son
	jr z,rotulo_que_gira_7		;5348   ; si: adelante, a 0x534C: vueltas que ha dado el rotulo
	jr rotulo_que_gira_6		;534a   ; atras, a 0x533E: fila 5, bit 0
rotulo_que_gira_7:
	ld a,(0545ah)		;534c   ; vueltas que ha dado el rotulo
	inc a			;534f   ; vueltas que ha dado el rotulo + 1
	ld (0545ah),a		;5350   ; guarda vueltas que ha dado el rotulo
	cp 007h		;5353   ; vueltas que ha dado el rotulo: 7?
	jp nz,rotulo_que_gira_1		;5355   ; no: atras, a 0x52A3: altura del rotulo ahora
	ld a,001h		;5358   ; 1, para 1, es la demostracion
	ld (0ddf6h),a		;535a   ; guarda 1, es la demostracion
	xor a			;535d   ; A a cero, para el rotulo esta girando
	ld (0de66h),a		;535e   ; guarda el rotulo esta girando
	ld (0ddf7h),a		;5361   ; guarda cuanto queda de este mando grabado
	ld hl,04a6ah		;5364   ; la grabacion de la demostracion
	ld (0ddf9h),hl		;5367   ; guarda por donde va la grabacion
	ret			;536a   ; fin de rotulo_que_gira
rotulo_que_gira_8:
	xor a			;536b   ; A a cero, para el rotulo esta girando
	ld (0de66h),a		;536c   ; guarda el rotulo esta girando
	ld (0ddf6h),a		;536f   ; guarda 1, es la demostracion
	ld hl,04a6ah		;5372   ; la grabacion de la demostracion
	ld (0ddf9h),hl		;5375   ; guarda por donde va la grabacion
	pop hl			;5378   ; saca HL, que se guardo antes de llegar aqui
	ret			;5379   ; fin de rotulo_que_gira
paso_de_escala:		; Cuantas lineas del rotulo se saltan
	ld h,032h		;537a   ; 50 lineas tiene el rotulo
	ld l,000h		;537c   ; sin fraccion
	ld a,(05456h)		;537e   ; altura del rotulo ahora
	ld c,a			;5381   ; altura del rotulo ahora, a C
	call divide		;5382   ; HL = HL entre C
	ld (05454h),hl		;5385   ; guarda cuanto se salta en cada linea del rotulo
	ret			;5388   ; fin de paso_de_escala
monta_rotulo:		; Monta el rotulo con la altura de este momento
	ld a,(05456h)		;5389   ; altura del rotulo ahora
	ld b,a			;538c   ; altura del rotulo ahora, a B
monta_rotulo_1:
	push bc			;538d   ; guarda BC mientras llama a linea_del_rotulo
	call linea_del_rotulo		;538e   ; copia una linea del rotulo
	ld a,(05458h)		;5391   ; el rotulo crece o mengua
	or a			;5394   ; el rotulo crece o mengua: es cero?
	jr nz,monta_rotulo_2		;5395   ; no: adelante, a 0x53A0: linea donde se monta el rotulo
	ld a,(05452h)		;5397   ; linea donde se monta el rotulo
	inc a			;539a   ; linea donde se monta el rotulo + 1
	ld (05452h),a		;539b   ; guarda linea donde se monta el rotulo
	jr monta_rotulo_3		;539e   ; adelante, a 0x53A7: linea del rotulo, con fraccion
monta_rotulo_2:
	ld a,(05452h)		;53a0   ; linea donde se monta el rotulo
	dec a			;53a3   ; linea donde se monta el rotulo - 1
	ld (05452h),a		;53a4   ; guarda linea donde se monta el rotulo
monta_rotulo_3:
	ld hl,(05450h)		;53a7   ; linea del rotulo, con fraccion
	ld de,(05454h)		;53aa   ; cuanto se salta en cada linea del rotulo
	ld a,(05459h)		;53ae   ; el rotulo, del derecho o del reves
	or a			;53b1   ; el rotulo, del derecho o del reves: es cero?
	jr z,monta_rotulo_4		;53b2   ; si: adelante, a 0x53B8: linea del rotulo, con fraccion
	sbc hl,de		;53b4   ; linea del rotulo, con fraccion - cuanto se salta en cada linea del rotulo
	jr monta_rotulo_5		;53b6   ; adelante, a 0x53B9: linea del rotulo, con fraccion
monta_rotulo_4:
	add hl,de			;53b8   ; linea del rotulo, con fraccion + cuanto se salta en cada linea del rotulo
monta_rotulo_5:
	ld (05450h),hl		;53b9   ; guarda linea del rotulo, con fraccion
	pop bc			;53bc   ; BC otra vez, como en 0x538D
	djnz monta_rotulo_1		;53bd   ; repite desde 0x538D, B vueltas: el rotulo crece o mengua
	ret			;53bf   ; fin de monta_rotulo
linea_del_rotulo:		; Copia una linea del rotulo
	ld a,(05451h)		;53c0   ; linea del rotulo que se copia
	call linea_origen		;53c3   ; HL, la linea A del dibujo del rotulo
	push hl			;53c6   ; guarda HL, que saldra en DE
	ld a,(05452h)		;53c7   ; linea donde se monta el rotulo
	call linea_destino		;53ca   ; HL, la linea A del sitio donde se monta
	pop de			;53cd   ; DE, con lo que habia en HL
	ld b,011h		;53ce   ; 17 vueltas
linea_del_rotulo_1:
	push bc			;53d0   ; guarda BC: hace falta para otra cosa
	ld a,(de)			;53d1   ; lee el byte que toca
	ld (hl),a			;53d2   ; lo guarda donde apunta HL
	ld bc,00008h		;53d3   ; 8: para sumarlo
	add hl,bc			;53d6   ; HL + 8: para sumarlo
	pop bc			;53d7   ; BC otra vez, como en 0x53D0
	inc de			;53d8   ; DE al byte siguiente, para la proxima
	djnz linea_del_rotulo_1		;53d9   ; repite desde 0x53D0, 17 vueltas
	ret			;53db   ; fin de linea_del_rotulo
linea_origen:		; HL, la linea A del dibujo del rotulo
	ld de,00011h		;53dc   ; lo que se multiplica: 0x0011
	call multiplica		;53df   ; HL = A x DE
	ld de,080b5h		;53e2   ; el dibujo del rotulo LAST MISSION
	inc de			;53e5   ; DE al byte siguiente de el dibujo del rotulo LAST MISSION
	inc de			;53e6   ; DE al byte siguiente de el dibujo del rotulo LAST MISSION
	add hl,de			;53e7   ; el producto + el dibujo del rotulo LAST MISSION
	ret			;53e8   ; fin de linea_origen
linea_destino:		; HL, la linea A del sitio donde se monta
	push af			;53e9   ; guarda A y banderas mientras llama a multiplica
	and 0f8h		;53ea   ; A: solo los bits de 0xF8
	ld de,00011h		;53ec   ; lo que se multiplica: 0x0011
	call multiplica		;53ef   ; HL = A x DE
	pop af			;53f2   ; A y banderas otra vez: la linea dentro de la loseta
	and 007h		;53f3   ; A: solo los bits de 7
	ld e,a			;53f5   ; la linea dentro de la loseta
	ld d,000h		;53f6   ; D a cero: solo cuenta E
	add hl,de			;53f8   ; el producto + DE
	ld de,0e11fh		;53f9   ; el mapa anterior, y el sitio donde se montan las figuras
	add hl,de			;53fc   ; el producto + el mapa anterior
	ret			;53fd   ; fin de linea_destino
nada:		; Un ret: no hace nada
	ret			;53fe   ; aqui se borraba lo que sobraba del rotulo; ya no

; ----------------------------------------------------------------------
; DATOS restos_rotulo: Codigo que nadie llama: borraba las lineas de encima y
;   de debajo del rotulo
;   0x53ff..0x5429  (42 bytes)
DATA_restos_rotulo:
	defb 03ah,058h,054h,0b7h,006h,001h,028h,002h,006h,0ffh,03ah,052h,054h,080h,0feh,032h	; 53ff  :XT...(...:RT..2
	defb 030h,017h,0b7h,028h,014h,0f5h,0c5h,0cdh,0e9h,053h,006h,011h,011h,008h,000h,0afh	; 540f  0..(.....S......
	defb 077h,019h,010h,0fch,0c1h,0f1h,080h,018h,0e5h,0c9h	; 541f  w.........

; ======================================================================
; CODIGO 0x5429..0x5450  (39 bytes)
; ======================================================================


vuelca_rotulo:		; El rotulo montado, a la VRAM
	ld b,007h		;5429   ; 7 vueltas
	ld de,01138h		;542b   ; direccion de la VRAM: 0x1138
	ld hl,0e097h		;542e   ; de donde: 0xE097
vuelca_rotulo_1:
	push bc			;5431   ; guarda BC mientras llama a copia_a_vram
	ld bc,00088h		;5432   ; cuantos bytes: 0x0088
	add hl,bc			;5435   ; de donde: 0xE097 + cuantos bytes: 0x0088
	push hl			;5436   ; guarda HL mientras llama a copia_a_vram
	push de			;5437   ; guarda DE mientras llama a copia_a_vram
	call copia_a_vram		;5438   ; LDIRVM
	pop de			;543b   ; DE otra vez: 256 bytes mas: la fila siguiente
	inc d			;543c   ; 256 bytes mas: la fila siguiente
	pop hl			;543d   ; HL otra vez, como en 0x5436
	pop bc			;543e   ; BC otra vez, como en 0x5431
	djnz vuelca_rotulo_1		;543f   ; repite desde 0x5431, 7 vueltas
	ret			;5441   ; fin de vuelca_rotulo
borra_montaje:		; El sitio donde se monta, a cero
	ld hl,0e11fh		;5442   ; el mapa anterior, y el sitio donde se montan las figuras
	ld de,0e120h		;5445   ; el sitio donde se montan las figuras, una despues
	ld bc,003b8h		;5448   ; 952 bytes
	ld (hl),000h		;544b   ; 0, en el mapa anterior
	ldir		;544d   ; copia el mapa anterior en: el sitio donde se montan las figuras
	ret			;544f   ; fin de borra_montaje

; ----------------------------------------------------------------------
; DATOS variables_rotulo: Lo que lleva la cuenta del rotulo del titulo
;   0x5450..0x545b  (11 bytes)
DATA_variables_rotulo:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5450  ...........

; ======================================================================
; CODIGO 0x545b..0x5615  (442 bytes)
; ======================================================================


sube_por_la_izquierda:		; El montacargas de las salas que suben por la izquierda
	ld a,(0dc3ch)		;545b   ; la ficha de la nave
	bit 0,a		;545e   ; unida a la base?
	ret z			;5460   ; sale de sube_por_la_izquierda si es cero: la ficha de la nave
	ld ix,0dc5dh		;5461   ; la ficha de la base
	ld a,(ix+007h)		;5465   ; columna nueva
	cp 005h		;5468   ; columna nueva: 5?
	ret nc			;546a   ; sale de sube_por_la_izquierda si es mayor o igual (columna nueva)
	ld a,004h		;546b   ; 4, para la columna del montacargas
	ld (0de46h),a		;546d   ; guarda la columna del montacargas
	jr sube_de_planta		;5470   ; lleva la nave y la base a la planta de arriba
sube_por_la_derecha:		; El montacargas de las salas que suben por la derecha
	ld a,(0dc3ch)		;5472   ; la ficha de la nave
	bit 0,a		;5475   ; unida a la base?
	ret z			;5477   ; sale de sube_por_la_derecha si es cero: la ficha de la nave
	ld ix,0dc5dh		;5478   ; la ficha de la base
	ld a,(ix+007h)		;547c   ; columna nueva
	cp 032h		;547f   ; columna nueva: 0x32?
	ret c			;5481   ; sale de sube_por_la_derecha si es menor (columna nueva)
	ld a,030h		;5482   ; 0x30, para la columna del montacargas
	ld (0de46h),a		;5484   ; guarda la columna del montacargas
sube_de_planta:		; Lleva la nave y la base a la planta de arriba
	ld ix,0dc3ch		;5487   ; la ficha de la nave
	ld a,(ix+002h)		;548b   ; linea
	ld (0de44h),a		;548e   ; guarda dato de paso 1
	ld a,(ix+023h)		;5491   ; linea de la base
	ld (0de45h),a		;5494   ; guarda dato de paso 2
	call quita_las_demas		;5497   ; marca para borrar las otras nueve fichas
	call pinta_fichas		;549a   ; pinta las doce fichas
	ld a,(0de46h)		;549d   ; la columna del montacargas
	call pone_montacargas		;54a0   ; la ficha del montacargas, en la columna A
	ld hl,0d753h		;54a3   ; el efecto del montacargas
	ld a,001h		;54a6   ; en que canal: 1
	call pon_canal		;54a8   ; la partitura HL en el canal A
sube_de_planta_1:
	call sube_un_punto		;54ab   ; nave, base y montacargas, una linea mas arriba
	call llega_arriba		;54ae   ; Z si la nave esta en la linea 0
	jr nz,sube_de_planta_1		;54b1   ; no: atras, a 0x54AB: nave
	call sale_por_arriba		;54b3   ; entra en la sala de arriba, y un nivel mas
	call coloca_en_la_nueva		;54b6   ; coloca la nave, la base y el montacargas en la sala de arriba
	ld a,(0e08dh)		;54b9   ; la sala
	cp 045h		;54bc   ; la sala: la que sale a la superficie?
	jr z,sube_de_planta_2		;54be   ; si: adelante, a 0x54C8: 8 vueltas
	ld hl,0d734h		;54c0   ; el efecto del montacargas al llegar
	ld a,001h		;54c3   ; en que canal: 1
	call pon_canal		;54c5   ; la partitura HL en el canal A
sube_de_planta_2:
	ld b,008h		;54c8   ; 8 vueltas
sube_de_planta_3:
	push bc			;54ca   ; guarda BC mientras llama a sube_un_punto
	call sube_un_punto		;54cb   ; nave, base y montacargas, una linea mas arriba
	pop bc			;54ce   ; BC otra vez: una espera mas corta cada vez
	call espera_subida		;54cf   ; una espera mas corta cada vez
	djnz sube_de_planta_3		;54d2   ; repite desde 0x54CA, 8 vueltas: nave
	call apunta_base		;54d4   ; guarda la sala y el sitio de la base
	call una_vida_mas		;54d7   ; otra vida, y la escribe
	ld hl,0d71ch		;54da   ; el efecto de llegar a la planta
	ld a,001h		;54dd   ; en que canal: 1
	call pon_canal		;54df   ; la partitura HL en el canal A
	ret			;54e2   ; fin de sube_de_planta
espera_subida:		; Una espera mas corta cada vez
	ld a,(0e08dh)		;54e3   ; la sala
	cp 045h		;54e6   ; la sala: la que sale a la superficie?
	ret z			;54e8   ; sale de espera_subida si es igual (la sala)
	ld a,011h		;54e9   ; 0x11 menos B
	sub b			;54eb   ; 0x11 menos B - B
	ld h,a			;54ec   ; cuanto mas alto, menos espera
	ld l,000h		;54ed   ; por 256
	add hl,hl			;54ef   ; x 2: por 256
espera_subida_1:
	dec hl			;54f0   ; HL, al byte de antes
	ld a,h			;54f1   ; queda algo en HL?
	or l			;54f2   ; cero si los dos bytes de HL lo son
	jr nz,espera_subida_1		;54f3   ; no: atras, a 0x54F0
	ret			;54f5   ; fin de espera_subida
una_vida_mas:		; Otra vida, y la escribe
	ld a,(05d56h)		;54f6   ; las unidades de las vidas
	cp 039h		;54f9   ; las unidades de las vidas: 0x39?
	jr z,una_vida_mas_1		;54fb   ; si: adelante, a 0x5508: las unidades de las vidas
	inc a			;54fd   ; las unidades de las vidas + 1
	ld (05d56h),a		;54fe   ; guarda las unidades de las vidas
	ld hl,05d53h		;5501   ; el texto de las vidas
	call escribe_texto		;5504   ; escribe el texto HL
	ret			;5507   ; fin de una_vida_mas
una_vida_mas_1:
	ld a,030h		;5508   ; 0x30, para las unidades de las vidas
	ld (05d56h),a		;550a   ; guarda las unidades de las vidas
	ld a,(05d55h)		;550d   ; las decenas de las vidas
	inc a			;5510   ; las decenas de las vidas + 1
	ld (05d55h),a		;5511   ; guarda las decenas de las vidas
	ld hl,05d53h		;5514   ; el texto de las vidas
	call escribe_texto		;5517   ; escribe el texto HL
	ret			;551a   ; fin de una_vida_mas
pone_montacargas:		; La ficha del montacargas, en la columna A
	ld ix,0dc7eh		;551b   ; las fichas de los enemigos
	ld (ix+007h),a		;551f   ; guarda columna nueva
	ld (ix+008h),078h		;5522   ; linea nueva: 0x78
	ld (ix+00ch),000h		;5526   ; postura nueva, a cero
	ld (ix+00bh),015h		;552a   ; tipo nuevo: 0x15
	set 6,(ix+000h)		;552e   ; pone la marca: recien puesta
	set 7,(ix+000h)		;5532   ; pone la marca: viva
	jp pinta_fichas		;5536   ; pinta las doce fichas
sube_un_punto:		; Nave, base y montacargas, una linea mas arriba
	ld ix,0dc3ch		;5539   ; la ficha de la nave
	ld b,003h		;553d   ; 3 vueltas
	ld de,00021h		;553f   ; 33: para sumarlo
sube_un_punto_1:
	ld a,(ix+002h)		;5542   ; linea
	dec a			;5545   ; linea - 1
	ld (ix+008h),a		;5546   ; guarda linea nueva
	add ix,de		;5549   ; IX, 33 mas: a lo que sigue
	djnz sube_un_punto_1		;554b   ; repite desde 0x5542, 3 vueltas: linea
	jp pinta_fichas		;554d   ; pinta las doce fichas
llega_arriba:		; Z si la nave esta en la linea 0
	ld ix,0dc3ch		;5550   ; la ficha de la nave
	ld a,(ix+002h)		;5554   ; linea
	cp 000h		;5557   ; linea: 0?
	ret			;5559   ; sale con las banderas de esa comparacion de llega_arriba
coloca_en_la_nueva:		; Coloca la nave, la base y el montacargas en la sala de arriba
	ld ix,0dc3ch		;555a   ; la ficha de la nave
	set 6,(ix+021h)		;555e   ; pone la marca: base recien puesta
	set 7,(ix+021h)		;5562   ; pone la marca: la base esta en esta sala
	ld a,(0de45h)		;5566   ; dato de paso 2
	add a,008h		;5569   ; dato de paso 2 + 8
	ld (ix+029h),a		;556b   ; guarda linea nueva de la base
	ld a,(0de44h)		;556e   ; dato de paso 1
	add a,008h		;5571   ; dato de paso 1 + 8
	ld (ix+008h),a		;5573   ; guarda linea nueva
	ld a,015h		;5576   ; tipo: montacargas o trampilla
	call busca_hueco		;5578   ; IX, una ficha libre para el tipo A
	ld a,(0de46h)		;557b   ; la columna del montacargas
	ld (ix+007h),a		;557e   ; guarda columna nueva
	ld (ix+008h),080h		;5581   ; linea nueva: 0x80
	ld (ix+00ch),000h		;5585   ; postura nueva, a cero
	ld (ix+00bh),015h		;5589   ; tipo nuevo: 0x15
	ld hl,067b7h		;558d   ; el guion de lo que no se mueve
	ld (ix+01dh),l		;5590   ; guarda su guion
	ld (ix+01eh),h		;5593   ; guarda su guion, byte alto
	set 6,(ix+000h)		;5596   ; pone la marca: recien puesta
	set 7,(ix+000h)		;559a   ; pone la marca: viva
	call pinta_fichas		;559e   ; pinta las doce fichas
	ret			;55a1   ; fin de coloca_en_la_nueva
quita_las_demas:		; Marca para borrar las otras nueve fichas
	ld ix,0dc9fh		;55a2   ; las fichas de los enemigos, menos la primera
	ld de,00021h		;55a6   ; 33: para sumarlo
	ld b,009h		;55a9   ; 9 vueltas
quita_las_demas_1:
	set 4,(ix+000h)		;55ab   ; pone la marca: para borrar
	add ix,de		;55af   ; IX, 33 mas: a lo que sigue
	djnz quita_las_demas_1		;55b1   ; repite desde 0x55AB, 9 vueltas: pone la marca: para borrar
	ret			;55b3   ; fin de quita_las_demas
pon_a_cero:		; BC bytes a cero desde HL
	push hl			;55b4   ; HL pasa a DE
	pop de			;55b5   ; y ya esta en DE
	inc de			;55b6   ; DE al byte siguiente, para la proxima
	ld (hl),000h		;55b7   ; el primero, a cero
	dec bc			;55b9   ; BC, al byte de antes
	ldir		;55ba   ; copia BC bytes de HL a DE
	ret			;55bc   ; fin de pon_a_cero
suma_y_escribe:		; Suma BC a la cifra BCD de HL y la escribe
	push hl			;55bd   ; guarda HL mientras llama a suma_bcd
	push hl			;55be   ; guarda HL, que saldra en DE
	ld hl,0e094h		;55bf   ; el numero que se suma, en BCD
	ld de,0e095h		;55c2   ; el numero que se suma, un byte despues
	ld (hl),000h		;55c5   ; 0, en el numero que se suma, en BCD
	push bc			;55c7   ; guarda BC: el bucle lo gasta
	ld c,a			;55c8   ; cuantos bytes tiene: 2, a C
	dec c			;55c9   ; cuantos bytes tiene: 2 - 1
	ld b,000h		;55ca   ; 0 vueltas
	ldir		;55cc   ; copia el numero que se suma, en BCD en: el numero que se suma
	pop bc			;55ce   ; BC otra vez: el byte bajo de lo que se suma, al final
	ld (hl),c			;55cf   ; el byte bajo de lo que se suma, al final
	dec hl			;55d0   ; HL, al byte de antes
	ld (hl),b			;55d1   ; y el alto, delante
	pop de			;55d2   ; DE, con lo que habia en HL
	ld hl,0e094h		;55d3   ; el numero que se suma, en BCD
	ld b,a			;55d6   ; cuantos bytes tiene: 2, a B
	push af			;55d7   ; guarda A y banderas mientras llama a suma_bcd
	call suma_bcd		;55d8   ; suma B bytes en BCD
	pop af			;55db   ; A y banderas otra vez: cuantos bytes tiene
	ld b,a			;55dc   ; cuantos bytes tiene
	pop hl			;55dd   ; HL otra vez: escribe B bytes en BCD
	call escribe_bcd		;55de   ; escribe B bytes en BCD, sin los ceros de delante
	ret			;55e1   ; fin de suma_y_escribe
suma_bcd:		; Suma B bytes en BCD
	ld c,b			;55e2   ; cuantos bytes tiene
	dec c			;55e3   ; menos uno: el ultimo
	ld b,000h		;55e4   ; 0 vueltas
	ex de,hl			;55e6   ; HL pasa a DE: 0 vueltas
	add hl,bc			;55e7   ; HL + BC
	ex de,hl			;55e8   ; HL pasa a DE, y al reves
	add hl,bc			;55e9   ; HL + BC
	ld b,c			;55ea   ; los que van detras
	inc b			;55eb   ; y el primero
suma_bcd_1:
	ld a,(de)			;55ec   ; lee el byte que toca: suma, con lo que se lleva
	adc a,(hl)			;55ed   ; suma, con lo que se lleva
	daa			;55ee   ; ajusta a decimal
	ld (de),a			;55ef   ; lo guarda donde apunta DE: ajusta a decimal
	dec de			;55f0   ; DE, al byte de antes
	dec hl			;55f1   ; HL, al byte de antes
	djnz suma_bcd_1		;55f2   ; repite desde 0x55EC, B vueltas: suma, con lo que se lleva
	ret			;55f4   ; fin de suma_bcd
escribe_bcd:		; Escribe B bytes en BCD, sin los ceros de delante
	xor a			;55f5   ; A a cero, para ya se ha escrito una cifra que no es cero
	ld (0ddf5h),a		;55f6   ; guarda ya se ha escrito una cifra que no es cero
	push bc			;55f9   ; guarda BC mientras llama a dos_cifras
	call dos_cifras		;55fa   ; escribe las dos cifras del byte HL
	pop bc			;55fd   ; BC otra vez, como en 0x55F9
	djnz escribe_bcd		;55fe   ; repite desde 0x55F5, B vueltas: ya se ha escrito una cifra que no es
	ret			;5600   ; fin de escribe_bcd
dos_cifras:		; Escribe las dos cifras del byte HL
	ld a,(hl)			;5601   ; lee el byte que toca
	rra			;5602   ; A: a la derecha: el bit 0 sale al acarreo
	rra			;5603   ; A: a la derecha: el bit 0 sale al acarreo
	rra			;5604   ; A: a la derecha: el bit 0 sale al acarreo
	rra			;5605   ; A: a la derecha: el bit 0 sale al acarreo
	and 00fh		;5606   ; A: solo los bits de 0x0F
	call una_cifra		;5608   ; escribe la cifra A
	ld a,(hl)			;560b   ; lee el byte que toca
	and 00fh		;560c   ; A: solo los bits de 0x0F
	call una_cifra		;560e   ; escribe la cifra A
	inc hl			;5611   ; HL al byte siguiente, para la proxima
	ret			;5612   ; fin de dos_cifras
una_cifra:		; Escribe la cifra A
	jr $+24		;5613   ; adelante, a 0x562B: escribe la letra A y avanza una columna

; ----------------------------------------------------------------------
; DATOS quita_ceros: Codigo que se salta: quitaba los ceros de delante de los
;   numeros
;   0x5615..0x562b  (22 bytes)
DATA_quita_ceros:
	defb 0b7h,020h,013h,0e5h,06fh,03ah,0f5h,0ddh,0b7h,07dh,0e1h,020h,009h,03ah,092h,0e0h	; 5615  . ..o:...}. .:..
	defb 0c6h,001h,032h,092h,0e0h,0c9h	; 5625

; ======================================================================
; CODIGO 0x562b..0x5654  (41 bytes)
; ======================================================================


una_cifra_1:
	push hl			;562b   ; guarda HL mientras llama a letra_del_marcador
	or 030h		;562c   ; A, con los bits de 0x30 puestos
	call letra_del_marcador		;562e   ; escribe la letra A y avanza una columna
	pop hl			;5631   ; HL otra vez: ya se ha escrito una cifra que no es cero
	ld a,001h		;5632   ; 1, para ya se ha escrito una cifra que no es cero
	ld (0ddf5h),a		;5634   ; guarda ya se ha escrito una cifra que no es cero
	ret			;5637   ; fin de una_cifra
guarda_el_mayor:		; Copia HL en DE si es mayor
	push hl			;5638   ; guarda HL: el bucle lo gasta
	push de			;5639   ; guarda DE: el bucle lo gasta
	push bc			;563a   ; guarda BC: el bucle lo gasta
guarda_el_mayor_1:
	ld a,(de)			;563b   ; lee el byte que toca: cual es mayor
	cp (hl)			;563c   ; cual es mayor?
	jr c,guarda_el_mayor_2		;563d   ; si: adelante, a 0x5645
	jr nz,guarda_el_mayor_4		;563f   ; no: adelante, a 0x5650
	inc hl			;5641   ; HL al byte siguiente, para la proxima
	inc de			;5642   ; DE al byte siguiente, para la proxima
	djnz guarda_el_mayor_1		;5643   ; repite desde 0x563B, B vueltas: cual es mayor
guarda_el_mayor_2:
	pop bc			;5645   ; BC otra vez, como en 0x563A
	pop de			;5646   ; DE otra vez, como en 0x5639
	pop hl			;5647   ; HL otra vez, como en 0x5638
guarda_el_mayor_3:
	ld a,(hl)			;5648   ; lee el byte que toca
	ld (de),a			;5649   ; lo guarda donde apunta DE
	inc de			;564a   ; DE al byte siguiente, para la proxima
	inc hl			;564b   ; HL al byte siguiente, para la proxima
	djnz guarda_el_mayor_3		;564c   ; repite desde 0x5648, B vueltas
	scf			;564e   ; acarreo: guarda_el_mayor dice que no
	ret			;564f   ; sale con acarreo de guarda_el_mayor
guarda_el_mayor_4:
	pop bc			;5650   ; saca BC, que se guardo antes de llegar aqui
	pop de			;5651   ; saca DE, que se guardo antes de llegar aqui
	pop hl			;5652   ; saca HL, que se guardo antes de llegar aqui
	ret			;5653   ; fin de guarda_el_mayor

; ----------------------------------------------------------------------
; DATOS figuras: Por cada tipo, donde estan sus posturas; y por cada postura,
;   donde esta su dibujo
;   0x5654..0x57d4  (384 bytes)
DATA_figuras:
	defb 0b0h,056h,0beh,056h,0c2h,056h,0c8h,056h,0d0h,056h,0d8h,056h,0e0h,056h,0e4h,056h	; 5654  .V.V.V.V.V.V.V.V
	defb 0eah,056h,0f2h,056h,0fah,056h,002h,057h,00ah,057h,00eh,057h,014h,057h,018h,057h	; 5664  .V.V.V.W.W.W.W.W
	defb 01ch,057h,020h,057h,024h,057h,028h,057h,030h,057h,034h,057h,036h,057h,03eh,057h	; 5674  .W W$W(W0W4W6W>W
	defb 046h,057h,04eh,057h,05ah,057h,0b2h,057h,05eh,057h,066h,057h,06eh,057h,07ah,057h	; 5684  FWNWZW.W^WfWnWzW
	defb 082h,057h,08eh,057h,096h,057h,09eh,057h,09eh,057h,0a6h,057h,0b2h,057h,0bah,057h	; 5694  .W.W.W.W.W.W.W.W
	defb 0beh,057h,0c2h,057h,0c6h,057h,0cch,057h,0ceh,057h,0d0h,057h,08ch,06ch,08ch,06ch	; 56a4  .W.W.W.W.W.W.l.l
	defb 08ch,06ch,08ch,06ch,08ch,06ch,08ch,06ch,08ch,06ch,08ch,06ch,0e0h,06ch,086h,07fh	; 56b4  .l.l.l.l.l.l.l..
	defb 0b7h,07fh,0e8h,07fh,07bh,06fh,0ach,06fh,0cch,06fh,0ach,06fh,019h,06fh,0e8h,06eh	; 56c4  ....{o.o.o.o.o.n
	defb 04ah,06fh,0e8h,06eh,0c4h,06dh,0f5h,06dh,015h,06eh,0f5h,06dh,009h,084h,02dh,084h	; 56d4  Jo.n.m.m.n.m..-.
	defb 08ch,078h,0bdh,078h,0ddh,078h,022h,06dh,053h,06dh,073h,06dh,093h,06dh,031h,079h	; 56e4  .x.x.x"mSmsm.m1y
	defb 062h,079h,093h,079h,062h,079h,0ech,06fh,01dh,070h,0ech,06fh,04eh,070h,047h,072h	; 56f4  by.yby.o.p.oNpGr
	defb 098h,072h,0b8h,072h,078h,072h,035h,06eh,066h,06eh,0c4h,079h,0f5h,079h,026h,07ah	; 5704  .r.rxr5nfn.y.y&z
	defb 0d0h,070h,001h,071h,07fh,070h,0b0h,070h,03bh,078h,06ch,078h,028h,07fh,03eh,07fh	; 5714  .p.q.p.p;xlx(.>.
	defb 04ch,07fh,06ch,07fh,04fh,076h,080h,076h,0a0h,076h,080h,076h,086h,06eh,0b7h,06eh	; 5724  L.l.Ov.v.v.v.n.n
	defb 0a4h,077h,02bh,075h,05ch,075h,07ch,075h,09ch,075h,0e7h,07dh,01bh,07eh,041h,07eh	; 5734  .w+u\u|u.u.}.~A~
	defb 067h,07eh,0cbh,074h,0ebh,074h,00bh,075h,0ebh,074h,069h,073h,09ah,073h,0bah,073h	; 5744  g~.t.t.u.tis.s.s
	defb 0dah,073h,0fah,073h,01ah,074h,053h,077h,084h,077h,023h,07dh,054h,07dh,085h,07dh	; 5754  .s.s.tSw.w#}T}.}
	defb 0b6h,07dh,0bch,075h,0edh,075h,0bch,075h,01eh,076h,039h,07bh,06ah,07bh,09bh,07bh	; 5764  .}.u.u.u.v9{j{.{
	defb 0cch,07bh,0fdh,07bh,02eh,07ch,05fh,07ch,090h,07ch,0c1h,07ch,0f2h,07ch,0cdh,071h	; 5774  .{.{.|_|.|.|.|.q
	defb 021h,071h,055h,071h,077h,071h,099h,071h,0cdh,071h,0c0h,076h,0f1h,076h,022h,077h	; 5784  !qUqwq.q.q.v.v"w
	defb 0f1h,076h,0efh,071h,005h,072h,01bh,072h,031h,072h,0d8h,072h,009h,073h,029h,073h	; 5794  .v.q.r.r1r.r.s)s
	defb 049h,073h,057h,07ah,088h,07ah,0b9h,07ah,0d9h,07ah,0f9h,07ah,019h,07bh,03ah,074h	; 57a4  IsWz.z.z.z.z.{:t
	defb 05ah,074h,08bh,074h,0abh,074h,0d7h,07eh,008h,07fh,0e0h,077h,0f9h,077h,012h,078h	; 57b4  Zt.t.t.~...w.w.x
	defb 02bh,078h,019h,080h,04dh,080h,081h,080h,07ch,07fh,0fdh,078h,08dh,07eh,012h,078h	; 57c4  +x..M...|..x.~.x

; ======================================================================
; CODIGO 0x57d4..0x57e5  (17 bytes)
; ======================================================================


letra_del_marcador:		; Escribe la letra A y avanza una columna
	ex af,af'			;57d4   ; guarda A en el otro juego: columna donde se escribe
	ld a,(0e092h)		;57d5   ; columna donde se escribe
	ld b,a			;57d8   ; columna donde se escribe, a B
	inc a			;57d9   ; columna donde se escribe + 1
	ld (0e092h),a		;57da   ; guarda columna donde se escribe
	ld a,(0e093h)		;57dd   ; fila donde se escribe
	ld c,a			;57e0   ; fila donde se escribe, a C
	ex af,af'			;57e1   ; recupera el A guardado
	jp pon_letra		;57e2   ; una letra, con su color, en la columna B y la fila C

; ----------------------------------------------------------------------
; DATOS suelto_2: Un salto que nadie usa
;   0x57e5..0x57e8  (3 bytes)
DATA_suelto_2:
	defb 0c3h,0d4h,057h	; 57e5

; ======================================================================
; CODIGO 0x57e8..0x5a03  (539 bytes)
; ======================================================================


escribe_texto:		; Escribe el texto HL: columna, fila, letras y un 0
	ld b,(hl)			;57e8   ; columna para pon_letra
	inc hl			;57e9   ; HL al byte siguiente, que es el que toca
	ld c,(hl)			;57ea   ; fila para pon_letra
escribe_texto_1:
	inc hl			;57eb   ; HL al byte siguiente, que es el que toca
	ld a,(hl)			;57ec   ; lee el byte que toca
	or a			;57ed   ; A es cero?
	ret z			;57ee   ; sale de escribe_texto si es cero
	call pon_letra		;57ef   ; una letra, con su color, en la columna B y la fila C
	inc b			;57f2   ; la columna siguiente
	jr escribe_texto_1		;57f3   ; atras, a 0x57EB: una letra
escribe_teclas:		; Lo mismo
	jr escribe_texto		;57f5   ; escribe el texto HL
dir_mapa:		; HL, la loseta donde caen los puntos H y L
	call a_losetas		;57f7   ; B y C, la fila y la columna de H y L
	ld l,b			;57fa   ; la fila
	ld h,000h		;57fb   ; H a cero, para multiplicar solo L
	add hl,hl			;57fd   ; x 32: la fila
	add hl,hl			;57fe   ; x 32: la fila
	add hl,hl			;57ff   ; x 32: la fila
	add hl,hl			;5800   ; x 32: la fila
	add hl,hl			;5801   ; x 32: la fila
	ld b,000h		;5802   ; B a cero: solo cuenta C
	add hl,bc			;5804   ; HL + BC
	ld de,0de69h		;5805   ; el mapa de losetas de la sala
	add hl,de			;5808   ; HL + el mapa de losetas de la sala
	ret			;5809   ; fin de dir_mapa
a_losetas:		; B y C, la fila y la columna de H y L
	ld a,h			;580a   ; la linea
	and 0f8h		;580b   ; A: solo los bits de 0xF8
	rra			;580d   ; A: a la derecha: el bit 0 sale al acarreo
	rra			;580e   ; A: a la derecha: el bit 0 sale al acarreo
	rra			;580f   ; A: a la derecha: el bit 0 sale al acarreo
	ld b,a			;5810   ; entre 8: la fila
	ld (0e08fh),a		;5811   ; guarda fila de la loseta
	srl l		;5814   ; entre 2: fila de la loseta
	ld c,l			;5816   ; la columna, entre 2
	ld a,c			;5817   ; para guardarla
	ld (0e08eh),a		;5818   ; guarda columna de la loseta
	ret			;581b   ; fin de a_losetas
hay_pared_derecha:		; NZ si algo corta el paso por la derecha
	ld a,(0e08dh)		;581c   ; la sala
	ld hl,05c1bh		;581f   ; salas con el pozo a la derecha
	ld c,(hl)			;5822   ; C, de salas con el pozo a la derecha
	ld b,000h		;5823   ; BC, cuantas salas hay en la lista
	inc hl			;5825   ; HL al byte siguiente de salas con el pozo a la derecha
	cpir		;5826   ; busca la sala en la lista
	jr nz,hay_pared_derecha_1		;5828   ; no: adelante, a 0x583F: la ficha de la nave
	ld ix,0dc3ch		;582a   ; la ficha de la nave
	bit 0,(ix+000h)		;582e   ; nave y base unidas?
	jr z,hay_pared_derecha_1		;5832   ; si: adelante, a 0x583F: la ficha de la nave
	ld a,(ix+007h)		;5834   ; columna nueva
	cp 02ah		;5837   ; columna nueva: 0x2A?
	jr c,hay_pared_derecha_1		;5839   ; si: adelante, a 0x583F: la ficha de la nave
	ld a,001h		;583b   ; A = 1: la base no cabe por el pozo
	or a			;583d   ; sin acarreo; Z si A es cero
	ret			;583e   ; fin de hay_pared_derecha
hay_pared_derecha_1:
	ld ix,0dc3ch		;583f   ; la ficha de la nave
	ld a,(ix+007h)		;5843   ; columna nueva
	bit 0,(ix+000h)		;5846   ; nave y base unidas?
	jr z,hay_pared_derecha_2		;584a   ; si: adelante, a 0x584E: ancho, en columnas dobles
	add a,002h		;584c   ; columna nueva + 2
hay_pared_derecha_2:
	add a,(ix+011h)		;584e   ; ancho, en columnas dobles
	add a,(ix+011h)		;5851   ; ancho, en columnas dobles
	ld l,a			;5854   ; columna nueva, a L
	ld (0de44h),a		;5855   ; guarda dato de paso 1
	cp 040h		;5858   ; columna nueva: 0x40?
	jr c,hay_pared_derecha_3		;585a   ; si: adelante, a 0x585F: linea nueva
	xor a			;585c   ; A a cero, y sin acarreo
	or a			;585d   ; sin acarreo; Z si A es cero
	ret			;585e   ; fin de hay_pared_derecha
hay_pared_derecha_3:
	ld h,(ix+008h)		;585f   ; linea nueva
	call dir_mapa		;5862   ; HL, la loseta donde caen los puntos H y L
	ld a,(hl)			;5865   ; lee el byte que toca
	or a			;5866   ; la loseta del mapa: es cero?
	ret nz			;5867   ; sale de hay_pared_derecha si no es cero
	ld de,00020h		;5868   ; 32: una fila del mapa mas abajo
	add hl,de			;586b   ; la loseta del mapa + 32: una fila del mapa mas abajo
	ld a,(hl)			;586c   ; lee el byte que toca
	or a			;586d   ; la loseta del mapa: es cero?
	ret nz			;586e   ; sale de hay_pared_derecha si no es cero
	ld a,(ix+008h)		;586f   ; linea nueva
	add a,(ix+012h)		;5872   ; alto, en lineas
	ld h,a			;5875   ; linea nueva, a H
	ld a,(0de44h)		;5876   ; dato de paso 1
	ld l,a			;5879   ; dato de paso 1, a L
	call dir_mapa		;587a   ; HL, la loseta donde caen los puntos H y L
	ld a,(hl)			;587d   ; lee el byte que toca
	or a			;587e   ; sin acarreo; Z si A es cero
	ret			;587f   ; fin de hay_pared_derecha
hay_pared_izquierda:		; NZ si algo corta el paso por la izquierda
	ld ix,0dc3ch		;5880   ; la ficha de la nave
	ld a,(0e08dh)		;5884   ; la sala
	ld hl,05c21h		;5887   ; salas con el pozo a la izquierda
	ld c,(hl)			;588a   ; C, de salas con el pozo a la izquierda
	ld b,000h		;588b   ; BC, cuantas salas hay en la lista
	inc hl			;588d   ; HL al byte siguiente de salas con el pozo a la izquierda
	cpir		;588e   ; busca la sala en la lista
	jr nz,hay_pared_izquierda_1		;5890   ; no: adelante, a 0x58A7: columna nueva
	ld ix,0dc3ch		;5892   ; la ficha de la nave
	bit 0,(ix+000h)		;5896   ; nave y base unidas?
	jr z,hay_pared_izquierda_1		;589a   ; si: adelante, a 0x58A7: columna nueva
	ld a,(ix+007h)		;589c   ; columna nueva
	cp 010h		;589f   ; columna nueva: 0x10?
	jr nz,hay_pared_izquierda_1		;58a1   ; no: adelante, a 0x58A7: columna nueva
	ld a,001h		;58a3   ; A = 1: la base no cabe por el pozo
	or a			;58a5   ; sin acarreo; Z si A es cero
	ret			;58a6   ; fin de hay_pared_izquierda
hay_pared_izquierda_1:
	ld a,(ix+007h)		;58a7   ; columna nueva
	bit 0,(ix+000h)		;58aa   ; nave y base unidas?
	jr z,hay_pared_izquierda_2		;58ae   ; si: adelante, a 0x58B2: dato de paso 1
	sub 001h		;58b0   ; columna nueva - 1
hay_pared_izquierda_2:
	ld l,a			;58b2   ; columna nueva, a L
	ld (0de44h),a		;58b3   ; guarda dato de paso 1
	cp 003h		;58b6   ; columna nueva: 3?
	jr nc,hay_pared_izquierda_3		;58b8   ; no: adelante, a 0x58BD: linea nueva
	xor a			;58ba   ; A a cero, y sin acarreo
	or a			;58bb   ; sin acarreo; Z si A es cero
	ret			;58bc   ; fin de hay_pared_izquierda
hay_pared_izquierda_3:
	ld h,(ix+008h)		;58bd   ; linea nueva
	call dir_mapa		;58c0   ; HL, la loseta donde caen los puntos H y L
	ld a,(hl)			;58c3   ; lee el byte que toca
	or a			;58c4   ; la loseta del mapa: es cero?
	ret nz			;58c5   ; sale de hay_pared_izquierda si no es cero
	ld de,00020h		;58c6   ; 32: una fila del mapa mas abajo
	add hl,de			;58c9   ; la loseta del mapa + 32: una fila del mapa mas abajo
	ld a,(hl)			;58ca   ; lee el byte que toca
	or a			;58cb   ; la loseta del mapa: es cero?
	ret nz			;58cc   ; sale de hay_pared_izquierda si no es cero
	ld a,(ix+008h)		;58cd   ; linea nueva
	add a,(ix+012h)		;58d0   ; alto, en lineas
	ld h,a			;58d3   ; linea nueva, a H
	ld a,(0de44h)		;58d4   ; dato de paso 1
	ld l,a			;58d7   ; dato de paso 1, a L
	call dir_mapa		;58d8   ; HL, la loseta donde caen los puntos H y L
	ld a,(hl)			;58db   ; lee el byte que toca
	or a			;58dc   ; sin acarreo; Z si A es cero
	ret			;58dd   ; fin de hay_pared_izquierda
hay_techo:		; NZ si algo corta el paso por arriba
	ld ix,0dc3ch		;58de   ; la ficha de la nave
	bit 0,(ix+000h)		;58e2   ; nave y base unidas?
	jr z,hay_techo_1		;58e6   ; si: adelante, a 0x58EA: columna nueva
	xor a			;58e8   ; A a cero y Z
	ret			;58e9   ; sale con A a cero y Z de hay_techo
hay_techo_1:
	ld l,(ix+007h)		;58ea   ; columna nueva
	ld h,(ix+008h)		;58ed   ; linea nueva
	dec h			;58f0   ; linea nueva - 1
	ret z			;58f1   ; sale de hay_techo si es cero: linea nueva
	dec h			;58f2   ; linea nueva - 1
	ret z			;58f3   ; sale de hay_techo si es cero
	call dir_mapa		;58f4   ; HL, la loseta donde caen los puntos H y L
hay_techo_2:
	ld b,(ix+011h)		;58f7   ; ancho, en columnas dobles
hay_techo_3:
	ld a,(hl)			;58fa   ; lee el byte que toca
	or a			;58fb   ; la loseta del mapa: es cero?
	ret nz			;58fc   ; sale de hay_techo si no es cero
	call columna_siguiente		;58fd   ; Z si se acaba la pantalla
	ret z			;5900   ; sale de hay_techo si columna_siguiente vuelve con Z
	inc hl			;5901   ; HL al byte siguiente, que es el que toca
	djnz hay_techo_3		;5902   ; repite desde 0x58FA, B vueltas: Z si se acaba la pantalla
	ld a,(hl)			;5904   ; lee el byte que toca
	or a			;5905   ; sin acarreo; Z si A es cero
	ret			;5906   ; fin de hay_techo
hay_suelo:		; NZ si algo corta el paso por abajo
	ld ix,0dc3ch		;5907   ; la ficha de la nave
	bit 0,(ix+000h)		;590b   ; nave y base unidas?
	jr z,hay_suelo_1		;590f   ; si: adelante, a 0x5913: columna nueva
	xor a			;5911   ; A a cero y Z
	ret			;5912   ; sale con A a cero y Z de hay_suelo
hay_suelo_1:
	ld l,(ix+007h)		;5913   ; columna nueva
	ld a,(ix+008h)		;5916   ; linea nueva
	add a,(ix+012h)		;5919   ; alto, en lineas
	ld h,a			;591c   ; linea nueva, a H
	call dir_mapa		;591d   ; HL, la loseta donde caen los puntos H y L
	jp hay_techo_2		;5920   ; atras, a 0x58F7: ancho, en columnas dobles
columna_siguiente:		; Z si se acaba la pantalla
	ld a,(0e08eh)		;5923   ; columna de la loseta
	inc a			;5926   ; columna de la loseta + 1
	ld (0e08eh),a		;5927   ; guarda columna de la loseta
	cp 020h		;592a   ; columna de la loseta: 0x20?
	jr c,columna_siguiente_1		;592c   ; si: adelante, a 0x5931
	xor a			;592e   ; A a cero, y sin acarreo
	or a			;592f   ; sin acarreo; Z si A es cero
	ret			;5930   ; fin de columna_siguiente
columna_siguiente_1:
	or a			;5931   ; sin acarreo; Z si A es cero
	ret			;5932   ; fin de columna_siguiente
no_se_mueve_en_x:		; La nave y la base se quedan en su columna
	ld ix,0dc3ch		;5933   ; la ficha de la nave
	ld a,(ix+001h)		;5937   ; columna
	ld (ix+007h),a		;593a   ; guarda columna nueva
	bit 0,(ix+000h)		;593d   ; nave y base unidas?
	ret z			;5941   ; no: sale de no_se_mueve_en_x
	ld a,(ix+022h)		;5942   ; columna de la base
	ld (ix+028h),a		;5945   ; guarda columna nueva de la base
	call apunta_base		;5948   ; guarda la sala y el sitio de la base
	ret			;594b   ; fin de no_se_mueve_en_x
no_se_mueve_en_y:		; La nave y la base se quedan en su linea
	ld ix,0dc3ch		;594c   ; la ficha de la nave
	ld a,(ix+002h)		;5950   ; linea
	ld (ix+008h),a		;5953   ; guarda linea nueva
	bit 0,(ix+000h)		;5956   ; nave y base unidas?
	ret z			;595a   ; no: sale de no_se_mueve_en_y
	ld a,(ix+023h)		;595b   ; linea de la base
	ld (ix+029h),a		;595e   ; guarda linea nueva de la base
	call apunta_base		;5961   ; guarda la sala y el sitio de la base
	ret			;5964   ; fin de no_se_mueve_en_y
anima_una:		; Postura siguiente, de C a B, cada E pasos; con acarreo al cambiar
	inc b			;5965   ; la ultima postura tambien vale
	ld a,(ix+00ch)		;5966   ; postura nueva
	cp c			;5969   ; postura nueva, contra C
	jr c,anima_una_1		;596a   ; si: adelante, a 0x596F: la primera postura
	cp b			;596c   ; postura nueva, contra B
	jr c,anima_una_4		;596d   ; si: adelante, a 0x5986: cuenta de la postura
anima_una_1:
	ld a,c			;596f   ; la primera postura
	or a			;5970   ; A es cero?
	jr z,anima_una_2		;5971   ; si: adelante, a 0x5979: postura nueva
	ld a,(ix+00ch)		;5973   ; postura nueva
	add a,c			;5976   ; postura nueva + C
	jr anima_una_3		;5977   ; adelante, a 0x597D: postura nueva
anima_una_2:
	ld a,(ix+00ch)		;5979   ; postura nueva
	sub b			;597c   ; postura nueva - B
anima_una_3:
	ld (ix+00ch),a		;597d   ; guarda postura nueva
	ld (ix+01ch),000h		;5980   ; cuenta de la postura, a cero
	xor a			;5984   ; A a cero y Z
	ret			;5985   ; sale con A a cero y Z de anima_una
anima_una_4:
	ld a,(ix+01ch)		;5986   ; cuenta de la postura
	cp e			;5989   ; cuenta de la postura, contra E
	jr nc,anima_una_5		;598a   ; no: adelante, a 0x5991: postura nueva
	inc (ix+01ch)		;598c   ; cuenta de la postura, uno mas
	xor a			;598f   ; A a cero y Z
	ret			;5990   ; sale con A a cero y Z de anima_una
anima_una_5:
	ld a,(ix+00ch)		;5991   ; postura nueva
	inc a			;5994   ; postura nueva + 1
	cp b			;5995   ; postura nueva, contra B
	jr nc,anima_una_6		;5996   ; no: adelante, a 0x59A1: la ultima postura, otra vez
	ld (ix+00ch),a		;5998   ; guarda postura nueva
	xor a			;599b   ; A a cero, para cuenta de la postura
	ld (ix+01ch),a		;599c   ; guarda cuenta de la postura
	scf			;599f   ; acarreo: anima_una dice que no
	ret			;59a0   ; sale con acarreo de anima_una
anima_una_6:
	dec b			;59a1   ; la ultima postura, otra vez
	ld a,b			;59a2   ; A, la ultima postura
	ld (ix+00ch),c		;59a3   ; guarda postura nueva
	ld (ix+01ch),000h		;59a6   ; cuenta de la postura, a cero
	scf			;59aa   ; acarreo: anima_una dice que no
	ret			;59ab   ; sale con acarreo de anima_una
azar:		; Un numero al azar en A
	push hl			;59ac   ; guarda HL: hace falta para otra cosa (la semilla del azar)
	push de			;59ad   ; guarda DE: hace falta para otra cosa (la semilla del azar)
	ld de,(0e090h)		;59ae   ; la semilla del azar
	ld h,e			;59b2   ; la semilla del azar, byte bajo, a H
	ld l,0fdh		;59b3   ; la semilla por 256, que luego pierde tres veces lo que habia: por 253
	ld a,d			;59b5   ; la semilla del azar, byte alto, a A
	sbc hl,de		;59b6   ; HL - la semilla del azar
	sbc a,000h		;59b8   ; la semilla del azar, byte alto - 0, con el acarreo
	sbc hl,de		;59ba   ; HL - la semilla del azar
	sbc a,000h		;59bc   ; la semilla del azar, byte alto - 0, con el acarreo
	ld e,a			;59be   ; la semilla del azar, byte alto, a E
	ld d,000h		;59bf   ; lo que se ha llevado la resta
	sbc hl,de		;59c1   ; HL - DE
	jr nc,azar_1		;59c3   ; no: adelante, a 0x59C6: la semilla del azar
	inc hl			;59c5   ; HL al byte siguiente, para la proxima
azar_1:
	ld (0e090h),hl		;59c6   ; guarda la semilla del azar
	ld a,l			;59c9   ; la semilla por 256, a A
	pop de			;59ca   ; DE otra vez, como en 0x59AD
	pop hl			;59cb   ; HL otra vez, como en 0x59AC
	ret			;59cc   ; fin de azar
mueve_enemigo:		; Anima al enemigo y llama a la rutina de su guion
	ld a,(ix+005h)		;59cd   ; tipo
	cp 02ah		;59d0   ; tipo: el canon?
	jp z,g_canon		;59d2   ; si: el canon del suelo
	cp 020h		;59d5   ; tipo: la bombilla que suelta la bola?
	jr nz,mueve_enemigo_1		;59d7   ; no: adelante, a 0x59DD: su guion
	call ya_hay_bola		;59d9   ; acarreo si ya hay una cayendo
	ret c			;59dc   ; sale de mueve_enemigo si ya_hay_bola vuelve con C
mueve_enemigo_1:
	ld l,(ix+01dh)		;59dd   ; su guion
	ld h,(ix+01eh)		;59e0   ; su guion, byte alto
	push hl			;59e3   ; guarda HL, que saldra en IY
	ld e,(hl)			;59e4   ; cuadros por postura para anima_una
	bit 7,(ix+01ah)		;59e5   ; mira el bit 7: velocidad en X
	jr z,mueve_enemigo_2		;59e9   ; si: adelante, a 0x59ED: la primera
	inc hl			;59eb   ; HL al byte siguiente, para la proxima
	inc hl			;59ec   ; HL al byte siguiente, para la proxima
mueve_enemigo_2:
	inc hl			;59ed   ; HL al byte siguiente: la primera
	ld c,(hl)			;59ee   ; la primera
	inc hl			;59ef   ; HL al byte siguiente: la ultima
	ld b,(hl)			;59f0   ; la ultima
	call anima_una		;59f1   ; postura siguiente, de C a B, cada E pasos
	pop iy		;59f4   ; IY, con lo que habia en HL
	ret nc			;59f6   ; sale de mueve_enemigo si no hay acarreo: postura siguiente, de C a B, cada E pasos
	ld de,00005h		;59f7   ; 5: para sumarlo
	add iy,de		;59fa   ; IY, 5 mas: a lo que sigue
	ld l,(iy+000h)		;59fc   ; la rutina de su guion
	ld h,(iy+001h)		;59ff   ; la rutina, byte alto
	jp (hl)			;5a02   ; salta a donde diga HL

; ----------------------------------------------------------------------
; DATOS suelto_3: Un ret que nadie ejecuta
;   0x5a03..0x5a04  (1 bytes)
DATA_suelto_3:
	defb 0c9h	; 5a03

; ======================================================================
; CODIGO 0x5a04..0x5c02  (510 bytes)
; ======================================================================


multiplica:		; HL = A x DE
	ld hl,00000h		;5a04   ; 0: a lo que se suma
	ld b,008h		;5a07   ; 8 vueltas
multiplica_1:
	rra			;5a09   ; A: a la derecha: el bit 0 sale al acarreo
	jr nc,multiplica_2		;5a0a   ; no: adelante, a 0x5A0D
	add hl,de			;5a0c   ; 0: a lo que se suma + DE
multiplica_2:
	rl e		;5a0d   ; E: a la izquierda, con el acarreo
	rl d		;5a0f   ; D: a la izquierda, con el acarreo
	djnz multiplica_1		;5a11   ; repite desde 0x5A09, 8 vueltas
	ret			;5a13   ; fin de multiplica
divide:		; HL = HL entre C
	xor a			;5a14   ; A a cero, y sin acarreo
	or c			;5a15   ; entre cero no se puede
	jr z,divide_3		;5a16   ; si: adelante, a 0x5A3D: entre cero: lo mayor que hay
	ld b,010h		;5a18   ; 16 vueltas
	ld de,00000h		;5a1a   ; el resto, a cero
	or a			;5a1d   ; sin acarreo: entra un cero en el bit 0
divide_1:
	rl l		;5a1e   ; L: a la izquierda, con el acarreo
	rl h		;5a20   ; H: a la izquierda, con el acarreo
	rl e		;5a22   ; el resto, a cero, byte bajo: a la izquierda, con el acarreo
	rl d		;5a24   ; el resto, a cero, byte alto: a la izquierda, con el acarreo
	push hl			;5a26   ; guarda HL: hace falta para otra cosa (0 vueltas)
	push bc			;5a27   ; guarda BC: hace falta para otra cosa (0 vueltas)
	ld b,000h		;5a28   ; 0 vueltas
	ld h,d			;5a2a   ; HL, el resto
	ld l,e			;5a2b   ; y su byte bajo
	or a			;5a2c   ; sin acarreo, para restar bien
	sbc hl,bc		;5a2d   ; HL - BC
	ccf			;5a2f   ; el acarreo, del reves: ahora avisa de lo contrario
	jr nc,divide_2		;5a30   ; no: adelante, a 0x5A34
	ld d,h			;5a32   ; cabe: el resto baja
	ld e,l			;5a33   ; y su byte bajo
divide_2:
	pop bc			;5a34   ; BC otra vez, como en 0x5A27
	pop hl			;5a35   ; HL otra vez, como en 0x5A26
	djnz divide_1		;5a36   ; repite desde 0x5A1E, 16 vueltas
	rl l		;5a38   ; L: a la izquierda, con el acarreo
	rl h		;5a3a   ; H: a la izquierda, con el acarreo
	ret			;5a3c   ; fin de divide
divide_3:
	ld hl,0ffffh		;5a3d   ; entre cero: lo mayor que hay
	ret			;5a40   ; fin de divide
laser_da_en_algo:		; Mira si el disparo toca a alguien, y lo revienta
	push iy		;5a41   ; guarda IY mientras llama a punta_dentro
	push ix		;5a43   ; IX pasa a IY
	pop iy		;5a45   ; y ya esta en IY
	push ix		;5a47   ; guarda IX mientras llama a punta_dentro
	push de			;5a49   ; guarda DE mientras llama a punta_dentro
	push bc			;5a4a   ; guarda BC mientras llama a punta_dentro
	ld ix,0dc5dh		;5a4b   ; la ficha de la base
	ld de,00021h		;5a4f   ; 33 bytes por ficha
	ld b,00ch		;5a52   ; 12 vueltas
laser_da_en_algo_1:
	bit 7,(ix+000h)		;5a54   ; viva?
	jr z,laser_da_en_algo_2		;5a58   ; si: adelante, a 0x5A67
	push ix		;5a5a   ; guarda IX mientras llama a punta_dentro
	push de			;5a5c   ; guarda DE mientras llama a punta_dentro
	push bc			;5a5d   ; guarda BC mientras llama a punta_dentro
	call punta_dentro		;5a5e   ; Z si la punta del laser cae dentro de la ficha
	pop bc			;5a61   ; BC otra vez, como en 0x5A5D
	pop de			;5a62   ; DE otra vez, como en 0x5A5C
	pop ix		;5a63   ; IX otra vez, como en 0x5A5A
	jr z,laser_da_en_algo_4		;5a65   ; si: adelante, a 0x5A72: tipo
laser_da_en_algo_2:
	add ix,de		;5a67   ; IX + DE
	djnz laser_da_en_algo_1		;5a69   ; repite desde 0x5A54, 12 vueltas: viva
laser_da_en_algo_3:
	pop bc			;5a6b   ; BC otra vez, como en 0x5A4A
	pop de			;5a6c   ; DE otra vez, como en 0x5A49
	pop ix		;5a6d   ; IX otra vez, como en 0x5A47
	pop iy		;5a6f   ; IY otra vez, como en 0x5A41
	ret			;5a71   ; fin de laser_da_en_algo
laser_da_en_algo_4:
	ld a,(ix+005h)		;5a72   ; tipo
	cp 001h		;5a75   ; tipo: la base?
	jr nz,laser_da_en_algo_5		;5a77   ; no: adelante, a 0x5A7E: los tipos a los que no hace nada el laser
	call base_perdida		;5a79   ; un laser ha dado a la base
	jr laser_da_en_algo_6		;5a7c   ; adelante, a 0x5AB3
laser_da_en_algo_5:
	ld hl,05c02h		;5a7e   ; los tipos a los que no hace nada el laser
	ld c,(hl)			;5a81   ; C, de los tipos a los que no hace nada el laser
	ld b,000h		;5a82   ; tipo: la nave
	inc hl			;5a84   ; HL al byte siguiente de los tipos a los que no hace nada el laser
	cpir		;5a85   ; busca el tipo en la lista
	jr z,laser_da_en_algo_3		;5a87   ; si: atras, a 0x5A6B
	cp 006h		;5a89   ; tipo: los ladrillos rojos?
	jr z,laser_da_en_algo_7		;5a8b   ; si: adelante, a 0x5ABA: postura
	ld b,(ix+005h)		;5a8d   ; tipo
	ld c,(ix+006h)		;5a90   ; postura
	ld (ix+00bh),002h		;5a93   ; tipo nuevo: 2
	ld (ix+00ch),000h		;5a97   ; postura nueva, a cero
	ld de,068c1h		;5a9b   ; el guion de reventar
	ld (ix+01dh),e		;5a9e   ; guarda su guion
	ld (ix+01eh),d		;5aa1   ; guarda su guion, byte alto
	ld (ix+01ch),000h		;5aa4   ; cuenta de la postura, a cero
	call da_puntos		;5aa8   ; suma los puntos del tipo B
	ld hl,0d6d8h		;5aab   ; el efecto de reventar
	ld a,002h		;5aae   ; en que canal: 2
	call pon_canal		;5ab0   ; la partitura HL en el canal A
laser_da_en_algo_6:
	pop bc			;5ab3   ; saca BC, que se guardo antes de llegar aqui
	pop de			;5ab4   ; saca DE, que se guardo antes de llegar aqui
	pop ix		;5ab5   ; saca IX, que se guardo antes de llegar aqui
	pop iy		;5ab7   ; saca IY, que se guardo antes de llegar aqui
	ret			;5ab9   ; fin de laser_da_en_algo
laser_da_en_algo_7:
	ld a,(ix+006h)		;5aba   ; postura
	or a			;5abd   ; postura: es cero?
	jr nz,laser_da_en_algo_8		;5abe   ; no: adelante, a 0x5AF0: tipo nuevo: 7
	ld a,(ix+001h)		;5ac0   ; columna
	sub 002h		;5ac3   ; columna - 2
	ld (ix+007h),a		;5ac5   ; guarda columna nueva
	ld (ix+00bh),007h		;5ac8   ; tipo nuevo: 7
	ld (ix+00ch),000h		;5acc   ; postura nueva, a cero
	ld (ix+01ch),000h		;5ad0   ; cuenta de la postura, a cero
	ld de,068c1h		;5ad4   ; el guion de reventar
	ld (ix+01dh),e		;5ad7   ; guarda su guion
	ld (ix+01eh),d		;5ada   ; guarda su guion, byte alto
	ld l,(ix+007h)		;5add   ; columna nueva
	ld h,(ix+008h)		;5ae0   ; linea nueva
	call dir_mapa		;5ae3   ; HL, la loseta donde caen los puntos H y L
	ld (hl),000h		;5ae6   ; 0, en la loseta del mapa
	ld de,00020h		;5ae8   ; 32: una fila del mapa mas abajo
	add hl,de			;5aeb   ; la loseta del mapa + 32: una fila del mapa mas abajo
	ld (hl),000h		;5aec   ; 0, en la loseta del mapa
	jr laser_da_en_algo_9		;5aee   ; adelante, a 0x5B18: el efecto de reventar
laser_da_en_algo_8:
	ld (ix+00bh),007h		;5af0   ; tipo nuevo: 7
	ld (ix+00ch),000h		;5af4   ; postura nueva, a cero
	ld (ix+01ch),000h		;5af8   ; cuenta de la postura, a cero
	ld de,068c1h		;5afc   ; el guion de reventar
	ld (ix+01dh),e		;5aff   ; guarda su guion
	ld (ix+01eh),d		;5b02   ; guarda su guion, byte alto
	ld l,(ix+007h)		;5b05   ; columna nueva
	inc l			;5b08   ; columna nueva + 1
	inc l			;5b09   ; columna nueva + 1
	ld h,(ix+008h)		;5b0a   ; linea nueva
	call dir_mapa		;5b0d   ; HL, la loseta donde caen los puntos H y L
	ld (hl),000h		;5b10   ; 0, en la loseta del mapa
	ld de,00020h		;5b12   ; 32: una fila del mapa mas abajo
	add hl,de			;5b15   ; la loseta del mapa + 32: una fila del mapa mas abajo
	ld (hl),000h		;5b16   ; 0, en la loseta del mapa
laser_da_en_algo_9:
	ld hl,0d6d8h		;5b18   ; el efecto de reventar
	ld a,002h		;5b1b   ; en que canal: 2
	call pon_canal		;5b1d   ; la partitura HL en el canal A
	pop bc			;5b20   ; saca BC, que se guardo antes de llegar aqui
	pop de			;5b21   ; saca DE, que se guardo antes de llegar aqui
	pop ix		;5b22   ; saca IX, que se guardo antes de llegar aqui
	pop iy		;5b24   ; saca IY, que se guardo antes de llegar aqui
	ret			;5b26   ; fin de laser_da_en_algo
punta_dentro:		; Z si la punta del laser cae dentro de la ficha
	ld a,(0de44h)		;5b27   ; dato de paso 1
	or a			;5b2a   ; dato de paso 1: es cero?
	jr z,punta_dentro_1		;5b2b   ; si: adelante, a 0x5B32: columna de la punta
	ld e,(iy+001h)		;5b2d   ; columna de la cola
	jr punta_dentro_2		;5b30   ; adelante, a 0x5B35: columna
punta_dentro_1:
	ld e,(iy+000h)		;5b32   ; columna de la punta
punta_dentro_2:
	sla e		;5b35   ; columna de la punta: x 2
	inc e			;5b37   ; columna de la punta + 1
	ld a,(ix+001h)		;5b38   ; columna
	ld b,a			;5b3b   ; columna, a B
	add a,(ix+011h)		;5b3c   ; ancho, en columnas dobles
	add a,(ix+011h)		;5b3f   ; ancho, en columnas dobles
	ld c,a			;5b42   ; columna, a C
	call entre_b_y_c		;5b43   ; Z si E esta entre B y C
	ret nz			;5b46   ; sale de punta_dentro si entre_b_y_c vuelve con NZ
	ld e,(iy+006h)		;5b47   ; linea
	ld a,(ix+002h)		;5b4a   ; linea
	ld b,a			;5b4d   ; linea, a B
	add a,(ix+012h)		;5b4e   ; alto, en lineas
	ld c,a			;5b51   ; linea, a C
	call entre_b_y_c		;5b52   ; Z si E esta entre B y C
	ret			;5b55   ; fin de punta_dentro
entre_b_y_c:		; Z si E esta entre B y C
	ld a,e			;5b56   ; lo que se mira
	cp b			;5b57   ; pasa del principio?
	ret c			;5b58   ; sale de entre_b_y_c si no llega
	ret z			;5b59   ; sale de entre_b_y_c si es cero: lo que se mira
	ld a,e			;5b5a   ; otra vez lo que se mira
	cp c			;5b5b   ; no llega al final?
	ret nc			;5b5c   ; sale de entre_b_y_c si pasa de ahi, o es igual
	xor a			;5b5d   ; A a cero, y sin acarreo
	or a			;5b5e   ; sin acarreo; Z si A es cero
	ret			;5b5f   ; fin de entre_b_y_c
nada_2:		; Un ret: no hace nada
	ret			;5b60   ; aqui debia de haber algo: no hace nada
choca_con_alguien:		; Sin acarreo si la nave toca a un enemigo
	ld ix,0dc7eh		;5b61   ; las fichas de los enemigos
	ld b,00ah		;5b65   ; 10 vueltas
	ld de,00021h		;5b67   ; 33 bytes por ficha
choca_con_alguien_1:
	bit 7,(ix+000h)		;5b6a   ; viva?
	jr z,choca_con_alguien_2		;5b6e   ; si: adelante, a 0x5B8F
	ld a,(ix+005h)		;5b70   ; tipo
	cp 002h		;5b73   ; tipo: reventando?
	jr z,choca_con_alguien_2		;5b75   ; si: adelante, a 0x5B8F
	cp 007h		;5b77   ; tipo: humo?
	jr z,choca_con_alguien_2		;5b79   ; si: adelante, a 0x5B8F
	cp 017h		;5b7b   ; tipo: la base reventando?
	jr z,choca_con_alguien_2		;5b7d   ; si: adelante, a 0x5B8F
	push ix		;5b7f   ; guarda IX mientras llama a se_tocan
	push de			;5b81   ; guarda DE mientras llama a se_tocan
	push bc			;5b82   ; guarda BC mientras llama a se_tocan
	ld iy,0dc3ch		;5b83   ; la ficha de la nave
	call se_tocan		;5b87   ; sin acarreo si se cortan los rectangulos de IX e IY
	pop bc			;5b8a   ; BC otra vez, como en 0x5B82
	pop de			;5b8b   ; DE otra vez, como en 0x5B81
	pop ix		;5b8c   ; IX otra vez, como en 0x5B7F
	ret nc			;5b8e   ; sale de choca_con_alguien si no hay acarreo
choca_con_alguien_2:
	add ix,de		;5b8f   ; IX + DE
	djnz choca_con_alguien_1		;5b91   ; repite desde 0x5B6A, 10 vueltas: viva
	scf			;5b93   ; acarreo: choca_con_alguien dice que no
	ret			;5b94   ; sale con acarreo de choca_con_alguien
se_tocan:		; Sin acarreo si se cortan los rectangulos de IX e IY
	ld a,(ix+007h)		;5b95   ; columna nueva
	add a,(ix+011h)		;5b98   ; ancho, en columnas dobles
	add a,(ix+011h)		;5b9b   ; ancho, en columnas dobles
	cp (iy+007h)		;5b9e   ; columna nueva
	ret c			;5ba1   ; sale de se_tocan si es menor (columna nueva)
	ld a,(iy+007h)		;5ba2   ; columna nueva
	add a,(iy+011h)		;5ba5   ; ancho, en columnas dobles
	cp (ix+007h)		;5ba8   ; columna nueva
	ret c			;5bab   ; sale de se_tocan si es menor (columna nueva)
	ld a,(ix+008h)		;5bac   ; linea nueva
	add a,(ix+012h)		;5baf   ; alto, en lineas
	cp (iy+008h)		;5bb2   ; linea nueva
	ret c			;5bb5   ; sale de se_tocan si es menor (linea nueva)
	ld a,(iy+008h)		;5bb6   ; linea nueva
	add a,(iy+012h)		;5bb9   ; alto, en lineas
	cp (ix+008h)		;5bbc   ; linea nueva
	ret			;5bbf   ; fin de se_tocan
choca_entre_ellos:		; Acarreo si el enemigo toca a otro; si es la base, la pierde
	push hl			;5bc0   ; guarda HL mientras llama a se_tocan
	push de			;5bc1   ; guarda DE mientras llama a se_tocan
	push bc			;5bc2   ; guarda BC mientras llama a se_tocan
	push iy		;5bc3   ; guarda IY mientras llama a se_tocan
	ld b,00bh		;5bc5   ; 11 vueltas
	ld iy,0dc5dh		;5bc7   ; la ficha de la base
	ld de,00021h		;5bcb   ; 33: una fila mas arriba
choca_entre_ellos_1:
	push ix		;5bce   ; guarda IX, que saldra en HL
	push iy		;5bd0   ; IY pasa a DE
	pop de			;5bd2   ; y ya esta en DE
	pop hl			;5bd3   ; HL, con lo que habia en IX
	or a			;5bd4   ; sin acarreo, para restar bien
	sbc hl,de		;5bd5   ; HL - DE
	jr z,choca_entre_ellos_2		;5bd7   ; si: adelante, a 0x5BE4
	bit 7,(iy+000h)		;5bd9   ; viva?
	jr z,choca_entre_ellos_2		;5bdd   ; si: adelante, a 0x5BE4
	call se_tocan		;5bdf   ; sin acarreo si se cortan los rectangulos de IX e IY
	jr nc,choca_entre_ellos_4		;5be2   ; no: adelante, a 0x5BF2: tipo
choca_entre_ellos_2:
	ld de,00021h		;5be4   ; 33: para sumarlo
	add iy,de		;5be7   ; IY, 33 mas: a lo que sigue
	djnz choca_entre_ellos_1		;5be9   ; repite desde 0x5BCE, 11 vueltas
	scf			;5beb   ; acarreo: choca_entre_ellos dice que no
choca_entre_ellos_3:
	pop iy		;5bec   ; IY otra vez, como en 0x5BC3
	pop bc			;5bee   ; BC otra vez, como en 0x5BC2
	pop de			;5bef   ; DE otra vez, como en 0x5BC1
	pop hl			;5bf0   ; HL otra vez, como en 0x5BC0
	ret			;5bf1   ; fin de choca_entre_ellos
choca_entre_ellos_4:
	ld a,(iy+005h)		;5bf2   ; tipo
	cp 001h		;5bf5   ; tipo: la base?
	jr nz,choca_entre_ellos_5		;5bf7   ; no: adelante, a 0x5BFF
	call base_perdida		;5bf9   ; un laser ha dado a la base
	scf			;5bfc   ; acarreo: choca_entre_ellos dice que no
	jr choca_entre_ellos_3		;5bfd   ; atras, a 0x5BEC
choca_entre_ellos_5:
	or a			;5bff   ; tipo: es cero?
	jr choca_entre_ellos_3		;5c00   ; atras, a 0x5BEC

; ----------------------------------------------------------------------
; DATOS no_les_hace_nada: Los 11 tipos a los que no hace nada el laser
;   0x5c02..0x5c0e  (12 bytes)
DATA_no_les_hace_nada:
	defb 00bh,002h,007h,00bh,011h,012h,017h,020h,028h,029h,02ah,02bh	; 5c02  ....... ()*+

; ----------------------------------------------------------------------
; DATOS teclas: Las seis teclas: bit y fila de ESC, ESPACIO, P, O, A y Q
;   0x5c0e..0x5c1b  (13 bytes)
DATA_teclas:
	defb 006h,004h,007h,001h,008h,020h,004h,010h,004h,040h,002h,040h,004h	; 5c0e  ..... ...@.@.

; ----------------------------------------------------------------------
; DATOS pozo_a_la_derecha: Salas con el pozo a la derecha: cuantas y cuales
;   0x5c1b..0x5c21  (6 bytes)
DATA_pozo_a_la_derecha:
	defb 005h,008h,016h,024h,032h,03eh	; 5c1b

; ----------------------------------------------------------------------
; DATOS pozo_a_la_izquierda: Salas con el pozo a la izquierda: cuantas y
;   cuales
;   0x5c21..0x5c27  (6 bytes)
DATA_pozo_a_la_izquierda:
	defb 005h,00fh,01dh,02bh,037h,046h	; 5c21

; ----------------------------------------------------------------------
; DATOS tabla_salas: Donde esta la ficha de cada sala; la 0 es la del titulo
;   0x5c27..0x5cef  (200 bytes)
DATA_tabla_salas:
	defb 05fh,05dh,06ch,05dh,079h,05dh,094h,05dh,0afh,05dh,0dfh,05dh,0fah,05dh,01ch,05eh	; 5c27  _]l]y].].].].].^
	defb 039h,05eh,03fh,05eh,07dh,05eh,098h,05eh,0bah,05eh,0dch,05eh,0f7h,05eh,01bh,05fh	; 5c37  9^?^}^.^.^.^.^._
	defb 021h,05fh,043h,05fh,065h,05fh,080h,05fh,09bh,05fh,0bdh,05fh,0e1h,05fh,0e7h,05fh	; 5c47  !_C_e_._._._._._
	defb 009h,060h,040h,060h,05bh,060h,07dh,060h,09fh,060h,0bch,060h,0c2h,060h,0f2h,060h	; 5c57  .`@`[`}`.`.`.`.`
	defb 014h,061h,02fh,061h,058h,061h,081h,061h,09eh,061h,0a4h,061h,0cdh,061h,0efh,061h	; 5c67  .a/aXa.a.a.a.a.a
	defb 00ah,062h,02ch,062h,047h,062h,080h,062h,086h,062h,0a8h,062h,0cah,062h,0d7h,062h	; 5c77  .b,bGb.b.b.b.b.b
	defb 0f2h,062h,014h,063h,038h,063h,03eh,063h,060h,063h,07bh,063h,09dh,063h,0c1h,063h	; 5c87  .b.c8c>c`c{c.c.c
	defb 0c7h,063h,0e2h,063h,0fdh,063h,034h,064h,04fh,064h,06ah,064h,087h,064h,094h,064h	; 5c97  .c.c.c4dOdjd.d.d
	defb 0b6h,064h,0d8h,064h,0f3h,064h,00eh,065h,037h,065h,077h,065h,07fh,065h,085h,065h	; 5ca7  .d.d.d.e7ewe.e.e
	defb 099h,065h,0adh,065h,0c8h,065h,0e3h,065h,005h,066h,027h,066h,042h,066h,056h,066h	; 5cb7  .e.e.e.e.f'fBfVf
	defb 071h,066h,085h,066h,0aeh,066h,0c2h,066h,0ddh,066h,0f8h,066h,00ch,067h,027h,067h	; 5cc7  qf.f.f.f.f.f.g'g
	defb 03bh,067h,056h,067h,063h,067h,085h,067h,000h,0c0h,00ch,0cch,030h,0f0h,03ch,0fch	; 5cd7  ;gVgcg.g....0.<.
	defb 003h,0c3h,00fh,0cfh,033h,0f3h,03fh,0ffh	; 5ce7  ....3.?.

; ----------------------------------------------------------------------
; DATOS puntos: Los puntos de cada tipo, en BCD: 100 mas por cada dos tipos
;   0x5cef..0x5d27  (56 bytes)
DATA_puntos:
	defb 000h,001h,000h,002h,000h,003h,000h,004h,000h,005h,000h,006h,000h,007h,000h,008h	; 5cef  ................
	defb 000h,009h,000h,010h,000h,011h,000h,012h,000h,013h,000h,014h,000h,015h,000h,016h	; 5cff  ................
	defb 000h,017h,000h,018h,000h,019h,000h,020h,000h,021h,000h,022h,000h,023h,000h,024h	; 5d0f  ....... .!.".#.$
	defb 000h,025h,000h,026h,000h,027h,000h,028h	; 5d1f  .%.&.'.(

; ----------------------------------------------------------------------
; DATOS entradas: Las 11 salas en las que se vuelve a empezar, y 0xFF
;   0x5d27..0x5d33  (12 bytes)
DATA_entradas:
	defb 001h,008h,00fh,016h,01dh,024h,02bh,032h,037h,03eh,046h,0ffh	; 5d27  .....$+27>F.

; ----------------------------------------------------------------------
; DATOS trampillas: Las nueve salas con trampilla; detras, donde se escriben
;   los puntos, el record, la fuerza y el nivel
;   0x5d33..0x5d48  (21 bytes)
DATA_trampillas:
	defb 009h,009h,00bh,018h,01ah,01fh,025h,026h,02dh,041h,00ah,004h,009h,011h,018h,01eh	; 5d33  ......%&-A......
	defb 021h,022h,02ah,03ah,044h	; 5d43

; ----------------------------------------------------------------------
; DATOS marcador: Donde se escribe cada cosa del marcador, y las cifras del
;   nivel y las vidas
;   0x5d48..0x5d58  (16 bytes)
DATA_marcador:
	defb 015h,008h,017h,015h,00ch,014h,00eh,013h,030h,030h,000h,018h,014h,039h,039h,000h	; 5d48  ........00...99.

; ----------------------------------------------------------------------
; DATOS sitio_de_la_base: Donde esta la base: sala, tipo, postura, columna,
;   linea y nivel
;   0x5d58..0x5d5f  (7 bytes)
DATA_sitio_de_la_base:
	defb 001h,001h,000h,01dh,068h,000h,000h	; 5d58

; ----------------------------------------------------------------------
; DATOS fichas_salas: La ficha de cada sala: cuatro salidas (arriba, derecha,
;   abajo, izquierda), cuantos enemigos, siete bytes de cada uno, cuantas
;   rutinas y sus direcciones
;   0x5d5f..0x678d  (2606 bytes)
DATA_fichas_salas:
	defb 000h,000h,000h,000h,001h,000h,02dh,000h,028h,068h,0b7h,067h,000h,000h,002h,000h	; 5d5f  ......-.(h.g....
	defb 000h,001h,080h,000h,000h,01eh,028h,09bh,067h,000h,000h,003h,000h,001h,003h,000h	; 5d6f  ......(.g.......
	defb 01eh,000h,020h,03ch,0ach,068h,000h,003h,000h,018h,028h,0b0h,067h,000h,004h,000h	; 5d7f  .. <.h....(.g...
	defb 017h,050h,0beh,067h,000h,000h,004h,000h,002h,003h,000h,004h,000h,033h,038h,0beh	; 5d8f  .P.g.........38.
	defb 067h,000h,005h,000h,017h,050h,0d3h,067h,000h,004h,000h,010h,028h,0beh,067h,000h	; 5d9f  g....P.g....(.g.
	defb 00bh,005h,000h,003h,006h,000h,003h,000h,004h,014h,0b0h,067h,000h,006h,000h,02eh	; 5daf  ...........g....
	defb 040h,0b7h,067h,000h,006h,000h,02eh,050h,0b7h,067h,000h,006h,000h,02eh,060h,0b7h	; 5dbf  @.g....P.g....`.
	defb 067h,000h,00dh,000h,036h,030h,0b0h,067h,000h,011h,000h,016h,030h,0fdh,067h,000h	; 5dcf  g...60.g....0.g.
	defb 000h,006h,000h,004h,003h,000h,008h,000h,00eh,040h,0d3h,067h,000h,00fh,000h,02bh	; 5ddf  .........@.g...+
	defb 036h,09bh,067h,000h,019h,000h,033h,036h,0b3h,068h,000h,009h,007h,000h,005h,004h	; 5def  6.g...36.h......
	defb 000h,009h,000h,02bh,03ah,0d3h,067h,000h,018h,000h,010h,028h,0dah,067h,000h,01ah	; 5dff  ...+:.g....(.g..
	defb 000h,01ch,040h,09bh,067h,000h,011h,000h,018h,030h,00bh,068h,000h,008h,000h,000h	; 5e0f  ..@.g....0.h....
	defb 006h,003h,000h,00ah,000h,00ch,036h,0beh,067h,000h,018h,000h,019h,036h,0b0h,067h	; 5e1f  ......6.g....6.g
	defb 000h,00ah,000h,026h,036h,0beh,067h,001h,072h,054h,000h,000h,007h,009h,000h,000h	; 5e2f  ...&6.g.rT......
	defb 000h,008h,006h,00ah,008h,040h,02ch,000h,01ch,078h,0b7h,067h,000h,006h,001h,028h	; 5e3f  .....@,..x.g...(
	defb 020h,0cch,067h,000h,006h,001h,028h,030h,0cch,067h,000h,006h,001h,028h,040h,0cch	; 5e4f   .g...(0.g...(@.
	defb 067h,000h,006h,001h,028h,050h,0cch,067h,000h,006h,001h,028h,060h,0cch,067h,000h	; 5e5f  g...(P.g...(`.g.
	defb 00ch,000h,009h,046h,0c5h,067h,000h,00dh,000h,02eh,032h,0b0h,067h,000h,000h,009h	; 5e6f  ...F.g....2.g...
	defb 000h,00bh,003h,000h,00eh,000h,028h,046h,09bh,067h,000h,013h,000h,018h,046h,0beh	; 5e7f  ......(F.g....F.
	defb 067h,000h,025h,000h,020h,032h,0b3h,068h,000h,000h,00ah,004h,00ch,004h,040h,02ch	; 5e8f  g.%. 2.h......@,
	defb 000h,01ch,078h,0b7h,067h,000h,00fh,000h,006h,032h,0c5h,067h,000h,00ah,000h,01ch	; 5e9f  ..x.g....2.g....
	defb 037h,09bh,067h,000h,01eh,000h,024h,041h,0b3h,068h,000h,000h,00bh,000h,00dh,004h	; 5eaf  7.g...$A.h......
	defb 000h,01ch,000h,02bh,036h,0beh,067h,000h,01fh,000h,01bh,036h,0b0h,067h,000h,01dh	; 5ebf  ...+6.g....6.g..
	defb 000h,023h,060h,0beh,067h,000h,013h,000h,010h,032h,0b0h,067h,000h,000h,00ch,000h	; 5ecf  .#`.g....2.g....
	defb 00eh,003h,000h,012h,000h,012h,018h,0e1h,067h,000h,008h,000h,008h,046h,0dah,067h	; 5edf  ........g....F.g
	defb 000h,00bh,000h,020h,03ch,0dah,067h,000h,00fh,00dh,000h,000h,004h,000h,00ch,000h	; 5eef  ... <.g.........
	defb 008h,046h,0c5h,067h,000h,00dh,000h,014h,028h,0beh,067h,000h,00ah,000h,01ch,032h	; 5eff  .F.g....(.g....2
	defb 0b0h,067h,000h,010h,000h,028h,060h,09bh,067h,001h,05bh,054h,000h,010h,00eh,000h	; 5f0f  .g...(`.g.[T....
	defb 000h,000h,000h,011h,000h,00fh,004h,000h,020h,000h,038h,008h,0bah,068h,000h,012h	; 5f1f  ........ .8..h..
	defb 000h,00ch,018h,0e1h,067h,000h,012h,000h,032h,068h,0efh,067h,000h,021h,000h,018h	; 5f2f  ....g...2h.g.!..
	defb 050h,0beh,067h,000h,01ah,012h,000h,010h,004h,000h,006h,000h,02eh,040h,0b7h,067h	; 5f3f  P.g..........@.g
	defb 000h,006h,000h,02eh,050h,0b7h,067h,000h,006h,000h,02eh,060h,0b7h,067h,000h,010h	; 5f4f  ....P.g....`.g..
	defb 000h,010h,01eh,0c5h,067h,000h,000h,013h,000h,011h,003h,000h,00fh,000h,018h,028h	; 5f5f  ....g..........(
	defb 09bh,067h,000h,00dh,000h,030h,028h,0b0h,067h,000h,00dh,000h,018h,060h,0beh,067h	; 5f6f  .g...0(.g....`.g
	defb 000h,018h,014h,000h,012h,003h,000h,011h,000h,01ah,038h,043h,068h,000h,004h,000h	; 5f7f  ..........8Ch...
	defb 018h,046h,0beh,067h,000h,016h,000h,028h,04bh,0d3h,067h,000h,000h,015h,000h,013h	; 5f8f  .F.g...(K.g.....
	defb 004h,000h,00eh,000h,008h,010h,09bh,067h,000h,010h,000h,014h,03ch,0c5h,067h,000h	; 5f9f  .......g....<.g.
	defb 01ah,000h,020h,03ch,09bh,067h,000h,005h,000h,030h,03ch,0beh,067h,000h,016h,000h	; 5faf  .. <.g...0<.g...
	defb 000h,014h,004h,000h,020h,000h,004h,008h,0bah,068h,000h,019h,000h,020h,03ch,0b3h	; 5fbf  .... ....h... <.
	defb 068h,000h,01ch,000h,028h,03ch,0d3h,067h,000h,013h,000h,018h,028h,0beh,067h,001h	; 5fcf  h...(<.g....(.g.
	defb 072h,054h,000h,000h,015h,017h,000h,000h,000h,016h,000h,018h,004h,000h,020h,000h	; 5fdf  rT............ .
	defb 00eh,008h,0bah,068h,000h,016h,000h,008h,060h,0dah,067h,000h,009h,000h,020h,046h	; 5fef  ...h....`.g... F
	defb 0beh,067h,000h,00ah,000h,038h,019h,0b0h,067h,000h,000h,017h,013h,019h,007h,040h	; 5fff  .g...8..g......@
	defb 02ch,000h,01ch,078h,0b7h,067h,000h,006h,001h,02ah,020h,0cch,067h,000h,006h,001h	; 600f  ,..x.g...* .g...
	defb 02ah,030h,0cch,067h,000h,006h,001h,02ah,040h,0cch,067h,000h,006h,001h,02ah,050h	; 601f  *0.g...*@.g...*P
	defb 0cch,067h,000h,006h,001h,02ah,060h,0cch,067h,000h,00bh,000h,008h,03ch,0dah,067h	; 602f  .g...*`.g....<.g
	defb 000h,000h,018h,000h,01ah,003h,000h,004h,000h,00eh,048h,0b0h,067h,000h,024h,000h	; 603f  ..........H.g.$.
	defb 020h,046h,0beh,067h,000h,004h,000h,02eh,030h,0beh,067h,000h,01fh,019h,011h,01bh	; 604f   F.g....0.g.....
	defb 004h,040h,02ch,000h,01ch,078h,0b7h,067h,000h,025h,000h,02ch,03ch,0b3h,068h,000h	; 605f  .@,..x.g.%.,<.h.
	defb 005h,000h,016h,020h,0d3h,067h,000h,00dh,000h,010h,032h,0beh,067h,000h,000h,01ah	; 606f  ... .g....2.g...
	defb 000h,01ch,004h,000h,01ah,000h,008h,028h,0c5h,067h,000h,024h,000h,038h,01eh,0dah	; 607f  .......(.g.$.8..
	defb 067h,000h,013h,000h,020h,050h,0beh,067h,000h,00ah,000h,018h,050h,0b0h,067h,000h	; 608f  g... P.g....P.g.
	defb 01dh,01bh,000h,000h,003h,000h,00ch,000h,020h,028h,0c5h,067h,000h,008h,000h,020h	; 609f  ........ (.g... 
	defb 03ch,0dah,067h,000h,00bh,000h,020h,050h,0dah,067h,001h,05bh,054h,000h,01eh,01ch	; 60af  <.g... P.g.[T...
	defb 000h,000h,000h,000h,01fh,000h,01dh,006h,000h,01eh,000h,010h,03ch,0b3h,068h,000h	; 60bf  ............<.h.
	defb 006h,000h,020h,040h,0b7h,067h,000h,006h,000h,020h,050h,0b7h,067h,000h,006h,000h	; 60cf  .. @.g... P.g...
	defb 020h,060h,0b7h,067h,000h,01ah,000h,008h,028h,0c5h,067h,000h,01fh,000h,030h,03ch	; 60df   `.g....(.g...0<
	defb 0dah,067h,000h,000h,020h,01ah,01eh,004h,040h,02ch,000h,024h,078h,0b7h,067h,000h	; 60ef  .g.. ...@,.$x.g.
	defb 005h,000h,01eh,028h,07bh,068h,000h,021h,000h,016h,038h,0d3h,067h,000h,01dh,000h	; 60ff  ...({h.!..8.g...
	defb 026h,038h,0dah,067h,000h,000h,021h,000h,01fh,003h,000h,00fh,000h,018h,028h,09bh	; 610f  &8.g..!.......(.
	defb 067h,000h,00dh,000h,030h,028h,0b0h,067h,000h,00dh,000h,01eh,060h,0beh,067h,000h	; 611f  g...0(.g....`.g.
	defb 026h,022h,000h,020h,005h,000h,006h,000h,02ch,040h,0b7h,067h,000h,006h,000h,02ch	; 612f  &". ....,@.g...,
	defb 050h,0b7h,067h,000h,006h,000h,02ch,060h,0b7h,067h,000h,011h,000h,018h,030h,035h	; 613f  P.g...,`.g....05
	defb 068h,000h,00bh,000h,030h,034h,0dah,067h,000h,025h,023h,000h,021h,005h,000h,006h	; 614f  h...04.g.%#.!...
	defb 000h,028h,048h,0b7h,067h,000h,006h,000h,028h,058h,0b7h,067h,000h,006h,000h,028h	; 615f  .(H.g...(X.g...(
	defb 068h,0b7h,067h,000h,00ch,000h,03ch,032h,0c5h,067h,000h,00ah,000h,018h,046h,0b0h	; 616f  h.g...<2.g....F.
	defb 067h,000h,024h,000h,000h,022h,003h,000h,024h,000h,008h,038h,0beh,067h,000h,018h	; 617f  g.$.."..$..8.g..
	defb 000h,018h,058h,0b0h,067h,000h,00ah,000h,026h,036h,0beh,067h,001h,072h,054h,000h	; 618f  ..X.g...&6.g.rT.
	defb 000h,023h,025h,000h,000h,000h,024h,022h,026h,005h,040h,02ch,000h,01ch,078h,0b7h	; 619f  .#%...$"&.@,..x.
	defb 067h,000h,020h,000h,002h,008h,0bah,068h,000h,019h,000h,020h,046h,0b3h,068h,000h	; 61af  g. ....h... F.h.
	defb 00eh,000h,00ch,032h,09bh,067h,000h,01ah,000h,034h,032h,0c5h,067h,000h,000h,025h	; 61bf  ...2.g...42.g..%
	defb 021h,027h,004h,040h,02ch,000h,01ch,078h,0b7h,067h,000h,025h,000h,020h,046h,0b3h	; 61cf  !'.@,..x.g.%. F.
	defb 068h,000h,005h,000h,00ch,03ch,0d3h,067h,000h,00bh,000h,034h,03ch,0dah,067h,000h	; 61df  h....<.g...4<.g.
	defb 000h,026h,000h,028h,003h,000h,012h,000h,014h,038h,082h,068h,000h,00dh,000h,020h	; 61ef  .&.(.....8.h... 
	defb 032h,0beh,067h,000h,008h,000h,039h,030h,0d3h,067h,000h,02dh,027h,000h,029h,004h	; 61ff  2.g...90.g.-'.).
	defb 000h,00bh,000h,014h,028h,019h,068h,000h,00ah,000h,008h,03ch,0beh,067h,000h,01ch	; 620f  ....(.h....<.g..
	defb 000h,01dh,03ch,0beh,067h,000h,00ah,000h,033h,03ch,0beh,067h,000h,000h,028h,000h	; 621f  ..<.g...3<.g..(.
	defb 02ah,003h,000h,01eh,000h,030h,046h,0b3h,068h,000h,00eh,000h,028h,046h,09bh,067h	; 622f  *....0F.h...(F.g
	defb 000h,013h,000h,018h,046h,0beh,067h,000h,02bh,029h,000h,000h,007h,000h,012h,000h	; 623f  ....F.g.+)......
	defb 030h,020h,051h,068h,000h,006h,001h,010h,048h,0cch,067h,000h,006h,001h,010h,058h	; 624f  0 Qh....H.g....X
	defb 0cch,067h,000h,006h,001h,010h,068h,0cch,067h,000h,01dh,000h,01eh,020h,0dah,067h	; 625f  .g....h.g.... .g
	defb 000h,021h,000h,033h,028h,0dah,067h,000h,005h,000h,016h,046h,0d3h,067h,001h,05bh	; 626f  .!.3(.g....F.g.[
	defb 054h,000h,02ch,02ah,000h,000h,000h,000h,02dh,000h,02bh,004h,000h,020h,000h,03ah	; 627f  T.,*....-.+.. .:
	defb 008h,0bah,068h,000h,004h,000h,020h,046h,0b0h,067h,000h,013h,000h,033h,060h,0beh	; 628f  ..h... F.g...3`.
	defb 067h,000h,00dh,000h,004h,030h,0beh,067h,000h,000h,02eh,028h,02ch,004h,040h,02ch	; 629f  g....0.g...(,.@,
	defb 000h,018h,078h,0b7h,067h,000h,019h,000h,020h,046h,0b3h,068h,000h,005h,000h,002h	; 62af  ..x.g... F.h....
	defb 008h,0d3h,067h,000h,016h,000h,038h,008h,0dah,067h,000h,000h,02fh,000h,02dh,001h	; 62bf  ..g...8..g../.-.
	defb 000h,00bh,000h,01dh,038h,090h,068h,000h,000h,030h,000h,02eh,003h,000h,025h,000h	; 62cf  ....8.h..0....%.
	defb 020h,050h,0b3h,068h,000h,024h,000h,002h,00ah,0d3h,067h,000h,005h,000h,039h,00ah	; 62df   P.h.$....g...9.
	defb 0dah,067h,000h,000h,031h,000h,02fh,004h,000h,020h,000h,01eh,028h,0bah,068h,000h	; 62ef  .g..1./.. ..(.h.
	defb 01eh,000h,020h,050h,0b3h,068h,000h,009h,000h,033h,058h,0dah,067h,000h,009h,000h	; 62ff  .. P.h...3X.g...
	defb 02bh,058h,0d3h,067h,000h,032h,000h,000h,030h,004h,000h,020h,000h,01eh,020h,0bah	; 630f  +X.g.2..0.. .. .
	defb 068h,000h,012h,000h,016h,020h,09eh,068h,000h,00ch,000h,011h,020h,0c5h,067h,000h	; 631f  h.... .h.... .g.
	defb 01dh,000h,01dh,050h,0dah,067h,001h,072h,054h,000h,000h,031h,033h,000h,000h,000h	; 632f  ...P.g.rT..13...
	defb 032h,000h,034h,004h,000h,01fh,000h,009h,060h,0beh,067h,000h,00ah,000h,01ch,028h	; 633f  2.4.....`.g....(
	defb 0b0h,067h,000h,01dh,000h,02bh,036h,0beh,067h,000h,013h,000h,010h,032h,0b0h,067h	; 634f  .g...+6.g....2.g
	defb 000h,000h,033h,000h,035h,003h,000h,012h,000h,024h,030h,06dh,068h,000h,016h,000h	; 635f  ..3.5....$0mh...
	defb 01ch,028h,0d3h,067h,000h,014h,000h,010h,060h,09bh,067h,000h,000h,034h,000h,036h	; 636f  .(.g....`.g..4.6
	defb 004h,000h,00ch,000h,008h,032h,0c5h,067h,000h,00dh,000h,010h,03ch,0beh,067h,000h	; 637f  .....2.g....<.g.
	defb 00ah,000h,018h,046h,0b0h,067h,000h,010h,000h,020h,03ch,09bh,067h,000h,037h,035h	; 638f  ...F.g... <.g.75
	defb 000h,000h,004h,000h,020h,000h,030h,010h,0bah,068h,000h,004h,000h,010h,046h,0b0h	; 639f  .... .0..h....F.
	defb 067h,000h,004h,000h,020h,04bh,0beh,067h,000h,004h,000h,02eh,050h,0beh,067h,001h	; 63af  g... K.g....P.g.
	defb 05bh,054h,000h,038h,036h,000h,000h,000h,000h,039h,000h,037h,003h,000h,014h,000h	; 63bf  [T.86....9.7....
	defb 020h,060h,09bh,067h,000h,01ah,000h,020h,03ch,09bh,067h,000h,00eh,000h,008h,020h	; 63cf   `.g... <.g.... 
	defb 09bh,067h,000h,000h,03ah,000h,038h,003h,000h,011h,000h,018h,038h,05fh,068h,000h	; 63df  .g..:.8.....8_h.
	defb 00bh,000h,019h,058h,0dah,067h,000h,009h,000h,038h,046h,0b0h,067h,000h,041h,03bh	; 63ef  ...X.g...8F.g.A;
	defb 000h,039h,007h,000h,006h,000h,02eh,040h,0b7h,067h,000h,006h,000h,02eh,050h,0b7h	; 63ff  .9.....@.g....P.
	defb 067h,000h,006h,000h,02eh,060h,0b7h,067h,000h,020h,000h,030h,010h,0bah,068h,000h	; 640f  g....`.g. .0..h.
	defb 014h,000h,020h,03ch,09bh,067h,000h,00fh,000h,010h,03ch,0c5h,067h,000h,008h,000h	; 641f  .. <.g....<.g...
	defb 038h,03ch,0dah,067h,000h,000h,03ch,000h,03ah,003h,000h,009h,000h,02bh,036h,0d3h	; 642f  8<.g..<.:....+6.
	defb 067h,000h,005h,000h,010h,03ch,0dah,067h,000h,00ch,000h,01eh,060h,09bh,067h,000h	; 643f  g....<.g....`.g.
	defb 000h,03dh,000h,03bh,003h,000h,019h,000h,020h,050h,0b3h,068h,000h,004h,000h,008h	; 644f  .=.;.... P.h....
	defb 014h,0beh,067h,000h,00ah,000h,038h,014h,0beh,067h,000h,03eh,000h,000h,03ch,003h	; 645f  ..g...8..g.>..<.
	defb 000h,021h,000h,008h,014h,0dah,067h,000h,016h,000h,010h,060h,0dah,067h,000h,024h	; 646f  .!....g....`.g.$
	defb 000h,01eh,060h,0d3h,067h,001h,072h,054h,000h,000h,03dh,03fh,001h,000h,012h,000h	; 647f  ..`.g.rT..=?....
	defb 016h,028h,027h,068h,000h,000h,03eh,000h,040h,004h,000h,013h,000h,020h,060h,0beh	; 648f  .('h..>.@.... `.
	defb 067h,000h,00dh,000h,010h,060h,0beh,067h,000h,009h,000h,030h,028h,0b0h,067h,000h	; 649f  g....`.g...0(.g.
	defb 020h,000h,008h,010h,0bah,068h,000h,000h,03fh,000h,041h,004h,000h,020h,000h,00ch	; 64af   ....h..?.A.. ..
	defb 010h,0bah,068h,000h,010h,000h,009h,03ch,0c5h,067h,000h,014h,000h,01bh,03ch,09bh	; 64bf  ..h....<.g....<.
	defb 067h,000h,013h,000h,032h,03ch,0beh,067h,000h,000h,040h,03ah,042h,003h,040h,02ch	; 64cf  g...2<.g..@:B.@,
	defb 000h,012h,078h,0b7h,067h,000h,00bh,000h,010h,046h,0dah,067h,000h,00bh,000h,030h	; 64df  ..x.g....F.g...0
	defb 046h,0dah,067h,000h,000h,041h,000h,043h,003h,000h,025h,000h,010h,050h,0b3h,068h	; 64ef  F.g..A.C..%..P.h
	defb 000h,01fh,000h,010h,03ch,0d3h,067h,000h,016h,000h,030h,03ch,0dah,067h,000h,000h	; 64ff  ....<.g...0<.g..
	defb 042h,000h,044h,005h,000h,005h,000h,018h,03ch,0d3h,067h,000h,016h,000h,010h,032h	; 650f  B.D.....<.g....2
	defb 0d3h,067h,000h,008h,000h,008h,046h,0d3h,067h,000h,00dh,000h,002h,050h,0b0h,067h	; 651f  .g....F.g....P.g
	defb 000h,009h,000h,028h,046h,0b0h,067h,000h,045h,043h,000h,000h,008h,000h,006h,000h	; 652f  ...(F.g.EC......
	defb 01ah,018h,0b7h,067h,000h,006h,000h,01ah,028h,0b7h,067h,000h,006h,000h,01ah,038h	; 653f  ...g....(.g....8
	defb 0b7h,067h,000h,006h,000h,01ah,048h,0b7h,067h,000h,006h,000h,01ah,058h,0b7h,067h	; 654f  .g....H.g....X.g
	defb 000h,006h,000h,01ah,068h,0b7h,067h,000h,00bh,000h,012h,03ch,0d3h,067h,000h,00bh	; 655f  ....h.g....<.g..
	defb 000h,020h,050h,0dah,067h,001h,05bh,054h,046h,000h,044h,000h,000h,001h,05bh,054h	; 656f  . P.g.[TF.D...[T
	defb 000h,047h,045h,000h,000h,000h,000h,048h,000h,046h,002h,000h,018h,000h,020h,014h	; 657f  .GE....H.F.... .
	defb 0d3h,067h,000h,028h,000h,038h,020h,0cfh,068h,000h,000h,049h,000h,047h,002h,000h	; 658f  .g.(.8 .h..I.G..
	defb 01dh,000h,020h,014h,0d3h,067h,000h,028h,000h,038h,020h,0cfh,068h,000h,000h,04ah	; 659f  .. ..g.(.8 .h..J
	defb 000h,048h,003h,000h,016h,000h,020h,014h,0d3h,067h,000h,028h,000h,038h,020h,0d7h	; 65af  .H.... ..g.(.8 .
	defb 068h,000h,027h,000h,01ch,048h,0c5h,067h,000h,000h,04bh,000h,049h,003h,000h,00ah	; 65bf  h.'..H.g..K.I...
	defb 000h,020h,014h,0d3h,067h,000h,028h,000h,038h,020h,0d7h,068h,000h,027h,000h,024h	; 65cf  . ..g.(.8 .h.'.$
	defb 050h,0c5h,067h,000h,000h,04ch,000h,04ah,004h,000h,013h,000h,020h,014h,0d3h,067h	; 65df  P.g..L.J.... ..g
	defb 000h,028h,000h,038h,020h,0d7h,068h,000h,02ah,000h,021h,050h,0f7h,068h,000h,02ah	; 65ef  .(.8 .h.*.!P.h.*
	defb 000h,017h,060h,0f7h,068h,000h,000h,04dh,000h,04bh,004h,000h,028h,000h,038h,020h	; 65ff  ..`.h..M.K..(.8 
	defb 0d7h,068h,000h,027h,000h,038h,050h,09bh,067h,000h,005h,000h,010h,028h,0d3h,067h	; 660f  .h.'.8P.g....(.g
	defb 000h,027h,000h,030h,058h,0c5h,067h,000h,000h,04eh,000h,04ch,003h,000h,01fh,000h	; 661f  .'.0X.g..N.L....
	defb 020h,014h,0d3h,067h,000h,028h,000h,038h,020h,0dfh,068h,000h,027h,000h,022h,058h	; 662f   ..g.(.8 .h.'."X
	defb 0c5h,067h,000h,000h,04fh,000h,04dh,002h,000h,021h,000h,020h,014h,0d3h,067h,000h	; 663f  .g..O.M..!. ..g.
	defb 028h,000h,038h,020h,0cfh,068h,000h,000h,050h,000h,04eh,003h,000h,024h,000h,020h	; 664f  (.8 .h..P.N..$. 
	defb 014h,0d3h,067h,000h,028h,000h,038h,020h,0cfh,068h,000h,027h,000h,021h,038h,0c5h	; 665f  ..g.(.8 .h.'.!8.
	defb 067h,000h,000h,051h,000h,04fh,002h,000h,016h,000h,020h,014h,0d3h,067h,000h,028h	; 666f  g..Q.O.... ..g.(
	defb 000h,038h,020h,0efh,068h,000h,000h,052h,000h,050h,005h,000h,028h,000h,038h,020h	; 667f  .8 .h..R.P..(.8 
	defb 0cfh,068h,000h,02ah,000h,013h,058h,0f7h,068h,000h,02ah,000h,01dh,048h,0f7h,068h	; 668f  .h.*..X.h.*..H.h
	defb 000h,02ah,000h,029h,048h,0f7h,068h,000h,01ch,000h,020h,014h,0d3h,067h,000h,000h	; 669f  .*.)H.h... ..g..
	defb 053h,000h,051h,002h,000h,013h,000h,020h,014h,0d3h,067h,000h,028h,000h,038h,020h	; 66af  S.Q.... ..g.(.8 
	defb 0cfh,068h,000h,000h,054h,000h,052h,003h,000h,013h,000h,020h,014h,0d3h,067h,000h	; 66bf  .h..T.R.... ..g.
	defb 028h,000h,038h,020h,0dfh,068h,000h,027h,000h,010h,048h,0c5h,067h,000h,000h,055h	; 66cf  (.8 .h.'..H.g..U
	defb 000h,053h,003h,000h,01dh,000h,020h,014h,0d3h,067h,000h,028h,000h,038h,020h,0cfh	; 66df  .S.... ..g.(.8 .
	defb 068h,000h,027h,000h,02ch,058h,0c5h,067h,000h,000h,056h,000h,054h,002h,000h,01ch	; 66ef  h.'.,X.g..V.T...
	defb 000h,020h,014h,0d3h,067h,000h,028h,000h,038h,020h,0cfh,068h,000h,000h,057h,000h	; 66ff  . ..g.(.8 .h..W.
	defb 055h,003h,000h,00ah,000h,020h,014h,0d3h,067h,000h,028h,000h,038h,020h,0cfh,068h	; 670f  U.... ..g.(.8 .h
	defb 000h,027h,000h,018h,038h,0c5h,067h,000h,000h,058h,000h,056h,002h,000h,018h,000h	; 671f  .'..8.g..X.V....
	defb 020h,014h,0d3h,067h,000h,028h,000h,038h,020h,0dfh,068h,000h,000h,059h,000h,057h	; 672f   ..g.(.8 .h..Y.W
	defb 003h,000h,028h,000h,038h,020h,0dfh,068h,000h,027h,000h,010h,048h,0c5h,067h,000h	; 673f  ..(.8 .h.'..H.g.
	defb 026h,000h,030h,058h,0d3h,067h,000h,000h,05ah,000h,058h,001h,000h,028h,000h,038h	; 674f  &.0X.g..Z.X..(.8
	defb 020h,0efh,068h,000h,000h,05bh,000h,059h,004h,000h,028h,000h,038h,020h,0e7h,068h	; 675f   .h..[.Y..(.8 .h
	defb 000h,027h,000h,01ch,060h,0c5h,067h,000h,02ah,000h,015h,060h,0f7h,068h,000h,02ah	; 676f  .'..`.g.*..`.h.*
	defb 000h,027h,060h,0f7h,068h,000h,000h,000h,000h,05ah,000h,001h,025h,049h	; 677f  .'`.h....Z..%I

; ----------------------------------------------------------------------
; DATOS sueltan: Las fichas de la bola y de la bala recien soltadas
;   0x678d..0x679b  (14 bytes)
DATA_sueltan:
	defb 000h,022h,000h,000h,000h,0c8h,068h,000h,02bh,000h,000h,000h,0feh,068h	; 678d  ."....h.+....h

; ----------------------------------------------------------------------
; DATOS guiones: El guion de cada enemigo: ritmo, posturas a cada lado,
;   rutina, y su recorrido por tramos
;   0x679b..0x690c  (369 bytes)
DATA_guiones:
	defb 004h,000h,001h,000h,001h,0e8h,0b7h,004h,000h,002h,000h,002h,0a9h,0b7h,014h,001h	; 679b  ................
	defb 002h,014h,0ffh,0feh,000h,004h,000h,002h,000h,002h,0cbh,0b8h,004h,000h,000h,000h	; 67ab  ................
	defb 000h,043h,0b9h,004h,000h,002h,000h,002h,0e8h,0b7h,004h,000h,001h,000h,001h,0cbh	; 67bb  .C..............
	defb 0b8h,004h,001h,001h,001h,001h,043h,0b9h,004h,000h,003h,000h,003h,0cbh,0b8h,004h	; 67cb  ......C.........
	defb 000h,003h,000h,003h,0e8h,0b7h,001h,000h,001h,000h,001h,0a9h,0b7h,028h,000h,002h	; 67db  .............(..
	defb 028h,000h,0feh,000h,001h,000h,001h,000h,001h,0a9h,0b7h,024h,000h,0feh,024h,000h	; 67eb  (..........$..$.
	defb 002h,000h,004h,000h,001h,000h,001h,0a9h,0b7h,010h,001h,000h,010h,0ffh,000h,000h	; 67fb  ................
	defb 004h,000h,001h,000h,001h,0a9h,0b7h,00dh,001h,000h,00dh,0ffh,000h,000h,004h,000h	; 680b  ................
	defb 003h,000h,003h,0a9h,0b7h,00dh,001h,000h,00dh,0ffh,000h,000h,001h,000h,001h,000h	; 681b  ................
	defb 001h,0a9h,0b7h,020h,000h,002h,020h,000h,0feh,000h,004h,000h,001h,000h,001h,0a9h	; 682b  ... .. .........
	defb 0b7h,00bh,001h,000h,00bh,0ffh,000h,000h,004h,000h,001h,000h,001h,0a9h,0b7h,009h	; 683b  ................
	defb 001h,000h,009h,0ffh,000h,000h,001h,000h,001h,000h,001h,0a9h,0b7h,024h,000h,002h	; 684b  .............$..
	defb 024h,000h,0feh,000h,004h,000h,001h,000h,001h,0a9h,0b7h,00bh,001h,000h,00bh,0ffh	; 685b  $...............
	defb 000h,000h,001h,000h,001h,000h,001h,0a9h,0b7h,01ch,000h,002h,01ch,000h,0feh,000h	; 686b  ................
	defb 004h,000h,003h,000h,003h,043h,0b9h,001h,000h,001h,000h,001h,0a9h,0b7h,018h,000h	; 687b  .....C..........
	defb 002h,018h,000h,0feh,000h,001h,000h,003h,000h,003h,0a9h,0b7h,016h,000h,002h,016h	; 688b  ................
	defb 000h,0feh,000h,001h,000h,001h,000h,001h,0a9h,0b7h,024h,000h,002h,024h,000h,0feh	; 689b  ..........$..$..
	defb 000h,004h,000h,005h,000h,005h,0cbh,0b8h,004h,000h,005h,000h,005h,0e8h,0b7h,004h	; 68ab  ................
	defb 000h,005h,000h,005h,044h,0b9h,004h,000h,002h,000h,002h,0c1h,0b8h,003h,000h,003h	; 68bb  ....D...........
	defb 000h,003h,0cbh,0b8h,001h,000h,001h,000h,001h,0b0h,0b9h,038h,001h,000h,001h,000h	; 68cb  ...........8....
	defb 001h,0b0h,0b9h,040h,001h,000h,001h,000h,001h,0b0h,0b9h,048h,001h,000h,001h,000h	; 68db  ...@.......H....
	defb 001h,0b0h,0b9h,050h,001h,000h,001h,000h,001h,0b0h,0b9h,058h,00ah,000h,003h,000h	; 68eb  ...P.......X....
	defb 003h,013h,0bah,00ah,000h,000h,000h,000h,0ceh,0bah,000h,017h,000h,000h,000h,0c1h	; 68fb  ................
	defb 068h	; 690b

; ----------------------------------------------------------------------
; DATOS sprites: Los 28 dibujos de sprite de la nave
;   0x690c..0x6c8c  (896 bytes)
DATA_sprites:
	defb 00dh,03fh,07fh,0ffh,0ffh,0eeh,0cch,0ffh,0ffh,07fh,03fh,00fh,000h,000h,000h,000h	; 690c  .?........?.....
	defb 0ffh,0feh,0feh,0fdh,0fdh,0edh,0cdh,0fdh,0fdh,0feh,0feh,0ffh,000h,000h,000h,000h	; 691c  ................
	defb 080h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 692c  ................
	defb 01ch,03eh,03eh,03dh,03bh,03ah,03ah,03bh,03dh,03eh,03eh,01ch,000h,000h,000h,000h	; 693c  .>>=;::;=>>.....
	defb 00ah,015h,02ah,000h,000h,000h,008h,019h,080h,070h,03fh,00fh,000h,000h,000h,000h	; 694c  ..*......p?.....
	defb 0aah,054h,0aah,000h,000h,000h,088h,098h,000h,000h,0feh,0ffh,000h,000h,000h,000h	; 695c  .T..............
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 696c  ................
	defb 014h,028h,028h,051h,053h,052h,052h,053h,051h,028h,028h,014h,000h,000h,000h,000h	; 697c  .((QSRRSQ((.....
	defb 003h,00fh,01fh,03fh,03fh,02bh,02ah,03fh,03fh,01fh,00fh,003h,000h,000h,000h,000h	; 698c  ...??+*??.......
	defb 0fbh,0f7h,0efh,0efh,0deh,05eh,05eh,0deh,0efh,0efh,0f7h,0fbh,000h,000h,000h,000h	; 699c  .....^^.........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 69ac  ................
	defb 020h,030h,038h,008h,034h,004h,004h,034h,008h,038h,030h,020h,000h,000h,000h,000h	; 69bc   08.4..4.80 ....
	defb 001h,00ah,015h,000h,000h,000h,00ah,01eh,020h,018h,00fh,003h,000h,000h,000h,000h	; 69cc  ........ .......
	defb 053h,0a5h,04ah,00ah,014h,014h,014h,014h,00ah,00ah,0f5h,0fbh,000h,000h,000h,000h	; 69dc  S.J.............
	defb 000h,000h,000h,000h,000h,000h,010h,030h,000h,000h,000h,000h,000h,000h,000h,000h	; 69ec  .......0........
	defb 020h,000h,000h,000h,030h,000h,000h,030h,000h,000h,000h,020h,000h,000h,000h,000h	; 69fc   ...0..0... ....
	defb 000h,003h,007h,007h,00eh,00ah,00ah,00eh,007h,007h,003h,000h,000h,000h,000h,000h	; 6a0c  ................
	defb 0deh,0bfh,07fh,071h,0eeh,0e0h,0e0h,0eeh,071h,07fh,0bfh,0deh,000h,000h,000h,000h	; 6a1c  ...q....q.......
	defb 000h,000h,000h,000h,000h,000h,080h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6a2c  ................
	defb 000h,000h,020h,020h,030h,030h,030h,030h,020h,020h,000h,000h,000h,000h,000h,000h	; 6a3c  ..  0000  ......
	defb 000h,002h,005h,000h,000h,000h,002h,006h,004h,006h,003h,000h,000h,000h,000h,000h	; 6a4c  ................
	defb 05eh,0a7h,048h,050h,0aeh,0a0h,0a0h,0aeh,050h,048h,0a7h,0deh,000h,000h,000h,000h	; 6a5c  ^.HP....PH......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6a6c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6a7c  ................
	defb 000h,001h,003h,003h,007h,007h,007h,007h,003h,003h,001h,000h,000h,000h,000h,000h	; 6a8c  ................
	defb 0fch,0feh,0ffh,087h,07bh,003h,003h,07bh,087h,0ffh,0feh,0fch,000h,000h,000h,000h	; 6a9c  ....{..{........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6aac  ................
	defb 000h,000h,000h,000h,020h,020h,020h,020h,000h,000h,000h,000h,000h,000h,000h,000h	; 6abc  ....    ........
	defb 000h,001h,002h,002h,005h,005h,005h,005h,002h,002h,001h,000h,000h,000h,000h,000h	; 6acc  ................
	defb 0fch,002h,079h,005h,07ah,002h,002h,07ah,085h,079h,002h,0fch,000h,000h,000h,000h	; 6adc  ..y.z..z.y......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6aec  ................
	defb 000h,000h,000h,000h,020h,020h,020h,020h,000h,000h,000h,000h,000h,000h,000h,000h	; 6afc  ....    ........
	defb 001h,003h,007h,006h,00dh,00ch,00ch,00dh,006h,007h,003h,001h,000h,000h,000h,000h	; 6b0c  ................
	defb 0ech,0f7h,0fbh,03bh,0ddh,01dh,01dh,0ddh,03bh,0fbh,0f7h,0ech,000h,000h,000h,000h	; 6b1c  ...;....;.......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6b2c  ................
	defb 000h,000h,020h,020h,030h,010h,010h,030h,020h,020h,000h,000h,000h,000h,000h,000h	; 6b3c  ..  0..0  ......
	defb 001h,003h,000h,000h,001h,000h,000h,001h,000h,000h,003h,001h,000h,000h,000h,000h	; 6b4c  ................
	defb 0e8h,095h,04ah,028h,0d4h,014h,015h,0d5h,028h,049h,097h,0ech,000h,000h,000h,000h	; 6b5c  ..J(....(I......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6b6c  ................
	defb 000h,000h,020h,000h,000h,000h,000h,020h,020h,020h,000h,000h,000h,000h,000h,000h	; 6b7c  .. ....   ......
	defb 007h,00fh,01fh,013h,02dh,021h,021h,02dh,013h,01fh,00fh,007h,000h,000h,000h,000h	; 6b8c  ....-!!-........
	defb 07fh,0bfh,0dfh,0dfh,0efh,0ebh,0e9h,0efh,0dfh,0dfh,0bfh,07fh,000h,000h,000h,000h	; 6b9c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6bac  ................
	defb 000h,030h,038h,03ch,03ch,014h,014h,03ch,03ch,038h,030h,000h,000h,000h,000h,000h	; 6bbc  .08<<..<<80.....
	defb 007h,002h,001h,001h,00ch,000h,000h,00ch,001h,001h,002h,007h,000h,000h,000h,000h	; 6bcc  ................
	defb 02ah,095h,04ah,040h,0a0h,0a0h,0a9h,0adh,040h,040h,0bfh,07fh,000h,000h,000h,000h	; 6bdc  *.J@....@@......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6bec  ................
	defb 000h,010h,028h,000h,000h,000h,010h,038h,004h,018h,030h,000h,000h,000h,000h,000h	; 6bfc  ..(....8..0.....
	defb 03bh,07dh,07dh,0beh,0deh,05eh,05eh,0deh,0beh,07dh,07dh,03bh,000h,000h,000h,000h	; 6c0c  ;}}..^^..}};....
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ddh,0cch,0ffh,0ffh,0ffh,0ffh,0ffh,000h,000h,000h,000h	; 6c1c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6c2c  ................
	defb 030h,03ch,03eh,03fh,03fh,037h,033h,03fh,03fh,03eh,03ch,070h,000h,000h,000h,000h	; 6c3c  0<>??73??><p....
	defb 029h,014h,015h,08ah,0cah,04ah,04ah,0cah,08ah,014h,015h,02bh,000h,000h,000h,000h	; 6c4c  )....JJ....+....
	defb 055h,0aah,055h,000h,000h,000h,044h,066h,000h,000h,0ffh,0ffh,000h,000h,000h,000h	; 6c5c  U.U...Df........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6c6c  ................
	defb 010h,028h,014h,000h,000h,000h,010h,018h,001h,00eh,03ch,030h,000h,000h,000h,000h	; 6c7c  .(........<0....

; ----------------------------------------------------------------------
; DATOS dibujos: Los dibujos de los demas, y los colores de cada linea
;   0x6c8c..0x843f  (6067 bytes)
DATA_dibujos:
	defb 0ceh,06ch,000h,001h,080h,000h,000h,001h,080h,000h,000h,003h,0c0h,000h,000h,003h	; 6c8c  .l..............
	defb 0c0h,000h,001h,007h,0e0h,080h,003h,087h,0e1h,0c0h,01fh,0ffh,0ffh,0f8h,07fh,0ffh	; 6c9c  ................
	defb 0ffh,0feh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,095h,055h,055h,051h,000h,000h	; 6cac  ...........UUQ..
	defb 000h,004h,046h,066h,066h,062h,006h,066h,066h,060h,040h,000h,000h,002h,015h,055h	; 6cbc  ..Fffb.ff`@....U
	defb 055h,054h,090h,004h,050h,060h,050h,060h,050h,060h,080h,090h,080h,080h,0e0h,0e0h	; 6ccc  UT..P`P`P`......
	defb 0e0h,0e0h,0e0h,0e0h,0ceh,06ch,000h,001h,080h,000h,000h,001h,080h,000h,000h,003h	; 6cdc  .....l..........
	defb 0c0h,000h,000h,003h,0c0h,000h,001h,007h,0e0h,080h,003h,087h,0e1h,0c0h,01fh,0ffh	; 6cec  ................
	defb 0ffh,0f8h,07fh,0ffh,0ffh,0feh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,08ah,0aah	; 6cfc  ................
	defb 0aah,0a9h,020h,000h,000h,004h,046h,066h,066h,062h,046h,066h,066h,062h,020h,000h	; 6d0c  .. ...FffbFffb .
	defb 000h,004h,01ah,0aah,0aah,0a8h,042h,06dh,007h,0e0h,00fh,0f0h,01fh,0f8h,01fh,0f8h	; 6d1c  ......Bm........
	defb 027h,0fch,033h,0fch,039h,0fch,039h,06ch,039h,0fch,033h,0fch,027h,0fch,01fh,0f8h	; 6d2c  '.3.9.9l9.3.'...
	defb 01fh,0f8h,00fh,0f0h,007h,0e0h,08fh,002h,030h,020h,0c0h,0c0h,040h,050h,050h,050h	; 6d3c  ........0 ..@PPP
	defb 050h,050h,040h,0b0h,0a0h,0f0h,0e0h,042h,06dh,007h,0e0h,00fh,0f0h,01fh,0f8h,01fh	; 6d4c  PP@....Bm.......
	defb 0f8h,03ch,03ch,039h,09ch,033h,0cch,013h,0c8h,033h,0cch,039h,09ch,03ch,03ch,01fh	; 6d5c  .<<9.3...3.9.<<.
	defb 0f8h,01fh,0f8h,00fh,0f0h,007h,0e0h,042h,06dh,007h,0e0h,00fh,0f0h,01fh,0f8h,01fh	; 6d6c  .......Bm.......
	defb 0f8h,03fh,0e4h,03fh,0cch,03fh,09ch,036h,09ch,03fh,09ch,03fh,0cch,03fh,0e4h,01fh	; 6d7c  .?.?.?.6.?.?.?..
	defb 0f8h,01fh,0f8h,00fh,0f0h,007h,0e0h,0b3h,06dh,007h,0e0h,00fh,0f0h,01fh,0f8h,01fh	; 6d8c  ........m.......
	defb 0f8h,03fh,0fch,03fh,0fch,03fh,0fch,036h,06ch,03fh,0fch,03fh,0fch,03fh,0fch,01fh	; 6d9c  .?.?.?.6l?.?.?..
	defb 0f8h,01fh,0f8h,00fh,0f0h,007h,0e0h,08fh,002h,030h,020h,0c0h,0c0h,040h,050h,050h	; 6dac  .........0 ..@PP
	defb 050h,050h,050h,040h,0b0h,0a0h,0f0h,0e0h,0e4h,06dh,007h,0e0h,00fh,0f0h,01fh,0f8h	; 6dbc  PPP@.....m......
	defb 01fh,0f8h,03fh,0fch,03fh,0fch,03fh,0fch,01fh,0f8h,020h,004h,03fh,0fch,03fh,0fch	; 6dcc  ..?.?.?... .?.?.
	defb 01fh,0f8h,01fh,0f8h,00fh,0f0h,007h,0e0h,08fh,002h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 6ddc  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0e4h,06dh,007h,0e0h,00fh,0f0h,01fh	; 6dec  ..........m.....
	defb 0f8h,01fh,0f8h,030h,00ch,02eh,074h,01ch,038h,03ch,03ch,01ch,038h,02eh,074h,030h	; 6dfc  ...0..t.8<<.8.t0
	defb 00ch,01fh,0f8h,01fh,0f8h,00fh,0f0h,007h,0e0h,0e4h,06dh,007h,0e0h,008h,010h,017h	; 6e0c  ..........m.....
	defb 0e8h,00fh,0f0h,02fh,0f4h,01eh,078h,03ch,03ch,03ch,03ch,03ch,03ch,01eh,078h,02fh	; 6e1c  .../..x<<<<<<.x/
	defb 0f4h,00fh,0f0h,017h,0e8h,008h,010h,007h,0e0h,055h,06eh,003h,0c0h,007h,0a0h,00fh	; 6e2c  .........Un.....
	defb 0d0h,00fh,0d0h,00fh,0f0h,01fh,0f8h,03fh,0fch,02dh,0b4h,03fh,0fch,01fh,0f8h,002h	; 6e3c  .......?.-.?....
	defb 0c0h,007h,060h,002h,0a0h,005h,040h,000h,080h,08fh,002h,070h,070h,070h,070h,070h	; 6e4c  ..`...@....ppppp
	defb 0a0h,060h,060h,060h,0a0h,080h,080h,080h,080h,080h,055h,06eh,003h,0c0h,007h,0a0h	; 6e5c  .```......Un....
	defb 00fh,0d0h,00fh,0d0h,00fh,0f0h,01fh,0f8h,03fh,0fch,02dh,0b4h,03fh,0fch,01fh,0f8h	; 6e6c  ........?.-.?...
	defb 000h,080h,000h,000h,002h,000h,000h,040h,001h,000h,0a6h,06eh,003h,0c0h,007h,0e0h	; 6e7c  .......@...n....
	defb 00fh,0f0h,01fh,0f8h,03fh,0fch,03fh,0fch,004h,080h,011h,010h,004h,048h,03fh,0fch	; 6e8c  ....?.?......H?.
	defb 03fh,0fch,01fh,0f8h,00fh,0f0h,007h,0e0h,003h,0c0h,08fh,002h,090h,080h,060h,060h	; 6e9c  ?.............``
	defb 080h,0a0h,080h,080h,080h,0a0h,080h,060h,060h,080h,090h,0d7h,06eh,000h,000h,003h	; 6eac  .......``...n...
	defb 0c0h,007h,0e0h,00fh,0f0h,01fh,0f8h,03fh,0fch,03fh,0fch,008h,088h,03fh,0fch,03fh	; 6ebc  .......?.?...?.?
	defb 0fch,01fh,0f8h,00fh,0f0h,007h,0e0h,003h,0c0h,000h,000h,08fh,002h,090h,090h,080h	; 6ecc  ................
	defb 060h,060h,080h,0a0h,080h,0a0h,080h,060h,060h,080h,090h,090h,008h,06fh,000h,000h	; 6edc  ``.....``....o..
	defb 000h,000h,000h,000h,001h,080h,007h,0e0h,00fh,0f0h,01fh,0f8h,036h,0dch,01fh,0f8h	; 6eec  ............6...
	defb 00fh,0f0h,007h,0e0h,001h,080h,000h,000h,000h,000h,000h,000h,08fh,002h,090h,090h	; 6efc  ................
	defb 080h,070h,070h,070h,050h,040h,050h,070h,070h,070h,080h,090h,090h,039h,06fh,001h	; 6f0c  .pppP@Pppp...9o.
	defb 080h,007h,0e0h,00fh,0f0h,001h,080h,001h,080h,001h,080h,01fh,0f8h,036h,0dch,01fh	; 6f1c  .............6..
	defb 0f8h,00fh,0f0h,007h,0e0h,001h,080h,000h,000h,000h,000h,000h,000h,08fh,002h,070h	; 6f2c  ...............p
	defb 070h,070h,0b0h,0e0h,0b0h,050h,040h,050h,070h,070h,070h,080h,090h,090h,06ah,06fh	; 6f3c  pp...P@Pppp...jo
	defb 000h,000h,000h,000h,000h,000h,001h,080h,007h,0e0h,00fh,0f0h,01fh,0f8h,036h,0dch	; 6f4c  ..............6.
	defb 01fh,0f8h,001h,080h,001h,080h,001h,080h,00fh,0f0h,007h,0e0h,001h,080h,08fh,002h	; 6f5c  ................
	defb 090h,090h,080h,070h,070h,070h,050h,040h,050h,0b0h,0e0h,0b0h,070h,070h,070h,09bh	; 6f6c  ...pppP@P...ppp.
	defb 06fh,003h,060h,005h,070h,00bh,0f8h,00fh,0f8h,003h,0e0h,000h,0c0h,001h,040h,001h	; 6f7c  o.`.p.........@.
	defb 080h,000h,0c0h,001h,040h,001h,080h,000h,0c0h,001h,040h,001h,0c0h,000h,080h,08fh	; 6f8c  ....@.....@.....
	defb 002h,0e0h,0e0h,0e0h,0b0h,050h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 6f9c  .....P..........
	defb 09bh,06fh,003h,0e0h,007h,0f0h,00fh,0f8h,00fh,0f8h,003h,0e0h,001h,080h,000h,0c0h	; 6fac  .o..............
	defb 001h,040h,001h,080h,000h,0c0h,001h,040h,001h,080h,000h,0c0h,001h,0c0h,000h,080h	; 6fbc  .@.....@........
	defb 09bh,06fh,003h,060h,007h,050h,00fh,0e8h,00fh,0f8h,003h,0e0h,001h,040h,001h,080h	; 6fcc  .o.`.P.......@..
	defb 000h,0c0h,001h,040h,001h,080h,000h,0c0h,001h,040h,001h,080h,001h,0c0h,000h,080h	; 6fdc  ...@.....@......
	defb 00ch,070h,000h,000h,003h,0c0h,003h,0c0h,003h,0c0h,003h,0c0h,003h,0c0h,000h,000h	; 6fec  .p..............
	defb 01fh,0f8h,000h,000h,003h,0c0h,003h,0c0h,003h,0c0h,003h,0c0h,003h,0c0h,000h,000h	; 6ffc  ................
	defb 08fh,002h,0f0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 700c  ................
	defb 0f0h,03dh,070h,001h,080h,003h,0c0h,003h,0c0h,000h,000h,007h,0e0h,008h,010h,013h	; 701c  .=p.............
	defb 0c8h,013h,0c8h,013h,0c8h,00bh,0d0h,007h,0e0h,002h,040h,001h,080h,003h,0c0h,001h	; 702c  ..........@.....
	defb 080h,08fh,002h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,050h	; 703c  ...............P
	defb 050h,050h,06eh,070h,001h,080h,003h,0c0h,001h,080h,002h,040h,007h,0e0h,00bh,0d0h	; 704c  PPnp.......@....
	defb 013h,0c8h,013h,0c8h,013h,0c8h,008h,010h,007h,0e0h,000h,000h,003h,0c0h,003h,0c0h	; 705c  ................
	defb 001h,080h,08fh,002h,050h,050h,050h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 706c  ....PPP.........
	defb 0e0h,0e0h,0e0h,09fh,070h,003h,0c0h,007h,0a0h,00fh,0d0h,00fh,0d0h,00fh,0f0h,03fh	; 707c  ....p..........?
	defb 0fch,03fh,0fch,01fh,0f8h,006h,060h,00bh,0d0h,001h,080h,000h,080h,001h,000h,000h	; 708c  .?....`.........
	defb 080h,001h,000h,08fh,002h,0f0h,0f0h,0f0h,0e0h,0f0h,0d0h,080h,060h,050h,050h,040h	; 709c  ............`PP@
	defb 0a0h,0a0h,0a0h,0a0h,09fh,070h,003h,0c0h,007h,0a0h,00fh,0d0h,00fh,0d0h,00fh,0f0h	; 70ac  .....p..........
	defb 03fh,0fch,03fh,0fch,01fh,0f8h,006h,060h,00bh,0d0h,001h,080h,000h,000h,000h,000h	; 70bc  ?.?....`........
	defb 000h,000h,000h,000h,0f0h,070h,003h,0c0h,00fh,0f0h,017h,0e8h,01bh,0d8h,03ch,03ch	; 70cc  .....p........<<
	defb 03fh,0fch,007h,0e0h,003h,0c0h,007h,0e0h,03fh,0fch,03ch,03ch,01bh,0d8h,017h,0e8h	; 70dc  ?.......?.<<....
	defb 00fh,0f0h,003h,0c0h,08fh,002h,070h,050h,040h,040h,0a0h,020h,020h,020h,020h,020h	; 70ec  ......pP@@.     
	defb 0a0h,040h,040h,050h,070h,0f0h,070h,003h,0c0h,00fh,0f0h,018h,018h,017h,0e8h,02fh	; 70fc  .@@Pp.p......../
	defb 0f4h,03fh,0fch,038h,01ch,030h,00ch,038h,01ch,03fh,0fch,02fh,0f4h,017h,0e8h,018h	; 710c  .?.8.0.8.?./....
	defb 018h,00fh,0f0h,003h,0c0h,043h,071h,00fh,0f0h,01fh,0e8h,03fh,0f4h,03fh,0f4h,03fh	; 711c  .....Cq....?.?.?
	defb 0f4h,01fh,0e8h,01fh,0e8h,00fh,0d0h,007h,0e0h,007h,0e0h,007h,0e0h,004h,020h,003h	; 712c  .............. .
	defb 0c0h,007h,0e0h,004h,020h,003h,0c0h,090h,002h,050h,050h,050h,050h,050h,050h,050h	; 713c  .... ....PPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h,050h,043h,071h,00fh,0f0h,00fh,0f0h,01fh	; 714c  PPPPPPPPPCq.....
	defb 0e8h,03fh,0f4h,03fh,0f4h,03fh,0f4h,03fh,0f4h,01fh,0e8h,00fh,0d0h,00fh,0d0h,00fh	; 715c  .?.?.?.?........
	defb 0d0h,004h,020h,003h,0c0h,007h,0e0h,004h,020h,003h,0c0h,043h,071h,003h,0c0h,007h	; 716c  .. ..... ..Cq...
	defb 0e0h,007h,0e0h,007h,0e0h,00fh,0d0h,01fh,0e8h,01fh,0e8h,03fh,0f4h,03fh,0f4h,03fh	; 717c  ...........?.?.?
	defb 0f4h,01fh,0e8h,01ch,028h,00bh,0d0h,00fh,0f0h,004h,020h,003h,0c0h,0bbh,071h,003h	; 718c  ....(..... ...q.
	defb 0c0h,007h,0e0h,007h,0e0h,007h,0e0h,007h,0e0h,007h,0e0h,007h,0e0h,00fh,0d0h,01fh	; 719c  ................
	defb 0e8h,01fh,0e8h,03fh,0f4h,03fh,0f4h,03eh,06ch,018h,018h,007h,0e0h,003h,0c0h,090h	; 71ac  ...?.?.>l.......
	defb 002h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,080h	; 71bc  .PPPPPPPPPPPPPP.
	defb 080h,043h,071h,003h,0c0h,007h,0e0h,007h,0e0h,007h,0e0h,007h,0e0h,007h,0e0h,007h	; 71cc  .Cq.............
	defb 0e0h,007h,0e0h,007h,0e0h,007h,0e0h,007h,0e0h,004h,020h,003h,0c0h,007h,0e0h,004h	; 71dc  .......... .....
	defb 020h,003h,0c0h,0fah,071h,03ch,07eh,07eh,0ffh,0ffh,0ffh,07eh,07eh,03ch,089h,001h	; 71ec   ...q<~~...~~<..
	defb 090h,090h,090h,080h,080h,080h,080h,080h,080h,010h,072h,03ch,07eh,07eh,0ffh,0ffh	; 71fc  ..........r<~~..
	defb 0ffh,07eh,07eh,03ch,089h,001h,080h,080h,080h,090h,090h,090h,080h,080h,080h,026h	; 720c  .~~<...........&
	defb 072h,03ch,07eh,07eh,0ffh,0ffh,0ffh,07eh,07eh,03ch,089h,001h,080h,080h,080h,080h	; 721c  r<~~...~~<......
	defb 080h,080h,090h,090h,090h,03ch,072h,03ch,07eh,07eh,0ffh,0ffh,0ffh,07eh,07eh,03ch	; 722c  .....<r<~~...~~<
	defb 089h,001h,080h,080h,080h,080h,080h,080h,080h,080h,080h,067h,072h,007h,0e0h,00bh	; 723c  ...........gr...
	defb 0f0h,017h,0f8h,00fh,0f8h,02fh,0fch,03fh,0fch,03fh,0fch,03fh,0fch,03fh,0fch,03fh	; 724c  ...../.?.?.?.?.?
	defb 0fch,03fh,0fch,01fh,0f8h,01fh,0f8h,00fh,0f0h,007h,0e0h,08fh,002h,0e0h,0e0h,0e0h	; 725c  .?..............
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,067h,072h,007h,0e0h	; 726c  ............gr..
	defb 00fh,070h,01eh,0f8h,01fh,078h,03eh,0fch,03fh,0fch,03fh,0fch,03fh,0fch,03fh,0fch	; 727c  .p...x>.?.?.?.?.
	defb 03fh,0fch,03fh,0fch,01fh,0f8h,01fh,0f8h,00fh,0f0h,007h,0e0h,067h,072h,007h,0e0h	; 728c  ?.?.........gr..
	defb 00fh,0d0h,01fh,0e8h,01fh,0f0h,03fh,0f4h,03fh,0fch,03fh,0fch,03fh,0fch,03fh,0fch	; 729c  ......?.?.?.?.?.
	defb 03fh,0fch,03fh,0fch,01fh,0f8h,01fh,0f8h,00fh,0f0h,007h,0e0h,067h,072h,007h,0e0h	; 72ac  ?.?.........gr..
	defb 00fh,0f0h,01fh,0f8h,01fh,0f8h,03fh,0fch,03fh,0fch,03fh,0fch,03fh,0fch,03fh,0fch	; 72bc  ......?.?.?.?.?.
	defb 03fh,0fch,03fh,0fch,01fh,0f8h,01fh,0f8h,00fh,0f0h,007h,0e0h,0f8h,072h,007h,0e0h	; 72cc  ?.?..........r..
	defb 00fh,0f0h,01fh,0f8h,01fh,0f8h,02fh,0fch,037h,0fch,00bh,0fch,03bh,06ch,00bh,0fch	; 72dc  ....../.7...;l..
	defb 037h,0fch,02fh,0fch,01fh,0f8h,01fh,0f8h,00fh,0f0h,007h,0e0h,08fh,002h,020h,050h	; 72ec  7./........... P
	defb 070h,050h,0a0h,0c0h,0c0h,0c0h,0c0h,0c0h,0a0h,050h,070h,050h,070h,0f8h,072h,007h	; 72fc  pP.......PpPp.r.
	defb 0e0h,00fh,0f0h,01fh,0f8h,01fh,0f8h,03ch,03ch,03bh,0dch,034h,02ch,017h,0e8h,034h	; 730c  .......<<;.4,..4
	defb 02ch,03bh,0dch,03ch,03ch,01fh,0f8h,01fh,0f8h,00fh,0f0h,007h,0e0h,0f8h,072h,007h	; 731c  ,;.<<.........r.
	defb 0e0h,00fh,0f0h,01fh,0f8h,01fh,0f8h,03fh,0f4h,03fh,0ech,03fh,0d0h,036h,0dch,03fh	; 732c  .......?.?.?.6.?
	defb 0d0h,03fh,0ech,03fh,0f4h,01fh,0f8h,01fh,0f8h,00fh,0f0h,007h,0e0h,0f8h,072h,007h	; 733c  .?.?..........r.
	defb 0e0h,00fh,0f0h,01fh,0f8h,01fh,0f8h,03fh,0fch,03fh,0fch,03fh,0fch,036h,06ch,03fh	; 734c  .......?.?.?.6l?
	defb 0fch,03fh,0fch,03fh,0fch,01fh,0f8h,01fh,0f8h,00fh,0f0h,007h,0e0h,089h,073h,007h	; 735c  .?.?..........s.
	defb 0e0h,008h,010h,010h,008h,010h,008h,020h,004h,023h,0c4h,027h,064h,027h,0a4h,027h	; 736c  ....... .#.'d'.'
	defb 0a4h,023h,0c4h,020h,004h,010h,008h,010h,008h,008h,010h,007h,0e0h,08fh,002h,080h	; 737c  .#. ............
	defb 080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,089h,073h	; 738c  ...............s
	defb 000h,000h,000h,000h,007h,0e0h,008h,010h,010h,008h,023h,0c4h,027h,064h,027h,0a4h	; 739c  ..........#.'d'.
	defb 027h,0a4h,033h,0cch,018h,018h,00fh,0f0h,007h,0e0h,000h,000h,000h,000h,089h,073h	; 73ac  '.3............s
	defb 000h,000h,000h,000h,000h,000h,000h,000h,00fh,0f0h,013h,0c8h,027h,064h,027h,0a4h	; 73bc  ............'d'.
	defb 030h,00ch,01fh,0f8h,00fh,0f0h,000h,000h,000h,000h,000h,000h,000h,000h,089h,073h	; 73cc  0..............s
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,003h,0c0h,03fh,0fch,03fh,0fch	; 73dc  ............?.?.
	defb 03fh,0fch,003h,0c0h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,089h,073h	; 73ec  ?..............s
	defb 000h,000h,000h,000h,000h,000h,000h,000h,00fh,0f0h,01fh,0f8h,030h,00ch,027h,0a4h	; 73fc  ............0.'.
	defb 027h,0e4h,013h,0c8h,00fh,0f0h,000h,000h,000h,000h,000h,000h,000h,000h,089h,073h	; 740c  '..............s
	defb 000h,000h,000h,000h,007h,0e0h,00fh,0f0h,018h,018h,033h,0cch,027h,064h,027h,0a4h	; 741c  ..........3.'d'.
	defb 027h,0a4h,023h,0c4h,010h,008h,008h,010h,007h,0e0h,000h,000h,000h,000h,067h,072h	; 742c  '.#...........gr
	defb 001h,0c0h,003h,0f0h,00dh,0f8h,013h,0d4h,01fh,0ach,03fh,0ech,007h,058h,039h,0b8h	; 743c  ..........?..X9.
	defb 03eh,070h,02fh,050h,02fh,060h,017h,060h,016h,0c0h,00eh,080h,003h,000h,07ah,074h	; 744c  >p/P/`.`......zt
	defb 000h,000h,01ch,000h,02fh,000h,033h,0c0h,06dh,0f0h,076h,0f8h,0fdh,00ch,0ffh,072h	; 745c  ..../.3.m.v....r
	defb 0ffh,07eh,05eh,0feh,02eh,0fch,02dh,0e4h,01dh,098h,005h,0e0h,000h,000h,08fh,002h	; 746c  .~^...-.........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0d0h,067h	; 747c  ...............g
	defb 072h,000h,000h,000h,0c0h,001h,070h,003h,068h,006h,0e8h,006h,0f4h,00ah,0f4h,00eh	; 748c  r.....p.h.......
	defb 07ch,01dh,09ch,01ah,0e0h,037h,0fch,035h,0f8h,02bh,0c8h,01fh,0b0h,00fh,0c0h,067h	; 749c  |....7.5.+.....g
	defb 072h,000h,000h,000h,000h,007h,0a0h,019h,0b8h,027h,0b4h,03fh,074h,07fh,07ah,07eh	; 74ac  r........'.?t.z~
	defb 0ffh,04eh,0ffh,030h,0bfh,01fh,06eh,00dh,0b6h,003h,0cch,000h,0f4h,000h,038h,067h	; 74bc  .N.0..n.......8g
	defb 072h,007h,0e0h,00fh,0f0h,018h,018h,015h,0a8h,02dh,0b4h,00dh,0b0h,02dh,0b4h,000h	; 74cc  r........-...-..
	defb 000h,02dh,0b4h,00dh,0b0h,02dh,0b4h,015h,0a8h,018h,018h,00fh,0f0h,007h,0e0h,067h	; 74dc  .-...-.........g
	defb 072h,007h,0e0h,00fh,0f0h,01fh,0f8h,01fh,0f8h,030h,00ch,02dh,0b4h,02dh,0b4h,000h	; 74ec  r........0.-.-..
	defb 000h,00dh,0b0h,02dh,0b4h,030h,00ch,01fh,0f8h,01fh,0f8h,00fh,0f0h,007h,0e0h,067h	; 74fc  ...-.0.........g
	defb 072h,007h,0e0h,00fh,0f0h,01fh,0f8h,01fh,0f8h,03fh,0fch,03fh,0fch,01fh,0f8h,020h	; 750c  r........?.?... 
	defb 004h,03fh,0fch,03fh,0fch,03fh,0fch,01fh,0f8h,01fh,0f8h,00fh,0f0h,007h,0e0h,04bh	; 751c  .?.?.?.........K
	defb 075h,003h,0c0h,005h,0e0h,00bh,0f0h,00bh,0f0h,01fh,0f8h,03fh,0fch,03eh,07ch,037h	; 752c  u..........?.>|7
	defb 0ech,03eh,07ch,03fh,0fch,01fh,0f8h,00bh,0f0h,00bh,0f0h,005h,0e0h,003h,0c0h,08fh	; 753c  .>|?............
	defb 002h,070h,0f0h,0e0h,0f0h,090h,080h,060h,0d0h,060h,080h,090h,0f0h,0e0h,0f0h,070h	; 754c  .p.....`.`.....p
	defb 04bh,075h,003h,0c0h,007h,060h,00eh,0f0h,00eh,0f0h,01fh,0f8h,03fh,0fch,03eh,07ch	; 755c  Ku...`......?.>|
	defb 037h,0ech,03eh,07ch,03fh,0fch,01fh,0f8h,00eh,0f0h,00eh,0f0h,007h,060h,003h,0c0h	; 756c  7.>|?........`..
	defb 04bh,075h,003h,0c0h,007h,0a0h,00fh,0d0h,00fh,0d0h,01fh,0f8h,03fh,0fch,03eh,07ch	; 757c  Ku..........?.>|
	defb 037h,0ech,03eh,07ch,03fh,0fch,01fh,0f8h,00fh,0d0h,00fh,0d0h,007h,0a0h,003h,0c0h	; 758c  7.>|?...........
	defb 04bh,075h,003h,0c0h,007h,0e0h,00fh,0f0h,00fh,0f0h,01fh,0f8h,03fh,0fch,03eh,07ch	; 759c  Ku..........?.>|
	defb 037h,0ech,03eh,07ch,03fh,0fch,01fh,0f8h,00fh,0f0h,00fh,0f0h,007h,0e0h,003h,0c0h	; 75ac  7.>|?...........
	defb 0dch,075h,001h,0c0h,003h,0e0h,007h,0f0h,003h,0e0h,007h,0f0h,003h,0e0h,01fh,0fch	; 75bc  .u..............
	defb 01fh,0fch,01fh,0fch,003h,0e0h,007h,0f0h,003h,0e0h,007h,0f0h,003h,0e0h,001h,0c0h	; 75cc  ................
	defb 08fh,002h,0a0h,0b0h,080h,060h,080h,060h,050h,040h,050h,060h,080h,060h,080h,0b0h	; 75dc  .....`.`P@P`.`..
	defb 0a0h,00dh,076h,001h,0c0h,003h,0e0h,007h,0f0h,003h,0e0h,007h,0f0h,003h,0e0h,007h	; 75ec  ..v.............
	defb 0f0h,003h,0e0h,007h,0f0h,003h,0e0h,01fh,0fch,01fh,0fch,01fh,0fch,003h,0e0h,001h	; 75fc  ................
	defb 0c0h,08fh,002h,0a0h,0b0h,080h,060h,080h,060h,080h,060h,080h,060h,050h,040h,050h	; 760c  ......`.`.`.`P@P
	defb 0b0h,0a0h,03eh,076h,001h,0c0h,003h,0e0h,01fh,0fch,01fh,0fch,01fh,0fch,003h,0e0h	; 761c  ..>v............
	defb 007h,0f0h,003h,0e0h,007h,0f0h,003h,0e0h,007h,0f0h,003h,0e0h,007h,0f0h,003h,0e0h	; 762c  ................
	defb 001h,0c0h,08fh,002h,0a0h,0b0h,050h,040h,050h,060h,080h,060h,080h,060h,080h,060h	; 763c  ......P@P`.`.`.`
	defb 080h,0b0h,0a0h,06fh,076h,007h,0e0h,007h,0e0h,002h,0c0h,003h,040h,001h,080h,002h	; 764c  ...ov.......@...
	defb 0c0h,00bh,050h,01fh,0f8h,03fh,0fch,03fh,0fch,01fh,0f8h,00fh,0f0h,00bh,0f0h,005h	; 765c  ..P..?.?........
	defb 0e0h,003h,0c0h,08fh,002h,0e0h,070h,0e0h,0e0h,0e0h,0e0h,0e0h,070h,050h,0c0h,040h	; 766c  ......p.....pP.@
	defb 070h,0f0h,070h,0f0h,06fh,076h,007h,0e0h,007h,0e0h,001h,080h,002h,0c0h,003h,040h	; 767c  p.p.ov.........@
	defb 001h,080h,002h,0c0h,01fh,0f8h,03fh,0fch,03fh,0fch,01fh,0f8h,00fh,0f0h,00fh,0f0h	; 768c  ......?.?.......
	defb 007h,0e0h,003h,0c0h,06fh,076h,007h,0e0h,007h,0e0h,001h,080h,003h,0c0h,002h,0c0h	; 769c  ....ov..........
	defb 003h,040h,009h,090h,01fh,0f8h,03fh,0fch,03fh,0fch,01fh,0f8h,00fh,0f0h,00fh,0d0h	; 76ac  .@....?.?.......
	defb 007h,0a0h,003h,0c0h,0e0h,076h,006h,060h,00bh,0d0h,017h,0e8h,01fh,0f8h,003h,040h	; 76bc  .....v.`.......@
	defb 007h,0e0h,003h,040h,007h,0e0h,003h,040h,007h,0e0h,003h,040h,01fh,0f8h,017h,0e8h	; 76cc  ...@...@...@....
	defb 00bh,0d0h,006h,060h,08fh,002h,050h,050h,050h,040h,020h,0c0h,020h,0c0h,020h,0c0h	; 76dc  ...`..PPP@ . . .
	defb 020h,040h,050h,050h,050h,011h,077h,000h,000h,000h,000h,006h,060h,00bh,0d0h,017h	; 76ec   @PPP.w.....`...
	defb 0e8h,01fh,0f8h,003h,040h,007h,0e0h,003h,040h,01fh,0f8h,017h,0e8h,00bh,0d0h,006h	; 76fc  ....@...@.......
	defb 060h,000h,000h,000h,000h,08fh,002h,050h,050h,050h,050h,050h,040h,020h,0c0h,020h	; 770c  `......PPPPP@ . 
	defb 040h,050h,050h,050h,050h,050h,042h,077h,000h,000h,000h,000h,000h,000h,000h,000h	; 771c  @PPPPPBw........
	defb 006h,060h,00bh,0d0h,017h,0e8h,01fh,0f8h,017h,0e8h,00bh,0d0h,006h,060h,000h,000h	; 772c  .`...........`..
	defb 000h,000h,000h,000h,000h,000h,08fh,002h,050h,050h,050h,050h,050h,050h,050h,040h	; 773c  ........PPPPPPP@
	defb 050h,050h,050h,050h,050h,050h,050h,073h,077h,003h,0c0h,007h,0e0h,00fh,0f0h,00fh	; 774c  PPPPPPPsw.......
	defb 0f0h,01fh,0f8h,03ah,05ch,02eh,074h,015h,0a8h,01eh,078h,00ch,030h,004h,020h,008h	; 775c  ...:\.t...x.0. .
	defb 010h,004h,020h,000h,000h,004h,020h,08fh,002h,0e0h,0f0h,070h,0f0h,0d0h,080h,060h	; 776c  .. ... ....p...`
	defb 0d0h,040h,050h,080h,080h,080h,080h,080h,073h,077h,003h,0c0h,007h,0e0h,00fh,0f0h	; 777c  .@P.....sw......
	defb 00fh,0f0h,01fh,0f8h,03ah,05ch,02eh,074h,015h,0a8h,01eh,078h,00ch,030h,008h,010h	; 778c  ....:\.t...x.0..
	defb 004h,020h,000h,000h,000h,000h,000h,000h,0d6h,077h,055h,055h,055h,055h,055h,055h	; 779c  . .......wUUUUUU
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 77ac  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0efh,0efh,0efh,0efh,0efh,0efh,0ffh,0ffh	; 77bc  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,088h,006h,0e0h,0e0h,0e0h,060h	; 77cc  ...............`
	defb 080h,080h,080h,080h,0f0h,077h,000h,030h,000h,064h,07eh,0eah,0deh,0f1h,07eh,0eah	; 77dc  .....w.0.d~...~.
	defb 000h,064h,000h,030h,087h,002h,090h,090h,090h,080h,060h,060h,060h,0f0h,077h,000h	; 77ec  .d.0......```.w.
	defb 030h,000h,060h,07eh,0e8h,0deh,0f4h,07eh,0e8h,000h,060h,000h,030h,087h,002h,090h	; 77fc  0.`~...~..`.0...
	defb 090h,090h,080h,060h,060h,060h,022h,078h,01fh,000h,06fh,084h,0afh,0eah,0abh,079h	; 780c  ...```"x..o....y
	defb 0afh,0eah,06fh,084h,01fh,000h,087h,002h,090h,090h,080h,080h,080h,060h,060h,022h	; 781c  ..o..........``"
	defb 078h,01fh,000h,06fh,080h,0afh,0ech,0abh,07ah,0afh,0ech,06fh,080h,01fh,000h,05bh	; 782c  x..o....z..o...[
	defb 078h,003h,0c0h,007h,0a0h,00fh,0d0h,00fh,0d0h,01fh,0f8h,03fh,0fch,037h,0ech,036h	; 783c  x..........?.7.6
	defb 06ch,037h,0ech,03fh,0fch,01fh,0f8h,00fh,0d0h,00fh,0d0h,007h,0a0h,003h,0c0h,08fh	; 784c  l7.?............
	defb 002h,0a0h,0a0h,0a0h,0b0h,0b0h,070h,050h,040h,050h,070h,0b0h,0b0h,0a0h,0a0h,0a0h	; 785c  ......pP@Pp.....
	defb 05bh,078h,003h,0c0h,005h,0e0h,00bh,0f0h,00bh,0f0h,01fh,0f8h,03fh,0fch,037h,0ech	; 786c  [x..........?.7.
	defb 036h,06ch,037h,0ech,03fh,0fch,01fh,0f8h,00bh,0f0h,00bh,0f0h,005h,0e0h,003h,0c0h	; 787c  6l7.?...........
	defb 0ach,078h,008h,000h,01ch,018h,01ch,03ch,009h,0dch,007h,0ech,01fh,0e8h,033h,0f0h	; 788c  .x.....<......3.
	defb 027h,0f8h,02fh,0f8h,017h,0f0h,01fh,0e0h,00fh,080h,003h,030h,000h,068h,000h,030h	; 789c  './........0.h.0
	defb 08fh,002h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 78ac  ................
	defb 0e0h,0ach,078h,000h,010h,003h,038h,007h,0b8h,00eh,010h,009h,0c0h,007h,0e0h,00fh	; 78bc  ..x...8.........
	defb 0f0h,00fh,0d0h,00fh,0e8h,007h,0d8h,013h,030h,038h,000h,010h,000h,000h,000h,000h	; 78cc  ........08......
	defb 000h,0ach,078h,000h,000h,000h,000h,000h,000h,003h,000h,007h,080h,002h,010h,000h	; 78dc  ..x.............
	defb 000h,003h,080h,004h,0c0h,005h,0c0h,003h,0a0h,000h,070h,008h,030h,000h,000h,000h	; 78ec  ..........p.0...
	defb 000h,027h,079h,055h,055h,055h,055h,055h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 78fc  .'yUUUUU........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0efh,0efh,0efh,0efh	; 790c  ................
	defb 0efh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,088h,005h,0e0h,0e0h,0e0h	; 791c  ................
	defb 060h,080h,080h,080h,080h,051h,079h,007h,0e0h,00fh,0f0h,01fh,0f8h,01fh,0f8h,03fh	; 792c  `....Qy........?
	defb 0fch,03fh,0fch,03fh,0fch,037h,0ech,03fh,0fch,028h,014h,032h,04ch,017h,0e8h,012h	; 793c  .?.?.7.?.(.2L...
	defb 048h,008h,010h,007h,0e0h,08fh,002h,090h,090h,090h,080h,080h,080h,080h,060h,060h	; 794c  H.............``
	defb 060h,060h,060h,060h,060h,060h,082h,079h,007h,0e0h,00fh,0f0h,01bh,0d8h,01fh,0f8h	; 795c  ``````.y........
	defb 037h,0ech,038h,01ch,032h,04ch,037h,0ech,032h,04ch,038h,01ch,037h,0ech,01fh,0f8h	; 796c  7.8.2L7.2L8.7...
	defb 01bh,0d8h,00fh,0f0h,007h,0e0h,08fh,002h,080h,080h,080h,060h,060h,060h,060h,060h	; 797c  ...........`````
	defb 060h,060h,060h,060h,080h,080h,080h,0b3h,079h,007h,0e0h,008h,010h,012h,048h,017h	; 798c  ````....y.....H.
	defb 0e8h,032h,04ch,028h,014h,03fh,0fch,037h,0ech,03fh,0fch,03fh,0fch,03fh,0fch,01fh	; 799c  .2L(.?.7.?.?.?..
	defb 0f8h,01fh,0f8h,00fh,0f0h,007h,0e0h,08fh,002h,060h,060h,060h,060h,060h,060h,060h	; 79ac  .........```````
	defb 060h,080h,080h,080h,080h,090h,090h,090h,0e4h,079h,004h,020h,004h,020h,00ch,030h	; 79bc  `........y. . .0
	defb 00dh,0b0h,01dh,0b8h,01dh,0b8h,03dh,0bch,03dh,0bch,03dh,0bch,01dh,0b8h,01dh,0b8h	; 79cc  ......=.=.=.....
	defb 00dh,0b0h,00ch,030h,004h,020h,004h,020h,08fh,002h,070h,070h,070h,070h,070h,050h	; 79dc  ...0. . ..pppppP
	defb 050h,050h,050h,050h,040h,040h,040h,040h,040h,015h,07ah,004h,020h,004h,020h,00ch	; 79ec  PPPP@@@@@.z. . .
	defb 030h,00dh,0b0h,01dh,0b8h,01dh,0b8h,03dh,0bch,03dh,0bch,03dh,0bch,01dh,0b8h,01dh	; 79fc  0......=.=.=....
	defb 0b8h,00dh,0b0h,00ch,030h,004h,020h,004h,020h,08fh,002h,040h,040h,040h,040h,040h	; 7a0c  ....0. . ..@@@@@
	defb 070h,070h,070h,070h,070h,050h,050h,050h,050h,050h,046h,07ah,004h,020h,004h,020h	; 7a1c  pppppPPPPPFz. . 
	defb 00ch,030h,00dh,0b0h,01dh,0b8h,01dh,0b8h,03dh,0bch,03dh,0bch,03dh,0bch,01dh,0b8h	; 7a2c  .0......=.=.=...
	defb 01dh,0b8h,00dh,0b0h,00ch,030h,004h,020h,004h,020h,08fh,002h,050h,050h,050h,050h	; 7a3c  .....0. . ..PPPP
	defb 050h,040h,040h,040h,040h,040h,070h,070h,070h,070h,070h,077h,07ah,007h,0e0h,00fh	; 7a4c  P@@@@@pppppwz...
	defb 0f0h,01ch,038h,018h,018h,038h,01ch,031h,08ch,033h,04ch,033h,0cch,033h,0cch,031h	; 7a5c  ..8..8.1.3L3.3.1
	defb 08ch,038h,01ch,018h,018h,01ch,038h,00fh,0f0h,007h,0e0h,08fh,002h,030h,030h,030h	; 7a6c  .8....8......000
	defb 020h,020h,020h,020h,020h,020h,020h,020h,020h,0c0h,0c0h,0c0h,0a8h,07ah,003h,0c0h	; 7a7c           ....z..
	defb 007h,0e0h,00eh,070h,00ch,030h,018h,018h,019h,098h,01bh,058h,01bh,0d8h,01bh,0d8h	; 7a8c  ...p.0.....X....
	defb 019h,098h,018h,018h,00ch,030h,00eh,070h,007h,0e0h,003h,0c0h,08fh,002h,030h,030h	; 7a9c  .....0.p......00
	defb 030h,020h,020h,020h,020h,020h,020h,020h,020h,020h,0c0h,0c0h,0c0h,0a8h,07ah,001h	; 7aac  0         ....z.
	defb 080h,003h,0c0h,007h,0e0h,006h,060h,00ch,030h,00dh,0b0h,00fh,050h,00fh,0d0h,00fh	; 7abc  ......`.0...P...
	defb 0d0h,00dh,0b0h,00ch,030h,006h,060h,007h,0e0h,003h,0c0h,001h,080h,0a8h,07ah,001h	; 7acc  ....0.`.......z.
	defb 080h,001h,080h,001h,080h,001h,080h,001h,080h,001h,080h,003h,0c0h,003h,0c0h,003h	; 7adc  ................
	defb 0c0h,001h,080h,001h,080h,001h,080h,001h,080h,001h,080h,001h,080h,0a8h,07ah,001h	; 7aec  ..............z.
	defb 080h,003h,0c0h,007h,0e0h,006h,060h,00ch,030h,00dh,0b0h,00bh,070h,00bh,0f0h,00bh	; 7afc  ......`.0...p...
	defb 0f0h,00dh,0b0h,00ch,030h,006h,060h,007h,0e0h,003h,0c0h,001h,080h,0a8h,07ah,003h	; 7b0c  ....0.`.......z.
	defb 0c0h,007h,0e0h,00eh,070h,00ch,030h,018h,018h,019h,098h,01bh,058h,01bh,0d8h,01bh	; 7b1c  ....p.0.....X...
	defb 0d8h,019h,098h,018h,018h,00ch,030h,00eh,070h,007h,0e0h,003h,0c0h,059h,07bh,007h	; 7b2c  ......0.p....Y{.
	defb 0e0h,008h,010h,010h,008h,010h,008h,028h,014h,025h,0a4h,023h,0c4h,023h,0c4h,023h	; 7b3c  .......(.%.#.#.#
	defb 0c4h,025h,0a4h,028h,014h,010h,008h,010h,008h,008h,010h,007h,0e0h,08fh,002h,0a0h	; 7b4c  .%.(............
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,08ah,07bh	; 7b5c  ...............{
	defb 000h,000h,000h,000h,007h,0e0h,008h,010h,018h,018h,025h,0a4h,023h,0c4h,023h,0c4h	; 7b6c  ..........%.#.#.
	defb 021h,084h,035h,0ach,018h,018h,00fh,0f0h,007h,0e0h,000h,000h,000h,000h,08fh,002h	; 7b7c  !.5.............
	defb 080h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,080h,080h,0bbh	; 7b8c  ................
	defb 07bh,000h,000h,000h,000h,000h,000h,000h,000h,00fh,0f0h,015h,0a8h,023h,0c4h,021h	; 7b9c  {............#.!
	defb 084h,034h,02ch,01fh,0f8h,00fh,0f0h,000h,000h,000h,000h,000h,000h,000h,000h,08fh	; 7bac  .4,.............
	defb 002h,080h,080h,080h,080h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,080h,080h,080h,080h	; 7bbc  ................
	defb 0ech,07bh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,080h,03fh,0fch	; 7bcc  .{............?.
	defb 03fh,0fch,03fh,0fch,001h,080h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7bdc  ?.?.............
	defb 08fh,002h,080h,080h,080h,080h,080h,0a0h,0a0h,0a0h,0a0h,0a0h,080h,080h,080h,080h	; 7bec  ................
	defb 080h,01dh,07ch,000h,000h,000h,000h,000h,000h,000h,000h,00fh,0f0h,01fh,0f8h,034h	; 7bfc  ..|............4
	defb 02ch,021h,084h,023h,0c4h,015h,0a8h,00fh,0f0h,000h,000h,000h,000h,000h,000h,000h	; 7c0c  ,!.#............
	defb 000h,08fh,002h,080h,080h,080h,080h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,080h,080h	; 7c1c  ................
	defb 080h,080h,04eh,07ch,000h,000h,000h,000h,007h,0e0h,00fh,0f0h,018h,018h,035h,0ach	; 7c2c  ..N|..........5.
	defb 021h,084h,023h,0c4h,023h,0c4h,025h,0a4h,018h,018h,008h,010h,007h,0e0h,000h,000h	; 7c3c  !.#.#.%.........
	defb 000h,000h,08fh,002h,080h,080h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 7c4c  ................
	defb 0a0h,080h,080h,07fh,07ch,003h,0c0h,008h,010h,01bh,0d8h,018h,018h,034h,02ch,03fh	; 7c5c  ....|........4,?
	defb 0fch,03dh,0bch,03fh,0fch,03fh,0fch,03fh,0fch,03fh,0fch,01fh,0f8h,01fh,0f8h,00fh	; 7c6c  .=.?.?.?.?......
	defb 0f0h,007h,0e0h,08fh,002h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,020h,020h	; 7c7c  ..............  
	defb 020h,020h,020h,020h,0b0h,07ch,007h,0e0h,00dh,0b0h,01fh,0f8h,014h,028h,038h,01ch	; 7c8c      .|.......(8.
	defb 02bh,0d4h,038h,01ch,03bh,0dch,038h,01ch,02bh,0d4h,038h,01ch,014h,028h,01fh,0f8h	; 7c9c  +.8.;.8.+.8..(..
	defb 00dh,0b0h,007h,0e0h,08fh,002h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h	; 7cac  ................
	defb 0c0h,0c0h,0c0h,0c0h,0c0h,0e1h,07ch,003h,0c0h,00fh,0f0h,01fh,0f8h,01fh,0f8h,03fh	; 7cbc  ......|........?
	defb 0fch,03fh,0fch,03fh,0fch,03fh,0fch,03dh,0bch,03fh,0fch,034h,02ch,018h,018h,01bh	; 7ccc  .?.?.?.=.?.4,...
	defb 0d8h,008h,010h,003h,0c0h,08fh,002h,020h,020h,020h,020h,020h,020h,0c0h,0c0h,0c0h	; 7cdc  .......      ...
	defb 0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,012h,07dh,007h,0e0h,00fh,0f0h,01fh,0f8h,01fh,0f8h	; 7cec  .......}........
	defb 03fh,0fch,03fh,0fch,03fh,0fch,03fh,0fch,03fh,0fch,03fh,0fch,03fh,0fch,01fh,0f8h	; 7cfc  ?.?.?.?.?.?.?...
	defb 01fh,0f8h,00fh,0f0h,007h,0e0h,08fh,002h,020h,020h,020h,020h,020h,020h,020h,020h	; 7d0c  ........        
	defb 020h,020h,020h,020h,020h,020h,020h,043h,07dh,003h,040h,007h,0a0h,00fh,0d0h,01fh	; 7d1c         C}.@.....
	defb 0e8h,03fh,0f4h,03fh,0ech,007h,0f4h,007h,0ech,007h,0f4h,03fh,0ech,03fh,0f4h,01fh	; 7d2c  .?.?.......?.?..
	defb 0e8h,00fh,0d0h,007h,0a0h,003h,040h,08fh,002h,070h,070h,070h,070h,040h,050h,0c0h	; 7d3c  ......@..pppp@P.
	defb 020h,0c0h,050h,040h,070h,070h,070h,070h,074h,07dh,003h,0c0h,007h,0e0h,00fh,0f0h	; 7d4c   .P@ppppt}......
	defb 01fh,0f8h,03fh,0fch,03fh,0fch,038h,01ch,038h,01ch,038h,01ch,03fh,0fch,03fh,0fch	; 7d5c  ..?.?.8.8.8.?.?.
	defb 01fh,0f8h,00fh,0f0h,007h,0e0h,003h,0c0h,08fh,002h,070h,070h,070h,070h,040h,050h	; 7d6c  ..........pppp@P
	defb 0c0h,020h,0c0h,050h,040h,070h,070h,070h,070h,0a5h,07dh,002h,0c0h,005h,0e0h,00bh	; 7d7c  . .P@pppp.}.....
	defb 0f0h,017h,0f8h,02fh,0fch,037h,0fch,02fh,0e0h,037h,0e0h,02fh,0e0h,037h,0fch,02fh	; 7d8c  .../.7./.7./.7./
	defb 0fch,017h,0f8h,00bh,0f0h,005h,0e0h,002h,0c0h,08fh,002h,070h,070h,070h,070h,040h	; 7d9c  ...........pppp@
	defb 050h,0c0h,020h,0c0h,050h,040h,070h,070h,070h,070h,0d6h,07dh,003h,040h,006h,0e0h	; 7dac  P. .P@pppp.}.@..
	defb 00fh,070h,01eh,0f8h,03fh,07ch,03eh,0fch,03fh,07ch,03eh,0fch,03fh,07ch,03eh,0fch	; 7dbc  .p..?|>.?|>.?|>.
	defb 03fh,07ch,01eh,0f8h,00fh,070h,006h,0e0h,003h,040h,08fh,002h,070h,070h,070h,070h	; 7dcc  ?|...p...@..pppp
	defb 040h,050h,0c0h,020h,0c0h,050h,040h,070h,070h,070h,070h,00dh,07eh,043h,002h,006h	; 7ddc  @P. .P@pppp.~C..
	defb 027h,086h,01ch,03ch,09fh,038h,018h,0f9h,0f0h,00dh,062h,0d0h,00ch,094h,0bch,01ah	; 7dec  '..<.8....b.....
	defb 000h,00eh,039h,06ah,08ch,00ch,0f5h,028h,01fh,09bh,0d8h,013h,08eh,0fch,021h,004h	; 7dfc  ..9j...(......!.
	defb 022h,08ch,003h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,00dh	; 7e0c  "..````````````.
	defb 07eh,000h,000h,000h,004h,004h,000h,003h,004h,000h,001h,0cfh,020h,001h,0fbh,0c0h	; 7e1c  ~........... ...
	defb 007h,035h,080h,003h,042h,0c0h,001h,0a9h,0f0h,001h,0f7h,0c0h,001h,05ch,080h,002h	; 7e2c  .5..B........\..
	defb 008h,080h,000h,000h,000h,00dh,07eh,000h,000h,000h,000h,000h,000h,000h,08ch,080h	; 7e3c  ......~.........
	defb 000h,05fh,000h,000h,073h,000h,000h,025h,080h,000h,02bh,000h,000h,076h,000h,000h	; 7e4c  ._..s..%..+..v..
	defb 0bfh,000h,000h,008h,080h,000h,000h,000h,000h,000h,000h,00dh,07eh,000h,000h,000h	; 7e5c  ............~...
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,00ah,000h,000h,000h,000h,000h	; 7e6c  ................
	defb 02ah,000h,000h,000h,000h,000h,008h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7e7c  *...............
	defb 000h,0cbh,07eh,0ffh,0ffh,0ffh,0e0h,000h,000h,0c6h,031h,08ch,060h,000h,010h,080h	; 7e8c  ..~.......1.`...
	defb 000h,000h,026h,031h,0fch,090h,087h,021h,029h,04ah,010h,090h,081h,021h,028h,04ah	; 7e9c  ..&1...!)J...!(J
	defb 010h,090h,001h,000h,026h,04bh,090h,090h,027h,008h,021h,04ah,010h,080h,0e0h,021h	; 7eac  ....&K..'.!J...!
	defb 029h,04ah,010h,0c6h,0f1h,0b5h,066h,032h,010h,0ffh,0ffh,0ffh,0e0h,000h,000h,08ah	; 7ebc  )J....f2........
	defb 006h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,0f7h,07eh,003h,0c0h,00dh	; 7ecc  ............~...
	defb 0e0h,016h,0d0h,02fh,038h,02fh,068h,03fh,068h,01eh,0d0h,00dh,0a0h,003h,0c0h,001h	; 7edc  .../8/h?h.......
	defb 000h,002h,080h,005h,040h,006h,0c0h,003h,080h,001h,000h,08fh,002h,0e0h,0e0h,0e0h	; 7eec  ....@...........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,080h,080h,080h,080h,080h,080h,0f7h,07eh,003h,0c0h	; 7efc  .............~..
	defb 00dh,0e0h,016h,0d0h,02fh,038h,02fh,068h,03fh,068h,01eh,0d0h,00dh,0a0h,003h,0c0h	; 7f0c  ..../8/h?h......
	defb 001h,000h,000h,000h,002h,000h,000h,080h,000h,000h,002h,000h,036h,07fh,000h,020h	; 7f1c  ............6.. 
	defb 0c0h,070h,070h,04eh,00ch,0c3h,003h,000h,002h,000h,086h,002h,080h,080h,080h,080h	; 7f2c  .ppN............
	defb 080h,080h,036h,07fh,008h,000h,00eh,003h,073h,00eh,0c1h,030h,000h,0c0h,000h,080h	; 7f3c  ..6.....s..0....
	defb 05ch,07fh,008h,010h,030h,070h,018h,00eh,003h,002h,004h,008h,010h,008h,000h,000h	; 7f4c  \...0p..........
	defb 08eh,001h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h	; 7f5c  ................
	defb 05ch,07fh,010h,008h,00ch,018h,030h,030h,0e0h,060h,030h,018h,008h,008h,000h,000h	; 7f6c  \.....00.`0.....
	defb 081h,07fh,010h,038h,010h,083h,001h,080h,080h,080h,0a6h,07fh,020h,084h,010h,088h	; 7f7c  ...8........ ...
	defb 009h,0c8h,00fh,0f0h,006h,050h,004h,090h,00dh,0bch,03bh,0d0h,00dh,0a0h,005h,020h	; 7f8c  .....P....;.... 
	defb 00ah,070h,00dh,0f0h,017h,028h,012h,008h,022h,004h,08fh,002h,080h,080h,080h,080h	; 7f9c  .p...(..".......
	defb 080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,0d7h,07fh,000h,000h,000h	; 7fac  ................
	defb 000h,008h,000h,004h,010h,007h,020h,003h,0e0h,002h,070h,006h,0b8h,00dh,060h,005h	; 7fbc  ...... ...p...`.
	defb 040h,006h,0e0h,00bh,0a0h,001h,010h,001h,000h,000h,000h,08fh,002h,060h,060h,060h	; 7fcc  @............```
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,008h,080h,000h,000h	; 7fdc  ````````````....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,001h,0a0h,002h,040h,001h,020h	; 7fec  .............@. 
	defb 002h,0c0h,000h,080h,000h,000h,000h,000h,000h,000h,000h,000h,08fh,002h,060h,060h	; 7ffc  ..............``
	defb 060h,060h,060h,080h,080h,080h,080h,080h,080h,060h,060h,060h,060h,03bh,080h,000h	; 800c  ```......````;..
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,040h,000h,070h,000h,0fch,000h,033h	; 801c  .........@.p...3
	defb 0c0h,00dh,0b0h,00ah,050h,00ch,030h,007h,0e0h,010h,008h,03fh,0fch,02ah,054h,090h	; 802c  ....P.0....?.*T.
	defb 002h,0f0h,0f0h,0f0h,0f0h,0f0h,060h,060h,060h,060h,060h,060h,060h,060h,080h,080h	; 803c  ......````````..
	defb 080h,06fh,080h,000h,000h,000h,000h,001h,080h,001h,080h,001h,080h,001h,080h,001h	; 804c  .o..............
	defb 080h,000h,000h,003h,0c0h,00dh,0b0h,00ah,050h,00ch,030h,007h,0e0h,010h,008h,03fh	; 805c  ........P.0....?
	defb 0fch,02ah,054h,090h,002h,0f0h,0f0h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 806c  .*T....`````````
	defb 060h,060h,080h,080h,080h,0a3h,080h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 807c  ``..............
	defb 000h,000h,002h,000h,00eh,000h,03fh,003h,0cch,00dh,0b0h,00ah,050h,00ch,030h,007h	; 808c  ......?.....P.0.
	defb 0e0h,010h,008h,03fh,0fch,02ah,054h,090h,002h,0f0h,0f0h,0f0h,0f0h,0f0h,060h,060h	; 809c  ...?.*T.......``
	defb 060h,060h,060h,060h,060h,060h,080h,080h,080h,011h,032h,000h,000h,000h,000h,000h	; 80ac  ``````....2.....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 80bc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0ffh,0e7h	; 80cc  ................
	defb 0c7h,0cfh,0ffh,000h,0feh,000h,01fh,0ffh,0f1h,0ffh,0ffh,03fh,0ffh,0f8h,000h,0dfh	; 80dc  ...........?....
	defb 0a7h,047h,04eh,0fdh,000h,0feh,000h,01fh,0ffh,0f1h,0ffh,0ffh,03fh,0ffh,0f8h,000h	; 80ec  .GN.........?...
	defb 09fh,026h,046h,04ch,0f9h,000h,0f6h,000h,01dh,0ffh,0d1h,0dfh,0fdh,03bh,0ffh,0e8h	; 80fc  .&FL.........;..
	defb 000h,0ceh,063h,083h,087h,003h,000h,0e6h,000h,019h,0ffh,091h,09fh,0f9h,033h,0ffh	; 810c  ..c...........3.
	defb 0c8h,000h,00eh,003h,0ffh,087h,0f0h,000h,07ch,000h,01fh,001h,0f1h,0f0h,01fh,03eh	; 811c  ........|......>
	defb 07ch,0f8h,000h,00eh,003h,0ffh,087h,0f0h,000h,07ch,000h,01fh,001h,0f1h,0f0h,000h	; 812c  |........|......
	defb 000h,07ch,000h,000h,00eh,003h,083h,087h,003h,000h,07ch,000h,01fh,001h,0f1h,0f0h	; 813c  .|........|.....
	defb 000h,000h,07ch,000h,000h,01fh,007h,0c7h,0cfh,0ffh,000h,07ch,000h,01fh,001h,0f1h	; 814c  ..|........|....
	defb 0ffh,0ffh,000h,07ch,000h,000h,01dh,007h,047h,04eh,0fdh,000h,07ch,000h,01fh,0ffh	; 815c  ...|....GN..|...
	defb 0f1h,0ffh,0ffh,000h,07ch,000h,000h,019h,006h,046h,04ch,0f9h,000h,07ch,000h,01fh	; 816c  ....|....FL..|..
	defb 0ffh,0f1h,0ffh,0ffh,000h,07ch,000h,000h,000h,000h,000h,000h,000h,000h,07ch,000h	; 817c  .....|........|.
	defb 01fh,0ffh,0f0h,000h,01fh,000h,07ch,000h,000h,000h,000h,000h,000h,000h,000h,07ch	; 818c  ......|........|
	defb 000h,01fh,001h,0f0h,000h,01fh,000h,07ch,000h,000h,000h,000h,000h,000h,000h,000h	; 819c  .......|........
	defb 07ch,000h,01fh,001h,0f0h,000h,01fh,000h,07ch,000h,000h,000h,000h,000h,000h,000h	; 81ac  |.......|.......
	defb 000h,07ch,000h,01fh,001h,0f1h,0f0h,01fh,000h,07ch,000h,000h,000h,000h,000h,000h	; 81bc  .|.......|......
	defb 000h,000h,0fch,03fh,03fh,083h,0f9h,0ffh,0ffh,000h,0feh,000h,001h,0fch,000h,007h	; 81cc  ...??...........
	defb 0f0h,000h,000h,0ffh,0ffh,03fh,083h,0f9h,0ffh,0ffh,000h,0feh,000h,001h,0feh,000h	; 81dc  .....?..........
	defb 00fh,0f0h,000h,000h,0f7h,0fdh,03dh,083h,0d9h,0dfh,0fdh,000h,0f6h,000h,001h,0efh	; 81ec  ......=.........
	defb 000h,01fh,0b0h,000h,000h,0e7h,0f9h,039h,083h,099h,09fh,0f9h,000h,0e6h,000h,001h	; 81fc  .......9........
	defb 0cfh,080h,03fh,030h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 820c  ..?0............
	defb 001h,0ffh,0c0h,07fh,0f0h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 821c  ................
	defb 000h,000h,0ffh,0e0h,0ffh,0e0h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 822c  ................
	defb 000h,000h,000h,0ffh,0f1h,0ffh,0e0h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 823c  ................
	defb 000h,000h,000h,000h,0ffh,0fbh,0ffh,0e0h,000h,000h,000h,000h,000h,000h,000h,000h	; 824c  ................
	defb 000h,000h,000h,000h,000h,0ffh,0ffh,0ffh,0e3h,0f9h,0ffh,0ffh,03fh,0ffh,0e7h,0f3h	; 825c  ............?...
	defb 0ffh,0feh,07fh,003h,0f8h,000h,0ffh,0ffh,0ffh,0e3h,0f9h,0ffh,0ffh,03fh,0ffh,0e7h	; 826c  .............?..
	defb 0f3h,0ffh,0feh,07fh,003h,0f8h,000h,0ffh,0ffh,0ffh,0e3h,0d9h,0dfh,0fdh,03bh,0ffh	; 827c  ..............;.
	defb 0a7h,0b3h,0bfh,0fah,07bh,003h,0d8h,000h,0efh,07dh,0dfh,063h,099h,09fh,0f9h,033h	; 828c  ....{....}.c...3
	defb 0ffh,027h,033h,03fh,0f2h,073h,003h,098h,000h,0cfh,039h,09eh,061h,0f1h,0f0h,01fh	; 829c  .'3?.s....9.a...
	defb 03eh,003h,0e3h,0e3h,0e0h,03eh,03eh,001h,0f0h,000h,0ffh,01fh,01fh,0e1h,0f1h,0f0h	; 82ac  >....>>.........
	defb 000h,03eh,000h,003h,0e3h,0e0h,03eh,03fh,001h,0f0h,000h,0ffh,00eh,01fh,0e1h,0f1h	; 82bc  .>....>?........
	defb 0f0h,000h,03eh,000h,003h,0e3h,0e0h,03eh,03fh,081h,0f0h,000h,0ffh,000h,01fh,0e1h	; 82cc  ..>....>?.......
	defb 0f1h,0f0h,000h,03eh,000h,003h,0e3h,0e0h,03eh,03fh,0c1h,0f0h,000h,0ffh,000h,01fh	; 82dc  ...>....>?......
	defb 0e1h,0f1h,0f0h,000h,03eh,000h,003h,0e3h,0e0h,03eh,03fh,0e1h,0f0h,000h,0ffh,000h	; 82ec  ....>....>?.....
	defb 01fh,0e1h,0f1h,0ffh,0ffh,03fh,0ffh,0e3h,0e3h,0e0h,03eh,03fh,0f1h,0f0h,000h,0ffh	; 82fc  .....?....>?....
	defb 000h,01fh,0e1h,0f1h,0ffh,0ffh,03fh,0ffh,0e3h,0e3h,0e0h,03eh,03eh,0f9h,0f0h,000h	; 830c  ......?....>>...
	defb 0ffh,000h,01fh,0e1h,0f1h,0ffh,0ffh,03fh,0ffh,0e3h,0e3h,0e0h,03eh,03eh,07dh,0f0h	; 831c  .......?....>>}.
	defb 000h,0efh,000h,01fh,061h,0f1h,0ffh,0ffh,03fh,0ffh,0e3h,0e3h,0e0h,03eh,03eh,03fh	; 832c  ....a...?....>>?
	defb 0f0h,000h,0cfh,000h,01eh,061h,0f0h,000h,01fh,000h,003h,0e3h,0e3h,0e0h,03eh,03eh	; 833c  .....a........>>
	defb 01fh,0f0h,000h,0ffh,000h,01fh,0e1h,0f0h,000h,01fh,000h,003h,0e3h,0e3h,0e0h,03eh	; 834c  ...............>
	defb 03eh,00fh,0f0h,000h,0ffh,000h,01fh,0e1h,0f0h,000h,01fh,000h,003h,0e3h,0e3h,0e0h	; 835c  >...............
	defb 03eh,03eh,007h,0f0h,000h,0ffh,000h,01fh,0e1h,0f0h,000h,01fh,000h,003h,0e3h,0e3h	; 836c  >>..............
	defb 0e0h,03eh,03eh,003h,0f0h,001h,0ffh,080h,03fh,0f1h,0f1h,0f0h,01fh,03eh,003h,0e3h	; 837c  .>>.....?....>..
	defb 0e3h,0e0h,03eh,03eh,001h,0f0h,001h,0ffh,080h,03fh,0f3h,0f9h,0ffh,0ffh,03fh,0ffh	; 838c  ..>>.....?....?.
	defb 0e7h,0f3h,0ffh,0feh,07fh,003h,0f8h,001h,0ffh,080h,03fh,0f3h,0f9h,0ffh,0ffh,03fh	; 839c  ..........?....?
	defb 0ffh,0e7h,0f3h,0ffh,0feh,07fh,003h,0f8h,001h,0efh,080h,03fh,0b3h,0d9h,0dfh,0fdh	; 83ac  ...........?....
	defb 03bh,0ffh,0a7h,0b3h,0bfh,0fah,07bh,003h,0d8h,001h,0cfh,080h,03fh,033h,099h,09fh	; 83bc  ;.....{.....?3..
	defb 0f9h,033h,0ffh,027h,033h,03fh,0f2h,073h,003h,098h,000h,000h,000h,000h,000h,000h	; 83cc  .3.'3?.s........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 83dc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 83ec  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,01bh,084h,060h	; 83fc  ...............`
	defb 058h,06ch,05ch,06eh,05eh,06eh,05eh,06eh,05eh,06eh,05eh,06ch,05ch,068h,060h,090h	; 840c  Xl\n^n^n^n^l\h`.
	defb 001h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h	; 841c  ................
	defb 080h,01bh,084h,006h,01ah,036h,03ah,076h,07ah,076h,07ah,076h,07ah,076h,07ah,036h	; 842c  .....6:vzvzvzvz6
	defb 03ah,016h,00eh	; 843c

; ----------------------------------------------------------------------
; DATOS losetas: Las 256 losetas, ocho bytes cada una
;   0x843f..0x8c3f  (2048 bytes)
DATA_losetas:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0c0h,0c0h,0c0h,0c0h,0c0h,0c3h	; 843f  ................
	defb 000h,000h,003h,003h,003h,003h,003h,0c3h,0c3h,0c0h,0c0h,0c0h,0c0h,0c0h,080h,000h	; 844f  ................
	defb 0c3h,0c3h,003h,003h,003h,003h,000h,000h,080h,001h,001h,011h,001h,001h,001h,000h	; 845f  ................
	defb 000h,030h,071h,086h,080h,00fh,003h,001h,081h,000h,000h,018h,03ch,000h,000h,0c3h	; 846f  .0q.........<...
	defb 000h,00ch,08eh,061h,001h,0f0h,0c0h,080h,000h,000h,003h,0e0h,0e0h,00ch,00ch,000h	; 847f  ...a............
	defb 024h,000h,000h,0c3h,000h,000h,000h,000h,000h,000h,0c0h,007h,007h,030h,030h,000h	; 848f  $............00.
	defb 000h,080h,080h,080h,080h,080h,080h,080h,000h,000h,000h,000h,000h,000h,000h,000h	; 849f  ................
	defb 000h,001h,001h,001h,001h,001h,001h,000h,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh	; 84af  ................
	defb 000h,000h,000h,010h,018h,000h,000h,000h,0d0h,0e0h,0d0h,0e0h,0d0h,0e0h,0d0h,0e0h	; 84bf  ................
	defb 00fh,00fh,00fh,00fh,00fh,007h,003h,000h,0d0h,0e0h,0d0h,0e0h,0d0h,0a0h,040h,000h	; 84cf  ..............@.
	defb 000h,000h,000h,010h,018h,000h,000h,000h,03ch,081h,03ch,03ch,03ch,081h,03ch,03ch	; 84df  ........<.<<<.<<
	defb 03ch,042h,042h,042h,042h,042h,042h,03ch,000h,0c3h,000h,0c3h,000h,0c3h,000h,0c3h	; 84ef  <BBBBBB<........
	defb 000h,000h,000h,000h,000h,000h,055h,055h,03ch,03ch,0c0h,0e0h,0e0h,00fh,000h,000h	; 84ff  ......UU<<......
	defb 002h,001h,002h,001h,002h,001h,002h,001h,03ch,03ch,003h,007h,007h,0f0h,000h,000h	; 850f  ........<<......
	defb 00fh,0c0h,080h,080h,0e0h,0e0h,018h,018h,0f0h,003h,001h,001h,007h,007h,027h,007h	; 851f  ..............'.
	defb 0e0h,013h,013h,0e0h,080h,080h,0c0h,00fh,007h,0c8h,0c8h,007h,001h,001h,003h,0f0h	; 852f  ................
	defb 034h,038h,003h,003h,003h,038h,034h,038h,002h,001h,002h,005h,005h,0e4h,058h,0a0h	; 853f  48...848......X.
	defb 03ch,03ch,03ch,03ch,03ch,03ch,03ch,03ch,000h,000h,03ch,03ch,03ch,03ch,03ch,03ch	; 854f  <<<<<<<<..<<<<<<
	defb 000h,000h,000h,000h,080h,080h,035h,00ah,002h,002h,002h,005h,005h,0e4h,018h,0e0h	; 855f  ......5.........
	defb 040h,040h,040h,0a0h,0a0h,027h,018h,007h,003h,00fh,0e0h,0c0h,080h,080h,000h,000h	; 856f  @@@..'..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,040h,0b0h,0c8h,00bh,005h,005h,002h,001h	; 857f  ........@.......
	defb 000h,000h,080h,080h,0c0h,0e0h,00fh,003h,001h,002h,005h,005h,00bh,0c8h,030h,0c0h	; 858f  ..............0.
	defb 001h,002h,001h,002h,001h,002h,001h,002h,000h,000h,000h,000h,000h,000h,000h,000h	; 859f  ................
	defb 003h,00eh,033h,0c2h,0c3h,032h,00fh,002h,000h,080h,080h,080h,080h,081h,081h,081h	; 85af  ..3..2..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,001h,001h,001h,081h,081h,081h	; 85bf  ................
	defb 081h,081h,081h,080h,080h,080h,080h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 85cf  ................
	defb 081h,081h,081h,001h,001h,001h,001h,000h,000h,000h,000h,010h,018h,000h,000h,000h	; 85df  ................
	defb 0c1h,0e0h,0e0h,0f0h,003h,000h,000h,020h,030h,000h,0c0h,00fh,007h,003h,0c1h,0e1h	; 85ef  ....... 0.......
	defb 030h,000h,003h,0f0h,0e0h,0e0h,0c0h,0c1h,0e1h,0c1h,003h,007h,00fh,0c0h,000h,020h	; 85ff  0.............. 
	defb 000h,022h,034h,0a0h,010h,048h,009h,080h,011h,040h,008h,094h,008h,048h,082h,0b0h	; 860f  ."4..H...@...H..
	defb 001h,010h,088h,050h,010h,062h,026h,080h,000h,000h,080h,080h,0c0h,0e0h,007h,000h	; 861f  ...P.b&.........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,005h,005h,0e4h,098h,0e0h,000h	; 862f  ................
	defb 018h,018h,018h,081h,081h,042h,081h,081h,055h,0aah,000h,000h,010h,018h,000h,000h	; 863f  .....B..U.......
	defb 00dh,0e0h,0c0h,0c0h,0c0h,003h,004h,007h,0c0h,0a0h,0d0h,0d0h,0f0h,080h,080h,000h	; 864f  ................
	defb 000h,000h,000h,000h,000h,007h,007h,003h,000h,000h,010h,000h,000h,000h,080h,000h	; 865f  ................
	defb 003h,003h,000h,030h,030h,000h,003h,003h,000h,000h,000h,000h,001h,003h,003h,007h	; 866f  ...00...........
	defb 003h,0e0h,080h,000h,000h,000h,007h,0e0h,0c0h,007h,001h,000h,000h,000h,0e0h,007h	; 867f  ................
	defb 000h,000h,000h,000h,080h,0c0h,0c0h,0e0h,007h,007h,00fh,0e0h,0e0h,0e0h,00eh,004h	; 868f  ................
	defb 080h,000h,0c3h,091h,083h,019h,003h,006h,001h,000h,0c3h,089h,0c1h,098h,0c0h,060h	; 869f  ...............`
	defb 0e0h,0e0h,0f0h,007h,007h,007h,070h,020h,003h,001h,000h,000h,000h,000h,000h,000h	; 86af  ......p ........
	defb 005h,010h,060h,080h,04ah,035h,0e0h,007h,0a0h,008h,006h,001h,052h,0ach,007h,0e0h	; 86bf  ..`.J5......R...
	defb 0c0h,080h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,003h,003h,0f0h	; 86cf  ................
	defb 00bh,00bh,00bh,00bh,004h,003h,000h,000h,0d0h,0d0h,0d0h,0d0h,020h,0c0h,000h,000h	; 86df  ............ ...
	defb 000h,000h,000h,000h,000h,03ch,0c3h,03ch,000h,000h,000h,000h,000h,000h,000h,000h	; 86ef  .....<.<........
	defb 000h,000h,000h,000h,000h,0c0h,0c0h,00fh,000h,000h,000h,000h,000h,000h,055h,0aah	; 86ff  ..............U.
	defb 007h,001h,000h,000h,001h,006h,056h,0a8h,000h,000h,000h,000h,000h,000h,000h,000h	; 870f  ......V.........
	defb 00fh,0c0h,000h,000h,000h,000h,035h,00ah,0aah,000h,000h,004h,034h,038h,034h,038h	; 871f  ......5.....4848
	defb 000h,000h,000h,000h,000h,000h,000h,000h,03ch,081h,007h,003h,003h,007h,081h,03ch	; 872f  ........<......<
	defb 0c0h,0f0h,03ch,0c0h,0c0h,03ch,0f0h,0c0h,0e0h,0e0h,000h,000h,0e0h,0e0h,018h,018h	; 873f  ..<..<..........
	defb 003h,003h,000h,000h,003h,003h,00ch,00ch,0c0h,0c0h,0c0h,008h,0cch,033h,030h,03ch	; 874f  .............30<
	defb 000h,000h,000h,030h,033h,0cch,04ch,0cch,001h,080h,028h,014h,02ch,008h,050h,001h	; 875f  ...03.L...(.,.P.
	defb 05ah,019h,000h,022h,082h,011h,025h,082h,000h,000h,000h,010h,018h,000h,000h,000h	; 876f  Z.."..%.........
	defb 0c0h,0c0h,0c0h,0c0h,0c1h,0c1h,0c0h,0c0h,003h,003h,003h,003h,083h,083h,003h,003h	; 877f  ................
	defb 041h,0a0h,0d0h,017h,00bh,005h,002h,001h,080h,040h,0a0h,0d0h,0e8h,0b4h,005h,082h	; 878f  A........@......
	defb 001h,002h,005h,00bh,017h,02dh,0a0h,041h,082h,005h,00bh,0e8h,0d0h,0a0h,040h,080h	; 879f  .....-.A......@.
	defb 000h,000h,0cch,033h,000h,0cch,033h,000h,033h,0c9h,036h,032h,030h,080h,080h,080h	; 87af  ...3..3.3.620...
	defb 0cch,01ch,063h,036h,0c6h,001h,001h,001h,01ch,000h,000h,000h,000h,000h,000h,000h	; 87bf  ..c6............
	defb 000h,000h,000h,000h,000h,000h,000h,018h,00fh,0c0h,080h,080h,080h,080h,0c0h,00fh	; 87cf  ................
	defb 0f0h,003h,021h,021h,026h,021h,023h,0f0h,003h,003h,003h,003h,007h,0e0h,0c0h,0c0h	; 87df  ..!!&!#.........
	defb 0c0h,0c0h,0c0h,0c0h,0e0h,0d8h,013h,003h,003h,014h,023h,018h,0d8h,010h,0e0h,0c0h	; 87ef  ..........#.....
	defb 0c0h,028h,0c4h,018h,01bh,008h,007h,003h,00fh,003h,003h,003h,001h,001h,003h,003h	; 87ff  .(..............
	defb 0f0h,0c0h,0c0h,0c0h,080h,080h,0c0h,0c0h,000h,000h,000h,000h,000h,000h,000h,000h	; 880f  ................
	defb 03ch,003h,003h,003h,003h,03ch,0c0h,03ch,000h,080h,080h,081h,081h,081h,081h,081h	; 881f  <....<.<........
	defb 000h,000h,000h,000h,000h,000h,0c0h,020h,000h,001h,001h,081h,081h,081h,081h,081h	; 882f  ....... ........
	defb 081h,081h,081h,081h,081h,080h,080h,080h,000h,0c0h,000h,000h,000h,000h,000h,000h	; 883f  ................
	defb 081h,081h,081h,081h,081h,001h,001h,000h,000h,000h,000h,000h,000h,000h,007h,008h	; 884f  ................
	defb 008h,007h,000h,000h,000h,000h,000h,000h,0d0h,0d0h,0d0h,0d0h,0d0h,0d0h,000h,000h	; 885f  ................
	defb 0d0h,0d0h,0d0h,017h,01bh,00ch,003h,000h,00bh,00bh,00bh,0e8h,0d8h,030h,0c0h,000h	; 886f  .............0..
	defb 00bh,00bh,00bh,00bh,00bh,00bh,000h,000h,003h,00bh,00bh,02bh,02bh,054h,054h,054h	; 887f  ...........++TTT
	defb 054h,054h,054h,02bh,02bh,00bh,00bh,003h,0c0h,0d0h,0d0h,0d4h,0d4h,02ah,02ah,02ah	; 888f  TTT++........***
	defb 02ah,02ah,02ah,0d4h,0d4h,0d0h,0d0h,0c0h,03ch,081h,0c3h,000h,0c3h,000h,042h,03ch	; 889f  ***.....<.....B<
	defb 001h,001h,001h,001h,001h,001h,001h,001h,038h,03ch,038h,03ch,038h,03ch,038h,03ch	; 88af  ........8<8<8<8<
	defb 000h,003h,00fh,0c2h,080h,0f0h,0f0h,0f0h,000h,0c0h,0f0h,043h,001h,00fh,00fh,00fh	; 88bf  ...........C....
	defb 0f0h,0f0h,000h,08ah,0c0h,00fh,003h,000h,00fh,00fh,000h,051h,003h,0f0h,0c0h,000h	; 88cf  ...........Q....
	defb 00fh,00fh,00fh,00fh,031h,001h,003h,0c0h,0f0h,0f0h,0f0h,0f0h,08ch,080h,0c0h,003h	; 88df  ....1...........
	defb 000h,000h,000h,010h,018h,000h,000h,000h,060h,060h,060h,061h,061h,060h,060h,060h	; 88ef  ........```aa```
	defb 006h,006h,006h,086h,086h,006h,006h,006h,088h,0cch,011h,000h,000h,044h,0aah,044h	; 88ff  .............D.D
	defb 007h,003h,004h,007h,003h,003h,001h,000h,018h,03ch,018h,081h,03ch,042h,041h,0a2h	; 890f  .........<..<BA.
	defb 0e0h,060h,080h,0e0h,0c0h,0c0h,080h,000h,000h,001h,003h,003h,007h,007h,007h,007h	; 891f  .`..............
	defb 050h,060h,040h,089h,0b1h,042h,03ch,081h,000h,080h,040h,0c0h,0e0h,0e0h,0e0h,0e0h	; 892f  P`@..B<...@.....
	defb 089h,055h,022h,034h,01ch,018h,03ch,081h,000h,080h,0e0h,038h,00ch,002h,03ch,0c0h	; 893f  .U"4..<....8..<.
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,007h,01ch,030h,040h,03ch,003h	; 894f  ............0@<.
	defb 00fh,0c0h,007h,018h,020h,023h,024h,024h,024h,024h,023h,020h,018h,007h,0c0h,00fh	; 895f  .... #$$$$# ....
	defb 049h,049h,089h,009h,031h,0c1h,007h,0e0h,0e0h,007h,0c1h,031h,009h,089h,049h,049h	; 896f  II..1......1..II
	defb 0c0h,080h,0c0h,00fh,033h,03ch,0c0h,0c0h,000h,000h,000h,000h,000h,000h,000h,000h	; 897f  ....3<..........
	defb 003h,001h,003h,0f0h,0cch,03ch,003h,003h,0c0h,0c0h,03ch,033h,00fh,0c0h,080h,0c0h	; 898f  .....<....<3....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,003h,003h,03ch,0cch,0f0h,003h,001h,003h	; 899f  ..........<.....
	defb 0c0h,080h,0c0h,00fh,033h,03ch,0c0h,0c0h,000h,000h,000h,000h,000h,000h,000h,010h	; 89af  ....3<..........
	defb 003h,001h,003h,0f0h,0cch,03ch,003h,003h,0c0h,0c0h,03ch,033h,00fh,0e0h,080h,0c0h	; 89bf  .....<....<3....
	defb 018h,000h,000h,000h,000h,000h,000h,000h,003h,003h,03ch,0cch,0f0h,003h,001h,003h	; 89cf  ..........<.....
	defb 000h,080h,080h,081h,081h,081h,081h,081h,000h,000h,000h,000h,000h,000h,0e0h,010h	; 89df  ................
	defb 000h,000h,000h,000h,000h,000h,007h,008h,000h,001h,001h,081h,081h,081h,081h,081h	; 89ef  ................
	defb 081h,081h,081h,081h,081h,080h,080h,080h,010h,0f0h,000h,000h,000h,000h,000h,000h	; 89ff  ................
	defb 008h,007h,000h,000h,000h,000h,000h,000h,081h,081h,081h,081h,081h,001h,001h,000h	; 8a0f  ................
	defb 003h,00fh,013h,0c2h,0c1h,080h,080h,080h,000h,000h,000h,000h,000h,080h,040h,040h	; 8a1f  ..............@@
	defb 000h,000h,000h,000h,000h,001h,002h,002h,0c0h,0f0h,0c8h,043h,083h,001h,001h,001h	; 8a2f  ...........C....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,020h,020h,010h,010h,010h,010h,020h,020h	; 8a3f  ........  ....  
	defb 004h,004h,008h,008h,008h,008h,004h,004h,000h,000h,0c0h,0c0h,000h,000h,0c0h,0c0h	; 8a4f  ................
	defb 080h,080h,080h,0c1h,0c2h,013h,00fh,003h,041h,042h,084h,008h,008h,010h,010h,010h	; 8a5f  ........AB......
	defb 082h,042h,021h,010h,010h,008h,008h,008h,001h,001h,001h,083h,043h,0c8h,0f0h,0c0h	; 8a6f  .B!.........C...
	defb 000h,000h,003h,003h,000h,000h,003h,003h,08ch,002h,000h,09ch,081h,018h,032h,008h	; 8a7f  ..............2.
	defb 000h,001h,003h,005h,007h,00bh,0c8h,020h,001h,001h,003h,007h,006h,00bh,00dh,00dh	; 8a8f  ....... ........
	defb 00ch,00fh,007h,00fh,017h,0c0h,0a8h,050h,080h,0c0h,0a0h,0e0h,0d0h,007h,00bh,000h	; 8a9f  .......P........
	defb 080h,0c0h,0c0h,0a0h,0d0h,0d0h,0f0h,0e0h,0d0h,0d0h,0f0h,0b8h,013h,003h,009h,002h	; 8aaf  ................
	defb 082h,010h,020h,028h,004h,040h,000h,011h,001h,000h,008h,020h,004h,008h,000h,042h	; 8abf  .. (.@..... ...B
	defb 088h,000h,041h,006h,008h,008h,010h,080h,0c0h,0c0h,0a0h,0f0h,0b0h,0d8h,0d4h,000h	; 8acf  ..A.............
	defb 040h,030h,027h,024h,033h,04dh,008h,031h,040h,080h,0a0h,000h,040h,000h,000h,000h	; 8adf  @0'$3M.1@...@...
	defb 000h,003h,007h,00ch,00bh,01dh,033h,0cch,000h,040h,022h,04bh,013h,02ah,0c4h,000h	; 8aef  ......3..@"K.*..
	defb 080h,010h,006h,038h,00ch,010h,00ah,000h,055h,0aah,015h,0aah,055h,022h,055h,0aah	; 8aff  ...8....U...U"U.
	defb 000h,020h,0c0h,014h,053h,050h,088h,031h,0c0h,0b0h,012h,02ch,082h,000h,044h,000h	; 8b0f  . ..SP.1...,..D.
	defb 000h,000h,000h,032h,000h,042h,030h,000h,003h,03ch,084h,02ah,054h,083h,040h,000h	; 8b1f  ...2.B0..<.*T.@.
	defb 000h,000h,000h,080h,0c0h,0f0h,043h,010h,0c1h,01ch,081h,032h,008h,000h,020h,040h	; 8b2f  ......C....2.. @
	defb 000h,000h,000h,000h,003h,00eh,039h,00ah,000h,004h,020h,044h,028h,092h,000h,000h	; 8b3f  ......9... D(...
	defb 00fh,0c0h,083h,007h,003h,0c0h,0c3h,043h,021h,000h,084h,000h,000h,000h,030h,030h	; 8b4f  .......C!.....00
	defb 04ch,000h,09ch,000h,000h,00ch,030h,030h,0f0h,003h,01eh,00fh,0c0h,001h,006h,007h	; 8b5f  L.....00........
	defb 000h,000h,000h,000h,080h,080h,0c0h,0e0h,0e0h,0d0h,0f0h,013h,0d2h,011h,004h,008h	; 8b6f  ................
	defb 000h,000h,000h,000h,000h,001h,003h,007h,007h,005h,00bh,00eh,035h,0c0h,004h,020h	; 8b7f  ............5.. 
	defb 040h,000h,040h,030h,018h,034h,00eh,032h,00ch,010h,0a8h,030h,0c8h,050h,053h,0cch	; 8b8f  @.@0.4.2...0.PS.
	defb 000h,024h,008h,008h,018h,034h,030h,068h,010h,008h,002h,00ch,016h,00ch,0cch,048h	; 8b9f  .$...40h.......H
	defb 00ah,0c0h,070h,02ah,06ah,070h,0c0h,00ah,0aah,000h,000h,0aah,0aah,000h,000h,0aah	; 8baf  ..p*jp..........
	defb 0a0h,007h,01ch,0ach,0a8h,01ch,007h,0a0h,000h,03ch,000h,0c3h,000h,0c3h,000h,03ch	; 8bbf  .........<.....<
	defb 0c0h,0b0h,0cch,083h,0c3h,08ch,0f0h,080h,000h,000h,000h,000h,000h,000h,000h,000h	; 8bcf  ................
	defb 032h,0c8h,024h,066h,099h,000h,000h,000h,055h,000h,000h,000h,000h,010h,000h,000h	; 8bdf  2.$f....U.......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,080h,080h,080h,0c0h,0c0h,0e0h,007h,001h	; 8bef  ................
	defb 0c0h,0f0h,003h,001h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8bff  ................
	defb 000h,003h,00fh,01bh,017h,0c0h,0c0h,0c0h,001h,001h,001h,00bh,013h,007h,0e0h,080h	; 8c0f  ................
	defb 000h,000h,000h,000h,0aah,000h,000h,000h,0f0h,001h,000h,000h,001h,003h,0e0h,000h	; 8c1f  ................
	defb 007h,0e0h,080h,010h,020h,023h,063h,0e0h,000h,0c3h,0c3h,0c3h,000h,0c3h,0c3h,000h	; 8c2f  .... #c.........

; ----------------------------------------------------------------------
; DATOS colores_losetas: Sus colores
;   0x8c3f..0x943f  (2048 bytes)
DATA_colores_losetas:
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,000h,007h,057h,054h,054h,054h,054h,054h	; 8c3f  ..........WTTTTT
	defb 000h,007h,007h,004h,004h,004h,004h,004h,054h,054h,054h,054h,054h,054h,050h,000h	; 8c4f  ........TTTTTTP.
	defb 004h,004h,004h,004h,004h,004h,000h,000h,04ah,0a4h,0a4h,0a4h,0a4h,0a4h,0a4h,004h	; 8c5f  ........J.......
	defb 008h,0f8h,0f8h,08fh,08fh,0f8h,0f8h,0f8h,08fh,00fh,00fh,0f0h,0f0h,00fh,00fh,0f0h	; 8c6f  ................
	defb 008h,0f8h,0f8h,08fh,08fh,0f8h,0f8h,0f8h,008h,008h,0f8h,08fh,08fh,0f8h,0f8h,008h	; 8c7f  ................
	defb 00fh,00fh,00fh,0f8h,008h,008h,008h,008h,008h,008h,0f8h,08fh,08fh,0f8h,0f8h,008h	; 8c8f  ................
	defb 007h,07eh,07eh,07eh,07eh,07eh,07eh,074h,007h,00eh,00eh,00eh,00eh,00eh,00eh,004h	; 8c9f  .~~~~~~t........
	defb 007h,04eh,04eh,04eh,04eh,04eh,04eh,004h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 8caf  .NNNNNN.........
	defb 00eh,00eh,00eh,03eh,04eh,00eh,00eh,00eh,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 8cbf  ...>N...........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,000h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,000h	; 8ccf  ................
	defb 00eh,00eh,00eh,03eh,04eh,00eh,00eh,005h,0e0h,00fh,0e0h,0f0h,0e0h,00fh,0e0h,0f0h	; 8cdf  ...>N...........
	defb 090h,090h,009h,009h,009h,009h,090h,090h,006h,060h,006h,060h,006h,060h,006h,060h	; 8cef  .........`.`.`.`
	defb 007h,00eh,00eh,00eh,00eh,00eh,0e0h,00eh,0e0h,0e0h,00eh,00eh,00eh,0e0h,000h,000h	; 8cff  ................
	defb 00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,0e0h,0e0h,00eh,00eh,00eh,0e0h,000h,000h	; 8d0f  ................
	defb 070h,007h,007h,007h,074h,074h,047h,047h,070h,007h,007h,007h,074h,074h,074h,074h	; 8d1f  p...ttGGp...tttt
	defb 074h,047h,047h,074h,007h,007h,007h,070h,074h,047h,047h,074h,007h,007h,007h,070h	; 8d2f  tGGt...ptGGt...p
	defb 0e0h,0e0h,0c3h,0c3h,0c3h,0e0h,0e0h,0e0h,00eh,00eh,00eh,00eh,00eh,0e0h,0e0h,0e0h	; 8d3f  ................
	defb 0e4h,0e4h,0e4h,0e4h,0e4h,0e4h,0e4h,0e4h,00bh,00bh,030h,0b0h,0b0h,0b0h,0e4h,0e4h	; 8d4f  ..........0.....
	defb 00eh,00eh,00eh,00eh,00eh,00eh,0e0h,0e0h,009h,009h,009h,009h,009h,090h,090h,090h	; 8d5f  ................
	defb 009h,009h,009h,009h,009h,090h,090h,090h,0e0h,0e0h,00eh,00eh,00eh,00eh,00eh,00eh	; 8d6f  ................
	defb 00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,0e0h,0e0h,0e0h,00eh,00eh,00eh,00eh,00eh	; 8d7f  ................
	defb 00eh,00eh,00eh,00eh,00eh,00eh,0e0h,0e0h,00eh,00eh,00eh,00eh,00eh,0e0h,0e0h,0e0h	; 8d8f  ................
	defb 00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh	; 8d9f  ................
	defb 050h,050h,050h,050h,050h,050h,050h,050h,00ah,0a6h,0a6h,0a6h,0a6h,0a6h,0a6h,0a6h	; 8daf  PPPPPPPP........
	defb 00ah,006h,006h,006h,006h,00ah,006h,006h,00ah,006h,006h,006h,006h,006h,006h,006h	; 8dbf  ................
	defb 0a6h,0a6h,0a6h,0a6h,0a6h,0a6h,0a6h,000h,006h,006h,000h,006h,006h,006h,006h,000h	; 8dcf  ................
	defb 006h,006h,006h,006h,006h,006h,006h,000h,00ah,000h,006h,0a6h,046h,006h,000h,009h	; 8ddf  ............F...
	defb 0c8h,0c8h,0c8h,0c8h,08ch,00ch,00ch,0ach,04ch,00ch,08ch,0c8h,0c8h,0c8h,0c8h,0c8h	; 8def  ........L.......
	defb 04ch,00ch,08ch,0c8h,0c8h,0c8h,0c8h,0c8h,0c8h,0c8h,0c8h,0c8h,0c8h,08ch,00ch,0ach	; 8dff  L...............
	defb 006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h	; 8e0f  ................
	defb 006h,006h,006h,006h,006h,006h,006h,006h,00eh,00eh,00eh,00eh,00eh,00eh,0e0h,000h	; 8e1f  ................
	defb 00eh,00eh,00eh,00eh,00eh,00eh,00eh,007h,00eh,00eh,00eh,00eh,0e0h,0e0h,0e0h,000h	; 8e2f  ................
	defb 060h,060h,060h,006h,006h,060h,006h,006h,0e0h,0e0h,00eh,00eh,03eh,04eh,00eh,00eh	; 8e3f  ```..`......>N..
	defb 0e0h,00eh,00eh,00eh,00eh,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,000h	; 8e4f  ................
	defb 007h,00ch,00ch,00ch,007h,0e0h,0e0h,0e0h,007h,00ch,07ch,00ch,007h,000h,0e0h,000h	; 8e5f  ..........|.....
	defb 007h,07ch,00ch,06ch,06ch,00ch,07ch,007h,000h,000h,000h,000h,080h,080h,080h,080h	; 8e6f  .|.ll.|.........
	defb 080h,008h,008h,008h,008h,008h,078h,087h,080h,008h,008h,008h,008h,008h,078h,087h	; 8e7f  ......x.......x.
	defb 000h,000h,000h,000h,080h,080h,080h,080h,080h,080h,080h,008h,008h,008h,080h,080h	; 8e8f  ................
	defb 087h,007h,0f0h,0f0h,0f0h,00fh,00fh,00fh,087h,007h,0f0h,0f0h,0f0h,00fh,00fh,00fh	; 8e9f  ................
	defb 080h,080h,080h,008h,008h,008h,080h,080h,0f0h,0f0h,000h,000h,000h,000h,000h,000h	; 8eaf  ................
	defb 00fh,00fh,00fh,00fh,0f0h,0f0h,00fh,0f0h,00fh,00fh,00fh,00fh,0f0h,0f0h,00fh,0f0h	; 8ebf  ................
	defb 0f0h,0f0h,000h,000h,000h,000h,000h,000h,00eh,00eh,00eh,00eh,00eh,005h,005h,050h	; 8ecf  ...............P
	defb 080h,080h,080h,080h,080h,080h,000h,000h,080h,080h,080h,080h,080h,080h,000h,000h	; 8edf  ................
	defb 008h,008h,008h,008h,008h,080h,080h,080h,00eh,00eh,00eh,00eh,00eh,005h,005h,005h	; 8eef  ................
	defb 00eh,00eh,00eh,00eh,00eh,005h,005h,050h,00bh,00bh,00bh,00bh,00bh,00bh,0b0h,0b0h	; 8eff  .......P........
	defb 00bh,00bh,00bh,00bh,00bh,00bh,0b0h,0b0h,000h,000h,000h,000h,000h,000h,000h,000h	; 8f0f  ................
	defb 0b0h,00bh,00bh,00bh,00bh,00bh,0b0h,0b0h,040h,004h,004h,004h,040h,040h,040h,040h	; 8f1f  ........@...@@@@
	defb 000h,000h,000h,007h,007h,000h,000h,000h,020h,002h,020h,020h,020h,020h,002h,020h	; 8f2f  ........ .    . 
	defb 080h,080h,080h,078h,078h,080h,080h,080h,0e4h,0e4h,007h,00eh,0e4h,0e4h,04eh,04eh	; 8f3f  ...xx.........NN
	defb 0e4h,0e4h,007h,00eh,0e4h,0e4h,04eh,04eh,005h,005h,007h,00dh,0c0h,080h,005h,030h	; 8f4f  ......NN.......0
	defb 005h,005h,007h,005h,0a0h,040h,007h,0d0h,006h,006h,006h,006h,006h,006h,006h,006h	; 8f5f  .....@..........
	defb 0a0h,00ah,00ah,06ah,0a6h,006h,006h,006h,00ah,004h,00ch,0ach,00ch,00ch,007h,00eh	; 8f6f  ...j............
	defb 0ach,0ach,0ach,0ach,0ach,0ach,0ach,0ach,07ch,07ch,07ch,07ch,07ch,07ch,07ch,07ch	; 8f7f  ........||||||||
	defb 00ch,00ch,00ch,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,00ch,00ch	; 8f8f  ................
	defb 0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,00ch,00ch,00ch,00ch,00ch,0c0h,0c0h,0c0h,0c0h,0c0h	; 8f9f  ................
	defb 000h,000h,0e0h,0e0h,000h,0e0h,0e0h,000h,080h,020h,040h,00ah,060h,007h,005h,005h	; 8faf  ......... @.`...
	defb 050h,060h,0a0h,0d0h,030h,007h,005h,005h,04ch,00ch,00ch,00ch,007h,007h,004h,004h	; 8fbf  P`..0...L.......
	defb 00ah,00ah,004h,004h,00ch,00ch,00ch,0ach,0e0h,00eh,00eh,00eh,00eh,00eh,00eh,0e0h	; 8fcf  ................
	defb 0e0h,00eh,00eh,00eh,0e0h,00eh,00eh,0e0h,0b0h,0b0h,0b0h,0b0h,070h,007h,007h,007h	; 8fdf  ............p...
	defb 0b0h,0b0h,0b0h,0b0h,070h,070h,007h,007h,005h,050h,005h,050h,050h,050h,050h,050h	; 8fef  ....pp...P.PPPPP
	defb 005h,050h,005h,050h,050h,050h,050h,050h,060h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 8fff  .P.PPPPP`.......
	defb 060h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,000h,00ch,00dh,005h,005h,000h,004h,000h	; 900f  `...............
	defb 0a0h,00ch,00dh,005h,005h,050h,040h,040h,007h,074h,074h,074h,074h,074h,074h,074h	; 901f  .....P@@.ttttttt
	defb 007h,004h,004h,007h,004h,004h,047h,074h,007h,004h,004h,004h,004h,004h,004h,004h	; 902f  ......Gt........
	defb 074h,074h,074h,074h,074h,074h,074h,070h,004h,040h,004h,004h,000h,004h,004h,000h	; 903f  tttttttp.@......
	defb 004h,004h,004h,004h,004h,004h,004h,000h,007h,004h,004h,007h,004h,004h,047h,004h	; 904f  ..............G.
	defb 004h,040h,004h,004h,000h,004h,004h,000h,005h,005h,005h,005h,005h,005h,000h,000h	; 905f  .@..............
	defb 005h,005h,005h,050h,050h,050h,050h,000h,005h,005h,005h,050h,050h,050h,050h,000h	; 906f  ...PPPP....PPPP.
	defb 005h,005h,005h,005h,005h,005h,000h,000h,050h,050h,050h,050h,050h,005h,005h,005h	; 907f  ........PPPPP...
	defb 005h,005h,005h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,005h,005h,005h	; 908f  ...PPPPPPPPPP...
	defb 005h,005h,005h,050h,050h,050h,050h,050h,050h,005h,050h,005h,050h,005h,050h,050h	; 909f  ...PPPPPP.P.P.PP
	defb 074h,074h,074h,074h,074h,074h,074h,074h,040h,040h,040h,040h,040h,040h,040h,040h	; 90af  tttttttt@@@@@@@@
	defb 000h,0b0h,0b0h,00bh,00bh,0b0h,0b8h,0b0h,000h,0b0h,0b0h,00bh,00bh,0b0h,0b8h,0b0h	; 90bf  ................
	defb 0e8h,0e0h,00eh,00eh,00eh,0e0h,0e0h,000h,0e8h,0e0h,00eh,00eh,00eh,0e0h,0e0h,000h	; 90cf  ................
	defb 050h,050h,050h,050h,005h,005h,005h,050h,050h,050h,050h,050h,005h,005h,005h,050h	; 90df  PPPP...PPPPP...P
	defb 006h,00ah,008h,0a8h,048h,008h,006h,008h,0a8h,0a8h,0a8h,0a8h,0a8h,0a8h,0a8h,0a8h	; 90ef  ....H...........
	defb 068h,068h,068h,068h,068h,068h,068h,068h,0a0h,0a0h,00ah,00ah,009h,0a4h,0a4h,0a4h	; 90ff  hhhhhhhh........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,000h,080h,080h,080h,0f0h,00fh,00fh,00fh,00fh	; 910f  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,000h,000h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 911f  ................
	defb 00fh,00fh,00fh,00fh,00fh,00fh,00fh,0f0h,000h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 912f  ................
	defb 020h,020h,020h,020h,020h,020h,020h,002h,000h,040h,040h,040h,040h,040h,040h,040h	; 913f         ..@@@@@@@
	defb 004h,004h,004h,000h,000h,000h,000h,004h,000h,040h,040h,040h,040h,040h,040h,040h	; 914f  .........@@@@@@@
	defb 020h,002h,002h,002h,002h,002h,002h,002h,003h,003h,003h,003h,003h,003h,003h,030h	; 915f   ..............0
	defb 002h,002h,002h,002h,002h,002h,002h,020h,030h,003h,003h,003h,003h,003h,003h,003h	; 916f  ....... 0.......
	defb 00ch,00ch,0c6h,06ch,06ch,06ch,0c6h,0c6h,00ch,00ch,006h,006h,006h,006h,00ah,00ah	; 917f  ...lll..........
	defb 00ch,00ch,0c6h,06ch,06ch,06ch,0c6h,0c6h,0c6h,0c6h,06ch,06ch,06ch,0c6h,00ch,00ch	; 918f  ...lll....lll...
	defb 00ah,00ah,006h,006h,006h,006h,00ch,00ch,0c6h,0c6h,06ch,06ch,06ch,0c6h,00ch,00ch	; 919f  ..........lll...
	defb 006h,006h,064h,046h,046h,046h,064h,064h,006h,006h,004h,004h,004h,004h,007h,087h	; 91af  ..dFFFdd........
	defb 006h,006h,064h,046h,046h,046h,064h,064h,064h,064h,046h,046h,046h,064h,006h,006h	; 91bf  ..dFFFddddFFFd..
	defb 047h,007h,004h,004h,004h,004h,006h,006h,064h,064h,046h,046h,046h,064h,006h,006h	; 91cf  G.......ddFFFd..
	defb 007h,07eh,07eh,07eh,07eh,07eh,07eh,07eh,007h,00eh,00eh,007h,00eh,00eh,0e7h,07eh	; 91df  .~~~~~~~.......~
	defb 007h,00eh,00eh,007h,00eh,00eh,0e7h,00eh,007h,00eh,00eh,00eh,00eh,00eh,00eh,00eh	; 91ef  ................
	defb 07eh,07eh,07eh,07eh,07eh,07eh,07eh,070h,07eh,0e0h,00eh,00eh,000h,00eh,00eh,000h	; 91ff  ~~~~~~~p~.......
	defb 00eh,0e0h,00eh,00eh,000h,00eh,00eh,000h,00eh,00eh,00eh,00eh,00eh,00eh,00eh,000h	; 920f  ................
	defb 0e0h,0e0h,0e0h,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh	; 921f  ................
	defb 00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,0e0h,0e0h,0e0h,00eh,00eh,00eh,00eh,00eh	; 922f  ................
	defb 007h,007h,007h,007h,007h,007h,007h,007h,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh	; 923f  ................
	defb 00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00fh,00eh,005h,004h,00fh,00eh,005h,004h	; 924f  ................
	defb 00eh,00eh,00eh,00eh,00eh,0e0h,0e0h,0e0h,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh	; 925f  ................
	defb 00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,0e0h,0e0h,0e0h	; 926f  ................
	defb 00fh,00eh,005h,004h,00fh,00eh,005h,004h,00ah,00ah,00ah,0a6h,006h,006h,006h,006h	; 927f  ................
	defb 000h,0e0h,0e0h,0e0h,0e0h,0e0h,00eh,00eh,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 928f  ................
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,00eh,00eh,00eh,0e0h,0e0h,0e0h,0e0h,0e0h,00eh,00eh,00eh	; 929f  ................
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,00eh,00eh,00eh,00eh	; 92af  ................
	defb 00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh	; 92bf  ................
	defb 00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,00eh	; 92cf  ................
	defb 00eh,00eh,0e0h,00eh,0e0h,0e0h,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh	; 92df  ................
	defb 000h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,00eh,00eh,00eh,0e0h,00eh,00eh,00eh,00eh	; 92ef  ................
	defb 00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh	; 92ff  ................
	defb 00eh,00eh,00eh,00eh,0e0h,00eh,00eh,00eh,0e0h,0e0h,00eh,00eh,00eh,00eh,00eh,00eh	; 930f  ................
	defb 000h,000h,000h,00eh,00eh,00eh,00eh,00eh,0e0h,0e0h,00eh,00eh,00eh,00eh,00eh,00eh	; 931f  ................
	defb 000h,000h,000h,0e0h,0e0h,0e0h,00eh,00eh,0e0h,00eh,00eh,00eh,00eh,00eh,00eh,00eh	; 932f  ................
	defb 000h,000h,000h,000h,0e0h,0e0h,0e0h,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh	; 933f  ................
	defb 0e0h,00eh,00eh,00eh,00eh,00eh,0e0h,00eh,00eh,00eh,0e0h,000h,000h,00eh,00eh,0e0h	; 934f  ................
	defb 00eh,00eh,0e0h,000h,000h,00eh,00eh,0e0h,0e0h,00eh,0e0h,0e0h,00eh,00eh,00eh,0e0h	; 935f  ................
	defb 000h,000h,000h,000h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,00eh,0e0h,00eh,00eh,00eh	; 936f  ................
	defb 000h,000h,000h,000h,000h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,00eh,00eh,00eh	; 937f  ................
	defb 00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,0e0h,0e0h	; 938f  ................
	defb 00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,0e0h,00eh	; 939f  ................
	defb 050h,005h,050h,050h,050h,050h,005h,050h,050h,005h,000h,050h,050h,000h,005h,050h	; 93af  P.PPPP.PP..PP..P
	defb 050h,005h,050h,050h,050h,050h,005h,050h,000h,0f0h,00fh,0f0h,00fh,0f0h,00fh,0f0h	; 93bf  P.PPPP.P........
	defb 050h,050h,050h,050h,050h,050h,050h,050h,000h,000h,000h,000h,000h,000h,000h,000h	; 93cf  PPPPPPPP........
	defb 060h,070h,0d0h,003h,008h,007h,005h,005h,0e0h,00eh,00eh,006h,008h,008h,008h,008h	; 93df  `p..............
	defb 005h,007h,00eh,00eh,00eh,00eh,00eh,008h,005h,007h,00eh,00eh,00eh,00eh,0e0h,080h	; 93ef  ................
	defb 080h,0e0h,00eh,00eh,00eh,00eh,007h,005h,008h,00eh,00eh,00eh,00eh,00eh,007h,005h	; 93ff  ................
	defb 000h,0e0h,0e0h,0e0h,0e0h,00eh,007h,005h,005h,007h,00eh,00eh,00eh,00eh,0e0h,080h	; 940f  ................
	defb 000h,000h,000h,000h,096h,000h,000h,000h,080h,008h,008h,008h,008h,008h,080h,000h	; 941f  ................
	defb 080h,008h,008h,008h,008h,008h,080h,008h,00fh,0f0h,0f0h,0f0h,000h,0f0h,0f0h,00fh	; 942f  ................

; ----------------------------------------------------------------------
; DATOS piezas: Las piezas de los decorados: ancho, alto y sus losetas; la 0
;   deja ver lo de debajo
;   0x943f..0x9b71  (1842 bytes)
DATA_piezas:
	defb 07ah,008h,002h,001h,002h,001h,002h,001h,002h,001h,002h,003h,004h,003h,004h,003h	; 943f  z...............
	defb 004h,003h,004h,008h,001h,005h,005h,005h,005h,005h,005h,005h,005h,003h,002h,006h	; 944f  ................
	defb 007h,008h,009h,00ah,00bh,005h,006h,00ch,00dh,00dh,00dh,00eh,00fh,010h,010h,010h	; 945f  ................
	defb 011h,00fh,010h,010h,010h,011h,012h,014h,014h,014h,013h,000h,000h,015h,000h,000h	; 946f  ................
	defb 000h,000h,016h,000h,000h,002h,007h,020h,020h,01ch,01dh,01eh,01fh,020h,020h,01ch	; 947f  .......  ....  .
	defb 01dh,01eh,01fh,014h,014h,002h,001h,0feh,0fdh,003h,003h,00ch,00dh,00eh,000h,015h	; 948f  ................
	defb 000h,000h,019h,016h,003h,003h,00ch,00dh,00eh,000h,015h,000h,016h,01bh,000h,006h	; 949f  ................
	defb 001h,0fch,0fch,0fch,0fch,0fch,0fch,005h,004h,00dh,00dh,00dh,00dh,00eh,010h,017h	; 94af  ................
	defb 017h,010h,011h,010h,017h,017h,010h,011h,014h,014h,014h,014h,013h,004h,003h,000h	; 94bf  ................
	defb 000h,000h,01ah,000h,000h,000h,01ah,018h,018h,018h,021h,008h,002h,01ah,000h,023h	; 94cf  ..........!....#
	defb 000h,000h,023h,000h,01ah,024h,018h,022h,018h,018h,022h,018h,021h,004h,004h,00ch	; 94df  ..#..$."..".!...
	defb 00dh,00dh,00eh,00fh,010h,010h,011h,012h,014h,014h,013h,000h,026h,025h,000h,005h	; 94ef  ............&%..
	defb 007h,027h,028h,028h,028h,029h,028h,010h,010h,010h,02ch,028h,017h,017h,017h,02ch	; 94ff  .'((()(...,(...,
	defb 028h,017h,017h,017h,02ch,028h,017h,017h,017h,02ch,028h,010h,010h,010h,02ch,02ah	; 950f  (...,(...,(...,*
	defb 028h,028h,028h,02bh,001h,007h,01ah,01ah,01ah,01ah,01ah,01ah,01ah,002h,001h,005h	; 951f  (((+............
	defb 005h,002h,008h,0f2h,02eh,0f2h,02eh,0f2h,02eh,0f2h,02eh,0f2h,02eh,0f2h,02eh,0f2h	; 952f  ................
	defb 02eh,0f2h,02eh,006h,001h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,006h,002h,0f2h,02eh,0f2h	; 953f  ................
	defb 02eh,0f2h,02eh,0f2h,02eh,0f2h,02eh,0f2h,02eh,005h,004h,028h,010h,010h,010h,02ch	; 954f  ...........(...,
	defb 028h,017h,017h,017h,02ch,028h,010h,010h,010h,02ch,02ah,028h,028h,028h,02bh,005h	; 955f  (...,(...,*(((+.
	defb 004h,00ch,00dh,00dh,00dh,00dh,00fh,010h,010h,010h,010h,00fh,010h,017h,017h,010h	; 956f  ................
	defb 012h,014h,014h,014h,014h,005h,001h,018h,018h,018h,018h,018h,001h,006h,005h,005h	; 957f  ................
	defb 005h,005h,005h,005h,00ah,002h,02fh,030h,031h,010h,010h,02fh,030h,031h,010h,010h	; 958f  ....../01../01..
	defb 032h,033h,034h,010h,010h,032h,033h,034h,010h,010h,008h,001h,035h,035h,035h,035h	; 959f  234..234....5555
	defb 035h,035h,035h,035h,002h,002h,005h,005h,0f2h,02eh,002h,008h,036h,037h,038h,039h	; 95af  5555........6789
	defb 036h,037h,038h,039h,036h,037h,038h,039h,036h,037h,038h,039h,001h,002h,005h,005h	; 95bf  678967896789....
	defb 001h,001h,000h,009h,003h,03dh,03eh,03eh,03eh,03eh,03eh,03eh,03eh,03fh,000h,03dh	; 95cf  .....=>>>>>>>?.=
	defb 03eh,03eh,03eh,03eh,03eh,03fh,000h,000h,000h,000h,03dh,03eh,03fh,000h,000h,000h	; 95df  >>>>>?....=>?...
	defb 003h,003h,00ch,00dh,00eh,012h,014h,013h,000h,040h,000h,004h,002h,03dh,03eh,03eh	; 95ef  .........@...=>>
	defb 03fh,000h,03dh,03fh,000h,005h,002h,01ah,000h,000h,000h,000h,024h,018h,018h,018h	; 95ff  ?.=?........$...
	defb 018h,008h,003h,027h,041h,041h,041h,041h,041h,041h,029h,028h,010h,017h,017h,017h	; 960f  ...'AAAAAA)(....
	defb 017h,010h,02ch,02ah,010h,010h,010h,010h,010h,010h,02bh,008h,002h,042h,043h,042h	; 961f  ..,*......+..BCB
	defb 043h,042h,043h,042h,043h,044h,045h,044h,045h,044h,045h,044h,045h,008h,001h,046h	; 962f  CBCBCDEDEDEDE..F
	defb 046h,046h,046h,046h,046h,046h,046h,002h,007h,00ch,00eh,00ch,00eh,00ch,00eh,00ch	; 963f  FFFFFFF.........
	defb 00eh,00ch,00eh,00ch,00eh,00ch,00eh,004h,003h,047h,048h,049h,04ah,04bh,04ch,04dh	; 964f  .........GHIJKLM
	defb 04eh,04fh,050h,051h,052h,003h,002h,058h,057h,053h,054h,056h,055h,004h,003h,027h	; 965f  NOPQR..XWSTVU..'
	defb 010h,010h,029h,028h,017h,017h,02ch,02ah,010h,010h,02bh,008h,003h,000h,000h,058h	; 966f  ..)(..,*..+....X
	defb 057h,053h,000h,000h,000h,000h,000h,000h,05dh,000h,000h,000h,000h,05fh,05ch,059h	; 967f  WS......]...._\Y
	defb 059h,059h,05ah,05eh,060h,002h,008h,061h,062h,061h,062h,061h,062h,061h,062h,061h	; 968f  YYZ^`..ababababa
	defb 062h,061h,062h,061h,062h,061h,062h,009h,002h,0fah,0f9h,0f8h,0fah,0f9h,0f8h,0fah	; 969f  bababab.........
	defb 0f9h,0f8h,063h,064h,064h,063h,064h,064h,063h,064h,064h,008h,001h,067h,067h,067h	; 96af  ..cddcddcdd..ggg
	defb 067h,067h,067h,067h,067h,001h,001h,000h,002h,007h,068h,069h,068h,069h,068h,069h	; 96bf  ggggg.....hihihi
	defb 068h,069h,068h,069h,068h,069h,068h,069h,005h,005h,06ah,06bh,000h,000h,000h,000h	; 96cf  hihihihi..jk....
	defb 06ah,06bh,000h,000h,000h,000h,06ah,06bh,000h,000h,000h,000h,06ah,06bh,000h,000h	; 96df  jk....jk....jk..
	defb 000h,000h,06ah,005h,005h,000h,000h,000h,06ch,06dh,000h,000h,06ch,06dh,000h,000h	; 96ef  ..j.....lm..lm..
	defb 06ch,06dh,000h,000h,06ch,06dh,000h,000h,000h,06dh,000h,000h,000h,000h,004h,002h	; 96ff  lm..lm...m......
	defb 0f8h,0fah,0f9h,0f8h,064h,063h,064h,064h,006h,001h,06eh,06eh,06eh,06eh,06eh,06eh	; 970f  ....dcdd..nnnnnn
	defb 001h,002h,015h,015h,002h,002h,010h,010h,010h,010h,008h,002h,0fah,0f9h,0f8h,0fah	; 971f  ................
	defb 0f9h,0f8h,0fah,0f9h,063h,064h,064h,063h,064h,064h,063h,064h,009h,002h,06fh,0f4h	; 972f  ....cddcddcd..o.
	defb 070h,06fh,0f4h,070h,06fh,0f4h,070h,0f7h,0f6h,0fbh,0f7h,0f6h,0fbh,0f7h,0f6h,0fbh	; 973f  po.po.p.........
	defb 008h,002h,072h,072h,072h,072h,072h,072h,072h,072h,071h,071h,071h,071h,071h,071h	; 974f  ..rrrrrrrrqqqqqq
	defb 071h,071h,002h,002h,06fh,0f4h,0f7h,0f6h,002h,004h,073h,074h,075h,076h,078h,077h	; 975f  qq..o.....stuvxw
	defb 079h,07ah,002h,001h,0f7h,0fbh,006h,001h,07bh,07ch,07bh,07ch,07bh,07ch,008h,002h	; 976f  yz......{|{|{|..
	defb 07dh,07eh,083h,07fh,07dh,07eh,083h,07fh,080h,081h,084h,082h,080h,081h,084h,082h	; 977f  }~..}~..........
	defb 006h,002h,083h,07fh,07dh,07eh,083h,07fh,084h,082h,080h,081h,084h,082h,002h,008h	; 978f  ....}~..........
	defb 07dh,07fh,080h,082h,07dh,07fh,080h,082h,07dh,07fh,080h,082h,07dh,07fh,080h,082h	; 979f  }...}...}...}...
	defb 004h,004h,01ah,000h,000h,000h,01ah,000h,000h,000h,01ah,000h,000h,000h,024h,018h	; 97af  ..............$.
	defb 018h,018h,001h,004h,085h,085h,085h,086h,001h,004h,088h,088h,088h,087h,006h,001h	; 97bf  ................
	defb 07ch,07bh,07ch,07bh,07ch,07bh,004h,002h,095h,090h,091h,094h,000h,092h,093h,000h	; 97cf  |{|{|{..........
	defb 002h,006h,08eh,000h,08eh,000h,08fh,000h,08fh,000h,08dh,089h,000h,08ah,002h,006h	; 97df  ................
	defb 000h,08eh,000h,08eh,000h,08fh,000h,08fh,08bh,08dh,08ch,000h,004h,001h,00ch,00dh	; 97ef  ................
	defb 00dh,00eh,001h,003h,088h,088h,087h,008h,001h,096h,096h,096h,096h,096h,096h,096h	; 97ff  ................
	defb 096h,002h,008h,097h,098h,097h,098h,097h,098h,097h,098h,097h,098h,097h,098h,097h	; 980f  ................
	defb 098h,097h,098h,008h,002h,099h,099h,099h,099h,099h,099h,099h,099h,096h,096h,096h	; 981f  ................
	defb 096h,096h,096h,096h,096h,003h,003h,000h,0a0h,000h,09dh,09eh,09fh,09ah,09bh,09ch	; 982f  ................
	defb 005h,006h,08eh,000h,08eh,000h,08eh,08eh,000h,08fh,000h,08eh,08fh,000h,08fh,000h	; 983f  ................
	defb 08fh,08dh,000h,08fh,000h,08dh,000h,08dh,08fh,08dh,000h,000h,0a3h,0a2h,0a1h,000h	; 984f  ................
	defb 008h,002h,085h,07ch,07bh,07bh,00ch,00eh,07bh,07ch,086h,07bh,07ch,07bh,087h,086h	; 985f  ...|{{..{|.{|{..
	defb 07ch,07bh,008h,002h,017h,017h,07bh,07ch,07bh,07bh,07bh,07ch,07bh,07ch,07bh,014h	; 986f  |{....{|{{{|{|{.
	defb 014h,07bh,07ch,07bh,004h,002h,07dh,07eh,083h,07fh,080h,081h,084h,082h,001h,002h	; 987f  .{|{..}~........
	defb 07dh,080h,008h,002h,0a4h,0a7h,0a4h,0a7h,0a4h,0a7h,0a4h,0a7h,0a5h,0a6h,0a5h,0a6h	; 988f  }...............
	defb 0a5h,0a6h,0a5h,0a6h,006h,001h,0fch,0fch,0fch,0fch,0fch,0fch,008h,002h,0a8h,0a9h	; 989f  ................
	defb 0a9h,0aah,0a8h,0a9h,0a9h,0aah,0abh,0ach,0ach,0adh,0abh,0ach,0ach,0adh,002h,003h	; 98af  ................
	defb 058h,053h,078h,077h,079h,07ah,008h,002h,020h,01ch,01dh,020h,020h,01ch,01dh,020h	; 98bf  XSxwyz.. ..  .. 
	defb 020h,01eh,01fh,020h,020h,01eh,01fh,020h,009h,002h,0aeh,0afh,0b0h,0aeh,0afh,0b0h	; 98cf   ..  .. ........
	defb 0aeh,0afh,0b0h,0b1h,0b2h,0b3h,0b1h,0b2h,0b3h,0b1h,0b2h,0b3h,00ah,002h,0a8h,0a9h	; 98df  ................
	defb 0a9h,0a9h,0a9h,0a9h,0a9h,0a9h,0a9h,0aah,0abh,0ach,0ach,0ach,0ach,0ach,0ach,0ach	; 98ef  ................
	defb 0ach,0adh,008h,002h,0b4h,0b5h,0b6h,0b7h,0b4h,0b5h,0b6h,0b7h,0b8h,0b9h,0bah,0bbh	; 98ff  ................
	defb 0b8h,0b9h,0bah,0bbh,004h,004h,000h,0c3h,0c8h,000h,0bch,0bdh,0beh,0bfh,0c0h,0c1h	; 990f  ................
	defb 0c2h,0c0h,0c4h,0c5h,0c6h,0c7h,006h,002h,0aeh,0afh,0afh,0afh,0afh,0b0h,0b1h,0b2h	; 991f  ................
	defb 0b2h,0b2h,0b2h,0b3h,008h,006h,03ah,03bh,03ah,03bh,03ah,03bh,03ah,03bh,03bh,03ch	; 992f  ......:;:;:;:;;<
	defb 03bh,03ch,03bh,065h,03ch,065h,03ah,03bh,03ah,03bh,03ah,03bh,03ah,03bh,03ch,065h	; 993f  ;<;e<e:;:;:;:;<e
	defb 03ch,065h,03bh,065h,03ch,065h,03ah,03bh,03ah,03bh,03ah,03bh,03ah,03bh,03bh,065h	; 994f  <e;e<e:;:;:;:;;e
	defb 03ch,065h,03bh,065h,03ch,065h,008h,002h,066h,0c9h,066h,0c9h,066h,0c9h,066h,0c9h	; 995f  <e;e<e..f.f.f.f.
	defb 03ah,03bh,03bh,03ch,03ah,03bh,03ch,03bh,002h,002h,00ch,00eh,00ch,00eh,006h,005h	; 996f  :;;<:;<;........
	defb 000h,000h,0cah,0cdh,000h,000h,000h,0cbh,0d5h,0d1h,0ceh,000h,000h,0cch,0d7h,0d0h	; 997f  ................
	defb 0cfh,000h,0d6h,0d4h,0d8h,0d0h,0d2h,0d3h,0d9h,0d9h,0d0h,0d0h,0d0h,0d2h,008h,006h	; 998f  ................
	defb 000h,000h,000h,0cah,0cdh,000h,000h,000h,000h,000h,0cbh,0d5h,0d1h,0ceh,000h,000h	; 999f  ................
	defb 000h,000h,0cch,0d0h,0d0h,0cfh,000h,000h,000h,0d6h,0d4h,0d7h,0d0h,0d2h,0d3h,000h	; 99af  ................
	defb 0cbh,0d4h,0d5h,0d8h,0d0h,0d0h,0d2h,0d3h,0cch,0d9h,0dah,0d0h,0d0h,0d8h,0d0h,0d2h	; 99bf  ................
	defb 004h,002h,0dbh,0dch,0dch,0ddh,0d0h,0d0h,0d0h,0d0h,007h,002h,0dbh,0deh,000h,000h	; 99cf  ................
	defb 000h,0e0h,0ddh,0d0h,0d0h,0dfh,0dfh,0dfh,0d0h,0d0h,006h,002h,000h,000h,0cah,0cdh	; 99df  ................
	defb 000h,000h,0e0h,0ddh,0d0h,0d0h,0dbh,0deh,009h,004h,000h,000h,000h,0e0h,0ddh,0dbh	; 99ef  ................
	defb 0deh,000h,000h,000h,000h,0cbh,0d7h,0d0h,0d0h,0d1h,0ceh,000h,000h,000h,0cch,0d5h	; 99ff  ................
	defb 0e1h,0d0h,0d0h,0cfh,000h,0e0h,0ddh,0d7h,0d4h,0d0h,0e1h,0d0h,0d1h,0d3h,007h,003h	; 9a0f  ................
	defb 000h,000h,0cbh,000h,000h,000h,000h,000h,000h,0cch,0cdh,0e0h,0ddh,0ceh,0e0h,0ddh	; 9a1f  ................
	defb 0e1h,0d0h,0d0h,0d2h,0d3h,00ch,004h,000h,000h,000h,000h,000h,0e0h,0ddh,0cdh,000h	; 9a2f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,0cah,0e1h,0d0h,0d0h,0dbh,0deh,000h,000h,000h	; 9a3f  ................
	defb 000h,0e0h,0ddh,0d7h,0d0h,0d0h,0e1h,0d0h,0d2h,0d3h,000h,0e0h,0ddh,0dah,0d0h,0e1h	; 9a4f  ................
	defb 0d0h,0d0h,0d0h,0d0h,0d0h,0d2h,0d3h,006h,002h,0e8h,0e2h,0e3h,0e4h,0e5h,0e6h,0e9h	; 9a5f  ................
	defb 0dah,0e1h,0d0h,0d2h,0e7h,004h,002h,0e8h,0e2h,0e5h,0e6h,0e9h,0dah,0d0h,0e7h,005h	; 9a6f  ................
	defb 002h,0e8h,0e2h,0e4h,0e5h,0e6h,0e9h,0dah,0e1h,0d0h,0e7h,00ah,004h,000h,000h,000h	; 9a7f  ................
	defb 000h,000h,0cah,0ceh,000h,000h,000h,000h,000h,000h,000h,0cah,0e1h,0cfh,000h,000h	; 9a8f  ................
	defb 000h,000h,000h,0e0h,0ddh,0d7h,0d0h,0d1h,0dbh,0deh,000h,0e0h,0ddh,0dah,0d0h,0e1h	; 9a9f  ................
	defb 0d0h,0d0h,0d0h,0d2h,0d3h,005h,001h,0d0h,0d0h,0d0h,0d0h,0d0h,008h,002h,0d0h,0d0h	; 9aaf  ................
	defb 0d0h,0d0h,0d0h,0d0h,0d0h,0d0h,0d0h,0d0h,0d0h,0d0h,0d0h,0d0h,0d0h,0d0h,006h,001h	; 9abf  ................
	defb 0d0h,0d0h,0d0h,0d0h,0d0h,0d0h,005h,001h,0dfh,0dfh,0dfh,0dfh,0dfh,003h,002h,0cdh	; 9acf  ................
	defb 000h,000h,0d0h,0dbh,0deh,001h,002h,0eah,0ebh,001h,002h,0eah,0edh,001h,002h,0ech	; 9adf  ................
	defb 0edh,001h,001h,0d2h,003h,003h,000h,000h,000h,000h,000h,000h,0eeh,0efh,0f0h,003h	; 9aef  ................
	defb 002h,000h,000h,0cah,0e0h,0ddh,0d0h,002h,001h,0c3h,0c8h,006h,002h,000h,000h,0fah	; 9aff  ................
	defb 0f8h,000h,000h,027h,028h,028h,028h,028h,029h,00eh,004h,000h,027h,028h,028h,010h	; 9b0f  ...'(((()...'((.
	defb 010h,010h,010h,010h,010h,028h,028h,029h,000h,0bch,0bdh,010h,010h,010h,010h,010h	; 9b1f  .....(()........
	defb 010h,010h,010h,010h,010h,0beh,0bfh,0c0h,0c1h,010h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h	; 9b2f  ................
	defb 0c0h,0c0h,010h,0c2h,0c0h,0c4h,0c5h,028h,028h,028h,028h,028h,028h,028h,028h,028h	; 9b3f  .......(((((((((
	defb 028h,0c6h,0c7h,001h,001h,000h,003h,004h,000h,08eh,000h,000h,08fh,000h,000h,08fh	; 9b4f  (...............
	defb 000h,0a3h,0a2h,0a1h,006h,002h,06fh,0f4h,070h,06fh,0f4h,070h,0f7h,0f6h,0fbh,0f7h	; 9b5f  ......o.po.p....
	defb 0f6h,0fbh	; 9b6f

; ----------------------------------------------------------------------
; DATOS decorados: Los decorados: cuantas piezas, y por cada una columna, fila
;   y la pieza (desde 0x943F)
;   0x9b71..0xb352  (6113 bytes)
DATA_decorados:
	defb 05ch,00eh,01ch,000h,017h,002h,000h,000h,017h,002h,004h,000h,06ah,001h,00ch,000h	; 9b71  \...........j...
	defb 06ah,001h,014h,000h,06ah,001h,001h,003h,07ah,001h,001h,007h,07ah,001h,01dh,003h	; 9b81  j...j...z...z...
	defb 07ah,001h,01dh,007h,07ah,001h,01ch,00eh,017h,002h,000h,00eh,017h,002h,004h,00fh	; 9b91  z...z...........
	defb 03eh,003h,00ch,00fh,03eh,003h,014h,00fh,03eh,003h,012h,000h,00fh,001h,000h,008h	; 9ba1  >...>...>.......
	defb 00fh,001h,000h,010h,00fh,001h,000h,018h,00fh,001h,000h,000h,000h,013h,000h,018h	; 9bb1  ................
	defb 000h,013h,000h,000h,001h,045h,000h,000h,008h,045h,000h,005h,001h,0e4h,000h,006h	; 9bc1  .....E...E......
	defb 001h,08dh,000h,008h,009h,08dh,000h,004h,007h,059h,000h,003h,008h,0bfh,000h,010h	; 9bd1  .........Y......
	defb 000h,013h,000h,00bh,001h,0e4h,000h,00bh,002h,0e4h,000h,00ah,000h,08dh,000h,008h	; 9be1  ................
	defb 000h,013h,000h,00ch,000h,00fh,001h,000h,008h,00fh,001h,000h,010h,00fh,001h,000h	; 9bf1  ................
	defb 018h,00fh,001h,000h,000h,000h,013h,000h,008h,000h,013h,000h,010h,000h,013h,000h	; 9c01  ................
	defb 018h,000h,013h,000h,01eh,001h,045h,000h,00bh,001h,09bh,000h,005h,001h,025h,000h	; 9c11  ......E.......%.
	defb 014h,001h,025h,000h,00ch,000h,00fh,001h,000h,008h,00fh,001h,000h,010h,00fh,001h	; 9c21  ..%.............
	defb 000h,018h,00fh,001h,000h,000h,000h,013h,000h,008h,000h,013h,000h,010h,000h,013h	; 9c31  ................
	defb 000h,018h,000h,013h,000h,000h,001h,045h,000h,002h,001h,077h,000h,006h,001h,08dh	; 9c41  .......E...w....
	defb 000h,010h,001h,09bh,000h,00dh,000h,00fh,001h,000h,008h,00fh,001h,000h,010h,00fh	; 9c51  ................
	defb 001h,000h,018h,00fh,001h,000h,000h,000h,013h,000h,018h,000h,013h,000h,006h,000h	; 9c61  ................
	defb 013h,000h,013h,000h,013h,000h,008h,001h,025h,000h,014h,001h,025h,000h,016h,008h	; 9c71  ........%...%...
	defb 04ch,001h,009h,002h,01dh,000h,015h,002h,01dh,000h,010h,000h,00fh,001h,000h,008h	; 9c81  L...............
	defb 00fh,001h,000h,010h,00fh,001h,000h,018h,00fh,001h,000h,000h,000h,013h,000h,018h	; 9c91  ................
	defb 000h,013h,000h,008h,000h,013h,000h,010h,000h,013h,000h,007h,003h,06fh,000h,012h	; 9ca1  .............o..
	defb 003h,06fh,000h,005h,001h,059h,000h,010h,001h,059h,000h,00dh,001h,064h,000h,018h	; 9cb1  .o...Y...Y...d..
	defb 001h,064h,000h,009h,003h,055h,000h,015h,003h,055h,000h,00dh,000h,00fh,001h,000h	; 9cc1  .d...U...U......
	defb 008h,00fh,001h,000h,010h,00fh,001h,000h,018h,00fh,001h,000h,000h,000h,013h,000h	; 9cd1  ................
	defb 018h,000h,013h,000h,006h,000h,013h,000h,013h,000h,013h,000h,005h,001h,059h,000h	; 9ce1  ..............Y.
	defb 008h,001h,025h,000h,009h,002h,01dh,000h,014h,001h,025h,000h,015h,002h,01dh,000h	; 9cf1  ..%.......%.....
	defb 010h,000h,00fh,001h,000h,008h,00fh,001h,000h,010h,00fh,001h,000h,018h,00fh,001h	; 9d01  ................
	defb 000h,000h,000h,013h,000h,008h,000h,013h,000h,010h,000h,013h,000h,01eh,000h,0f1h	; 9d11  ................
	defb 000h,01eh,007h,0f1h,000h,016h,000h,0f1h,000h,016h,007h,0edh,000h,011h,001h,02fh	; 9d21  .............../
	defb 001h,005h,001h,019h,001h,00ah,001h,08dh,000h,018h,00fh,00bh,001h,018h,00fh,003h	; 9d31  ................
	defb 001h,00dh,000h,00fh,054h,001h,00ah,00fh,054h,001h,000h,000h,06ah,001h,008h,000h	; 9d41  ....T...T...j...
	defb 06ah,001h,010h,000h,06ah,001h,018h,000h,06ah,001h,01eh,00fh,074h,001h,01eh,001h	; 9d51  j...j...j...t...
	defb 07ah,001h,01eh,007h,07ah,001h,019h,001h,02fh,001h,00ah,001h,093h,001h,00eh,00fh	; 9d61  z...z.../.......
	defb 054h,001h,016h,00fh,074h,001h,00fh,000h,000h,06ah,001h,008h,000h,06ah,001h,018h	; 9d71  T...t....j...j..
	defb 000h,06ah,001h,010h,000h,06ah,001h,000h,001h,093h,001h,000h,00fh,054h,001h,004h	; 9d81  .j...j.......T..
	defb 00fh,054h,001h,00dh,00fh,08ch,001h,016h,00fh,054h,001h,014h,00fh,0e4h,002h,013h	; 9d91  .T.......T......
	defb 00fh,08ch,001h,00dh,001h,0bbh,001h,013h,001h,0bbh,001h,015h,004h,04ch,001h,015h	; 9da1  .............L..
	defb 008h,04ch,001h,00dh,000h,000h,06ah,001h,008h,000h,06ah,001h,010h,000h,06ah,001h	; 9db1  .L....j...j...j.
	defb 018h,000h,06ah,001h,000h,001h,093h,001h,017h,001h,093h,001h,00ah,001h,0b0h,001h	; 9dc1  ..j.............
	defb 013h,001h,0b0h,001h,00eh,001h,0bbh,001h,000h,00fh,0e4h,002h,002h,00fh,054h,001h	; 9dd1  ..............T.
	defb 00ch,00fh,054h,001h,016h,00fh,054h,001h,011h,008h,000h,06ah,001h,018h,000h,06ah	; 9de1  ..T...T....j...j
	defb 001h,010h,000h,06ah,001h,000h,000h,08dh,000h,000h,000h,06ah,001h,000h,00fh,054h	; 9df1  ...j.......j...T
	defb 001h,004h,00fh,054h,001h,00dh,00fh,08ch,001h,016h,00fh,054h,001h,014h,00fh,0e4h	; 9e01  ...T.......T....
	defb 002h,013h,00fh,08ch,001h,01ch,001h,0bch,003h,01ch,002h,0bbh,001h,009h,001h,059h	; 9e11  ...............Y
	defb 000h,014h,001h,064h,000h,00ch,003h,06fh,000h,00eh,003h,06fh,000h,010h,000h,000h	; 9e21  ...d...o...o....
	defb 06ah,001h,008h,000h,06ah,001h,010h,000h,06ah,001h,018h,000h,06ah,001h,000h,001h	; 9e31  j...j...j...j...
	defb 07ah,001h,002h,001h,077h,000h,000h,008h,0edh,000h,006h,003h,045h,001h,008h,001h	; 9e41  z...w.......E...
	defb 08dh,000h,011h,001h,0c5h,001h,016h,002h,045h,001h,01bh,002h,045h,001h,000h,00fh	; 9e51  ........E...E...
	defb 0e4h,002h,002h,00fh,054h,001h,00ch,00fh,054h,001h,016h,00fh,054h,001h,015h,008h	; 9e61  ....T...T...T...
	defb 000h,06ah,001h,018h,000h,06ah,001h,000h,000h,08dh,000h,000h,000h,06ah,001h,01eh	; 9e71  .j...j.......j..
	defb 001h,07ah,001h,01eh,008h,0edh,000h,019h,001h,059h,000h,019h,003h,045h,001h,019h	; 9e81  .z.......Y...E..
	defb 007h,045h,001h,015h,000h,0e4h,000h,015h,005h,0c5h,001h,018h,002h,0bfh,000h,010h	; 9e91  .E..............
	defb 000h,085h,002h,010h,000h,06ah,001h,00eh,001h,0c5h,001h,010h,002h,045h,001h,008h	; 9ea1  .....j.......E..
	defb 001h,0b0h,001h,000h,00fh,0e4h,002h,002h,00fh,054h,001h,00ch,00fh,054h,001h,016h	; 9eb1  .........T...T..
	defb 00fh,054h,001h,010h,008h,000h,06ah,001h,010h,000h,06ah,001h,018h,000h,06ah,001h	; 9ec1  .T....j...j...j.
	defb 000h,000h,0f1h,000h,000h,007h,0f1h,000h,008h,000h,0f1h,000h,008h,007h,0edh,000h	; 9ed1  ................
	defb 00ah,001h,077h,000h,01bh,001h,0c5h,001h,013h,001h,0bbh,001h,000h,00fh,0e4h,002h	; 9ee1  ..w.............
	defb 002h,00fh,054h,001h,00ch,00fh,054h,001h,016h,00fh,054h,001h,002h,00fh,00bh,001h	; 9ef1  ..T...T...T.....
	defb 002h,00fh,003h,001h,00fh,000h,00fh,074h,001h,008h,00fh,074h,001h,00ah,00fh,0ebh	; 9f01  .......t...t....
	defb 001h,012h,00fh,0ebh,001h,010h,000h,0fdh,001h,018h,000h,0fdh,001h,000h,001h,007h	; 9f11  ................
	defb 002h,000h,008h,007h,002h,004h,001h,0c5h,001h,018h,00fh,0ebh,001h,004h,000h,08dh	; 9f21  ................
	defb 000h,000h,000h,0fdh,001h,008h,000h,0fdh,001h,002h,002h,0d1h,001h,00ah,001h,08dh	; 9f31  ................
	defb 000h,00fh,000h,000h,0fdh,001h,010h,000h,0fdh,001h,018h,000h,0fdh,001h,008h,000h	; 9f41  ................
	defb 0fdh,001h,000h,00fh,0ebh,001h,008h,00fh,0ebh,001h,010h,00fh,0ebh,001h,018h,00fh	; 9f51  ................
	defb 0ebh,001h,005h,001h,025h,002h,018h,001h,025h,002h,009h,001h,059h,000h,014h,001h	; 9f61  ....%...%...Y...
	defb 064h,000h,00ch,003h,06fh,000h,00eh,003h,06fh,000h,00eh,002h,017h,002h,00ch,000h	; 9f71  d...o...o.......
	defb 000h,0fdh,001h,018h,000h,0fdh,001h,000h,00fh,0ebh,001h,008h,00fh,0ebh,001h,010h	; 9f81  ................
	defb 00fh,0ebh,001h,018h,00fh,0ebh,001h,006h,000h,0fdh,001h,013h,000h,0fdh,001h,014h	; 9f91  ................
	defb 001h,025h,000h,01bh,001h,0c5h,001h,006h,001h,025h,002h,016h,008h,04ch,001h,00fh	; 9fa1  .%.......%...L..
	defb 000h,000h,0fdh,001h,018h,000h,0fdh,001h,008h,000h,0fdh,001h,000h,00fh,0ebh,001h	; 9fb1  ................
	defb 008h,00fh,0ebh,001h,010h,00fh,0ebh,001h,018h,00fh,0ebh,001h,010h,000h,0fdh,001h	; 9fc1  ................
	defb 000h,002h,045h,001h,005h,001h,02dh,002h,00eh,001h,02dh,002h,017h,001h,02dh,002h	; 9fd1  ..E...-...-...-.
	defb 01bh,002h,045h,001h,012h,002h,045h,001h,009h,002h,045h,001h,00dh,018h,000h,0fdh	; 9fe1  ..E...E...E.....
	defb 001h,000h,00fh,0ebh,001h,008h,00fh,0ebh,001h,010h,00fh,0ebh,001h,018h,00fh,0ebh	; 9ff1  ................
	defb 001h,000h,000h,08dh,000h,000h,000h,0fdh,001h,006h,000h,0fdh,001h,013h,000h,0fdh	; a001  ................
	defb 001h,008h,001h,025h,000h,014h,001h,025h,000h,015h,005h,064h,000h,009h,005h,059h	; a011  ...%...%...d...Y
	defb 000h,00ch,000h,000h,0fdh,001h,018h,000h,0fdh,001h,008h,000h,0fdh,001h,000h,00fh	; a021  ................
	defb 0ebh,001h,008h,00fh,0ebh,001h,010h,00fh,0ebh,001h,018h,00fh,0ebh,001h,010h,000h	; a031  ................
	defb 0fdh,001h,006h,001h,03bh,002h,012h,001h,03bh,002h,00dh,001h,025h,002h,010h,001h	; a041  ....;...;...%...
	defb 025h,002h,013h,000h,000h,0fdh,001h,010h,000h,0fdh,001h,008h,000h,0fdh,001h,000h	; a051  %...............
	defb 00fh,0ebh,001h,008h,00fh,0ebh,001h,010h,00fh,0ebh,001h,01eh,000h,0f1h,000h,01eh	; a061  ................
	defb 008h,0f1h,000h,018h,00fh,0ebh,001h,01eh,00fh,0edh,000h,016h,000h,0f1h,000h,016h	; a071  ................
	defb 007h,0edh,000h,018h,00fh,00bh,001h,018h,00fh,003h,001h,013h,001h,02dh,002h,009h	; a081  .............-..
	defb 001h,077h,000h,00dh,002h,045h,001h,00fh,001h,02dh,002h,005h,001h,02fh,001h,00fh	; a091  .w...E...-.../..
	defb 000h,000h,07bh,002h,008h,000h,07bh,002h,010h,000h,07bh,002h,018h,000h,07bh,002h	; a0a1  ..{...{...{...{.
	defb 01eh,00fh,074h,001h,000h,002h,0d8h,002h,006h,002h,0d8h,002h,00bh,001h,0e0h,002h	; a0b1  ..t.............
	defb 01eh,001h,088h,002h,01eh,008h,088h,002h,019h,001h,098h,002h,016h,00fh,074h,001h	; a0c1  ..............t.
	defb 000h,00fh,0ceh,002h,004h,00fh,067h,002h,00dh,00fh,067h,002h,011h,000h,000h,07bh	; a0d1  ......g...g....{
	defb 002h,008h,000h,07bh,002h,010h,000h,07bh,002h,018h,000h,07bh,002h,000h,002h,0d8h	; a0e1  ...{...{...{....
	defb 002h,001h,002h,0d8h,002h,018h,00fh,0eah,002h,00fh,00fh,067h,002h,006h,00fh,067h	; a0f1  ...........g...g
	defb 002h,000h,00fh,067h,002h,011h,001h,0b3h,002h,00fh,001h,088h,002h,00ah,001h,098h	; a101  ...g............
	defb 002h,007h,001h,0e0h,002h,018h,001h,0e0h,002h,019h,002h,0d8h,002h,01ah,002h,0d8h	; a111  ................
	defb 002h,011h,017h,00fh,067h,002h,008h,000h,07bh,002h,000h,000h,07bh,002h,00ah,001h	; a121  ....g...{...{...
	defb 077h,000h,007h,001h,02fh,001h,010h,000h,07bh,002h,018h,000h,07bh,002h,000h,00fh	; a131  w.../...{...{...
	defb 0ceh,002h,004h,00fh,067h,002h,00dh,00fh,08ch,001h,014h,00fh,067h,002h,013h,00fh	; a141  ....g.......g...
	defb 08ch,001h,014h,001h,0bbh,001h,016h,004h,04ch,001h,016h,008h,04ch,001h,019h,001h	; a151  ........L...L...
	defb 0e0h,002h,01ah,002h,0d8h,002h,011h,000h,000h,07bh,002h,008h,000h,07bh,002h,010h	; a161  .........{...{..
	defb 000h,07bh,002h,018h,000h,07bh,002h,000h,006h,07bh,002h,00ah,001h,098h,002h,00dh	; a171  .{...{...{......
	defb 001h,0b3h,002h,012h,001h,098h,002h,015h,001h,0b3h,002h,00dh,004h,07bh,002h,00fh	; a181  .............{..
	defb 004h,07bh,002h,00dh,005h,07bh,002h,00fh,005h,07bh,002h,000h,00fh,067h,002h,009h	; a191  .{...{...{...g..
	defb 00fh,067h,002h,012h,00fh,067h,002h,018h,00fh,0eah,002h,010h,017h,00fh,067h,002h	; a1a1  .g...g........g.
	defb 008h,000h,07bh,002h,000h,000h,07bh,002h,018h,000h,07bh,002h,000h,00fh,0ceh,002h	; a1b1  ..{...{...{.....
	defb 004h,00fh,067h,002h,00dh,00fh,08ch,001h,014h,00fh,067h,002h,013h,00fh,08ch,001h	; a1c1  ..g.......g.....
	defb 010h,000h,088h,002h,012h,006h,07bh,002h,018h,006h,07bh,002h,00bh,001h,098h,002h	; a1d1  ......{...{.....
	defb 007h,001h,0e0h,002h,000h,002h,0d8h,002h,001h,002h,0d8h,002h,011h,000h,000h,07bh	; a1e1  ...............{
	defb 002h,008h,000h,07bh,002h,010h,000h,07bh,002h,018h,000h,07bh,002h,007h,001h,098h	; a1f1  ...{...{...{....
	defb 002h,00ch,000h,088h,002h,00eh,003h,045h,001h,002h,001h,0b3h,002h,000h,003h,0b3h	; a201  .......E........
	defb 002h,000h,00fh,067h,002h,009h,00fh,067h,002h,012h,00fh,067h,002h,018h,00fh,0eah	; a211  ...g...g...g....
	defb 002h,010h,001h,0bfh,000h,015h,003h,02dh,002h,01ah,002h,0d8h,002h,01ah,001h,0e0h	; a221  .......-........
	defb 002h,015h,008h,000h,07bh,002h,010h,000h,07bh,002h,018h,000h,07bh,002h,017h,00fh	; a231  ....{...{...{...
	defb 067h,002h,00eh,00fh,067h,002h,005h,00fh,067h,002h,002h,00fh,00bh,001h,000h,000h	; a241  g...g...g.......
	defb 0f1h,000h,000h,007h,0f1h,000h,008h,000h,0f1h,000h,000h,00fh,074h,001h,002h,00fh	; a251  ............t...
	defb 003h,001h,00ah,001h,088h,002h,00ch,001h,0b3h,002h,008h,007h,0edh,000h,01eh,001h	; a261  ................
	defb 088h,002h,019h,003h,098h,002h,017h,001h,098h,002h,011h,002h,0d8h,002h,011h,001h	; a271  ................
	defb 0e0h,002h,016h,001h,0e0h,002h,00fh,008h,00fh,010h,003h,010h,00fh,010h,003h,018h	; a281  ................
	defb 00fh,010h,003h,000h,000h,088h,002h,000h,007h,088h,002h,000h,008h,088h,002h,000h	; a291  ................
	defb 00fh,074h,001h,008h,00fh,074h,001h,00bh,000h,0fch,002h,014h,000h,0fch,002h,002h	; a2a1  .t...t..........
	defb 000h,010h,003h,003h,000h,010h,003h,002h,002h,0b3h,002h,00ah,000h,08ch,001h,017h	; a2b1  ................
	defb 000h,0fch,002h,017h,000h,00fh,010h,003h,000h,000h,0fch,002h,008h,00fh,067h,002h	; a2c1  ..............g.
	defb 011h,00fh,067h,002h,017h,000h,0fch,002h,006h,000h,010h,003h,00eh,000h,010h,003h	; a2d1  ..g.............
	defb 012h,000h,010h,003h,006h,002h,098h,002h,015h,002h,0b3h,002h,017h,00fh,010h,003h	; a2e1  ................
	defb 018h,00fh,010h,003h,00bh,007h,032h,003h,00dh,006h,024h,007h,013h,007h,032h,003h	; a2f1  ......2...$...2.
	defb 013h,006h,0edh,000h,00bh,006h,0edh,000h,00fh,008h,04ch,001h,00ah,002h,0e0h,002h	; a301  ..........L.....
	defb 015h,002h,0e0h,002h,00bh,003h,0d8h,002h,00fh,003h,0d8h,002h,00eh,002h,017h,002h	; a311  ................
	defb 014h,000h,00fh,010h,003h,000h,000h,0fch,002h,00ah,00fh,010h,003h,017h,00fh,010h	; a321  ................
	defb 003h,018h,00fh,010h,003h,017h,000h,0fch,002h,003h,000h,010h,003h,015h,000h,010h	; a331  ................
	defb 003h,00bh,000h,07bh,002h,00dh,000h,07bh,002h,00ah,001h,0b3h,002h,011h,001h,098h	; a341  ...{...{........
	defb 002h,00fh,001h,028h,003h,005h,002h,098h,002h,016h,002h,0b3h,002h,015h,000h,088h	; a351  ...(............
	defb 002h,009h,000h,088h,002h,009h,007h,032h,003h,015h,007h,032h,003h,005h,00fh,067h	; a361  .......2...2...g
	defb 002h,00bh,008h,00fh,010h,003h,010h,00fh,010h,003h,018h,00fh,010h,003h,000h,00fh	; a371  ................
	defb 010h,003h,000h,000h,0fch,002h,017h,000h,0fch,002h,009h,000h,028h,003h,015h,000h	; a381  ............(...
	defb 028h,003h,00bh,000h,07bh,002h,00dh,000h,07bh,002h,00dh,000h,024h,007h,011h,000h	; a391  (...{...{...$...
	defb 00fh,010h,003h,008h,00fh,010h,003h,010h,00fh,010h,003h,018h,00fh,010h,003h,000h	; a3a1  ................
	defb 000h,024h,007h,006h,000h,07bh,002h,013h,000h,07bh,002h,01ah,000h,024h,007h,019h	; a3b1  .$...{...{...$..
	defb 001h,0e0h,002h,019h,002h,0e0h,002h,01ah,003h,0d8h,002h,015h,008h,04ch,001h,006h	; a3c1  .............L..
	defb 001h,07eh,004h,008h,001h,025h,000h,009h,002h,01dh,000h,014h,001h,025h,000h,015h	; a3d1  .~...%.......%..
	defb 002h,01dh,000h,014h,000h,00fh,010h,003h,008h,00fh,010h,003h,010h,00fh,010h,003h	; a3e1  ................
	defb 018h,00fh,010h,003h,000h,000h,0fch,002h,000h,003h,0d8h,002h,006h,000h,010h,003h	; a3f1  ................
	defb 013h,000h,010h,003h,01ah,000h,024h,007h,00ch,007h,032h,003h,013h,007h,032h,003h	; a401  ......$...2...2.
	defb 008h,002h,098h,002h,014h,002h,0b3h,002h,00ch,000h,088h,002h,013h,000h,088h,002h	; a411  ................
	defb 007h,002h,0e0h,002h,019h,002h,0e0h,002h,01ah,003h,0d8h,002h,001h,003h,0d8h,002h	; a421  ................
	defb 013h,009h,04ch,001h,015h,000h,00fh,010h,003h,008h,00fh,067h,002h,000h,000h,07bh	; a431  ..L........g...{
	defb 002h,001h,000h,07bh,002h,000h,003h,0d8h,002h,01eh,000h,0f1h,000h,01eh,008h,0f1h	; a441  ...{............
	defb 000h,01eh,00fh,074h,001h,010h,00fh,010h,003h,00bh,00fh,067h,002h,016h,00fh,074h	; a451  ...t.......g...t
	defb 001h,018h,00fh,00bh,001h,018h,00fh,003h,001h,016h,000h,0f1h,000h,016h,007h,0edh	; a461  ................
	defb 000h,005h,001h,0e0h,002h,005h,002h,0e0h,002h,007h,000h,024h,007h,00dh,000h,07bh	; a471  ...........$...{
	defb 002h,00eh,000h,07bh,002h,00fh,001h,0bbh,001h,014h,000h,000h,036h,003h,000h,00fh	; a481  ...{........6...
	defb 050h,003h,006h,00fh,03eh,003h,00eh,00fh,03eh,003h,01eh,00fh,074h,001h,01eh,007h	; a491  P...>...>...t...
	defb 05eh,003h,019h,001h,02fh,001h,01bh,005h,070h,003h,01eh,001h,05eh,003h,00ah,002h	; a4a1  ^.../...p...^...
	defb 06fh,000h,00bh,002h,06fh,000h,016h,00fh,074h,001h,006h,000h,036h,003h,00ch,000h	; a4b1  o...o...t...6...
	defb 036h,003h,012h,000h,036h,003h,018h,000h,036h,003h,01ah,000h,036h,003h,013h,000h	; a4c1  6...6...6...6...
	defb 064h,000h,007h,000h,059h,000h,00dh,002h,06fh,000h,012h,000h,000h,036h,003h,013h	; a4d1  d...Y...o....6..
	defb 00fh,03eh,003h,000h,00fh,050h,003h,006h,00fh,03eh,003h,017h,00fh,03eh,003h,01fh	; a4e1  .>...P...>...>..
	defb 00fh,04eh,004h,00bh,001h,02fh,001h,010h,001h,077h,000h,00eh,005h,0bbh,001h,00ch	; a4f1  .N.../...w......
	defb 000h,036h,003h,012h,000h,036h,003h,01ah,000h,036h,003h,006h,003h,036h,003h,014h	; a501  .6...6...6...6..
	defb 003h,08eh,003h,019h,000h,088h,003h,018h,000h,036h,003h,006h,000h,082h,003h,006h	; a511  .........6......
	defb 000h,036h,003h,014h,000h,000h,036h,003h,013h,00fh,03eh,003h,000h,00fh,050h,003h	; a521  .6....6...>...P.
	defb 006h,00fh,03eh,003h,017h,00fh,03eh,003h,01fh,00fh,04eh,004h,00ch,000h,036h,003h	; a531  ..>...>...N...6.
	defb 012h,000h,036h,003h,01ah,000h,036h,003h,00eh,001h,0bbh,001h,014h,003h,08eh,003h	; a541  ..6...6.........
	defb 006h,003h,08eh,003h,019h,000h,088h,003h,018h,000h,036h,003h,006h,000h,082h,003h	; a551  ..........6.....
	defb 006h,000h,036h,003h,007h,001h,0d8h,002h,013h,001h,0d8h,002h,012h,001h,028h,003h	; a561  ..6...........(.
	defb 00ch,001h,028h,003h,010h,000h,000h,036h,003h,000h,00fh,03eh,003h,008h,00fh,03eh	; a571  ..(....6...>...>
	defb 003h,010h,00fh,03eh,003h,018h,00fh,03eh,003h,000h,004h,08eh,003h,006h,000h,036h	; a581  ...>...>.......6
	defb 003h,00ch,000h,036h,003h,018h,000h,036h,003h,01ah,000h,036h,003h,005h,001h,088h	; a591  ...6...6...6....
	defb 003h,006h,001h,0d1h,001h,00eh,002h,08eh,003h,009h,004h,0b0h,001h,014h,000h,0c2h	; a5a1  ................
	defb 003h,012h,000h,036h,003h,010h,000h,000h,036h,003h,000h,00fh,03eh,003h,008h,00fh	; a5b1  ...6....6...>...
	defb 03eh,003h,010h,00fh,03eh,003h,018h,00fh,03eh,003h,006h,000h,036h,003h,011h,000h	; a5c1  >...>...>...6...
	defb 08eh,003h,017h,000h,08eh,003h,01ah,000h,036h,003h,000h,001h,096h,003h,004h,001h	; a5d1  ........6.......
	defb 096h,003h,008h,001h,0a0h,003h,013h,001h,0aeh,003h,018h,001h,082h,003h,019h,004h	; a5e1  ................
	defb 08eh,003h,01ah,004h,036h,003h,01eh,000h,000h,036h,003h,000h,00fh,03eh,003h,008h	; a5f1  ....6....6...>..
	defb 00fh,03eh,003h,010h,00fh,03eh,003h,018h,00fh,03eh,003h,006h,000h,036h,003h,00ch	; a601  .>...>...>...6..
	defb 000h,036h,003h,012h,000h,036h,003h,018h,000h,036h,003h,01ah,000h,036h,003h,000h	; a611  .6...6...6...6..
	defb 001h,096h,003h,01ch,001h,096h,003h,005h,001h,096h,003h,017h,001h,096h,003h,00ch	; a621  ................
	defb 001h,096h,003h,010h,001h,096h,003h,00eh,003h,096h,003h,009h,001h,0e0h,002h,009h	; a631  ................
	defb 002h,0e0h,002h,00bh,001h,0e0h,002h,00bh,002h,0e0h,002h,014h,001h,0e0h,002h,014h	; a641  ................
	defb 002h,0e0h,002h,016h,001h,0e0h,002h,016h,002h,0e0h,002h,013h,003h,0bch,003h,009h	; a651  ................
	defb 003h,0bch,003h,009h,004h,02dh,002h,013h,004h,02dh,002h,00dh,005h,0d8h,002h,015h	; a661  .....-...-......
	defb 008h,000h,036h,003h,010h,00fh,03eh,003h,018h,00fh,03eh,003h,000h,000h,0f1h,000h	; a671  ..6...>...>.....
	defb 000h,008h,0f1h,000h,000h,00fh,074h,001h,002h,00fh,00bh,001h,008h,00fh,03eh,003h	; a681  ......t.......>.
	defb 002h,00fh,003h,001h,008h,004h,08eh,003h,009h,009h,04ch,001h,01ah,000h,036h,003h	; a691  ..........L...6.
	defb 01ch,001h,096h,003h,008h,000h,0f1h,000h,008h,007h,0edh,000h,00dh,001h,088h,003h	; a6a1  ................
	defb 00eh,002h,08eh,003h,00eh,000h,036h,003h,014h,000h,0c2h,003h,014h,000h,036h,003h	; a6b1  ......6.......6.
	defb 017h,001h,0b0h,001h,012h,008h,000h,0c7h,003h,010h,000h,0c7h,003h,018h,000h,0c7h	; a6c1  ................
	defb 003h,008h,00fh,074h,001h,000h,00fh,074h,001h,000h,001h,0d1h,003h,000h,007h,0d1h	; a6d1  ...t...t........
	defb 003h,00ah,00fh,0e3h,003h,012h,00fh,0e3h,003h,002h,000h,0aeh,003h,000h,000h,0c7h	; a6e1  ................
	defb 003h,006h,001h,02dh,002h,00ah,001h,02dh,002h,018h,00fh,0e3h,003h,01bh,001h,02fh	; a6f1  ...-...-......./
	defb 001h,010h,001h,0f5h,003h,013h,001h,0f5h,003h,016h,001h,0f5h,003h,019h,000h,000h	; a701  ................
	defb 0c7h,003h,000h,00fh,0e3h,003h,008h,00fh,0e3h,003h,010h,00fh,0e3h,003h,018h,00fh	; a711  ................
	defb 0e3h,003h,000h,001h,077h,000h,018h,000h,0c7h,003h,015h,000h,045h,000h,017h,001h	; a721  ....w.......E...
	defb 096h,003h,012h,001h,025h,002h,00ch,001h,025h,002h,006h,001h,096h,003h,00ch,005h	; a731  ....%...%.......
	defb 06fh,000h,00dh,005h,06fh,000h,00dh,006h,06fh,000h,00ch,006h,06fh,000h,00ah,000h	; a741  o...o...o...o...
	defb 045h,000h,008h,000h,0c7h,003h,010h,000h,0c7h,003h,00ah,007h,032h,003h,015h,007h	; a751  E...........2...
	defb 032h,003h,00fh,005h,06fh,000h,00fh,006h,06fh,000h,00fh,001h,0aeh,003h,010h,001h	; a761  2...o...o.......
	defb 0a0h,003h,011h,000h,00fh,0e3h,003h,018h,00fh,0e3h,003h,000h,000h,0c7h,003h,008h	; a771  ................
	defb 000h,06ah,001h,010h,000h,06ah,001h,004h,00fh,0e3h,003h,00bh,00fh,08ch,001h,011h	; a781  .j...j..........
	defb 00fh,08ch,001h,012h,00fh,0e3h,003h,005h,001h,098h,002h,006h,002h,098h,002h,018h	; a791  ................
	defb 000h,0c7h,003h,015h,001h,0b3h,002h,014h,002h,0b3h,002h,00bh,006h,0fch,002h,00bh	; a7a1  ................
	defb 001h,093h,001h,00fh,004h,0e0h,002h,010h,000h,000h,0c7h,003h,000h,00fh,0e3h,003h	; a7b1  ................
	defb 008h,00fh,0e3h,003h,010h,00fh,0e3h,003h,018h,00fh,0e3h,003h,008h,000h,0c7h,003h	; a7c1  ................
	defb 010h,000h,0c7h,003h,018h,000h,0c7h,003h,00bh,00fh,067h,002h,00dh,001h,000h,004h	; a7d1  ..........g.....
	defb 012h,001h,02dh,002h,009h,001h,02dh,002h,009h,004h,0f5h,003h,013h,004h,0f5h,003h	; a7e1  ..-...-.........
	defb 006h,001h,0f5h,003h,016h,001h,0f5h,003h,016h,000h,000h,0c7h,003h,000h,00fh,0e3h	; a7f1  ................
	defb 003h,008h,00fh,0e3h,003h,010h,00fh,0e3h,003h,018h,00fh,0e3h,003h,008h,000h,0c7h	; a801  ................
	defb 003h,010h,000h,0c7h,003h,018h,000h,0c7h,003h,00fh,001h,0d1h,003h,00ah,001h,098h	; a811  ................
	defb 002h,011h,001h,0b3h,002h,00eh,008h,0bch,003h,00eh,009h,032h,003h,010h,009h,032h	; a821  ...........2...2
	defb 003h,012h,005h,017h,002h,00ah,005h,017h,002h,008h,001h,028h,003h,016h,001h,028h	; a831  ...........(...(
	defb 003h,018h,001h,0f5h,003h,018h,004h,0f5h,003h,005h,001h,0f5h,003h,005h,004h,0f5h	; a841  ................
	defb 003h,011h,000h,000h,0c7h,003h,000h,00fh,0e3h,003h,008h,00fh,0e3h,003h,010h,00fh	; a851  ................
	defb 0e3h,003h,018h,00fh,0e3h,003h,008h,000h,0c7h,003h,010h,000h,0c7h,003h,018h,000h	; a861  ................
	defb 0c7h,003h,006h,001h,0bfh,000h,011h,001h,077h,000h,00bh,004h,08dh,000h,011h,005h	; a871  ........w.......
	defb 0c5h,001h,016h,006h,045h,001h,01bh,006h,045h,001h,015h,001h,08dh,000h,01bh,001h	; a881  ....E...E.......
	defb 025h,002h,00ch,001h,02fh,001h,014h,000h,000h,0c7h,003h,000h,00fh,0e3h,003h,008h	; a891  %.../...........
	defb 00fh,0e3h,003h,010h,00fh,0e3h,003h,01eh,00fh,074h,001h,000h,004h,08dh,000h,010h	; a8a1  .........t......
	defb 000h,0c7h,003h,01eh,000h,0f1h,000h,01eh,007h,0f1h,000h,016h,00fh,074h,001h,018h	; a8b1  .............t..
	defb 00fh,00bh,001h,016h,000h,0f1h,000h,016h,007h,0edh,000h,018h,00fh,003h,001h,011h	; a8c1  ................
	defb 001h,02fh,001h,00eh,000h,070h,003h,001h,001h,02dh,002h,005h,000h,08dh,000h,008h	; a8d1  ./...p...-......
	defb 000h,0c7h,003h,00ah,001h,0b0h,001h,00fh,000h,000h,020h,004h,010h,000h,02fh,001h	; a8e1  .......... .../.
	defb 008h,001h,020h,004h,00ch,002h,02dh,002h,000h,00fh,020h,004h,008h,00fh,032h,004h	; a8f1  .. ...-... ...2.
	defb 010h,00fh,020h,004h,01eh,00fh,074h,001h,008h,000h,013h,000h,00eh,00fh,044h,004h	; a901  .. ...t.......D.
	defb 018h,000h,032h,004h,015h,000h,077h,000h,01eh,000h,055h,002h,01eh,007h,055h,002h	; a911  ..2...w...U...U.
	defb 016h,00fh,074h,001h,010h,010h,00fh,020h,004h,018h,00fh,032h,004h,008h,00fh,020h	; a921  ..t.... ...2... 
	defb 004h,000h,00fh,032h,004h,018h,00fh,044h,004h,005h,00fh,044h,004h,000h,000h,032h	; a931  ...2...D...D...2
	defb 004h,00eh,001h,082h,003h,010h,004h,036h,003h,00fh,004h,08eh,003h,008h,000h,0d1h	; a941  .......6........
	defb 001h,00fh,00fh,0e4h,002h,010h,000h,02dh,002h,016h,002h,0c2h,003h,014h,000h,020h	; a951  .......-....... 
	defb 004h,018h,000h,032h,004h,012h,000h,000h,077h,000h,000h,00fh,020h,004h,008h,00fh	; a961  ...2....w... ...
	defb 032h,004h,010h,00fh,032h,004h,018h,00fh,032h,004h,010h,00fh,0e4h,002h,014h,00fh	; a971  2...2...2.......
	defb 044h,004h,005h,000h,044h,004h,004h,002h,036h,003h,009h,000h,0e4h,002h,006h,002h	; a981  D...D...6.......
	defb 08eh,003h,00bh,000h,0c2h,003h,00ch,000h,08eh,003h,00ch,001h,0bbh,001h,010h,000h	; a991  ................
	defb 019h,001h,011h,004h,025h,002h,015h,000h,032h,004h,01ch,000h,044h,004h,014h,008h	; a9a1  ....%...2...D...
	defb 00fh,032h,004h,000h,000h,032h,004h,000h,00fh,032h,004h,010h,00fh,020h,004h,018h	; a9b1  .2...2...2... ..
	defb 00fh,020h,004h,005h,00fh,0e4h,002h,017h,00fh,0e4h,002h,00eh,00fh,044h,004h,008h	; a9c1  . ...........D..
	defb 000h,0bfh,000h,00dh,002h,08eh,003h,010h,000h,025h,002h,013h,000h,025h,002h,00dh	; a9d1  .........%...%..
	defb 000h,0e4h,002h,00fh,000h,08ch,001h,00dh,005h,036h,003h,013h,003h,0c2h,003h,01bh	; a9e1  .........6......
	defb 000h,02fh,001h,017h,000h,044h,004h,016h,002h,08eh,003h,00fh,001h,0d1h,001h,011h	; a9f1  ./...D..........
	defb 008h,00fh,032h,004h,010h,00fh,032h,004h,018h,00fh,032h,004h,00fh,00fh,044h,004h	; aa01  ..2...2...2...D.
	defb 000h,000h,0f1h,000h,000h,007h,0f1h,000h,008h,000h,0f1h,000h,008h,007h,0edh,000h	; aa11  ................
	defb 000h,00fh,074h,001h,002h,00fh,00bh,001h,002h,00fh,003h,001h,00ah,000h,0bfh,000h	; aa21  ..t.............
	defb 00fh,000h,036h,003h,00fh,001h,08dh,000h,018h,000h,020h,004h,015h,000h,0bch,003h	; aa31  ..6....... .....
	defb 015h,001h,07eh,004h,00fh,008h,00fh,052h,004h,010h,00fh,052h,004h,018h,00fh,052h	; aa41  ..~....R...R...R
	defb 004h,008h,00fh,074h,001h,000h,000h,06ch,004h,008h,000h,06ch,004h,018h,000h,06ch	; aa51  ...t...l...l...l
	defb 004h,000h,002h,07ah,001h,000h,008h,07ah,001h,000h,00fh,074h,001h,010h,000h,06ch	; aa61  ...z...z...t...l
	defb 004h,008h,002h,0f5h,003h,015h,002h,0f5h,003h,011h,002h,07eh,004h,00dh,002h,07eh	; aa71  ...........~...~
	defb 004h,00eh,008h,00fh,052h,004h,018h,00fh,052h,004h,000h,000h,06ch,004h,008h,000h	; aa81  ....R...R...l...
	defb 06ch,004h,018h,000h,06ch,004h,010h,000h,06ch,004h,000h,00fh,052h,004h,00ch,002h	; aa91  l...l...l...R...
	defb 059h,000h,011h,002h,059h,000h,00ch,004h,06ch,004h,010h,00fh,052h,004h,00ch,00fh	; aaa1  Y...Y...l...R...
	defb 06ch,004h,009h,002h,07eh,004h,015h,002h,07eh,004h,010h,000h,000h,06ch,004h,008h	; aab1  l...~...~....l..
	defb 000h,06ch,004h,018h,000h,06ch,004h,010h,000h,06ch,004h,000h,00fh,052h,004h,018h	; aac1  .l...l...l...R..
	defb 00fh,052h,004h,00ch,00fh,052h,004h,006h,00fh,06ch,004h,012h,00fh,06ch,004h,00eh	; aad1  .R...R...l...l..
	defb 002h,0bbh,001h,009h,002h,025h,000h,012h,002h,025h,000h,013h,003h,01dh,000h,00ah	; aae1  .....%...%......
	defb 003h,01dh,000h,004h,000h,044h,004h,018h,000h,044h,004h,011h,008h,00fh,052h,004h	; aaf1  .....D...D....R.
	defb 018h,00fh,052h,004h,018h,000h,06ch,004h,000h,00fh,052h,004h,010h,000h,0c7h,003h	; ab01  ..R...l...R.....
	defb 010h,005h,06fh,000h,016h,008h,04ch,001h,011h,001h,017h,002h,016h,001h,0aeh,003h	; ab11  ..o...L.........
	defb 00eh,001h,0a0h,003h,00eh,000h,0c7h,003h,001h,000h,0c7h,003h,001h,001h,0c7h,003h	; ab21  ................
	defb 000h,000h,06ch,004h,010h,00fh,052h,004h,00ch,00fh,06ch,004h,010h,006h,06fh,000h	; ab31  ..l...R...l...o.
	defb 010h,000h,000h,06ch,004h,010h,000h,06ch,004h,000h,00fh,052h,004h,010h,00fh,052h	; ab41  ...l...l...R...R
	defb 004h,018h,000h,06ch,004h,008h,000h,06ch,004h,008h,00fh,052h,004h,018h,00fh,052h	; ab51  ...l...l...R...R
	defb 004h,00ch,000h,086h,004h,00ch,002h,059h,000h,011h,002h,059h,000h,00ch,004h,06ch	; ab61  .......Y...Y...l
	defb 004h,009h,002h,028h,003h,015h,002h,028h,003h,006h,00fh,06ch,004h,012h,00fh,06ch	; ab71  ...(...(...l...l
	defb 004h,016h,008h,00fh,052h,004h,018h,00fh,052h,004h,000h,00fh,052h,004h,010h,00fh	; ab81  ....R...R...R...
	defb 052h,004h,00ch,002h,059h,000h,011h,002h,059h,000h,00ch,004h,06ch,004h,00ch,006h	; ab91  R...Y...Y...l...
	defb 059h,000h,011h,006h,059h,000h,00ch,008h,06ch,004h,00ch,00fh,06ch,004h,00ah,002h	; aba1  Y...Y...l...l...
	defb 0a0h,003h,008h,001h,0a0h,003h,006h,000h,0a0h,003h,014h,002h,0aeh,003h,016h,001h	; abb1  ................
	defb 0aeh,003h,000h,000h,06ch,004h,008h,000h,06ch,004h,010h,000h,06ch,004h,018h,000h	; abc1  ....l...l...l...
	defb 0aeh,003h,018h,000h,06ch,004h,00ch,000h,086h,004h,01bh,000h,000h,06ch,004h,000h	; abd1  ....l........l..
	defb 00fh,052h,004h,010h,00fh,052h,004h,01eh,00fh,074h,001h,008h,00fh,052h,004h,01eh	; abe1  .R...R...t...R..
	defb 000h,0f1h,000h,01eh,007h,0f1h,000h,016h,00fh,074h,001h,018h,00fh,00bh,001h,018h	; abf1  .........t......
	defb 00fh,003h,001h,008h,002h,0a0h,003h,00ah,002h,0aeh,003h,00bh,002h,0a0h,003h,015h	; ac01  ................
	defb 002h,0aeh,003h,00dh,004h,06fh,000h,00eh,005h,06fh,000h,013h,000h,0aeh,003h,00dh	; ac11  .....o...o......
	defb 000h,0a0h,003h,00dh,006h,06fh,000h,00fh,006h,06fh,000h,00dh,007h,06fh,000h,00fh	; ac21  .....o...o...o..
	defb 007h,06fh,000h,008h,000h,06ch,004h,010h,000h,06ch,004h,016h,000h,0f1h,000h,008h	; ac31  .o...l...l......
	defb 000h,044h,004h,016h,007h,0edh,000h,012h,000h,00fh,098h,004h,009h,00fh,098h,004h	; ac41  .D..............
	defb 018h,000h,0c2h,004h,01eh,00fh,074h,001h,000h,004h,036h,003h,008h,000h,0c2h,004h	; ac51  ......t...6.....
	defb 01eh,007h,055h,002h,016h,002h,02dh,002h,01ah,003h,08eh,003h,01eh,002h,055h,002h	; ac61  ..U...-.......U.
	defb 010h,003h,036h,003h,006h,001h,088h,003h,00ah,002h,0b0h,001h,000h,000h,0c2h,004h	; ac71  ..6.............
	defb 010h,000h,082h,003h,010h,000h,0c2h,004h,00fh,00fh,098h,004h,016h,00fh,074h,001h	; ac81  ..............t.
	defb 010h,000h,00fh,098h,004h,009h,00fh,098h,004h,000h,000h,0c2h,004h,010h,000h,0c2h	; ac91  ................
	defb 004h,008h,000h,0c2h,004h,017h,00fh,098h,004h,00eh,00fh,098h,004h,00bh,00fh,0ach	; aca1  ................
	defb 004h,00dh,002h,0e0h,002h,012h,002h,0e0h,002h,00bh,003h,0ach,004h,007h,002h,0f5h	; acb1  ................
	defb 003h,016h,002h,0f5h,003h,01ah,004h,036h,003h,01ah,001h,082h,003h,018h,000h,0c2h	; acc1  .......6........
	defb 004h,00bh,000h,000h,0c2h,004h,018h,000h,0c2h,004h,010h,000h,0c2h,004h,008h,000h	; acd1  ................
	defb 0c2h,004h,000h,00fh,0ach,004h,016h,00fh,0ach,004h,00ah,00fh,098h,004h,00dh,00fh	; ace1  ................
	defb 098h,004h,00fh,002h,028h,003h,013h,002h,0d4h,004h,009h,002h,0d4h,004h,017h,000h	; acf1  ....(...........
	defb 00fh,098h,004h,008h,000h,0c2h,004h,018h,000h,0c2h,004h,010h,000h,0c2h,004h,000h	; ad01  ................
	defb 003h,08eh,003h,005h,000h,088h,003h,007h,002h,0a0h,003h,017h,002h,0aeh,003h,00ah	; ad11  ................
	defb 002h,0e0h,002h,00dh,002h,0e0h,002h,012h,002h,0e0h,002h,015h,002h,0e0h,002h,011h	; ad21  ................
	defb 003h,0e6h,004h,009h,003h,0e6h,004h,009h,006h,06fh,000h,009h,007h,06fh,000h,00fh	; ad31  .........o...o..
	defb 007h,06fh,000h,00fh,006h,06fh,000h,011h,006h,06fh,000h,011h,007h,06fh,000h,017h	; ad41  .o...o...o...o..
	defb 00fh,098h,004h,00eh,00fh,098h,004h,000h,000h,0c2h,004h,016h,000h,000h,0c2h,004h	; ad51  ................
	defb 000h,00fh,0ach,004h,00ah,00fh,098h,004h,000h,003h,08eh,003h,01ah,003h,08eh,003h	; ad61  ................
	defb 018h,000h,0c2h,004h,00dh,002h,0a0h,003h,00eh,001h,0a0h,003h,010h,001h,0aeh,003h	; ad71  ................
	defb 011h,002h,0aeh,003h,005h,003h,036h,003h,005h,002h,02dh,002h,00bh,000h,088h,003h	; ad81  ......6...-.....
	defb 008h,000h,0c2h,004h,015h,003h,08eh,003h,017h,002h,02dh,002h,014h,000h,082h,003h	; ad91  ..........-.....
	defb 010h,000h,0c2h,004h,00ch,000h,032h,004h,00dh,00fh,052h,004h,013h,00fh,098h,004h	; ada1  ......2...R.....
	defb 016h,00fh,0ach,004h,012h,000h,00fh,098h,004h,009h,00fh,098h,004h,008h,000h,0c2h	; adb1  ................
	defb 004h,000h,003h,08eh,003h,010h,000h,0c2h,004h,017h,00fh,098h,004h,00eh,00fh,098h	; adc1  ................
	defb 004h,00bh,00fh,0ach,004h,013h,002h,0e0h,002h,00ch,002h,0e0h,002h,00bh,003h,0ach	; add1  ................
	defb 004h,008h,004h,0e6h,004h,012h,004h,0e6h,004h,005h,000h,088h,003h,01ah,003h,036h	; ade1  ...............6
	defb 003h,01ah,000h,082h,003h,018h,000h,0c2h,004h,000h,000h,0c2h,004h,011h,010h,000h	; adf1  ................
	defb 0c2h,004h,000h,000h,0f1h,000h,000h,008h,0f1h,000h,000h,00fh,074h,001h,008h,000h	; ae01  ............t...
	defb 0c2h,004h,002h,00fh,00bh,001h,008h,00fh,074h,001h,002h,00fh,003h,001h,01ah,003h	; ae11  ........t.......
	defb 036h,003h,018h,003h,036h,003h,018h,000h,082h,003h,018h,000h,0c2h,004h,00ah,00fh	; ae21  6...6...........
	defb 098h,004h,017h,00fh,098h,004h,013h,00fh,044h,004h,00ch,003h,04ch,001h,00ch,009h	; ae31  ........D...L...
	defb 04ch,001h,00fh,012h,000h,0f4h,004h,012h,006h,0f4h,004h,012h,00bh,0f4h,004h,018h	; ae41  L...............
	defb 00bh,0f4h,004h,000h,000h,0f1h,000h,000h,008h,0f1h,000h,000h,009h,0f1h,000h,008h	; ae51  ................
	defb 000h,007h,002h,008h,006h,007h,002h,008h,00ah,007h,002h,00ah,000h,0f4h,004h,00ah	; ae61  ................
	defb 006h,0f4h,004h,00ah,00bh,0f4h,004h,018h,000h,0f4h,004h,018h,005h,0f4h,004h,005h	; ae71  ................
	defb 012h,00fh,026h,005h,008h,00fh,038h,005h,000h,00fh,074h,001h,00ah,00fh,026h,005h	; ae81  ..&...8...t...&.
	defb 018h,00fh,026h,005h,008h,000h,00fh,026h,005h,008h,00fh,026h,005h,010h,00fh,026h	; ae91  ..&....&...&...&
	defb 005h,018h,00fh,026h,005h,011h,00dh,0aah,005h,00fh,00dh,074h,001h,017h,00dh,0aah	; aea1  ...&.......t....
	defb 005h,01dh,00dh,0bfh,006h,00eh,008h,00fh,026h,005h,018h,00fh,026h,005h,000h,00fh	; aeb1  ........&...&...
	defb 026h,005h,010h,00fh,026h,005h,000h,00dh,09dh,006h,003h,00dh,03fh,006h,008h,00bh	; aec1  &...&.......?...
	defb 0b8h,005h,00fh,00dh,09ah,005h,016h,00dh,07ch,006h,018h,00dh,07ch,006h,01ah,00bh	; aed1  ........|...|...
	defb 0aah,005h,016h,00bh,03fh,006h,01bh,00dh,0a5h,006h,00eh,00dh,0adh,006h,015h,010h	; aee1  ....?...........
	defb 00fh,026h,005h,018h,00fh,026h,005h,00dh,00dh,090h,005h,007h,00eh,08eh,006h,011h	; aef1  .&...&..........
	defb 00bh,035h,006h,011h,00dh,075h,006h,011h,00eh,075h,006h,015h,00dh,090h,005h,019h	; af01  .5...u...u......
	defb 00dh,09ah,005h,00bh,00eh,0a5h,006h,008h,00fh,026h,005h,012h,00dh,0adh,006h,008h	; af11  .........&......
	defb 00dh,0a9h,006h,000h,00ch,0bfh,006h,000h,00bh,03eh,005h,000h,00eh,0a9h,006h,000h	; af21  .........>......
	defb 00fh,026h,005h,006h,00dh,0bfh,006h,008h,00bh,03fh,006h,008h,00dh,075h,006h,008h	; af31  .&.......?...u..
	defb 00dh,0a5h,006h,010h,010h,00fh,026h,005h,007h,00dh,09ah,005h,00ch,00ch,0aah,005h	; af41  ......&.........
	defb 012h,00eh,096h,006h,015h,00ch,027h,006h,01bh,00eh,09dh,006h,018h,00fh,026h,005h	; af51  ......'.......&.
	defb 00ch,00eh,08eh,006h,015h,00eh,08eh,006h,000h,00fh,026h,005h,01ah,00eh,0b1h,006h	; af61  ..........&.....
	defb 00eh,00eh,0adh,006h,008h,00fh,026h,005h,000h,00dh,09dh,006h,004h,00dh,0bfh,006h	; af71  ......&.........
	defb 01ch,00dh,035h,006h,00eh,008h,00fh,026h,005h,010h,00fh,026h,005h,000h,00fh,026h	; af81  ..5....&...&...&
	defb 005h,018h,00fh,026h,005h,000h,00dh,03fh,006h,005h,00dh,0aah,005h,00bh,00ch,0b4h	; af91  ...&...?........
	defb 006h,00eh,00eh,07bh,002h,014h,00eh,07bh,002h,01dh,00dh,0bfh,006h,010h,00dh,07bh	; afa1  ...{...{.......{
	defb 002h,012h,00dh,07bh,002h,014h,00ch,0c7h,006h,010h,00ah,0b4h,006h,010h,000h,00fh	; afb1  ...{............
	defb 026h,005h,018h,00fh,026h,005h,006h,00dh,035h,006h,009h,00eh,090h,005h,00dh,00ah	; afc1  &...&...5.......
	defb 0b8h,005h,015h,00dh,090h,005h,019h,00dh,09dh,006h,00dh,00eh,08eh,006h,00fh,00eh	; afd1  ................
	defb 08eh,006h,011h,00eh,0a5h,006h,008h,00fh,026h,005h,010h,00fh,026h,005h,012h,00bh	; afe1  ........&...&...
	defb 0a9h,006h,000h,00dh,09dh,006h,01ch,00ch,035h,006h,01bh,00eh,075h,006h,00ah,018h	; aff1  ........5...u...
	defb 00fh,026h,005h,010h,00fh,026h,005h,000h,00ch,0deh,005h,008h,00bh,03eh,005h,00eh	; b001  .&...&.......>..
	defb 00dh,0aah,005h,014h,00dh,03fh,006h,000h,00fh,026h,005h,008h,00fh,026h,005h,019h	; b011  .....?...&...&..
	defb 00dh,0bfh,006h,01ch,00dh,090h,005h,011h,018h,00fh,026h,005h,010h,00fh,026h,005h	; b021  ..........&...&.
	defb 008h,00fh,026h,005h,000h,00fh,026h,005h,000h,00dh,0bfh,006h,003h,00dh,09ah,005h	; b031  ..&...&.........
	defb 00ah,00dh,090h,005h,00eh,009h,0b8h,005h,00eh,00dh,07ch,006h,00fh,00dh,07ch,006h	; b041  ..........|...|.
	defb 00eh,00dh,0a5h,006h,013h,00dh,0a9h,006h,016h,00dh,0b1h,006h,000h,00dh,090h,005h	; b051  ................
	defb 01dh,00dh,0bfh,006h,017h,00dh,09dh,006h,01ah,00dh,035h,006h,014h,004h,00ch,0bfh	; b061  ..........5.....
	defb 006h,007h,00ch,09ah,005h,00eh,00ch,09dh,006h,011h,00ah,0b8h,005h,014h,009h,035h	; b071  ...............5
	defb 006h,004h,00eh,07ch,006h,00ch,00eh,07ch,006h,010h,00fh,026h,005h,018h,00fh,026h	; b081  ...|...|...&...&
	defb 005h,00bh,00eh,0adh,006h,009h,00eh,0a5h,006h,008h,00fh,026h,005h,000h,00dh,09dh	; b091  ...........&....
	defb 006h,001h,00eh,0bfh,006h,000h,00fh,026h,005h,01ah,00dh,0aah,005h,018h,00dh,09dh	; b0a1  .......&........
	defb 006h,018h,00dh,0adh,006h,013h,00eh,075h,006h,019h,00eh,075h,006h,00ah,000h,00fh	; b0b1  .......u...u....
	defb 026h,005h,010h,00fh,026h,005h,018h,00fh,026h,005h,008h,00fh,026h,005h,000h,00dh	; b0c1  &...&...&...&...
	defb 0bfh,006h,003h,00dh,09ah,005h,00ah,00dh,090h,005h,00eh,00dh,09ah,005h,015h,00dh	; b0d1  ................
	defb 09dh,006h,01ah,00dh,0aah,005h,010h,000h,00fh,026h,005h,010h,00fh,026h,005h,018h	; b0e1  .........&...&..
	defb 00fh,026h,005h,008h,00fh,026h,005h,000h,00dh,0aah,005h,009h,00eh,06ah,001h,011h	; b0f1  .&...&.......j..
	defb 00eh,06ah,001h,01bh,00dh,03fh,006h,00ch,00dh,06ah,001h,010h,00dh,06ah,001h,009h	; b101  .j...?...j...j..
	defb 00bh,0b4h,006h,014h,009h,0b4h,006h,00eh,00ch,06ah,001h,00fh,00ch,06ah,001h,00eh	; b111  .........j...j..
	defb 009h,0b4h,006h,012h,00bh,0c7h,006h,00fh,000h,00fh,026h,005h,010h,00fh,026h,005h	; b121  ..........&...&.
	defb 018h,00fh,026h,005h,008h,00fh,026h,005h,000h,00dh,0bfh,006h,003h,00dh,09ah,005h	; b131  ..&...&.........
	defb 00ah,009h,0f5h,005h,00ah,00dh,07ch,006h,00dh,00dh,0a5h,006h,010h,00ch,0adh,006h	; b141  ......|.........
	defb 01ah,00dh,0aah,005h,016h,00dh,09ah,005h,011h,00dh,075h,006h,012h,00eh,075h,006h	; b151  ..........u...u.
	defb 015h,00dh,0adh,006h,00dh,000h,00fh,026h,005h,010h,00fh,026h,005h,018h,00fh,026h	; b161  .......&...&...&
	defb 005h,008h,00fh,026h,005h,000h,00dh,027h,006h,006h,00dh,0bfh,006h,009h,00bh,035h	; b171  ...&...'.......5
	defb 006h,009h,00dh,075h,006h,009h,00eh,075h,006h,00dh,00dh,09dh,006h,00ah,00dh,0a9h	; b181  ...u...u........
	defb 006h,010h,00dh,0aah,005h,016h,00bh,04bh,006h,00bh,010h,00fh,026h,005h,018h,00fh	; b191  .......K....&...
	defb 026h,005h,008h,00fh,026h,005h,000h,00bh,03eh,005h,000h,00fh,026h,005h,004h,00dh	; b1a1  &...&...>...&...
	defb 090h,005h,008h,00dh,09dh,006h,00bh,00bh,04bh,006h,015h,00dh,035h,006h,01dh,00dh	; b1b1  ........K...5...
	defb 0bfh,006h,019h,00dh,03fh,006h,00fh,010h,00fh,026h,005h,018h,00fh,026h,005h,008h	; b1c1  ....?....&...&..
	defb 00fh,026h,005h,000h,00fh,026h,005h,000h,00dh,09ah,005h,007h,00dh,090h,005h,00bh	; b1d1  .&...&..........
	defb 009h,04bh,006h,00bh,00dh,07ch,006h,010h,00dh,0a9h,006h,015h,00dh,090h,005h,010h	; b1e1  .K...|..........
	defb 00dh,075h,006h,011h,00eh,075h,006h,013h,00ch,0adh,006h,019h,00dh,090h,005h,01ch	; b1f1  .u...u..........
	defb 00dh,090h,005h,012h,010h,00fh,026h,005h,018h,00fh,026h,005h,008h,00fh,026h,005h	; b201  ......&...&...&.
	defb 000h,00fh,026h,005h,000h,00dh,090h,005h,004h,00dh,09ah,005h,00bh,00bh,0bfh,006h	; b211  ..&.............
	defb 00eh,009h,035h,006h,00eh,00bh,075h,006h,00eh,00ch,075h,006h,012h,00bh,09dh,006h	; b221  ..5...u...u.....
	defb 00bh,00dh,07ch,006h,00dh,00dh,07ch,006h,010h,00bh,0a9h,006h,00fh,00dh,0adh,006h	; b231  ..|...|.........
	defb 015h,00dh,09dh,006h,01dh,00dh,0bfh,006h,018h,00dh,03fh,006h,00ah,010h,00fh,026h	; b241  ..........?....&
	defb 005h,018h,00fh,026h,005h,008h,00fh,026h,005h,000h,00fh,026h,005h,000h,00dh,09dh	; b251  ...&...&...&....
	defb 006h,003h,00dh,03fh,006h,008h,00bh,0f5h,005h,014h,00dh,0bfh,006h,017h,00dh,090h	; b261  ...?............
	defb 005h,019h,00dh,09ah,005h,00eh,010h,00fh,026h,005h,018h,00fh,026h,005h,008h,00fh	; b271  ........&...&...
	defb 026h,005h,000h,00fh,026h,005h,000h,00dh,090h,005h,004h,00dh,09dh,006h,007h,00dh	; b281  &...&...........
	defb 0bfh,006h,00ah,00bh,035h,006h,00ah,00dh,075h,006h,00ah,00eh,075h,006h,00eh,00dh	; b291  ....5...u...u...
	defb 09dh,006h,011h,00dh,03fh,006h,016h,00dh,0aah,005h,01ch,00dh,035h,006h,00ch,000h	; b2a1  ....?.......5...
	defb 00fh,026h,005h,010h,00fh,026h,005h,018h,00fh,026h,005h,008h,00fh,026h,005h,000h	; b2b1  .&...&...&...&..
	defb 00dh,0bfh,006h,003h,00dh,09ah,005h,00ah,00dh,090h,005h,00eh,00dh,09ah,005h,015h	; b2c1  ................
	defb 00dh,09dh,006h,01ah,00dh,090h,005h,018h,00dh,0bfh,006h,01dh,00dh,09dh,006h,00ah	; b2d1  ................
	defb 000h,00fh,026h,005h,000h,00dh,0aah,005h,006h,00dh,035h,006h,00ah,00ch,0b4h,006h	; b2e1  ..&.......5.....
	defb 00eh,00eh,035h,006h,013h,00ch,0b4h,006h,016h,00eh,03fh,006h,008h,00fh,026h,005h	; b2f1  ..5.......?...&.
	defb 010h,00fh,026h,005h,018h,00fh,026h,005h,012h,010h,00fh,026h,005h,018h,00fh,026h	; b301  ..&...&....&...&
	defb 005h,007h,00eh,035h,006h,000h,00fh,026h,005h,008h,00fh,026h,005h,010h,007h,028h	; b311  ...5...&...&...(
	defb 003h,015h,000h,0cbh,006h,011h,002h,0d9h,006h,012h,006h,0c2h,004h,016h,006h,0c2h	; b321  ................
	defb 004h,016h,008h,0c2h,004h,012h,008h,0c2h,004h,012h,00bh,016h,007h,01bh,00bh,016h	; b331  ................
	defb 007h,012h,00ah,02dh,002h,01ah,00ah,02dh,002h,01eh,007h,028h,003h,016h,00ah,096h	; b341  ...-...-...(....
	defb 003h	; b351

; ----------------------------------------------------------------------
; DATOS tabla_decorados: Donde empieza el decorado de cada sala, desde 0x9B71
;   0xb352..0xb40a  (184 bytes)
DATA_tabla_decorados:
	defb 001h,000h,03ah,000h,083h,000h,0b4h,000h,0e5h,000h,01ah,001h,05bh,001h,090h,001h	; b352  ..:.........[...
	defb 0d1h,001h,006h,002h,043h,002h,078h,002h,0bdh,002h,0feh,002h,053h,003h,094h,003h	; b362  ....C.x.....S...
	defb 0d1h,003h,00eh,004h,03fh,004h,07ch,004h,0b1h,004h,0e2h,004h,02fh,005h,06ch,005h	; b372  ....?.|...../.l.
	defb 0b1h,005h,0f6h,005h,03bh,006h,07ch,006h,0c1h,006h,016h,007h,053h,007h,0b0h,007h	; b382  ....;.|.....S...
	defb 001h,008h,02eh,008h,073h,008h,0c4h,008h,019h,009h,06ah,009h,0b3h,009h,004h,00ah	; b392  ....s.....j.....
	defb 045h,00ah,086h,00ah,0ffh,00ah,054h,00bh,09dh,00bh,002h,00ch,047h,00ch,088h,00ch	; b3a2  E.....T.....G...
	defb 0e1h,00ch,026h,00dh,077h,00dh,0b4h,00dh,0f5h,00dh,03eh,00eh,08fh,00eh,0d4h,00eh	; b3b2  ..&.w.....>.....
	defb 011h,00fh,04ah,00fh,08bh,00fh,0d0h,00fh,011h,010h,06ah,010h,0d7h,010h,020h,011h	; b3c2  ..J.......j... .
	defb 061h,011h,08eh,011h,0ebh,011h,044h,012h,08dh,012h,0d2h,012h,00fh,013h,024h,013h	; b3d2  a.....D.......$.
	defb 045h,013h,07eh,013h,0d3h,013h,014h,014h,04dh,014h,08eh,014h,0b7h,014h,0fch,014h	; b3e2  E.~.....M.......
	defb 04dh,015h,076h,015h,0b7h,015h,0f4h,015h,029h,016h,056h,016h,093h,016h,0dch,016h	; b3f2  M.v.....).V.....
	defb 005h,017h,03eh,017h,06fh,017h,098h,017h	; b402  ..>.o...

; ======================================================================
; CODIGO 0xb40a..0xb471  (103 bytes)
; ======================================================================


avanza:		; Suma las dos velocidades a la posicion
	ld a,(ix+001h)		;b40a   ; columna
	add a,(ix+01ah)		;b40d   ; velocidad en X
	ld (ix+007h),a		;b410   ; guarda columna nueva
	ld a,(ix+002h)		;b413   ; linea
	add a,(ix+01bh)		;b416   ; velocidad en Y
	ld (ix+008h),a		;b419   ; guarda linea nueva
	ret			;b41c   ; fin de avanza
busca_hueco:		; IX, una ficha libre para el tipo A; acarreo si no hay
	push hl			;b41d   ; guarda HL: hace falta para otra cosa (la ficha de la nave)
	push de			;b41e   ; guarda DE: hace falta para otra cosa (la ficha de la nave)
	push bc			;b41f   ; guarda BC: hace falta para otra cosa (la ficha de la nave)
	ld ix,0dc3ch		;b420   ; la ficha de la nave
	ld b,009h		;b424   ; 9 vueltas
	ld de,00021h		;b426   ; 33 bytes por ficha
	cp 001h		;b429   ; 1?
	jr z,busca_hueco_3		;b42b   ; si: adelante, a 0xB446
	cp 000h		;b42d   ; 0?
	jr z,busca_hueco_2		;b42f   ; si: adelante, a 0xB441
	cp 015h		;b431   ; 0x15?
	jr z,busca_hueco_4		;b433   ; si: adelante, a 0xB44A
	add ix,de		;b435   ; IX + DE
	add ix,de		;b437   ; IX + DE
	add ix,de		;b439   ; IX + DE
busca_hueco_1:
	bit 7,(ix+000h)		;b43b   ; viva?
	jr nz,busca_hueco_5		;b43f   ; no: adelante, a 0xB450
busca_hueco_2:
	pop bc			;b441   ; BC otra vez, como en 0xB41F
	pop de			;b442   ; DE otra vez, como en 0xB41E
	pop hl			;b443   ; HL otra vez, como en 0xB41D
	or a			;b444   ; sin acarreo; Z si A es cero
	ret			;b445   ; fin de busca_hueco
busca_hueco_3:
	add ix,de		;b446   ; IX + DE
	jr busca_hueco_2		;b448   ; atras, a 0xB441
busca_hueco_4:
	add ix,de		;b44a   ; IX + DE
	add ix,de		;b44c   ; IX + DE
	jr busca_hueco_2		;b44e   ; atras, a 0xB441
busca_hueco_5:
	add ix,de		;b450   ; IX + DE
	djnz busca_hueco_1		;b452   ; repite desde 0xB43B, B vueltas: viva
	pop bc			;b454   ; saca BC, que se guardo antes de llegar aqui
	pop de			;b455   ; saca DE, que se guardo antes de llegar aqui
	pop hl			;b456   ; saca HL, que se guardo antes de llegar aqui
	scf			;b457   ; acarreo: busca_hueco dice que no
	ret			;b458   ; sale con acarreo de busca_hueco
repinta_ficha:		; Borra la ficha de la pantalla sin quitarla
	push ix		;b459   ; guarda IX mientras llama a pinta_ficha
	push de			;b45b   ; guarda DE mientras llama a pinta_ficha
	push hl			;b45c   ; guarda HL mientras llama a pinta_ficha
	ld a,(ix+000h)		;b45d   ; estado
	push af			;b460   ; guarda A y banderas mientras llama a pinta_ficha
	set 4,(ix+000h)		;b461   ; pone la marca: para borrar
	call pinta_ficha		;b465   ; pinta una ficha en su sitio nuevo
	pop af			;b468   ; A y banderas otra vez: estado
	pop hl			;b469   ; HL otra vez: estado
	pop de			;b46a   ; DE otra vez: estado
	pop ix		;b46b   ; IX otra vez: estado
	ld (ix+000h),a		;b46d   ; guarda estado
	ret			;b470   ; fin de repinta_ficha

; ----------------------------------------------------------------------
; DATOS restos_dibujo: Codigo que nadie llama: otra manera de buscar la linea
;   y el dibujo de una ficha
;   0xb471..0xb4a7  (54 bytes)
DATA_restos_dibujo:
	defb 0ddh,06eh,008h,026h,000h,029h,011h,0c2h,0bbh,019h,0c9h,0ddh,07eh,005h,087h,06fh	; b471  .n.&.)......~..o
	defb 026h,000h,011h,054h,056h,019h,05eh,023h,056h,0ddh,07eh,006h,087h,026h,000h,06fh	; b481  &..TV.^#V.~..&.o
	defb 019h,05eh,023h,056h,0ebh,07eh,0ddh,077h,011h,023h,07eh,0ddh,077h,012h,023h,0ddh	; b491  .^#V.~.w.#~.w.#.
	defb 075h,00fh,0ddh,074h,010h,0c9h	; b4a1

; ======================================================================
; CODIGO 0xb4a7..0xb8a8  (1025 bytes)
; ======================================================================


monta_decorado:		; Monta el decorado de la sala con sus piezas
	ld hl,0de69h		;b4a7   ; el mapa de losetas de la sala
	ld de,0e11fh		;b4aa   ; el mapa anterior, y el sitio donde se montan las figuras
	ld bc,00220h		;b4ad   ; 544 bytes
	ldir		;b4b0   ; copia el mapa de losetas de la sala en: el mapa anterior
	ld hl,0de69h		;b4b2   ; el mapa de losetas de la sala
	ld de,0de6ah		;b4b5   ; el mapa de losetas de la sala, una despues
	ld bc,0021fh		;b4b8   ; 543 bytes
	ld (hl),000h		;b4bb   ; 0, en el mapa de losetas de la sala
	ldir		;b4bd   ; copia el mapa de losetas de la sala en: el mapa de losetas de la sala
	ld a,(0e08dh)		;b4bf   ; la sala
	sla a		;b4c2   ; dos bytes por decorado
	ld e,a			;b4c4   ; la sala, a E
	ld d,000h		;b4c5   ; D a cero: solo cuenta E
	ld hl,0b352h		;b4c7   ; donde empieza cada uno
	add hl,de			;b4ca   ; donde empieza cada decorado + DE
	ld e,(hl)			;b4cb   ; E, byte bajo de donde empieza cada decorado
	inc hl			;b4cc   ; HL al byte siguiente de donde empieza cada decorado
	ld d,(hl)			;b4cd   ; D, byte alto de donde empieza cada decorado
	ld iy,09b71h		;b4ce   ; el decorado
	add iy,de		;b4d2   ; IY + DE
	ld b,(iy+000h)		;b4d4   ; cuantas piezas lleva
	inc iy		;b4d7   ; IY al byte siguiente: fila de la pieza
monta_decorado_1:
	push bc			;b4d9   ; la fila
	ld h,000h		;b4da   ; H a cero, para multiplicar solo L
	ld l,(iy+001h)		;b4dc   ; fila de la pieza
	add hl,hl			;b4df   ; HL x 2, y quedan 4
	add hl,hl			;b4e0   ; x 32: fila de la pieza
	add hl,hl			;b4e1   ; x 32: fila de la pieza
	add hl,hl			;b4e2   ; x 32: fila de la pieza
	add hl,hl			;b4e3   ; x 32: fila de la pieza
	ld e,(iy+000h)		;b4e4   ; cuantas piezas, o la columna de la pieza
	ld d,000h		;b4e7   ; D a cero: solo cuenta E
	add hl,de			;b4e9   ; mas la columna
	ld de,0de69h		;b4ea   ; el mapa de losetas de la sala
	add hl,de			;b4ed   ; HL + el mapa de losetas de la sala
	ex de,hl			;b4ee   ; HL pasa a DE: el mapa de losetas de la sala
	ld l,(iy+002h)		;b4ef   ; que pieza
	ld h,(iy+003h)		;b4f2   ; que pieza, byte alto
	ld bc,0943fh		;b4f5   ; la pieza
	add hl,bc			;b4f8   ; HL + las piezas de los decorados
	ld b,(hl)			;b4f9   ; su ancho
	inc hl			;b4fa   ; HL al byte siguiente: y su alto
	ld c,(hl)			;b4fb   ; y su alto
	inc hl			;b4fc   ; HL al byte siguiente: una loseta
monta_decorado_2:
	push bc			;b4fd   ; las filas de la pieza
	push de			;b4fe   ; guarda DE: el bucle lo gasta
monta_decorado_3:
	ld a,(hl)			;b4ff   ; una loseta
	or a			;b500   ; las piezas de los decorados: es cero?
	jr z,monta_decorado_4		;b501   ; la 0 no tapa
	ld (de),a			;b503   ; la pone en el mapa
monta_decorado_4:
	inc hl			;b504   ; HL al byte siguiente, para la proxima
	inc de			;b505   ; DE al byte siguiente, para la proxima
	djnz monta_decorado_3		;b506   ; hasta el ancho de la pieza
	pop de			;b508   ; a la fila siguiente
	ld a,020h		;b509   ; 32: la fila siguiente
	add a,e			;b50b   ; en el mapa
	ld e,a			;b50c   ; DE, ya en la fila de abajo
	jr nc,monta_decorado_5		;b50d   ; no: adelante, a 0xB510: quedan filas en la pieza
	inc d			;b50f   ; el acarreo pasa a D
monta_decorado_5:
	pop bc			;b510   ; BC otra vez: quedan filas en la pieza
	dec c			;b511   ; quedan filas en la pieza?
	jr nz,monta_decorado_2		;b512   ; no: atras, a 0xB4FD: las filas de la pieza
	ld de,00004h		;b514   ; cuatro bytes por pieza
	add iy,de		;b517   ; IY, 4 mas: a lo que sigue
	pop bc			;b519   ; BC otra vez: la pieza siguiente
	djnz monta_decorado_1		;b51a   ; la pieza siguiente
	ret			;b51c   ; fin de monta_decorado
crea_gente:		; Crea a los enemigos de la sala
	ld a,(0e08dh)		;b51d   ; la sala
	ld iy,05d58h		;b520   ; la sala donde esta la base
	cp (iy+000h)		;b524   ; sala de la base
	jr nz,crea_gente_1		;b527   ; no: adelante, a 0xB530: la sala
	ld ix,0dc5dh		;b529   ; la ficha de la base
	call ficha_de_sala		;b52d   ; llena una ficha con los siete bytes de la sala
crea_gente_1:
	ld a,(0e08dh)		;b530   ; la sala
	sla a		;b533   ; la sala: x 2
	ld d,000h		;b535   ; D a cero: solo cuenta E
	ld e,a			;b537   ; la sala, a E
	ld iy,05c27h		;b538   ; las fichas de las 91 salas
	add iy,de		;b53c   ; IY + DE
	ld e,(iy+000h)		;b53e   ; la ficha de la sala, o cuantos hay
	ld d,(iy+001h)		;b541   ; byte alto
	ld (0e089h),de		;b544   ; guarda la ficha de la sala
	push de			;b548   ; DE pasa a IY
	pop iy		;b549   ; y ya esta en IY
	ld de,00004h		;b54b   ; 4: para sumarlo
	add iy,de		;b54e   ; IY, 4 mas: a lo que sigue
	ld a,(iy+000h)		;b550   ; cuantos son
	ld b,a			;b553   ; cuantos son, a B
	inc iy		;b554   ; IY al byte siguiente: mira el bit 7: marcas
	or a			;b556   ; cuantos son: es cero?
	jr z,crea_gente_5		;b557   ; si: adelante, a 0xB584: las rutinas propias de la sala
crea_gente_2:
	push bc			;b559   ; guarda BC mientras llama a ya_esta_ese_tipo y abre_hueco
	bit 7,(iy+000h)		;b55a   ; mira el bit 7: marcas
	call nz,ya_esta_ese_tipo		;b55e   ; acarreo si ya hay una ficha de ese tipo
	jr c,crea_gente_4		;b561   ; si: adelante, a 0xB57C: las rutinas propias de la sala
	bit 6,(iy+000h)		;b563   ; mira el bit 6: marcas
	jr z,crea_gente_3		;b567   ; si: adelante, a 0xB573: tipo
	ld a,(0dc3ch)		;b569   ; la ficha de la nave
	bit 0,a		;b56c   ; unida a la base?
	jr z,crea_gente_4		;b56e   ; si: adelante, a 0xB57C: las rutinas propias de la sala
	call abre_hueco		;b570   ; marca como suelo las cinco losetas de la trampilla
crea_gente_3:
	ld a,(iy+001h)		;b573   ; tipo
	call busca_hueco		;b576   ; IX, una ficha libre para el tipo A
	call nc,ficha_de_sala		;b579   ; llena una ficha con los siete bytes de la sala
crea_gente_4:
	ld de,00007h		;b57c   ; 7: para sumarlo
	add iy,de		;b57f   ; IY, 7 mas: a lo que sigue
	pop bc			;b581   ; BC otra vez: las rutinas propias de la sala
	djnz crea_gente_2		;b582   ; repite desde 0xB559, B vueltas: mira el bit 7: marcas
crea_gente_5:
	ld (0e08bh),iy		;b584   ; guarda las rutinas propias de la sala
	ret			;b588   ; fin de crea_gente
rutinas_sala:		; Ejecuta las rutinas propias de la sala
	ld iy,(0e08bh)		;b589   ; las rutinas propias de la sala
	ld a,(iy+000h)		;b58d   ; cuantas rutinas
	or a			;b590   ; cuantas rutinas: es cero?
	ret z			;b591   ; sale de rutinas_sala si es cero: cuantas rutinas
	ld b,a			;b592   ; una por una
	inc iy		;b593   ; IY al byte siguiente
rutinas_sala_1:
	push bc			;b595   ; guarda BC mientras llama a rutina_iy
	push iy		;b596   ; guarda IY mientras llama a rutina_iy
	call rutina_iy		;b598   ; salta a la que apunta IY
	pop iy		;b59b   ; IY otra vez, como en 0xB596
	inc iy		;b59d   ; IY al byte siguiente
	inc iy		;b59f   ; IY al byte siguiente
	pop bc			;b5a1   ; BC otra vez, como en 0xB595
	djnz rutinas_sala_1		;b5a2   ; repite desde 0xB595, B vueltas: salta a la que apunta IY
	ret			;b5a4   ; fin de rutinas_sala
rutina_iy:		; Salta a la que apunta IY
	ld l,(iy+000h)		;b5a5   ; cuantas rutinas, o su direccion
	ld h,(iy+001h)		;b5a8   ; byte alto
	jp (hl)			;b5ab   ; salta a donde diga HL
ficha_de_sala:		; Llena una ficha con los siete bytes de la sala
	push ix		;b5ac   ; guarda IX, que saldra en DE
	push ix		;b5ae   ; IX pasa a HL
	pop hl			;b5b0   ; y ya esta en HL
	pop de			;b5b1   ; DE, con lo que habia en IX
	inc de			;b5b2   ; DE al byte siguiente, para la proxima
	ld bc,00020h		;b5b3   ; 32 bytes
	ld (hl),000h		;b5b6   ; la ficha, a cero
	ldir		;b5b8   ; copia BC bytes de HL a DE
	ld a,(iy+001h)		;b5ba   ; tipo
	ld (ix+00bh),a		;b5bd   ; guarda tipo nuevo
	ld a,(iy+002h)		;b5c0   ; postura
	ld (ix+00ch),a		;b5c3   ; guarda postura nueva
	ld a,(iy+003h)		;b5c6   ; columna
	ld (ix+007h),a		;b5c9   ; guarda columna nueva
	ld a,(iy+004h)		;b5cc   ; linea
	ld (ix+008h),a		;b5cf   ; guarda linea nueva
	ld a,(iy+005h)		;b5d2   ; su guion
	ld (ix+01dh),a		;b5d5   ; guarda su guion
	ld a,(iy+006h)		;b5d8   ; su guion, byte alto
	ld (ix+01eh),a		;b5db   ; guarda su guion, byte alto
	or a			;b5de   ; su guion, byte alto: es cero?
	ld a,(ix+01dh)		;b5df   ; su guion
	adc a,007h		;b5e2   ; su guion + 7, con el acarreo
	ld (ix+01fh),a		;b5e4   ; guarda por donde va su recorrido
	ld a,(ix+01eh)		;b5e7   ; su guion, byte alto
	adc a,000h		;b5ea   ; su guion, byte alto + 0, con el acarreo
	ld (ix+020h),a		;b5ec   ; guarda su recorrido, byte alto
	set 6,(ix+000h)		;b5ef   ; pone la marca: recien puesta
	set 7,(ix+000h)		;b5f3   ; pone la marca: viva
	ret			;b5f7   ; fin de ficha_de_sala
sale_por_la_derecha:		; Si la nave pasa del borde, entra en la sala de la derecha
	ld ix,0dc3ch		;b5f8   ; la ficha de la nave
	ld a,(ix+001h)		;b5fc   ; columna
	bit 0,(ix+000h)		;b5ff   ; nave y base unidas?
	jr nz,sale_por_la_derecha_1		;b603   ; no: adelante, a 0xB607: la ficha de la sala
	sub 002h		;b605   ; columna - 2
sale_por_la_derecha_1:
	cp 036h		;b607   ; columna: 0x36?
	ret c			;b609   ; sale de sale_por_la_derecha si es menor
	ld ix,(0e089h)		;b60a   ; la ficha de la sala
	ld a,(ix+001h)		;b60e   ; la sala de la derecha
	or a			;b611   ; la sala de la derecha: es cero?
	jp z,no_se_mueve_en_x		;b612   ; si: la nave y la base se quedan en su columna
	call pasa_por_la_derecha		;b615   ; Z si la base estorba en la salida de la derecha
	jp z,no_se_mueve_en_x		;b618   ; si: la nave y la base se quedan en su columna
	ld a,(ix+001h)		;b61b   ; la sala de la derecha
	ld (0e08dh),a		;b61e   ; guarda la sala
	call borra_sala		;b621   ; quita todas las fichas y los disparos, menos la nave
	ld ix,0dc3ch		;b624   ; la ficha de la nave
	ld a,002h		;b628   ; 2, para columna nueva
	ld (ix+007h),a		;b62a   ; guarda columna nueva
	bit 0,(ix+000h)		;b62d   ; nave y base unidas?
	jr z,sale_por_la_derecha_2		;b631   ; si: adelante, a 0xB63D: quita la marca: la base esta en esta sala
	ld a,001h		;b633   ; 1, para columna nueva de la base
	ld (ix+028h),a		;b635   ; guarda columna nueva de la base
	call apunta_base		;b638   ; guarda la sala y el sitio de la base
	jr sale_por_la_derecha_3		;b63b   ; adelante, a 0xB641: las diez fichas de los demas, a cero
sale_por_la_derecha_2:
	res 7,(ix+021h)		;b63d   ; quita la marca: la base esta en esta sala
sale_por_la_derecha_3:
	call borra_enemigos		;b641   ; las diez fichas de los demas, a cero
	call monta_decorado		;b644   ; monta el decorado de la sala con sus piezas
	call crea_gente		;b647   ; crea a los enemigos de la sala
	call pinta_cambios		;b64a   ; pinta las losetas que han cambiado
	or a			;b64d   ; sin acarreo; Z si A es cero
	ret			;b64e   ; fin de sale_por_la_derecha
sale_por_la_izquierda:		; Si la nave llega al borde, entra en la sala de la izquierda
	ld ix,0dc3ch		;b64f   ; la ficha de la nave
	ld a,(ix+001h)		;b653   ; columna
	cp 001h		;b656   ; columna: 1?
	ret nz			;b658   ; sale de sale_por_la_izquierda si no es igual (columna)
	ld ix,(0e089h)		;b659   ; la ficha de la sala
	ld a,(ix+003h)		;b65d   ; la sala de la izquierda
	or a			;b660   ; la sala de la izquierda: es cero?
	jp z,no_se_mueve_en_x		;b661   ; si: la nave y la base se quedan en su columna
	call pasa_por_la_izquierda		;b664   ; Z si la base estorba en la salida de la izquierda
	jp z,no_se_mueve_en_x		;b667   ; si: la nave y la base se quedan en su columna
	ld a,(ix+003h)		;b66a   ; la sala de la izquierda
	ld (0e08dh),a		;b66d   ; guarda la sala
	call borra_sala		;b670   ; quita todas las fichas y los disparos, menos la nave
	ld ix,0dc3ch		;b673   ; la ficha de la nave
	ld a,034h		;b677   ; 0x34, para columna nueva
	ld (ix+007h),a		;b679   ; guarda columna nueva
	inc a			;b67c   ; 0x34, para columna nueva + 1
	ld (ix+001h),a		;b67d   ; guarda columna
	bit 0,(ix+000h)		;b680   ; nave y base unidas?
	jr z,sale_por_la_derecha_2		;b684   ; si: atras, a 0xB63D: quita la marca: la base esta en esta sala
	ld a,033h		;b686   ; 0x33, para columna nueva de la base
	ld (ix+028h),a		;b688   ; guarda columna nueva de la base
	inc a			;b68b   ; 0x33, para columna nueva de la base + 1
	ld (ix+022h),a		;b68c   ; guarda columna de la base
	call apunta_base		;b68f   ; guarda la sala y el sitio de la base
	jr sale_por_la_derecha_3		;b692   ; atras, a 0xB641: las diez fichas de los demas, a cero
sale_por_arriba:		; Entra en la sala de arriba, y un nivel mas
	ld ix,0dc3ch		;b694   ; la ficha de la nave
	ld a,(ix+008h)		;b698   ; linea nueva
	or a			;b69b   ; linea nueva: es cero?
	ret nz			;b69c   ; sale de sale_por_arriba si no es cero: linea nueva
	ld ix,(0e089h)		;b69d   ; la ficha de la sala
	ld a,(ix+000h)		;b6a1   ; la sala de arriba
	or a			;b6a4   ; la sala de arriba: es cero?
	jp z,no_se_mueve_en_y		;b6a5   ; si: la nave y la base se quedan en su linea
	ld (0e08dh),a		;b6a8   ; guarda la sala
	call borra_sala		;b6ab   ; quita todas las fichas y los disparos, menos la nave
	ld ix,0dc3ch		;b6ae   ; la ficha de la nave
	ld a,072h		;b6b2   ; 0x72, para linea nueva
	ld (ix+008h),a		;b6b4   ; guarda linea nueva
	inc a			;b6b7   ; 0x72, para linea nueva + 1
	ld (ix+002h),a		;b6b8   ; guarda linea
	ld hl,05d51h		;b6bb   ; las unidades del nivel
	ld a,(hl)			;b6be   ; lee las unidades del nivel
	cp 039h		;b6bf   ; las unidades del nivel: 0x39?
	jr z,sale_por_arriba_1		;b6c1   ; si: adelante, a 0xB6C7
	inc (hl)			;b6c3   ; las unidades del nivel + 1
	jp sale_por_la_derecha_2		;b6c4   ; atras, a 0xB63D: quita la marca: la base esta en esta sala
sale_por_arriba_1:
	ld a,030h		;b6c7   ; 0x30, para guardarloa en las unidades del nivel
	ld (hl),a			;b6c9   ; lo guarda en las unidades del nivel
	dec hl			;b6ca   ; HL, al byte de antes de las unidades del nivel
	inc (hl)			;b6cb   ; las unidades del nivel + 1
	jp sale_por_la_derecha_2		;b6cc   ; atras, a 0xB63D: quita la marca: la base esta en esta sala
sale_por_abajo:		; Entra en la sala de abajo, y un nivel menos
	ld ix,0dc3ch		;b6cf   ; la ficha de la nave
	ld a,(ix+002h)		;b6d3   ; linea
	cp 074h		;b6d6   ; linea: 0x74?
	ret nz			;b6d8   ; sale de sale_por_abajo si no es igual (linea)
	ld ix,(0e089h)		;b6d9   ; la ficha de la sala
	ld a,(ix+002h)		;b6dd   ; la sala de abajo
	or a			;b6e0   ; la sala de abajo: es cero?
	ret z			;b6e1   ; sale de sale_por_abajo si es cero: la sala de abajo
	ld (0e08dh),a		;b6e2   ; guarda la sala
	call borra_sala		;b6e5   ; quita todas las fichas y los disparos, menos la nave
	ld ix,0dc3ch		;b6e8   ; la ficha de la nave
	ld a,002h		;b6ec   ; 2, para linea nueva
	ld (ix+008h),a		;b6ee   ; guarda linea nueva
	xor a			;b6f1   ; A a cero, para linea
	ld (ix+002h),a		;b6f2   ; guarda linea
	ld hl,05d51h		;b6f5   ; las unidades del nivel
	ld a,(hl)			;b6f8   ; lee las unidades del nivel
	cp 030h		;b6f9   ; las unidades del nivel: 0x30?
	jr z,sale_por_abajo_1		;b6fb   ; si: adelante, a 0xB701
	dec (hl)			;b6fd   ; las unidades del nivel - 1
	jp sale_por_la_derecha_2		;b6fe   ; atras, a 0xB63D: quita la marca: la base esta en esta sala
sale_por_abajo_1:
	ld a,039h		;b701   ; 0x39, para guardarloa en las unidades del nivel
	ld (hl),a			;b703   ; lo guarda en las unidades del nivel
	dec hl			;b704   ; HL, al byte de antes de las unidades del nivel
	dec (hl)			;b705   ; las unidades del nivel - 1
	jp sale_por_la_derecha_2		;b706   ; atras, a 0xB63D: quita la marca: la base esta en esta sala
borra_enemigos:		; Las diez fichas de los demas, a cero
	ld hl,0dc7eh		;b709   ; las fichas de los enemigos
	ld de,0dc7fh		;b70c   ; las fichas de los enemigos, una despues
	ld (hl),000h		;b70f   ; 0, en las fichas de los enemigos
	ld bc,00149h		;b711   ; 329 bytes
	ldir		;b714   ; copia las fichas de los enemigos en: las fichas de los enemigos
	ret			;b716   ; fin de borra_enemigos
ya_esta_ese_tipo:		; Acarreo si ya hay una ficha de ese tipo
	push ix		;b717   ; guarda IX: el bucle lo gasta
	push de			;b719   ; guarda DE: el bucle lo gasta
	push bc			;b71a   ; guarda BC: el bucle lo gasta
	ld b,00ch		;b71b   ; 12 vueltas
	ld de,00021h		;b71d   ; 33 bytes por ficha
	ld ix,0dc3ch		;b720   ; la ficha de la nave
	ld a,(iy+001h)		;b724   ; tipo
ya_esta_ese_tipo_1:
	bit 7,(ix+000h)		;b727   ; viva?
	jr z,ya_esta_ese_tipo_2		;b72b   ; si: adelante, a 0xB732
	cp (ix+00bh)		;b72d   ; tipo nuevo
	jr z,ya_esta_ese_tipo_4		;b730   ; si: adelante, a 0xB73C
ya_esta_ese_tipo_2:
	add ix,de		;b732   ; IX + DE
	djnz ya_esta_ese_tipo_1		;b734   ; repite desde 0xB727, 12 vueltas: viva
	or a			;b736   ; tipo: es cero?
ya_esta_ese_tipo_3:
	pop bc			;b737   ; BC otra vez, como en 0xB71A
	pop de			;b738   ; DE otra vez, como en 0xB719
	pop ix		;b739   ; IX otra vez, como en 0xB717
	ret			;b73b   ; fin de ya_esta_ese_tipo
ya_esta_ese_tipo_4:
	scf			;b73c   ; acarreo: ya_esta_ese_tipo dice que no
	jr ya_esta_ese_tipo_3		;b73d   ; atras, a 0xB737
pasa_por_la_izquierda:		; Z si la base estorba en la salida de la izquierda
	ld hl,05d58h		;b73f   ; la sala donde esta la base
	cp (hl)			;b742   ; A, contra la sala donde esta la base
	ret nz			;b743   ; sale de pasa_por_la_izquierda si no es igual
	push ix		;b744   ; guarda IX: hace falta para otra cosa (la ficha de la nave)
	ld ix,0dc3ch		;b746   ; la ficha de la nave
	ld a,(ix+002h)		;b74a   ; linea
	cp 05ah		;b74d   ; linea: 0x5A?
	jr c,pasa_por_la_izquierda_1		;b74f   ; si: adelante, a 0xB761: A = 1: se puede pasar
	ld ix,05d58h		;b751   ; la sala donde esta la base
	ld a,(ix+003h)		;b755   ; columna de la base
	cp 038h		;b758   ; columna de la base: 0x38?
	jr c,pasa_por_la_izquierda_1		;b75a   ; si: adelante, a 0xB761: A = 1: se puede pasar
	xor a			;b75c   ; A a cero, y sin acarreo
	or a			;b75d   ; sin acarreo
	pop ix		;b75e   ; IX otra vez, como en 0xB744
	ret			;b760   ; fin de pasa_por_la_izquierda
pasa_por_la_izquierda_1:
	ld a,001h		;b761   ; A = 1: se puede pasar
	or a			;b763   ; A = 1: se puede pasar: es cero?
	pop ix		;b764   ; saca IX, que se guardo antes de llegar aqui
	ret			;b766   ; fin de pasa_por_la_izquierda
pasa_por_la_derecha:		; Z si la base estorba en la salida de la derecha
	ld hl,05d58h		;b767   ; la sala donde esta la base
	cp (hl)			;b76a   ; A, contra la sala donde esta la base
	ret nz			;b76b   ; sale de pasa_por_la_derecha si no es igual
	push ix		;b76c   ; guarda IX: hace falta para otra cosa (la ficha de la nave)
	ld ix,0dc3ch		;b76e   ; la ficha de la nave
	ld a,(ix+002h)		;b772   ; linea
	cp 05ah		;b775   ; linea: 0x5A?
	jr c,pasa_por_la_izquierda_1		;b777   ; si: atras, a 0xB761: A = 1: se puede pasar
	ld ix,05d58h		;b779   ; la sala donde esta la base
	ld a,(ix+003h)		;b77d   ; columna de la base
	cp 00fh		;b780   ; columna de la base: 0x0F?
	jr nc,pasa_por_la_izquierda_1		;b782   ; no: atras, a 0xB761: A = 1: se puede pasar
	xor a			;b784   ; A a cero, y sin acarreo
	or a			;b785   ; sin acarreo
	pop ix		;b786   ; IX otra vez, como en 0xB76C
	ret			;b788   ; fin de pasa_por_la_derecha
mueve_enemigos:		; Los diez enemigos, uno a uno
	ld ix,0dc7eh		;b789   ; las fichas de los enemigos
	ld de,00021h		;b78d   ; 33 bytes por ficha; se repite mas abajo
	ld b,00ah		;b790   ; 10 vueltas
mueve_enemigos_1:
	bit 7,(ix+000h)		;b792   ; viva?
	jr z,mueve_enemigos_2		;b796   ; si: adelante, a 0xB7A1
	push ix		;b798   ; guarda IX mientras llama a mueve_enemigo
	push bc			;b79a   ; guarda BC mientras llama a mueve_enemigo
	call mueve_enemigo		;b79b   ; anima al enemigo y llama a la rutina de su guion
	pop bc			;b79e   ; BC otra vez, como en 0xB79A
	pop ix		;b79f   ; IX otra vez, como en 0xB798
mueve_enemigos_2:
	ld de,00021h		;b7a1   ; 33: para sumarlo
	add ix,de		;b7a4   ; IX, 33 mas: a lo que sigue
	djnz mueve_enemigos_1		;b7a6   ; repite desde 0xB792, 10 vueltas: viva
	ret			;b7a8   ; fin de mueve_enemigos
g_recorrido:		; Sigue su recorrido, tramo a tramo
	ld l,(ix+01fh)		;b7a9   ; por donde va su recorrido
	ld h,(ix+020h)		;b7ac   ; su recorrido, byte alto
	ld a,(ix+018h)		;b7af   ; lo que queda de este tramo
	or a			;b7b2   ; lo que queda de este tramo: es cero?
	jr z,g_recorrido_1		;b7b3   ; si: adelante, a 0xB7BB: lo que queda de este tramo
	dec (ix+018h)		;b7b5   ; lo que queda de este tramo, uno menos
	jp avanza		;b7b8   ; suma las dos velocidades a la posicion
g_recorrido_1:
	ld a,(hl)			;b7bb   ; lee el byte que toca
	or a			;b7bc   ; A es cero?
	jr z,g_recorrido_2		;b7bd   ; si: adelante, a 0xB7D6: su guion
	ld (ix+018h),a		;b7bf   ; guarda lo que queda de este tramo
	inc hl			;b7c2   ; HL al byte siguiente, que es el que toca
	ld a,(hl)			;b7c3   ; lee el byte que toca: velocidad en X
	ld (ix+01ah),a		;b7c4   ; guarda velocidad en X
	inc hl			;b7c7   ; HL al byte siguiente, que es el que toca
	ld a,(hl)			;b7c8   ; lee el byte que toca: velocidad en Y
	ld (ix+01bh),a		;b7c9   ; guarda velocidad en Y
	inc hl			;b7cc   ; HL al byte siguiente, para la proxima
	ld (ix+01fh),l		;b7cd   ; guarda por donde va su recorrido
	ld (ix+020h),h		;b7d0   ; guarda su recorrido, byte alto
	jp avanza		;b7d3   ; suma las dos velocidades a la posicion
g_recorrido_2:
	ld a,(ix+01dh)		;b7d6   ; su guion
	or a			;b7d9   ; su guion: es cero?
	adc a,007h		;b7da   ; su guion + 7, con el acarreo
	ld (ix+01fh),a		;b7dc   ; guarda por donde va su recorrido
	ld a,(ix+01eh)		;b7df   ; su guion, byte alto
	adc a,000h		;b7e2   ; su guion, byte alto + 0, con el acarreo
	ld (ix+020h),a		;b7e4   ; guarda su recorrido, byte alto
	ret			;b7e7   ; fin de g_recorrido
g_al_azar:		; Anda al azar y se vuelve al chocar
	ld a,(ix+018h)		;b7e8   ; lo que queda de este tramo
	or a			;b7eb   ; lo que queda de este tramo: es cero?
	jr z,g_al_azar_1		;b7ec   ; si: adelante, a 0xB7F5: un numero al azar en A
	dec (ix+018h)		;b7ee   ; lo que queda de este tramo, uno menos
	call avanza_si_puede		;b7f1   ; avanza
	ret z			;b7f4   ; sale de g_al_azar si avanza_si_puede vuelve con Z
g_al_azar_1:
	call azar		;b7f5   ; un numero al azar en A
	and 01fh		;b7f8   ; numero al azar: solo los bits de 0x1F
	cp 00fh		;b7fa   ; numero al azar: 0x0F?
	jr nc,g_al_azar_2		;b7fc   ; no: adelante, a 0xB800: lo que queda de este tramo
	ld a,00fh		;b7fe   ; 0x0F, para lo que queda de este tramo
g_al_azar_2:
	ld (ix+018h),a		;b800   ; guarda lo que queda de este tramo
	call azar		;b803   ; un numero al azar en A
	and 003h		;b806   ; numero al azar: solo los bits de 3
	cp 002h		;b808   ; numero al azar: 2?
	jr nc,g_al_azar_3		;b80a   ; no: adelante, a 0xB811: velocidad en X
	ld (ix+01ah),a		;b80c   ; guarda velocidad en X
	jr g_al_azar_4		;b80f   ; adelante, a 0xB816: un numero al azar en A
g_al_azar_3:
	ld a,0ffh		;b811   ; 0xFF, para velocidad en X
	ld (ix+01ah),a		;b813   ; guarda velocidad en X
g_al_azar_4:
	call azar		;b816   ; un numero al azar en A
	and 003h		;b819   ; numero al azar: solo los bits de 3
	cp 002h		;b81b   ; numero al azar: 2?
	jr nc,g_al_azar_5		;b81d   ; no: adelante, a 0xB825: velocidad en Y
	sla a		;b81f   ; numero al azar: x 2
	ld (ix+01bh),a		;b821   ; guarda velocidad en Y
	ret			;b824   ; fin de g_al_azar
g_al_azar_5:
	ld a,0feh		;b825   ; 0xFE, para velocidad en Y
	ld (ix+01bh),a		;b827   ; guarda velocidad en Y
	call avanza_si_puede		;b82a   ; avanza
	ret z			;b82d   ; sale de g_al_azar si avanza_si_puede vuelve con Z
	jr g_al_azar_1		;b82e   ; atras, a 0xB7F5: un numero al azar en A
avanza_si_puede:		; Avanza; si choca, se queda; Z si ha avanzado
	call avanza		;b830   ; suma las dos velocidades a la posicion
	call ha_chocado		;b833   ; Z si no toca nada
	ret z			;b836   ; sale de avanza_si_puede si ha_chocado vuelve con Z
	call vuelve_atras		;b837   ; la posicion nueva vuelve a ser la anterior
	ld a,001h		;b83a   ; A = 1: no ha podido
	or a			;b83c   ; sin acarreo; Z si A es cero
	ret			;b83d   ; fin de avanza_si_puede
ha_chocado:		; Z si no toca nada: ni ficha, ni borde, ni pared
	call choca_entre_ellos		;b83e   ; acarreo si el enemigo toca a otro
	jr nc,ha_chocado_1		;b841   ; no: adelante, a 0xB863: A = 1: choca
	ld l,(ix+007h)		;b843   ; columna nueva
	ld h,(ix+008h)		;b846   ; linea nueva
	dec h			;b849   ; linea nueva - 1
	call dir_mapa		;b84a   ; HL, la loseta donde caen los puntos H y L
	ld a,(0e08eh)		;b84d   ; columna de la loseta
	cp 000h		;b850   ; columna de la loseta: 0?
	jr z,ha_chocado_1		;b852   ; si: adelante, a 0xB863: A = 1: choca
	cp 01dh		;b854   ; columna de la loseta: 0x1D?
	jr z,ha_chocado_1		;b856   ; si: adelante, a 0xB863: A = 1: choca
	ld a,(0e08fh)		;b858   ; fila de la loseta
	cp 000h		;b85b   ; fila de la loseta: 0?
	jr z,ha_chocado_1		;b85d   ; si: adelante, a 0xB863: A = 1: choca
	cp 00dh		;b85f   ; fila de la loseta: 0x0D?
	jr nz,ha_chocado_2		;b861   ; no: adelante, a 0xB867: ancho, en columnas dobles
ha_chocado_1:
	ld a,001h		;b863   ; A = 1: choca
	or a			;b865   ; sin acarreo; Z si A es cero
	ret			;b866   ; fin de ha_chocado
ha_chocado_2:
	ld e,(ix+011h)		;b867   ; ancho, en columnas dobles
	ld a,(ix+012h)		;b86a   ; alto, en lineas
	rr a		;b86d   ; alto, en lineas: a la derecha, con el acarreo
	rr a		;b86f   ; alto, en lineas: a la derecha, con el acarreo
	rr a		;b871   ; alto, en lineas: a la derecha, con el acarreo
	and 01fh		;b873   ; alto, en lineas: solo los bits de 0x1F
	ld d,a			;b875   ; alto, en lineas, a D
	inc d			;b876   ; alto, en lineas + 1
	inc d			;b877   ; alto, en lineas + 1
	ld a,e			;b878   ; ancho, en columnas dobles, a A
	and 07fh		;b879   ; ancho, en columnas dobles: solo los bits de 0x7F
	ld e,a			;b87b   ; ancho, en columnas dobles, a E
	inc e			;b87c   ; ancho, en columnas dobles + 1
ha_chocado_3:
	push de			;b87d   ; guarda DE: hace falta para otra cosa
	push hl			;b87e   ; guarda HL: hace falta para otra cosa
ha_chocado_4:
	ld a,(hl)			;b87f   ; lee el byte que toca
	or a			;b880   ; la loseta del mapa: es cero?
	jr nz,ha_chocado_5		;b881   ; no: adelante, a 0xB895: A = 1: hay pared
	inc hl			;b883   ; HL al byte siguiente, para la proxima
	dec e			;b884   ; ancho, en columnas dobles - 1
	ld a,e			;b885   ; ancho, en columnas dobles, a A
	or a			;b886   ; ancho, en columnas dobles: es cero?
	jr nz,ha_chocado_4		;b887   ; no: atras, a 0xB87F
	pop hl			;b889   ; HL otra vez: una fila menos
	ld de,00020h		;b88a   ; 32: una fila del mapa mas abajo
	add hl,de			;b88d   ; HL + 32: una fila del mapa mas abajo
	pop de			;b88e   ; DE otra vez: una fila menos
	dec d			;b88f   ; una fila menos
	ld a,d			;b890   ; las que quedan
	or a			;b891   ; A es cero?
	jr nz,ha_chocado_3		;b892   ; no: atras, a 0xB87D
	ret			;b894   ; fin de ha_chocado
ha_chocado_5:
	pop hl			;b895   ; saca HL, que se guardo antes de llegar aqui
	pop de			;b896   ; saca DE, que se guardo antes de llegar aqui
	ld a,001h		;b897   ; A = 1: hay pared
	or a			;b899   ; sin acarreo; Z si A es cero
	ret			;b89a   ; fin de ha_chocado
vuelve_atras:		; La posicion nueva vuelve a ser la anterior
	ld a,(ix+001h)		;b89b   ; columna
	ld (ix+007h),a		;b89e   ; guarda columna nueva
	ld a,(ix+002h)		;b8a1   ; linea
	ld (ix+008h),a		;b8a4   ; guarda linea nueva
	ret			;b8a7   ; fin de vuelve_atras

; ----------------------------------------------------------------------
; DATOS restos_atras: Codigo que nadie llama: deshace el movimiento, el tipo y
;   la postura
;   0xb8a8..0xb8c1  (25 bytes)
DATA_restos_atras:
	defb 0ddh,07eh,001h,0ddh,077h,007h,0ddh,07eh,002h,0ddh,077h,008h,0ddh,07eh,006h,0ddh	; b8a8  .~..w..~..w..~..
	defb 077h,00ch,0ddh,07eh,005h,0ddh,077h,00bh,0c9h	; b8b8  w..~..w..

; ======================================================================
; CODIGO 0xb8c1..0xba11  (336 bytes)
; ======================================================================


g_se_acaba:		; Acaba de reventar: desaparece
	ld a,(ix+00ch)		;b8c1   ; postura nueva
	or a			;b8c4   ; postura nueva: es cero?
	ret nz			;b8c5   ; sale de g_se_acaba si no es cero: postura nueva
	set 4,(ix+000h)		;b8c6   ; pone la marca: para borrar
	ret			;b8ca   ; fin de g_se_acaba
g_persigue:		; Va hacia la nave; si choca, un rato al azar
	ld a,(ix+018h)		;b8cb   ; lo que queda de este tramo
	or a			;b8ce   ; lo que queda de este tramo: es cero?
	jr z,g_persigue_1		;b8cf   ; si: adelante, a 0xB8D8: quita la marca: no ha podido en X
	dec (ix+018h)		;b8d1   ; lo que queda de este tramo, uno menos
	call avanza_si_puede		;b8d4   ; avanza
	ret z			;b8d7   ; sale de g_persigue si avanza_si_puede vuelve con Z
g_persigue_1:
	push iy		;b8d8   ; guarda IY mientras llama a ha_chocado
	res 7,(ix+017h)		;b8da   ; quita la marca: no ha podido en X
	ld iy,0dc3ch		;b8de   ; la ficha de la nave
	ld a,(ix+001h)		;b8e2   ; columna
	cp (iy+001h)		;b8e5   ; columna
	jr c,g_persigue_2		;b8e8   ; si: adelante, a 0xB8F2: velocidad en X: 1
	jr z,g_persigue_4		;b8ea   ; si: adelante, a 0xB90E: linea
	ld (ix+01ah),0ffh		;b8ec   ; velocidad en X: 0xFF
	jr g_persigue_3		;b8f0   ; adelante, a 0xB8F6: columna
g_persigue_2:
	ld (ix+01ah),001h		;b8f2   ; velocidad en X: 1
g_persigue_3:
	ld a,(ix+001h)		;b8f6   ; columna
	add a,(ix+01ah)		;b8f9   ; velocidad en X
	ld (ix+007h),a		;b8fc   ; guarda columna nueva
	call ha_chocado		;b8ff   ; Z si no toca nada
	jr z,g_persigue_4		;b902   ; si: adelante, a 0xB90E: linea
	ld a,(ix+001h)		;b904   ; columna
	ld (ix+007h),a		;b907   ; guarda columna nueva
	set 7,(ix+017h)		;b90a   ; pone la marca: no ha podido en X
g_persigue_4:
	ld a,(ix+002h)		;b90e   ; linea
	cp (iy+002h)		;b911   ; linea
	jr c,g_persigue_5		;b914   ; si: adelante, a 0xB91E: velocidad en Y: 2
	jr z,g_persigue_8		;b916   ; si: adelante, a 0xB93F
	ld (ix+01bh),0feh		;b918   ; velocidad en Y: 0xFE
	jr g_persigue_6		;b91c   ; adelante, a 0xB922: linea
g_persigue_5:
	ld (ix+01bh),002h		;b91e   ; velocidad en Y: 2
g_persigue_6:
	ld a,(ix+002h)		;b922   ; linea
	add a,(ix+01bh)		;b925   ; velocidad en Y
	ld (ix+008h),a		;b928   ; guarda linea nueva
	call ha_chocado		;b92b   ; Z si no toca nada
	pop iy		;b92e   ; IY otra vez: linea
	ret z			;b930   ; sale de g_persigue si es cero: Z si no toca nada
	ld a,(ix+002h)		;b931   ; linea
	ld (ix+008h),a		;b934   ; guarda linea nueva
g_persigue_7:
	bit 7,(ix+017h)		;b937   ; no ha podido en X?
	ret z			;b93b   ; no: sale de g_persigue
	jp g_al_azar_1		;b93c   ; atras, a 0xB7F5: un numero al azar en A
g_persigue_8:
	pop iy		;b93f   ; saca IY, que se guardo antes de llegar aqui
	jr g_persigue_7		;b941   ; atras, a 0xB937: no ha podido en X
g_quieto:		; No se mueve
	ret			;b943   ; quieto: solo cambia de postura
g_suelta_bola:		; Al llegar a su ultima postura suelta algo que cae
	call ya_hay_bola		;b944   ; acarreo si ya hay una cayendo
	ret c			;b947   ; sale de g_suelta_bola si ya_hay_bola vuelve con C
	ld a,(ix+006h)		;b948   ; postura
	cp 005h		;b94b   ; postura: 5?
	ret nz			;b94d   ; sale de g_suelta_bola si no es igual (postura)
	cp (ix+00ch)		;b94e   ; postura nueva
	ret z			;b951   ; sale de g_suelta_bola si es igual (postura nueva)
	push iy		;b952   ; guarda IY mientras llama a pon_efecto y busca_hueco
	push ix		;b954   ; guarda IX mientras llama a pon_efecto y busca_hueco
	ld hl,0d75eh		;b956   ; el efecto de soltar la bola
	call pon_efecto		;b959   ; efecto en el canal que este libre
	ld a,(ix+012h)		;b95c   ; alto, en lineas
	add a,(ix+002h)		;b95f   ; linea
	ld c,(ix+001h)		;b962   ; columna
	ld b,a			;b965   ; alto, en lineas, a B
	inc b			;b966   ; alto, en lineas + 1
	push bc			;b967   ; guarda BC mientras llama a busca_hueco
	ld a,022h		;b968   ; tipo: la bola
	call busca_hueco		;b96a   ; IX, una ficha libre para el tipo A
	pop bc			;b96d   ; BC otra vez: la bola que cae, recien soltada
	jr c,g_suelta_bola_1		;b96e   ; si: adelante, a 0xB988
	ld iy,0678dh		;b970   ; la bola que cae, recien soltada
	push bc			;b974   ; guarda BC mientras llama a ficha_de_sala
	call ficha_de_sala		;b975   ; llena una ficha con los siete bytes de la sala
	pop bc			;b978   ; BC otra vez: columna nueva
	ld (ix+007h),c		;b979   ; guarda columna nueva
	ld (ix+008h),b		;b97c   ; guarda linea nueva
	call choca_entre_ellos		;b97f   ; acarreo si el enemigo toca a otro
	jr c,g_suelta_bola_1		;b982   ; si: adelante, a 0xB988
	xor a			;b984   ; A a cero, para estado
	ld (ix+000h),a		;b985   ; guarda estado
g_suelta_bola_1:
	pop ix		;b988   ; IX otra vez, como en 0xB954
	pop iy		;b98a   ; IY otra vez, como en 0xB952
	ret			;b98c   ; fin de g_suelta_bola
ya_hay_bola:		; Acarreo si ya hay una cayendo
	push ix		;b98d   ; guarda IX: el bucle lo gasta
	ld ix,0dc3ch		;b98f   ; la ficha de la nave
	ld de,00021h		;b993   ; 33 bytes por ficha
	ld b,00ch		;b996   ; 12 vueltas
ya_hay_bola_1:
	bit 7,(ix+000h)		;b998   ; viva?
	jr z,ya_hay_bola_2		;b99c   ; si: adelante, a 0xB9A8
	ld a,(ix+00bh)		;b99e   ; tipo nuevo
	cp 022h		;b9a1   ; tipo nuevo: la bola?
	jr nz,ya_hay_bola_2		;b9a3   ; no: adelante, a 0xB9A8
	scf			;b9a5   ; acarreo: ya_hay_bola dice que no
	jr ya_hay_bola_3		;b9a6   ; adelante, a 0xB9AD
ya_hay_bola_2:
	add ix,de		;b9a8   ; IX + DE
	djnz ya_hay_bola_1		;b9aa   ; repite desde 0xB998, 12 vueltas: viva
	or a			;b9ac   ; sin acarreo
ya_hay_bola_3:
	pop ix		;b9ad   ; IX otra vez, como en 0xB98D
	ret			;b9af   ; fin de ya_hay_bola
g_misil:		; Viene de la derecha, a la altura de la nave
	ld l,(ix+01fh)		;b9b0   ; por donde va su recorrido
	ld h,(ix+020h)		;b9b3   ; su recorrido, byte alto
	ld a,(ix+007h)		;b9b6   ; columna nueva
	or a			;b9b9   ; columna nueva: es cero?
	jr z,g_misil_2		;b9ba   ; si: adelante, a 0xB9E2: borra la ficha de la pantalla sin quitarla
	ld a,(0dc43h)		;b9bc   ; la columna nueva de la nave
	cp (ix+007h)		;b9bf   ; columna nueva
	jr nc,g_misil_1		;b9c2   ; no: adelante, a 0xB9D7: velocidad en X:
	ld a,(0dc44h)		;b9c4   ; la linea nueva de la nave
	cp (ix+008h)		;b9c7   ; linea nueva
	jr nc,g_misil_1		;b9ca   ; no: adelante, a 0xB9D7: velocidad en X:
	ld (ix+01ah),0ffh		;b9cc   ; velocidad en X: 0xFF
	ld (ix+01bh),0ffh		;b9d0   ; velocidad en Y: 0xFF
	jp avanza		;b9d4   ; suma las dos velocidades a la posicion
g_misil_1:
	ld (ix+01ah),0ffh		;b9d7   ; velocidad en X: 0xFF
	ld (ix+01bh),000h		;b9db   ; velocidad en Y, a cero
	jp avanza		;b9df   ; suma las dos velocidades a la posicion
g_misil_2:
	push hl			;b9e2   ; guarda HL mientras llama a repinta_ficha
	call repinta_ficha		;b9e3   ; borra la ficha de la pantalla sin quitarla
	ld a,(0dc44h)		;b9e6   ; la linea nueva de la nave
	pop hl			;b9e9   ; HL otra vez: un numero al azar en A
	and 07fh		;b9ea   ; la linea nueva de la nave: solo los bits de 0x7F
	cp (hl)			;b9ec   ; la linea nueva de la nave, contra .
	jr c,g_misil_3		;b9ed   ; si: adelante, a 0xB9F8: linea nueva
	call azar		;b9ef   ; un numero al azar en A
	and 07fh		;b9f2   ; numero al azar: solo los bits de 0x7F
	cp (hl)			;b9f4   ; numero al azar, contra .
	jr c,g_misil_3		;b9f5   ; si: adelante, a 0xB9F8: linea nueva
	ld a,(hl)			;b9f7   ; lee el byte que toca: linea nueva
g_misil_3:
	ld (ix+008h),a		;b9f8   ; guarda linea nueva
	ld (ix+007h),048h		;b9fb   ; columna nueva: 0x48
	and 001h		;b9ff   ; A: solo los bits de 1
	ld e,a			;ba01   ; 0 o 1: uno de los dos misiles
	ld d,000h		;ba02   ; D a cero: solo cuenta E
	ld hl,0ba11h		;ba04   ; los dos misiles
	add hl,de			;ba07   ; los dos misiles + DE
	ld a,(hl)			;ba08   ; lee los dos misiles
	ld (ix+00bh),a		;ba09   ; guarda tipo nuevo
	set 6,(ix+000h)		;ba0c   ; pone la marca: recien puesta
	ret			;ba10   ; fin de g_misil

; ----------------------------------------------------------------------
; DATOS misiles: Los dos tipos de misil
;   0xba11..0xba13  (2 bytes)
DATA_misiles:
	defb 028h,029h	; ba11

; ======================================================================
; CODIGO 0xba13..0xbbbc  (425 bytes)
; ======================================================================


g_canon:		; El canon del suelo: apunta y dispara
	call apunta_canon		;ba13   ; la postura del canon, segun donde esta la nave
	call dispara_canon		;ba16   ; A veces suelta una bala desde la boca del canon
	ret			;ba19   ; fin de g_canon
apunta_canon:		; La postura del canon, segun donde esta la nave
	ld a,(0dc3dh)		;ba1a   ; la columna de la nave
	ld b,a			;ba1d   ; la columna de la nave, a B
	ld a,(ix+001h)		;ba1e   ; columna
	cp b			;ba21   ; columna, contra la columna de la nave
	jr nc,apunta_canon_3		;ba22   ; no: adelante, a 0xBA45
	ld e,a			;ba24   ; columna, a E
	ld a,b			;ba25   ; la columna de la nave, a A
	sub e			;ba26   ; la columna de la nave - columna
	add a,a			;ba27   ; la columna de la nave - columna + la columna de la nave - columna
	add a,a			;ba28   ; la columna de la nave - + la columna de + la columna de la nave - + la columna de
	add a,a			;ba29   ; la columna de la nave - + la + la + la columna de la nave - + la + la
	ld d,a			;ba2a   ; la columna de la nave - + la + la columna de la, a D
	ld a,(0dc3eh)		;ba2b   ; la linea de la nave
	ld e,a			;ba2e   ; la linea de la nave, a E
	ld a,(ix+002h)		;ba2f   ; linea
	sub e			;ba32   ; linea - la linea de la nave
	cp d			;ba33   ; linea - la linea de la nave, contra la columna de la nave - + la + la
	jr nc,apunta_canon_1		;ba34   ; no: adelante, a 0xBA3B: postura nueva: 1
	ld (ix+00ch),002h		;ba36   ; postura nueva: 2
	ret			;ba3a   ; fin de apunta_canon
apunta_canon_1:
	ld (ix+00ch),001h		;ba3b   ; postura nueva: 1
	ret			;ba3f   ; fin de apunta_canon
apunta_canon_2:
	ld (ix+00ch),000h		;ba40   ; postura nueva, a cero
	ret			;ba44   ; fin de apunta_canon
apunta_canon_3:
	sub b			;ba45   ; columna - la columna de la nave
	add a,a			;ba46   ; columna - la columna de la nave + columna - la columna de la nave
	add a,a			;ba47   ; columna - la columna de la + columna - + columna - la columna de la + columna -
	add a,a			;ba48   ; columna - la columna de la + + columna + columna - la columna de la + + columna
	ld d,a			;ba49   ; columna - la columna de la + + columna - la, a D
	ld a,(0dc3eh)		;ba4a   ; la linea de la nave
	ld e,a			;ba4d   ; la linea de la nave, a E
	ld a,(ix+002h)		;ba4e   ; linea
	sub e			;ba51   ; linea - la linea de la nave
	cp d			;ba52   ; linea - la linea de la nave, contra columna - la columna de la + + columna
	jr nc,apunta_canon_1		;ba53   ; no: atras, a 0xBA3B: postura nueva: 1
	jr apunta_canon_2		;ba55   ; atras, a 0xBA40: postura nueva, a cero
dispara_canon:		; A veces suelta una bala desde la boca del canon
	call azar		;ba57   ; un numero al azar en A
	or a			;ba5a   ; numero al azar: es cero?
	ret nz			;ba5b   ; sale de dispara_canon si no es cero: un numero al azar en A
	push ix		;ba5c   ; guarda IX, que saldra en IY
	ld a,02bh		;ba5e   ; tipo: la bala
	call busca_hueco		;ba60   ; IX, una ficha libre para el tipo A
	pop iy		;ba63   ; IY, con lo que habia en IX
	ret c			;ba65   ; sale de dispara_canon si hay acarreo: IX, una ficha libre para el tipo A
	push iy		;ba66   ; guarda IY mientras llama a ficha_de_sala
	ld iy,06794h		;ba68   ; la bala, recien disparada
	call ficha_de_sala		;ba6c   ; llena una ficha con los siete bytes de la sala
	pop iy		;ba6f   ; IY otra vez: pone la marca: bala en el aire
	set 1,(ix+000h)		;ba71   ; pone la marca: bala en el aire
	ld a,(iy+006h)		;ba75   ; postura
	or a			;ba78   ; postura: es cero?
	jr nz,dispara_canon_1		;ba79   ; no: adelante, a 0xBA98: linea nueva
	ld a,(iy+007h)		;ba7b   ; columna nueva
	sub 002h		;ba7e   ; columna nueva - 2
	ld (ix+007h),a		;ba80   ; guarda columna nueva
	ld a,(iy+008h)		;ba83   ; linea nueva
	ld (ix+008h),a		;ba86   ; guarda linea nueva
	call azar		;ba89   ; un numero al azar en A
	and 007h		;ba8c   ; numero al azar: solo los bits de 7
	neg		;ba8e   ; numero al azar, con el signo cambiado
	ld (ix+01ah),a		;ba90   ; guarda velocidad en X
	ld (ix+01bh),0ech		;ba93   ; velocidad en Y: 0xEC
	ret			;ba97   ; fin de dispara_canon
dispara_canon_1:
	cp 001h		;ba98   ; postura: 1?
	jr nz,dispara_canon_2		;ba9a   ; no: adelante, a 0xBAB3: linea nueva
	ld a,(iy+008h)		;ba9c   ; linea nueva
	ld (ix+008h),a		;ba9f   ; guarda linea nueva
	ld a,(iy+007h)		;baa2   ; columna nueva
	add a,001h		;baa5   ; columna nueva + 1
	ld (ix+007h),a		;baa7   ; guarda columna nueva
	ld (ix+01ah),000h		;baaa   ; velocidad en X, a cero
	ld (ix+01bh),0ech		;baae   ; velocidad en Y: 0xEC
	ret			;bab2   ; fin de dispara_canon
dispara_canon_2:
	ld a,(iy+008h)		;bab3   ; linea nueva
	ld (ix+008h),a		;bab6   ; guarda linea nueva
	ld a,(iy+007h)		;bab9   ; columna nueva
	add a,004h		;babc   ; columna nueva + 4
	ld (ix+007h),a		;babe   ; guarda columna nueva
	call azar		;bac1   ; un numero al azar en A
	and 007h		;bac4   ; numero al azar: solo los bits de 7
	ld (ix+01ah),a		;bac6   ; guarda velocidad en X
	ld (ix+01bh),0ech		;bac9   ; velocidad en Y: 0xEC
	ret			;bacd   ; fin de dispara_canon
g_bala:		; La bala del canon: sube cada vez menos y luego cae
	ld a,(ix+01bh)		;bace   ; velocidad en Y
	inc a			;bad1   ; velocidad en Y + 1
	inc a			;bad2   ; velocidad en Y + 1
	ld (ix+01bh),a		;bad3   ; guarda velocidad en Y
	or a			;bad6   ; velocidad en Y: es cero?
	jr z,g_bala_1		;bad7   ; si: adelante, a 0xBAFF: tipo nuevo: 2
	ld a,(ix+008h)		;bad9   ; linea nueva
	cp 00ah		;badc   ; linea nueva: 0x0A?
	jr c,g_bala_1		;bade   ; si: adelante, a 0xBAFF: tipo nuevo: 2
	cp 078h		;bae0   ; linea nueva: 0x78?
	jr nc,g_bala_1		;bae2   ; no: adelante, a 0xBAFF: tipo nuevo: 2
	ld a,(ix+007h)		;bae4   ; columna nueva
	cp 005h		;bae7   ; columna nueva: 5?
	jr c,g_bala_1		;bae9   ; si: adelante, a 0xBAFF: tipo nuevo: 2
	cp 04bh		;baeb   ; columna nueva: 0x4B?
	jr nc,g_bala_1		;baed   ; no: adelante, a 0xBAFF: tipo nuevo: 2
	call azar		;baef   ; un numero al azar en A
	cp 0fah		;baf2   ; numero al azar: 0xFA?
	jp c,avanza		;baf4   ; si: suma las dos velocidades a la posicion
	ld a,(ix+002h)		;baf7   ; linea
	cp 040h		;bafa   ; linea: 0x40?
	jp nc,avanza		;bafc   ; no: suma las dos velocidades a la posicion
g_bala_1:
	ld (ix+00bh),002h		;baff   ; tipo nuevo: 2
	ld (ix+00ch),000h		;bb03   ; postura nueva, a cero
	res 1,(ix+000h)		;bb07   ; quita la marca: bala en el aire
	ld hl,068c1h		;bb0b   ; el guion de reventar
	ld (ix+01dh),l		;bb0e   ; guarda su guion
	ld (ix+01eh),h		;bb11   ; guarda su guion, byte alto
	ld (ix+01ch),000h		;bb14   ; cuenta de la postura, a cero
	ld hl,0d6d8h		;bb18   ; el efecto de reventar
	ld a,002h		;bb1b   ; en que canal: 2
	jp pon_canal		;bb1d   ; la partitura HL en el canal A
titulo:		; El titulo: musica, teclas y rotulo; luego el marcador
	call colores_del_rotulo		;bb20   ; colores de la banda del rotulo del titulo
	ld a,000h		;bb23   ; 0, para la sala
	ld (0e08dh),a		;bb25   ; guarda la sala
	call monta_decorado		;bb28   ; monta el decorado de la sala con sus piezas
	call crea_gente		;bb2b   ; crea a los enemigos de la sala
	call pinta_cambios		;bb2e   ; pinta las losetas que han cambiado
	call pinta_fichas		;bb31   ; pinta las doce fichas
	ld hl,0ce5ch		;bb34   ; la musica, canal A
	ld de,0d5fdh		;bb37   ; la musica, canal B
	ld bc,0cecbh		;bb3a   ; la musica, canal C
	call pon_musica		;bb3d   ; HL, DE y BC, las tres partituras
	ld hl,0d8b2h		;bb40   ; el texto de las teclas
	call escribe_teclas		;bb43   ; lo mismo
	ld hl,0d8beh		;bb46   ; Q, arriba
	call escribe_teclas		;bb49   ; lo mismo
	ld hl,0d8cfh		;bb4c   ; O, izquierda
	call escribe_teclas		;bb4f   ; lo mismo
	ld hl,0d8e3h		;bb52   ; P, derecha
	call escribe_teclas		;bb55   ; lo mismo
	ld hl,0d8f5h		;bb58   ; ESPACIO, fuego
	call escribe_teclas		;bb5b   ; lo mismo
	ld hl,0d905h		;bb5e   ; ESC, abandonar
	call escribe_teclas		;bb61   ; lo mismo
	ld hl,0d919h		;bb64   ; S para comenzar
	call escribe_teclas		;bb67   ; lo mismo
titulo_1:
	call rotulo_que_gira		;bb6a   ; el rotulo LAST MISSION da vueltas hasta que pulsan S
	ld a,(0ddf6h)		;bb6d   ; 1, es la demostracion
	or a			;bb70   ; 1, es la demostracion: es cero?
	jr nz,titulo_2		;bb71   ; no: adelante, a 0xBB78: el principio de muere: nop o ret
	call tecla_s		;bb73   ; fila 5, bit 0
	jr z,titulo_1		;bb76   ; si: atras, a 0xBB6A: el rotulo LAST MISSION da vueltas hasta
titulo_2:
	xor a			;bb78   ; A a cero, para el principio de muere: nop o ret
	ld (04728h),a		;bb79   ; guarda el principio de muere: nop o ret
	ld (047f8h),a		;bb7c   ; guarda el principio de base_perdida: nop o ret
	call borra_vram		;bb7f   ; dibujos y colores, a cero
	ld hl,0c7a2h		;bb82   ; el silencio
	ld de,0c7a2h		;bb85   ; el silencio
	ld bc,0c7a2h		;bb88   ; el silencio
	call pon_musica		;bb8b   ; HL, DE y BC, las tres partituras
	ld hl,0d7bdh		;bb8e   ; el texto del marcador
	call escribe_texto		;bb91   ; escribe el texto HL
	ld hl,0d7e0h		;bb94   ; el marcador, segunda linea
	call escribe_texto		;bb97   ; escribe el texto HL
	ld hl,0d803h		;bb9a   ; el nivel y el laser
	call escribe_texto		;bb9d   ; escribe el texto HL
	ld hl,0d826h		;bba0   ; la fuerza y las vidas
	call escribe_texto		;bba3   ; escribe el texto HL
	ld hl,0d849h		;bba6   ; los puntos y el record
	call escribe_texto		;bba9   ; escribe el texto HL
	ld hl,0d86ch		;bbac   ; una linea vacia
	call escribe_texto		;bbaf   ; escribe el texto HL
	ld hl,0d88fh		;bbb2   ; el borde de abajo
	call escribe_texto		;bbb5   ; escribe el texto HL
	call pinta_record		;bbb8   ; escribe el record
	ret			;bbbb   ; fin de titulo

; ----------------------------------------------------------------------
; DATOS lineas_vram: Donde empieza en la VRAM cada una de las lineas; solo lo
;   usaba codigo que ya nadie llama
;   0xbbbc..0xbd52  (406 bytes)
DATA_lineas_vram:
	defb 021h,06ah,04ah,022h,0f9h,0ddh,000h,0c0h,000h,0c8h,000h,0d0h,000h,0d8h,000h,0e0h	; bbbc  !jJ"............
	defb 000h,0e8h,000h,0f0h,000h,0f8h,050h,0c0h,050h,0c8h,050h,0d0h,050h,0d8h,050h,0e0h	; bbcc  ......P.P.P.P.P.
	defb 050h,0e8h,050h,0f0h,050h,0f8h,0a0h,0c0h,0a0h,0c8h,0a0h,0d0h,0a0h,0d8h,0a0h,0e0h	; bbdc  P.P.P...........
	defb 0a0h,0e8h,0a0h,0f0h,0a0h,0f8h,0f0h,0c0h,0f0h,0c8h,0f0h,0d0h,0f0h,0d8h,0f0h,0e0h	; bbec  ................
	defb 0f0h,0e8h,0f0h,0f0h,0f0h,0f8h,040h,0c1h,040h,0c9h,040h,0d1h,040h,0d9h,040h,0e1h	; bbfc  ......@.@.@.@.@.
	defb 040h,0e9h,040h,0f1h,040h,0f9h,090h,0c1h,090h,0c9h,090h,0d1h,090h,0d9h,090h,0e1h	; bc0c  @.@.@...........
	defb 090h,0e9h,090h,0f1h,090h,0f9h,0e0h,0c1h,0e0h,0c9h,0e0h,0d1h,0e0h,0d9h,0e0h,0e1h	; bc1c  ................
	defb 0e0h,0e9h,0e0h,0f1h,0e0h,0f9h,030h,0c2h,030h,0cah,030h,0d2h,030h,0dah,030h,0e2h	; bc2c  ......0.0.0.0.0.
	defb 030h,0eah,030h,0f2h,030h,0fah,080h,0c2h,080h,0cah,080h,0d2h,080h,0dah,080h,0e2h	; bc3c  0.0.0...........
	defb 080h,0eah,080h,0f2h,080h,0fah,0d0h,0c2h,0d0h,0cah,0d0h,0d2h,0d0h,0dah,0d0h,0e2h	; bc4c  ................
	defb 0d0h,0eah,0d0h,0f2h,0d0h,0fah,020h,0c3h,020h,0cbh,020h,0d3h,020h,0dbh,020h,0e3h	; bc5c  ...... . . . . .
	defb 020h,0ebh,020h,0f3h,020h,0fbh,070h,0c3h,070h,0cbh,070h,0d3h,070h,0dbh,070h,0e3h	; bc6c   . . .p.p.p.p.p.
	defb 070h,0ebh,070h,0f3h,070h,0fbh,0c0h,0c3h,0c0h,0cbh,0c0h,0d3h,0c0h,0dbh,0c0h,0e3h	; bc7c  p.p.p...........
	defb 0c0h,0ebh,0c0h,0f3h,0c0h,0fbh,010h,0c4h,010h,0cch,010h,0d4h,010h,0dch,010h,0e4h	; bc8c  ................
	defb 010h,0ech,010h,0f4h,010h,0fch,060h,0c4h,060h,0cch,060h,0d4h,060h,0dch,060h,0e4h	; bc9c  ......`.`.`.`.`.
	defb 060h,0ech,060h,0f4h,060h,0fch,0b0h,0c4h,0b0h,0cch,0b0h,0d4h,0b0h,0dch,0b0h,0e4h	; bcac  `.`.`...........
	defb 0b0h,0ech,0b0h,0f4h,0b0h,0fch,000h,0c5h,000h,0cdh,000h,0d5h,000h,0ddh,000h,0e5h	; bcbc  ................
	defb 000h,0edh,000h,0f5h,000h,0fdh,050h,0c5h,050h,0cdh,050h,0d5h,050h,0ddh,050h,0e5h	; bccc  ......P.P.P.P.P.
	defb 050h,0edh,050h,0f5h,050h,0fdh,0a0h,0c5h,0a0h,0cdh,0a0h,0d5h,0a0h,0ddh,0a0h,0e5h	; bcdc  P.P.P...........
	defb 0a0h,0edh,0a0h,0f5h,0a0h,0fdh,0f0h,0c5h,0f0h,0cdh,0f0h,0d5h,0f0h,0ddh,0f0h,0e5h	; bcec  ................
	defb 0f0h,0edh,0f0h,0f5h,0f0h,0fdh,040h,0c6h,040h,0ceh,040h,0d6h,040h,0deh,040h,0e6h	; bcfc  ......@.@.@.@.@.
	defb 040h,0eeh,040h,0f6h,040h,0feh,090h,0c6h,090h,0ceh,090h,0d6h,090h,0deh,090h,0e6h	; bd0c  @.@.@...........
	defb 090h,0eeh,090h,0f6h,090h,0feh,0e0h,0c6h,0e0h,0ceh,0e0h,0d6h,0e0h,0deh,0e0h,0e6h	; bd1c  ................
	defb 0e0h,0eeh,0e0h,0f6h,0e0h,0feh,030h,0c7h,030h,0cfh,030h,0d7h,030h,0dfh,030h,0e7h	; bd2c  ......0.0.0.0.0.
	defb 030h,0efh,030h,0f7h,030h,0ffh,080h,0c7h,080h,0cfh,080h,0d7h,080h,0dfh,080h,0e7h	; bd3c  0.0.0...........
	defb 080h,0efh,080h,0f7h,080h,0ffh	; bd4c

; ======================================================================
; CODIGO 0xbd52..0xbec6  (372 bytes)
; ======================================================================


interrupcion:		; Toca la musica y descuenta el retardo del laser
	call toca		;bd52   ; un paso de los tres canales y sus registros del PSG
	ld hl,0de37h		;bd55   ; vueltas sin que se enfrie el laser
	ld a,(hl)			;bd58   ; lee vueltas sin que se enfrie el laser
	cp 000h		;bd59   ; vueltas sin que se enfrie el laser: 0?
	ret z			;bd5b   ; sale de interrupcion si es igual
	dec (hl)			;bd5c   ; vueltas sin que se enfrie el laser - 1
	ret			;bd5d   ; fin de interrupcion
inicia_pantalla:		; SCREEN 2, la interrupcion y los sprites
	call pon_pantalla		;bd5e   ; SCREEN 2 y sprites de 16 x 16
	call pon_interrupcion		;bd61   ; pone el gancho 0xFD9F
	di			;bd64   ; sin interrupciones mientras: los sprites de la nave
	ld hl,0690ch		;bd65   ; los sprites de la nave
	ld de,03800h		;bd68   ; 0x3800: los dibujos de los sprites en la VRAM
	ld bc,00380h		;bd6b   ; 896 bytes: 28 sprites
	ld a,e			;bd6e   ; la direccion de la VRAM, byte bajo
	out (099h),a		;bd6f   ; al VDP
	ld a,d			;bd71   ; la direccion de la VRAM, byte alto
	and 03fh		;bd72   ; escribir en la VRAM
	or 040h		;bd74   ; escribir en la VRAM
	out (099h),a		;bd76   ; al VDP
	ex (sp),hl			;bd78   ; tiempo muerto: el VDP no va mas deprisa
	ex (sp),hl			;bd79   ; tiempo muerto: el VDP no va mas deprisa
inicia_pantalla_1:
	ld a,(hl)			;bd7a   ; lee los sprites de la nave
	out (098h),a		;bd7b   ; a la VRAM
	inc hl			;bd7d   ; HL al byte siguiente de los sprites de la nave
	dec bc			;bd7e   ; BC, una vuelta menos
	ld a,b			;bd7f   ; queda algo en BC?
	or c			;bd80   ; cero si los dos bytes de BC lo son
	jr nz,inicia_pantalla_1		;bd81   ; no: atras, a 0xBD7A: a la VRAM
	ret			;bd83   ; fin de inicia_pantalla
nada_3:		; Un ret: no hace nada
	ret			;bd84   ; aqui debia de haber algo: no hace nada
pon_interrupcion:		; Pone el gancho 0xFD9F
	di			;bd85   ; sin interrupciones mientras: la rutina
	ld a,0c3h		;bd86   ; 0xC3, para el gancho de la interrupcion
	ld hl,interrupcion		;bd88   ; la rutina: toca la musica y descuenta el retardo del laser
	ld (0fd9fh),a		;bd8b   ; guarda el gancho de la interrupcion
	ld (0fda0h),hl		;bd8e   ; guarda el gancho de la interrupcion
	ret			;bd91   ; fin de pon_interrupcion
pon_psg:		; Escribe C en el registro A del PSG
	out (0a0h),a		;bd92   ; elige el registro del PSG
	push af			;bd94   ; guarda A y banderas: hace falta para otra cosa (el valor)
	ld a,c			;bd95   ; el valor
	out (0a1h),a		;bd96   ; su valor
	pop af			;bd98   ; A y banderas otra vez, como en 0xBD94
	ret			;bd99   ; fin de pon_psg
borra_vram:		; Dibujos y colores, a cero
	xor a			;bd9a   ; A a cero, para BC bytes de VRAM con A
	ld hl,02000h		;bd9b   ; direccion de la VRAM: 0x2000
	ld bc,01800h		;bd9e   ; cuantos bytes: 0x1800
	call llena_vram_a		;bda1   ; BC bytes de VRAM con A
	xor a			;bda4   ; A a cero, para BC bytes de VRAM con A
	ld hl,00000h		;bda5   ; direccion de la VRAM: 0
	ld bc,01800h		;bda8   ; cuantos bytes: 0x1800
	jp llena_vram_a		;bdab   ; BC bytes de VRAM con A
pinta_fichas:		; Pinta las doce fichas
	ld ix,0dc3ch		;bdae   ; la ficha de la nave
	ld b,00ch		;bdb2   ; 12 vueltas
pinta_fichas_1:
	bit 7,(ix+000h)		;bdb4   ; viva?
	jr z,pinta_fichas_2		;bdb8   ; si: adelante, a 0xBDD1
	push ix		;bdba   ; guarda IX mientras llama a pinta_ficha
	push bc			;bdbc   ; guarda BC mientras llama a pinta_ficha
	call pinta_ficha		;bdbd   ; pinta una ficha en su sitio nuevo
	pop bc			;bdc0   ; BC otra vez: quita la marca: recien puesta
	pop ix		;bdc1   ; IX otra vez: quita la marca: recien puesta
	res 6,(ix+000h)		;bdc3   ; quita la marca: recien puesta
	bit 4,(ix+000h)		;bdc7   ; para borrar?
	jr z,pinta_fichas_2		;bdcb   ; si: adelante, a 0xBDD1
	ld (ix+000h),000h		;bdcd   ; estado, a cero
pinta_fichas_2:
	ld de,00021h		;bdd1   ; 33: para sumarlo
	add ix,de		;bdd4   ; IX, 33 mas: a lo que sigue
	djnz pinta_fichas_1		;bdd6   ; repite desde 0xBDB4, 12 vueltas: viva
	ret			;bdd8   ; fin de pinta_fichas
pinta_ficha:		; Pinta una ficha en su sitio nuevo
	call trae_ficha		;bdd9   ; la ficha, a la zona de trabajo 0xDDCA
	call pinta_trabajo		;bddc   ; losetas o sprites, segun el tipo
	call lo_nuevo_a_viejo		;bddf   ; la posicion nueva pasa a ser la anterior
	jp devuelve_ficha		;bde2   ; la zona de trabajo, a su ficha
trae_ficha:		; La ficha, a la zona de trabajo 0xDDCA
	push ix		;bde5   ; IX pasa a HL
	pop hl			;bde7   ; y ya esta en HL
	inc hl			;bde8   ; HL al byte siguiente, para la proxima
	ld de,0ddcah		;bde9   ; la ficha que se pinta: columna anterior
	ld bc,00020h		;bdec   ; 32 bytes
	ldir		;bdef   ; copia BC bytes de HL a DE en: la ficha que se pinta
	ret			;bdf1   ; fin de trae_ficha
devuelve_ficha:		; La zona de trabajo, a su ficha
	push ix		;bdf2   ; IX pasa a DE
	pop de			;bdf4   ; y ya esta en DE
	inc de			;bdf5   ; DE al byte siguiente, para la proxima
	ld hl,0ddcah		;bdf6   ; la ficha que se pinta: columna anterior
	ld bc,00020h		;bdf9   ; 32 bytes
	ldir		;bdfc   ; copia la ficha que se pinta: columna anterior
	ret			;bdfe   ; fin de devuelve_ficha
pinta_trabajo:		; Losetas o sprites, segun el tipo
	bit 4,(ix+000h)		;bdff   ; para borrar?
	call nz,lo_viejo_a_nuevo		;be03   ; la anterior vuelve a ser la nueva
	ld a,(0ddd4h)		;be06   ; tipo de la ficha que se pinta
	or a			;be09   ; tipo de la ficha que se pinta: es cero?
	jr z,pinta_trabajo_1		;be0a   ; si: adelante, a 0xBE37: para borrar
	ld a,(0ddceh)		;be0c   ; tipo anterior
	or a			;be0f   ; tipo anterior: es cero?
	call z,esconde_nave		;be10   ; los cuatro sprites de la nave, fuera de la pantalla
	ld bc,(0dddah)		;be13   ; ancho y alto de la figura
	ld (0e110h),bc		;be17   ; guarda ancho y alto que tenia la figura
	ld a,(0ddd4h)		;be1b   ; tipo de la ficha que se pinta
	ld c,a			;be1e   ; tipo de la ficha que se pinta, a C
	ld a,(0ddd5h)		;be1f   ; postura de la ficha que se pinta
	call busca_dibujo		;be22   ; del tipo y la postura, el dibujo y su tamano
	ld (0ddd8h),hl		;be25   ; guarda el dibujo de la figura
	ld (0dddch),de		;be28   ; guarda los colores de la figura
	ld (0dddah),bc		;be2c   ; guarda ancho y alto de la figura
	call no_ha_cambiado		;be30   ; acarreo si la ficha esta igual que antes
	ret c			;be33   ; sale de pinta_trabajo si no_ha_cambiado vuelve con C
	jp dibuja_figura		;be34   ; monta la figura y la vuelca, borrando la de antes
pinta_trabajo_1:
	bit 4,(ix+000h)		;be37   ; para borrar?
	jr nz,esconde_nave		;be3b   ; no: los cuatro sprites de la nave, fuera de la pantalla
	ld a,(0ddd1h)		;be3d   ; linea nueva
	ld bc,00004h		;be40   ; BC, el alto en C
	ld l,a			;be43   ; linea nueva, a L
	ld a,(0ddd0h)		;be44   ; columna nueva
	add a,a			;be47   ; x 4: columna nueva
	add a,a			;be48   ; x 4: columna nueva
	inc a			;be49   ; columna nueva + columna nueva + columna nueva + + 1
	ld h,a			;be4a   ; columna nueva + columna nueva + columna nueva +, a H
	ld iy,0bec6h		;be4b   ; los cuatro sprites de la nave
	ld a,(0ddd5h)		;be4f   ; postura de la ficha que se pinta
	add a,a			;be52   ; x 16: postura de la ficha que se pinta
	add a,a			;be53   ; x 16: postura de la ficha que se pinta
	add a,a			;be54   ; x 16: postura de la ficha que se pinta
	add a,a			;be55   ; x 16: postura de la ficha que se pinta
	ld (iy+00ch),l		;be56   ; guarda postura nueva
	ld (iy+00dh),h		;be59   ; linea del cuarto sprite
	ld (iy+00eh),a		;be5c   ; dibujo del cuarto sprite
	ld (iy+005h),h		;be5f   ; guarda tipo
	ld (iy+008h),l		;be62   ; guarda linea nueva
	ld (iy+004h),l		;be65   ; guarda sin uso
	ld (iy+000h),l		;be68   ; guarda estado
	add a,004h		;be6b   ; postura de la ficha que se + + postura de la + 4
	ld (iy+00ah),a		;be6d   ; dibujo del tercer sprite
	add a,004h		;be70   ; postura de la ficha que se + + postura de la + 4
	ld (iy+006h),a		;be72   ; guarda postura
	add a,004h		;be75   ; postura de la ficha que se + + postura de la + 4
	ld (iy+002h),a		;be77   ; guarda linea
	ld a,h			;be7a   ; columna nueva + columna nueva + columna nueva +, a A
	add a,006h		;be7b   ; columna nueva + columna nueva + columna nueva + + 6
	ld (iy+009h),a		;be7d   ; linea del tercer sprite, 6 mas abajo
	ld (iy+001h),a		;be80   ; guarda columna
	ld a,(0ddcah)		;be83   ; la ficha que se pinta: columna anterior
	ld b,a			;be86   ; la ficha que se pinta: columna anterior, a B
	ld a,(0ddd0h)		;be87   ; columna nueva
	cp b			;be8a   ; columna nueva, contra la ficha que se pinta: columna anterior
	jr z,pinta_trabajo_2		;be8b   ; si: adelante, a 0xBE8F: los cuatro sprites de la nave
	ei			;be8d   ; vuelven las interrupciones, y con ellas la musica
	halt			;be8e   ; espera al cuadro, para que no parpadee
pinta_trabajo_2:
	di			;be8f   ; sin interrupciones mientras: los cuatro sprites de la nave
	ld hl,0bec6h		;be90   ; los cuatro sprites de la nave
	ld de,01b00h		;be93   ; 0x1B00: los atributos de los sprites en la VRAM
	ld b,010h		;be96   ; 16 vueltas
	ld a,e			;be98   ; la direccion de la VRAM, byte bajo
	out (099h),a		;be99   ; al VDP
	ld a,d			;be9b   ; la direccion de la VRAM, byte alto
	and 03fh		;be9c   ; escribir en la VRAM
	or 040h		;be9e   ; escribir en la VRAM
	out (099h),a		;bea0   ; al VDP
	ex (sp),hl			;bea2   ; tiempo muerto: el VDP no va mas deprisa
	ex (sp),hl			;bea3   ; tiempo muerto: el VDP no va mas deprisa
pinta_trabajo_3:
	ld a,(hl)			;bea4   ; lee los cuatro sprites de la nave
	out (098h),a		;bea5   ; a la VRAM
	inc hl			;bea7   ; HL al byte siguiente de los cuatro sprites de la nave
	ex (sp),hl			;bea8   ; tiempo muerto: el VDP no va mas deprisa
	ex (sp),hl			;bea9   ; tiempo muerto: el VDP no va mas deprisa
	djnz pinta_trabajo_3		;beaa   ; repite desde 0xBEA4, B vueltas: a la VRAM
	ld b,00ch		;beac   ; 12 vueltas
	ld c,003h		;beae   ; tres columnas de ancho
	ld (0dddah),bc		;beb0   ; guarda ancho y alto de la figura
	ei			;beb4   ; vuelven las interrupciones, y con ellas la musica
	ret			;beb5   ; fin de pinta_trabajo
esconde_nave:		; Los cuatro sprites de la nave, fuera de la pantalla
	ld hl,0bec6h		;beb6   ; los cuatro sprites de la nave
	ld de,00004h		;beb9   ; 4: para sumarlo
	ld b,004h		;bebc   ; 4 vueltas
	ld a,0d1h		;bebe   ; 0xD1, para guardarloa en los cuatro sprites de la nave
esconde_nave_1:
	ld (hl),a			;bec0   ; lo guarda en los cuatro sprites de la nave
	add hl,de			;bec1   ; los cuatro sprites de la nave + 4: para sumarlo
	djnz esconde_nave_1		;bec2   ; repite desde 0xBEC0, 4 vueltas
	jr pinta_trabajo_2		;bec4   ; atras, a 0xBE8F: los cuatro sprites de la nave

; ----------------------------------------------------------------------
; DATOS sprites_nave: Los atributos de los cuatro sprites de la nave
;   0xbec6..0xbed6  (16 bytes)
DATA_sprites_nave:
	defb 0d1h,000h,000h,006h,0d1h,000h,000h,006h,0d1h,000h,000h,008h,0d1h,000h,000h,008h	; bec6  ................

; ======================================================================
; CODIGO 0xbed6..0xc24f  (889 bytes)
; ======================================================================


no_ha_cambiado:		; Acarreo si la ficha esta igual que antes
	bit 6,(ix+000h)		;bed6   ; recien puesta?
	jr nz,no_ha_cambiado_1		;beda   ; no: adelante, a 0xBF0B
	bit 4,(ix+000h)		;bedc   ; para borrar?
	jr nz,no_ha_cambiado_1		;bee0   ; no: adelante, a 0xBF0B
	ld a,(0ddcah)		;bee2   ; la ficha que se pinta: columna anterior
	ld hl,(0ddd0h)		;bee5   ; columna nueva
	cp l			;bee8   ; la ficha que se pinta: columna anterior, contra columna nueva, byte bajo
	jr nz,no_ha_cambiado_1		;bee9   ; no: adelante, a 0xBF0B
	ld a,(0ddcbh)		;beeb   ; linea anterior
	ld hl,(0ddd1h)		;beee   ; linea nueva
	cp l			;bef1   ; linea anterior, contra linea nueva, byte bajo
	jr nz,no_ha_cambiado_1		;bef2   ; no: adelante, a 0xBF0B
	ld a,(0ddceh)		;bef4   ; tipo anterior
	ld hl,(0ddd4h)		;bef7   ; tipo de la ficha que se pinta
	cp l			;befa   ; tipo anterior, contra tipo de la ficha que se pinta, byte bajo
	jr nz,no_ha_cambiado_1		;befb   ; no: adelante, a 0xBF0B
	ld a,(0ddcfh)		;befd   ; postura anterior
	ld hl,(0ddd5h)		;bf00   ; postura de la ficha que se pinta
	cp l			;bf03   ; postura anterior, contra postura de la ficha que se pinta
	jr nz,no_ha_cambiado_1		;bf04   ; no: adelante, a 0xBF0B
	call lo_nuevo_a_viejo		;bf06   ; la posicion nueva pasa a ser la anterior
	scf			;bf09   ; acarreo: no_ha_cambiado dice que no
	ret			;bf0a   ; sale con acarreo de no_ha_cambiado
no_ha_cambiado_1:
	or a			;bf0b   ; sin acarreo; Z si A es cero
	ret			;bf0c   ; fin de no_ha_cambiado
lo_nuevo_a_viejo:		; La posicion nueva pasa a ser la anterior
	ld hl,0ddc9h		;bf0d   ; la ficha que se pinta, una antes
	inc hl			;bf10   ; HL al byte siguiente de la ficha que se pinta, una antes
	ld e,l			;bf11   ; la ficha que se pinta, una antes, byte bajo, a E
	ld d,h			;bf12   ; la ficha que se pinta, una antes, byte alto, a D
	ld bc,00006h		;bf13   ; 6: para sumarlo
	add hl,bc			;bf16   ; la ficha que se pinta, una antes + 6: para sumarlo
	ldir		;bf17   ; copia la ficha que se pinta, una antes
	ret			;bf19   ; fin de lo_nuevo_a_viejo
lo_viejo_a_nuevo:		; La anterior vuelve a ser la nueva
	ld hl,0ddc9h		;bf1a   ; la ficha que se pinta, una antes
	inc hl			;bf1d   ; HL al byte siguiente de la ficha que se pinta, una antes
	ld e,l			;bf1e   ; la ficha que se pinta, una antes, byte bajo, a E
	ld d,h			;bf1f   ; la ficha que se pinta, una antes, byte alto, a D
	ld bc,00006h		;bf20   ; 6: para sumarlo
	add hl,bc			;bf23   ; la ficha que se pinta, una antes + 6: para sumarlo
	ex de,hl			;bf24   ; HL pasa a DE: la ficha que se pinta, una antes
	ldir		;bf25   ; copia BC bytes de HL a DE
	ret			;bf27   ; fin de lo_viejo_a_nuevo
ancho_en_puntos:		; El ancho del rectangulo, por ocho
	ld a,(0e112h)		;bf28   ; columnas del rectangulo
	ld (0c250h),a		;bf2b   ; guarda columnas del rectangulo, guardadas
	add a,a			;bf2e   ; columnas del rectangulo + columnas del rectangulo
	add a,a			;bf2f   ; x 8: columnas del rectangulo
	add a,a			;bf30   ; x 8: columnas del rectangulo
	ld (0e113h),a		;bf31   ; guarda columnas del rectangulo, por ocho
	ret			;bf34   ; fin de ancho_en_puntos
dibuja_figura:		; Monta la figura y la vuelca, borrando la de antes
	call rectangulo		;bf35   ; las losetas que cogen la posicion vieja y la nueva
	ret c			;bf38   ; sale de dibuja_figura si rectangulo vuelve con C
	call ancho_en_puntos		;bf39   ; el ancho del rectangulo, por ocho
	bit 4,(ix+000h)		;bf3c   ; para borrar?
	jp nz,vuelca_rectangulo		;bf40   ; no: lleva a la VRAM lo montado
	ld a,(0ddd0h)		;bf43   ; columna nueva
	srl a		;bf46   ; entre 2: columna nueva
	ld hl,(0dddeh)		;bf48   ; columna del rectangulo
	sub l			;bf4b   ; columna nueva - columna del rectangulo, byte bajo
	ex af,af'			;bf4c   ; guarda A en el otro juego: columna nueva
	ld a,(0ddd0h)		;bf4d   ; columna nueva
	bit 0,a		;bf50   ; bit 0 de columna nueva?
	ld a,000h		;bf52   ; 0, para 4 si la figura va corrida media loseta
	jr z,dibuja_figura_1		;bf54   ; si: adelante, a 0xBF58: 4 si la figura va corrida media loseta
	ld a,004h		;bf56   ; por cuanto: 4
dibuja_figura_1:
	ld (0e114h),a		;bf58   ; guarda 4 si la figura va corrida media loseta
	ld a,(0ddd1h)		;bf5b   ; linea nueva
	srl a		;bf5e   ; entre 8: linea nueva
	srl a		;bf60   ; entre 8: linea nueva
	srl a		;bf62   ; entre 8: linea nueva
	ld hl,(0dddfh)		;bf64   ; fila del rectangulo
	sub l			;bf67   ; linea nueva - fila del rectangulo, byte bajo
	ld de,(0e113h)		;bf68   ; columnas del rectangulo, por ocho
	ld d,000h		;bf6c   ; DE, el ancho en puntos
	call multiplica		;bf6e   ; filas por el ancho
	ex af,af'			;bf71   ; recupera el A guardado: x 8 puntos
	add a,a			;bf72   ; x 8 puntos
	add a,a			;bf73   ; x 8: filas por el ancho
	add a,a			;bf74   ; x 8: filas por el ancho
	ld d,000h		;bf75   ; D a cero: solo cuenta E
	ld e,a			;bf77   ; las filas de puntos que hay por encima
	add hl,de			;bf78   ; el producto + DE
	ld bc,0e11fh		;bf79   ; el sitio donde se monta
	add hl,bc			;bf7c   ; el producto + el mapa anterior
	ld (0e115h),hl		;bf7d   ; guarda donde se estampa
	ld a,(0ddd1h)		;bf80   ; linea nueva
	and 007h		;bf83   ; linea nueva: solo los bits de 7
	ld e,a			;bf85   ; linea nueva, a E
	add hl,de			;bf86   ; el producto + DE
	ld a,008h		;bf87   ; filas que quedan de la loseta
	sub e			;bf89   ; filas que quedan de la loseta - linea nueva
	ld (0e117h),a		;bf8a   ; guarda lineas hasta la loseta siguiente
	push ix		;bf8d   ; guarda IX mientras llama a estampa
	call estampa		;bf8f   ; estampa la figura linea a linea
	pop ix		;bf92   ; IX otra vez, como en 0xBF8D
	jp vuelca_rectangulo		;bf94   ; lleva a la VRAM lo montado
el_menor:		; B, el menor de A y B
	cp b			;bf97   ; es menor que B?
	ret nc			;bf98   ; sale de el_menor si pasa de ahi, o es igual
	ld b,a			;bf99   ; si: pasa a ser B
	ret			;bf9a   ; fin de el_menor
el_mayor:		; B, el mayor de A y B
	cp b			;bf9b   ; es mayor que B?
	ret c			;bf9c   ; sale de el_mayor si no llega
	ld b,a			;bf9d   ; si: pasa a ser B
	ret			;bf9e   ; fin de el_mayor
rectangulo:		; Las losetas que cogen la posicion vieja y la nueva; acarreo si no se ve
	bit 6,(ix+000h)		;bf9f   ; recien puesta?
	jr z,rectangulo_1		;bfa3   ; si: adelante, a 0xBFB8: la ficha que se pinta: columna anterior
	ld a,(0ddd0h)		;bfa5   ; columna nueva
	ld (0ddcah),a		;bfa8   ; guarda la ficha que se pinta: columna anterior
	ld a,(0ddd1h)		;bfab   ; linea nueva
	ld (0ddcbh),a		;bfae   ; guarda linea anterior
	ld bc,00000h		;bfb1   ; no hay figura anterior que borrar
	ld (0e110h),bc		;bfb4   ; guarda ancho y alto que tenia la figura
rectangulo_1:
	ld a,(0ddcah)		;bfb8   ; la ficha que se pinta: columna anterior
	ld b,a			;bfbb   ; la ficha que se pinta: columna anterior, a B
	ld a,(0ddd0h)		;bfbc   ; columna nueva
	call el_menor		;bfbf   ; B, el menor de A y B
	ld a,b			;bfc2   ; la columna del borde izquierdo
	srl a		;bfc3   ; entre 2: la columna del borde izquierdo
	ld (0dddeh),a		;bfc5   ; guarda columna del rectangulo
	ld a,(0ddcah)		;bfc8   ; la ficha que se pinta: columna anterior
	ld bc,(0e110h)		;bfcb   ; ancho y alto que tenia la figura
	sla c		;bfcf   ; ancho y alto que tenia la figura, byte bajo: x 2
	add a,c			;bfd1   ; la ficha que se pinta: columna anterior + ancho y alto que tenia la figura
	ld b,a			;bfd2   ; la ficha que se pinta + ancho y alto que tenia la, a B
	ld a,(0dddah)		;bfd3   ; ancho y alto de la figura
	add a,a			;bfd6   ; x 2: ancho y alto de la figura
	ld hl,(0ddd0h)		;bfd7   ; columna nueva
	add a,l			;bfda   ; ancho y alto de la figura + ancho y + columna nueva, byte bajo
	call el_mayor		;bfdb   ; B, el mayor de A y B
	srl b		;bfde   ; B: entre 2
	jr nc,rectangulo_2		;bfe0   ; no: adelante, a 0xBFE3: la columna del borde derecho
	inc b			;bfe2   ; redondea hacia arriba
rectangulo_2:
	ld a,b			;bfe3   ; la columna del borde derecho
	cp 020h		;bfe4   ; 0x20?
	jp nc,rectangulo_4		;bfe6   ; no: adelante, a 0xC06B
	ld (0e118h),a		;bfe9   ; guarda columna derecha del rectangulo
	ld a,(0ddcbh)		;bfec   ; linea anterior
	ld b,a			;bfef   ; linea anterior, a B
	ld a,(0ddd1h)		;bff0   ; linea nueva
	call el_menor		;bff3   ; B, el menor de A y B
	ld a,b			;bff6   ; la linea del borde de arriba
	ld (0c24fh),a		;bff7   ; guarda lineas que coge la fila partida
	srl a		;bffa   ; entre 8: la linea del borde de arriba
	srl a		;bffc   ; entre 8: la linea del borde de arriba
	srl a		;bffe   ; entre 8: la linea del borde de arriba
	ld (0dddfh),a		;c000   ; guarda fila del rectangulo
	ld a,(0ddcbh)		;c003   ; linea anterior
	ld bc,(0e110h)		;c006   ; ancho y alto que tenia la figura
	add a,b			;c00a   ; linea anterior + ancho y alto que tenia la figura
	ld b,a			;c00b   ; linea anterior + ancho y alto que tenia la, a B
	ld a,(0dddbh)		;c00c   ; alto de la figura
	ld c,a			;c00f   ; alto de la figura, a C
	ld a,(0ddd1h)		;c010   ; linea nueva
	add a,c			;c013   ; linea nueva + alto de la figura
	call el_mayor		;c014   ; B, el mayor de A y B
	ld a,b			;c017   ; la linea del borde de abajo
	ld (0c251h),a		;c018   ; guarda linea de abajo del rectangulo
	srl b		;c01b   ; B: entre 2
	srl b		;c01d   ; B: entre 2
	srl b		;c01f   ; B: entre 2
	and 007h		;c021   ; A: solo los bits de 7
	jr z,rectangulo_3		;c023   ; si: adelante, a 0xC026: la fila del borde de abajo
	inc b			;c025   ; redondea hacia arriba
rectangulo_3:
	ld a,b			;c026   ; la fila del borde de abajo
	cp 012h		;c027   ; 0x12?
	jr nc,rectangulo_4		;c029   ; no: adelante, a 0xC06B
	ld (0e119h),a		;c02b   ; guarda fila de abajo del rectangulo
	ld a,(0dddeh)		;c02e   ; columna del rectangulo
	ld c,a			;c031   ; columna del rectangulo, a C
	ld a,(0e118h)		;c032   ; columna derecha del rectangulo
	sub c			;c035   ; columna derecha del rectangulo - columna del rectangulo
	ld (0e112h),a		;c036   ; guarda columnas del rectangulo
	ld a,(0dddfh)		;c039   ; fila del rectangulo
	ld b,a			;c03c   ; fila del rectangulo, a B
	ld a,(0e119h)		;c03d   ; fila de abajo del rectangulo
	sub b			;c040   ; fila de abajo del rectangulo - fila del rectangulo
	ld (0e11ah),a		;c041   ; guarda filas del rectangulo
	inc a			;c044   ; fila de abajo del rectangulo - fila del rectangulo + 1
	add a,a			;c045   ; fila de abajo del rectangulo - fila del + fila de abajo del rectangulo - fila del
	add a,a			;c046   ; fila de abajo del rectangulo + fila de + fila de abajo del rectangulo + fila de
	add a,a			;c047   ; fila de abajo del rectangulo + fila de + fila de abajo del rectangulo + fila de
	ld de,(0e112h)		;c048   ; columnas del rectangulo
	ld d,000h		;c04c   ; D a cero: solo cuenta E
	call multiplica		;c04e   ; HL = A x DE
	ld c,l			;c051   ; el producto, byte bajo, a C
	ld b,h			;c052   ; el producto, byte alto, a B
	push bc			;c053   ; guarda BC: el bucle lo gasta
	ld hl,0e11fh		;c054   ; el mapa anterior, y el sitio donde se montan las figuras
	ld de,0e120h		;c057   ; el sitio donde se montan las figuras, una despues
	ld (hl),000h		;c05a   ; 0, en el mapa anterior
	ldir		;c05c   ; copia el mapa anterior en: el sitio donde se montan las figuras
	pop bc			;c05e   ; BC otra vez: los colores de lo que se monta
	ld hl,0e21fh		;c05f   ; los colores de lo que se monta
	ld de,0e220h		;c062   ; los colores de lo que se monta, una despues
	ld (hl),0f0h		;c065   ; 0xF0, en los colores de lo que se monta
	ldir		;c067   ; copia los colores de lo que se monta en: los colores de lo que se monta
	or a			;c069   ; sin acarreo; Z si A es cero
	ret			;c06a   ; fin de rectangulo
rectangulo_4:
	scf			;c06b   ; acarreo: rectangulo dice que no
	ret			;c06c   ; sale con acarreo de rectangulo
estampa:		; Estampa la figura linea a linea
	ld iy,00002h		;c06d   ; los colores van detras de los dos bytes del tamano
	ld de,(0dddch)		;c071   ; los colores de la figura
	add iy,de		;c075   ; IY + DE
	ld de,(0ddd8h)		;c077   ; el dibujo de la figura
	ld bc,(0dddah)		;c07b   ; ancho y alto de la figura
	ld (0e110h),bc		;c07f   ; guarda ancho y alto que tenia la figura
estampa_1:
	push bc			;c083   ; guarda BC mientras llama a linea_de_figura
	push hl			;c084   ; guarda HL mientras llama a linea_de_figura
	call linea_de_figura		;c085   ; una fila de puntos
	inc iy		;c088   ; IY al byte siguiente
	pop hl			;c08a   ; HL otra vez: lineas hasta la loseta siguiente
	ld a,(0e117h)		;c08b   ; lineas hasta la loseta siguiente
	dec a			;c08e   ; lineas hasta la loseta siguiente - 1
	jr nz,estampa_2		;c08f   ; no: adelante, a 0xC0A7: lineas hasta la loseta siguiente
	ld hl,(0e115h)		;c091   ; a la loseta de debajo
	ld bc,(0e113h)		;c094   ; columnas del rectangulo, por ocho
	ld b,000h		;c098   ; 0 vueltas
	add hl,bc			;c09a   ; donde se estampa + BC
	ld (0e115h),hl		;c09b   ; guarda donde se estampa
	ld a,008h		;c09e   ; 8, para lineas hasta la loseta siguiente
	ld (0e117h),a		;c0a0   ; guarda lineas hasta la loseta siguiente
	pop bc			;c0a3   ; BC otra vez, como en 0xC083
	djnz estampa_1		;c0a4   ; repite desde 0xC083, B vueltas: una fila de puntos
	ret			;c0a6   ; fin de estampa
estampa_2:
	ld (0e117h),a		;c0a7   ; guarda lineas hasta la loseta siguiente
	inc hl			;c0aa   ; HL al byte siguiente, para la proxima
	pop bc			;c0ab   ; saca BC, que se guardo antes de llegar aqui
	djnz estampa_1		;c0ac   ; repite desde 0xC083, B vueltas: una fila de puntos
	ret			;c0ae   ; fin de estampa
linea_de_figura:		; Una linea de puntos de la figura, con su color
	ld b,c			;c0af   ; las losetas de ancho
	ld c,008h		;c0b0   ; ocho puntos por loseta
	ld a,(0e114h)		;c0b2   ; 4 si la figura va corrida media loseta
	or a			;c0b5   ; 4 si la figura va corrida media loseta: es cero?
	jr nz,linea_de_figura_3		;c0b6   ; no: adelante, a 0xC0CF: la tinta de esa linea
	ld a,(iy+000h)		;c0b8   ; la tinta de esa linea
	ex af,af'			;c0bb   ; guarda A en el otro juego
linea_de_figura_1:
	ld a,(de)			;c0bc   ; lee el byte que toca
	or a			;c0bd   ; A es cero?
	jr z,linea_de_figura_2		;c0be   ; si: adelante, a 0xC0C6: la cuenta
	ld (hl),a			;c0c0   ; lo guarda donde apunta HL
	inc h			;c0c1   ; a los colores, 256 bytes mas alla
	ex af,af'			;c0c2   ; recupera el A guardado: de vuelta al dibujo
	ld (hl),a			;c0c3   ; lo guarda donde apunta HL: a los colores, 256 bytes mas alla
	ex af,af'			;c0c4   ; guarda A en el otro juego: de vuelta al dibujo
	dec h			;c0c5   ; de vuelta al dibujo
linea_de_figura_2:
	ld a,b			;c0c6   ; guarda la cuenta
	ld b,000h		;c0c7   ; 0 vueltas
	add hl,bc			;c0c9   ; a la loseta de la derecha
	ld b,a			;c0ca   ; la cuenta de losetas
	inc de			;c0cb   ; DE al byte siguiente, para la proxima
	djnz linea_de_figura_1		;c0cc   ; la siguiente
	ret			;c0ce   ; fin de linea_de_figura
linea_de_figura_3:
	ld a,(iy+000h)		;c0cf   ; la tinta de esa linea
	ex af,af'			;c0d2   ; recupera el A guardado: aun no sobra nada de la loseta anterior
	exx			;c0d3   ; cambia al otro juego de registros: aun no sobra nada de la loseta anterior
	ld e,000h		;c0d4   ; aun no sobra nada de la loseta anterior
	exx			;c0d6   ; vuelve a los de antes: C a cero: ahi entra lo que sobra
linea_de_figura_4:
	ld a,(de)			;c0d7   ; lee el byte que toca
	exx			;c0d8   ; cambia al otro juego de registros: C a cero: ahi entra lo que sobra
	ld c,000h		;c0d9   ; C a cero: ahi entra lo que sobra
	rra			;c0db   ; A: a la derecha: el bit 0 sale al acarreo
	rr c		;c0dc   ; C a cero: ahi entra lo que sobra: a la derecha, con el acarreo
	rra			;c0de   ; A: a la derecha: el bit 0 sale al acarreo
	rr c		;c0df   ; C a cero: ahi entra lo que sobra: a la derecha, con el acarreo
	rra			;c0e1   ; A: a la derecha: el bit 0 sale al acarreo
	rr c		;c0e2   ; C a cero: ahi entra lo que sobra: a la derecha, con el acarreo
	rra			;c0e4   ; A: a la derecha: el bit 0 sale al acarreo
	rr c		;c0e5   ; C a cero: ahi entra lo que sobra: a la derecha, con el acarreo
	or e			;c0e7   ; con lo que sobro de la anterior
	ld e,c			;c0e8   ; y guarda lo que sobra
	exx			;c0e9   ; vuelve a los de antes: a los colores, 256 bytes mas alla
	jr z,linea_de_figura_5		;c0ea   ; si: adelante, a 0xC0F2: la siguiente
	ld (hl),a			;c0ec   ; lo guarda donde apunta HL: y guarda lo que sobra
	inc h			;c0ed   ; a los colores, 256 bytes mas alla
	ex af,af'			;c0ee   ; guarda A en el otro juego: de vuelta al dibujo
	ld (hl),a			;c0ef   ; lo guarda donde apunta HL: a los colores, 256 bytes mas alla
	ex af,af'			;c0f0   ; recupera el A guardado: de vuelta al dibujo
	dec h			;c0f1   ; de vuelta al dibujo
linea_de_figura_5:
	inc de			;c0f2   ; la siguiente
	ld a,b			;c0f3   ; guarda la cuenta
	ld b,000h		;c0f4   ; 0 vueltas
	add hl,bc			;c0f6   ; a la loseta de la derecha
	ld b,a			;c0f7   ; la cuenta de losetas
	djnz linea_de_figura_4		;c0f8   ; repite desde 0xC0D7, B vueltas: C a cero: ahi entra lo que sobra
	exx			;c0fa   ; cambia al otro juego de registros: lo que sobro de la ultima
	ld a,e			;c0fb   ; lo que sobro de la ultima
	exx			;c0fc   ; vuelve a los de antes: cabia entera
	or a			;c0fd   ; C a cero: ahi entra lo que sobra: es cero?
	ret z			;c0fe   ; cabia entera
	ld (hl),a			;c0ff   ; lo guarda donde apunta HL: cabia entera
	inc h			;c100   ; a los colores, 256 bytes mas alla
	ex af,af'			;c101   ; guarda A en el otro juego: de vuelta al dibujo
	ld (hl),a			;c102   ; lo guarda donde apunta HL: a los colores, 256 bytes mas alla
	dec h			;c103   ; de vuelta al dibujo
	ret			;c104   ; fin de linea_de_figura
vuelca_rectangulo:		; Lleva a la VRAM lo montado
	call bordes_del_rectangulo		;c105   ; las filas que no empiezan o no acaban en loseta entera
	ld a,(0e11ah)		;c108   ; filas del rectangulo
	ld b,a			;c10b   ; filas del rectangulo, a B
	or a			;c10c   ; filas del rectangulo: es cero?
	ret z			;c10d   ; sale de vuelca_rectangulo si es cero
	di			;c10e   ; sin interrupciones mientras: al VDP
vuelca_rectangulo_1:
	push bc			;c10f   ; guarda BC: el bucle lo gasta
	push hl			;c110   ; guarda HL: el bucle lo gasta
	push hl			;c111   ; guarda HL: el bucle lo gasta
	ld a,e			;c112   ; la direccion de la VRAM, byte bajo
	out (099h),a		;c113   ; al VDP
	ld a,d			;c115   ; la direccion de la VRAM, byte alto
	and 03fh		;c116   ; solo 14 bits de direccion
	or 040h		;c118   ; escribir en la VRAM
	out (099h),a		;c11a   ; al VDP
	ld a,(0e110h)		;c11c   ; ancho y alto que tenia la figura
	ld b,a			;c11f   ; ancho y alto que tenia la figura, a B
vuelca_rectangulo_2:
	ld a,(hl)			;c120   ; los dibujos
	out (098h),a		;c121   ; a la VRAM
	inc hl			;c123   ; HL al byte siguiente, para la proxima
	djnz vuelca_rectangulo_2		;c124   ; repite desde 0xC120, B vueltas: los dibujos
	pop hl			;c126   ; los colores, 512 bytes mas alla
	inc h			;c127   ; del dibujo a los colores
	ld a,e			;c128   ; la direccion de la VRAM, byte bajo
	out (099h),a		;c129   ; al VDP
	ld a,d			;c12b   ; la direccion de la VRAM, byte alto
	and 03fh		;c12c   ; solo 14 bits de direccion
	or 060h		;c12e   ; A, con los bits de 0x60 puestos
	out (099h),a		;c130   ; al VDP
	ld a,(0e110h)		;c132   ; ancho y alto que tenia la figura
	ld b,a			;c135   ; ancho y alto que tenia la figura, a B
vuelca_rectangulo_3:
	ld a,(hl)			;c136   ; los dibujos
	out (098h),a		;c137   ; a la VRAM
	inc hl			;c139   ; HL al byte siguiente, para la proxima
	djnz vuelca_rectangulo_3		;c13a   ; repite desde 0xC136, B vueltas: los dibujos
	pop hl			;c13c   ; los colores, 512 bytes mas alla
	ld bc,(0e113h)		;c13d   ; columnas del rectangulo, por ocho
	ld b,000h		;c141   ; 0 vueltas
	add hl,bc			;c143   ; HL + BC
	inc d			;c144   ; 256 mas: la fila siguiente
	pop bc			;c145   ; BC otra vez, como en 0xC10F
	djnz vuelca_rectangulo_1		;c146   ; repite desde 0xC10F, B vueltas: al VDP
	ei			;c148   ; vuelven las interrupciones, y con ellas la musica
	ret			;c149   ; fin de vuelca_rectangulo
bordes_del_rectangulo:		; Las filas que no empiezan o no acaban en loseta entera
	ld hl,0e11fh		;c14a   ; el mapa anterior, y el sitio donde se montan las figuras
	ld (0c252h),hl		;c14d   ; guarda donde empieza lo montado
	ld a,(0c24fh)		;c150   ; lineas que coge la fila partida
	and 007h		;c153   ; lineas que coge la fila partida: solo los bits de 7
	jr z,bordes_del_rectangulo_4		;c155   ; si: adelante, a 0xC1C5: linea de abajo del rectangulo
	ld c,a			;c157   ; lineas que coge la fila partida, a C
	ex af,af'			;c158   ; guarda A en el otro juego: columnas del rectangulo, por ocho
	ld de,(0e113h)		;c159   ; columnas del rectangulo, por ocho
	ld d,000h		;c15d   ; D a cero: solo cuenta E
	add hl,de			;c15f   ; el mapa anterior + DE
	ld (0c252h),hl		;c160   ; guarda donde empieza lo montado
	ld a,(0e11ah)		;c163   ; filas del rectangulo
	dec a			;c166   ; filas del rectangulo - 1
	ld (0e11ah),a		;c167   ; guarda filas del rectangulo
	ld a,(0dddfh)		;c16a   ; fila del rectangulo
	ld h,a			;c16d   ; fila del rectangulo, a H
	inc a			;c16e   ; fila del rectangulo + 1
	ld (0dddfh),a		;c16f   ; guarda fila del rectangulo
	ld a,(0dddeh)		;c172   ; columna del rectangulo
	add a,a			;c175   ; x 8: columna del rectangulo
	add a,a			;c176   ; x 8: columna del rectangulo
	add a,a			;c177   ; x 8: columna del rectangulo
	ld l,a			;c178   ; columna del rectangulo + + + columna del, a L
	ex af,af'			;c179   ; recupera el A guardado: 0 vueltas
	ld b,000h		;c17a   ; 0 vueltas
	add hl,bc			;c17c   ; HL + BC
	ex de,hl			;c17d   ; HL pasa a DE: 0 vueltas
	ld hl,0e11fh		;c17e   ; el mapa anterior, y el sitio donde se montan las figuras
	add hl,bc			;c181   ; el mapa anterior + BC
	ld bc,(0c24fh)		;c182   ; lineas que coge la fila partida
	sub 008h		;c186   ; lineas que coge la fila partida - 8
	neg		;c188   ; lineas que coge la fila partida, con el signo cambiado
	ld (0c24fh),a		;c18a   ; guarda lineas que coge la fila partida
	di			;c18d   ; sin interrupciones mientras: al VDP
bordes_del_rectangulo_1:
	push bc			;c18e   ; guarda BC: el bucle lo gasta
	ld a,e			;c18f   ; la direccion de la VRAM, byte bajo
	out (099h),a		;c190   ; al VDP
	ld a,d			;c192   ; la direccion de la VRAM, byte alto
	and 03fh		;c193   ; escribir en la VRAM
	or 040h		;c195   ; escribir en la VRAM
	out (099h),a		;c197   ; al VDP
	ld bc,(0c24fh)		;c199   ; lineas que coge la fila partida
	ld b,c			;c19d   ; lineas que coge la fila partida, byte bajo, a B
	push hl			;c19e   ; guarda HL: el bucle lo gasta
	push hl			;c19f   ; guarda HL: el bucle lo gasta
bordes_del_rectangulo_2:
	ld a,(hl)			;c1a0   ; lee el mapa anterior, y el sitio donde se montan las figuras
	out (098h),a		;c1a1   ; a la VRAM
	inc hl			;c1a3   ; HL al byte siguiente de el mapa anterior
	djnz bordes_del_rectangulo_2		;c1a4   ; repite desde 0xC1A0, B vueltas: a la VRAM
	pop hl			;c1a6   ; HL otra vez: al VDP
	ld a,e			;c1a7   ; la direccion de la VRAM, byte bajo
	out (099h),a		;c1a8   ; al VDP
	ld a,d			;c1aa   ; la direccion de la VRAM, byte alto
	and 03fh		;c1ab   ; solo 14 bits de direccion
	or 060h		;c1ad   ; A, con los bits de 0x60 puestos
	out (099h),a		;c1af   ; al VDP
	ld b,c			;c1b1   ; las mismas lineas
	inc h			;c1b2   ; los colores, 256 bytes mas alla
bordes_del_rectangulo_3:
	ld a,(hl)			;c1b3   ; lee el byte que toca: a la VRAM
	out (098h),a		;c1b4   ; a la VRAM
	inc hl			;c1b6   ; HL al byte siguiente, para la proxima
	djnz bordes_del_rectangulo_3		;c1b7   ; repite desde 0xC1B3, B vueltas: a la VRAM
	pop hl			;c1b9   ; HL otra vez, como en 0xC19E
	ld bc,00008h		;c1ba   ; 8: para sumarlo
	add hl,bc			;c1bd   ; HL + 8: para sumarlo
	ex de,hl			;c1be   ; HL pasa a DE, y al reves
	add hl,bc			;c1bf   ; HL + 8: para sumarlo
	ex de,hl			;c1c0   ; HL pasa a DE, y al reves
	pop bc			;c1c1   ; BC otra vez: linea de abajo del rectangulo
	djnz bordes_del_rectangulo_1		;c1c2   ; repite desde 0xC18E, B vueltas: al VDP
	ei			;c1c4   ; vuelven las interrupciones, y con ellas la musica
bordes_del_rectangulo_4:
	ld a,(0c251h)		;c1c5   ; linea de abajo del rectangulo
	and 007h		;c1c8   ; linea de abajo del rectangulo: solo los bits de 7
	jr z,bordes_del_rectangulo_8		;c1ca   ; si: adelante, a 0xC237: columna del rectangulo
	push af			;c1cc   ; guarda A y banderas mientras llama a multiplica
	ld a,(0e11ah)		;c1cd   ; filas del rectangulo
	or a			;c1d0   ; filas del rectangulo: es cero?
	jr z,bordes_del_rectangulo_9		;c1d1   ; si: adelante, a 0xC24D
	dec a			;c1d3   ; filas del rectangulo - 1
	ld (0e11ah),a		;c1d4   ; guarda filas del rectangulo
	ld b,a			;c1d7   ; filas del rectangulo, a B
	ld a,(0dddfh)		;c1d8   ; fila del rectangulo
	add a,b			;c1db   ; fila del rectangulo + filas del rectangulo
	ld h,a			;c1dc   ; fila del rectangulo + filas del rectangulo, a H
	ld a,(0dddeh)		;c1dd   ; columna del rectangulo
	add a,a			;c1e0   ; x 8: columna del rectangulo
	add a,a			;c1e1   ; x 8: columna del rectangulo
	add a,a			;c1e2   ; x 8: columna del rectangulo
	ld l,a			;c1e3   ; columna del rectangulo + + + columna del, a L
	push hl			;c1e4   ; guarda HL, que saldra en DE
	ld de,(0e11ah)		;c1e5   ; filas del rectangulo
	ld d,000h		;c1e9   ; D a cero: solo cuenta E
	ld a,(0e113h)		;c1eb   ; columnas del rectangulo, por ocho
	call multiplica		;c1ee   ; HL = A x DE
	ld de,(0c252h)		;c1f1   ; donde empieza lo montado
	add hl,de			;c1f5   ; el producto + donde empieza lo montado
	pop de			;c1f6   ; DE, con lo que habia en HL
	ld bc,(0c24fh)		;c1f7   ; lineas que coge la fila partida
	pop af			;c1fb   ; A y banderas otra vez: lineas que coge la fila partida
	ld (0c24fh),a		;c1fc   ; guarda lineas que coge la fila partida
	di			;c1ff   ; sin interrupciones mientras: al VDP
bordes_del_rectangulo_5:
	push bc			;c200   ; guarda BC: el bucle lo gasta
	ld a,e			;c201   ; la direccion de la VRAM, byte bajo
	out (099h),a		;c202   ; al VDP
	ld a,d			;c204   ; la direccion de la VRAM, byte alto
	and 03fh		;c205   ; escribir en la VRAM
	or 040h		;c207   ; escribir en la VRAM
	out (099h),a		;c209   ; al VDP
	ld bc,(0c24fh)		;c20b   ; lineas que coge la fila partida
	ld b,c			;c20f   ; lineas que coge la fila partida, byte bajo, a B
	push hl			;c210   ; guarda HL: el bucle lo gasta
	push hl			;c211   ; guarda HL: el bucle lo gasta
bordes_del_rectangulo_6:
	ld a,(hl)			;c212   ; lee el byte que toca: a la VRAM
	out (098h),a		;c213   ; a la VRAM
	inc hl			;c215   ; HL al byte siguiente, para la proxima
	djnz bordes_del_rectangulo_6		;c216   ; repite desde 0xC212, B vueltas: a la VRAM
	pop hl			;c218   ; HL otra vez: al VDP
	ld a,e			;c219   ; la direccion de la VRAM, byte bajo
	out (099h),a		;c21a   ; al VDP
	ld a,d			;c21c   ; la direccion de la VRAM, byte alto
	and 03fh		;c21d   ; solo 14 bits de direccion
	or 060h		;c21f   ; A, con los bits de 0x60 puestos
	out (099h),a		;c221   ; al VDP
	ld b,c			;c223   ; las mismas lineas
	inc h			;c224   ; los colores, 256 bytes mas alla
bordes_del_rectangulo_7:
	ld a,(hl)			;c225   ; lee el byte que toca: a la VRAM
	out (098h),a		;c226   ; a la VRAM
	inc hl			;c228   ; HL al byte siguiente, para la proxima
	djnz bordes_del_rectangulo_7		;c229   ; repite desde 0xC225, B vueltas: a la VRAM
	pop hl			;c22b   ; HL otra vez, como en 0xC210
	ld bc,00008h		;c22c   ; 8: para sumarlo
	add hl,bc			;c22f   ; HL + 8: para sumarlo
	ex de,hl			;c230   ; HL pasa a DE, y al reves
	add hl,bc			;c231   ; HL + 8: para sumarlo
	ex de,hl			;c232   ; HL pasa a DE, y al reves
	pop bc			;c233   ; BC otra vez: columna del rectangulo
	djnz bordes_del_rectangulo_5		;c234   ; repite desde 0xC200, B vueltas: al VDP
	ei			;c236   ; vuelven las interrupciones, y con ellas la musica
bordes_del_rectangulo_8:
	ld a,(0dddeh)		;c237   ; columna del rectangulo
	ld c,a			;c23a   ; columna del rectangulo, a C
	ld a,(0dddfh)		;c23b   ; fila del rectangulo
	ld b,a			;c23e   ; fila del rectangulo, a B
	ld a,(0e113h)		;c23f   ; columnas del rectangulo, por ocho
	ld (0e110h),a		;c242   ; guarda ancho y alto que tenia la figura
	call dir_vram		;c245   ; HL, la direccion de la VRAM de la columna C y la fila B
	ex de,hl			;c248   ; HL pasa a DE: HL
	ld hl,(0c252h)		;c249   ; donde empieza lo montado
	ret			;c24c   ; fin de bordes_del_rectangulo
bordes_del_rectangulo_9:
	pop af			;c24d   ; saca A y banderas, que se guardo antes de llegar aqui
	ret			;c24e   ; fin de bordes_del_rectangulo

; ----------------------------------------------------------------------
; DATOS variables_dibujo: Lo que hace falta para las filas partidas; detras,
;   un resto que multiplica por 32
;   0xc24f..0xc25d  (14 bytes)
DATA_variables_dibujo:
	defb 000h,000h,000h,000h,000h,026h,000h,06fh,029h,029h,029h,029h,029h,0c9h	; c24f  .....&.o))))).

; ======================================================================
; CODIGO 0xc25d..0xc297  (58 bytes)
; ======================================================================


busca_dibujo:		; Del tipo y la postura, el dibujo y su tamano
	ld hl,05654h		;c25d   ; las figuras
	ld b,000h		;c260   ; B a cero: solo cuenta C
	sla c		;c262   ; dos bytes por tipo
	add hl,bc			;c264   ; las figuras + BC
	rla			;c265   ; dos bytes por postura
	ld c,a			;c266   ; dos bytes por postura
	ld a,(hl)			;c267   ; lee las figuras
	inc hl			;c268   ; HL al byte siguiente de las figuras
	ld h,(hl)			;c269   ; H, de las figuras
	ld l,a			;c26a   ; las figuras, a L
	add hl,bc			;c26b   ; HL + BC
	ld e,(hl)			;c26c   ; su dibujo
	inc hl			;c26d   ; HL al byte siguiente, que es el que toca
	ld d,(hl)			;c26e   ; D, byte alto de la direccion leida
	ex de,hl			;c26f   ; HL pasa a DE, y al reves
	ld e,(hl)			;c270   ; E, byte bajo de la direccion leida
	inc hl			;c271   ; HL al byte siguiente, que es el que toca
	ld d,(hl)			;c272   ; D, byte alto: el bit 7: de losetas
	inc hl			;c273   ; HL al byte siguiente, para la proxima
	ld a,(de)			;c274   ; lee el byte que toca: el bit 7: de losetas
	bit 7,a		;c275   ; el bit 7: de losetas
	jr nz,busca_dibujo_1		;c277   ; no: adelante, a 0xC286: el alto
	inc de			;c279   ; DE al byte siguiente: el alto
	res 2,(ix+000h)		;c27a   ; quita la marca: dibujo del reves
	ld a,(de)			;c27e   ; el alto
	ld b,a			;c27f   ; B, el alto
	inc de			;c280   ; DE al byte siguiente: el ancho
	ld a,(de)			;c281   ; el ancho
	ld c,a			;c282   ; C, el ancho
	dec de			;c283   ; DE, al byte de antes
	dec de			;c284   ; DE, al byte de antes
	ret			;c285   ; fin de busca_dibujo
busca_dibujo_1:
	ld a,(de)			;c286   ; el alto
	res 7,a		;c287   ; quita el bit 7 de las figuras
	ld b,a			;c289   ; B, el alto
	inc de			;c28a   ; DE al byte siguiente, que es el que toca
	ld a,(de)			;c28b   ; lee el byte que toca: C, el ancho
	ld c,a			;c28c   ; C, el ancho
	dec de			;c28d   ; DE, al byte de antes
	ex af,af'			;c28e   ; guarda A en el otro juego
	ret			;c28f   ; el bit del reves, en Z
mira_tecla:		; Fila A del teclado, teclas E: NZ si estan pulsadas
	call snsmat		;c290   ; una fila del teclado
	xor 0ffh		;c293   ; A, con los bits de 0xFF del reves
	and e			;c295   ; solo la tecla que se mira
	ret			;c296   ; fin de mira_tecla

; ----------------------------------------------------------------------
; DATOS restos_bs: Codigo que nadie llama: miraba la tecla BS
;   0xc297..0xc29d  (6 bytes)
DATA_restos_bs:
	defb 03eh,007h,01eh,020h,018h,0f3h	; c297

; ======================================================================
; CODIGO 0xc29d..0xc2a4  (7 bytes)
; ======================================================================


tecla_pausa:		; Fila 7, bit 4: STOP
	ld a,007h		;c29d   ; fila del teclado: 7
	ld e,010h		;c29f   ; bit de la tecla: 0x10
	jp mira_tecla		;c2a1   ; fila A del teclado, teclas E

; ----------------------------------------------------------------------
; DATOS restos_espacio: Codigo que nadie llama: miraba el espacio
;   0xc2a4..0xc2ab  (7 bytes)
DATA_restos_espacio:
	defb 03eh,008h,01eh,001h,0c3h,090h,0c2h	; c2a4

; ======================================================================
; CODIGO 0xc2ab..0xc309  (94 bytes)
; ======================================================================


tecla_s:		; Fila 5, bit 0: la S
	ld a,005h		;c2ab   ; fila del teclado: 5
	ld e,001h		;c2ad   ; bit de la tecla: 1
	jp mira_tecla		;c2af   ; fila A del teclado, teclas E
lee_mando:		; 0xDE51: los dos mandos, el cursor y las teclas de 0x5C0E
	xor a			;c2b2   ; A a cero, para el mando
	ld (0de51h),a		;c2b3   ; guarda el mando
	ld b,003h		;c2b6   ; el cursor y los dos mandos
lee_mando_1:
	push bc			;c2b8   ; guarda BC mientras llama a gtstck y suma_direccion
	ld a,b			;c2b9   ; el cursor y los dos mandos, a A
	dec a			;c2ba   ; el cursor y los dos mandos - 1
	call gtstck		;c2bb   ; la palanca del mando A
	or a			;c2be   ; la palanca esta quieta
	call nz,suma_direccion		;c2bf   ; anade la direccion A del mando
	pop bc			;c2c2   ; BC otra vez: el mando que toca
	ld a,b			;c2c3   ; el mando que toca
	dec a			;c2c4   ; 0, el cursor; 1 y 2, los mandos
	push bc			;c2c5   ; guarda BC mientras llama a gttrig y suma_disparo
	call gttrig		;c2c6   ; el disparo del mando A
	or a			;c2c9   ; sin pulsar
	call nz,suma_disparo		;c2ca   ; anade el disparo
	pop bc			;c2cd   ; BC otra vez: las seis teclas
	djnz lee_mando_1		;c2ce   ; repite desde 0xC2B8, 3 vueltas: la palanca del mando A
	ld hl,05c0eh		;c2d0   ; las seis teclas
	ld c,000h		;c2d3   ; aun no hay ninguna pulsada
	ld b,(hl)			;c2d5   ; cuantas son
lee_mando_2:
	inc hl			;c2d6   ; HL al byte siguiente: las teclas
	ld e,(hl)			;c2d7   ; las teclas
	inc hl			;c2d8   ; HL al byte siguiente: y su fila
	ld a,(hl)			;c2d9   ; y su fila
	rlc c		;c2da   ; un bit por tecla
	push bc			;c2dc   ; guarda BC mientras llama a mira_tecla
	push hl			;c2dd   ; guarda HL mientras llama a mira_tecla
	call mira_tecla		;c2de   ; fila A del teclado, teclas E
	pop hl			;c2e1   ; HL otra vez: pulsada
	pop bc			;c2e2   ; BC otra vez: pulsada
	jr z,lee_mando_3		;c2e3   ; si: adelante, a 0xC2E7: el mando
	set 0,c		;c2e5   ; pulsada
lee_mando_3:
	djnz lee_mando_2		;c2e7   ; repite desde 0xC2D6, B vueltas: las teclas
	ld a,(0de51h)		;c2e9   ; el mando
	or c			;c2ec   ; junta mandos y teclas
	ld (0de51h),a		;c2ed   ; guarda el mando
	ret			;c2f0   ; fin de lee_mando
suma_direccion:		; Anade la direccion A del mando
	ld hl,lc308h		;c2f1   ; una antes de los bits de las direcciones
	ld b,a			;c2f4   ; cuenta hasta la direccion
suma_direccion_1:
	inc hl			;c2f5   ; HL al byte siguiente: sus bits
	djnz suma_direccion_1		;c2f6   ; repite desde 0xC2F5, B vueltas: el mando
	ld a,(0de51h)		;c2f8   ; el mando
	or (hl)			;c2fb   ; sus bits
	ld (0de51h),a		;c2fc   ; guarda el mando
	ret			;c2ff   ; fin de suma_direccion
suma_disparo:		; Anade el disparo
	ld a,(0de51h)		;c300   ; el mando
	set 4,a		;c303   ; bit 4: disparo
	ld (0de51h),a		;c305   ; guarda el mando
L_C308:
	ret			;c308   ; fin de suma_disparo

; ----------------------------------------------------------------------
; DATOS direcciones: Los bits del mando de las ocho direcciones de la palanca
;   0xc309..0xc311  (8 bytes)
DATA_direcciones:
	defb 001h,009h,008h,00ah,002h,006h,004h,005h	; c309  ........

; ======================================================================
; CODIGO 0xc311..0xc32d  (28 bytes)
; ======================================================================


pon_pantalla:		; SCREEN 2 y sprites de 16 x 16
	ld a,001h		;c311   ; borde negro
	ld (0f3ebh),a		;c313   ; guarda el color del borde
	call chgclr		;c316   ; cambia los colores
	ld a,(0f3e0h)		;c319   ; el registro 1 del VDP, en la copia de la BIOS
	or 002h		;c31c   ; el registro 1 del VDP, en la copia de la BIOS, con los bits de 2 puestos
	ld (0f3e0h),a		;c31e   ; guarda el registro 1 del VDP, en la copia de la BIOS
	ld a,002h		;c321   ; SCREEN 2
	jp chgmod		;c323   ; cambia de pantalla
dir_vram:		; HL, la direccion de la VRAM de la columna C y la fila B
	ld h,b			;c326   ; la fila, por 256
	ld a,c			;c327   ; la columna
	add a,a			;c328   ; x 8: la columna
	add a,a			;c329   ; x 8: la columna
	add a,a			;c32a   ; x 8: la columna
	ld l,a			;c32b   ; por ocho
	ret			;c32c   ; fin de dir_vram

; ----------------------------------------------------------------------
; DATOS restos_biblioteca: Codigo que nadie llama: quitar sprites, repintar
;   una ficha y una barra horizontal
;   0xc32d..0xc3cc  (159 bytes)
DATA_restos_biblioteca:
	defb 026h,000h,068h,029h,029h,029h,029h,029h,006h,000h,009h,011h,069h,0deh,019h,0c9h	; c32d  &.h)))))....i...
	defb 07bh,0bch,038h,002h,07dh,0bah,03fh,0c9h,006h,020h,021h,000h,01bh,03eh,0d1h,011h	; c33d  {.8.}.?.. !..>..
	defb 004h,000h,0cdh,0a6h,0c4h,019h,010h,0fah,0ddh,021h,03ch,0dch,0ddh,0cbh,000h,07eh	; c34d  .........!<....~
	defb 0c4h,06ch,0c3h,011h,021h,000h,0ddh,019h,0ddh,07eh,000h,03ch,020h,0eeh,0c9h,0ddh	; c35d  .l..!....~.< ...
	defb 0cbh,000h,056h,0c8h,0ddh,046h,003h,0ddh,04eh,002h,0cdh,02dh,0c3h,0ddh,046h,011h	; c36d  ..V..F..N..-..F.
	defb 004h,004h,0ddh,04eh,012h,0cbh,039h,0cbh,039h,0cbh,039h,00ch,00ch,011h,020h,000h	; c37d  ...N..9.9.9... .
	defb 03eh,0ffh,0c5h,0e5h,077h,023h,010h,0fch,001h,0c9h,0e0h,0b7h,0edh,042h,030h,007h	; c38d  >...w#.......B0.
	defb 0e1h,019h,0c1h,00dh,020h,0ech,0c9h,0e1h,0c1h,0c9h,000h,0c0h,0f0h,0fch,0afh,011h	; c39d  .... ...........
	defb 007h,000h,0f5h,0b8h,020h,003h,079h,018h,005h,03eh,0ffh,038h,001h,03ch,0f5h,0cdh	; c3ad  .... .y..>.8.<..
	defb 0a6h,0c4h,023h,0f1h,0cdh,0a6h,0c4h,019h,0f1h,03ch,0feh,00fh,020h,0e4h,0c9h	; c3bd  ..#......<.. ..

; ======================================================================
; CODIGO 0xc3cc..0xc462  (150 bytes)
; ======================================================================


pinta_cambios:		; Pinta las losetas que han cambiado
	di			;c3cc   ; sin interrupciones mientras: el mapa de losetas, una antes
	ld ix,0de68h		;c3cd   ; el mapa de losetas, una antes
	ld iy,0e11eh		;c3d1   ; el mapa anterior, una antes
	ld de,00000h		;c3d5   ; la primera loseta de la pantalla
	ld bc,00220h		;c3d8   ; 544 losetas: 17 filas
pinta_cambios_1:
	push bc			;c3db   ; a la loseta siguiente
	inc iy		;c3dc   ; IY al byte siguiente: la loseta que hay pintada
	inc ix		;c3de   ; IX al byte siguiente: la loseta que hay pintada
	ld a,(iy+000h)		;c3e0   ; la loseta que hay pintada
	ld l,(ix+000h)		;c3e3   ; la loseta del mapa
	cp l			;c3e6   ; la misma: no se pinta
	jr z,pinta_cambios_4		;c3e7   ; la misma: no se pinta
	ld h,000h		;c3e9   ; H a cero, para multiplicar solo L
	add hl,hl			;c3eb   ; x 8: la misma: no se pinta
	add hl,hl			;c3ec   ; x 8: la misma: no se pinta
	add hl,hl			;c3ed   ; x 8: la misma: no se pinta
	ld bc,0843fh		;c3ee   ; su dibujo
	add hl,bc			;c3f1   ; HL + los dibujos de las losetas
	push hl			;c3f2   ; guarda HL: el bucle lo gasta
	ld a,e			;c3f3   ; la direccion de la VRAM, byte bajo
	out (099h),a		;c3f4   ; al VDP
	ld a,d			;c3f6   ; la direccion de la VRAM, byte alto
	and 03fh		;c3f7   ; solo 14 bits de direccion
	or 040h		;c3f9   ; escribir en la VRAM
	out (099h),a		;c3fb   ; al VDP
	ld b,008h		;c3fd   ; 8 vueltas
pinta_cambios_2:
	ld a,(hl)			;c3ff   ; un byte de dibujo
	out (098h),a		;c400   ; a la VRAM
	inc hl			;c402   ; HL al byte siguiente, para la proxima
	djnz pinta_cambios_2		;c403   ; repite desde 0xC3FF, 8 vueltas: un byte de dibujo
	pop hl			;c405   ; HL otra vez: 8 vueltas
	ld b,008h		;c406   ; 8 vueltas
	ld a,b			;c408   ; sus colores, 0x800 mas alla
	add a,h			;c409   ; 8 vueltas + H
	ld h,a			;c40a   ; HL + 0x800: los colores
	ld a,e			;c40b   ; la direccion de la VRAM, byte bajo
	out (099h),a		;c40c   ; al VDP
	ld a,d			;c40e   ; la direccion de la VRAM, byte alto
	set 5,a		;c40f   ; + 0x2000: la tabla de colores
	and 03fh		;c411   ; solo 14 bits de direccion
	or 040h		;c413   ; bit 6: es para escribir
	out (099h),a		;c415   ; al VDP
pinta_cambios_3:
	ld a,(hl)			;c417   ; lee el byte que toca: a la VRAM
	out (098h),a		;c418   ; a la VRAM
	inc hl			;c41a   ; HL al byte siguiente, para la proxima
	djnz pinta_cambios_3		;c41b   ; repite desde 0xC417, B vueltas: a la VRAM
pinta_cambios_4:
	ld a,008h		;c41d   ; ocho bytes por loseta
	add a,e			;c41f   ; ocho bytes por loseta + la primera loseta de la pantalla
	ld e,a			;c420   ; el dibujo siguiente
	jr nc,pinta_cambios_5		;c421   ; no: adelante, a 0xC424: queda mapa
	inc d			;c423   ; el acarreo pasa a D
pinta_cambios_5:
	pop bc			;c424   ; BC otra vez: queda mapa
	dec bc			;c425   ; BC, al byte de antes
	ld a,c			;c426   ; queda mapa?
	or b			;c427   ; queda alguna?
	jr nz,pinta_cambios_1		;c428   ; no: atras, a 0xC3DB: a la loseta siguiente
	ei			;c42a   ; vuelven las interrupciones, y con ellas la musica
	ret			;c42b   ; fin de pinta_cambios
pon_letra:		; Una letra, con su color, en la columna B y la fila C
	push hl			;c42c   ; guarda HL mientras llama a vuelca
	push de			;c42d   ; guarda DE mientras llama a vuelca
	push bc			;c42e   ; guarda BC mientras llama a vuelca
	push af			;c42f   ; guarda A y banderas: hace falta para otra cosa
	ld h,c			;c430   ; fila donde se escribe, a H
	ld a,b			;c431   ; columna donde se escribe, a A
	add a,a			;c432   ; columna donde se escribe + columna donde se escribe
	add a,a			;c433   ; columna donde se escribe + columna + columna donde se escribe + columna
	add a,a			;c434   ; columna donde se escribe + + columna + columna donde se escribe + + columna
	ld l,a			;c435   ; columna donde se escribe + + + columna donde se, a L
	ex de,hl			;c436   ; HL pasa a DE, y al reves
	pop af			;c437   ; A y banderas otra vez: el sitio del espacio en el juego de letras
	cp 020h		;c438   ; 0x20?
	jr nz,pon_letra_1		;c43a   ; no: adelante, a 0xC43E: que letra es
	ld a,040h		;c43c   ; el sitio del espacio en el juego de letras
pon_letra_1:
	sub 030h		;c43e   ; el sitio del espacio en el juego de letras - 0x30
	ld l,a			;c440   ; que letra es
	ld h,000h		;c441   ; H a cero, para multiplicar solo L
	add hl,hl			;c443   ; HL x 2, y quedan 2
	add hl,hl			;c444   ; x 8: que letra es
	add hl,hl			;c445   ; x 8: que letra es
	ld bc,0c4e2h		;c446   ; su dibujo
	add hl,bc			;c449   ; HL + los dibujos de las letras
	ld bc,00008h		;c44a   ; cuantos bytes: 8
	push hl			;c44d   ; guarda HL mientras llama a vuelca
	call vuelca		;c44e   ; BC bytes de HL a la VRAM
	pop hl			;c451   ; HL otra vez, como en 0xC44D
	set 5,d		;c452   ; pone el bit 5 de D
	ld bc,00160h		;c454   ; 352: para sumarlo
	add hl,bc			;c457   ; HL + 352: para sumarlo
	ld bc,00008h		;c458   ; cuantos bytes: 8
	call vuelca		;c45b   ; BC bytes de HL a la VRAM
	pop bc			;c45e   ; BC otra vez, como en 0xC42E
	pop de			;c45f   ; DE otra vez, como en 0xC42D
	pop hl			;c460   ; HL otra vez, como en 0xC42C
	ret			;c461   ; fin de pon_letra

; ----------------------------------------------------------------------
; DATOS restos_bios_2: Codigo que nadie llama: DISSCR y ENASCR
;   0xc462..0xc46e  (12 bytes)
DATA_restos_bios_2:
	defb 0ddh,021h,041h,000h,018h,078h,0ddh,021h,044h,000h,018h,072h	; c462  .!A..x.!D..r

; ======================================================================
; CODIGO 0xc46e..0xc4a0  (50 bytes)
; ======================================================================


llena_vram_a:		; BC bytes de VRAM con A
	di			;c46e   ; sin interrupciones mientras: al VDP
	push af			;c46f   ; guarda A y banderas: hace falta para otra cosa (al VDP)
	ld a,l			;c470   ; direccion de la VRAM: 0, byte bajo, a A
	out (099h),a		;c471   ; al VDP
	ld a,h			;c473   ; direccion de la VRAM: 0, byte alto, a A
	and 03fh		;c474   ; solo 14 bits de direccion
	or 040h		;c476   ; bit 6: es para escribir
	out (099h),a		;c478   ; al VDP
	pop af			;c47a   ; A y banderas otra vez: con que se llena
	ex (sp),hl			;c47b   ; tiempo muerto: el VDP no va mas deprisa
	ex (sp),hl			;c47c   ; tiempo muerto: el VDP no va mas deprisa
	ld l,a			;c47d   ; con que se llena
llena_vram_a_1:
	ld a,l			;c47e   ; otra vez el mismo byte
	out (098h),a		;c47f   ; a la VRAM
	dec bc			;c481   ; BC, una vuelta menos
	ld a,b			;c482   ; queda algo en BC?
	or c			;c483   ; cero si los dos bytes de BC lo son
	jr nz,llena_vram_a_1		;c484   ; no: atras, a 0xC47E: otra vez el mismo byte
	ei			;c486   ; vuelven las interrupciones, y con ellas la musica
	ret			;c487   ; fin de llena_vram_a
vuelca:		; BC bytes de HL a la VRAM
	di			;c488   ; sin interrupciones mientras: al VDP
	ld a,e			;c489   ; la direccion de la VRAM, byte bajo
	out (099h),a		;c48a   ; al VDP
	ld a,d			;c48c   ; la direccion de la VRAM, byte alto
	and 03fh		;c48d   ; solo 14 bits de direccion
	or 040h		;c48f   ; escribir en la VRAM
	out (099h),a		;c491   ; al VDP
	ex (sp),hl			;c493   ; tiempo muerto: el VDP no va mas deprisa
	ex (sp),hl			;c494   ; tiempo muerto: el VDP no va mas deprisa
vuelca_1:
	ld a,(hl)			;c495   ; lee el byte que toca: a la VRAM
	out (098h),a		;c496   ; a la VRAM
	inc hl			;c498   ; HL al byte siguiente, para la proxima
	dec bc			;c499   ; BC, al byte de antes
	ld a,c			;c49a   ; quedan bytes?
	or b			;c49b   ; cero si no queda ninguno
	jr nz,vuelca_1		;c49c   ; no: atras, a 0xC495: a la VRAM
	ei			;c49e   ; vuelven las interrupciones, y con ellas la musica
	ret			;c49f   ; fin de vuelca

; ----------------------------------------------------------------------
; DATOS restos_bios_3: Codigo que nadie llama: LDIRMV
;   0xc4a0..0xc4a6  (6 bytes)
DATA_restos_bios_3:
	defb 0ddh,021h,059h,000h,018h,03ah	; c4a0

; ======================================================================
; CODIGO 0xc4a6..0xc4d4  (46 bytes)
; ======================================================================


un_byte_a_vram:		; A en la direccion HL de la VRAM
	di			;c4a6   ; sin interrupciones mientras: la direccion, byte bajo
	push af			;c4a7   ; guarda A y banderas: hace falta para otra cosa (la direccion, byte bajo)
	ld a,l			;c4a8   ; la direccion, byte bajo
	out (099h),a		;c4a9   ; al VDP
	ld a,h			;c4ab   ; la direccion, byte alto
	and 03fh		;c4ac   ; solo 14 bits de direccion
	or 040h		;c4ae   ; bit 6: es para escribir
	out (099h),a		;c4b0   ; al VDP
	pop af			;c4b2   ; A y banderas otra vez: a la VRAM
	ex (sp),hl			;c4b3   ; tiempo muerto: el VDP no va mas deprisa
	ex (sp),hl			;c4b4   ; tiempo muerto: el VDP no va mas deprisa
	out (098h),a		;c4b5   ; a la VRAM
	ei			;c4b7   ; vuelven las interrupciones, y con ellas la musica
	ret			;c4b8   ; fin de un_byte_a_vram
lee_vram:		; A, el byte HL de la VRAM
	di			;c4b9   ; sin interrupciones mientras: la direccion, byte bajo
	ld a,l			;c4ba   ; la direccion, byte bajo
	out (099h),a		;c4bb   ; al VDP
	ld a,h			;c4bd   ; la direccion, byte alto
	and 03fh		;c4be   ; solo 14 bits de direccion
	out (099h),a		;c4c0   ; al VDP
	ex (sp),hl			;c4c2   ; tiempo muerto: el VDP no va mas deprisa
	ex (sp),hl			;c4c3   ; tiempo muerto: el VDP no va mas deprisa
	in a,(098h)		;c4c4   ; a la VRAM
	ei			;c4c6   ; vuelven las interrupciones, y con ellas la musica
	ret			;c4c7   ; fin de lee_vram
chgmod:		; Cambia de pantalla
	jp 0005fh		;c4c8   ; BIOS CHGMOD - Switches to given screen mode | cambia de pantalla
chgclr:		; Cambia los colores
	jp 00062h		;c4cb   ; BIOS CHGCLR - Changes the screen colors | cambia los colores
gtstck:		; La palanca del mando A
	jp 000d5h		;c4ce   ; BIOS GTSTCK - Returns the joystick status | la palanca del mando
gttrig:		; El disparo del mando A
	jp 000d8h		;c4d1   ; BIOS GTTRIG - Returns current trigger status | el disparo del mando

; ----------------------------------------------------------------------
; DATOS restos_bios_4: Codigo que nadie llama: WRTVDP, CHSNS y CHGET
;   0xc4d4..0xc4dd  (9 bytes)
DATA_restos_bios_4:
	defb 0c3h,047h,000h,0c3h,09ch,000h,0c3h,09fh,000h	; c4d4  .G.......

; ======================================================================
; CODIGO 0xc4dd..0xc4e2  (5 bytes)
; ======================================================================


snsmat:		; Una fila del teclado
	jp 00141h		;c4dd   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix | lee una fila del teclado
salta_ix:		; jp (ix)
	jp (ix)		;c4e0   ; la rutina que diga IX

; ----------------------------------------------------------------------
; DATOS letras: Los dibujos de las letras
;   0xc4e2..0xc642  (352 bytes)
DATA_letras:
	defb 038h,06ch,06ch,06ch,06ch,06ch,038h,000h,018h,038h,038h,018h,018h,018h,03ch,000h	; c4e2  8lllll8..88...<.
	defb 038h,04ch,00ch,018h,030h,064h,07ch,000h,038h,04ch,00ch,018h,00ch,04ch,038h,000h	; c4f2  8L..0d|.8L...L8.
	defb 06ch,06ch,06ch,06ch,07eh,00ch,01eh,000h,07ch,060h,078h,01ch,00ch,04ch,038h,000h	; c502  llll~...|`x..L8.
	defb 038h,064h,060h,078h,06ch,06ch,038h,000h,07ch,04ch,018h,030h,030h,030h,030h,000h	; c512  8d`xll8.|L.0000.
	defb 038h,06ch,06ch,038h,06ch,06ch,038h,000h,038h,06ch,06ch,03ch,00ch,04ch,038h,000h	; c522  8ll8ll8.8ll<.L8.
	defb 000h,0c0h,0c0h,000h,000h,0c0h,0c0h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c532  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c542  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c552  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,038h,06ch,06ch,06ch,07ch,06ch,06ch,000h	; c562  ........8lll|ll.
	defb 078h,06ch,06ch,078h,06ch,06ch,078h,000h,038h,064h,060h,060h,060h,064h,038h,000h	; c572  xllxllx.8d```d8.
	defb 078h,06ch,06ch,06ch,06ch,06ch,078h,000h,07ch,060h,060h,078h,060h,060h,07ch,000h	; c582  xlllllx.|``x``|.
	defb 07ch,060h,060h,078h,060h,060h,060h,000h,038h,064h,060h,060h,06ch,064h,038h,000h	; c592  |``x```.8d``ld8.
	defb 06ch,06ch,06ch,07ch,06ch,06ch,06ch,000h,03ch,018h,018h,018h,018h,018h,03ch,000h	; c5a2  lll|lll.<.....<.
	defb 03ch,02ch,00ch,00ch,00ch,04ch,038h,000h,06ch,06ch,068h,070h,068h,06ch,06ch,000h	; c5b2  <,...L8.llhphll.
	defb 060h,060h,060h,060h,060h,060h,07ch,000h,06ch,07ch,07ch,06ch,06ch,06ch,06ch,000h	; c5c2  ``````|.l||llll.
	defb 078h,06ch,06ch,06ch,06ch,06ch,06ch,000h,038h,06ch,06ch,06ch,06ch,06ch,038h,000h	; c5d2  xllllll.8lllll8.
	defb 078h,06ch,06ch,06ch,078h,060h,060h,000h,038h,06ch,06ch,06ch,07ch,038h,00eh,000h	; c5e2  xlllx``.8lll|8..
	defb 078h,06ch,06ch,06ch,078h,06ch,06ch,000h,038h,064h,060h,038h,00ch,04ch,038h,000h	; c5f2  xlllxll.8d`8.L8.
	defb 07eh,018h,018h,018h,018h,018h,018h,000h,06ch,06ch,06ch,06ch,06ch,06ch,038h,000h	; c602  ~.......llllll8.
	defb 06ch,06ch,06ch,06ch,06ch,038h,010h,000h,0d6h,0d6h,0d6h,0d6h,0d6h,07ch,028h,000h	; c612  lllll8.......|(.
	defb 06ch,06ch,028h,010h,028h,06ch,06ch,000h,06ch,06ch,06ch,03ch,00ch,04ch,038h,000h	; c622  ll(.(ll.lll<.L8.
	defb 07ch,004h,00ch,018h,030h,060h,07ch,000h,0ffh,001h,001h,001h,011h,001h,001h,000h	; c632  |...0`|.........

; ----------------------------------------------------------------------
; DATOS colores_letras: Sus colores
;   0xc642..0xc7a2  (352 bytes)
DATA_colores_letras:
	defb 080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h	; c642  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h	; c652  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h	; c662  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h	; c672  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h	; c682  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; c692  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; c6a2  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; c6b2  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,050h,050h,070h,060h,080h,090h,0a0h,0a0h	; c6c2  ........PPp`....
	defb 050h,050h,070h,060h,080h,090h,0a0h,0a0h,050h,050h,070h,060h,080h,090h,0a0h,0a0h	; c6d2  PPp`....PPp`....
	defb 050h,050h,070h,060h,080h,090h,0a0h,0a0h,050h,050h,070h,060h,080h,090h,0a0h,0a0h	; c6e2  PPp`....PPp`....
	defb 050h,050h,070h,060h,080h,090h,0a0h,0a0h,050h,050h,070h,060h,080h,090h,0a0h,0a0h	; c6f2  PPp`....PPp`....
	defb 050h,050h,070h,060h,080h,090h,0a0h,0a0h,050h,050h,070h,060h,080h,090h,0a0h,0a0h	; c702  PPp`....PPp`....
	defb 050h,050h,070h,060h,080h,090h,0a0h,0a0h,050h,050h,070h,060h,080h,090h,0a0h,0a0h	; c712  PPp`....PPp`....
	defb 050h,050h,070h,060h,080h,090h,0a0h,0a0h,050h,050h,070h,060h,080h,090h,0a0h,0a0h	; c722  PPp`....PPp`....
	defb 050h,050h,070h,060h,080h,090h,0a0h,0a0h,050h,050h,070h,060h,080h,090h,0a0h,0a0h	; c732  PPp`....PPp`....
	defb 050h,050h,070h,060h,080h,090h,0a0h,0a0h,050h,050h,070h,060h,080h,090h,0a0h,0a0h	; c742  PPp`....PPp`....
	defb 050h,050h,070h,060h,080h,090h,0a0h,0a0h,050h,050h,070h,060h,080h,090h,0a0h,0a0h	; c752  PPp`....PPp`....
	defb 050h,050h,070h,060h,080h,090h,0a0h,0a0h,050h,050h,070h,060h,080h,090h,0a0h,0a0h	; c762  PPp`....PPp`....
	defb 050h,050h,070h,060h,080h,090h,0a0h,0a0h,050h,050h,070h,060h,080h,090h,0a0h,0a0h	; c772  PPp`....PPp`....
	defb 050h,050h,070h,060h,080h,090h,0a0h,0a0h,050h,050h,070h,060h,080h,090h,0a0h,0a0h	; c782  PPp`....PPp`....
	defb 050h,050h,070h,060h,080h,090h,0a0h,0a0h,0a4h,0a4h,0a4h,0a4h,0a4h,0a4h,0a4h,0a4h	; c792  PPp`............

; ----------------------------------------------------------------------
; DATOS silencio: Una partitura vacia
;   0xc7a2..0xc7a4  (2 bytes)
DATA_silencio:
	defb 000h,000h	; c7a2

; ----------------------------------------------------------------------
; DATOS ordenes_musica: La rutina de cada orden de la partitura, y una
;   envolvente que no hace nada
;   0xc7a4..0xc7bd  (25 bytes)
DATA_ordenes_musica:
	defb 00bh,0cah,015h,0cah,026h,0cah,06dh,0cah,093h,0cah,076h,0cah,0b0h,0cah,0bbh,0cah	; c7a4  ....&.m...v.....
	defb 0ceh,0cah,0e1h,0cah,0edh,0cah,012h,0cbh,080h	; c7b4  .........

; ======================================================================
; CODIGO 0xc7bd..0xcb49  (908 bytes)
; ======================================================================


pon_musica:		; HL, DE y BC, las tres partituras
	di			;c7bd   ; sin interrupciones mientras: borra los tres canales
	push hl			;c7be   ; guarda HL: el bucle lo gasta
	push de			;c7bf   ; guarda DE: el bucle lo gasta
	push bc			;c7c0   ; guarda BC: el bucle lo gasta
	ld hl,0e099h		;c7c1   ; borra los tres canales
	ld (hl),000h		;c7c4   ; 0, en el canal A
	ld de,0e09ah		;c7c6   ; el byte siguiente: asi el ldir lo llena todo de ceros
	ld bc,0004bh		;c7c9   ; 75 bytes
	ldir		;c7cc   ; copia el canal A en: el canal A, una despues
	ld a,0f8h		;c7ce   ; todos los tonos, sin ruido
	ld (0e0e5h),a		;c7d0   ; guarda la mezcla del PSG: registro 7
	pop bc			;c7d3   ; BC otra vez: canal A
	pop de			;c7d4   ; DE otra vez: canal A
	pop hl			;c7d5   ; HL otra vez: canal A
	ld a,000h		;c7d6   ; canal A
	call pon_canal		;c7d8   ; la partitura HL en el canal A
	push de			;c7db   ; DE pasa a HL
	pop hl			;c7dc   ; y ya esta en HL
	ld a,001h		;c7dd   ; canal B
	call pon_canal		;c7df   ; la partitura HL en el canal A
	push bc			;c7e2   ; BC pasa a HL
	pop hl			;c7e3   ; y ya esta en HL
	ld a,002h		;c7e4   ; canal C
	call pon_canal		;c7e6   ; la partitura HL en el canal A
	ei			;c7e9   ; vuelven las interrupciones, y con ellas la musica
	ret			;c7ea   ; fin de pon_musica
pon_efecto:		; Efecto en el canal que este libre
	xor a			;c7eb   ; A a cero, para Z si el canal A no esta sonando
	call canal_libre		;c7ec   ; Z si el canal A no esta sonando
	jp z,pon_canal		;c7ef   ; si: la partitura HL en el canal A
	inc a			;c7f2   ; el canal B
	call canal_libre		;c7f3   ; Z si el canal A no esta sonando
	jp z,pon_canal		;c7f6   ; si: la partitura HL en el canal A
	inc a			;c7f9   ; el canal C
	call canal_libre		;c7fa   ; Z si el canal A no esta sonando
	jp z,pon_canal		;c7fd   ; si: la partitura HL en el canal A
	ret			;c800   ; fin de pon_efecto
canal_libre:		; Z si el canal A no esta sonando
	ld c,a			;c801   ; C, el canal que se mira
	or a			;c802   ; A es cero?
	jr z,canal_libre_2		;c803   ; si: adelante, a 0xC816: el canal A
	dec a			;c805   ; 1: el canal B
	jr z,canal_libre_1		;c806   ; si: adelante, a 0xC80F: el canal B
	ld a,(0e0cbh)		;c808   ; el canal C
	bit 7,a		;c80b   ; bit 7 del canal C?
	ld a,c			;c80d   ; A, otra vez el canal
	ret			;c80e   ; fin de canal_libre
canal_libre_1:
	ld a,(0e0b2h)		;c80f   ; el canal B
	bit 7,a		;c812   ; bit 7 del canal B?
	ld a,c			;c814   ; A, otra vez el canal
	ret			;c815   ; fin de canal_libre
canal_libre_2:
	ld a,(0e099h)		;c816   ; el canal A
	bit 7,a		;c819   ; bit 7 del canal A?
	ld a,c			;c81b   ; A, otra vez el canal
	ret			;c81c   ; fin de canal_libre
pon_canal:		; La partitura HL en el canal A
	push ix		;c81d   ; guarda IX: hace falta para otra cosa (el canal A)
	push de			;c81f   ; guarda DE: hace falta para otra cosa (el canal A)
	or a			;c820   ; en que canal: 2: es cero?
	jr nz,pon_canal_1		;c821   ; no: adelante, a 0xC82C: 1: el canal B
	ld ix,0e099h		;c823   ; el canal A
	ld de,0e0e8h		;c827   ; la pila del canal A
	jr pon_canal_3		;c82a   ; adelante, a 0xC83F: por donde va la partitura
pon_canal_1:
	dec a			;c82c   ; 1: el canal B
	jr nz,pon_canal_2		;c82d   ; no: adelante, a 0xC838: el canal C
	ld ix,0e0b2h		;c82f   ; el canal B
	ld de,0e0f2h		;c833   ; la pila del canal B
	jr pon_canal_3		;c836   ; adelante, a 0xC83F: por donde va la partitura
pon_canal_2:
	ld ix,0e0cbh		;c838   ; el canal C
	ld de,0e0fch		;c83c   ; la pila del canal C
pon_canal_3:
	ld (ix+011h),l		;c83f   ; guarda por donde va la partitura
	ld (ix+012h),h		;c842   ; guarda la partitura, byte alto
	ld hl,0c7bch		;c845   ; una envolvente que no hace nada
	ld (ix+005h),l		;c848   ; guarda envolvente de volumen
	ld (ix+006h),h		;c84b   ; guarda envolvente de volumen, byte alto
	ld (ix+00bh),l		;c84e   ; guarda envolvente de tono
	ld (ix+00ch),h		;c851   ; guarda envolvente de tono, byte alto
	ld (ix+013h),e		;c854   ; guarda la pila del canal
	ld (ix+017h),e		;c857   ; guarda fondo de la pila
	ld (ix+014h),d		;c85a   ; guarda la pila, byte alto
	ld (ix+018h),d		;c85d   ; guarda fondo de la pila, byte alto
	xor a			;c860   ; A a cero, para estado del canal
	set 7,a		;c861   ; pone el bit 7 de A
	ld (ix+000h),a		;c863   ; guarda estado del canal
	xor a			;c866   ; A a cero, para lo que queda de nota
	ld (ix+003h),a		;c867   ; guarda lo que queda de nota
	ld (ix+004h),a		;c86a   ; guarda lo que queda, byte alto
	pop de			;c86d   ; DE otra vez, como en 0xC81F
	pop ix		;c86e   ; IX otra vez, como en 0xC81D
	ret			;c870   ; fin de pon_canal
toca:		; Un paso de los tres canales y sus registros del PSG
	push ix		;c871   ; guarda IX mientras llama a paso_canal y escribe_psg
	push iy		;c873   ; guarda IY mientras llama a paso_canal y escribe_psg
	ld ix,0e099h		;c875   ; el canal A
	ld a,001h		;c879   ; 1: el canal A
	call paso_canal		;c87b   ; un paso de un canal
	ld ix,0e0b2h		;c87e   ; el canal B
	ld a,002h		;c882   ; 2: el canal B
	call paso_canal		;c884   ; un paso de un canal
	ld ix,0e0cbh		;c887   ; el canal C
	ld a,003h		;c88b   ; 3: el canal C
	call paso_canal		;c88d   ; un paso de un canal
	call escribe_psg		;c890   ; periodos, volumenes, mezcla y ruido
	pop iy		;c893   ; IY otra vez, como en 0xC873
	pop ix		;c895   ; IX otra vez, como en 0xC871
	ret			;c897   ; fin de toca
escribe_psg:		; Periodos, volumenes, mezcla y ruido
	ld ix,0e099h		;c898   ; el canal A
	bit 6,(ix+000h)		;c89c   ; en silencio?
	jr nz,escribe_psg_1		;c8a0   ; no: adelante, a 0xC8C0: el canal B
	ld a,00ah		;c8a2   ; volumen del canal A
	ld c,(ix+015h)		;c8a4   ; volumen que suena
	call pon_psg		;c8a7   ; escribe C en el registro A del PSG
	ld a,004h		;c8aa   ; y su periodo
	ld c,(ix+001h)		;c8ac   ; periodo
	sla c		;c8af   ; el periodo, por dos
	push af			;c8b1   ; guarda A y banderas mientras llama a pon_psg
	call pon_psg		;c8b2   ; escribe C en el registro A del PSG
	pop af			;c8b5   ; A y banderas otra vez: periodo, byte alto
	ld a,005h		;c8b6   ; registro del PSG: 5
	ld c,(ix+002h)		;c8b8   ; periodo, byte alto
	rl c		;c8bb   ; y su byte alto, con lo que se lleva
	call pon_psg		;c8bd   ; escribe C en el registro A del PSG
escribe_psg_1:
	ld ix,0e0b2h		;c8c0   ; el canal B
	bit 6,(ix+000h)		;c8c4   ; en silencio?
	jr nz,escribe_psg_2		;c8c8   ; no: adelante, a 0xC8E8: el canal C
	ld a,009h		;c8ca   ; volumen del canal B
	ld c,(ix+015h)		;c8cc   ; volumen que suena
	call pon_psg		;c8cf   ; escribe C en el registro A del PSG
	ld a,002h		;c8d2   ; y su periodo
	ld c,(ix+001h)		;c8d4   ; periodo
	sla c		;c8d7   ; el periodo, por dos
	push af			;c8d9   ; guarda A y banderas mientras llama a pon_psg
	call pon_psg		;c8da   ; escribe C en el registro A del PSG
	pop af			;c8dd   ; A y banderas otra vez: periodo, byte alto
	ld a,003h		;c8de   ; registro del PSG: 3
	ld c,(ix+002h)		;c8e0   ; periodo, byte alto
	rl c		;c8e3   ; y su byte alto
	call pon_psg		;c8e5   ; escribe C en el registro A del PSG
escribe_psg_2:
	ld ix,0e0cbh		;c8e8   ; el canal C
	bit 6,(ix+000h)		;c8ec   ; en silencio?
	jr nz,escribe_psg_3		;c8f0   ; no: adelante, a 0xC910: la mezcla del PSG: registro 7
	ld a,008h		;c8f2   ; volumen del canal C
	ld c,(ix+015h)		;c8f4   ; volumen que suena
	call pon_psg		;c8f7   ; escribe C en el registro A del PSG
	ld a,000h		;c8fa   ; y su periodo
	ld c,(ix+001h)		;c8fc   ; periodo
	sla c		;c8ff   ; el periodo, por dos
	push af			;c901   ; guarda A y banderas mientras llama a pon_psg
	call pon_psg		;c902   ; escribe C en el registro A del PSG
	pop af			;c905   ; A y banderas otra vez: periodo, byte alto
	ld a,001h		;c906   ; registro del PSG: 1
	ld c,(ix+002h)		;c908   ; periodo, byte alto
	rl c		;c90b   ; y su byte alto
	call pon_psg		;c90d   ; escribe C en el registro A del PSG
escribe_psg_3:
	ld a,(0e0e5h)		;c910   ; la mezcla del PSG: registro 7
	ld c,a			;c913   ; la mezcla del PSG: registro 7, a C
	ld a,007h		;c914   ; la mezcla
	call pon_psg		;c916   ; escribe C en el registro A del PSG
	ld a,(0e0e4h)		;c919   ; periodo del ruido, con el bit 7 si ha cambiado
	bit 7,a		;c91c   ; bit 7 de periodo del ruido, con el bit 7 si ha cambiado?
	ret z			;c91e   ; no ha cambiado
	res 7,a		;c91f   ; el ruido, si ha cambiado
	ld (0e0e4h),a		;c921   ; guarda periodo del ruido, con el bit 7 si ha cambiado
	ld c,a			;c924   ; periodo del ruido, con el bit 7 si ha cambiado, a C
	ld a,006h		;c925   ; registro del PSG: 6
	call pon_psg		;c927   ; escribe C en el registro A del PSG
	ret			;c92a   ; fin de escribe_psg
paso_canal:		; Un paso de un canal: dura la nota o lee la orden siguiente
	bit 7,(ix+000h)		;c92b   ; sonando?
	jr nz,paso_canal_1		;c92f   ; no: adelante, a 0xC936: que canal se esta tocando
	set 6,(ix+000h)		;c931   ; pone la marca: en silencio
	ret			;c935   ; fin de paso_canal
paso_canal_1:
	ld (0e0e7h),a		;c936   ; guarda que canal se esta tocando
	ld c,(ix+003h)		;c939   ; lo que queda de nota
	ld b,(ix+004h)		;c93c   ; lo que queda, byte alto
	ld a,c			;c93f   ; queda nota?
	or b			;c940   ; lo que queda de nota, junto con lo que queda, byte alto
	jr z,paso_canal_2		;c941   ; si: adelante, a 0xC951: la partitura ha dicho que pare
	dec bc			;c943   ; BC, al byte de antes
	ld (ix+003h),c		;c944   ; guarda lo que queda de nota
	ld (ix+004h),b		;c947   ; guarda lo que queda, byte alto
	call envolvente_volumen		;c94a   ; suma al volumen el dato siguiente
	call envolvente_tono		;c94d   ; lo mismo con el periodo
	ret			;c950   ; fin de paso_canal
paso_canal_2:
	bit 0,(ix+000h)		;c951   ; la partitura ha dicho que pare
	jr nz,paso_canal_3		;c955   ; no: adelante, a 0xC95C: quita la marca: partitura acabada
	call lee_orden		;c957   ; ejecuta la orden siguiente de la partitura
	jr paso_canal_2		;c95a   ; sigue leyendo ordenes
paso_canal_3:
	res 0,(ix+000h)		;c95c   ; quita la marca: partitura acabada
	ret			;c960   ; fin de paso_canal
envolvente_volumen:		; Suma al volumen el dato siguiente; 0x80 repite y 0x81 acaba
	bit 1,(ix+000h)		;c961   ; envolvente de volumen acabada?
	ret nz			;c965   ; ya acabo
	ld a,(ix+009h)		;c966   ; cuadros que faltan para el dato siguiente
	or a			;c969   ; cuadros que faltan para el dato siguiente: es cero?
	jr z,envolvente_volumen_1		;c96a   ; si: adelante, a 0xC970: ritmo de la de volumen
	dec (ix+009h)		;c96c   ; una vuelta menos de espera
	ret			;c96f   ; fin de envolvente_volumen
envolvente_volumen_1:
	ld a,(ix+00ah)		;c970   ; ritmo de la de volumen
	ld (ix+009h),a		;c973   ; vuelve a empezar la espera
	ld l,(ix+007h)		;c976   ; por donde va la de volumen
	ld h,(ix+008h)		;c979   ; por donde va, byte alto
	ld a,080h		;c97c   ; 0x80: vuelta a empezar
	cp (hl)			;c97e   ; 0x80: vuelta a empezar, contra .
	jr nz,envolvente_volumen_2		;c97f   ; no: adelante, a 0xC98B: 0x81: se queda asi
	ld l,(ix+005h)		;c981   ; envolvente de volumen
	ld h,(ix+006h)		;c984   ; envolvente de volumen, byte alto
	cp (hl)			;c987   ; 0x80: vuelta a empezar, contra .
	ret z			;c988   ; sale de envolvente_volumen si es igual
	jr envolvente_volumen_3		;c989   ; adelante, a 0xC995: lo que se suma al volumen
envolvente_volumen_2:
	ld a,081h		;c98b   ; 0x81: se queda asi
	cp (hl)			;c98d   ; 0x81: se queda asi, contra .
	jr nz,envolvente_volumen_3		;c98e   ; no: adelante, a 0xC995: lo que se suma al volumen
	set 1,(ix+000h)		;c990   ; pone la marca: envolvente de volumen acabada
	ret			;c994   ; fin de envolvente_volumen
envolvente_volumen_3:
	ld c,(hl)			;c995   ; lo que se suma al volumen
	inc hl			;c996   ; HL al byte siguiente, para la proxima
	ld (ix+007h),l		;c997   ; guarda por donde va la de volumen
	ld (ix+008h),h		;c99a   ; guarda por donde va, byte alto
	ld a,(ix+015h)		;c99d   ; volumen que suena
	add a,c			;c9a0   ; suma al volumen
	and 00fh		;c9a1   ; de 0 a 15
	ld (ix+015h),a		;c9a3   ; guarda volumen que suena
	ret			;c9a6   ; fin de envolvente_volumen
envolvente_tono:		; Lo mismo con el periodo
	bit 2,(ix+000h)		;c9a7   ; envolvente de tono acabada?
	ret nz			;c9ab   ; si: sale de envolvente_tono
	ld a,(ix+00fh)		;c9ac   ; espera de la de tono
	or a			;c9af   ; espera de la de tono: es cero?
	jr z,envolvente_tono_1		;c9b0   ; si: adelante, a 0xC9B6: ritmo de la de tono
	dec (ix+00fh)		;c9b2   ; espera de la de tono, uno menos
	ret			;c9b5   ; fin de envolvente_tono
envolvente_tono_1:
	ld a,(ix+010h)		;c9b6   ; ritmo de la de tono
	ld (ix+00fh),a		;c9b9   ; guarda espera de la de tono
	ld l,(ix+00dh)		;c9bc   ; por donde va la de tono
	ld h,(ix+00eh)		;c9bf   ; por donde va, byte alto
	ld a,080h		;c9c2   ; 0x80: vuelta a empezar
	cp (hl)			;c9c4   ; 0x80: vuelta a empezar, contra .
	jr nz,envolvente_tono_2		;c9c5   ; no: adelante, a 0xC9D1: 0x81: se queda asi
	ld l,(ix+00bh)		;c9c7   ; envolvente de tono
	ld h,(ix+00ch)		;c9ca   ; envolvente de tono, byte alto
	cp (hl)			;c9cd   ; 0x80: vuelta a empezar, contra .
	ret z			;c9ce   ; sale de envolvente_tono si es igual
	jr envolvente_tono_3		;c9cf   ; adelante, a 0xC9DB: lo que se suma al periodo
envolvente_tono_2:
	ld a,081h		;c9d1   ; 0x81: se queda asi
	cp (hl)			;c9d3   ; 0x81: se queda asi, contra .
	jr nz,envolvente_tono_3		;c9d4   ; no: adelante, a 0xC9DB: lo que se suma al periodo
	set 2,(ix+000h)		;c9d6   ; pone la marca: envolvente de tono acabada
	ret			;c9da   ; fin de envolvente_tono
envolvente_tono_3:
	ld c,(hl)			;c9db   ; lo que se suma al periodo
	inc hl			;c9dc   ; HL al byte siguiente, para la proxima
	ld (ix+00dh),l		;c9dd   ; guarda por donde va la de tono
	ld (ix+00eh),h		;c9e0   ; guarda por donde va, byte alto
	ld l,(ix+001h)		;c9e3   ; periodo
	ld h,(ix+002h)		;c9e6   ; periodo, byte alto
	ld b,000h		;c9e9   ; B a cero: solo cuenta C
	bit 7,c		;c9eb   ; con signo
	jr z,envolvente_tono_4		;c9ed   ; si: adelante, a 0xC9F0: suma al periodo
	dec b			;c9ef   ; B a cero: solo cuenta C - 1
envolvente_tono_4:
	add hl,bc			;c9f0   ; suma al periodo
	ld (ix+001h),l		;c9f1   ; guarda periodo
	ld (ix+002h),h		;c9f4   ; guarda periodo, byte alto
	ret			;c9f7   ; fin de envolvente_tono
lee_orden:		; Ejecuta la orden siguiente de la partitura
	ld l,(ix+011h)		;c9f8   ; por donde va la partitura
	ld h,(ix+012h)		;c9fb   ; la partitura, byte alto
	ld e,(hl)			;c9fe   ; la orden
	ld d,000h		;c9ff   ; D a cero: solo cuenta E
	push hl			;ca01   ; guarda HL: hace falta para otra cosa (las rutinas de las ordenes de musica)
	ld hl,0c7a4h		;ca02   ; las rutinas de las ordenes de musica
	add hl,de			;ca05   ; dos bytes por orden
	ld e,(hl)			;ca06   ; E, byte bajo de las rutinas de las ordenes de musica
	inc hl			;ca07   ; HL al byte siguiente de las rutinas de las ordenes de musica
	ld d,(hl)			;ca08   ; D, byte alto de las rutinas de las ordenes de musica
	ex de,hl			;ca09   ; HL pasa a DE: las rutinas de las ordenes de musica
	jp (hl)			;ca0a   ; salta a donde diga HL
mus_fin:		; Orden 0: fin
	pop hl			;ca0b   ; HL otra vez: estado del canal: 1
	ld (ix+000h),001h		;ca0c   ; estado del canal: 1
	ld (ix+015h),000h		;ca10   ; volumen que suena, a cero
	ret			;ca14   ; fin de mus_fin
mus_llama:		; Orden 2: llama a otra partitura
	pop hl			;ca15   ; saca HL, que se guardo antes de llegar aqui
	inc hl			;ca16   ; HL al byte siguiente: la partitura a la que va
	ld e,(hl)			;ca17   ; la partitura a la que va
	inc hl			;ca18   ; HL al byte siguiente, que es el que toca
	ld d,(hl)			;ca19   ; D, byte alto: por donde va la partitura
	inc hl			;ca1a   ; HL al byte siguiente, para la proxima
	ex de,hl			;ca1b   ; HL pasa a DE, y al reves
	ld (ix+011h),l		;ca1c   ; guarda por donde va la partitura
	ld (ix+012h),h		;ca1f   ; guarda la partitura, byte alto
	call mete_vuelta		;ca22   ; guarda DE en la pila del canal
	ret			;ca25   ; fin de mus_llama
mus_nota:		; Orden 4: nota, con su periodo y lo que dura
	pop hl			;ca26   ; saca HL, que se guardo antes de llegar aqui
	ld (ix+000h),081h		;ca27   ; estado del canal: 0x81
	inc hl			;ca2b   ; HL al byte siguiente: el periodo
	ld e,(hl)			;ca2c   ; el periodo
	inc hl			;ca2d   ; HL al byte siguiente, que es el que toca
	ld d,(hl)			;ca2e   ; D, byte alto: periodo
	ld (ix+001h),e		;ca2f   ; guarda periodo
	ld (ix+002h),d		;ca32   ; guarda periodo, byte alto
	inc hl			;ca35   ; HL al byte siguiente: lo que dura
	ld e,(hl)			;ca36   ; lo que dura
	inc hl			;ca37   ; HL al byte siguiente, que es el que toca
	ld d,(hl)			;ca38   ; D, byte alto: lo que queda de nota
	dec de			;ca39   ; DE, al byte de antes
	ld (ix+003h),e		;ca3a   ; guarda lo que queda de nota
	ld (ix+004h),d		;ca3d   ; guarda lo que queda, byte alto
	ld a,(ix+016h)		;ca40   ; volumen de la nota
	ld (ix+015h),a		;ca43   ; guarda volumen que suena
	ld e,(ix+005h)		;ca46   ; las envolventes, desde el principio
	ld d,(ix+006h)		;ca49   ; envolvente de volumen, byte alto
	ld (ix+007h),e		;ca4c   ; guarda por donde va la de volumen
	ld (ix+008h),d		;ca4f   ; guarda por donde va, byte alto
	ld a,(ix+00ah)		;ca52   ; ritmo de la de volumen
	ld (ix+009h),a		;ca55   ; la espera de volumen, desde el principio
	ld e,(ix+00bh)		;ca58   ; envolvente de tono
	ld d,(ix+00ch)		;ca5b   ; envolvente de tono, byte alto
	ld (ix+00dh),e		;ca5e   ; guarda por donde va la de tono
	ld (ix+00eh),d		;ca61   ; guarda por donde va, byte alto
	ld a,(ix+010h)		;ca64   ; ritmo de la de tono
	ld (ix+00fh),a		;ca67   ; guarda espera de la de tono
	jp sigue_partitura_1		;ca6a   ; adelante, a 0xCB1F: por donde va la partitura
mus_volumen:		; Orden 6: volumen
	pop hl			;ca6d   ; saca HL, que se guardo antes de llegar aqui
	inc hl			;ca6e   ; HL al byte siguiente, que es el que toca
	ld a,(hl)			;ca6f   ; lee el byte que toca: volumen de la nota
	ld (ix+016h),a		;ca70   ; guarda volumen de la nota
	jp sigue_partitura_1		;ca73   ; adelante, a 0xCB1F: por donde va la partitura
mus_sin_ruido:		; Orden 10: quita el ruido del canal
	ld hl,0e0e5h		;ca76   ; la mezcla del PSG: registro 7
	ld a,(0e0e7h)		;ca79   ; que canal es
	cp 003h		;ca7c   ; que canal se esta tocando: 3?
	jr nz,mus_sin_ruido_1		;ca7e   ; no: adelante, a 0xCA85: canal B
	set 3,(hl)		;ca80   ; canal C
	jp sigue_partitura		;ca82   ; apunta por donde va la partitura
mus_sin_ruido_1:
	cp 002h		;ca85   ; que canal se esta tocando: 2?
	jr nz,mus_sin_ruido_2		;ca87   ; no: adelante, a 0xCA8E: canal A
	set 4,(hl)		;ca89   ; canal B
	jp sigue_partitura		;ca8b   ; apunta por donde va la partitura
mus_sin_ruido_2:
	set 5,(hl)		;ca8e   ; canal A
	jp sigue_partitura		;ca90   ; apunta por donde va la partitura
mus_ruido:		; Orden 8: pone el ruido en el canal
	ld hl,0e0e5h		;ca93   ; la mezcla del PSG: registro 7
	ld a,(0e0e7h)		;ca96   ; que canal se esta tocando
	cp 003h		;ca99   ; que canal es
	jr nz,mus_ruido_1		;ca9b   ; no: adelante, a 0xCAA2
	res 3,(hl)		;ca9d   ; quita el bit 3 de la mezcla del PSG: registro 7
	jp sigue_partitura		;ca9f   ; apunta por donde va la partitura
mus_ruido_1:
	cp 002h		;caa2   ; que canal se esta tocando: 2?
	jr nz,mus_ruido_2		;caa4   ; no: adelante, a 0xCAAB
	res 4,(hl)		;caa6   ; quita el bit 4 de la mezcla del PSG: registro 7
	jp sigue_partitura		;caa8   ; apunta por donde va la partitura
mus_ruido_2:
	res 5,(hl)		;caab   ; quita el bit 5 de la mezcla del PSG: registro 7
	jp sigue_partitura		;caad   ; apunta por donde va la partitura
mus_periodo_ruido:		; Orden 12: periodo del ruido
	pop hl			;cab0   ; saca HL, que se guardo antes de llegar aqui
	inc hl			;cab1   ; HL al byte siguiente, que es el que toca
	ld a,(hl)			;cab2   ; lee el byte que toca: marca que ha cambiado
	or 080h		;cab3   ; marca que ha cambiado
	ld (0e0e4h),a		;cab5   ; guarda periodo del ruido, con el bit 7 si ha cambiado
	jp sigue_partitura_1		;cab8   ; adelante, a 0xCB1F: por donde va la partitura
mus_env_volumen:		; Orden 14: envolvente de volumen
	pop hl			;cabb   ; saca HL, que se guardo antes de llegar aqui
	inc hl			;cabc   ; HL al byte siguiente, que es el que toca
	ld a,(hl)			;cabd   ; lee el byte que toca: ritmo de la de volumen
	ld (ix+00ah),a		;cabe   ; guarda ritmo de la de volumen
	inc hl			;cac1   ; HL al byte siguiente, que es el que toca
	ld e,(hl)			;cac2   ; E, byte bajo: envolvente de volumen
	inc hl			;cac3   ; HL al byte siguiente, que es el que toca
	ld d,(hl)			;cac4   ; D, byte alto: envolvente de volumen
	ld (ix+005h),e		;cac5   ; guarda envolvente de volumen
	ld (ix+006h),d		;cac8   ; guarda envolvente de volumen, byte alto
	jp sigue_partitura_1		;cacb   ; adelante, a 0xCB1F: por donde va la partitura
mus_env_tono:		; Orden 16: envolvente de tono
	pop hl			;cace   ; saca HL, que se guardo antes de llegar aqui
	inc hl			;cacf   ; HL al byte siguiente, que es el que toca
	ld a,(hl)			;cad0   ; lee el byte que toca: ritmo de la de tono
	ld (ix+010h),a		;cad1   ; guarda ritmo de la de tono
	inc hl			;cad4   ; HL al byte siguiente, que es el que toca
	ld e,(hl)			;cad5   ; E, byte bajo: envolvente de tono
	inc hl			;cad6   ; HL al byte siguiente, que es el que toca
	ld d,(hl)			;cad7   ; D, byte alto: envolvente de tono
	ld (ix+00bh),e		;cad8   ; guarda envolvente de tono
	ld (ix+00ch),d		;cadb   ; guarda envolvente de tono, byte alto
	jp sigue_partitura_1		;cade   ; adelante, a 0xCB1F: por donde va la partitura
mus_salta:		; Orden 18: sigue en otra direccion
	pop hl			;cae1   ; saca HL, que se guardo antes de llegar aqui
	inc hl			;cae2   ; HL al byte siguiente, que es el que toca
	ld e,(hl)			;cae3   ; E, byte bajo: por donde va la partitura
	inc hl			;cae4   ; HL al byte siguiente, que es el que toca
	ld d,(hl)			;cae5   ; D, byte alto: por donde va la partitura
	ld (ix+011h),e		;cae6   ; guarda por donde va la partitura
	ld (ix+012h),d		;cae9   ; guarda la partitura, byte alto
	ret			;caec   ; fin de mus_salta
mus_vuelve:		; Orden 20: vuelve de la llamada
	pop hl			;caed   ; saca HL, que se guardo antes de llegar aqui
	ld l,(ix+013h)		;caee   ; la pila del canal
	ld h,(ix+014h)		;caf1   ; la pila, byte alto
	ld e,(ix+017h)		;caf4   ; fondo de la pila
	ld d,(ix+018h)		;caf7   ; fondo de la pila, byte alto
	or a			;cafa   ; sin acarreo, para restar bien
	sbc hl,de		;cafb   ; HL - DE
	jr z,mus_vuelve_1		;cafd   ; la pila esta vacia: fin
	call saca_vuelta		;caff   ; saca DE de la pila del canal
	ld (ix+011h),e		;cb02   ; guarda por donde va la partitura
	ld (ix+012h),d		;cb05   ; guarda la partitura, byte alto
	ret			;cb08   ; fin de mus_vuelve
mus_vuelve_1:
	ld (ix+000h),001h		;cb09   ; estado del canal: 1
	ld (ix+015h),000h		;cb0d   ; volumen que suena, a cero
	ret			;cb11   ; fin de mus_vuelve
mus_registro:		; Orden 22: escribe un registro del PSG
	pop hl			;cb12   ; saca HL, que se guardo antes de llegar aqui
	inc hl			;cb13   ; HL al byte siguiente, que es el que toca
	ld a,(hl)			;cb14   ; lee el byte que toca
	inc hl			;cb15   ; HL al byte siguiente: el valor
	ld c,(hl)			;cb16   ; el valor
	push hl			;cb17   ; guarda HL: se saca mas adelante, en otra parte
	call pon_psg		;cb18   ; escribe C en el registro A del PSG
	jp sigue_partitura		;cb1b   ; apunta por donde va la partitura
sigue_partitura:		; Apunta por donde va la partitura
	pop hl			;cb1e   ; saca HL, que se guardo antes de llegar aqui
sigue_partitura_1:
	inc hl			;cb1f   ; HL al byte siguiente, para la proxima
	ld (ix+011h),l		;cb20   ; guarda por donde va la partitura
	ld (ix+012h),h		;cb23   ; guarda la partitura, byte alto
	ret			;cb26   ; fin de sigue_partitura
mete_vuelta:		; Guarda DE en la pila del canal
	ld l,(ix+013h)		;cb27   ; la pila del canal
	ld h,(ix+014h)		;cb2a   ; la pila, byte alto
	ld (hl),e			;cb2d   ; byte bajo
	inc hl			;cb2e   ; HL al byte siguiente: byte alto
	ld (hl),d			;cb2f   ; byte alto
	inc hl			;cb30   ; HL al byte siguiente, para la proxima
	ld (ix+013h),l		;cb31   ; guarda la pila del canal
	ld (ix+014h),h		;cb34   ; guarda la pila, byte alto
	ret			;cb37   ; fin de mete_vuelta
saca_vuelta:		; Saca DE de la pila del canal
	ld l,(ix+013h)		;cb38   ; la pila del canal
	ld h,(ix+014h)		;cb3b   ; la pila, byte alto
	dec hl			;cb3e   ; HL, al byte de antes
	ld d,(hl)			;cb3f   ; byte alto
	dec hl			;cb40   ; HL, al byte de antes
	ld e,(hl)			;cb41   ; byte bajo
	ld (ix+013h),l		;cb42   ; guarda la pila del canal
	ld (ix+014h),h		;cb45   ; guarda la pila, byte alto
	ret			;cb48   ; fin de saca_vuelta

; ----------------------------------------------------------------------
; DATOS musica: La musica del titulo y del final, en tres canales, con sus
;   envolventes
;   0xcb49..0xd6d5  (2956 bytes)
DATA_musica:
	defb 010h,002h,0afh,0d6h,00eh,001h,0c6h,0d6h,00ch,005h,006h,00fh,008h,004h,02fh,000h	; cb49  ............../.
	defb 028h,000h,00ah,010h,001h,0d4h,0d6h,014h,010h,001h,0b8h,0d6h,00eh,001h,0d4h,0d6h	; cb59  (...............
	defb 00ch,005h,006h,00fh,008h,004h,018h,000h,004h,000h,00ah,010h,001h,0d4h,0d6h,004h	; cb69  ................
	defb 000h,000h,002h,000h,014h,00eh,001h,0d4h,0d6h,006h,00ah,010h,002h,089h,0d6h,004h	; cb79  ................
	defb 000h,000h,006h,000h,004h,02fh,000h,00ah,000h,004h,000h,000h,002h,000h,004h,02fh	; cb89  ...../........./
	defb 000h,006h,000h,004h,035h,000h,00ch,000h,004h,03ch,000h,00ch,000h,004h,035h,000h	; cb99  ....5....<....5.
	defb 002h,000h,004h,032h,000h,002h,000h,004h,02fh,000h,00eh,000h,004h,03ch,000h,006h	; cba9  ...2..../....<..
	defb 000h,004h,000h,000h,018h,000h,004h,000h,000h,006h,000h,004h,02fh,000h,00ah,000h	; cbb9  ............/...
	defb 004h,000h,000h,002h,000h,004h,02fh,000h,006h,000h,004h,035h,000h,00ch,000h,004h	; cbc9  ....../....5....
	defb 03ch,000h,00ch,000h,004h,035h,000h,002h,000h,004h,032h,000h,002h,000h,004h,02fh	; cbd9  <....5....2..../
	defb 000h,008h,000h,004h,059h,000h,00ch,000h,004h,035h,000h,002h,000h,004h,032h,000h	; cbe9  ....Y....5....2.
	defb 002h,000h,004h,02fh,000h,00eh,000h,004h,03ch,000h,006h,000h,004h,000h,000h,006h	; cbf9  .../....<.......
	defb 000h,004h,02fh,000h,00ah,000h,004h,000h,000h,002h,000h,004h,02fh,000h,006h,000h	; cc09  ../........./...
	defb 004h,035h,000h,00ch,000h,004h,03ch,000h,00ch,000h,004h,035h,000h,002h,000h,004h	; cc19  .5....<....5....
	defb 032h,000h,002h,000h,004h,02fh,000h,00eh,000h,004h,03ch,000h,006h,000h,004h,000h	; cc29  2..../....<.....
	defb 000h,018h,000h,004h,000h,000h,006h,000h,004h,02fh,000h,00ah,000h,004h,000h,000h	; cc39  ........./......
	defb 002h,000h,004h,02fh,000h,006h,000h,004h,035h,000h,00ch,000h,004h,03ch,000h,00ch	; cc49  .../....5....<..
	defb 000h,004h,024h,000h,006h,000h,004h,02fh,000h,006h,000h,004h,03ch,000h,006h,000h	; cc59  ..$..../....<...
	defb 004h,028h,000h,006h,000h,004h,02fh,000h,006h,000h,004h,03ch,000h,006h,000h,004h	; cc69  .(..../....<....
	defb 03fh,000h,006h,000h,004h,047h,000h,006h,000h,014h,004h,047h,000h,012h,000h,004h	; cc79  ?....G.....G....
	defb 03fh,000h,012h,000h,004h,03ch,000h,030h,000h,004h,035h,000h,00ch,000h,004h,03fh	; cc89  ?....<.0..5....?
	defb 000h,018h,000h,004h,050h,000h,018h,000h,004h,05fh,000h,018h,000h,004h,059h,000h	; cc99  ....P...._....Y.
	defb 006h,000h,004h,050h,000h,00ch,000h,004h,047h,000h,02ah,000h,004h,050h,000h,00ch	; cca9  ...P....G.*..P..
	defb 000h,004h,03ch,000h,010h,000h,004h,047h,000h,010h,000h,004h,059h,000h,010h,000h	; ccb9  ..<....G....Y...
	defb 004h,06ah,000h,01eh,000h,004h,071h,000h,006h,000h,004h,06ah,000h,006h,000h,004h	; ccc9  .j....q....j....
	defb 064h,000h,006h,000h,004h,05fh,000h,030h,000h,004h,047h,000h,012h,000h,004h,03fh	; ccd9  d...._.0..G....?
	defb 000h,012h,000h,004h,03ch,000h,030h,000h,004h,035h,000h,00ch,000h,004h,03fh,000h	; cce9  ....<.0..5....?.
	defb 018h,000h,004h,050h,000h,018h,000h,004h,05fh,000h,018h,000h,004h,059h,000h,006h	; ccf9  ...P...._....Y..
	defb 000h,004h,050h,000h,00ch,000h,004h,047h,000h,02ah,000h,004h,050h,000h,00ch,000h	; cd09  ..P....G.*..P...
	defb 004h,03ch,000h,010h,000h,004h,047h,000h,010h,000h,004h,059h,000h,010h,000h,004h	; cd19  .<....G....Y....
	defb 06ah,000h,01eh,000h,004h,071h,000h,006h,000h,004h,06ah,000h,006h,000h,004h,064h	; cd29  j....q....j....d
	defb 000h,006h,000h,004h,05fh,000h,030h,000h,014h,004h,047h,000h,012h,000h,004h,03ch	; cd39  ...._.0...G....<
	defb 000h,012h,000h,004h,03fh,000h,00ah,000h,004h,000h,000h,002h,000h,004h,03fh,000h	; cd49  ....?.........?.
	defb 018h,000h,004h,050h,000h,018h,000h,004h,047h,000h,012h,000h,004h,03ch,000h,012h	; cd59  ...P....G....<..
	defb 000h,004h,03fh,000h,00ah,000h,004h,000h,000h,002h,000h,004h,03fh,000h,012h,000h	; cd69  ..?.........?...
	defb 004h,03ch,000h,006h,000h,004h,03fh,000h,018h,000h,004h,047h,000h,012h,000h,004h	; cd79  .<....?....G....
	defb 03ch,000h,012h,000h,004h,03fh,000h,00ah,000h,004h,000h,000h,002h,000h,004h,03fh	; cd89  <....?.........?
	defb 000h,018h,000h,004h,050h,000h,018h,000h,004h,047h,000h,012h,000h,004h,03ch,000h	; cd99  ....P....G....<.
	defb 012h,000h,004h,03fh,000h,00ah,000h,004h,000h,000h,002h,000h,004h,03fh,000h,01eh	; cda9  ...?.........?..
	defb 000h,004h,06ah,000h,006h,000h,004h,064h,000h,006h,000h,004h,05fh,000h,006h,000h	; cdb9  ..j....d...._...
	defb 014h,004h,059h,000h,018h,000h,004h,047h,000h,018h,000h,004h,050h,000h,018h,000h	; cdc9  ..Y....G....P...
	defb 004h,05fh,000h,012h,000h,004h,077h,000h,054h,000h,004h,06ah,000h,006h,000h,004h	; cdd9  ._....w.T..j....
	defb 064h,000h,006h,000h,004h,05fh,000h,006h,000h,004h,059h,000h,018h,000h,004h,047h	; cde9  d...._....Y....G
	defb 000h,018h,000h,004h,050h,000h,018h,000h,004h,05fh,000h,012h,000h,004h,077h,000h	; cdf9  ....P...._....w.
	defb 054h,000h,004h,06ah,000h,006h,000h,004h,064h,000h,006h,000h,004h,05fh,000h,006h	; ce09  T..j....d...._..
	defb 000h,004h,059h,000h,018h,000h,004h,047h,000h,018h,000h,004h,050h,000h,018h,000h	; ce19  ..Y....G....P...
	defb 004h,05fh,000h,012h,000h,004h,077h,000h,054h,000h,004h,06ah,000h,006h,000h,004h	; ce29  ._....w.T..j....
	defb 064h,000h,006h,000h,004h,05fh,000h,006h,000h,004h,059h,000h,018h,000h,004h,047h	; ce39  d...._....Y....G
	defb 000h,018h,000h,004h,03ch,000h,012h,000h,004h,03fh,000h,012h,000h,004h,02fh,000h	; ce49  ....<....?..../.
	defb 06ch,000h,014h,004h,000h,000h,060h,000h,004h,000h,000h,060h,000h,004h,000h,000h	; ce59  l.....`....`....
	defb 060h,000h,004h,000h,000h,03ch,000h,002h,061h,0cbh,002h,061h,0cbh,002h,061h,0cbh	; ce69  `....<..a..a..a.
	defb 002h,061h,0cbh,002h,061h,0cbh,002h,061h,0cbh,002h,061h,0cbh,004h,000h,000h,05ah	; ce79  .a..a..a..a....Z
	defb 000h,004h,000h,000h,060h,000h,004h,000h,000h,060h,000h,004h,000h,000h,03eh,000h	; ce89  ....`....`....>.
	defb 002h,049h,0cbh,002h,07eh,0cbh,002h,07eh,0cbh,006h,000h,004h,000h,000h,060h,000h	; ce99  .I..~..~......`.
	defb 004h,000h,000h,060h,000h,006h,00ah,002h,083h,0cch,002h,042h,0cdh,002h,0cah,0cdh	; cea9  ...`.......B....
	defb 002h,07eh,0cbh,002h,07eh,0cbh,002h,083h,0cch,002h,083h,0cch,002h,0cah,0cdh,012h	; ceb9  .~..~...........
	defb 09ch,0ceh,004h,000h,000h,060h,000h,004h,000h,000h,060h,000h,004h,000h,000h,060h	; cec9  .....`....`....`
	defb 000h,004h,000h,000h,060h,000h,002h,023h,0cfh,002h,023h,0cfh,002h,023h,0cfh,002h	; ced9  ....`..#..#..#..
	defb 023h,0cfh,002h,023h,0cfh,002h,023h,0cfh,006h,000h,004h,000h,000h,060h,000h,004h	; cee9  #..#..#......`..
	defb 000h,000h,060h,000h,006h,00ch,002h,0f6h,0cfh,002h,0f6h,0cfh,002h,087h,0d1h,002h	; cef9  ..`.............
	defb 018h,0d3h,002h,0f6h,0cfh,002h,0f6h,0cfh,002h,0f6h,0cfh,002h,0f6h,0cfh,002h,0f6h	; cf09  ................
	defb 0cfh,002h,0f6h,0cfh,002h,018h,0d3h,012h,0e5h,0ceh,00eh,001h,0d4h,0d6h,006h,00ch	; cf19  ................
	defb 010h,001h,0d4h,0d6h,004h,038h,002h,00ah,000h,004h,000h,000h,002h,000h,004h,038h	; cf29  .....8.........8
	defb 002h,004h,000h,004h,000h,000h,002h,000h,004h,07eh,002h,006h,000h,004h,000h,000h	; cf39  .........~......
	defb 006h,000h,004h,038h,002h,006h,000h,004h,000h,000h,006h,000h,004h,07eh,002h,006h	; cf49  ...8.........~..
	defb 000h,004h,000h,000h,006h,000h,004h,0deh,001h,006h,000h,004h,000h,000h,006h,000h	; cf59  ................
	defb 004h,0fah,001h,006h,000h,004h,000h,000h,006h,000h,004h,0deh,001h,004h,000h,004h	; cf69  ................
	defb 000h,000h,002h,000h,004h,0fah,001h,00ah,000h,004h,000h,000h,002h,000h,004h,038h	; cf79  ...............8
	defb 002h,00ah,000h,004h,000h,000h,002h,000h,004h,038h,002h,004h,000h,004h,000h,000h	; cf89  .........8......
	defb 002h,000h,004h,07eh,002h,006h,000h,004h,000h,000h,006h,000h,004h,0deh,001h,006h	; cf99  ...~............
	defb 000h,004h,000h,000h,006h,000h,004h,0fah,001h,006h,000h,004h,000h,000h,006h,000h	; cfa9  ................
	defb 004h,038h,002h,006h,000h,004h,000h,000h,006h,000h,004h,0f6h,002h,004h,000h,004h	; cfb9  .8..............
	defb 000h,000h,002h,000h,004h,0f6h,002h,004h,000h,004h,000h,000h,002h,000h,004h,0cch	; cfc9  ................
	defb 002h,004h,000h,004h,000h,000h,002h,000h,004h,07eh,002h,004h,000h,004h,000h,000h	; cfd9  .........~......
	defb 002h,000h,004h,05ah,002h,004h,000h,004h,000h,000h,002h,000h,014h,004h,038h,002h	; cfe9  ...Z..........8.
	defb 00ah,000h,004h,000h,000h,002h,000h,004h,038h,002h,004h,000h,004h,000h,000h,002h	; cff9  ........8.......
	defb 000h,004h,07eh,002h,006h,000h,004h,000h,000h,006h,000h,004h,038h,002h,006h,000h	; d009  ..~.........8...
	defb 004h,000h,000h,006h,000h,004h,07eh,002h,006h,000h,004h,000h,000h,006h,000h,004h	; d019  ......~.........
	defb 0deh,001h,006h,000h,004h,000h,000h,006h,000h,004h,0fah,001h,006h,000h,004h,000h	; d029  ................
	defb 000h,006h,000h,004h,0deh,001h,004h,000h,004h,000h,000h,002h,000h,004h,0fah,001h	; d039  ................
	defb 00ah,000h,004h,000h,000h,002h,000h,004h,0f6h,002h,00ah,000h,004h,000h,000h,002h	; d049  ................
	defb 000h,004h,0f6h,002h,004h,000h,004h,000h,000h,002h,000h,004h,053h,003h,006h,000h	; d059  ............S...
	defb 004h,000h,000h,006h,000h,004h,0f6h,002h,006h,000h,004h,000h,000h,006h,000h,004h	; d069  ................
	defb 053h,003h,006h,000h,004h,000h,000h,006h,000h,004h,07eh,002h,006h,000h,004h,000h	; d079  S.........~.....
	defb 000h,006h,000h,004h,0f6h,002h,004h,000h,004h,000h,000h,002h,000h,004h,0f6h,002h	; d089  ................
	defb 004h,000h,004h,000h,000h,002h,000h,004h,053h,003h,004h,000h,004h,000h,000h,002h	; d099  ........S.......
	defb 000h,004h,024h,003h,004h,000h,004h,000h,000h,002h,000h,004h,0f6h,002h,004h,000h	; d0a9  ..$.............
	defb 004h,000h,000h,002h,000h,004h,0cch,002h,00ah,000h,004h,000h,000h,002h,000h,004h	; d0b9  ................
	defb 0cch,002h,004h,000h,004h,000h,000h,002h,000h,004h,0f6h,002h,006h,000h,004h,000h	; d0c9  ................
	defb 000h,006h,000h,004h,0cch,002h,006h,000h,004h,000h,000h,006h,000h,004h,0f6h,002h	; d0d9  ................
	defb 006h,000h,004h,000h,000h,006h,000h,004h,0cch,002h,006h,000h,004h,000h,000h,006h	; d0e9  ................
	defb 000h,004h,0f6h,002h,006h,000h,004h,000h,000h,006h,000h,004h,0cch,002h,004h,000h	; d0f9  ................
	defb 004h,000h,000h,002h,000h,004h,0f6h,002h,00ah,000h,004h,000h,000h,002h,000h,004h	; d109  ................
	defb 053h,003h,00ah,000h,004h,000h,000h,002h,000h,004h,053h,003h,004h,000h,004h,000h	; d119  S.........S.....
	defb 000h,002h,000h,004h,0bch,003h,006h,000h,004h,000h,000h,006h,000h,004h,053h,003h	; d129  ..............S.
	defb 006h,000h,004h,000h,000h,006h,000h,004h,024h,003h,006h,000h,004h,000h,000h,006h	; d139  ........$.......
	defb 000h,004h,0f6h,002h,006h,000h,004h,000h,000h,006h,000h,004h,0f6h,002h,004h,000h	; d149  ................
	defb 004h,000h,000h,002h,000h,004h,0cch,002h,004h,000h,004h,000h,000h,002h,000h,004h	; d159  ................
	defb 0a4h,002h,004h,000h,004h,000h,000h,002h,000h,004h,07eh,002h,004h,000h,004h,000h	; d169  ..........~.....
	defb 000h,002h,000h,004h,05ah,002h,004h,000h,004h,000h,000h,002h,000h,014h,004h,038h	; d179  ....Z..........8
	defb 002h,00ah,000h,004h,000h,000h,002h,000h,004h,0bch,003h,004h,000h,004h,000h,000h	; d189  ................
	defb 002h,000h,004h,0cch,002h,006h,000h,004h,000h,000h,006h,000h,004h,0cch,002h,006h	; d199  ................
	defb 000h,004h,000h,000h,006h,000h,004h,0cch,002h,006h,000h,004h,000h,000h,006h,000h	; d1a9  ................
	defb 004h,0f6h,002h,006h,000h,004h,000h,000h,006h,000h,004h,0f6h,002h,006h,000h,004h	; d1b9  ................
	defb 000h,000h,006h,000h,004h,0cch,002h,004h,000h,004h,000h,000h,002h,000h,004h,07eh	; d1c9  ...............~
	defb 002h,004h,000h,004h,000h,000h,002h,000h,004h,05ah,002h,004h,000h,004h,000h,000h	; d1d9  .........Z......
	defb 002h,000h,004h,038h,002h,00ah,000h,004h,000h,000h,002h,000h,004h,0bch,003h,004h	; d1e9  ...8............
	defb 000h,004h,000h,000h,002h,000h,004h,0cch,002h,006h,000h,004h,000h,000h,006h,000h	; d1f9  ................
	defb 004h,0cch,002h,006h,000h,004h,000h,000h,006h,000h,004h,0cch,002h,006h,000h,004h	; d209  ................
	defb 000h,000h,006h,000h,004h,0f6h,002h,006h,000h,004h,000h,000h,006h,000h,004h,0f6h	; d219  ................
	defb 002h,006h,000h,004h,000h,000h,006h,000h,004h,0cch,002h,004h,000h,004h,000h,000h	; d229  ................
	defb 002h,000h,004h,07eh,002h,004h,000h,004h,000h,000h,002h,000h,004h,05ah,002h,004h	; d239  ...~.........Z..
	defb 000h,004h,000h,000h,002h,000h,004h,038h,002h,00ah,000h,004h,000h,000h,002h,000h	; d249  .......8........
	defb 004h,0bch,003h,004h,000h,004h,000h,000h,002h,000h,004h,0cch,002h,006h,000h,004h	; d259  ................
	defb 000h,000h,006h,000h,004h,0cch,002h,006h,000h,004h,000h,000h,006h,000h,004h,0cch	; d269  ................
	defb 002h,006h,000h,004h,000h,000h,006h,000h,004h,0f6h,002h,006h,000h,004h,000h,000h	; d279  ................
	defb 006h,000h,004h,0f6h,002h,006h,000h,004h,000h,000h,006h,000h,004h,0cch,002h,004h	; d289  ................
	defb 000h,004h,000h,000h,002h,000h,004h,07eh,002h,004h,000h,004h,000h,000h,002h,000h	; d299  .......~........
	defb 004h,05ah,002h,004h,000h,004h,000h,000h,002h,000h,004h,038h,002h,00ah,000h,004h	; d2a9  .Z.........8....
	defb 000h,000h,002h,000h,004h,0bch,003h,004h,000h,004h,000h,000h,002h,000h,004h,0cch	; d2b9  ................
	defb 002h,006h,000h,004h,000h,000h,006h,000h,004h,0cch,002h,006h,000h,004h,000h,000h	; d2c9  ................
	defb 006h,000h,004h,0cch,002h,006h,000h,004h,000h,000h,006h,000h,004h,0f6h,002h,006h	; d2d9  ................
	defb 000h,004h,000h,000h,006h,000h,004h,0f6h,002h,006h,000h,004h,000h,000h,006h,000h	; d2e9  ................
	defb 004h,0cch,002h,004h,000h,004h,000h,000h,002h,000h,004h,07eh,002h,004h,000h,004h	; d2f9  ...........~....
	defb 000h,000h,002h,000h,004h,05ah,002h,004h,000h,004h,000h,000h,002h,000h,014h,004h	; d309  .....Z..........
	defb 038h,002h,00ah,000h,004h,000h,000h,002h,000h,004h,0bch,003h,004h,000h,004h,000h	; d319  8...............
	defb 000h,002h,000h,004h,0cch,002h,006h,000h,004h,000h,000h,006h,000h,004h,0cch,002h	; d329  ................
	defb 006h,000h,004h,000h,000h,006h,000h,004h,0a4h,002h,006h,000h,004h,000h,000h,006h	; d339  ................
	defb 000h,004h,07eh,002h,006h,000h,004h,000h,000h,006h,000h,004h,07eh,002h,006h,000h	; d349  ..~.........~...
	defb 004h,000h,000h,006h,000h,004h,0f6h,002h,004h,000h,004h,000h,000h,002h,000h,004h	; d359  ................
	defb 024h,003h,004h,000h,004h,000h,000h,002h,000h,004h,053h,003h,004h,000h,004h,000h	; d369  $.........S.....
	defb 000h,002h,000h,004h,0bch,003h,00ah,000h,004h,000h,000h,002h,000h,004h,0deh,001h	; d379  ................
	defb 004h,000h,004h,000h,000h,002h,000h,004h,0fah,001h,006h,000h,004h,000h,000h,006h	; d389  ................
	defb 000h,004h,0deh,001h,006h,000h,004h,000h,000h,006h,000h,004h,0fah,001h,006h,000h	; d399  ................
	defb 004h,000h,000h,006h,000h,004h,038h,002h,006h,000h,004h,000h,000h,006h,000h,004h	; d3a9  ......8.........
	defb 038h,002h,006h,000h,004h,000h,000h,006h,000h,004h,0cch,002h,004h,000h,004h,000h	; d3b9  8...............
	defb 000h,002h,000h,004h,07eh,002h,004h,000h,004h,000h,000h,002h,000h,004h,05ah,002h	; d3c9  ....~.........Z.
	defb 004h,000h,004h,000h,000h,002h,000h,004h,038h,002h,00ah,000h,004h,000h,000h,002h	; d3d9  ........8.......
	defb 000h,004h,0bch,003h,004h,000h,004h,000h,000h,002h,000h,004h,0cch,002h,006h,000h	; d3e9  ................
	defb 004h,000h,000h,006h,000h,004h,0cch,002h,006h,000h,004h,000h,000h,006h,000h,004h	; d3f9  ................
	defb 0a4h,002h,006h,000h,004h,000h,000h,006h,000h,004h,07eh,002h,006h,000h,004h,000h	; d409  ..........~.....
	defb 000h,006h,000h,004h,07eh,002h,006h,000h,004h,000h,000h,006h,000h,004h,0f6h,002h	; d419  ....~...........
	defb 004h,000h,004h,000h,000h,002h,000h,004h,024h,003h,004h,000h,004h,000h,000h,002h	; d429  ........$.......
	defb 000h,004h,053h,003h,004h,000h,004h,000h,000h,002h,000h,004h,0bch,003h,00ah,000h	; d439  ..S.............
	defb 004h,000h,000h,002h,000h,004h,0deh,001h,004h,000h,004h,000h,000h,002h,000h,004h	; d449  ................
	defb 0fah,001h,006h,000h,004h,000h,000h,006h,000h,004h,0deh,001h,006h,000h,004h,000h	; d459  ................
	defb 000h,006h,000h,004h,0fah,001h,006h,000h,004h,000h,000h,006h,000h,004h,038h,002h	; d469  ..............8.
	defb 006h,000h,004h,000h,000h,006h,000h,004h,038h,002h,006h,000h,004h,000h,000h,006h	; d479  ........8.......
	defb 000h,004h,0cch,002h,004h,000h,004h,000h,000h,002h,000h,004h,07eh,002h,004h,000h	; d489  ............~...
	defb 004h,000h,000h,002h,000h,004h,05ah,002h,004h,000h,004h,000h,000h,002h,000h,004h	; d499  ......Z.........
	defb 038h,002h,00ah,000h,004h,000h,000h,002h,000h,004h,0bch,003h,004h,000h,004h,000h	; d4a9  8...............
	defb 000h,002h,000h,004h,0cch,002h,006h,000h,004h,000h,000h,006h,000h,004h,0cch,002h	; d4b9  ................
	defb 006h,000h,004h,000h,000h,006h,000h,004h,0a4h,002h,006h,000h,004h,000h,000h,006h	; d4c9  ................
	defb 000h,004h,07eh,002h,006h,000h,004h,000h,000h,006h,000h,004h,07eh,002h,006h,000h	; d4d9  ..~.........~...
	defb 004h,000h,000h,006h,000h,004h,0f6h,002h,004h,000h,004h,000h,000h,002h,000h,004h	; d4e9  ................
	defb 024h,003h,004h,000h,004h,000h,000h,002h,000h,004h,053h,003h,004h,000h,004h,000h	; d4f9  $.........S.....
	defb 000h,002h,000h,004h,0bch,003h,00ah,000h,004h,000h,000h,002h,000h,004h,0deh,001h	; d509  ................
	defb 004h,000h,004h,000h,000h,002h,000h,004h,0fah,001h,006h,000h,004h,000h,000h,006h	; d519  ................
	defb 000h,004h,0deh,001h,006h,000h,004h,000h,000h,006h,000h,004h,0fah,001h,006h,000h	; d529  ................
	defb 004h,000h,000h,006h,000h,004h,038h,002h,006h,000h,004h,000h,000h,006h,000h,004h	; d539  ......8.........
	defb 038h,002h,006h,000h,004h,000h,000h,006h,000h,004h,0cch,002h,004h,000h,004h,000h	; d549  8...............
	defb 000h,002h,000h,004h,07eh,002h,004h,000h,004h,000h,000h,002h,000h,004h,05ah,002h	; d559  ....~.........Z.
	defb 004h,000h,004h,000h,000h,002h,000h,004h,038h,002h,00ah,000h,004h,000h,000h,002h	; d569  ........8.......
	defb 000h,004h,0bch,003h,004h,000h,004h,000h,000h,002h,000h,004h,0cch,002h,006h,000h	; d579  ................
	defb 004h,000h,000h,006h,000h,004h,0f6h,002h,006h,000h,004h,000h,000h,006h,000h,004h	; d589  ................
	defb 0cch,002h,006h,000h,004h,000h,000h,006h,000h,004h,0a4h,002h,006h,000h,004h,000h	; d599  ................
	defb 000h,006h,000h,004h,0f4h,003h,006h,000h,004h,000h,000h,006h,000h,004h,086h,003h	; d5a9  ................
	defb 004h,000h,004h,000h,000h,002h,000h,004h,053h,003h,004h,000h,004h,000h,000h,002h	; d5b9  ........S.......
	defb 000h,004h,024h,003h,004h,000h,004h,000h,000h,002h,000h,004h,0f6h,002h,01eh,000h	; d5c9  ..$.............
	defb 004h,0cch,002h,004h,000h,004h,000h,000h,002h,000h,004h,0a4h,002h,004h,000h,004h	; d5d9  ................
	defb 000h,000h,002h,000h,004h,07eh,002h,004h,000h,004h,000h,000h,002h,000h,004h,05ah	; d5e9  .....~.........Z
	defb 002h,030h,000h,014h,00eh,001h,0c3h,0d6h,006h,000h,00ch,01fh,008h,004h,0e1h,008h	; d5f9  .0..............
	defb 012h,000h,004h,0e1h,008h,00ch,000h,00ch,000h,004h,000h,000h,00ch,000h,00ch,01fh	; d609  ................
	defb 004h,070h,004h,006h,000h,004h,070h,004h,006h,000h,004h,0e1h,008h,012h,000h,004h	; d619  .p....p.........
	defb 0e1h,008h,006h,000h,00ch,000h,004h,000h,000h,006h,000h,00ch,01fh,004h,070h,004h	; d629  ..............p.
	defb 006h,000h,00ch,000h,004h,000h,000h,006h,000h,00ch,01fh,004h,0e1h,008h,012h,000h	; d639  ................
	defb 004h,0e1h,008h,00ch,000h,00ch,000h,004h,000h,000h,018h,000h,00ch,01fh,004h,070h	; d649  ...............p
	defb 004h,006h,000h,004h,0e1h,008h,006h,000h,00ch,000h,004h,000h,000h,006h,000h,00ch	; d659  ................
	defb 01fh,004h,0e1h,008h,006h,000h,00ch,000h,004h,000h,000h,006h,000h,00ch,01fh,004h	; d669  ................
	defb 0e1h,008h,006h,000h,00ch,000h,004h,000h,000h,006h,000h,00ch,01fh,012h,0fdh,0d5h	; d679  ................
	defb 000h,000h,000h,0ffh,001h,0ffh,001h,0ffh,001h,0ffh,001h,0ffh,001h,0ffh,001h,0ffh	; d689  ................
	defb 001h,0ffh,001h,0ffh,001h,0ffh,001h,0ffh,001h,0ffh,001h,0ffh,001h,0ffh,001h,0ffh	; d699  ................
	defb 001h,0ffh,001h,0ffh,001h,081h,000h,001h,002h,003h,004h,005h,006h,007h,081h,002h	; d6a9  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,081h,00eh,0f2h,081h,000h,000h,000h	; d6b9  ................
	defb 000h,0ffh,0ffh,0ffh,0feh,0feh,0feh,0feh,0feh,0feh,081h,081h	; d6c9  ............

; ----------------------------------------------------------------------
; DATOS envolvente_sin_uso: Una envolvente que no usa nadie
;   0xd6d5..0xd6d8  (3 bytes)
DATA_envolvente_sin_uso:
	defb 002h,0feh,080h	; d6d5

; ----------------------------------------------------------------------
; DATOS efectos: Los nueve efectos y sus envolventes
;   0xd6d8..0xd7bd  (229 bytes)
DATA_efectos:
	defb 006h,00fh,00ch,01fh,00eh,004h,0ebh,0d6h,010h,002h,0fah,0d6h,008h,004h,077h,000h	; d6d8  ..............w.
	defb 070h,000h,000h,000h,0ffh,0feh,0feh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; d6e8  p...............
	defb 0ffh,081h,008h,080h,006h,00fh,00ch,01fh,00eh,001h,010h,0d7h,010h,000h,01ah,0d7h	; d6f8  ................
	defb 008h,004h,010h,000h,01eh,000h,00ah,000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0feh,0feh	; d708  ................
	defb 0fch,081h,002h,080h,006h,00fh,00ch,01fh,00eh,001h,02bh,0d7h,008h,004h,012h,000h	; d718  ..........+.....
	defb 01bh,000h,000h,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0ffh,081h,006h,00fh,00ch,01fh	; d728  ................
	defb 00eh,003h,043h,0d7h,008h,004h,000h,000h,02ch,001h,000h,0ffh,0ffh,0ffh,0ffh,0ffh	; d738  ..C.....,.......
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,081h,006h,00fh,00ch,01fh,008h	; d748  ................
	defb 004h,000h,000h,02ch,001h,000h,006h,00ah,010h,000h,08dh,0d7h,00eh,000h,093h,0d7h	; d758  ...,............
	defb 008h,00ch,01fh,004h,047h,000h,001h,000h,004h,03fh,000h,001h,000h,004h,077h,000h	; d768  ....G....?....w.
	defb 001h,000h,004h,0a7h,006h,00fh,000h,00eh,000h,0a3h,0d7h,00ch,000h,006h,00fh,004h	; d778  ................
	defb 047h,000h,005h,000h,000h,00ah,00ah,00ah,00ah,0b0h,080h,0feh,0feh,002h,002h,002h	; d788  G...............
	defb 002h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,081h,0feh,080h,006h,00fh,00eh	; d798  ................
	defb 001h,02bh,0d7h,004h,012h,000h,01eh,000h,000h,006h,00fh,00eh,001h,02bh,0d7h,004h	; d7a8  .+...........+..
	defb 01ch,001h,01eh,000h,000h	; d7b8

; ----------------------------------------------------------------------
; DATOS texto_marcador: El marcador: siete lineas de texto
;   0xd7bd..0xd8b2  (245 bytes)
DATA_texto_marcador:
	defb 000h,011h,05bh,05bh,05bh,05bh,05bh,05bh,05bh,05bh,05bh,05bh,05bh,05bh,05bh,05bh	; d7bd  ..[[[[[[[[[[[[[[
	defb 05bh,05bh,05bh,05bh,05bh,05bh,05bh,05bh,05bh,05bh,05bh,05bh,05bh,05bh,05bh,05bh	; d7cd  [[[[[[[[[[[[[[[[
	defb 05bh,05bh,000h,000h,012h,05bh,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h	; d7dd  [[...[          
	defb 020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h	; d7ed                  
	defb 020h,020h,020h,020h,05bh,000h,000h,013h,05bh,020h,04eh,049h,056h,045h,04ch,020h	; d7fd      [...[ NIVEL 
	defb 020h,020h,020h,020h,020h,020h,030h,030h,020h,04ch,041h,053h,045h,052h,020h,020h	; d80d        00 LASER  
	defb 020h,020h,020h,020h,020h,020h,020h,05bh,000h,000h,014h,05bh,020h,046h,055h,045h	; d81d         [...[ FUE
	defb 052h,05ah,041h,020h,020h,020h,020h,030h,030h,030h,030h,020h,056h,049h,044h,041h	; d82d  RZA    0000 VIDA
	defb 053h,020h,020h,020h,039h,020h,020h,020h,020h,020h,05bh,000h,000h,015h,05bh,020h	; d83d  S   9     [...[ 
	defb 050h,055h,04eh,054h,04fh,053h,020h,030h,030h,030h,030h,030h,030h,030h,020h,052h	; d84d  PUNTOS 0000000 R
	defb 045h,043h,04fh,052h,044h,020h,030h,030h,030h,030h,030h,030h,030h,05bh,000h,000h	; d85d  ECORD 0000000[..
	defb 016h,05bh,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h	; d86d  .[              
	defb 020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h	; d87d                  
	defb 05bh,000h,000h,017h,05bh,05bh,05bh,05bh,05bh,05bh,05bh,05bh,05bh,05bh,05bh,05bh	; d88d  [...[[[[[[[[[[[[
	defb 05bh,05bh,05bh,05bh,05bh,05bh,05bh,05bh,05bh,05bh,05bh,05bh,05bh,05bh,05bh,05bh	; d89d  [[[[[[[[[[[[[[[[
	defb 05bh,05bh,05bh,05bh,000h	; d8ad

; ----------------------------------------------------------------------
; DATOS texto_teclas: Las teclas y S PARA COMENZAR
;   0xd8b2..0xd92b  (121 bytes)
DATA_texto_teclas:
	defb 005h,003h,043h,04fh,04eh,054h,052h,04fh,04ch,045h,053h,000h,005h,005h,051h,020h	; d8b2  ..CONTROLES...Q 
	defb 020h,020h,020h,020h,020h,020h,041h,052h,052h,049h,042h,041h,000h,005h,006h,04fh	; d8c2        ARRIBA...O
	defb 020h,020h,020h,020h,020h,020h,020h,049h,05ah,051h,055h,049h,045h,052h,044h,041h	; d8d2         IZQUIERDA
	defb 000h,005h,007h,050h,020h,020h,020h,020h,020h,020h,020h,044h,045h,052h,045h,043h	; d8e2  ...P       DEREC
	defb 048h,041h,000h,005h,008h,045h,053h,050h,041h,043h,049h,04fh,020h,046h,055h,045h	; d8f2  HA...ESPACIO FUE
	defb 047h,04fh,000h,005h,009h,045h,053h,043h,020h,020h,020h,020h,020h,041h,042h,041h	; d902  GO...ESC     ABA
	defb 04eh,044h,04fh,04eh,041h,052h,000h,005h,00ch,053h,020h,050h,041h,052h,041h,020h	; d912  NDONAR...S PARA 
	defb 043h,04fh,04dh,045h,04eh,05ah,041h,052h,000h	; d922  COMENZAR.

; ----------------------------------------------------------------------
; DATOS texto_final: El mensaje a la nave Explorer, y detras lo que quedaba en
;   la memoria
;   0xd92b..0xdb2c  (513 bytes)
DATA_texto_final:
	defb 041h,054h,045h,04eh,043h,049h,04fh,04eh,020h,020h,020h,020h,041h,054h,045h,04eh	; d92b  ATENCION    ATEN
	defb 043h,049h,04fh,04eh,020h,020h,020h,020h,020h,054h,052h,041h,04eh,053h,04dh,049h	; d93b  CION     TRANSMI
	defb 053h,049h,04fh,04eh,020h,041h,020h,04ch,041h,020h,04eh,041h,056h,045h,020h,045h	; d94b  SION A LA NAVE E
	defb 058h,050h,04ch,04fh,052h,045h,052h,020h,020h,020h,020h,048h,041h,053h,020h,043h	; d95b  XPLORER    HAS C
	defb 055h,04dh,050h,04ch,049h,044h,04fh,020h,054h,055h,020h,055h,04ch,054h,049h,04dh	; d96b  UMPLIDO TU ULTIM
	defb 041h,020h,04dh,049h,053h,049h,04fh,04eh,020h,059h,020h,044h,045h,042h,045h,053h	; d97b  A MISION Y DEBES
	defb 020h,052h,045h,054h,04fh,052h,04eh,041h,052h,020h,041h,04ch,020h,050h,04ch,041h	; d98b   RETORNAR AL PLA
	defb 04eh,045h,054h,041h,020h,04eh,04fh,056h,041h,020h,044h,045h,020h,04ch,041h,020h	; d99b  NETA NOVA DE LA 
	defb 047h,041h,04ch,041h,058h,049h,041h,020h,054h,052h,041h,049h,04fh,04eh,020h,020h	; d9ab  GALAXIA TRAION  
	defb 020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h	; d9bb                  
	defb 020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h	; d9cb                  
	defb 020h,020h,020h,020h,020h,020h,020h,054h,055h,020h,04ch,055h,043h,048h,041h,020h	; d9db         TU LUCHA 
	defb 04eh,04fh,020h,048h,041h,020h,053h,049h,044h,04fh,020h,045h,04eh,020h,056h,041h	; d9eb  NO HA SIDO EN VA
	defb 04eh,04fh,020h,050h,055h,045h,053h,020h,04ch,041h,020h,04ch,045h,04ah,041h,04eh	; d9fb  NO PUES LA LEJAN
	defb 041h,020h,043h,04fh,04ch,04fh,04eh,049h,041h,020h,044h,045h,04ch,020h,049h,04dh	; da0b  A COLONIA DEL IM
	defb 050h,045h,052h,049h,04fh,020h,04ch,04ch,041h,04dh,041h,044h,041h,020h,054h,049h	; da1b  PERIO LLAMADA TI
	defb 045h,052h,052h,041h,020h,048h,041h,020h,053h,049h,044h,04fh,020h,04ch,049h,042h	; da2b  ERRA HA SIDO LIB
	defb 045h,052h,041h,044h,041h,020h,044h,045h,020h,04ch,04fh,053h,020h,049h,04eh,056h	; da3b  ERADA DE LOS INV
	defb 041h,053h,04fh,052h,045h,053h,020h,059h,020h,050h,055h,045h,044h,045h,020h,053h	; da4b  ASORES Y PUEDE S
	defb 045h,052h,020h,048h,041h,042h,049h,054h,041h,044h,041h,020h,044h,045h,020h,04eh	; da5b  ER HABITADA DE N
	defb 055h,045h,056h,04fh,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h	; da6b  UEVO            
	defb 020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h	; da7b                  
	defb 020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,02fh,052h,045h	; da8b               /RE
	defb 050h,049h,054h,04fh,020h,020h,04dh,045h,04eh,053h,041h,04ah,045h,020h,020h,020h	; da9b  PITO  MENSAJE   
	defb 020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h	; daab                  
	defb 020h,020h,020h,020h,020h,020h,000h,0f3h,031h,039h,0dch,03ah,0c1h,0fch,021h,000h	; dabb        ..19.:..!.
	defb 000h,0cdh,024h,000h,031h,039h,0dch,0cdh,009h,0dbh,0cdh,025h,0dbh,0cdh,013h,0dbh	; dacb  ..$.19.....%....
	defb 0ddh,021h,000h,0ddh,011h,001h,09dh,0ddh,0e5h,0d5h,0ddh,07eh,000h,0cdh,0edh,000h	; dadb  .!.........~....
	defb 0d1h,0ddh,0e1h,03eh,006h,0cbh,043h,020h,002h,03eh,00fh,0cdh,032h,0dbh,0ddh,02bh	; daeb  ...>..C .>..2..+
	defb 01bh,07ah,0b3h,020h,0e2h,0cdh,00eh,0dbh,02ah,002h,040h,0c3h,003h,040h,03eh,008h	; dafb  .z. ....*.@..@>.
	defb 0d3h,0abh,0c9h,03eh,009h,0d3h,0abh,0c9h,006h,000h,0c5h,03eh,0ffh,0cdh,0edh,000h	; db0b  ...>.......>....
	defb 000h,000h,000h,0c1h,010h,0f4h,0afh,0c3h,0edh,000h,006h,00ah,021h,000h,000h,02bh	; db1b  ............!..+
	defb 07dh	; db2b

; ----------------------------------------------------------------------
; DATOS restos_memoria: Restos: un programa de grabar en cinta, una lista de
;   ceros y la pila
;   0xdb2c..0xdc3b  (271 bytes)
DATA_restos_memoria:
	defb 0b4h,020h,0fbh,010h,0f6h,0c9h,0d3h,099h,03eh,087h,0d3h,099h,0c9h,000h,000h,000h	; db2c  . ......>.......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; db3c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; db4c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; db5c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; db6c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; db7c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; db8c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; db9c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; dbac  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; dbbc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; dbcc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; dbdc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; dbec  ................
	defb 000h,000h,000h,000h,000h,0b0h,0d7h,0c3h,0b0h,0d7h,0c3h,00fh,0dch,0c3h,02ch,0dch	; dbfc  ..............,.
	defb 0c3h,043h,0dch,0edh,073h,004h,0f3h,031h,000h,0dch,0cdh,068h,0f3h,0fbh,0cdh,034h	; dc0c  .C..s..1...h...4
	defb 040h,0f5h,0cdh,06bh,0f3h,0fbh,0f1h,0edh,07bh,004h,0f3h,03eh,000h,0c8h,03dh,0c9h	; dc1c  @..k....{..>..=.
	defb 0edh,088h,04ch,04ch,01ah,036h,01ah,0ebh,0dah,036h,09ch,037h,0dch,040h,0cdh	; dc2c  ..LL.6...6.7.@.

; ----------------------------------------------------------------------
; DATOS restos_msxdos: Restos de MSX-DOS y de un programa en BASIC: PULSA
;   RETURN, LAST-MISION y TECLEE MASTER
;   0xdc3b..0xdd01  (198 bytes)
DATA_restos_msxdos:
	defb 06bh,0f3h,0fbh,0edh,07bh,004h,0f3h,0c9h,079h,0edh,073h,004h,0f3h,031h,000h,0dch	; dc3b  k...{...y.s..1..
	defb 0cdh,068h,0f3h,0fbh,0cdh,08fh,040h,0cdh,06bh,0f3h,0fbh,0edh,07bh,004h,0f3h,0c9h	; dc4b  .h....@.k...{...
	defb 000h,043h,04fh,04dh,04dh,041h,04eh,044h,020h,043h,04fh,04dh,000h,000h,001h,000h	; dc5b  .COMMAND COM....
	defb 000h,01ah,000h,000h,0cfh,00eh,0bch,082h,040h,002h,02bh,000h,031h,000h,006h,000h	; dc6b  ........@.+.1...
	defb 000h,000h,01ah,000h,000h,002h,000h,091h,022h,050h,055h,04ch,053h,041h,020h,052h	; dc7b  ........"PULSA R
	defb 045h,054h,055h,052h,04eh,022h,000h,02bh,080h,003h,000h,085h,020h,041h,024h,000h	; dc8b  ETURN".+.... A$.
	defb 03fh,080h,00ah,000h,0cfh,020h,022h,04ch,041h,053h,054h,02dh,04dh,049h,053h,049h	; dc9b  ?.... "LAST-MISI
	defb 04fh,04eh,022h,000h,063h,080h,014h,000h,0d0h,020h,022h,043h,041h,053h,03ah,04ch	; dcab  ON".c.... "CAS:L
	defb 041h,053h,054h,02dh,04dh,049h,053h,049h,04fh,04eh,022h,02ch,00ch,000h,0ddh,02ch	; dcbb  AST-MISION",...,
	defb 00ch,0f0h,0deh,02ch,00ch,000h,0ddh,000h,079h,080h,01eh,000h,091h,020h,022h,054h	; dccb  ...,....y.... "T
	defb 045h,043h,04ch,045h,045h,020h,04dh,041h,053h,054h,045h,052h,022h,000h,085h,080h	; dcdb  ECLEE MASTER"...
	defb 028h,000h,05fh,053h,059h,053h,054h,045h,04dh,000h,000h,000h,01ah,03fh,0c8h,0fch	; dceb  (._SYSTEM....?..
	defb 0a0h,0fdh,04dh,00ch,0ffh,0f3h	; dcfb
