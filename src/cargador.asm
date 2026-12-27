; ==========================================================================
; THE LAST MISSION - MSX (Opera Soft) - el cargador
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x0dd00


; ======================================================================
; CODIGO 0xdd00..0xdd8f  (143 bytes)
; ======================================================================


cargador:		; Busca RAM para 0x4000, lee el juego y lo arranca
	di			;dd00   ; nadie debe interrumpir mientras se cambian ranuras
	ld b,004h		;dd01   ; cuatro ranuras
ranura_primaria:		; Prueba las cuatro ranuras, de la 3 a la 0
	push bc			;dd03   ; guarda cuantas quedan
	ld c,b			;dd04   ; la ranura
	dec c			;dd05   ; de 3 a 0
	ld a,080h		;dd06   ; el bit 7: ranura expandida
	or c			;dd08   ; con su primaria
	ld b,004h		;dd09   ; cuatro secundarias
ranura_secundaria:		; Y sus cuatro secundarias
	push bc			;dd0b   ; guarda cuantas quedan
	push af			;dd0c   ; guarda la ranura
	ld c,b			;dd0d   ; la secundaria
	and 0f3h		;dd0e   ; quita la secundaria anterior
	dec c			;dd10   ; de 3 a 0
	sla c		;dd11   ; a los bits 2 y 3
	sla c		;dd13   ; ya en su sitio
	or c			;dd15   ; junta las dos
	ld hl,04000h		;dd16   ; la pagina de 0x4000
	call 00024h		;dd19   ; BIOS ENASLT - Switches to specified slot and page definitively | ENASLT: pone esa ranura
	ld hl,04000h		;dd1c   ; el primer byte
	ld a,0aah		;dd1f   ; un dato de prueba
	ld (hl),a			;dd21   ; lo escribe
	sla a		;dd22   ; el mismo giro en A
	sla (hl)		;dd24   ; y en la memoria
	cp (hl)			;dd26   ; si es RAM, son iguales
	jr z,lee_el_juego		;dd27   ; hay RAM: a leer
	pop af			;dd29   ; la ranura, otra vez
	pop bc			;dd2a   ; las secundarias que quedan
	djnz ranura_secundaria		;dd2b   ; a la secundaria siguiente
	pop bc			;dd2d   ; las ranuras que quedan
	djnz ranura_primaria		;dd2e   ; a la ranura siguiente
	jp 00000h		;dd30   ; BIOS CHKRAM - Tests RAM and sets RAM slot for the system  [alias: STARTUP, RESET, BOOT] | sin RAM no hay juego: reinicia el ordenador
lee_el_juego:		; Lee 40193 bytes de 0xDD00 hacia abajo: la cinta va del reves
	pop hl			;dd33   ; quita de la pila la ranura
	pop hl			;dd34   ; las secundarias que quedaban
	pop hl			;dd35   ; y las primarias
	di			;dd36   ; ENASLT ha dejado pasar las interrupciones
	call enciende_motor		;dd37   ; pone en marcha la cinta
	ld sp,0f000h		;dd3a   ; la pila, fuera del juego
	call espera_guia		;dd3d   ; pasa la guia
	ld ix,cargador		;dd40   ; el ultimo byte del juego
	ld de,09d01h		;dd44   ; 40193 bytes
lee_byte:		; Un byte, y el borde cambia de color
	push ix		;dd47   ; TAPIN estropea los registros
	push de			;dd49   ; y la cuenta
	call 000e4h		;dd4a   ; BIOS TAPIN - Reads data from the tape | TAPIN: un byte de la cinta
	pop de			;dd4d   ; la cuenta, otra vez
	pop ix		;dd4e   ; y la direccion
	ld (ix+000h),a		;dd50   ; a su sitio
	bit 0,e		;dd53   ; par o impar?
	ld a,006h		;dd55   ; rojo oscuro
	jr nz,lee_byte_1		;dd57   ; impar: rojo
	ld a,00fh		;dd59   ; par: blanco
