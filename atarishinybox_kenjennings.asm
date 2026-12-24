; ==========================================================================
; Atari "Wild"  Shiny Box 2026
;
; Ken Jennings.   
;
; Atari 8-bits.  Built with mads assembler.
; Tested on Altirra.
; Should run on anything with 16K or more of RAM.
;
; Sparkly.
; 
; The BOX is per the pattern for the 2026 VCCC3.
; ==========================================================================
;
; ==========================================================================
; T E C H N I C A L   M U S I N G S . . . .
;
; 12 Lines Mode 7 text -- custom layout due to the following...
; 
; Use narrow screen width DMA to give CPU more cycles. 
; (16 characters per line.)
;
; P/M Graphics supplies the '+' on the left/right sides of the text.
;
; The top/bottom lines of '+' are regular lines of text.
;
; 12 lines of Mode 7 text. (Narrow DMA means 16 bytes * 12 lines == 192 bytes)
; 
; 7 color gradients per line (counting the background).
;
; Some gradients scroll, some are static. 
;
; '+' are alternate yellow-ish base color gradients ($10/$E0)
; "CHRIST" are white gradient. COLPF0
; "M" is Red ($30). COLPF1
; "A" is Green ($C0). COLPF2
; "S" is Blue ($80). COLPF3
; Background is Purpley ($50) changing every 2 lines.  COLBK
;
;   0123456789ABCDEF
; 0 ..++++++++++++.. <- COLPF0, COLPF1, COLBK/$00
; 1 ..+CHRISTMASC+.. <- COLPM0, COLPF0, COLPF1, COLPF2, COLPF3, COLPM1, COLBK/$00
; 2 ..+HRISTMASCH+.. <- COLPM0, COLPF0, COLPF1, COLPF2, COLPF3, COLPM1, COLBK/$02
; 3 ..+RISTMASCHR+.. <- COLPM0, COLPF0, COLPF1, COLPF2, COLPF3, COLPM1, COLBK/$02
; 4 ..+ISTMASCHRI+.. <- COLPM0, COLPF0, COLPF1, COLPF2, COLPF3, COLPM1, COLBK/$04
; 5 ..+STMASCHRIS+.. <- COLPM0, COLPF0, COLPF1, COLPF2, COLPF3, COLPM1, COLBK/$04
; 6 ..+TMASCHRIST+.. <- COLPM0, COLPF0, COLPF1, COLPF2, COLPF3, COLPM1, COLBK/$06
; 7 ..+MASCHRISTM+.. <- COLPM0, COLPF0, COLPF1, COLPF2, COLPF3, COLPM1, COLBK/$06
; 8 ..+ASCHRISTMA+.. <- COLPM0, COLPF0, COLPF1, COLPF2, COLPF3, COLPM1, COLBK/$08
; 9 ..+SCHRISTMAS+.. <- COLPM0, COLPF0, COLPF1, COLPF2, COLPF3, COLPM1, COLBK/$08
; A ..+CHRISTMASC+.. <- COLPM0, COLPF0, COLPF1, COLPF2, COLPF3, COLPM1, COLBK/$0a
; B ..++++++++++++.. <- COLPF0, COLPF1, COLBK/$0a
; 
; All this will execute as a continuous display kernel to eliminate 
; the time of invoking and exiting from DLI.
;
; BONUS TITLE LINE:     "VCCC  2026"
; Each character is a different color.
; This is done by using Mode 6 characters, and different character color 
; registers for each of 'V', 'C', 'C', and 'C'.   Then the 
; remaining "characters" will be Player graphics: 
; P0="2", P1="0", P2="2", P3="6"
; ==========================================================================


; ==========================================================================

; Registers for POKEY
RANDOM    = $D20A ; (Read) Random number
CH        = $02FC ; KBCODE - Internal keyboard code of last key pressed. $FF is no key press.
KEY_Esc   = 28    ; Pokey keycode for Escape key

