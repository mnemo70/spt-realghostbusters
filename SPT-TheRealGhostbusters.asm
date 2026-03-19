**********************************************************
* "The Real Ghostbusters" Cracktro
* by Spreadpoint
*
* Code: MnemoTroN
* Font: MnemoTroN
* Logo: Marvin & Mike
* Music: David Whittaker
*
* Disassembled with ReSource V6.06
*
* Fixes:
*   - Startup code by StingRay
*   - CPU independant waits
*   - Handle variable addressing for bitplane addresses
*   - Re-ripped uninitialized music routine
*
* Known faults:
*   - Not compatible with faster Amigas because Copper
*     list is not double-buffered
**********************************************************
*
* Original Memory Map
* 30000 - 45E68
*
* 31a0e - 3218e  Font
*   1st line 31A0E
*   2nd line 31C8E
*   3rd line 31F0E
* 3218e - 37f50  Spreadpoint logo
* 40000 - 45e68  David Whittaker music
*
* 70000          Bitplane A, 48 bytes * 200 lines
* 73000          Bitplane B, 48 bytes * 200 lines
* 76000          Scroll bitplane, 50 bytes * 16 lines
*

;_LVOCloseLibrary:	equ	-$19E
;_LVOOpenLibrary:	equ	-$228


	section	main,code_c

;Include StringRay's startup code. Calls MAIN.

	include	"startup.i"

;	movem.l	d0-d7/a0-a6,-(sp)
;	move.l	#MAIN,$80
;	trap	#0
;	movem.l	(sp)+,d0-d7/a0-a6
;	moveq	#0,d0
;	rts

MAIN:
;	move.w	#$2700,sr

;Turn off disk drive motor
	move.b	#$87,$BFD100
	nop
	nop
	nop
	move.b	#$FF,$BFD100

;Removed absolute clear
;	lea	$60000,a0
;lbC000038:
;	clr.l	(a0)+
;	cmp.l	#$78000,a0
;	bne.s	lbC000038

;New: Clear BSS hunk
	lea	buffer0,a0
	move.w	#(BssSize/4)-1,d0
	moveq	#0,d1
clearloop:
	move.l	d1,(a0)+
	dbf	d0,clearloop

	lea	lbW00100E,a1
	move.w	#$4511,d1
	move.w	#199,d0
	lea	sinepalette,a0
lbC000056:
	cmp.w	#$11,d1
	bne.s	lbC000062
	move.l	#$FFDFFFFE,(a1)+
lbC000062:
	move.w	d1,(a1)+
	move.w	#$FFFE,(a1)+
	add.w	#$100,d1
	move.w	#$182,(a1)+
	move.w	(a0),(a1)+
	move.w	#$186,(a1)+
	move.w	(a0)+,(a1)+
	cmp.l	#sinepalette_end,a0
	bne.s	lbC000086
	lea	sinepalette,a0
lbC000086:
	dbra	d0,lbC000056

	move.l	#sptlogo,d0
	lea	cop_logobpl,a0
	moveq	#2,d1
lbC000098:
	move.w	d0,4(a0)
	swap	d0
	move.w	d0,(a0)
	swap	d0
	add.l	#200*40,d0		;$1F40
	addq.l	#8,a0
	dbra	d1,lbC000098

	moveq	#0,d0
	bsr	music			;initialize David Whittaker player

	move.w	#$20,$DFF096
	move.l	#copperlist_logo,$DFF080
	clr.w	$DFF088
	clr.l	$DFF140
	clr.l	$DFF144
	move.w	#$8100,$DFF096

;CPU wait, about 1 sec
;	move.l	#$60000,d0
;lbC0000E8:
;	subq.l	#1,d0
;	bne.s	lbC0000E8

	lea	$DFF000,a5

	moveq	#50,d0
	bsr	WaitFrames

	bsr	fade_in

;CPU wait, about 2 secs
;	move.l	#$B0000,d0
;lbC0000FC:
;	subq.l	#1,d0
;	bne.s	lbC0000FC

	moveq	#2*50,d0
	bsr	WaitFrames

	bsr	fade_out

	bsr	setcop_scrbpl
	move.l	#copperlist,$80(a5)