lee_byte_1:
	call color_del_borde		;dd5b   ; el borde, a rayas
	dec ix		;dd5e   ; hacia abajo
	dec de			;dd60   ; un byte menos por leer
	ld a,e			;dd61   ; quedan bytes?
	or d			;dd62   ; cero si no queda ninguno
	jr nz,lee_byte		;dd63   ; a por el siguiente
	call para_motor		;dd65   ; apaga la cinta
	ld hl,(04003h)		;dd68   ; no sirve de nada: el juego pone HL enseguida
	jp 04003h		;dd6b   ; arranca el juego
espera_guia:		; Pasa la guia: 200 bytes y los que haya hasta un cero
	ld b,0c8h		;dd6e   ; 200 bytes
espera_guia_1:
	push bc			;dd70   ; TAPIN lo estropea
	call 000e4h		;dd71   ; BIOS TAPIN - Reads data from the tape | TAPIN: un byte de la guia
	pop bc			;dd74   ; los que quedan
	djnz espera_guia_1		;dd75   ; hasta 200
espera_guia_2:
	call 000e4h		;dd77   ; BIOS TAPIN - Reads data from the tape | TAPIN: y sigue
	or a			;dd7a   ; un cero acaba la guia
	jr nz,espera_guia_2		;dd7b   ; hasta encontrarlo
	ret			;dd7d   ; detras va el juego
enciende_motor:		; Pone en marcha el motor de la cinta
	ld a,008h		;dd7e   ; PC4 a cero: motor en marcha
	out (0abh),a		;dd80   ; al 8255
	ret			;dd82   ; la cinta ya anda
para_motor:		; Lo apaga
	ld a,009h		;dd83   ; PC4 a uno: motor parado
	out (0abh),a		;dd85   ; al 8255
	ret			;dd87   ; la cinta ya esta quieta
color_del_borde:		; Escribe A en el registro 7 del VDP
	out (099h),a		;dd88   ; el color
	ld a,087h		;dd8a   ; el registro 7
	out (099h),a		;dd8c   ; ahi va
	ret			;dd8e   ; el borde ya ha cambiado

; ----------------------------------------------------------------------
; DATOS restos_1: Sin uso: numeros de otro programa
;   0xdd8f..0xdda8  (25 bytes)
DATA_restos_1:
	defb 038h,000h,000h,000h,0ach,0fch,0fch,000h,003h,000h,038h,000h,054h,0ffh,0fch,000h	; dd8f  8.........8.T...
	defb 003h,000h,0a2h,000h,092h,0f3h,054h,0ffh,0d0h	; dd9f  ......T..

