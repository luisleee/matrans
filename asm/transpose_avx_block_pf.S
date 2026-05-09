.text
.globl transpose_avx_block_pf
.type transpose_avx_block_pf, @function
transpose_avx_block_pf:
    pushq %rbx
    pushq %r12
    pushq %r13
    pushq %r14
    pushq %r15
    movq %rdi, %r8
    movq %rsi, %r9
    movslq %edx, %r10
    xorl %r11d, %r11d
.Lpf_ii:
    cmpq %r10, %r11
    jge .Lpf_done
    xorl %r12d, %r12d
.Lpf_jj:
    cmpq %r10, %r12
    jge .Lpf_next_ii
    movq %r11, %r13
.Lpf_i:
    movq %r11, %rax
    addq $64, %rax
    cmpq %rax, %r13
    jge .Lpf_next_jj
    cmpq %r10, %r13
    jge .Lpf_next_jj
    movq %r12, %r14
.Lpf_j:
    movq %r12, %rax
    addq $64, %rax
    cmpq %rax, %r14
    jge .Lpf_next_i
    cmpq %r10, %r14
    jge .Lpf_next_i

    movq %r13, %rax
    imulq %r10, %rax
    leaq (%r9,%rax,4), %r15
    leaq (%r15,%r14,4), %r15
    prefetcht0 256(%r15)
    movq %r10, %rbx
    vmovups (%r15), %ymm0
    leaq (%r15,%rbx,4), %rsi
    vmovups (%rsi), %ymm1
    leaq (%rsi,%rbx,4), %rdi
    vmovups (%rdi), %ymm2
    leaq (%rdi,%rbx,4), %rax
    vmovups (%rax), %ymm3
    prefetcht0 256(%rax)
    leaq (%rax,%rbx,4), %rcx
    vmovups (%rcx), %ymm4
    leaq (%rcx,%rbx,4), %rdx
    vmovups (%rdx), %ymm5
    leaq (%rdx,%rbx,4), %rsi
    vmovups (%rsi), %ymm6
    leaq (%rsi,%rbx,4), %rdi
    vmovups (%rdi), %ymm7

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

    movq %r14, %rax
    imulq %r10, %rax
    leaq (%r8,%rax,4), %r15
    leaq (%r15,%r13,4), %r15
    vmovups %ymm8, (%r15)
    leaq (%r15,%rbx,4), %rsi
    vmovups %ymm9, (%rsi)
    leaq (%rsi,%rbx,4), %rdi
    vmovups %ymm10, (%rdi)
    leaq (%rdi,%rbx,4), %rax
    vmovups %ymm11, (%rax)
    leaq (%rax,%rbx,4), %rcx
    vmovups %ymm12, (%rcx)
    leaq (%rcx,%rbx,4), %rdx
    vmovups %ymm13, (%rdx)
    leaq (%rdx,%rbx,4), %rsi
    vmovups %ymm14, (%rsi)
    leaq (%rsi,%rbx,4), %rdi
    vmovups %ymm15, (%rdi)

    addq $8, %r14
    jmp .Lpf_j
.Lpf_next_i:
    addq $8, %r13
    jmp .Lpf_i
.Lpf_next_jj:
    addq $64, %r12
    jmp .Lpf_jj
.Lpf_next_ii:
    addq $64, %r11
    jmp .Lpf_ii
.Lpf_done:
    vzeroupper
    popq %r15
    popq %r14
    popq %r13
    popq %r12
    popq %rbx
    ret
.size transpose_avx_block_pf, .-transpose_avx_block_pf