mainloop:
	cmp.b	#$00,6(a5)		;wait for VPOS 112
	bne.s	mainloop
	btst	#0,5(a5)
	bne.s	mainloop

	bsr.s	scrollsine
	bsr	music+$E		;run music

	btst	#6,$BFE001
	bne.s	mainloop

	bsr	music+$1C		;stop music

lbC000134:
	btst	#6,$DFF002
	bne.s	lbC000134

;	move.l	4.w,a6
;	lea	gfxname(pc),a1
;	moveq	#0,d0
;	jsr	_LVOOpenLibrary(a6)
;	move.l	d0,a1
;	move.l	$26(a1),$80(a5)
;	clr.w	$88(a5)
;	jsr	_LVOCloseLibrary(a6)
;	move.w	#$8020,$96(a5)
;	move.w	#$100,$96(a5)
;	clr.w	$180(a5)
;	move.w	#$2000,sr
;	rte
	rts

;Added: Wait specified number of frames
;D0 = Number of frames minus 1
WaitFrames:
	cmp.b	#$80,6(a5)
	bne.s	WaitFrames
.sync:
	cmp.b	#$80,6(a5)
	beq.s	.sync
	dbf	d0,WaitFrames
	rts

scrollsine:
	btst	#2,$16(a5)
	beq	lbC000258
	tst.w	wait_counter
	beq.s	lbC00018E
	subq.w	#1,wait_counter
	bra	lbC000258

lbC00018E:

WaitBlit2:
	btst	#6,$DFF002
	bne.s	WaitBlit2

	move.l	#scrollbuffer+2,$50(a5)	;$76002
	move.l	#scrollbuffer,$54(a5)	;$76000
	move.l	#$20002,$64(a5)
	move.l	#$FFFFFFFF,$44(a5)
	move.l	#$C9F00000,$40(a5)
	move.w	#16<<6+$18,$58(a5)	;$418

	subq.w	#4,pixel_counter
	bne	lbC000258
	move.w	#$10,pixel_counter
	move.l	scrollptr,a0
	move.b	(a0),d0
	cmp.b	#' ',d0
	beq.s	blit_wave		;no need to blit empty character
	cmp.b	#'$',d0			;special char: wait
	bne.s	not_wait
	move.w	#150,wait_counter
	bra.s	blit_wave

not_wait:
	lea	chartab,a0
	move.w	#$FFFF,d1
lbC000200:
	addq.w	#1,d1
	cmp.b	(a0)+,d0
	bne.s	lbC000200
	lsl.w	#2,d1
	lea	charaddr,a0
	move.l	(a0,d1.w),d0
lbC000212:
	btst	#6,$DFF002
	bne.s	lbC000212
	move.l	d0,$50(a5)
	move.l	#scrollbuffer+$2E,$54(a5)	;$7602E
	move.l	#$260030,$64(a5)
	move.w	#$9F0,$40(a5)
	move.w	#16<<6+1,$58(a5)		;$401

blit_wave:
	addq.l	#1,scrollptr
	cmp.l	#scrolltext_end,scrollptr
	bne.s	lbC000258
	move.l	#scrolltext,scrollptr
lbC000258:

WaitBlit1:
	btst	#6,$DFF002
	bne.s	WaitBlit1
;	move.w	#7,$54(a5)		;Abs address
;	move.w	cop_scrbpl0lo,$56(a5)
	move.l	ptr_bitplane0,$54(a5)
	clr.w	$66(a5)
	move.w	#$100,$40(a5)
	move.w	#$3258,$58(a5)		;Clear other buffer 201<<6+

WaitBlit3:
	btst	#6,$DFF002
	bne.s	WaitBlit3

	move.w	#$BFA,$40(a5)
	move.l	#$002E0000,$60(a5)
	move.l	#$0030002E,$64(a5)
	move.w	sine_index,d2
	lea	sinetab,a0
	move.l	#scrollbuffer+2,d1	;$76002
