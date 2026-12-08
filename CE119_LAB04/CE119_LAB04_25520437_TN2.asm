.data
pairs:  .word 0xFFFFFFFF, 0xFFFFFFFF
        .word 0x80000000, 0x80000000
        .word 0x7FFFFFFF, 0x80000000
        .word 25520437,   25520437
        .word -25520437,  25520437

.text
.globl main
main:
        la    $s0, pairs
        addiu $s1, $zero, 5
m_loop:
        lw    $s2, 0($s0)
        lw    $s3, 4($s0)

        move  $a0, $s2
        move  $a1, $s3
        jal   multu_sw
        move  $a0, $v1
        move  $a1, $v0
        jal   print_pair

        multu $s2, $s3
        mfhi  $a0
        mflo  $a1
        jal   print_pair

        move  $a0, $s2
        move  $a1, $s3
        jal   mult_sw
        move  $a0, $v1
        move  $a1, $v0
        jal   print_pair

        mult  $s2, $s3
        mfhi  $a0
        mflo  $a1
        jal   print_pair

        addiu $s0, $s0, 8
        addiu $s1, $s1, -1
        bne   $s1, $zero, m_loop
        li    $v0, 10
        syscall

# multu_sw: $a0=so bi nhan, $a1=so nhan (khong dau) -> $v0=thap, $v1=cao | dung: $t0-$t5
multu_sw:
        addu  $v0, $zero, $zero
        addu  $v1, $zero, $zero
        addu  $t0, $a0, $zero
        addu  $t1, $zero, $zero
        addu  $t2, $a1, $zero
        addiu $t3, $zero, 32
mu_loop:
        andi  $t4, $t2, 1
        beq   $t4, $zero, mu_skip
        addu  $v0, $v0, $t0
        sltu  $t5, $v0, $t0
        addu  $v1, $v1, $t1
        addu  $v1, $v1, $t5
mu_skip:
        srl   $t5, $t0, 31
        sll   $t0, $t0, 1
        sll   $t1, $t1, 1
        or    $t1, $t1, $t5
        srl   $t2, $t2, 1
        addiu $t3, $t3, -1
        bne   $t3, $zero, mu_loop
        jr    $ra

# mult_sw: $a0, $a1 (co dau) -> $v0=thap, $v1=cao | dung: $s0, $t0, $ra
mult_sw:
        addiu $sp, $sp, -8
        sw    $ra, 4($sp)
        sw    $s0, 0($sp)
        xor   $s0, $a0, $a1
        srl   $s0, $s0, 31
        slt   $t0, $a0, $zero
        beq   $t0, $zero, ms_a_pos
        subu  $a0, $zero, $a0
ms_a_pos:
        slt   $t0, $a1, $zero
        beq   $t0, $zero, ms_b_pos
        subu  $a1, $zero, $a1
ms_b_pos:
        jal   multu_sw
        beq   $s0, $zero, ms_done
        nor   $v0, $v0, $zero
        nor   $v1, $v1, $zero
        addiu $v0, $v0, 1
        sltiu $t0, $v0, 1
        addu  $v1, $v1, $t0
ms_done:
        lw    $s0, 0($sp)
        lw    $ra, 4($sp)
        addiu $sp, $sp, 8
        jr    $ra

# print_pair: in $a0, $a1 dang hex | dung: $t9, $v0
print_pair:
        move  $t9, $a1
        li    $v0, 34
        syscall
        li    $a0, 32
        li    $v0, 11
        syscall
        move  $a0, $t9
        li    $v0, 34
        syscall
        li    $a0, 10
        li    $v0, 11
        syscall
        jr    $ra