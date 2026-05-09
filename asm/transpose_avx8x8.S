.text
.globl transpose_avx8x8
.type transpose_avx8x8, @function
transpose_avx8x8:
    pushq %rbx
    pushq %r12
    pushq %r13
    pushq %r14
    pushq %r15
    movq %rdi, %r8
    movq %rsi, %r9
    movslq %edx, %r10
    xorl %r11d, %r11d
.Lavx_i:
    cmpq %r10, %r11
    jge .Lavx_done
    xorl %r12d, %r12d
.Lavx_j:
    cmpq %r10, %r12
    jge .Lavx_next_i
    movq %r11, %rax
    imulq %r10, %rax
    leaq (%r9,%rax,4), %r13
    leaq (%r13,%r12,4), %r13
    movq %r10, %rbx
    vmovups (%r13), %ymm0
    leaq (%r13,%rbx,4), %r14
    vmovups (%r14), %ymm1
    leaq (%r14,%rbx,4), %r15
    vmovups (%r15), %ymm2
    leaq (%r15,%rbx,4), %rsi
    vmovups (%rsi), %ymm3
    leaq (%rsi,%rbx,4), %rdi
    vmovups (%rdi), %ymm4
    leaq (%rdi,%rbx,4), %rax
    vmovups (%rax), %ymm5
    leaq (%rax,%rbx,4), %rcx
    vmovups (%rcx), %ymm6
    leaq (%rcx,%rbx,4), %rdx
    vmovups (%rdx), %ymm7

    vunpcklps %ymm1, %ymm0, %ymm8
    vunpckhps %ymm1, %ymm0, %ymm9
    vunpcklps %ymm3, %ymm2, %ymm10
    vunpckhps %ymm3, %ymm2, %ymm11
    vunpcklps %ymm5, %ymm4, %ymm12
    vunpckhps %ymm5, %ymm4, %ymm13
    vunpcklps %ymm7, %ymm6, %ymm14
    vunpckhps %ymm7, %ymm6, %ymm15

    vshufps $0x44, %ymm10, %ymm8, %ymm0
    vshufps $0xEE, %ymm10, %ymm8, %ymm1
    vshufps $0x44, %ymm11, %ymm9, %ymm2
    vshufps $0xEE, %ymm11, %ymm9, %ymm3
    vshufps $0x44, %ymm14, %ymm12, %ymm4
    vshufps $0xEE, %ymm14, %ymm12, %ymm5
    vshufps $0x44, %ymm15, %ymm13, %ymm6
    vshufps $0xEE, %ymm15, %ymm13, %ymm7

    vperm2f128 $0x20, %ymm4, %ymm0, %ymm8
    vperm2f128 $0x20, %ymm5, %ymm1, %ymm9
    vperm2f128 $0x20, %ymm6, %ymm2, %ymm10
    vperm2f128 $0x20, %ymm7, %ymm3, %ymm11
    vperm2f128 $0x31, %ymm4, %ymm0, %ymm12
    vperm2f128 $0x31, %ymm5, %ymm1, %ymm13
    vperm2f128 $0x31, %ymm6, %ymm2, %ymm14
    vperm2f128 $0x31, %ymm7, %ymm3, %ymm15

    movq %r12, %rax
    imulq %r10, %rax
    leaq (%r8,%rax,4), %r13
    leaq (%r13,%r11,4), %r13
    vmovups %ymm8, (%r13)
    leaq (%r13,%rbx,4), %r14
    vmovups %ymm9, (%r14)
    leaq (%r14,%rbx,4), %r15
    vmovups %ymm10, (%r15)
    leaq (%r15,%rbx,4), %rsi
    vmovups %ymm11, (%rsi)
    leaq (%rsi,%rbx,4), %rdi
    vmovups %ymm12, (%rdi)
    leaq (%rdi,%rbx,4), %rax
    vmovups %ymm13, (%rax)
    leaq (%rax,%rbx,4), %rcx
    vmovups %ymm14, (%rcx)
    leaq (%rcx,%rbx,4), %rdx
    vmovups %ymm15, (%rdx)

    addq $8, %r12
    jmp .Lavx_j
.Lavx_next_i:
    addq $8, %r11
    jmp .Lavx_i
.Lavx_done:
    vzeroupper
    popq %r15
    popq %r14
    popq %r13
    popq %r12
    popq %rbx
    ret
.size transpose_avx8x8, .-transpose_avx8x8