;	move.l	#buffer0+$30,d5	;$70030
;	add.w	cop_scrbpl0lo,d5	;LO address of work bitplane
	moveq	#$30,d5			;Newly added
	add.l	ptr_bitplane0,d5

	move.w	#21,d7
	move.l	#$80008000,d0
lbC0002A0:
	moveq	#15,d6
lbC0002A2:
	moveq	#0,d3
	move.b	(a0,d2.w),d3
	move.l	d3,d4
	lsl.w	#5,d3
	lsl.w	#4,d4
	add.w	d4,d3
	add.l	d5,d3
lbC0002B2:
	btst	#6,$DFF002
	bne.s	lbC0002B2
	move.l	d3,$54(a5)
	move.l	d3,$48(a5)
	move.l	d1,$50(a5)
	move.l	d0,$44(a5)
	move.w	#16<<6+1,$58(a5)	;$401
	addq.w	#1,d2
	cmp.w	#720,d2			;$2D0
	bne.s	lbC0002DC
	moveq	#0,d2
lbC0002DC:
	ror.l	#1,d0
	dbra	d6,lbC0002A2

	addq.w	#2,d1
	addq.w	#2,d5
	dbra	d7,lbC0002A0

	subq.w	#4,sine_index
	bpl.s	lbC0002FA
	move.w	#716,sine_index		;last index of sine table
lbC0002FA:
;	eor.w	#$3000,cop_scrbpl0lo	;Switch address $70000/$73000
;	move.w	cop_scrbpl0lo,d0
;	add.w	#$30,d0
;	move.w	d0,cop_scrbpl1lo
	bsr	setcop_scrbpl		;Set the bitplane pointers in Copper list

;Newly added. Swap buffers and handle variable addresses
	move.l	ptr_bitplane0,d0
	move.l	ptr_bitplane1,ptr_bitplane0
	move.l	d0,ptr_bitplane1

	rts

;Newly added to handle variable addresses
setcop_scrbpl:
	move.l	ptr_bitplane0,d0
	moveq	#$30,d1
	add.l	d0,d1
	move.w	d0,cop_scrbpl0lo
	swap	d0
	move.w	d0,cop_scrbpl0hi
	move.w	d1,cop_scrbpl1lo
	swap	d1
	move.w	d1,cop_scrbpl1hi
	rts

fade_out:
	moveq	#14,d0
fade_out_loop:
	moveq	#$10,d2
.syncframe:
	cmp.b	#15,6(a5)
	bne.s	.syncframe
	btst	#0,5(a5)
	beq.s	.syncframe
	dbra	d2,.syncframe

	add.w	#$100,lbW0019EC		;fade in top line
	add.w	#$110,lbW001A00		;fade in bottom line
	lea	cop_col1,a0
	moveq	#6,d1
lbC00036C:
	move.w	(a0),d2
	move.w	d2,d3
	move.w	d2,d4
	and.w	#$F00,d2
	beq.s	lbC00037C
	sub.w	#$100,d2
lbC00037C:
	and.w	#$F0,d3
	beq.s	lbC000386
	sub.w	#$10,d3
lbC000386:
	and.w	#15,d4
	beq.s	lbC000390
	sub.w	#1,d4
lbC000390:
	or.w	d3,d2
	or.w	d4,d2
	move.w	d2,(a0)
	addq.l	#4,a0
	dbra	d1,lbC00036C
	dbra	d0,fade_out_loop
	rts

fade_in:
	moveq	#14,d0
fade_in_loop:
	cmp.b	#$80,$DFF006
	bne.s	fade_in_loop

	lea	cop_col1,a0
	lea	logopalette,a1
	moveq	#6,d1
lbC0003BC:
	move.w	(a0),d2		;get current color
	move.w	d2,d3
	move.w	d2,d4
	and.w	#$F00,d2
	and.w	#$F0,d3
	and.w	#15,d4
	move.w	(a1)+,d5	;get target color
	move.w	d5,d6
	move.w	d5,d7
	and.w	#$F00,d5
	and.w	#$F0,d6
	and.w	#15,d7
	cmp.w	d2,d5
	beq.s	lbC0003E8
	add.w	#$100,d2