; OS Shadow Registers for GTIA
PCOLOR0 = $02C0 ; COLPM0 - Player/Missile 0 color, GTIA 9-color playfield color 0 for Background
PCOLOR1 = $02C1 ; COLPM1 - Player/Missile 1 color, GTIA 9-color playfield color 1
COLOR0 =  $02C4 ; COLPF0 - Playfield 0 color
COLOR1 =  $02C5 ; COLPF1 - Playfield 1 color
COLOR2 =  $02C6 ; COLPF2 - Playfield 2 color (Background for ANTIC modes 2, 3, and F)
COLOR3 =  $02C7 ; COLPF3 - Playfield 3 color (and fifth Player color)
COLOR4 =  $02C8 ; COLBK  - Playfield Background color (Border for modes 2, 3, and F)

; Hardware Registers for GTIA
COLPM0 = $D012 ; Player/Missile 0 color, GTIA 9-color playfield color 0 for Background
COLPM1 = $D013 ; Player/Missile 1 color, GTIA 9-color playfield color 1
COLPF0 = $D016 ; Playfield 0 color
COLPF1 = $D017 ; Playfield 1 color
COLPF2 = $D018 ; Playfield 2 color
COLPF3 = $D019 ; Playfield 3 color (and fifth Player color)
COLBK =  $D01A ; Playfield Background color

GRACTL = $D01D ; Graphics Control, P/M DMA and joystick trigger latches

ENABLE_PLAYERS =       %00000010 ; GRACTL Enable Player DMA to GRAFPx registers

HPOSP0 = $D000 ; Player 0 Horizontal Position
HPOSP1 = $D001 ; Player 1 Horizontal Position
HPOSP2 = $D002 ; Player 2 Horizontal Position
HPOSP3 = $D003 ; Player 3 Horizontal Position

COLOR_GREY =         $00 ; From black to white - That averages to grey, right?
; Some also like to think of the first color value as black.
COLOR_BLACK =        $00
; White is the same color as black, just brighter. ($F in case of using as GTIA pixel)
COLOR_WHITE =        $0F

COLOR_ORANGE1 =      $10
COLOR_ORANGE2 =      $20
COLOR_RED_ORANGE =   $30
COLOR_PINK =         $40
COLOR_PURPLE =       $50
COLOR_PURPLE_BLUE =  $60
COLOR_BLUE1 =        $70
COLOR_BLUE2 =        $80
COLOR_LITE_BLUE =    $90
COLOR_AQUA =         $A0
COLOR_BLUE_GREEN =   $B0
COLOR_GREEN =        $C0
COLOR_YELLOW_GREEN = $D0
COLOR_ORANGE_GREEN = $E0
COLOR_LITE_ORANGE =  $F0

; OS Shadow registers for ANTIC.  
SDMCTL = $022F ; DMACTL - DMA Control of ANTIC
SDLSTL = $0230 ; DLISTL - Address of Display List

; Registers/defines for ANTIC.
HSCROL = $D404 ; Horizontal Fine Scroll 0 to 16 color clocks.
VSCROL = $D405 ; Vertical Fine Scroll 0 to 16 scanlines.
PMBASE = $D407 ; Player/Missile Base Address (high) 
WSYNC =  $D40A ; Wait for Horizontal Sync
VCOUNT = $D40B ; (Read) Vertical Scan Line Counter
NMIEN =  $D40E ; Non-Maskable Interupt (NMI) Enable

ROM_CSET      = $E000
INTERNAL_PLUS = $0b   ; The plus character 
INTERNAL_0              = $10
INTERNAL_2              = $12
INTERNAL_6              = $16
INTERNAL_UPPER_C        = $23
INTERNAL_UPPER_V        = $36

ROM_INTERNAL_0    = ROM_CSET+[INTERNAL_0*8]
ROM_INTERNAL_2    = ROM_CSET+[INTERNAL_2*8]
ROM_INTERNAL_6    = ROM_CSET+[INTERNAL_6*8]
ROM_INTERNAL_PLUS = ROM_CSET+[INTERNAL_PLUS*8]

