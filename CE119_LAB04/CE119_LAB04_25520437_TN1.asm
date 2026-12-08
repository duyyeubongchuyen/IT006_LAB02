.data
pairs:  .word 0x7FFFFFFF, 0x00000001
        .word 0xFFFFFFFF, 0x00000001
        .word 0x80000000, 0x80000000
        .word 0x00000001, 0x00000002
        .word 0xFFFF0000, 0x0000FFFF

.text
.globl main
main:
        la    $s0, pairs
        addiu $s1, $zero, 5
m_loop:
        lw    $a0, 0($s0)
        lw    $a1, 4($s0)
        jal   add_flags
        move  $a0, $v0
        move  $a1, $v1
        jal   print_pair
        addiu $s0, $s0, 8
        addiu $s1, $s1, -1
        bne   $s1, $zero, m_loop
        li    $v0, 10
        syscall

# add_flags: $a0=A, $a1=B -> $v0=A+B, $v1=C+2V | dung: $t0, $t1
add_flags:
        addu  $v0, $a0, $a1
        sltu  $v1, $v0, $a0
        xor   $t0, $a0, $v0
        xor   $t1, $a1, $v0
        and   $t0, $t0, $t1
        srl   $t0, $t0, 31
        sll   $t0, $t0, 1
        or    $v1, $v1, $t0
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