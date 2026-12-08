.data
dpairs: .word 100, 7
        .word 0xFFFFFFFF, 10
        .word 7, 10
        .word 25520437, 10
        .word 12345, 0
uvals:  .word 0, 7, 10, 0xFFFFFFFF, 25520437, 1000000007
sep:    .asciiz " / "
buf:    .space 16

.text
.globl main
main:
        la    $s0, dpairs
        addiu $s1, $zero, 5
d_loop:
        lw    $s2, 0($s0)
        lw    $s3, 4($s0)
        move  $a0, $s2
        move  $a1, $s3
        jal   divu_sw
        move  $a0, $v0
        move  $a1, $v1
        jal   print_pair
        divu  $s2, $s3
        mflo  $a0
        mfhi  $a1
        jal   print_pair
        addiu $s0, $s0, 8
        addiu $s1, $s1, -1
        bne   $s1, $zero, d_loop

        la    $s0, uvals
        addiu $s1, $zero, 6
u_loop:
        lw    $s2, 0($s0)
        move  $a0, $s2
        la    $a1, buf
        jal   utoa
        la    $a0, buf
        li    $v0, 4
        syscall
        la    $a0, sep
        li    $v0, 4
        syscall
        move  $a0, $s2
        li    $v0, 36
        syscall
        li    $a0, 10
        li    $v0, 11
        syscall
        addiu $s0, $s0, 4
        addiu $s1, $s1, -1
        bne   $s1, $zero, u_loop

        li    $v0, 10
        syscall

# divu_sw: $a0=so bi chia, $a1=so chia (khong dau) -> $v0=thuong, $v1=du | dung: $t0-$t5
divu_sw:
        bne   $a1, $zero, du_init
        addiu $v0, $zero, -1
        addu  $v1, $a0, $zero
        jr    $ra
du_init:
        addu  $t0, $a0, $zero
        addu  $t1, $zero, $zero
        addu  $t2, $zero, $zero
        addu  $t3, $a1, $zero
        addu  $v0, $zero, $zero
        addiu $t4, $zero, 33
du_loop:
        sltu  $t5, $t1, $t3
        bne   $t5, $zero, du_nosub
        bne   $t1, $t3, du_sub
        sltu  $t5, $t0, $t2
        bne   $t5, $zero, du_nosub
du_sub:
        sltu  $t5, $t0, $t2
        subu  $t0, $t0, $t2
        subu  $t1, $t1, $t3
        subu  $t1, $t1, $t5
        sll   $v0, $v0, 1
        ori   $v0, $v0, 1
        j     du_shift
du_nosub:
        sll   $v0, $v0, 1
du_shift:
        andi  $t5, $t3, 1
        sll   $t5, $t5, 31
        srl   $t2, $t2, 1
        or    $t2, $t2, $t5
        srl   $t3, $t3, 1
        addiu $t4, $t4, -1
        bne   $t4, $zero, du_loop
        addu  $v1, $t0, $zero
        jr    $ra

# rev_range: $a0=dia chi, $a1=l, $a2=r -> dao tai cho [l, r] | dung: $t0-$t4
rev_range:
        addu  $t0, $a0, $a1
        addu  $t1, $a0, $a2
rr_loop:
        sltu  $t4, $t0, $t1
        beq   $t4, $zero, rr_done
        lb    $t2, 0($t0)
        lb    $t3, 0($t1)
        sb    $t3, 0($t0)
        sb    $t2, 0($t1)
        addiu $t0, $t0, 1
        addiu $t1, $t1, -1
        j     rr_loop
rr_done:
        jr    $ra

# utoa: $a0=gia tri (khong dau), $a1=buf -> $v0=so chu so | dung: $s0-$s2, $t0, $ra
utoa:
        addiu $sp, $sp, -16
        sw    $ra, 12($sp)
        sw    $s0, 8($sp)
        sw    $s1, 4($sp)
        sw    $s2, 0($sp)
        addu  $s0, $a0, $zero
        addu  $s1, $a1, $zero
        addu  $s2, $zero, $zero
        bne   $s0, $zero, ut_loop
        addiu $t0, $zero, 48
        sb    $t0, 0($s1)
        sb    $zero, 1($s1)
        addiu $v0, $zero, 1
        j     ut_done
ut_loop:
        addu  $a0, $s0, $zero
        addiu $a1, $zero, 10
        jal   divu_sw
        addu  $s0, $v0, $zero
        addiu $v1, $v1, 48
        addu  $t0, $s1, $s2
        sb    $v1, 0($t0)
        addiu $s2, $s2, 1
        bne   $s0, $zero, ut_loop
        addu  $t0, $s1, $s2
        sb    $zero, 0($t0)
        addu  $a0, $s1, $zero
        addu  $a1, $zero, $zero
        addiu $a2, $s2, -1
        jal   rev_range
        addu  $v0, $s2, $zero
ut_done:
        lw    $s2, 0($sp)
        lw    $s1, 4($sp)
        lw    $s0, 8($sp)
        lw    $ra, 12($sp)
        addiu $sp, $sp, 16
        jr    $ra

# utoa_hw: nhu utoa, dung lenh divu | dung: $s0-$s2, $t0, $t1, $ra
utoa_hw:
        addiu $sp, $sp, -16
        sw    $ra, 12($sp)
        sw    $s0, 8($sp)
        sw    $s1, 4($sp)
        sw    $s2, 0($sp)
        addu  $s0, $a0, $zero
        addu  $s1, $a1, $zero
        addu  $s2, $zero, $zero
        bne   $s0, $zero, uh_loop
        addiu $t0, $zero, 48
        sb    $t0, 0($s1)
        sb    $zero, 1($s1)
        addiu $v0, $zero, 1
        j     uh_done
uh_loop:
        addiu $t0, $zero, 10
        divu  $s0, $t0
        mflo  $s0
        mfhi  $t1
        addiu $t1, $t1, 48
        addu  $t0, $s1, $s2
        sb    $t1, 0($t0)
        addiu $s2, $s2, 1
        bne   $s0, $zero, uh_loop
        addu  $t0, $s1, $s2
        sb    $zero, 0($t0)
        addu  $a0, $s1, $zero
        addu  $a1, $zero, $zero
        addiu $a2, $s2, -1
        jal   rev_range
        addu  $v0, $s2, $zero
uh_done:
        lw    $s2, 0($sp)
        lw    $s1, 4($sp)
        lw    $s0, 8($sp)
        lw    $ra, 12($sp)
        addiu $sp, $sp, 16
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