; DMACTL and SDMCTL - Enable/Disable DMA controls
ENABLE_DL_DMA          = %00100000  ; Display List DMA
PM_2LINE_RESOLUTION    = %00000000  ; Set PM DMA to 2 scan lines per update
ENABLE_PLAYER_DMA      = %00001000  ; Enable Player DMA
PLAYFIELD_WIDTH_NARROW = %00000001  ; 32 characters/128 color clocks

; Display List values.....
DL_BLANK_4 = $30 ; 4 Blank Scan lines
DL_BLANK_8 = $70       ; 8 Blank Scan lines
DL_TEXT_6  = $06 ; 5 Color, 20 Columns X 8 Scan lines, 20 bytes/line
DL_TEXT_7  = $07       ; 5 Color, 20 Columns X 16 Scan lines, 24 (overscan)  bytes/line
DL_JUMP_VB = $41       ; Display List jump to address and start Vertical Blank
DL_DLI     = %10000000 ; Enable Display List Interrupt on last scan line of graphics line
DL_LMS     = %01000000 ; Enable Reload Memory Scan address for a graphics line
DL_VSCROLL = %00100000 ; Enable Vertical scrolling for this graphics line
DL_HSCROLL = %00010000 ; Enable Horizontal scrolling for this graphics line


; OS Registers 
RTCLOK   = $12 ; and $13, and $14.  
RTCLOK60 = $14 ; incremented every jiffy/frame.
ATRACT   = $4D   ; Atari's "Attract" mode.
SETVBV   = $E45C ; JSR Vector to set interrupt vectors
SYSVBV   = $E45F ; JMP to end user Immediate VBI


; DOS Registers
DOS_RUN_ADDR = $02E0   ; Execute at the address stored here when file loading completes.


; ==========================================================================
; Page Zero variables. . . . .

	ORG $80

zSection  .by 10 ; count the line of text on screen
zScans    .by 12 ; count the scan lines updated per line
zTickTock .by 5  ; frame timer for animating color
zEvenOdd  .by 0  ; second line counter for toggling "+" colors back and forth

zBaseCOLPF0 .by COLOR_GREY+$f ; Decrement when tick tock expires

zCOLPM0 .by COLOR_ORANGE2+$b

zCOLPM1 .by COLOR_ORANGE_GREEN+$b

zCOLPF0 .by COLOR_GREY+$b

zCOLPF1 .by COLOR_PINK+$b

zCOLPF2 .by COLOR_GREEN+$b

zCOLPF3 .by COLOR_BLUE2+$b


; ==========================================================================
; Someplace to put all this without conflicts. . . . .

	ORG $4000


; ==========================================================================
; P L A Y E R   M I S S I L E   G R A P H I C S 
;
; Only declaring the space and base addresses for 2 line PMG.


PMG_BASE

	.ds 384     ; empty space

PMADR_MISSILES
PMADR_M0
PMADR_M1
PMADR_M2
PMADR_M3
	.ds 128

PMADR_P0
	.ds 128

PMADR_P1
	.ds 128

PMADR_P2
	.ds 128

PMADR_P3
	.ds 128
 


; ==========================================================================
; S C R E E N   M E M O R Y 

	.align 256     ; Safety for stupid code insertions (It should be aligned already)