lbC0003E8:
	cmp.w	d3,d6
	beq.s	lbC0003F0
	add.w	#$10,d3
lbC0003F0:
	cmp.w	d4,d7
	beq.s	lbC0003F8
	add.w	#1,d4
lbC0003F8:
	or.w	d3,d2
	or.w	d4,d2
	move.w	d2,(a0)
	addq.l	#4,a0
	dbra	d1,lbC0003BC
	dbra	d0,fade_in_loop
	rts

scrolltext:
	dc.b	'who do you call?   $                       g'
	dc.b	'hostbusters !    $    yeah!   spreadpoint,  '
	dc.b	'  css    and    defjam    present:   the rea'
	dc.b	'l ghostbusters!$                 cracked by '
	dc.b	' mtn of spreadpoint  $for the  spreadpoint -'
	dc.b	'- css -- defjam - cooperation!              '
	dc.b	'          now some messages from michael:   '
	dc.b	'     1. always send my stamps back, contacts'
	dc.b	' !!            2. hey, gregor of mad monks! '
	dc.b	'who will crack your two originals the year n'
	dc.b	'ow ??           3. hey, chris, i do not know'
	dc.b	' if you are still a member of mad monks, but'
	dc.b	' you should leave these shitheads as soon as'
	dc.b	' possible.            4. hey, oracle!  nice '
	dc.b	'crack on    run the gauntlet    but your boo'
	dc.b	'tintro was stolen from us! why?          phe'
	dc.b	'w!  we hope you are waiting for the contact '
	dc.b	'address...coming up right now!              '
	dc.b	'    contact spreadpoint at:         plk 0790'
	dc.b	'81 c, 2820 bremen 70, f.r.g.            or  '
	dc.b	'          plk 022766 c, 1000 berlin 51      '
	dc.b	'              if you are a great coder or gr'
	dc.b	'aphic artist contact us !!                  '
	dc.b	'      the greetings hover this time to:     '
	dc.b	'    aces                      alpha flight  '
	dc.b	'                    bamiga sector one       '
	dc.b	'               cosmos                      d'
	dc.b	'.o.c                      double density cre'
	dc.b	'w                      high quality cracking'
	dc.b	's                      northstar and silents'
	dc.b	'                      oracle                '
	dc.b	'      piranhas                      prophets'
	dc.b	' ag                      quartex            '
	dc.b	'          red sector                       t'
	dc.b	'he band                      thorax         '
	dc.b	'             trilogy                      tr'
	dc.b	'istar                      tsk-crew and accu'
	dc.b	'mulators                      vision factory'
	dc.b	' and bencor brothers                     wor'
	dc.b	'ld of wonders                      coming so'
	dc.b	'on:    our next exciting crack!             '
	dc.b	'                                      '
scrolltext_end:
	even

pixel_counter:
	dc.w	4

scrollptr:
	dc.l	scrolltext

sine_index:
	dc.w	0

wait_counter:
	dc.w	60

;Newly added
ptr_bitplane0:
	dc.l	buffer0
ptr_bitplane1:
	dc.l	buffer1

gfxname:
	dc.b	'graphics.library',0

chartab:
	dc.b	' abcdefghijklmnopqrstuvwxyz0123456789!,.;:-()&* +=?'''
	even

logopalette:
	dc.w	$EEE
	dc.w	$DDD
	dc.w	$CCC
	dc.w	$BBB
	dc.w	$AAA
	dc.w	$999
	dc.w	15
	dc.w	0

charaddr:
	dc.l	font
	dc.l	font+2
	dc.l	font+4
	dc.l	font+6
	dc.l	font+8
	dc.l	font+10
	dc.l	font+12
	dc.l	font+14
	dc.l	font+16
	dc.l	font+18
	dc.l	font+20
	dc.l	font+22
	dc.l	font+24
	dc.l	font+26
	dc.l	font+28
	dc.l	font+30
	dc.l	font+32
	dc.l	font+34
	dc.l	font+36
	dc.l	font+38
