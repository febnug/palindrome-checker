section .data
    msg_ok     db "[+] palindrome", 10
    len_ok     equ $ - msg_ok

    msg_fail   db "[-] not palindrome", 10
    len_fail   equ $ - msg_fail

section .bss
    fd         resd 1
    buf1       resb 1
    buf2       resb 1

section .text
    global _start

_start:
    ; argc check
    pop eax            ; argc
    cmp eax, 2
    jne exit

    pop eax            ; argv[0]
    pop ebx            ; argv[1] (filename)

    ; open(file, O_RDONLY)
    mov eax, 5         ; sys_open
    mov ecx, 0         ; O_RDONLY
    int 0x80
    cmp eax, 0
    js exit
    mov [fd], eax

    ; get file size: lseek(fd, 0, SEEK_END)
    mov eax, 19        ; sys_lseek
    mov ebx, [fd]
    xor ecx, ecx
    mov edx, 2         ; SEEK_END
    int 0x80
    mov esi, eax       ; size

    xor edi, edi       ; i = 0

check_loop:
    ; if i >= size/2 → done
    mov eax, esi
    shr eax, 1
    cmp edi, eax
    jge palindrome

    ; read byte from start
    mov eax, 19        ; lseek(fd, i, SEEK_SET)
    mov ebx, [fd]
    mov ecx, edi
    xor edx, edx
    int 0x80

    mov eax, 3         ; read(fd, buf1, 1)
    mov ebx, [fd]
    mov ecx, buf1
    mov edx, 1
    int 0x80

    ; read byte from end: size - i - 1
    mov eax, esi
    sub eax, edi
    dec eax

    mov ecx, eax
    mov eax, 19        ; lseek(fd, pos, SEEK_SET)
    mov ebx, [fd]
    xor edx, edx
    int 0x80

    mov eax, 3         ; read(fd, buf2, 1)
    mov ebx, [fd]
    mov ecx, buf2
    mov edx, 1
    int 0x80

    ; compare buf1 vs buf2
    mov al, [buf1]
    mov bl, [buf2]
    cmp al, bl
    jne not_palindrome

    inc edi
    jmp check_loop

palindrome:
    mov eax, 4         ; write
    mov ebx, 1
    mov ecx, msg_ok
    mov edx, len_ok
    int 0x80
    jmp exit

not_palindrome:
    mov eax, 4
    mov ebx, 1
    mov ecx, msg_fail
    mov edx, len_fail
    int 0x80

exit:
    mov eax, 1         ; sys_exit
    xor ebx, ebx
    int 0x80