; Character plan:
; '+' are alternate yellow-ish base color gradients ($10/$E0)
; "CHRIST" are white gradient. COLPF0
; "M" is Red ($30). COLPF1
; "A" is Green ($C0). COLPF2
; "S" is Blue ($80). COLPF3
; Background is Purpley ($50) changing every 2 lines.  COLBK
;
;   0123456789ABCDEF
; 0 ..++++++++++++.. <- COLPF0, COLPF1, COLBK/$00
; 1 ..+CHRISTMASC+.. <- COLPM0, COLPF0, COLPF1, COLPF2, COLPF3, COLPM1, COLBK/$00
; 2 ..+HRISTMASCH+.. <- COLPM0, COLPF0, COLPF1, COLPF2, COLPF3, COLPM1, COLBK/$02
; 3 ..+RISTMASCHR+.. <- COLPM0, COLPF0, COLPF1, COLPF2, COLPF3, COLPM1, COLBK/$02
; 4 ..+ISTMASCHRI+.. <- COLPM0, COLPF0, COLPF1, COLPF2, COLPF3, COLPM1, COLBK/$04
; 5 ..+STMASCHRIS+.. <- COLPM0, COLPF0, COLPF1, COLPF2, COLPF3, COLPM1, COLBK/$04
; 6 ..+TMASCHRIST+.. <- COLPM0, COLPF0, COLPF1, COLPF2, COLPF3, COLPM1, COLBK/$06
; 7 ..+MASCHRISTM+.. <- COLPM0, COLPF0, COLPF1, COLPF2, COLPF3, COLPM1, COLBK/$06
; 8 ..+ASCHRISTMA+.. <- COLPM0, COLPF0, COLPF1, COLPF2, COLPF3, COLPM1, COLBK/$08
; 9 ..+SCHRISTMAS+.. <- COLPM0, COLPF0, COLPF1, COLPF2, COLPF3, COLPM1, COLBK/$08
; A ..+CHRISTMASC+.. <- COLPM0, COLPF0, COLPF1, COLPF2, COLPF3, COLPM1, COLBK/$0a
; B ..++++++++++++.. <- COLPF0, COLPF1, COLBK/$0a

; 16 characters per line * 12 lines == 192 characters


; BONUS TITLE LINE:     "VCCC  2026"
; Each character is a different color.
; This is done by using Mode 6 characters, and different character color 
; registers for each of 'V', 'C', 'C', and 'C'.   Then the 
; remaining "characters" will be Player graphics: 
; P0="2", P1="0", P2="2", P3="6"

SCREEN_MEM 
; Line Title -- "   VCCC  2026   " -- COLPF0,COLPF1,COLPF2,COLPF3,COLPM0,COLPM1,COLPM2,COLPM3
	.sb "   "
	.by INTERNAL_UPPER_V,INTERNAL_UPPER_C|$40,INTERNAL_UPPER_C|$80,INTERNAL_UPPER_C|$c0
        .sb "         "

; Line 00 -- '+' using COLPF0 and COLPF1
	.sb "  "
	.REPT 6
		.by INTERNAL_PLUS     ; COLPF0
		.by INTERNAL_PLUS|$40 ; COLPF1
	.ENDR
	.sb "  "

; Line 01
	.sb "   CHRIST"
	.sb +$40,"M" ; COLPF1
	.sb +$80,"A" ; COLPF2
	.sb +$C0,"S" ; COLPF3
	.sb "C   "

; Line 02
	.sb "   HRIST"
	.sb +$40,"M" ; COLPF1
	.sb +$80,"A" ; COLPF2
	.sb +$C0,"S" ; COLPF3
	.sb "CH   "

; Line 03
	.sb "   RIST"
	.sb +$40,"M" ; COLPF1
	.sb +$80,"A" ; COLPF2
	.sb +$C0,"S" ; COLPF3
	.sb "CHR   "

; Line 04
	.sb "   IST"
	.sb +$40,"M" ; COLPF1
	.sb +$80,"A" ; COLPF2
	.sb +$C0,"S" ; COLPF3
	.sb "CHRI   "

; Line 05
	.sb "   ST"
	.sb +$40,"M" ; COLPF1
	.sb +$80,"A" ; COLPF2
	.sb +$C0,"S" ; COLPF3
	.sb "CHRIS   "

; Line 06
	.sb "   T"
	.sb +$40,"M" ; COLPF1
	.sb +$80,"A" ; COLPF2
	.sb +$C0,"S" ; COLPF3
	.sb "CHRIST   "