; ----------------------------------------------------------------------
; DATOS restos_ranuras: Sin uso: rutinas de llamada entre ranuras, como las de
;   la BIOS, cortadas
;   0xdda8..0xde7c  (212 bytes)
DATA_restos_ranuras:
	defb 0ddh,0ddh,0e5h,0fdh,0e5h,0e5h,0d5h,0c5h,0f5h,0d9h,008h,0f5h,0e5h,02ah,0d2h,0ddh	; dda8  .............*..
	defb 07dh,0b4h,0e1h,0ddh,021h,038h,000h,0fdh,02ah,0c0h,0fch,020h,023h,0f1h,0edh,073h	; ddb8  }...!8..*.. #..s
	defb 0d2h,0ddh,031h,0a9h,0ddh,0cdh,01ch,000h,0f3h,031h,000h,000h,0e5h,021h,000h,000h	; ddc8  ..1......1...!..
	defb 022h,0d2h,0ddh,0e1h,008h,0d9h,0f1h,0c1h,0d1h,0e1h,0fdh,0e1h,0ddh,0e1h,0fbh,0c9h	; ddd8  "...............
	defb 0f1h,0cdh,01ch,000h,018h,0eeh,0cdh,0bch,0deh,0fah,0feh,0ddh,0dbh,0a8h,057h,0a1h	; dde8  ..............W.
	defb 0b0h,0cdh,080h,0f3h,07bh,0c9h,0cdh,00bh,0dfh,0cah,018h,0dfh,0e5h,0cdh,0e1h,0deh	; ddf8  ....{...........
	defb 0e3h,0c5h,0cdh,0eeh,0ddh,018h,021h,0d5h,0cdh,0bch,0deh,0fah,01fh,0deh,0d1h,0dbh	; de08  ......!.........
	defb 0a8h,057h,0a1h,0b0h,0c3h,085h,0f3h,0cdh,00bh,0dfh,0cah,01eh,0dfh,0e3h,0e5h,0cdh	; de18  .W..............
	defb 0e1h,0deh,0d1h,0e3h,0c5h,0cdh,00fh,0deh,0c1h,0e3h,0f5h,078h,0e6h,03fh,0b1h,0cdh	; de28  ...........x.?..
	defb 046h,000h,0f1h,0e1h,0c9h,0e3h,0f5h,0d5h,07eh,0f5h,0fdh,0e1h,023h,05eh,023h,056h	; de38  F.......~...#^#V
	defb 023h,0d5h,0ddh,0e1h,0d1h,0f1h,0e3h,0d9h,008h,0fdh,0e5h,0f1h,0ddh,0e5h,0e1h,0cdh	; de48  #...............
	defb 0bch,0deh,0fah,066h,0deh,0dbh,0a8h,0f5h,0a1h,0b0h,0d9h,0c3h,08ch,0f3h,0cdh,00bh	; de58  ...f............
	defb 0dfh,0cah,026h,0dfh,0cdh,0e1h,0deh,0f5h,0fdh,0e1h,0e5h,0c5h,04fh,006h,000h,07dh	; de68  ..&.........O..}
	defb 0a4h,07ah,0feh,009h	; de78

; ----------------------------------------------------------------------
; DATOS restos_2: Sin uso: un trozo de otro programa
;   0xde7c..0xde92  (22 bytes)
DATA_restos_2:
	defb 0d2h,0c9h,06eh,0f7h,08fh,0a7h,06ah,0e5h,0c3h,0f4h,06eh,07ah,0feh,009h,0d2h,095h	; de7c  ..n...j...nz....
	defb 06eh,0f7h,08fh,0e7h,069h,0c9h	; de8c

; ----------------------------------------------------------------------
; DATOS restos_nombre: Sin uso: el nombre LAST-MISION
;   0xde92..0xde9e  (12 bytes)
DATA_restos_nombre:
	defb 000h,04ch,041h,053h,054h,02dh,04dh,049h,053h,049h,04fh,04eh	; de92  .LAST-MISION

; ----------------------------------------------------------------------
; DATOS restos_3: Sin uso: ceros y numeros sueltos
;   0xde9e..0xdebc  (30 bytes)
DATA_restos_3:
	defb 000h,000h,001h,000h,008h,001h,000h,000h,072h,0a8h,07ah,078h,040h,004h,035h,000h	; de9e  ........r.zx@.5.
	defb 035h,000h,000h,000h,000h,008h,001h,000h,000h,077h,0e1h,079h,018h,0dah	; deae  5........w.y..

; ----------------------------------------------------------------------
; DATOS restos_ranuras_2: Sin uso: mas trozos de las rutinas de ranuras
;   0xdebc..0xdef1  (53 bytes)
DATA_restos_ranuras_2:
	defb 0f3h,0f5h,07ch,007h,007h,0e6h,003h,05fh,01ch,03eh,0c0h,007h,007h,01dh,020h,0fbh	; debc  ..|...._.>.... .
	defb 05fh,02fh,04fh,0f1h,0f5h,0e6h,003h,047h,004h,03eh,0abh,0c6h,055h,010h,0fch,057h	; decc  _/O....G.>..U..W
	defb 0a3h,047h,0f1h,0a7h,0c9h,0f5h,07ah,0e6h,0c0h,04fh,0f1h,0f5h,057h,0dbh,0a8h,047h	; dedc  .G....z..O..W..G
	defb 0e6h,03fh,0b1h,0f5h,07ah	; deec
