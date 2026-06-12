org 0x1000
bits 16

start:
    jmp main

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

    mov si, msg
    call puts

hang:
    jmp hang

msg db 'Hello from kernel...', 0

times 512-($-$$) db 0