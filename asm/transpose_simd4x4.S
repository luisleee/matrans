.text
.globl transpose_simd4x4
.type transpose_simd4x4, @function
transpose_simd4x4:
    pushq %rbx
    pushq %r12
    pushq %r13
    pushq %r14
    pushq %r15
    movq %rdi, %r8
    movq %rsi, %r9
    movslq %edx, %r10
    xorl %r11d, %r11d
.Lsse_i:
    cmpq %r10, %r11
    jge .Lsse_done
    xorl %r12d, %r12d
.Lsse_j:
    cmpq %r10, %r12
    jge .Lsse_next_i
    movq %r11, %rax
    imulq %r10, %rax
    leaq (%r9,%rax,4), %r13
    leaq (%r13,%r12,4), %r13
    movq %r10, %rbx
    movups (%r13), %xmm0
    leaq (%r13,%rbx,4), %r14
    movups (%r14), %xmm1
    leaq (%r14,%rbx,4), %r15
    movups (%r15), %xmm2
    leaq (%r15,%rbx,4), %rsi
    movups (%rsi), %xmm3

    movaps %xmm0, %xmm4
    unpcklps %xmm1, %xmm0
    unpckhps %xmm1, %xmm4
    movaps %xmm2, %xmm5
    unpcklps %xmm3, %xmm2
    unpckhps %xmm3, %xmm5
    movaps %xmm0, %xmm6
    movlhps %xmm2, %xmm6
    movaps %xmm2, %xmm7
    movhlps %xmm0, %xmm7
    movaps %xmm4, %xmm1
    movlhps %xmm5, %xmm1
    movaps %xmm5, %xmm3
    movhlps %xmm4, %xmm3

    movq %r12, %rax
    imulq %r10, %rax
    leaq (%r8,%rax,4), %r13
    leaq (%r13,%r11,4), %r13
    movups %xmm6, (%r13)
    leaq (%r13,%rbx,4), %r14
    movups %xmm7, (%r14)
    leaq (%r14,%rbx,4), %r15
    movups %xmm1, (%r15)
    leaq (%r15,%rbx,4), %rsi
    movups %xmm3, (%rsi)

    addq $4, %r12
    jmp .Lsse_j
.Lsse_next_i:
    addq $4, %r11
    jmp .Lsse_i
.Lsse_done:
    popq %r15
    popq %r14
    popq %r13
    popq %r12
    popq %rbx
    ret
.size transpose_simd4x4, .-transpose_simd4x4
