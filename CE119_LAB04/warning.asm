.text
.globl main
main:
        li    $t0, 0x7FFFFFFF
        li    $t1, 0x00000001
        add   $t2, $t0, $t1
        li    $v0, 10
        syscall