;+$280
	dc.l	font+$280
	dc.l	font+$282
	dc.l	font+$284
	dc.l	font+$286
	dc.l	font+$288
	dc.l	font+$28A
	dc.l	font+$28C
	dc.l	font+$28E
	dc.l	font+$290
	dc.l	font+$292
	dc.l	font+$294
	dc.l	font+$296
	dc.l	font+$298
	dc.l	font+$29A
	dc.l	font+$29C
	dc.l	font+$29E
	dc.l	font+$2A0
	dc.l	font+$2A2
	dc.l	font+$2A4
	dc.l	font+$2A6
;+$500
	dc.l	font+$500
	dc.l	font+$502
	dc.l	font+$504
	dc.l	font+$506
	dc.l	font+$508
	dc.l	font+$50A
	dc.l	font+$50C
	dc.l	font+$50E
	dc.l	font+$510
	dc.l	font+$512
	dc.l	font+$514
	dc.l	font+$516

sinetab:
	dc.b	$5C,$5B,$5A,$59,$58,$57,$57,$56
	dc.b	$55,$54,$53,$53,$52,$51,$50,$4F
	dc.b	$4F,$4E,$4D,$4C,$4C,$4B,$4A,$49
	dc.b	$48,$48,$47,$46,$45,$44,$44,$43
	dc.b	$42,$41,$41,$40,$3F,$3E,$3E,$3D
	dc.b	$3C,$3B,$3B,$3A,$39,$38,$38,$37
	dc.b	$36,$35,$35,$34,$33,$32,$32,$31
	dc.b	$30,$30,$2F,$2E,$2E,$2D,$2C,$2B
	dc.b	$2B,$2A,$29,$29,$28,$27,$27,$26
	dc.b	$25,$25,$24,$23,$23,$22,$22,$21
	dc.b	$20,$20,$1F,$1F,$1E,$1D,$1D,$1C
	dc.b	$1C,$1B,$1A,$1A,$19,$19,$18,$18
	dc.b	$17,$17,$16,$16,$15,$15,$14,$14
	dc.b	$13,$13,$12,$12,$11,$11,$10,$10
	dc.b	15,15,14,14,13,13,13,12
	dc.b	12,11,11,11,10,10,10,9
	dc.b	9,8,8,8,7,7,7,7
	dc.b	6,6,6,5,5,5,5,4
	dc.b	4,4,4,3,3,3,3,2
	dc.b	2,2,2,2,2,1,1,1
	dc.b	1,1,1,1,0,0,0,0
	dc.b	0,0,0,0,0,0,0,0
	dc.b	0,0,0,0,0,0,0,0
	dc.b	0,0,0,0,0,0,0,0
	dc.b	0,0,0,0,0,1,1,1
	dc.b	1,1,1,1,2,2,2,2
	dc.b	2,2,3,3,3,3,4,4
	dc.b	4,4,5,5,5,5,6,6
	dc.b	6,7,7,7,7,8,8,8
	dc.b	9,9,10,10,10,11,11,11
	dc.b	12,12,13,13,13,14,14,15
	dc.b	15,$10,$10,$11,$11,$12,$12,$13
	dc.b	$13,$14,$14,$15,$15,$16,$16,$17
	dc.b	$17,$18,$18,$19,$19,$1A,$1A,$1B
	dc.b	$1C,$1C,$1D,$1D,$1E,$1F,$1F,$20
	dc.b	$20,$21,$22,$22,$23,$23,$24,$25
	dc.b	$25,$26,$27,$27,$28,$29,$29,$2A
	dc.b	$2B,$2B,$2C,$2D,$2D,$2E,$2F,$30
	dc.b	$30,$31,$32,$32,$33,$34,$35,$35
	dc.b	$36,$37,$38,$38,$39,$3A,$3B,$3B
	dc.b	$3C,$3D,$3E,$3E,$3F,$40,$41,$41
	dc.b	$42,$43,$44,$44,$45,$46,$47,$48
	dc.b	$48,$49,$4A,$4B,$4C,$4C,$4D,$4E
	dc.b	$4F,$4F,$50,$51,$52,$53,$53,$54
	dc.b	$55,$56,$57,$57,$58,$59,$5A,$5B
	dc.b	$5C,$5C,$5D,$5E,$5F,$60,$60,$61
	dc.b	$62,$63,$64,$64,$65,$66,$67,$68
	dc.b	$68,$69,$6A,$6B,$6B,$6C,$6D,$6E
	dc.b	$6F,$6F,$70,$71,$72,$73,$73,$74
	dc.b	$75,$76,$76,$77,$78,$79,$79,$7A
	dc.b	$7B,$7C,$7C,$7D,$7E,$7F,$7F,$80
	dc.b	$81,$82,$82,$83,$84,$85,$85,$86
	dc.b	$87,$87,$88,$89,$8A,$8A,$8B,$8C
	dc.b	$8C,$8D,$8E,$8E,$8F,$90,$90,$91
	dc.b	$92,$92,$93,$94,$94,$95,$95,$96
	dc.b	$97,$97,$98,$98,$99,$9A,$9A,$9B
	dc.b	$9B,$9C,$9D,$9D,$9E,$9E,$9F,$9F
	dc.b	$A0,$A0,$A1,$A1,$A2,$A2,$A3,$A3
	dc.b	$A4,$A4,$A5,$A5,$A6,$A6,$A7,$A7
	dc.b	$A8,$A8,$A9,$A9,$AA,$AA,$AA,$AB
	dc.b	$AB,$AC,$AC,$AC,$AD,$AD,$AD,$AE
	dc.b	$AE,$AF,$AF,$AF,$B0,$B0,$B0,$B0
	dc.b	$B1,$B1,$B1,$B2,$B2,$B2,$B2,$B3
	dc.b	$B3,$B3,$B3,$B4,$B4,$B4,$B4,$B5
	dc.b	$B5,$B5,$B5,$B5,$B5,$B6,$B6,$B6
	dc.b	$B6,$B6,$B6,$B6,$B7,$B7,$B7,$B7
	dc.b	$B7,$B7,$B7,$B7,$B7,$B7,$B7,$B7
	dc.b	$B7,$B7,$B7,$B7,$B8,$B7,$B7,$B7
	dc.b	$B7,$B7,$B7,$B7,$B7,$B7,$B7,$B7
	dc.b	$B7,$B7,$B7,$B7,$B7,$B6,$B6,$B6
	dc.b	$B6,$B6,$B6,$B6,$B5,$B5,$B5,$B5
	dc.b	$B5,$B5,$B4,$B4,$B4,$B4,$B3,$B3
	dc.b	$B3,$B3,$B2,$B2,$B2,$B2,$B1,$B1
	dc.b	$B1,$B0,$B0,$B0,$B0,$AF,$AF,$AF
	dc.b	$AE,$AE,$AD,$AD,$AD,$AC,$AC,$AC
	dc.b	$AB,$AB,$AA,$AA,$AA,$A9,$A9,$A8
	dc.b	$A8,$A7,$A7,$A6,$A6,$A5,$A5,$A4
	dc.b	$A4,$A3,$A3,$A2,$A2,$A1,$A1,$A0
	dc.b	$A0,$9F,$9F,$9E,$9E,$9D,$9D,$9C
	dc.b	$9B,$9B,$9A,$9A,$99,$98,$98,$97
	dc.b	$97,$96,$95,$95,$94,$94,$93,$92
	dc.b	$92,$91,$90,$90,$8F,$8E,$8E,$8D
	dc.b	$8C,$8C,$8B,$8A,$89,$89,$88,$87
	dc.b	$87,$86,$85,$85,$84,$83,$82,$82
	dc.b	$81,$80,$7F,$7F,$7E,$7D,$7C,$7C
	dc.b	$7B,$7A,$79,$79,$78,$77,$76,$76
	dc.b	$75,$74,$73,$73,$72,$71,$70,$6F
	dc.b	$6F,$6E,$6D,$6C,$6B,$6B,$6A,$69
	dc.b	$68,$68,$67,$66,$65,$64,$64,$63
	dc.b	$62,$61,$60,$60,$5F,$5E,$5D,$5C
	even

