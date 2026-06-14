org 0x1000
bits 16

start:
    jmp main


help_command:
    mov si,help_msg
    call puts
    jmp shell

inv_command:
    mov si,inv_msg
    call puts
    jmp shell

about_command:
    mov si,about_msg
    call puts
    jmp shell

clear_screen:

    mov ah, 0
    mov al, 3
    int 0x10

    jmp main

echo_command:
    cmp byte [di],0
    je .usage
    inc di
    mov si,di
    call puts
    ;print enter
    mov ah, 0x0E
    mov al, 13
    int 0x10
    mov ah, 0x0E
    mov al, 10
    int 0x10

    jmp shell

.usage:
    mov si,echo_msg
    call puts
    jmp shell

shell:

    mov si,cursor ;print >>>
    call puts

    ;ret di, read inputs
    call gets

    cmp byte [buffer], 0
    je shell

    mov si,cmd_help ; help cmd
    mov di,buffer


    ;comapre di,si
    call strcmp

    cmp al ,1
        je help_command

    mov si, cmd_about ; about cmd
    mov di, buffer
    call strcmp

    cmp al,1
    je about_command


    mov si, cmd_clear ; clear cmd
    mov di, buffer
    call strcmp

    cmp al,1
    je clear_screen

    mov si, cmd_echo ; echo cmd
    mov di, buffer
    call startswith;

    cmp al,1
    je echo_command
    
    cmp al ,0
        je inv_command
    
    jmp shell


startswith:

.loop:
    mov al, [si]
    mov bl, [di]

    cmp al , 0
    je .matched


    cmp al, bl
    jne .not_equal

   
    inc si
    inc di

    jmp .loop

.matched:
    cmp bl, ' '
    je .done

    cmp bl, 0
    je .done
    
    jmp .not_equal

.done:
    mov al, 1
    ret

.not_equal:
    mov al, 0
    ret

strcmp:

.loop:

    mov al, [si]
    mov bl, [di]

    cmp al, bl
    jne .not_equal

    cmp al, 0
    je .equal

    inc si
    inc di

    jmp .loop

.equal:
    mov al, 1
    ret

.not_equal:
    mov al, 0
    ret


gets:

    mov di, buffer

.loop:

    mov ah,0
    int 0x16


    ;is it backspace?
    cmp al,8
    je .backspace

    ;is it enter?
    cmp al,13
    je .done

    


    ; store character
    mov [di], al
    ; print character
    mov ah,0x0E
    int 0x10
    ; move to next position
    inc di
    jmp .loop


.backspace:
    cmp di, buffer
    je .loop

    dec di
    mov byte [di],0

    mov ah,0x0E

    mov al,8  ;moves to cursor backward
    int 0x10

    mov al,' ' ;print " " inplace of last charecter
    int 0x10

    mov al,8 ;moves to cursor backward
    int 0x10
    
    jmp .loop
.done:

    mov byte [di],0

    mov ah,0x0E
    mov al,13
    int 0x10

    mov al,10
    int 0x10

    ret



puts:
    push si
    push ax

.loop:
    lodsb
    test al, al
    jz .done

    mov ah, 0x0E
    mov bh, 0
    int 0x10

    jmp .loop

.done:
    pop ax
    pop si
    ret

main:
    xor ax, ax
    mov ds, ax

    mov si, intro_msg
    call puts
    mov si, credit_msg
    call puts
    call shell

hang:
    jmp hang

intro_msg db 13,10,13,10,'Agentic OS v0.1',13,10,0
credit_msg db 'Created by Soumyajit',13,10,13,10,0

cursor: db '>>> ',0

help_msg: db "Available commands: help, about, clear",13,10,0

cmd_help: db "help",0
cmd_about: db "about",0
cmd_clear: db "clear",0
cmd_echo: db "echo",0

inv_msg: db "Invalid Command",13,10,0
about_msg: db "AgenticOS v0.1",13,10,"Created by Soumyajit",13,10,0
echo_msg: db "Usage: echo <text>",13,10,0
buffer times 32 db 0

times 1024-($-$$) db 0