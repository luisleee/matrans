.text
.globl transpose_naive
.type transpose_naive, @function
transpose_naive:
    pushq %rbx
    pushq %r12
    pushq %r13
    pushq %r14
    movq %rdi, %r8
    movq %rsi, %r9
    movslq %edx, %r10
    xorl %r11d, %r11d
.Lnaive_i:
    cmpq %r10, %r11
    jge .Lnaive_done
    movq %r11, %rax
    imulq %r10, %rax
    leaq (%r9,%rax,4), %r12
    leaq (%r8,%r11,4), %r13
    xorl %ebx, %ebx
.Lnaive_j:
    cmpq %r10, %rbx
    jge .Lnaive_next_i
    movss (%r12,%rbx,4), %xmm0
    movq %rbx, %rax
    imulq %r10, %rax
    movss %xmm0, (%r13,%rax,4)
    incq %rbx
    jmp .Lnaive_j
.Lnaive_next_i:
    incq %r11
    jmp .Lnaive_i
.Lnaive_done:
    popq %r14
    popq %r13
    popq %r12
    popq %rbx
    ret
.size transpose_naive, .-transpose_naive