sinepalette:
	dc.w	$F00,$F10,$F20,$F30,$F40,$F50,$F60,$F70
	dc.w	$F80,$F90,$FA0,$FB0,$FC0,$FD0,$FE0,$FF0
	dc.w	$FF1,$FF2,$FF3,$FF4,$FF5,$FF6,$FF7,$FF8
	dc.w	$FF9,$FFA,$FFB,$FFC,$FFD,$FFE,$FFF,$EEF
	dc.w	$DDF,$CCF,$BBF,$AAF,$99F,$88F,$77F,$66F
	dc.w	$55F,$44F,$33F,$22F,$11F,15,$1F,$2F
	dc.w	$3F,$4F,$5F,$6F,$7F,$8F,$9F,$AF
	dc.w	$BF,$CF,$DF,$EF,$FF,$1EE,$2DD,$3CC
	dc.w	$4BB,$5AA,$699,$788,$877,$966,$A55,$B44
	dc.w	$C33,$D22,$E11
sinepalette_end:

copperlist:
	dc.w	$8E,$4571
	dc.w	$90,$DD1
	dc.w	$92,$30
	dc.w	$94,$D8
	dc.w	$E0
cop_scrbpl0hi:
	dc.w	0
	dc.w	$E2
cop_scrbpl0lo:
	dc.w	0
	dc.w	$E4
