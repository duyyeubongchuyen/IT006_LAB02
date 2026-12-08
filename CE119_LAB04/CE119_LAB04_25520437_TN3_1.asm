.data
buf:    .space 16

.text
.globl main
main:
        lui   $a0, 0xFFFF
        ori   $a0, $a0, 0xFFFF
        la    $a1, buf
        jal   utoa_hw
        addiu $v0, $zero, 10
        syscall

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