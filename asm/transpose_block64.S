.text
.globl transpose_block64
.type transpose_block64, @function
transpose_block64:
    pushq %rbx
    pushq %r12
    pushq %r13
    pushq %r14
    pushq %r15
    movq %rdi, %r8
    movq %rsi, %r9
    movslq %edx, %r10
    xorl %r11d, %r11d
.Lblk_ii:
    cmpq %r10, %r11
    jge .Lblk_done
    xorl %r12d, %r12d
.Lblk_jj:
    cmpq %r10, %r12
    jge .Lblk_next_ii
    movq %r11, %r13
.Lblk_i:
    movq %r11, %rax
    addq $64, %rax
    cmpq %rax, %r13
    jge .Lblk_next_jj
    cmpq %r10, %r13
    jge .Lblk_next_jj
    movq %r13, %rax
    imulq %r10, %rax
    leaq (%r9,%rax,4), %r14
    leaq (%r8,%r13,4), %r15
    movq %r12, %rbx
.Lblk_j:
    movq %r12, %rax
    addq $64, %rax
    cmpq %rax, %rbx
    jge .Lblk_next_i
    cmpq %r10, %rbx
    jge .Lblk_next_i
    movss (%r14,%rbx,4), %xmm0
    movq %rbx, %rax
    imulq %r10, %rax
    movss %xmm0, (%r15,%rax,4)
    incq %rbx
    jmp .Lblk_j
.Lblk_next_i:
    incq %r13
    jmp .Lblk_i
.Lblk_next_jj:
    addq $64, %r12
    jmp .Lblk_jj
.Lblk_next_ii:
    addq $64, %r11
    jmp .Lblk_ii
.Lblk_done:
    popq %r15
    popq %r14
    popq %r13
    popq %r12
    popq %rbx
    ret
.size transpose_block64, .-transpose_block64
