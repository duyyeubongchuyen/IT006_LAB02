.text
.globl main
main:
        lui   $a0, 0x0185
        ori   $a0, $a0, 0x6935
        lui   $a1, 0x0185
        ori   $a1, $a1, 0x6935
        jal   multu_sw
        addiu $v0, $zero, 10
        syscall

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