cop_scrbpl1hi:
	dc.w	0
	dc.w	$E6
cop_scrbpl1lo:
	dc.w	0
	dc.w	$108,4
	dc.w	$10A,4
	dc.w	$102,1
	dc.w	$100,$2200
	dc.w	$104,0
	dc.w	$180,0
	dc.w	$184,$888
	dc.w	$4111,$FFFE
	dc.w	$180,$F00
	dc.w	$4211,$FFFE
	dc.w	$180
	dc.w	0
lbW00100E:
	ds.b	200*12+4

	dc.w	$E11,$FFFE
	dc.w	$180,$FF0
	dc.w	$F11,$FFFE
	dc.w	$180,0
	dc.w	0,$FFFF
	dc.w	0,$FFFE

copperlist_logo:
	dc.w	$8E,$4581
	dc.w	$90,$DC1
	dc.w	$92,$38
	dc.w	$94,$D0
	dc.w	$E0
cop_logobpl:
	dc.w	0
	dc.w	$E2
	dc.w	0
	dc.w	$E4
	dc.w	0
	dc.w	$E6
	dc.w	0
	dc.w	$E8
	dc.w	0
	dc.w	$EA
	dc.w	0
	dc.w	$108,0
	dc.w	$10A,0
	dc.w	$102,0
	dc.w	$100,$3200
	dc.w	$104,0
	dc.w	$180,0
	dc.w	$182
cop_col1:
	dc.w	0
	dc.w	$184,0
	dc.w	$186,0
	dc.w	$188,0
	dc.w	$18A,0
	dc.w	$18C,0
	dc.w	$18E,0
	dc.w	$4111,$FFFE
	dc.w	$180
lbW0019EC:
	dc.w	0
	dc.w	$4211,$FFFE
	dc.w	$180,0
	dc.w	$FFDF,$FFFE
	dc.w	$E11,$FFFE
	dc.w	$180
lbW001A00:
	dc.w	0
	dc.w	$F11,$FFFE
	dc.w	$180,0
	dc.w	$FFFF,$FFFE

; Scroller font
;$31A0E
font:
	incbin	"data/sinefont.raw"
	even

;$3218E
sptlogo:
	incbin	"data/sptlogo.raw"

;$40000
music:
	incbin	"data/ghostbusters.dw"

	section	bsschip,bss_c
buffer0:
	ds.b	48*201
buffer1:
	ds.b	48*201
scrollbuffer:
	ds.b	50*16

	cnop	0,4
BssSize	equ	*-buffer0