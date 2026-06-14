org 0x7C00
bits 16

%define ENDL 0x0D, 0x0A


start:
    jmp main


puts:
    ; save registers we will modify
    push si
    push ax
    push bx

.loop:
    lodsb               ; loads next character in al
    or al, al           ; verify if next character is null?
    jz .done

    mov ah, 0x0E        ; call bios interrupt
    mov bh, 0           ; set page number to 0
    int 0x10

    jmp .loop

.done:
    pop bx
    pop ax
    pop si    
    ret


main:

    
    xor ax, ax
    mov es, ax

    ; print hello world message
    mov si, msg
    call puts

    mov bx, 0x1000

    mov ah, 0x02
    mov al, 2

    mov ch, 0
    mov cl, 2
    mov dh, 0

    ; DL already contains boot drive

    int 0x13

    jc disk_error

    jmp 0x1000

msg: db 'Agentic OS boating...',ENDL, 'BOOTLOADER loaded...',ENDL,0

disk_error:
    jmp $

times 510-($-$$) db 0
dw 0xAA55