; Line 07
	.sb "   "
	.sb +$40,"M" ; COLPF1
	.sb +$80,"A" ; COLPF2
	.sb +$C0,"S" ; COLPF3
	.sb "CHRIST"
	.sb +$40,"M" ; COLPF1
	.sb "   "

; Line 08
	.sb "   "
	.sb +$80,"A" ; COLPF2
	.sb +$C0,"S" ; COLPF3
	.sb "CHRIST"
	.sb +$40,"M" ; COLPF1
	.sb +$80,"A" ; COLPF2
	.sb "   "

; Line 09
	.sb "   "
	.sb +$C0,"S" ; COLPF3
	.sb "CHRIST"
	.sb +$40,"M" ; COLPF1
	.sb +$80,"A" ; COLPF2
	.sb +$C0,"S" ; COLPF3
	.sb "   "

; Line 10
	.sb "   CHRIST"
	.sb +$40,"M" ; COLPF1
	.sb +$80,"A" ; COLPF2
	.sb +$C0,"S" ; COLPF3
	.sb "C   "

; Line 11 -- '+' using COLPF0 and COLPF1
	.sb "  "
	.REPT 6
		.by INTERNAL_PLUS|$40 ; COLPF1
		.by INTERNAL_PLUS     ; COLPF0
	.ENDR
	.sb "  "


; ==========================================================================
; D I S P L A Y   L I S T

	.align 256

DISPLAY_LIST
	.byte DL_BLANK_8 
	.byte DL_BLANK_4
	.byte DL_LMS|DL_TEXT_7 ; Line Title
	.word SCREEN_MEM 
	.byte DL_BLANK_4 
	.byte DL_TEXT_7        ; Line 0
	.byte DL_TEXT_7        ; Line 1
	.byte DL_TEXT_7        ; Line 2
	.byte DL_TEXT_7        ; Line 3
	.byte DL_TEXT_7        ; Line 4
	.byte DL_TEXT_7        ; Line 5
	.byte DL_TEXT_7        ; Line 6
	.byte DL_TEXT_7        ; Line 7
	.byte DL_TEXT_7        ; Line 8
	.byte DL_TEXT_7        ; Line 9
	.byte DL_TEXT_7        ; Line 10
	.byte DL_TEXT_7        ; Line 11

	.byte DL_JUMP_VB                  ; JuMP for Vertical Blank
	.word DISPLAY_LIST


; ==========================================================================
; D A T A 

DEFAULT_COLORS ; PCOLOR0 through COLOR4 for title.
	.by $88,$98,$A8,$B8,$48,$58,$68,$78,$00


; ==========================================================================
; P R O G R A M   S T A R T
; 
; Turn off screen.
; Initialize graphics screen, player-missile graphics.
; Turn on screen.

PROGRAM_START

	lda #0                 ; Turn off display
	sta SDMCTL
	
	jsr libScreenWaitFrame ;  wait for next frame

	ldx #8  ; Load OS shadow registers with default colors.
b_defaultcolors
	lda DEFAULT_COLORS,x
	sta PCOLOR0,x
	dex
	bpl b_defaultcolors
	
	ldx #7  ; Load character images "20206" into P/M graphics
b_copyimages
	lda ROM_INTERNAL_2,x
	sta PMADR_P0+10,x
	lda ROM_INTERNAL_0,x
	sta PMADR_P1+10,x
	lda ROM_INTERNAL_2,x
	sta PMADR_P2+10,x
	lda ROM_INTERNAL_6,x
	sta PMADR_P3+10,x
	dex
	bpl b_copyimages

	ldy #28     ; Copy the "+" character to the players
b_resetx
	ldx #0
b_plusses
	lda ROM_INTERNAL_PLUS,x
	sta PMADR_P0,y
	sta PMADR_P1,y
	iny
	cpy #108
	beq b_setupantic	
	inx
	cpx #8
	beq b_resetx
	bne b_plusses

