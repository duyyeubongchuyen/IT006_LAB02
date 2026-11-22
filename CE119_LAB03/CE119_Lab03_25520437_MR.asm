.data
n:      .word 20
msg1:   .asciiz "F("
msg2:   .asciiz ") = "

.text
.globl main
main:
        lw    $s0, n
        move  $a0, $s0
        jal   fib_opt
        move  $s1, $v0

        li    $v0, 4
        la    $a0, msg1
        syscall
        li    $v0, 1
        move  $a0, $s0
        syscall
        li    $v0, 4
        la    $a0, msg2
        syscall
        li    $v0, 1
        move  $a0, $s1
        syscall
        li    $v0, 10
        syscall

# fib_opt: $a0 = n -> $v0 = F(n), kiem tra n<2 truoc khi cap khung | dung: $s0, $s1, $ra (12 byte)
fib_opt:
        slti  $t0, $a0, 2
        beq   $t0, $zero, fo_recurse
        move  $v0, $a0
        jr    $ra
fo_recurse:
        addi  $sp, $sp, -12
        sw    $ra, 8($sp)
        sw    $s0, 4($sp)
        sw    $s1, 0($sp)

        move  $s0, $a0
        addi  $a0, $s0, -1
        jal   fib_opt
        move  $s1, $v0
        addi  $a0, $s0, -2
        jal   fib_opt
        add   $v0, $s1, $v0

        lw    $s1, 0($sp)
        lw    $s0, 4($sp)
        lw    $ra, 8($sp)
        addi  $sp, $sp, 12
        jr    $ra