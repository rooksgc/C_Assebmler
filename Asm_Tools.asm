.code

Make_Sum proc
; int Make_Sum(int one_value, int another_value)
; RCX <= one_value (RCX 8-ми байтовый регистр, его младшая половинка - ECX - 4-х байтное значение)
; RDX <= another_value (аналогично RCX, только EDX)
; R8
; R9
; RAX <= возврат
	
	mov eax, ecx
	add eax, edx

	ret 
Make_Sum endp

;-------------------------------------------------------------------------------------------------
Get_Pos_Address proc
; Параметры:
; RCX - screen_buffer 
; RDX - pos
; RDI <= возврат
	; 1. Вычисляем адрес вывода: address_offset = (pos.Y_Pos * pos.Screen_Width + pos.X_Pos) * 4
	; 1.1 Вычисляем pos.Y * pos.Screen_Width

	mov rax, rdx
	shr rax, 16   ; AX = pos.Y_Pos ; shift right - логический сдвиг на 16 разрядов вправо

	; RAX = AX = pos.Y_Pos
	movzx rax, ax  ; поместить в регистр бОльшего размера (rax) регистр меньшего р-ра (ax), обнуляя оставшуюся часть регистра rax

	mov rbx, rdx
	shr rbx, 32; BX = pos.Screen_width
	movzx rbx, bx; RBX = BX = pos.Screen_width

	imul rax, rbx  ; RAX = RAX * RBX = pos.Y_Pos * pos.Screen_Width

	; 1.2 Добавим pos.X_Pos к RAX
	movzx rbx, dx ; RBX = DX = pos.X_Pos
	add rax, rbx  ; RAX = pos.Y_Pos * pos.Screen_Width + pos.X_Pos = смещение в символах

	; RAX содержит смещение начала строки в символах, а надо в байтах.
	; Т.к. каждый символ занимает 4 байта, надо умножить это смещение на 4
	shl rax, 2 ; RAX = RAX * 4, т.е. сдвинули на 2 разряда = address_offset

	mov rdi, rcx  ; RDI = screen_buffer
	add rdi, rax  ; RDI = screen_buffer + address_offset

	ret

Get_Pos_Address endp
;-------------------------------------------------------------------------------------------------
Draw_Line_Horizontal proc
; extern "C" void Draw_Line_Horizontal(int *screen_buffer, SPos pos, CHAR_INFO symbol);
; Параметры:
; RCX - screen_buffer 
; RDX - pos
; R8 - symbol
; нет <= возврат

; цикл
;_put_symbol: ; метка для перехода
;	mov [ rcx ], r9d
;	add rcx, 4
;	dec r8 ; dec - decrement
;	; jmp _put_symbol ; перейти к метке '_put_symbol'
;	jnz _put_symbol ; срабатывает пока в r8 != 0, jump no zero

	push rax
	push rbx
	push rcx
	push rdi ; записать в стек значение регистра rdi

	; 1. Вычисляем адрес вывода
	call Get_Pos_Address  ; RDI - позиция символа в буфере screen_buffer в позиции pos

	; 2. Выводим символы
	mov eax, r8d
	mov rcx, rdx
	shr rcx, 48  ; RCX = CX = pos.Len

	rep stosd ; store string DWord

	pop rdi ; восстановить значение регистра из стека
	pop rcx
	pop rbx
	pop rax


	ret
Draw_Line_Horizontal endp
;-------------------------------------------------------------------------------------------------
;extern "C" void Draw_Line_Vertical(CHAR_INFO* screen_buffer, SPos pos, CHAR_INFO symbol);
Draw_Line_Vertical proc
; Параметры:
; RCX - screen_buffer 
; RDX - pos
; R8 - symbol
; нет <= возврат

	push rax
	push rcx
	push rdi
	push r10
	push r11
	
	; 1. Вычисляем адрес вывода
	call Get_Pos_Address  ; RDI - позиция символа в буфере screen_buffer в позиции pos
	
	mov r10, rdi
	
	; 2. Вычисление коррекции позиции вывода
	mov r11, rdx
	shr r11, 32  ; R11 = pos
	movzx r11, r11w  ; R11 = R11W = pos.Screen_Width
	dec r11 ; Уменьшаем на 1
	shl r11, 2  ; R11 = pos.Screen_Width * 4 = Ширина экрана в байтах

	; 3. Готовим счетчик цикла
	mov rcx, rdx
	shr rcx, 48  ; RCX = CX (младшее слово rcx) = pos.len

	mov eax, r8d  ; EAX = symbol

_1:
	stosd  ; Выводим символ
	add rdi, r11

	loop _1


	pop r11
	pop r10
	pop rdi
	pop rcx
	pop rax
	
	
	ret

Draw_Line_Vertical endp
;-------------------------------------------------------------------------------------------------
Show_Colors proc

; extern "C" void  Show_Colors(CHAR_INFO* screen_buffer, SPos pos, CHAR_INFO symbol);
; Параметры:
; RCX - screen_buffer 
; RDX - pos
; R8 - symbol
; нет <= возврат

	push rax
	push rbx
	push rcx
	push rdi
	push r10
	push r11

	; 1. Вычисляем адрес вывода
	call Get_Pos_Address

	mov r10, rdi
	
	; 2. Вычисление коррекции позиции вывода
	mov r11, rdx
	shr r11, 32  ; R11 = pos
	movzx r11, r11w  ; R11 = R11W = pos.Screen_Width
	shl r11, 2  ; R11 = pos.Screen_Width * 4 = Ширина экрана в байтах

	; 3. Готовим циклы
	mov rax, r8  ; RAX = EAX = symbol
	and rax, 0fffh  ; Обнуляем все байты, кроме 0 и 1 (логическое &)
	mov rbx, 16
	
	xor rcx, rcx  ; RCX = 0

_0:
	
	mov cl, 16

_1:
	stosd
	add rax, 010000h  ; Единица, смещенная на 16 разрядов влева (т.е. элементарный шаг для атрибутов)

	loop _1

	add r10, r11
	mov rdi, r10

	dec rbx
	jnz _0

	pop r11
	pop r10
	pop rdi
	pop rcx
	pop rbx
	pop rax

	ret

Show_Colors endp
;-------------------------------------------------------------------------------------------------
end