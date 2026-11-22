.data
s1:     .asciiz "kien truc may tinh"
s2:     .asciiz "mips"
s3:     .asciiz ""
s4:     .asciiz "a bc def"
s5:     .asciiz "vi dieu khien co bo nho rat it"
bar:    .asciiz "|"
nl:     .asciiz "\n"

.text
.globl main
main:
        la    $a0, s1
        jal   test_one
        la    $a0, s2
        jal   test_one
        la    $a0, s3
        jal   test_one
        la    $a0, s4
        jal   test_one
        la    $a0, s5
        jal   test_one
        li    $v0, 10
        syscall

# test_one: $a0 = dia chi chuoi -> in |<chuoi>| | dung: $s0, $ra (khung 8 byte)
test_one:
        addi  $sp, $sp, -8
        sw    $ra, 4($sp)
        sw    $s0, 0($sp)
        move  $s0, $a0
        jal   reverse_words
        li    $v0, 4
        la    $a0, bar
        syscall
        li    $v0, 4
        move  $a0, $s0
        syscall
        li    $v0, 4
        la    $a0, bar
        syscall
        li    $v0, 4
        la    $a0, nl
        syscall
        lw    $s0, 0($sp)
        lw    $ra, 4($sp)
        addi  $sp, $sp, 8
        jr    $ra

# strlen: $a0 = dia chi chuoi -> $v0 = do dai | dung: $t0, $t1, $v0 (thu tuc la)
strlen:
        move  $t0, $a0
        move  $v0, $zero
sl_loop:
        lb    $t1, 0($t0)
        beq   $t1, $zero, sl_done
        addiu $t0, $t0, 1
        addiu $v0, $v0, 1
        j     sl_loop
sl_done:
        jr    $ra

# rev_range: $a0 = dau, $a1 = cuoi -> dao tai cho [$a0, $a1] | dung: $a0, $a1, $t0-$t2 (la)
rev_range:
rr_loop:
        sltu  $t2, $a0, $a1
        beq   $t2, $zero, rr_done
        lb    $t0, 0($a0)
        lb    $t1, 0($a1)
        sb    $t1, 0($a0)
        sb    $t0, 0($a1)
        addiu $a0, $a0, 1
        addiu $a1, $a1, -1
        j     rr_loop
rr_done:
        jr    $ra

# reverse_words: $a0 = dia chi chuoi -> dao thu tu tu tai cho | dung: $s0-$s2, $ra (khung 16 byte)
reverse_words:
        addi  $sp, $sp, -16
        sw    $ra, 12($sp)
        sw    $s0, 8($sp)
        sw    $s1, 4($sp)
        sw    $s2, 0($sp)

        move  $s0, $a0
        jal   strlen
        slti  $t0, $v0, 2
        bne   $t0, $zero, rw_done

        move  $a0, $s0
        addu  $a1, $s0, $v0
        addiu $a1, $a1, -1
        jal   rev_range

        move  $s1, $s0
        move  $s2, $s0
rw_loop:
        lb    $t0, 0($s1)
        beq   $t0, $zero, rw_last_word
        li    $t1, 32
        beq   $t0, $t1, rw_space
        addiu $s1, $s1, 1
        j     rw_loop

rw_space:
        move  $a0, $s2
        addiu $a1, $s1, -1
        jal   rev_range
        addiu $s1, $s1, 1
        move  $s2, $s1
        j     rw_loop

rw_last_word:
        move  $a0, $s2
        addiu $a1, $s1, -1
        jal   rev_range

rw_done:
        lw    $s2, 0($sp)
        lw    $s1, 4($sp)
        lw    $s0, 8($sp)
        lw    $ra, 12($sp)
        addi  $sp, $sp, 16
        jr    $ra