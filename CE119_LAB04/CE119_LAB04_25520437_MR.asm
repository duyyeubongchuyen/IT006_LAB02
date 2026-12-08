.data
spairs: .word 7, 2
        .word -7, 2
        .word 7, -2
        .word -7, -2
        .word 0x80000000, -1
ivals:  .word 0, 7, -7, 25520437, -25520437, 0x80000000
comma:  .asciiz ", "
sep:    .asciiz " / "
buf:    .space 16

.text
.globl main
main:
        la    $s0, spairs
        addiu $s1, $zero, 5
s_loop:
        lw    $s2, 0($s0)
        lw    $s3, 4($s0)

        move  $a0, $s2
        move  $a1, $s3
        jal   div_sw
        move  $t8, $v1
        move  $a0, $v0
        li    $v0, 1
        syscall
        la    $a0, comma
        li    $v0, 4
        syscall
        move  $a0, $t8
        li    $v0, 1
        syscall
        la    $a0, sep
        li    $v0, 4
        syscall

        div   $s2, $s3
        mflo  $a0
        li    $v0, 1
        syscall
        la    $a0, comma
        li    $v0, 4
        syscall
        mfhi  $a0
        li    $v0, 1
        syscall
        li    $a0, 10
        li    $v0, 11
        syscall

        addiu $s0, $s0, 8
        addiu $s1, $s1, -1
        bne   $s1, $zero, s_loop

        la    $s0, ivals
        addiu $s1, $zero, 6
i_loop:
        lw    $s2, 0($s0)
        move  $a0, $s2
        la    $a1, buf
        jal   itoa
        la    $a0, buf
        li    $v0, 4
        syscall
        la    $a0, sep
        li    $v0, 4
        syscall
        move  $a0, $s2
        li    $v0, 1
        syscall
        li    $a0, 10
        li    $v0, 11
        syscall
        addiu $s0, $s0, 4
        addiu $s1, $s1, -1
        bne   $s1, $zero, i_loop

        li    $v0, 10
        syscall

# div_sw: $a0, $a1 (co dau) -> $v0=thuong, $v1=du | dung: $s0-$s3, $t0, $ra
div_sw:
        bne   $a1, $zero, ds_go
        addiu $v0, $zero, -1
        addu  $v1, $a0, $zero
        jr    $ra
ds_go:
        addiu $sp, $sp, -20
        sw    $ra, 16($sp)
        sw    $s0, 12($sp)
        sw    $s1, 8($sp)
        sw    $s2, 4($sp)
        sw    $s3, 0($sp)

        addu  $s0, $a0, $zero
        addu  $s1, $a1, $zero
        xor   $s2, $a0, $a1
        srl   $s2, $s2, 31

        slt   $t0, $a0, $zero
        beq   $t0, $zero, ds_apos
        subu  $a0, $zero, $a0
ds_apos:
        slt   $t0, $a1, $zero
        beq   $t0, $zero, ds_bpos
        subu  $a1, $zero, $a1
ds_bpos:
        jal   divu_sw
        addu  $s3, $v0, $zero
        beq   $s2, $zero, ds_rem
        subu  $s3, $zero, $s3
ds_rem:
        addu  $a0, $s3, $zero
        addu  $a1, $s1, $zero
        jal   multu_sw
        subu  $v1, $s0, $v0
        addu  $v0, $s3, $zero

        lw    $s3, 0($sp)
        lw    $s2, 4($sp)
        lw    $s1, 8($sp)
        lw    $s0, 12($sp)
        lw    $ra, 16($sp)
        addiu $sp, $sp, 20
        jr    $ra

# itoa: $a0=gia tri (co dau), $a1=buf -> $v0=so ky tu | dung: $s0, $t0, $ra
itoa:
        addiu $sp, $sp, -8
        sw    $ra, 4($sp)
        sw    $s0, 0($sp)
        addu  $s0, $zero, $zero
        slt   $t0, $a0, $zero
        beq   $t0, $zero, it_pos
        addiu $t0, $zero, 45
        sb    $t0, 0($a1)
        addiu $a1, $a1, 1
        subu  $a0, $zero, $a0
        addiu $s0, $zero, 1
it_pos:
        jal   utoa
        addu  $v0, $v0, $s0
        lw    $s0, 0($sp)
        lw    $ra, 4($sp)
        addiu $sp, $sp, 8
        jr    $ra

# multu_sw: $a0, $a1 (khong dau) -> $v0=thap, $v1=cao | dung: $t0-$t5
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