b_setupantic	           ; Other ANTIC and GTIA values for p/m graphics
	lda #>PMG_BASE
	sta PMBASE
	lda #ENABLE_PLAYERS
	sta GRACTL

	lda #<DISPLAY_LIST     ; Set new Display List
	sta SDLSTL
	lda #>DISPLAY_LIST     
	sta SDLSTL+1
	
	lda #ENABLE_DL_DMA|PLAYFIELD_WIDTH_NARROW|ENABLE_PLAYER_DMA|PM_2LINE_RESOLUTION ; Enable running the Display
	sta SDMCTL

	jmp DO_WHILE_MORE_ELECTRICITY


; ==========================================================================
; P R O G R A M   E X I T

PROGRAM_EXIT

	lda #255  ; Clear the keyboard
	sta CH

	lda #0   ; Move Players off screen
	sta HPOSP0
	sta HPOSP1
	sta HPOSP2
	sta HPOSP3

	rts       ; return to DOS


; ==========================================================================
; D I S P L A Y   K E R N E L
;
; 0) Clear attract mode and Check for key to exit.
; 1) Sync to the top of the frame.
; 2) Reset per-frame values and tick any timers.
; 3) Run the display.
;
; WSYNC only when necessary.   
; Get as much copy and setup done as possible between visible lines.
; The default font characters occupy 6 lines of data and each line of data 
; takes 2 scan lines on the mode 7 display.   
; We can use this to push the values to the registers as close as possible 
; together and then have an entire extra scan line to prepare for the 
; next line. 

DO_WHILE_MORE_ELECTRICITY  ; Display kernel. Loop.

	jsr libScreenWaitFrame ; wait for top of frame
	
	lda CH           ; Get the last key pressed
	cmp #255         ; 255 is NO KEY PRESSED
	bne PROGRAM_EXIT ; A key is pressed.  Exit.

	lda #0           ; Keep the anti-screen burn in/attract mode turned off
	sta ATRACT

          
; ==========================================================================
; T O P   O F   F R A M E  P R E P

	lda #9           ; Reset text line counter              
	sta zSection

	lda #0            ; Reset Even/Odd counter to 0 for the flags to sswap colors 
	sta zEvenOdd
	
	dec zTickTock       ; Tick the clock
	bpl b_SkipCOLPF0Inc ; If the clock is still running continue the regular path
	lda #5              ; Otherwise, 
	sta zTickTock       ; Reset the clock
	dec zBaseCOLPF0     ; Update the base color for white
	dec zBaseCOLPF0     ; and again.
	
	lda zBaseCOLPF0
	and #$0F            ; mask it to keep it white
	cmp #5
	bne b_skipPF0Reset
	lda #COLOR_GREY+$F
b_skipPF0Reset
	sta zBaseCOLPF0
	
b_SkipCOLPF0Inc
	jsr ResetZColors    ; Reset zero page colors for gradients
	
	lda zBaseCOLPF0
	sta zCOLPF0 
	

; ==========================================================================
; T I T L E   L I N E 

	lda #136      ; Reset Players' horizontal positions for the title line
	sta HPOSP0
	lda #144
	sta HPOSP1
	lda #152
	sta HPOSP2
	lda #160 
	sta HPOSP3          

b_vc20                ; Wait for VCOUNT 
	lda VCOUNT
	cmp #20
	bne b_vc20
     

	lda #80          ; Reset players for left/right plus stack
	sta HPOSP0
	lda #168
	sta HPOSP1

	sta WSYNC
	sta WSYNC
	
; ==========================================================================
; F I R S T   "+"   B O R D E R   L I N E
; Gradients for plusses on top line

	jsr GradientPlusses

	sta WSYNC
	sta WSYNC
	sta WSYNC
	sta WSYNC
	sta WSYNC

; ==========================================================================
; L I N E   G R A D I E N T 1 -- PM0, PF0, PF1, PF2, PF3, PM1

b_gradline_entry
	lda #6
	sta zScans

