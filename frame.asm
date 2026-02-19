.model tiny
.code
org 100h


Main:           call GetParam
                  
                call FindCorner

                call PrFrame

                call PrStr

                mov ax, 4c00h
                int 21h
;------------------------------------------------------------------
;Exit:        cl - string len
;             ch - frame height
;             dx - symbol
;------------------------------------------------------------------
GetParam:       mov cl, byte ptr ds:80h         ;whole input len
                sub cl, 8                       ;string len

                mov al, byte ptr ds:82h         ;symbol + attribute
                call StrToNum
                sal al, 4
                mov dh, al

                mov al, byte ptr ds:83h
                call StrToNum
                add dh, al

                mov al, byte ptr ds:84h
                call StrToNum
                sal al, 4
                mov dl, al

                mov al, byte ptr ds:85h
                call StrToNum
                add dl, al
                
                mov ch, byte ptr ds:87h           ;frame height
                sub ch, 30h
                
                ret
;------------------------------------------------------------------
StrToNum:       cmp al, 3ah
                jl digit
                jmp letter

 digit:         sub al, 30h                      
                jmp l5
 
 letter:        sub al, 57h 
                jmp l5
 
 l5:            ret
;------------------------------------------------------------------
;FindCorner:  counts address of the top left corner of the frame
;Entry:       cx  -  string length
;             di --> start of the sixth line
;Exit:        di --> start of the frame
;             bx --> also start of the frame
;Destr:       ax becomes length
;------------------------------------------------------------------
FindCorner:     mov ax, 0b800h
                mov es, ax
                mov di, 6*160d 

                mov al, cl
                mov bl, 40d
                xor bh, bh

                sar al, 1
                sub bl, al
                sal bl, 1                   ;160*8 + (40 - len/2)*2 = start of string
                add di, bx              
                
                ret
;------------------------------------------------------------------
;------------------------------------------------------------------
PrFrame:        call PrLine
                call PrEdges
                call PrLine
                 
                ret
;------------------------------------------------------------------
;PrLine: draws a line of sun symbols in video memory
;Entry:  es:di --> beginning of the supposed line
;        cl    -   line length    
;Exit:   bx - beginning of the line
;Destr:  di becomes the beginning of the new line, ch becomes 0
;------------------------------------------------------------------
PrLine:         mov al, cl
                add al, 2
                xor ah, ah

l1:             mov es:[di], word ptr dx   
                add di, 2            
                dec al
                cmp al, 0
                ja l1
            
                ret
;-------------------------------------------------------------------
;PreEdges: prints edges of a frame
;Entry:    es --> video memory adress
;          bx  -  
;-------------------------------------------------------------------
PrEdges:        mov al, cl
                xor ah, ah
                sal ax, 1

                add di, 156d
                sub di, ax 

                mov si, cx

l2:             mov es:[di], word ptr dx           ;left edge
                add di, ax
                add di, 2
                
                mov es:[di], word ptr dx           ;right edge
                add di, 158d
                sub di, ax
    
                dec ch
                cmp ch, 0
                ja l2

                ret
;-------------------------------------------------------------------
;PrStr:   writes line in the middle of the frame
;Entry:   es --> video memory segment
;         cl  -  string lengt
;         dx  -  beginning of the upper line 
;Exit:    none
;Destr:   ch becomes 0, di becomes the end of the string + 1
;-------------------------------------------------------------------
PrStr:          mov ax, si                      ;ch to ax
                sar ax, 8
                mov ch, al
                
                sar ch, 1
                inc ch
                xor ah, ah
                mov al, 160d
                mul ch

                sub di, ax
                xor ch, ch
                sal cl, 1
                sub di, cx
                sub di, 2
                sar cl, 1
               
                mov si, 89h
                mov ch, cl
                
l3:             mov al, byte ptr ds:[si]
                mov es:[di], byte ptr al
                add di, 2
                inc si
                dec ch
                cmp ch, 0
                ja l3 

                ret 
;-------------------------------------------------------------------
end Main            