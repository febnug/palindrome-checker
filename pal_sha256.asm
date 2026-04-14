section .data
    msg_ok     db "[+] palindrome", 10
    len_ok     equ $ - msg_ok

    msg_fail   db "[-] not palindrome", 10
    len_fail   equ $ - msg_fail

    prog_path  db "/usr/bin/sha256sum",0
    prog_name  db "sha256sum",0

section .bss
    fd         resd 1
    buf1       resb 1
    buf2       resb 1

section .text
    global _start

_start:
    ; ===== argc check =====
    pop eax
    cmp eax, 2
    jne exit

    pop eax            ; argv[0]
    pop esi            ; argv[1] → filename (KEEP SAFE)

    ; ===== open(file) =====
    mov eax, 5         ; sys_open
    mov ebx, esi
    xor ecx, ecx       ; O_RDONLY
    int 0x80
    cmp eax, 0
    js exit
    mov [fd], eax

    ; ===== get file size =====
    mov eax, 19        ; sys_lseek
    mov ebx, [fd]
    xor ecx, ecx
    mov edx, 2         ; SEEK_END
    int 0x80
    mov edi, eax       ; size

    xor ebp, ebp       ; i = 0

; =========================
check_loop:
    ; if i >= size/2 → palindrome
    mov eax, edi
    shr eax, 1
    cmp ebp, eax
    jge palindrome

    ; ===== read byte from start =====
    mov eax, 19        ; lseek(fd, i, SEEK_SET)
    mov ebx, [fd]
    mov ecx, ebp
    xor edx, edx
    int 0x80

    mov eax, 3         ; read(fd, buf1, 1)
    mov ebx, [fd]
    mov ecx, buf1
    mov edx, 1
    int 0x80

    ; ===== read byte from end =====
    mov eax, edi
    sub eax, ebp
    dec eax            ; pos = size - i - 1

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

    ; ===== compare =====
    mov al, [buf1]
    mov bl, [buf2]
    cmp al, bl
    jne not_palindrome

    inc ebp
    jmp check_loop

; =========================
palindrome:
    ; print message
    mov eax, 4
    mov ebx, 1
    mov ecx, msg_ok
    mov edx, len_ok
    int 0x80

    ; ===== exec sha256sum =====
    ; argv = ["sha256sum", filename, NULL]

    push 0
    push esi            ; filename (SAFE)
    push prog_name
    mov ecx, esp

    xor edx, edx        ; envp = NULL

    mov ebx, prog_path
    mov eax, 11         ; sys_execve
    int 0x80

    jmp exit

; =========================
not_palindrome:
    mov eax, 4
    mov ebx, 1
    mov ecx, msg_fail
    mov edx, len_fail
    int 0x80

; =========================
exit:
    mov eax, 1
    xor ebx, ebx
    int 0x80