b_gradline
	lda zCOLPM0
	ldx zCOLPF0
	ldy zCOLPF1
	
	sta WSYNC
	
	sta COLPM0
	stx COLPF0
	sty COLPF1
	lda zCOLPF2
	sta COLPF2
	lda zCOLPF3
	sta COLPF3
	lda zCOLPM1
	sta COLPM1

	dec zScans
	lda zScans
	bmi b_endScan

	dec zCOLPM0
	dec zCOLPM1
	
	dec zCOLPF0
	dec zCOLPF0
	lda zCOLPF0
	cmp #
	and #$0F
	cmp #5
	bne b_skipPF0Reset2
	lda #COLOR_GREY+$F
b_skipPF0Reset2

	sta zCOLPF0
	dec zCOLPF1
	dec zCOLPF2
	dec zCOLPF3
	
	jmp b_gradline
	
b_endScan


	sta wsync
	sta wsync
	
	dec zSection
	bmi b_bottomgrad
	jsr ResetZColors    ; Reset zero page colors for gradients

	jmp b_gradline_entry

b_bottomgrad

	sta WSYNC
	sta WSYNC

; ==========================================================================
; L A S T   "+"   B O R D E R   L I N E
; Gradients for plusses on bottom line

	jsr GradientPlusses


; Bottom of the screen. Loop again back to the top for the next frame.

	jmp DO_WHILE_MORE_ELECTRICITY



;==============================================================================
; GRADIENT PLUSSES
;==============================================================================
; Run the gradients on the horizontal lines of plusses.
; Same routine does both.
;==============================================================================

GradientPlusses

	ldx #COLOR_ORANGE2+$e         
	ldy #COLOR_ORANGE_GREEN+$e ; COLOR_LITE_ORANGE+$f
	
b_grad1_plus
	stx COLPF0
	sty COLPF1
	sty WSYNC
	dex
	dey 
	cpy #COLOR_ORANGE_GREEN+$5 ; COLOR_LITE_ORANGE+$5
	bne b_grad1_plus

	rts

;==============================================================================
;                                                           RESETZCOLORS  
;==============================================================================
; Set the bank of colors in zero page to the starting positions.
; For COLPF0 copy from the timer-updated value.
; For COLPM0/COLPM1 switch colors based on the Even/Odd flip value
;==============================================================================

ResetZColors

	lda zBaseCOLPF0
	sta zCOLPF0 
	
	lda #COLOR_PINK+$b ; COLOR_RED_ORANGE+$b
	sta zCOLPF1 
	lda #COLOR_GREEN+$b
	sta zCOLPF2 
	lda #COLOR_BLUE2+$b
	sta zCOLPF3

	inc zEvenOdd
	lda zEvenOdd
	and #$01
	sta zEvenOdd
	beq b_EvenPlus
	
	lda #COLOR_ORANGE_GREEN+$b ; COLOR_LITE_ORANGE+$b
	sta zCOLPM0
	lda #COLOR_ORANGE2+$b
	sta zCOLPM1 	
	
	rts
	
b_EvenPlus	
	lda #COLOR_ORANGE2+$b
	sta zCOLPM0
	lda #COLOR_ORANGE_GREEN+$b ; COLOR_LITE_ORANGE+$b
	sta zCOLPM1 
	
	rts


;==============================================================================
;                                                           SCREENWAITFRAME  A
;==============================================================================
; Subroutine to wait for the current frame to finish display.  The end result
; is the main line code is synchronized to the vertical blank
;
; ScreenWaitFrame  uses A, but saves it then restores it on return
;==============================================================================

libScreenWaitFrame

	pha                 ; Save A, so caller is not disturbed.
	lda RTCLOK60        ; Read the jiffy clock incremented during vertical blank.

bLoopWaitFrame
	cmp RTCLOK60        ; Is it still the same?
	beq bLoopWaitFrame  ; Yes. Then the frame has not ended. Loop.

	pla                 ; restore A
	rts                 ; No. Clock changed means frame ended.  exit.


; ==========================================================================

	ORG DOS_RUN_ADDR   ; Tell DOS where this program begins execution after it loads the file.
	.word PROGRAM_START


	END
