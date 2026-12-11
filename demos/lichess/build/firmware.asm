
/tmp/mina_build_aN3Sev/firmware.elf:     file format elf32-littleriscv


Disassembly of section .text:

00000000 <_start>:
.section .text.init
.global _start

_start:
    /* 1. Disable interrupts globally (good practice before setup) */
    csrw mstatus, zero
       0:	30001073          	csrw	mstatus,zero
    
    /* 2. Set up the Global Pointer */
    .option push
    .option norelax
    la gp, __global_pointer$
       4:	10001197          	auipc	gp,0x10001
       8:	d7018193          	addi	gp,gp,-656 # 10000d74 <__global_pointer$>
    .option pop

    /* 3. Set up the Stack Pointer */
    la sp, _stack_top
       c:	10010117          	auipc	sp,0x10010
      10:	ff410113          	addi	sp,sp,-12 # 10010000 <_stack_top>

    /* 4. Copy .data from SHARED_RAM to CPU_RAM */
    la a0, _data_load_start /* Source address */
      14:	00006517          	auipc	a0,0x6
      18:	91450513          	addi	a0,a0,-1772 # 5928 <_data_load_start>
    la a1, _sdata           /* Destination address */
      1c:	10000597          	auipc	a1,0x10000
      20:	fe458593          	addi	a1,a1,-28 # 10000000 <plic_idx_sort>
    la a2, _edata           /* End of destination */
      24:	10000617          	auipc	a2,0x10000
      28:	55c60613          	addi	a2,a2,1372 # 10000580 <movestack>
    bgeu a1, a2, end_copy_data /* Skip if no data */
      2c:	00c5ff63          	bgeu	a1,a2,4a <end_copy_data>

    /* Enable FPU by setting mstatus.FS (bits 14:13) to 01 (Initial) or 11 (Dirty) */
    li t0, (3 << 13)
      30:	6299                	lui	t0,0x6
    csrs mstatus, t0
      32:	3002a073          	csrs	mstatus,t0
    csrwi fcsr, 0       /* Clear floating-point rounding mode and exception flags */
      36:	00305073          	csrwi	fcsr,0

0000003a <copy_data_loop>:
copy_data_loop:
    lw t0, 0(a0)            /* Load word from SHARED_RAM */
      3a:	00052283          	lw	t0,0(a0)
    sw t0, 0(a1)            /* Store word to CPU_RAM */
      3e:	0055a023          	sw	t0,0(a1)
    addi a0, a0, 4          /* Increment source pointer */
      42:	0511                	addi	a0,a0,4
    addi a1, a1, 4          /* Increment destination pointer */
      44:	0591                	addi	a1,a1,4
    bltu a1, a2, copy_data_loop
      46:	fec5eae3          	bltu	a1,a2,3a <copy_data_loop>

0000004a <end_copy_data>:
end_copy_data:

    /* 5. Zero out the .bss section in CPU_RAM */
    la a0, _sbss
      4a:	80c18513          	addi	a0,gp,-2036 # 10000580 <movestack>
    la a1, _ebss
      4e:	10007597          	auipc	a1,0x10007
      52:	a6258593          	addi	a1,a1,-1438 # 10006ab0 <_ebss>
    bgeu a0, a1, end_clear_bss /* Skip if no bss */
      56:	00b57763          	bgeu	a0,a1,64 <end_clear_bss>

0000005a <clear_bss_loop>:
clear_bss_loop:
    sw zero, 0(a0)
      5a:	00052023          	sw	zero,0(a0)
    addi a0, a0, 4
      5e:	0511                	addi	a0,a0,4
    bltu a0, a1, clear_bss_loop
      60:	feb56de3          	bltu	a0,a1,5a <clear_bss_loop>

00000064 <end_clear_bss>:
end_clear_bss:

    /* 6. Jump to main C function */
    call main
      64:	2011                	jal	68 <main>

00000066 <inf_loop>:

    /* 7. Catch return from main (should not happen in bare-metal) */
inf_loop:
    j inf_loop
      66:	a001                	j	66 <inf_loop>

00000068 <main>:
    update_game_state(move, seconds, payload[6]);
  }
  rx->command = 0;
}

int main(void) {
      68:	711d                	addi	sp,sp,-96
      6a:	ce86                	sw	ra,92(sp)
      6c:	cca2                	sw	s0,88(sp)
      6e:	caa6                	sw	s1,84(sp)
      70:	c8ca                	sw	s2,80(sp)
      72:	c6ce                	sw	s3,76(sp)
      74:	c4d2                	sw	s4,72(sp)
      76:	c2d6                	sw	s5,68(sp)
  init_interrupts();
      78:	5bd020ef          	jal	2e34 <init_interrupts>
  uart_init();
      7c:	750030ef          	jal	37cc <uart_init>
  MINA_score_init(CHESS_INPUT_VECTOR, CHESS_OUTPUT_VECTOR);
      80:	38800593          	li	a1,904
      84:	4501                	li	a0,0
      86:	35b020ef          	jal	2be0 <MINA_score_init>

  uart_command rx = {0};
      8a:	4401                	li	s0,0
      8c:	d402                	sw	zero,40(sp)
      8e:	d602                	sw	zero,44(sp)
      90:	4481                	li	s1,0
      rx->command == CMD_START_GAME ? START_PAYLOAD_SIZE : UPDATE_PAYLOAD_SIZE;
      92:	04400913          	li	s2,68
  if (rx->received < payload_size)
      96:	4999                	li	s3,6
      98:	4a09                	li	s4,2
    if (engine_is_white <= 1u)
      9a:	4a85                	li	s5,1
  for (;;) {
    char byte;
    if (uart_try_getc(&byte))
      9c:	01f10513          	addi	a0,sp,31
      a0:	7e8030ef          	jal	3888 <uart_try_getc>
      a4:	c955                	beqz	a0,158 <main+0xf0>
      receive_command_byte(&rx, (uint8_t)byte);
      a6:	01f14703          	lbu	a4,31(sp)
  if (rx->command == 0) {
      aa:	10048263          	beqz	s1,1ae <main+0x146>
  rx->payload[rx->received++] = byte;
      ae:	008107b3          	add	a5,sp,s0
      b2:	02e78423          	sb	a4,40(a5)
      b6:	0405                	addi	s0,s0,1
      rx->command == CMD_START_GAME ? START_PAYLOAD_SIZE : UPDATE_PAYLOAD_SIZE;
      b8:	07248b63          	beq	s1,s2,12e <main+0xc6>
  if (rx->received < payload_size)
      bc:	0a89f163          	bgeu	s3,s0,15e <main+0xf6>
        .piece_rank_from = payload[2],
      c0:	02a14803          	lbu	a6,42(sp)
        .piece_file_from = payload[3],
      c4:	02b14683          	lbu	a3,43(sp)
        .piece_rank_to = payload[4],
      c8:	02c14703          	lbu	a4,44(sp)
        .piece_file_to = payload[5],
      cc:	02d14783          	lbu	a5,45(sp)
    update_game_state(move, seconds, payload[6]);
      d0:	02e14603          	lbu	a2,46(sp)
      d4:	02815583          	lhu	a1,40(sp)
      d8:	850a                	mv	a0,sp
      da:	c042                	sw	a6,0(sp)
      dc:	c236                	sw	a3,4(sp)
      de:	c43a                	sw	a4,8(sp)
      e0:	c63e                	sw	a5,12(sp)
      e2:	4f0020ef          	jal	25d2 <update_game_state>
    control_loop();
      e6:	275020ef          	jal	2b5a <control_loop>
    if (uart_try_getc(&byte))
      ea:	01f10513          	addi	a0,sp,31
      ee:	79a030ef          	jal	3888 <uart_try_getc>
      f2:	c939                	beqz	a0,148 <main+0xe0>
      receive_command_byte(&rx, (uint8_t)byte);
      f4:	01f14483          	lbu	s1,31(sp)
    if (byte == CMD_START_GAME || byte == CMD_UPDATE_BOARD) {
      f8:	fbc48793          	addi	a5,s1,-68
      fc:	fcd48713          	addi	a4,s1,-51
     100:	0017b793          	seqz	a5,a5
     104:	00173713          	seqz	a4,a4
     108:	8fd9                	or	a5,a5,a4
     10a:	cf9d                	beqz	a5,148 <main+0xe0>
    control_loop();
     10c:	24f020ef          	jal	2b5a <control_loop>
    if (uart_try_getc(&byte))
     110:	01f10513          	addi	a0,sp,31
     114:	774030ef          	jal	3888 <uart_try_getc>
     118:	c151                	beqz	a0,19c <main+0x134>
      receive_command_byte(&rx, (uint8_t)byte);
     11a:	01f14703          	lbu	a4,31(sp)
      rx->received = 0;
     11e:	4401                	li	s0,0
  rx->payload[rx->received++] = byte;
     120:	008107b3          	add	a5,sp,s0
     124:	02e78423          	sb	a4,40(a5)
     128:	0405                	addi	s0,s0,1
      rx->command == CMD_START_GAME ? START_PAYLOAD_SIZE : UPDATE_PAYLOAD_SIZE;
     12a:	f92499e3          	bne	s1,s2,bc <main+0x54>
  if (rx->received < payload_size)
     12e:	048a7263          	bgeu	s4,s0,172 <main+0x10a>
    const uint8_t engine_is_white = payload[2];
     132:	02a14503          	lbu	a0,42(sp)
    if (engine_is_white <= 1u)
     136:	04aafd63          	bgeu	s5,a0,190 <main+0x128>
    control_loop();
     13a:	221020ef          	jal	2b5a <control_loop>
    if (uart_try_getc(&byte))
     13e:	01f10513          	addi	a0,sp,31
     142:	746030ef          	jal	3888 <uart_try_getc>
     146:	f55d                	bnez	a0,f4 <main+0x8c>
    control_loop();
     148:	213020ef          	jal	2b5a <control_loop>
    if (uart_try_getc(&byte))
     14c:	01f10513          	addi	a0,sp,31
     150:	738030ef          	jal	3888 <uart_try_getc>
     154:	f145                	bnez	a0,f4 <main+0x8c>
  rx->command = 0;
     156:	4481                	li	s1,0
    control_loop();
     158:	203020ef          	jal	2b5a <control_loop>
  for (;;) {
     15c:	b781                	j	9c <main+0x34>
    control_loop();
     15e:	1fd020ef          	jal	2b5a <control_loop>
    if (uart_try_getc(&byte))
     162:	01f10513          	addi	a0,sp,31
     166:	722030ef          	jal	3888 <uart_try_getc>
     16a:	d57d                	beqz	a0,158 <main+0xf0>
      receive_command_byte(&rx, (uint8_t)byte);
     16c:	01f14703          	lbu	a4,31(sp)
  if (rx->command == 0) {
     170:	bf3d                	j	ae <main+0x46>
    control_loop();
     172:	1e9020ef          	jal	2b5a <control_loop>
    if (uart_try_getc(&byte))
     176:	01f10513          	addi	a0,sp,31
     17a:	70e030ef          	jal	3888 <uart_try_getc>
  rx->payload[rx->received++] = byte;
     17e:	009c                	addi	a5,sp,64
     180:	97a2                	add	a5,a5,s0
    if (uart_try_getc(&byte))
     182:	d979                	beqz	a0,158 <main+0xf0>
  rx->payload[rx->received++] = byte;
     184:	01f14703          	lbu	a4,31(sp)
     188:	0405                	addi	s0,s0,1
     18a:	fee78423          	sb	a4,-24(a5)
  const unsigned payload_size =
     18e:	b745                	j	12e <main+0xc6>
      start_game(engine_is_white == 1u, seconds);
     190:	02815583          	lhu	a1,40(sp)
     194:	8905                	andi	a0,a0,1
     196:	736020ef          	jal	28cc <start_game>
     19a:	b745                	j	13a <main+0xd2>
    control_loop();
     19c:	1bf020ef          	jal	2b5a <control_loop>
    if (uart_try_getc(&byte))
     1a0:	01f10513          	addi	a0,sp,31
     1a4:	6e4030ef          	jal	3888 <uart_try_getc>
     1a8:	f92d                	bnez	a0,11a <main+0xb2>
      rx->received = 0;
     1aa:	4401                	li	s0,0
     1ac:	b775                	j	158 <main+0xf0>
     1ae:	84ba                	mv	s1,a4
     1b0:	b7a1                	j	f8 <main+0x90>

000001b2 <push_frame>:
      .repetition_key = key,
  };
}

static bool push_frame(struct chessboard cb, int depth, int alpha, int beta,
                       bool irreversible) {
     1b2:	7131                	addi	sp,sp,-192
     1b4:	d74e                	sw	s3,172(sp)
     1b6:	89aa                	mv	s3,a0
  move_node *node = malloc(sizeof *node);
     1b8:	06000513          	li	a0,96
                       bool irreversible) {
     1bc:	d552                	sw	s4,168(sp)
     1be:	d356                	sw	s5,164(sp)
     1c0:	d15a                	sw	s6,160(sp)
     1c2:	cf5e                	sw	s7,156(sp)
     1c4:	df06                	sw	ra,188(sp)
     1c6:	8a2e                	mv	s4,a1
     1c8:	8ab2                	mv	s5,a2
     1ca:	8b36                	mv	s6,a3
     1cc:	8bba                	mv	s7,a4
  move_node *node = malloc(sizeof *node);
     1ce:	631030ef          	jal	3ffe <malloc>
  if (node == NULL)
     1d2:	10050163          	beqz	a0,2d4 <push_frame+0x122>
    return false;

  const uint64_t key = chessboard_repetition_key(&cb);
     1d6:	db26                	sw	s1,180(sp)
     1d8:	84aa                	mv	s1,a0
     1da:	854e                	mv	a0,s3
     1dc:	dd22                	sw	s0,184(sp)
     1de:	d94a                	sw	s2,176(sp)
     1e0:	50c010ef          	jal	16ec <chessboard_repetition_key>
     1e4:	842a                	mv	s0,a0
     1e6:	892e                	mv	s2,a1
  *node = initial_node(cb, depth, alpha, beta, key);
     1e8:	02200613          	li	a2,34
     1ec:	85ce                	mv	a1,s3
     1ee:	0068                	addi	a0,sp,12
     1f0:	632040ef          	jal	4822 <memcpy>
  return (move_node){
     1f4:	04000613          	li	a2,64
     1f8:	4581                	li	a1,0
     1fa:	0888                	addi	a0,sp,80
     1fc:	4a0040ef          	jal	469c <memset>
     200:	02c15703          	lhu	a4,44(sp)
     204:	4e32                	lw	t3,12(sp)
     206:	4342                	lw	t1,16(sp)
     208:	48d2                	lw	a7,20(sp)
     20a:	4862                	lw	a6,24(sp)
     20c:	4572                	lw	a0,28(sp)
     20e:	5582                	lw	a1,32(sp)
     210:	5612                	lw	a2,36(sp)
     212:	56a2                	lw	a3,40(sp)
     214:	77e1                	lui	a5,0xffff8
     216:	0785                	addi	a5,a5,1 # ffff8001 <_stack_top+0xeffe8001>
     218:	04e11823          	sh	a4,80(sp)
     21c:	d4be                	sw	a5,104(sp)
     21e:	ced2                	sw	s4,92(sp)
     220:	d0d6                	sw	s5,96(sp)
     222:	d2da                	sw	s6,100(sp)
     224:	c122                	sw	s0,128(sp)
     226:	c34a                	sw	s2,132(sp)
     228:	d872                	sw	t3,48(sp)
     22a:	da1a                	sw	t1,52(sp)
     22c:	dc46                	sw	a7,56(sp)
     22e:	de42                	sw	a6,60(sp)
     230:	c0aa                	sw	a0,64(sp)
     232:	c2ae                	sw	a1,68(sp)
     234:	c4b2                	sw	a2,72(sp)
     236:	c6b6                	sw	a3,76(sp)
  *node = initial_node(cb, depth, alpha, beta, key);
     238:	181c                	addi	a5,sp,48
     23a:	8726                	mv	a4,s1
     23c:	4794                	lw	a3,8(a5)
     23e:	438c                	lw	a1,0(a5)
     240:	43d0                	lw	a2,4(a5)
     242:	c714                	sw	a3,8(a4)
     244:	c30c                	sw	a1,0(a4)
     246:	c350                	sw	a2,4(a4)
     248:	47d4                	lw	a3,12(a5)
     24a:	07c1                	addi	a5,a5,16
     24c:	0741                	addi	a4,a4,16
     24e:	fed72e23          	sw	a3,-4(a4)
     252:	0914                	addi	a3,sp,144
     254:	fed794e3          	bne	a5,a3,23c <push_frame+0x8a>
  node->irreversible = irreversible;
     258:	05748c23          	sb	s7,88(s1)
  node->repeated_threefold =
      !irreversible && !stack_empty() && is_threefold(key);
     25c:	020b9a63          	bnez	s7,290 <push_frame+0xde>
bool stack_empty(void) { return movestack.top == NULL; }
     260:	8101a783          	lw	a5,-2032(gp) # 10000584 <movestack+0x4>
      !irreversible && !stack_empty() && is_threefold(key);
     264:	c795                	beqz	a5,290 <push_frame+0xde>
  unsigned matches = 0;
     266:	4601                	li	a2,0
    if (node->repetition_key == key && ++matches == 2)
     268:	4589                	li	a1,2
     26a:	a031                	j	276 <push_frame+0xc4>
    if (node->irreversible)
     26c:	05874703          	lbu	a4,88(a4)
     270:	e305                	bnez	a4,290 <push_frame+0xde>
       frame = frame->next) {
     272:	43dc                	lw	a5,4(a5)
  for (move_node_stack_wrapper *frame = movestack.top; frame;
     274:	cbad                	beqz	a5,2e6 <push_frame+0x134>
    const move_node *node = frame->mn;
     276:	4398                	lw	a4,0(a5)
    if (node->repetition_key == key && ++matches == 2)
     278:	4b34                	lw	a3,80(a4)
     27a:	fe8699e3          	bne	a3,s0,26c <push_frame+0xba>
     27e:	4b74                	lw	a3,84(a4)
     280:	ff2696e3          	bne	a3,s2,26c <push_frame+0xba>
     284:	0605                	addi	a2,a2,1
     286:	feb613e3          	bne	a2,a1,26c <push_frame+0xba>
  node->repeated_threefold =
     28a:	4785                	li	a5,1
     28c:	04f48ca3          	sb	a5,89(s1)
  move_node_stack_wrapper *wrapper = malloc(sizeof *wrapper);
     290:	4521                	li	a0,8
     292:	56d030ef          	jal	3ffe <malloc>
     296:	872a                	mv	a4,a0
  if (wrapper == NULL) {
     298:	c905                	beqz	a0,2c8 <push_frame+0x116>
  wrapper->next = movestack.top;
     29a:	100007b7          	lui	a5,0x10000
     29e:	58078793          	addi	a5,a5,1408 # 10000580 <movestack>
  ++movestack.stack_size;
     2a2:	4394                	lw	a3,0(a5)
  wrapper->next = movestack.top;
     2a4:	43d0                	lw	a2,4(a5)
  wrapper->mn = new_move;
     2a6:	c104                	sw	s1,0(a0)
  movestack.top = wrapper;
     2a8:	546a                	lw	s0,184(sp)
  if (push_move(node))
    return true;

  free(node);
  return false;
}
     2aa:	50fa                	lw	ra,188(sp)
    return true;
     2ac:	4505                	li	a0,1
  ++movestack.stack_size;
     2ae:	96aa                	add	a3,a3,a0
     2b0:	c394                	sw	a3,0(a5)
  wrapper->next = movestack.top;
     2b2:	c350                	sw	a2,4(a4)
  movestack.top = wrapper;
     2b4:	c3d8                	sw	a4,4(a5)
     2b6:	54da                	lw	s1,180(sp)
     2b8:	594a                	lw	s2,176(sp)
}
     2ba:	59ba                	lw	s3,172(sp)
     2bc:	5a2a                	lw	s4,168(sp)
     2be:	5a9a                	lw	s5,164(sp)
     2c0:	5b0a                	lw	s6,160(sp)
     2c2:	4bfa                	lw	s7,156(sp)
     2c4:	6129                	addi	sp,sp,192
     2c6:	8082                	ret
  free(node);
     2c8:	8526                	mv	a0,s1
     2ca:	541030ef          	jal	400a <free>
     2ce:	546a                	lw	s0,184(sp)
     2d0:	54da                	lw	s1,180(sp)
     2d2:	594a                	lw	s2,176(sp)
}
     2d4:	50fa                	lw	ra,188(sp)
     2d6:	59ba                	lw	s3,172(sp)
     2d8:	5a2a                	lw	s4,168(sp)
     2da:	5a9a                	lw	s5,164(sp)
     2dc:	5b0a                	lw	s6,160(sp)
     2de:	4bfa                	lw	s7,156(sp)
    return false;
     2e0:	4501                	li	a0,0
}
     2e2:	6129                	addi	sp,sp,192
     2e4:	8082                	ret
  for (unsigned i = 0; i < history->count; ++i)
     2e6:	86c18793          	addi	a5,gp,-1940 # 100005e0 <search>
     2ea:	4d87a683          	lw	a3,1240(a5)
     2ee:	c29d                	beqz	a3,314 <push_frame+0x162>
     2f0:	02878793          	addi	a5,a5,40
     2f4:	068e                	slli	a3,a3,0x3
     2f6:	96be                	add	a3,a3,a5
  unsigned matches = 0;
     2f8:	4581                	li	a1,0
    if (history->keys[i] == key)
     2fa:	4398                	lw	a4,0(a5)
     2fc:	00871863          	bne	a4,s0,30c <push_frame+0x15a>
     300:	43d8                	lw	a4,4(a5)
      ++matches;
     302:	41270733          	sub	a4,a4,s2
     306:	00173713          	seqz	a4,a4
     30a:	95ba                	add	a1,a1,a4
  for (unsigned i = 0; i < history->count; ++i)
     30c:	07a1                	addi	a5,a5,8
     30e:	fef696e3          	bne	a3,a5,2fa <push_frame+0x148>
  return matches + chess_history_occurrences(&search.history, key) >= 2;
     312:	962e                	add	a2,a2,a1
      !irreversible && !stack_empty() && is_threefold(key);
     314:	4785                	li	a5,1
     316:	f6c7fde3          	bgeu	a5,a2,290 <push_frame+0xde>
     31a:	bf85                	j	28a <push_frame+0xd8>

0000031c <finish_frame>:

  return 0;
}

static alpha_beta_status finish_frame(int score) {
  move_node *node = movestack.top->mn;
     31c:	100007b7          	lui	a5,0x10000
     320:	58078793          	addi	a5,a5,1408 # 10000580 <movestack>
     324:	43d0                	lw	a2,4(a5)
static alpha_beta_status finish_frame(int score) {
     326:	7155                	addi	sp,sp,-208
     328:	c5a2                	sw	s0,200(sp)
  if (movestack.top->next == NULL) {
     32a:	424c                	lw	a1,4(a2)
static alpha_beta_status finish_frame(int score) {
     32c:	c786                	sw	ra,204(sp)
  move_node *node = movestack.top->mn;
     32e:	4200                	lw	s0,0(a2)
  if (movestack.top->next == NULL) {
     330:	c9b5                	beqz	a1,3a4 <finish_frame+0x88>
  --movestack.stack_size;
     332:	4394                	lw	a3,0(a5)
     334:	c42a                	sw	a0,8(sp)
  free(wrapper);
     336:	8532                	mv	a0,a2
  --movestack.stack_size;
     338:	16fd                	addi	a3,a3,-1
  movestack.top = wrapper->next;
     33a:	c3cc                	sw	a1,4(a5)
  --movestack.stack_size;
     33c:	c394                	sw	a3,0(a5)
  free(wrapper);
     33e:	4cd030ef          	jal	400a <free>
                           SEARCH_INFINITY, node->repetition_key);
    }
    return search.status;
  }

  free(pop_move());
     342:	8522                	mv	a0,s0
     344:	4c7030ef          	jal	400a <free>
  move_node *parent = movestack.top->mn;
     348:	100007b7          	lui	a5,0x10000
     34c:	58078793          	addi	a5,a5,1408 # 10000580 <movestack>
     350:	43dc                	lw	a5,4(a5)
  const int parent_score = -score;
     352:	4722                	lw	a4,8(sp)
  move_node *parent = movestack.top->mn;
     354:	439c                	lw	a5,0(a5)
  const int parent_score = -score;
     356:	40e00533          	neg	a0,a4
  /* The parent's cursor still identifies the move that led to this child. */
  if (!parent->has_move || parent_score > parent->best_score) {
     35a:	0487c703          	lbu	a4,72(a5)
     35e:	ef1d                	bnez	a4,39c <finish_frame+0x80>
    parent->has_move = true;
    parent->best_score = parent_score;
    parent->best_move = (alpha_beta_move){
        .from_rank = (int)(parent->source_square / 8),
     360:	5798                	lw	a4,40(a5)
        .from_file = (int)(parent->source_square % 8),
        .to = parent->cm,
     362:	0227d583          	lhu	a1,34(a5)
     366:	0247c603          	lbu	a2,36(a5)
        .from_rank = (int)(parent->source_square / 8),
     36a:	00375813          	srli	a6,a4,0x3
    parent->has_move = true;
     36e:	4685                	li	a3,1
        .from_file = (int)(parent->source_square % 8),
     370:	8b1d                	andi	a4,a4,7
    parent->best_score = parent_score;
     372:	df88                	sw	a0,56(a5)
    parent->best_move = (alpha_beta_move){
     374:	0307ae23          	sw	a6,60(a5)
     378:	c3b8                	sw	a4,64(a5)
     37a:	04b79223          	sh	a1,68(a5)
     37e:	04c78323          	sb	a2,70(a5)
    parent->has_move = true;
     382:	04d78423          	sb	a3,72(a5)
    };
  }
  if (parent_score > parent->alpha)
     386:	5b98                	lw	a4,48(a5)
     388:	00a74863          	blt	a4,a0,398 <finish_frame+0x7c>
    parent->alpha = parent_score;
  return search.status;
     38c:	86c1a503          	lw	a0,-1940(gp) # 100005e0 <search>
}
     390:	40be                	lw	ra,204(sp)
     392:	442e                	lw	s0,200(sp)
     394:	6169                	addi	sp,sp,208
     396:	8082                	ret
    parent->alpha = parent_score;
     398:	db88                	sw	a0,48(a5)
     39a:	bfcd                	j	38c <finish_frame+0x70>
  if (!parent->has_move || parent_score > parent->best_score) {
     39c:	5f98                	lw	a4,56(a5)
     39e:	fea754e3          	bge	a4,a0,386 <finish_frame+0x6a>
     3a2:	bf7d                	j	360 <finish_frame+0x44>
        .depth = search.iteration_depth,
     3a4:	86c18693          	addi	a3,gp,-1940 # 100005e0 <search>
     3a8:	468c                	lw	a1,8(a3)
    if (search.iteration_depth == search.max_depth || !node->has_move) {
     3aa:	42d8                	lw	a4,4(a3)
    search.result = (alpha_beta_result){
     3ac:	03c42e03          	lw	t3,60(s0)
     3b0:	04042303          	lw	t1,64(s0)
     3b4:	04442883          	lw	a7,68(s0)
     3b8:	ce88                	sw	a0,24(a3)
        .has_move = node->has_move,
     3ba:	04844503          	lbu	a0,72(s0)
    if (search.iteration_depth == search.max_depth || !node->has_move) {
     3be:	8f0d                	sub	a4,a4,a1
    search.has_result = true;
     3c0:	4805                	li	a6,1
    if (search.iteration_depth == search.max_depth || !node->has_move) {
     3c2:	00e03733          	snez	a4,a4
    search.result = (alpha_beta_result){
     3c6:	01c6a623          	sw	t3,12(a3)
     3ca:	0066a823          	sw	t1,16(a3)
     3ce:	0116aa23          	sw	a7,20(a3)
    search.has_result = true;
     3d2:	03068223          	sb	a6,36(a3)
    search.result = (alpha_beta_result){
     3d6:	cecc                	sw	a1,28(a3)
    if (search.iteration_depth == search.max_depth || !node->has_move) {
     3d8:	8f69                	and	a4,a4,a0
    search.result = (alpha_beta_result){
     3da:	02a68023          	sb	a0,32(a3)
    if (search.iteration_depth == search.max_depth || !node->has_move) {
     3de:	e31d                	bnez	a4,404 <finish_frame+0xe8>
  --movestack.stack_size;
     3e0:	4398                	lw	a4,0(a5)
  free(wrapper);
     3e2:	8532                	mv	a0,a2
  movestack.top = wrapper->next;
     3e4:	0007a223          	sw	zero,4(a5)
  --movestack.stack_size;
     3e8:	177d                	addi	a4,a4,-1
     3ea:	c398                	sw	a4,0(a5)
  free(wrapper);
     3ec:	41f030ef          	jal	400a <free>
      free(pop_move());
     3f0:	8522                	mv	a0,s0
     3f2:	419030ef          	jal	400a <free>
}
     3f6:	40be                	lw	ra,204(sp)
     3f8:	442e                	lw	s0,200(sp)
      search.status = ALPHA_BETA_DONE;
     3fa:	4509                	li	a0,2
     3fc:	86a1a623          	sw	a0,-1940(gp) # 100005e0 <search>
}
     400:	6169                	addi	sp,sp,208
     402:	8082                	ret
      *node = initial_node(node->cb, search.iteration_depth, -SEARCH_INFINITY,
     404:	00042883          	lw	a7,0(s0)
     408:	00442803          	lw	a6,4(s0)
     40c:	00842383          	lw	t2,8(s0)
     410:	00c42283          	lw	t0,12(s0)
     414:	01042f83          	lw	t6,16(s0)
     418:	01442f03          	lw	t5,20(s0)
     41c:	01842e83          	lw	t4,24(s0)
     420:	01c42e03          	lw	t3,28(s0)
     424:	02045303          	lhu	t1,32(s0)
      ++search.iteration_depth;
     428:	00158793          	addi	a5,a1,1
     42c:	c3ca                	sw	s2,196(sp)
     42e:	c1ce                	sw	s3,192(sp)
  return (move_node){
     430:	04000613          	li	a2,64
     434:	4581                	li	a1,0
     436:	0108                	addi	a0,sp,128
      ++search.iteration_depth;
     438:	c69c                	sw	a5,8(a3)
     43a:	d63e                	sw	a5,44(sp)
     43c:	de46                	sw	a7,60(sp)
     43e:	d446                	sw	a7,40(sp)
     440:	c0c2                	sw	a6,64(sp)
     442:	d242                	sw	a6,36(sp)
     444:	c29e                	sw	t2,68(sp)
     446:	d01e                	sw	t2,32(sp)
     448:	c496                	sw	t0,72(sp)
     44a:	ce16                	sw	t0,28(sp)
     44c:	c6fe                	sw	t6,76(sp)
     44e:	cc7e                	sw	t6,24(sp)
     450:	c8fa                	sw	t5,80(sp)
     452:	ca7a                	sw	t5,20(sp)
     454:	caf6                	sw	t4,84(sp)
     456:	c876                	sw	t4,16(sp)
     458:	ccf2                	sw	t3,88(sp)
     45a:	c672                	sw	t3,12(sp)
     45c:	04611e23          	sh	t1,92(sp)
     460:	c41a                	sw	t1,8(sp)
      *node = initial_node(node->cb, search.iteration_depth, -SEARCH_INFINITY,
     462:	05042903          	lw	s2,80(s0)
     466:	05442983          	lw	s3,84(s0)
  return (move_node){
     46a:	232040ef          	jal	469c <memset>
     46e:	57b2                	lw	a5,44(sp)
     470:	58a2                	lw	a7,40(sp)
     472:	5812                	lw	a6,36(sp)
     474:	5382                	lw	t2,32(sp)
     476:	42f2                	lw	t0,28(sp)
     478:	4fe2                	lw	t6,24(sp)
     47a:	4f52                	lw	t5,20(sp)
     47c:	4ec2                	lw	t4,16(sp)
     47e:	4e32                	lw	t3,12(sp)
     480:	4322                	lw	t1,8(sp)
     482:	7761                	lui	a4,0xffff8
     484:	0705                	addi	a4,a4,1 # ffff8001 <_stack_top+0xeffe8001>
     486:	6621                	lui	a2,0x8
     488:	167d                	addi	a2,a2,-1 # 7fff <_data_load_start+0x26d7>
     48a:	c93a                	sw	a4,144(sp)
     48c:	cd3a                	sw	a4,152(sp)
     48e:	c73e                	sw	a5,140(sp)
     490:	d0c6                	sw	a7,96(sp)
     492:	d2c2                	sw	a6,100(sp)
     494:	d49e                	sw	t2,104(sp)
     496:	d696                	sw	t0,108(sp)
     498:	d8fe                	sw	t6,112(sp)
     49a:	dafa                	sw	t5,116(sp)
     49c:	dcf6                	sw	t4,120(sp)
     49e:	def2                	sw	t3,124(sp)
     4a0:	08611023          	sh	t1,128(sp)
     4a4:	d94a                	sw	s2,176(sp)
     4a6:	db4e                	sw	s3,180(sp)
     4a8:	cb32                	sw	a2,148(sp)
      *node = initial_node(node->cb, search.iteration_depth, -SEARCH_INFINITY,
     4aa:	109c                	addi	a5,sp,96
     4ac:	86c18693          	addi	a3,gp,-1940 # 100005e0 <search>
     4b0:	4798                	lw	a4,8(a5)
     4b2:	438c                	lw	a1,0(a5)
     4b4:	43d0                	lw	a2,4(a5)
     4b6:	c418                	sw	a4,8(s0)
     4b8:	c00c                	sw	a1,0(s0)
     4ba:	c050                	sw	a2,4(s0)
     4bc:	47d8                	lw	a4,12(a5)
     4be:	07c1                	addi	a5,a5,16
     4c0:	0441                	addi	s0,s0,16
     4c2:	fee42e23          	sw	a4,-4(s0)
     4c6:	0198                	addi	a4,sp,192
     4c8:	fee794e3          	bne	a5,a4,4b0 <finish_frame+0x194>
    return search.status;
     4cc:	4288                	lw	a0,0(a3)
     4ce:	491e                	lw	s2,196(sp)
     4d0:	498e                	lw	s3,192(sp)
     4d2:	bd7d                	j	390 <finish_frame+0x74>

000004d4 <hash_map_clear>:
void hash_map_clear(hash_map *map) {
     4d4:	1141                	addi	sp,sp,-16
     4d6:	c422                	sw	s0,8(sp)
  memset(map->bucket_heads, 0, sizeof map->bucket_heads);
     4d8:	6605                	lui	a2,0x1
void hash_map_clear(hash_map *map) {
     4da:	842a                	mv	s0,a0
  memset(map->bucket_heads, 0, sizeof map->bucket_heads);
     4dc:	6511                	lui	a0,0x4
     4de:	9522                	add	a0,a0,s0
     4e0:	80060613          	addi	a2,a2,-2048 # 800 <start_alpha_beta+0x46>
     4e4:	4581                	li	a1,0
void hash_map_clear(hash_map *map) {
     4e6:	c606                	sw	ra,12(sp)
  memset(map->bucket_heads, 0, sizeof map->bucket_heads);
     4e8:	1b4040ef          	jal	469c <memset>
  map->next_slot = 0u;
     4ec:	6795                	lui	a5,0x5
     4ee:	943e                	add	s0,s0,a5
}
     4f0:	40b2                	lw	ra,12(sp)
  map->next_slot = 0u;
     4f2:	00041023          	sh	zero,0(s0)
  map->full = false;
     4f6:	00040123          	sb	zero,2(s0)
}
     4fa:	4422                	lw	s0,8(sp)
     4fc:	0141                	addi	sp,sp,16
     4fe:	8082                	ret

00000500 <hash_map_get>:
  for (hash_map_slot slot = map->bucket_heads[hash_map_bucket(hash)];
     500:	6709                	lui	a4,0x2
  return (size_t)(hash & (ALPHA_BETA_HASH_MAP_CAPACITY - 1u));
     502:	3ff5f793          	andi	a5,a1,1023
  for (hash_map_slot slot = map->bucket_heads[hash_map_bucket(hash)];
     506:	97ba                	add	a5,a5,a4
     508:	0786                	slli	a5,a5,0x1
     50a:	97aa                	add	a5,a5,a0
     50c:	0007d783          	lhu	a5,0(a5) # 5000 <__swrite+0x40>
       slot != 0u; slot = map->next[slot - 1u]) {
     510:	40070893          	addi	a7,a4,1024 # 2400 <ponder.part.0+0x186>
     514:	e789                	bnez	a5,51e <hash_map_get+0x1e>
     516:	a805                	j	546 <hash_map_get+0x46>
     518:	00075783          	lhu	a5,0(a4)
     51c:	c78d                	beqz	a5,546 <hash_map_get+0x46>
    if (map->entries[slot - 1u].hash == hash)
     51e:	17fd                	addi	a5,a5,-1
       slot != 0u; slot = map->next[slot - 1u]) {
     520:	01178733          	add	a4,a5,a7
    if (map->entries[slot - 1u].hash == hash)
     524:	0792                	slli	a5,a5,0x4
     526:	97aa                	add	a5,a5,a0
     528:	0007a803          	lw	a6,0(a5)
       slot != 0u; slot = map->next[slot - 1u]) {
     52c:	0706                	slli	a4,a4,0x1
     52e:	972a                	add	a4,a4,a0
    if (map->entries[slot - 1u].hash == hash)
     530:	feb814e3          	bne	a6,a1,518 <hash_map_get+0x18>
     534:	0047a803          	lw	a6,4(a5)
     538:	fec810e3          	bne	a6,a2,518 <hash_map_get+0x18>
  if (score != NULL)
     53c:	c299                	beqz	a3,542 <hash_map_get+0x42>
    *score = map->entries[slot - 1u].score;
     53e:	479c                	lw	a5,8(a5)
     540:	c29c                	sw	a5,0(a3)
  return true;
     542:	4505                	li	a0,1
}
     544:	8082                	ret
    return false;
     546:	4501                	li	a0,0
     548:	8082                	ret

0000054a <hash_map_put>:
  return (size_t)(hash & (ALPHA_BETA_HASH_MAP_CAPACITY - 1u));
     54a:	3ff5f313          	andi	t1,a1,1023
     54e:	0306                	slli	t1,t1,0x1
     550:	932a                	add	t1,t1,a0
  for (hash_map_slot slot = map->bucket_heads[hash_map_bucket(hash)];
     552:	6791                	lui	a5,0x4
     554:	979a                	add	a5,a5,t1
     556:	0007df83          	lhu	t6,0(a5) # 4000 <malloc+0x2>
       slot != 0u; slot = map->next[slot - 1u]) {
     55a:	020f8b63          	beqz	t6,590 <hash_map_put+0x46>
     55e:	6889                	lui	a7,0x2
     560:	40088893          	addi	a7,a7,1024 # 2400 <ponder.part.0+0x186>
  for (hash_map_slot slot = map->bucket_heads[hash_map_bucket(hash)];
     564:	87fe                	mv	a5,t6
     566:	a021                	j	56e <hash_map_put+0x24>
       slot != 0u; slot = map->next[slot - 1u]) {
     568:	00075783          	lhu	a5,0(a4)
     56c:	c395                	beqz	a5,590 <hash_map_put+0x46>
    if (map->entries[slot - 1u].hash == hash)
     56e:	17fd                	addi	a5,a5,-1
       slot != 0u; slot = map->next[slot - 1u]) {
     570:	01178733          	add	a4,a5,a7
    if (map->entries[slot - 1u].hash == hash)
     574:	0792                	slli	a5,a5,0x4
     576:	97aa                	add	a5,a5,a0
     578:	0007a803          	lw	a6,0(a5)
       slot != 0u; slot = map->next[slot - 1u]) {
     57c:	0706                	slli	a4,a4,0x1
     57e:	972a                	add	a4,a4,a0
    if (map->entries[slot - 1u].hash == hash)
     580:	feb814e3          	bne	a6,a1,568 <hash_map_put+0x1e>
     584:	0047a803          	lw	a6,4(a5)
     588:	fec810e3          	bne	a6,a2,568 <hash_map_put+0x1e>
    map->entries[existing - 1u].score = score;
     58c:	c794                	sw	a3,8(a5)
}
     58e:	8082                	ret
  const size_t index = map->next_slot;
     590:	6795                	lui	a5,0x5
     592:	97aa                	add	a5,a5,a0
     594:	0007d883          	lhu	a7,0(a5) # 5000 <__swrite+0x40>
  if (map->full) {
     598:	0027cf03          	lbu	t5,2(a5)
  const hash_map_slot slot = (hash_map_slot)(index + 1u);
     59c:	00188e13          	addi	t3,a7,1
     5a0:	0e42                	slli	t3,t3,0x10
     5a2:	010e5e13          	srli	t3,t3,0x10
  if (map->full) {
     5a6:	00489e93          	slli	t4,a7,0x4
     5aa:	040f0d63          	beqz	t5,604 <hash_map_put+0xba>
    const size_t old_bucket = hash_map_bucket(map->entries[index].hash);
     5ae:	01d507b3          	add	a5,a0,t4
  return (size_t)(hash & (ALPHA_BETA_HASH_MAP_CAPACITY - 1u));
     5b2:	439c                	lw	a5,0(a5)
    hash_map_slot *link = &map->bucket_heads[old_bucket];
     5b4:	6709                	lui	a4,0x2
  return (size_t)(hash & (ALPHA_BETA_HASH_MAP_CAPACITY - 1u));
     5b6:	3ff7f793          	andi	a5,a5,1023
    hash_map_slot *link = &map->bucket_heads[old_bucket];
     5ba:	97ba                	add	a5,a5,a4
     5bc:	0786                	slli	a5,a5,0x1
     5be:	97aa                	add	a5,a5,a0
     5c0:	0007d703          	lhu	a4,0(a5)
    while (*link != slot)
     5c4:	02ee0263          	beq	t3,a4,5e8 <hash_map_put+0x9e>
      link = &map->next[*link - 1u];
     5c8:	6f89                	lui	t6,0x2
     5ca:	3fff8f93          	addi	t6,t6,1023 # 23ff <ponder.part.0+0x185>
     5ce:	01f707b3          	add	a5,a4,t6
     5d2:	0786                	slli	a5,a5,0x1
     5d4:	97aa                	add	a5,a5,a0
     5d6:	883a                	mv	a6,a4
     5d8:	0007d703          	lhu	a4,0(a5)
    while (*link != slot)
     5dc:	feee19e3          	bne	t3,a4,5ce <hash_map_put+0x84>
      link = &map->next[*link - 1u];
     5e0:	01f807b3          	add	a5,a6,t6
     5e4:	0786                	slli	a5,a5,0x1
     5e6:	97aa                	add	a5,a5,a0
    *link = map->next[index];
     5e8:	6709                	lui	a4,0x2
     5ea:	40070713          	addi	a4,a4,1024 # 2400 <ponder.part.0+0x186>
     5ee:	9746                	add	a4,a4,a7
     5f0:	0706                	slli	a4,a4,0x1
     5f2:	972a                	add	a4,a4,a0
     5f4:	00075803          	lhu	a6,0(a4)
  map->next[index] = *head;
     5f8:	6711                	lui	a4,0x4
     5fa:	971a                	add	a4,a4,t1
    *link = map->next[index];
     5fc:	01079023          	sh	a6,0(a5)
  map->next[index] = *head;
     600:	00075f83          	lhu	t6,0(a4) # 4000 <malloc+0x2>
     604:	6789                	lui	a5,0x2
     606:	40078793          	addi	a5,a5,1024 # 2400 <ponder.part.0+0x186>
     60a:	98be                	add	a7,a7,a5
     60c:	0886                	slli	a7,a7,0x1
     60e:	01d507b3          	add	a5,a0,t4
  map->entries[index] = (hash_map_entry){.hash = hash, .score = score};
     612:	c794                	sw	a3,8(a5)
     614:	c38c                	sw	a1,0(a5)
     616:	c3d0                	sw	a2,4(a5)
  map->next[index] = *head;
     618:	98aa                	add	a7,a7,a0
  *head = slot;
     61a:	6711                	lui	a4,0x4
  map->next_slot = (hash_map_slot)(slot & (ALPHA_BETA_HASH_MAP_CAPACITY - 1u));
     61c:	3ffe7793          	andi	a5,t3,1023
  map->next[index] = *head;
     620:	01f89023          	sh	t6,0(a7)
  *head = slot;
     624:	933a                	add	t1,t1,a4
  map->full = map->full || map->next_slot == 0u;
     626:	0017b693          	seqz	a3,a5
  map->next_slot = (hash_map_slot)(slot & (ALPHA_BETA_HASH_MAP_CAPACITY - 1u));
     62a:	6715                	lui	a4,0x5
  *head = slot;
     62c:	01c31023          	sh	t3,0(t1)
  map->next_slot = (hash_map_slot)(slot & (ALPHA_BETA_HASH_MAP_CAPACITY - 1u));
     630:	953a                	add	a0,a0,a4
  map->full = map->full || map->next_slot == 0u;
     632:	00df6f33          	or	t5,t5,a3
     636:	01e50123          	sb	t5,2(a0) # 4002 <malloc+0x4>
  map->next_slot = (hash_map_slot)(slot & (ALPHA_BETA_HASH_MAP_CAPACITY - 1u));
     63a:	00f51023          	sh	a5,0(a0)
  map->full = map->full || map->next_slot == 0u;
     63e:	8082                	ret

00000640 <push_move>:
  if (new_move == NULL) {
     640:	c90d                	beqz	a0,672 <push_move+0x32>
bool push_move(move_node *new_move) {
     642:	1101                	addi	sp,sp,-32
     644:	c62a                	sw	a0,12(sp)
  move_node_stack_wrapper *wrapper = malloc(sizeof *wrapper);
     646:	4521                	li	a0,8
bool push_move(move_node *new_move) {
     648:	ce06                	sw	ra,28(sp)
  move_node_stack_wrapper *wrapper = malloc(sizeof *wrapper);
     64a:	1b5030ef          	jal	3ffe <malloc>
     64e:	872a                	mv	a4,a0
  if (wrapper == NULL) {
     650:	c11d                	beqz	a0,676 <push_move+0x36>
  wrapper->mn = new_move;
     652:	47b2                	lw	a5,12(sp)
}
     654:	40f2                	lw	ra,28(sp)
  wrapper->mn = new_move;
     656:	c11c                	sw	a5,0(a0)
  wrapper->next = movestack.top;
     658:	100007b7          	lui	a5,0x10000
     65c:	58078793          	addi	a5,a5,1408 # 10000580 <movestack>
  ++movestack.stack_size;
     660:	4394                	lw	a3,0(a5)
  wrapper->next = movestack.top;
     662:	43d0                	lw	a2,4(a5)
  return true;
     664:	4505                	li	a0,1
  ++movestack.stack_size;
     666:	96aa                	add	a3,a3,a0
     668:	c394                	sw	a3,0(a5)
  wrapper->next = movestack.top;
     66a:	c350                	sw	a2,4(a4)
  movestack.top = wrapper;
     66c:	c3d8                	sw	a4,4(a5)
}
     66e:	6105                	addi	sp,sp,32
     670:	8082                	ret
    return false;
     672:	4501                	li	a0,0
}
     674:	8082                	ret
     676:	40f2                	lw	ra,28(sp)
    return false;
     678:	4501                	li	a0,0
}
     67a:	6105                	addi	sp,sp,32
     67c:	8082                	ret

0000067e <pop_move>:
  move_node_stack_wrapper *wrapper = movestack.top;
     67e:	100007b7          	lui	a5,0x10000
     682:	58078793          	addi	a5,a5,1408 # 10000580 <movestack>
     686:	43c8                	lw	a0,4(a5)
  if (wrapper == NULL) {
     688:	c10d                	beqz	a0,6aa <pop_move+0x2c>
  --movestack.stack_size;
     68a:	4398                	lw	a4,0(a5)
  move_node *node = wrapper->mn;
     68c:	4114                	lw	a3,0(a0)
  movestack.top = wrapper->next;
     68e:	4150                	lw	a2,4(a0)
move_node *pop_move(void) {
     690:	1101                	addi	sp,sp,-32
     692:	ce06                	sw	ra,28(sp)
  --movestack.stack_size;
     694:	177d                	addi	a4,a4,-1 # 4fff <__swrite+0x3f>
  move_node *node = wrapper->mn;
     696:	c636                	sw	a3,12(sp)
  --movestack.stack_size;
     698:	c398                	sw	a4,0(a5)
  movestack.top = wrapper->next;
     69a:	c3d0                	sw	a2,4(a5)
  free(wrapper);
     69c:	16f030ef          	jal	400a <free>
     6a0:	46b2                	lw	a3,12(sp)
}
     6a2:	40f2                	lw	ra,28(sp)
     6a4:	8536                	mv	a0,a3
     6a6:	6105                	addi	sp,sp,32
     6a8:	8082                	ret
     6aa:	4681                	li	a3,0
     6ac:	8536                	mv	a0,a3
     6ae:	8082                	ret

000006b0 <stack_empty>:
bool stack_empty(void) { return movestack.top == NULL; }
     6b0:	8101a503          	lw	a0,-2032(gp) # 10000584 <movestack+0x4>
     6b4:	00153513          	seqz	a0,a0
     6b8:	8082                	ret

000006ba <chess_history_record>:
                          const struct chessboard *after) {
     6ba:	1101                	addi	sp,sp,-32
     6bc:	87b2                	mv	a5,a2
     6be:	ca26                	sw	s1,20(sp)
     6c0:	882e                	mv	a6,a1
     6c2:	84ae                	mv	s1,a1
     6c4:	8736                	mv	a4,a3
  if (chessboard_move_is_irreversible(before, move.from_rank, move.from_file,
     6c6:	4250                	lw	a2,4(a2)
     6c8:	4794                	lw	a3,8(a5)
     6ca:	438c                	lw	a1,0(a5)
                          const struct chessboard *after) {
     6cc:	cc22                	sw	s0,24(sp)
     6ce:	842a                	mv	s0,a0
  if (chessboard_move_is_irreversible(before, move.from_rank, move.from_file,
     6d0:	8542                	mv	a0,a6
                          const struct chessboard *after) {
     6d2:	ce06                	sw	ra,28(sp)
  if (chessboard_move_is_irreversible(before, move.from_rank, move.from_file,
     6d4:	6d5000ef          	jal	15a8 <chessboard_move_is_irreversible>
     6d8:	c911                	beqz	a0,6ec <chess_history_record+0x32>
    history->count = 0;
     6da:	4a042823          	sw	zero,1200(s0)
    history->next = 0;
     6de:	4a042a23          	sw	zero,1204(s0)
}
     6e2:	40f2                	lw	ra,28(sp)
     6e4:	4462                	lw	s0,24(sp)
     6e6:	44d2                	lw	s1,20(sp)
     6e8:	6105                	addi	sp,sp,32
     6ea:	8082                	ret
  history->keys[history->next] = chessboard_repetition_key(before);
     6ec:	4b442703          	lw	a4,1204(s0)
     6f0:	8526                	mv	a0,s1
     6f2:	c63a                	sw	a4,12(sp)
     6f4:	7f9000ef          	jal	16ec <chessboard_repetition_key>
     6f8:	4732                	lw	a4,12(sp)
  if (++history->next == CHESS_HISTORY_CAPACITY)
     6fa:	4b442783          	lw	a5,1204(s0)
  if (history->count < CHESS_HISTORY_CAPACITY)
     6fe:	4b042603          	lw	a2,1200(s0)
  history->keys[history->next] = chessboard_repetition_key(before);
     702:	070e                	slli	a4,a4,0x3
     704:	00e406b3          	add	a3,s0,a4
    history->next = 0;
     708:	f6b78713          	addi	a4,a5,-149
     70c:	00e03733          	snez	a4,a4
     710:	40e00733          	neg	a4,a4
  if (++history->next == CHESS_HISTORY_CAPACITY)
     714:	0785                	addi	a5,a5,1
    history->next = 0;
     716:	8ff9                	and	a5,a5,a4
  history->keys[history->next] = chessboard_repetition_key(before);
     718:	c288                	sw	a0,0(a3)
     71a:	c2cc                	sw	a1,4(a3)
  if (++history->next == CHESS_HISTORY_CAPACITY)
     71c:	4af42a23          	sw	a5,1204(s0)
  if (history->count < CHESS_HISTORY_CAPACITY)
     720:	09500793          	li	a5,149
     724:	fac7efe3          	bltu	a5,a2,6e2 <chess_history_record+0x28>
    ++history->count;
     728:	0605                	addi	a2,a2,1
}
     72a:	40f2                	lw	ra,28(sp)
    ++history->count;
     72c:	4ac42823          	sw	a2,1200(s0)
}
     730:	4462                	lw	s0,24(sp)
     732:	44d2                	lw	s1,20(sp)
     734:	6105                	addi	sp,sp,32
     736:	8082                	ret

00000738 <chess_history_occurrences>:
unsigned chess_history_occurrences(const chess_history *history, uint64_t key) {
     738:	87aa                	mv	a5,a0
  for (unsigned i = 0; i < history->count; ++i)
     73a:	4b052503          	lw	a0,1200(a0)
     73e:	c105                	beqz	a0,75e <chess_history_occurrences+0x26>
     740:	050e                	slli	a0,a0,0x3
     742:	00a786b3          	add	a3,a5,a0
  unsigned matches = 0;
     746:	4501                	li	a0,0
    if (history->keys[i] == key)
     748:	4398                	lw	a4,0(a5)
     74a:	00b71763          	bne	a4,a1,758 <chess_history_occurrences+0x20>
     74e:	43d8                	lw	a4,4(a5)
      ++matches;
     750:	8f11                	sub	a4,a4,a2
     752:	00173713          	seqz	a4,a4
     756:	953a                	add	a0,a0,a4
  for (unsigned i = 0; i < history->count; ++i)
     758:	07a1                	addi	a5,a5,8
     75a:	fed797e3          	bne	a5,a3,748 <chess_history_occurrences+0x10>
}
     75e:	8082                	ret

00000760 <cancel_alpha_beta>:
void cancel_alpha_beta(void) {
     760:	1141                	addi	sp,sp,-16
     762:	c04a                	sw	s2,0(sp)
  if (search.status == ALPHA_BETA_RUNNING) {
     764:	86c1a703          	lw	a4,-1940(gp) # 100005e0 <search>
void cancel_alpha_beta(void) {
     768:	c606                	sw	ra,12(sp)
  if (search.status == ALPHA_BETA_RUNNING) {
     76a:	4785                	li	a5,1
     76c:	00f70863          	beq	a4,a5,77c <cancel_alpha_beta+0x1c>
}
     770:	40b2                	lw	ra,12(sp)
  search.status = ALPHA_BETA_IDLE;
     772:	8601a623          	sw	zero,-1940(gp) # 100005e0 <search>
}
     776:	4902                	lw	s2,0(sp)
     778:	0141                	addi	sp,sp,16
     77a:	8082                	ret
     77c:	c422                	sw	s0,8(sp)
bool stack_empty(void) { return movestack.top == NULL; }
     77e:	10000437          	lui	s0,0x10000
     782:	58040413          	addi	s0,s0,1408 # 10000580 <movestack>
     786:	4048                	lw	a0,4(s0)
    while (!stack_empty())
     788:	c51d                	beqz	a0,7b6 <cancel_alpha_beta+0x56>
     78a:	c226                	sw	s1,4(sp)
  --movestack.stack_size;
     78c:	401c                	lw	a5,0(s0)
  movestack.top = wrapper->next;
     78e:	4158                	lw	a4,4(a0)
  move_node *node = wrapper->mn;
     790:	4104                	lw	s1,0(a0)
  --movestack.stack_size;
     792:	17fd                	addi	a5,a5,-1
     794:	c01c                	sw	a5,0(s0)
  movestack.top = wrapper->next;
     796:	c058                	sw	a4,4(s0)
  free(wrapper);
     798:	073030ef          	jal	400a <free>
      free(pop_move());
     79c:	8526                	mv	a0,s1
     79e:	06d030ef          	jal	400a <free>
bool stack_empty(void) { return movestack.top == NULL; }
     7a2:	4048                	lw	a0,4(s0)
    while (!stack_empty())
     7a4:	f565                	bnez	a0,78c <cancel_alpha_beta+0x2c>
     7a6:	4422                	lw	s0,8(sp)
}
     7a8:	40b2                	lw	ra,12(sp)
  search.status = ALPHA_BETA_IDLE;
     7aa:	8601a623          	sw	zero,-1940(gp) # 100005e0 <search>
     7ae:	4492                	lw	s1,4(sp)
}
     7b0:	4902                	lw	s2,0(sp)
     7b2:	0141                	addi	sp,sp,16
     7b4:	8082                	ret
     7b6:	4422                	lw	s0,8(sp)
     7b8:	bf65                	j	770 <cancel_alpha_beta+0x10>

000007ba <start_alpha_beta>:
bool start_alpha_beta(struct chessboard cb, int max_depth) {
     7ba:	7159                	addi	sp,sp,-112
     7bc:	d4a2                	sw	s0,104(sp)
     7be:	02200613          	li	a2,34
     7c2:	842e                	mv	s0,a1
     7c4:	85aa                	mv	a1,a0
     7c6:	1868                	addi	a0,sp,60
     7c8:	d686                	sw	ra,108(sp)
     7ca:	058040ef          	jal	4822 <memcpy>
  if (max_depth < 0)
     7ce:	00044663          	bltz	s0,7da <start_alpha_beta+0x20>
  cancel_alpha_beta();
     7d2:	3779                	jal	760 <cancel_alpha_beta>
  if (!stack_empty())
     7d4:	8101a783          	lw	a5,-2032(gp) # 10000584 <movestack+0x4>
     7d8:	c791                	beqz	a5,7e4 <start_alpha_beta+0x2a>
    return false;
     7da:	4501                	li	a0,0
}
     7dc:	50b6                	lw	ra,108(sp)
     7de:	5426                	lw	s0,104(sp)
     7e0:	6165                	addi	sp,sp,112
     7e2:	8082                	ret
  if (!push_frame(cb, search.iteration_depth, -SEARCH_INFINITY, SEARCH_INFINITY,
     7e4:	56f2                	lw	a3,60(sp)
     7e6:	4796                	lw	a5,68(sp)
     7e8:	4706                	lw	a4,64(sp)
     7ea:	c036                	sw	a3,0(sp)
     7ec:	c43e                	sw	a5,8(sp)
     7ee:	46a6                	lw	a3,72(sp)
     7f0:	47c6                	lw	a5,80(sp)
     7f2:	c23a                	sw	a4,4(sp)
     7f4:	4736                	lw	a4,76(sp)
     7f6:	c636                	sw	a3,12(sp)
     7f8:	ca3e                	sw	a5,20(sp)
     7fa:	46d6                	lw	a3,84(sp)
     7fc:	05c15783          	lhu	a5,92(sp)
     800:	c83a                	sw	a4,16(sp)
     802:	4766                	lw	a4,88(sp)
     804:	cc36                	sw	a3,24(sp)
     806:	02f11023          	sh	a5,32(sp)
     80a:	66a1                	lui	a3,0x8
     80c:	7661                	lui	a2,0xffff8
     80e:	ce3a                	sw	a4,28(sp)
  search.has_result = false;
     810:	86c18793          	addi	a5,gp,-1940 # 100005e0 <search>
  search.iteration_depth = max_depth == 0 ? 0 : 1;
     814:	008035b3          	snez	a1,s0
  if (!push_frame(cb, search.iteration_depth, -SEARCH_INFINITY, SEARCH_INFINITY,
     818:	16fd                	addi	a3,a3,-1 # 7fff <_data_load_start+0x26d7>
     81a:	0605                	addi	a2,a2,1 # ffff8001 <_stack_top+0xeffe8001>
     81c:	4701                	li	a4,0
     81e:	850a                	mv	a0,sp
  search.max_depth = max_depth;
     820:	c3c0                	sw	s0,4(a5)
  search.iteration_depth = max_depth == 0 ? 0 : 1;
     822:	c78c                	sw	a1,8(a5)
  search.has_result = false;
     824:	02078223          	sb	zero,36(a5)
    search.history.count = 0;
     828:	4c07ac23          	sw	zero,1240(a5)
  if (!push_frame(cb, search.iteration_depth, -SEARCH_INFINITY, SEARCH_INFINITY,
     82c:	3259                	jal	1b2 <push_frame>
     82e:	86c18793          	addi	a5,gp,-1940 # 100005e0 <search>
     832:	c519                	beqz	a0,840 <start_alpha_beta+0x86>
}
     834:	50b6                	lw	ra,108(sp)
     836:	5426                	lw	s0,104(sp)
  search.status = ALPHA_BETA_RUNNING;
     838:	4705                	li	a4,1
     83a:	c398                	sw	a4,0(a5)
}
     83c:	6165                	addi	sp,sp,112
     83e:	8082                	ret
    search.status = ALPHA_BETA_ERROR;
     840:	470d                	li	a4,3
     842:	c398                	sw	a4,0(a5)
    return false;
     844:	bf61                	j	7dc <start_alpha_beta+0x22>

00000846 <start_alpha_beta_with_history>:
  if (max_depth < 0)
     846:	0605c463          	bltz	a1,8ae <start_alpha_beta_with_history+0x68>
                                   const chess_history *history) {
     84a:	715d                	addi	sp,sp,-80
     84c:	c4a2                	sw	s0,72(sp)
     84e:	c2a6                	sw	s1,68(sp)
     850:	c0ca                	sw	s2,64(sp)
     852:	84aa                	mv	s1,a0
     854:	c686                	sw	ra,76(sp)
     856:	8932                	mv	s2,a2
     858:	842e                	mv	s0,a1
  cancel_alpha_beta();
     85a:	3719                	jal	760 <cancel_alpha_beta>
  if (!stack_empty())
     85c:	8101a783          	lw	a5,-2032(gp) # 10000584 <movestack+0x4>
    return false;
     860:	4501                	li	a0,0
  if (!stack_empty())
     862:	c799                	beqz	a5,870 <start_alpha_beta_with_history+0x2a>
}
     864:	40b6                	lw	ra,76(sp)
     866:	4426                	lw	s0,72(sp)
     868:	4496                	lw	s1,68(sp)
     86a:	4906                	lw	s2,64(sp)
     86c:	6161                	addi	sp,sp,80
     86e:	8082                	ret
  search.has_result = false;
     870:	86c18793          	addi	a5,gp,-1940 # 100005e0 <search>
     874:	02078223          	sb	zero,36(a5)
  if (history)
     878:	864a                	mv	a2,s2
     87a:	02090c63          	beqz	s2,8b2 <start_alpha_beta_with_history+0x6c>
    search.history = *history;
     87e:	4b090693          	addi	a3,s2,1200
     882:	02878713          	addi	a4,a5,40
     886:	460c                	lw	a1,8(a2)
     888:	00062803          	lw	a6,0(a2)
     88c:	4248                	lw	a0,4(a2)
     88e:	c70c                	sw	a1,8(a4)
     890:	01072023          	sw	a6,0(a4)
     894:	c348                	sw	a0,4(a4)
     896:	464c                	lw	a1,12(a2)
     898:	0641                	addi	a2,a2,16
     89a:	0741                	addi	a4,a4,16
     89c:	feb72e23          	sw	a1,-4(a4)
     8a0:	fed613e3          	bne	a2,a3,886 <start_alpha_beta_with_history+0x40>
     8a4:	4214                	lw	a3,0(a2)
     8a6:	c314                	sw	a3,0(a4)
     8a8:	4254                	lw	a3,4(a2)
     8aa:	c354                	sw	a3,4(a4)
     8ac:	a029                	j	8b6 <start_alpha_beta_with_history+0x70>
    return false;
     8ae:	4501                	li	a0,0
}
     8b0:	8082                	ret
    search.history.count = 0;
     8b2:	4c07ac23          	sw	zero,1240(a5)
  search.iteration_depth = max_depth == 0 ? 0 : 1;
     8b6:	00803733          	snez	a4,s0
  if (!push_frame(cb, search.iteration_depth, -SEARCH_INFINITY, SEARCH_INFINITY,
     8ba:	85a6                	mv	a1,s1
     8bc:	02200613          	li	a2,34
     8c0:	0808                	addi	a0,sp,16
  search.iteration_depth = max_depth == 0 ? 0 : 1;
     8c2:	c798                	sw	a4,8(a5)
  search.max_depth = max_depth;
     8c4:	c3c0                	sw	s0,4(a5)
  search.iteration_depth = max_depth == 0 ? 0 : 1;
     8c6:	c63a                	sw	a4,12(sp)
  if (!push_frame(cb, search.iteration_depth, -SEARCH_INFINITY, SEARCH_INFINITY,
     8c8:	75b030ef          	jal	4822 <memcpy>
     8cc:	45b2                	lw	a1,12(sp)
     8ce:	66a1                	lui	a3,0x8
     8d0:	7661                	lui	a2,0xffff8
     8d2:	0808                	addi	a0,sp,16
     8d4:	16fd                	addi	a3,a3,-1 # 7fff <_data_load_start+0x26d7>
     8d6:	0605                	addi	a2,a2,1 # ffff8001 <_stack_top+0xeffe8001>
     8d8:	4701                	li	a4,0
     8da:	38e1                	jal	1b2 <push_frame>
     8dc:	86c18793          	addi	a5,gp,-1940 # 100005e0 <search>
     8e0:	c909                	beqz	a0,8f2 <start_alpha_beta_with_history+0xac>
}
     8e2:	40b6                	lw	ra,76(sp)
     8e4:	4426                	lw	s0,72(sp)
  search.status = ALPHA_BETA_RUNNING;
     8e6:	4705                	li	a4,1
     8e8:	c398                	sw	a4,0(a5)
}
     8ea:	4496                	lw	s1,68(sp)
     8ec:	4906                	lw	s2,64(sp)
     8ee:	6161                	addi	sp,sp,80
     8f0:	8082                	ret
    search.status = ALPHA_BETA_ERROR;
     8f2:	470d                	li	a4,3
     8f4:	c398                	sw	a4,0(a5)
    return false;
     8f6:	b7bd                	j	864 <start_alpha_beta_with_history+0x1e>

000008f8 <get_alpha_beta_result>:
  if (!search.has_result || result == NULL)
     8f8:	86c18793          	addi	a5,gp,-1940 # 100005e0 <search>
     8fc:	0247c603          	lbu	a2,36(a5)
     900:	00153693          	seqz	a3,a0
bool get_alpha_beta_result(alpha_beta_result *result) {
     904:	872a                	mv	a4,a0
  if (!search.has_result || result == NULL)
     906:	00164613          	xori	a2,a2,1
     90a:	8ed1                	or	a3,a3,a2
     90c:	e28d                	bnez	a3,92e <get_alpha_beta_result+0x36>
  *result = search.result;
     90e:	4b88                	lw	a0,16(a5)
     910:	00c7a803          	lw	a6,12(a5)
     914:	4bcc                	lw	a1,20(a5)
     916:	4f90                	lw	a2,24(a5)
     918:	4fd4                	lw	a3,28(a5)
     91a:	c348                	sw	a0,4(a4)
     91c:	01072023          	sw	a6,0(a4)
     920:	c70c                	sw	a1,8(a4)
     922:	c750                	sw	a2,12(a4)
     924:	cb14                	sw	a3,16(a4)
     926:	539c                	lw	a5,32(a5)
  return true;
     928:	4505                	li	a0,1
  *result = search.result;
     92a:	cb5c                	sw	a5,20(a4)
  return true;
     92c:	8082                	ret
    return false;
     92e:	4501                	li	a0,0
}
     930:	8082                	ret

00000932 <run_next_step>:

alpha_beta_status run_next_step(void) {
     932:	7119                	addi	sp,sp,-128
     934:	daa6                	sw	s1,116(sp)
  if (search.status != ALPHA_BETA_RUNNING)
     936:	86c18493          	addi	s1,gp,-1940 # 100005e0 <search>
     93a:	4088                	lw	a0,0(s1)
alpha_beta_status run_next_step(void) {
     93c:	de86                	sw	ra,124(sp)
  if (search.status != ALPHA_BETA_RUNNING)
     93e:	4785                	li	a5,1
     940:	10f51763          	bne	a0,a5,a4e <run_next_step+0x11c>
    return search.status;

  move_node *node = movestack.top->mn;
     944:	8101a783          	lw	a5,-2032(gp) # 10000584 <movestack+0x4>
     948:	dca2                	sw	s0,120(sp)
     94a:	4380                	lw	s0,0(a5)
  if (node->repeated_threefold) {
     94c:	05944783          	lbu	a5,89(s0)
     950:	10079363          	bnez	a5,a56 <run_next_step+0x124>
    /* Score the draw one centipawn below equality from the root side's view. */
    const int ply = search.iteration_depth - node->depth;
    return finish_frame((ply & 1) ? -REPETITION_SCORE : REPETITION_SCORE);
  }
  if (node->alpha >= node->beta)
     954:	5818                	lw	a4,48(s0)
     956:	585c                	lw	a5,52(s0)
     958:	14f75663          	bge	a4,a5,aa4 <run_next_step+0x172>
  while (node->source_square < 64) {
     95c:	5408                	lw	a0,40(s0)
     95e:	d8ca                	sw	s2,112(sp)
     960:	03f00913          	li	s2,63
     964:	10a96463          	bltu	s2,a0,a6c <run_next_step+0x13a>
    node->cm = get_new_move(&node->cb, rank, file, node->cm.rank, node->cm.file,
     968:	02240683          	lb	a3,34(s0)
     96c:	02340703          	lb	a4,35(s0)
     970:	02444783          	lbu	a5,36(s0)
     974:	00757613          	andi	a2,a0,7
     978:	00355593          	srli	a1,a0,0x3
     97c:	a02d                	j	9a6 <run_next_step+0x74>
    ++node->source_square;
     97e:	5408                	lw	a0,40(s0)
    node->cm =
     980:	02040223          	sb	zero,36(s0)
     984:	4781                	li	a5,0
    ++node->source_square;
     986:	0505                	addi	a0,a0,1
        (struct chess_move){(int8_t)(node->source_square / 8),
     988:	00355593          	srli	a1,a0,0x3
     98c:	01859693          	slli	a3,a1,0x18
                            (int8_t)(node->source_square % 8), CHESS_EMPTY};
     990:	00757613          	andi	a2,a0,7
        (struct chess_move){(int8_t)(node->source_square / 8),
     994:	86e1                	srai	a3,a3,0x18
    ++node->source_square;
     996:	d408                	sw	a0,40(s0)
    node->cm =
     998:	02d40123          	sb	a3,34(s0)
     99c:	02c401a3          	sb	a2,35(s0)
                            (int8_t)(node->source_square % 8), CHESS_EMPTY};
     9a0:	8732                	mv	a4,a2
  while (node->source_square < 64) {
     9a2:	0ca96563          	bltu	s2,a0,a6c <run_next_step+0x13a>
    node->cm = get_new_move(&node->cb, rank, file, node->cm.rank, node->cm.file,
     9a6:	8522                	mv	a0,s0
     9a8:	24f1                	jal	c74 <get_new_move>
    if (node->cm.rank >= 0)
     9aa:	01851793          	slli	a5,a0,0x18
    node->cm = get_new_move(&node->cb, rank, file, node->cm.rank, node->cm.file,
     9ae:	00855693          	srli	a3,a0,0x8
     9b2:	01055713          	srli	a4,a0,0x10
    if (node->cm.rank >= 0)
     9b6:	87e1                	srai	a5,a5,0x18
    node->cm = get_new_move(&node->cb, rank, file, node->cm.rank, node->cm.file,
     9b8:	02a40123          	sb	a0,34(s0)
     9bc:	02d401a3          	sb	a3,35(s0)
     9c0:	02e40223          	sb	a4,36(s0)
    if (node->cm.rank >= 0)
     9c4:	fa07cde3          	bltz	a5,97e <run_next_step+0x4c>
    const int ply = search.iteration_depth - node->depth;
    return finish_frame(-MATE_SCORE +
                        (ply < MAX_MATE_PLY ? ply : MAX_MATE_PLY));
  }

  const int from_rank = (int)(node->source_square / 8);
     9c8:	5410                	lw	a2,40(s0)
  const int from_file = (int)(node->source_square % 8);
  struct chessboard child;
  if (!chessboard_try_generated_move(&node->cb, from_rank, from_file, node->cm,
     9ca:	02444783          	lbu	a5,36(s0)
     9ce:	02245683          	lhu	a3,34(s0)
  const int from_file = (int)(node->source_square % 8);
     9d2:	00767913          	andi	s2,a2,7
  if (!chessboard_try_generated_move(&node->cb, from_rank, from_file, node->cm,
     9d6:	07c2                	slli	a5,a5,0x10
  const int from_rank = (int)(node->source_square / 8);
     9d8:	00365593          	srli	a1,a2,0x3
  if (!chessboard_try_generated_move(&node->cb, from_rank, from_file, node->cm,
     9dc:	8edd                	or	a3,a3,a5
     9de:	864a                	mv	a2,s2
     9e0:	00f8                	addi	a4,sp,76
     9e2:	8522                	mv	a0,s0
     9e4:	c62e                	sw	a1,12(sp)
     9e6:	27c5                	jal	11c6 <chessboard_try_generated_move>
     9e8:	45b2                	lw	a1,12(sp)
     9ea:	cd39                	beqz	a0,a48 <run_next_step+0x116>
                                     &child))
    return search.status;

  if (node->depth == 0)
     9ec:	545c                	lw	a5,44(s0)
     9ee:	cfdd                	beqz	a5,aac <run_next_step+0x17a>
    return finish_frame(get_score(node));

  const bool irreversible = chessboard_move_is_irreversible(
     9f0:	02444783          	lbu	a5,36(s0)
     9f4:	02245683          	lhu	a3,34(s0)
     9f8:	00f8                	addi	a4,sp,76
     9fa:	07c2                	slli	a5,a5,0x10
     9fc:	8edd                	or	a3,a3,a5
     9fe:	864a                	mv	a2,s2
     a00:	8522                	mv	a0,s0
     a02:	3a7000ef          	jal	15a8 <chessboard_move_is_irreversible>
      &node->cb, from_rank, from_file, node->cm, &child);
  if (!push_frame(child, node->depth - 1, -node->beta, -node->alpha,
     a06:	5814                	lw	a3,48(s0)
     a08:	5850                	lw	a2,52(s0)
     a0a:	544c                	lw	a1,44(s0)
     a0c:	42b6                	lw	t0,76(sp)
     a0e:	4fc6                	lw	t6,80(sp)
     a10:	4f56                	lw	t5,84(sp)
     a12:	4ee6                	lw	t4,88(sp)
     a14:	4e76                	lw	t3,92(sp)
     a16:	5306                	lw	t1,96(sp)
     a18:	5896                	lw	a7,100(sp)
     a1a:	5826                	lw	a6,104(sp)
     a1c:	06c15783          	lhu	a5,108(sp)
  const bool irreversible = chessboard_move_is_irreversible(
     a20:	872a                	mv	a4,a0
  if (!push_frame(child, node->depth - 1, -node->beta, -node->alpha,
     a22:	40d006b3          	neg	a3,a3
     a26:	40c00633          	neg	a2,a2
     a2a:	15fd                	addi	a1,a1,-1
     a2c:	0808                	addi	a0,sp,16
     a2e:	c816                	sw	t0,16(sp)
     a30:	ca7e                	sw	t6,20(sp)
     a32:	cc7a                	sw	t5,24(sp)
     a34:	ce76                	sw	t4,28(sp)
     a36:	d072                	sw	t3,32(sp)
     a38:	d21a                	sw	t1,36(sp)
     a3a:	d446                	sw	a7,40(sp)
     a3c:	d642                	sw	a6,44(sp)
     a3e:	02f11823          	sh	a5,48(sp)
     a42:	f70ff0ef          	jal	1b2 <push_frame>
     a46:	cd5d                	beqz	a0,b04 <run_next_step+0x1d2>
                  irreversible)) {
    cancel_alpha_beta();
    search.status = ALPHA_BETA_ERROR;
  }
  return search.status;
     a48:	4088                	lw	a0,0(s1)
     a4a:	5466                	lw	s0,120(sp)
     a4c:	5946                	lw	s2,112(sp)
}
     a4e:	50f6                	lw	ra,124(sp)
     a50:	54d6                	lw	s1,116(sp)
     a52:	6109                	addi	sp,sp,128
     a54:	8082                	ret
    const int ply = search.iteration_depth - node->depth;
     a56:	4488                	lw	a0,8(s1)
     a58:	545c                	lw	a5,44(s0)
     a5a:	8d1d                	sub	a0,a0,a5
    return finish_frame((ply & 1) ? -REPETITION_SCORE : REPETITION_SCORE);
     a5c:	8905                	andi	a0,a0,1
     a5e:	e111                	bnez	a0,a62 <run_next_step+0x130>
     a60:	557d                	li	a0,-1
    return finish_frame(node->best_score);
     a62:	5466                	lw	s0,120(sp)
}
     a64:	50f6                	lw	ra,124(sp)
     a66:	54d6                	lw	s1,116(sp)
     a68:	6109                	addi	sp,sp,128
    return finish_frame(-MATE_SCORE +
     a6a:	b84d                	j	31c <finish_frame>
    if (node->has_move)
     a6c:	04844783          	lbu	a5,72(s0)
     a70:	ef85                	bnez	a5,aa8 <run_next_step+0x176>
        (node->cb.flags & CHESS_BLACK_TO_MOVE) ? CHESS_BLACK : CHESS_WHITE;
     a72:	02044583          	lbu	a1,32(s0)
    if (!chessboard_in_check(&node->cb, color))
     a76:	8522                	mv	a0,s0
        (node->cb.flags & CHESS_BLACK_TO_MOVE) ? CHESS_BLACK : CHESS_WHITE;
     a78:	8185                	srli	a1,a1,0x1
    if (!chessboard_in_check(&node->cb, color))
     a7a:	89a1                	andi	a1,a1,8
     a7c:	2721                	jal	1184 <chessboard_in_check>
     a7e:	cd09                	beqz	a0,a98 <run_next_step+0x166>
    const int ply = search.iteration_depth - node->depth;
     a80:	449c                	lw	a5,8(s1)
     a82:	5454                	lw	a3,44(s0)
                        (ply < MAX_MATE_PLY ? ply : MAX_MATE_PLY));
     a84:	3e800713          	li	a4,1000
    const int ply = search.iteration_depth - node->depth;
     a88:	8f95                	sub	a5,a5,a3
                        (ply < MAX_MATE_PLY ? ply : MAX_MATE_PLY));
     a8a:	00f75363          	bge	a4,a5,a90 <run_next_step+0x15e>
     a8e:	87ba                	mv	a5,a4
    return finish_frame(-MATE_SCORE +
     a90:	7565                	lui	a0,0xffff9
     a92:	ad050513          	addi	a0,a0,-1328 # ffff8ad0 <_stack_top+0xeffe8ad0>
     a96:	953e                	add	a0,a0,a5
     a98:	5466                	lw	s0,120(sp)
     a9a:	5946                	lw	s2,112(sp)
}
     a9c:	50f6                	lw	ra,124(sp)
     a9e:	54d6                	lw	s1,116(sp)
     aa0:	6109                	addi	sp,sp,128
    return finish_frame(-MATE_SCORE +
     aa2:	b8ad                	j	31c <finish_frame>
    return finish_frame(node->best_score);
     aa4:	5c08                	lw	a0,56(s0)
     aa6:	bf75                	j	a62 <run_next_step+0x130>
      return finish_frame(node->best_score);
     aa8:	5c08                	lw	a0,56(s0)
     aaa:	b7fd                	j	a98 <run_next_step+0x166>
      cb->ep == 0 ? node->repetition_key : chessboard_hash(cb);
     aac:	02144783          	lbu	a5,33(s0)
     ab0:	efa5                	bnez	a5,b28 <run_next_step+0x1f6>
  const uint64_t hash =
     ab2:	4824                	lw	s1,80(s0)
     ab4:	4870                	lw	a2,84(s0)
  return (size_t)(hash & (ALPHA_BETA_HASH_MAP_CAPACITY - 1u));
     ab6:	3ff4f793          	andi	a5,s1,1023
  for (hash_map_slot slot = map->bucket_heads[hash_map_bucket(hash)];
     aba:	6709                	lui	a4,0x2
     abc:	97ba                	add	a5,a5,a4
     abe:	10001937          	lui	s2,0x10001
     ac2:	0786                	slli	a5,a5,0x1
     ac4:	ac090693          	addi	a3,s2,-1344 # 10000ac0 <hm>
     ac8:	97b6                	add	a5,a5,a3
     aca:	0007d783          	lhu	a5,0(a5)
       slot != 0u; slot = map->next[slot - 1u]) {
     ace:	c3a9                	beqz	a5,b10 <run_next_step+0x1de>
     ad0:	40070513          	addi	a0,a4,1024 # 2400 <ponder.part.0+0x186>
     ad4:	a021                	j	adc <run_next_step+0x1aa>
     ad6:	00075783          	lhu	a5,0(a4)
     ada:	cb9d                	beqz	a5,b10 <run_next_step+0x1de>
    if (map->entries[slot - 1u].hash == hash)
     adc:	17fd                	addi	a5,a5,-1
       slot != 0u; slot = map->next[slot - 1u]) {
     ade:	00a78733          	add	a4,a5,a0
    if (map->entries[slot - 1u].hash == hash)
     ae2:	0792                	slli	a5,a5,0x4
     ae4:	97b6                	add	a5,a5,a3
     ae6:	0007a803          	lw	a6,0(a5)
       slot != 0u; slot = map->next[slot - 1u]) {
     aea:	0706                	slli	a4,a4,0x1
     aec:	9736                	add	a4,a4,a3
    if (map->entries[slot - 1u].hash == hash)
     aee:	fe9814e3          	bne	a6,s1,ad6 <run_next_step+0x1a4>
     af2:	43cc                	lw	a1,4(a5)
     af4:	fec591e3          	bne	a1,a2,ad6 <run_next_step+0x1a4>
    memcpy(&score, &cached_score, sizeof score);
     af8:	4780                	lw	s0,8(a5)
    return finish_frame(get_score(node));
     afa:	8522                	mv	a0,s0
     afc:	3005                	jal	31c <finish_frame>
     afe:	5466                	lw	s0,120(sp)
     b00:	5946                	lw	s2,112(sp)
     b02:	b7b1                	j	a4e <run_next_step+0x11c>
    cancel_alpha_beta();
     b04:	39b1                	jal	760 <cancel_alpha_beta>
    search.status = ALPHA_BETA_ERROR;
     b06:	450d                	li	a0,3
     b08:	5466                	lw	s0,120(sp)
     b0a:	5946                	lw	s2,112(sp)
     b0c:	c088                	sw	a0,0(s1)
     b0e:	b781                	j	a4e <run_next_step+0x11c>
  int32_t score = MINA_get_score(cb);
     b10:	8522                	mv	a0,s0
     b12:	c632                	sw	a2,12(sp)
     b14:	152020ef          	jal	2c66 <MINA_get_score>
  hash_map_put(&hm, hash, cached_score);
     b18:	4632                	lw	a2,12(sp)
  int32_t score = MINA_get_score(cb);
     b1a:	842a                	mv	s0,a0
  hash_map_put(&hm, hash, cached_score);
     b1c:	85a6                	mv	a1,s1
     b1e:	ac090513          	addi	a0,s2,-1344
     b22:	86a2                	mv	a3,s0
     b24:	341d                	jal	54a <hash_map_put>
  return score;
     b26:	bfd1                	j	afa <run_next_step+0x1c8>
      cb->ep == 0 ? node->repetition_key : chessboard_hash(cb);
     b28:	8522                	mv	a0,s0
     b2a:	2dd000ef          	jal	1606 <chessboard_hash>
     b2e:	862e                	mv	a2,a1
     b30:	84aa                	mv	s1,a0
     b32:	b751                	j	ab6 <run_next_step+0x184>

00000b34 <square_attacked>:
  }
}

static bool square_attacked(const struct chessboard *cb, int rank, int file,
                            unsigned attacker) {
  const int pawn_rank = rank + (attacker == CHESS_WHITE ? -1 : 1);
     b34:	00d037b3          	snez	a5,a3
     b38:	0786                	slli	a5,a5,0x1
     b3a:	17fd                	addi	a5,a5,-1
                            unsigned attacker) {
     b3c:	8e2a                	mv	t3,a0
     b3e:	fff60713          	addi	a4,a2,-1
  const int pawn_rank = rank + (attacker == CHESS_WHITE ? -1 : 1);
     b42:	00b78533          	add	a0,a5,a1
  for (int file_offset = -1; file_offset <= 1; file_offset += 2) {
     b46:	00360e93          	addi	t4,a2,3
    const int pawn_file = file + file_offset;
    if (on_board(pawn_rank, pawn_file) &&
     b4a:	431d                	li	t1,7

static inline uint8_t chessboard_get_piece(const struct chessboard *board,
                                           unsigned rank, unsigned file) {
  unsigned byte_index = rank * 4u + file / 2u;
  unsigned shift = (file & 1u) * 4u;
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
     b4c:	00251793          	slli	a5,a0,0x2
  unsigned byte_index = rank * 4u + file / 2u;
     b50:	00175813          	srli	a6,a4,0x1
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
     b54:	97f2                	add	a5,a5,t3
     b56:	97c2                	add	a5,a5,a6
  return (unsigned)rank < 8u && (unsigned)file < 8u;
     b58:	00a768b3          	or	a7,a4,a0
  unsigned shift = (file & 1u) * 4u;
     b5c:	00177813          	andi	a6,a4,1
     b60:	080a                	slli	a6,a6,0x2
  for (int file_offset = -1; file_offset <= 1; file_offset += 2) {
     b62:	0709                	addi	a4,a4,2
        piece_at(cb, pawn_rank, pawn_file) == (CHESS_PAWN | attacker))
     b64:	0016ef13          	ori	t5,a3,1
    if (on_board(pawn_rank, pawn_file) &&
     b68:	01136963          	bltu	t1,a7,b7a <square_attacked+0x46>
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
     b6c:	0007c783          	lbu	a5,0(a5)
     b70:	4107d7b3          	sra	a5,a5,a6
        piece_at(cb, pawn_rank, pawn_file) == (CHESS_PAWN | attacker))
     b74:	8bbd                	andi	a5,a5,15
    if (on_board(pawn_rank, pawn_file) &&
     b76:	0de78563          	beq	a5,t5,c40 <square_attacked+0x10c>
  for (int file_offset = -1; file_offset <= 1; file_offset += 2) {
     b7a:	fdd719e3          	bne	a4,t4,b4c <square_attacked+0x18>
     b7e:	6815                	lui	a6,0x5
     b80:	5a880813          	addi	a6,a6,1448 # 55a8 <knight_steps>
     b84:	01080e93          	addi	t4,a6,16
  }

  for (unsigned i = 0; i < 8; ++i) {
    const int knight_rank = rank + knight_steps[i].rank;
    const int knight_file = file + knight_steps[i].file;
    if (on_board(knight_rank, knight_file) &&
     b88:	431d                	li	t1,7
        piece_at(cb, knight_rank, knight_file) == (CHESS_KNIGHT | attacker))
     b8a:	0026ef13          	ori	t5,a3,2
    const int knight_rank = rank + knight_steps[i].rank;
     b8e:	00080783          	lb	a5,0(a6)
    const int knight_file = file + knight_steps[i].file;
     b92:	00180703          	lb	a4,1(a6)
  for (unsigned i = 0; i < 8; ++i) {
     b96:	0809                	addi	a6,a6,2
    const int knight_rank = rank + knight_steps[i].rank;
     b98:	97ae                	add	a5,a5,a1
    const int knight_file = file + knight_steps[i].file;
     b9a:	9732                	add	a4,a4,a2
     b9c:	00279893          	slli	a7,a5,0x2
  unsigned byte_index = rank * 4u + file / 2u;
     ba0:	00175513          	srli	a0,a4,0x1
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
     ba4:	98f2                	add	a7,a7,t3
     ba6:	98aa                	add	a7,a7,a0
  return (unsigned)rank < 8u && (unsigned)file < 8u;
     ba8:	8fd9                	or	a5,a5,a4
  unsigned shift = (file & 1u) * 4u;
     baa:	00177513          	andi	a0,a4,1
     bae:	050a                	slli	a0,a0,0x2
    if (on_board(knight_rank, knight_file) &&
     bb0:	00f36963          	bltu	t1,a5,bc2 <square_attacked+0x8e>
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
     bb4:	0008c783          	lbu	a5,0(a7)
     bb8:	40a7d7b3          	sra	a5,a5,a0
        piece_at(cb, knight_rank, knight_file) == (CHESS_KNIGHT | attacker))
     bbc:	8bbd                	andi	a5,a5,15
    if (on_board(knight_rank, knight_file) &&
     bbe:	09e78163          	beq	a5,t5,c40 <square_attacked+0x10c>
  for (unsigned i = 0; i < 8; ++i) {
     bc2:	fdd816e3          	bne	a6,t4,b8e <square_attacked+0x5a>
                            unsigned attacker) {
     bc6:	1141                	addi	sp,sp,-16
     bc8:	c622                	sw	s0,12(sp)
     bca:	c426                	sw	s1,8(sp)
      return true;
  }

  for (unsigned ray = 0; ray < 8; ++ray) {
     bcc:	4e81                	li	t4,0
    const struct offset direction = ray_directions[ray];
    const unsigned slider = (ray & 1u) ? CHESS_BISHOP : CHESS_ROOK;
    int r = rank + direction.rank;
    int f = file + direction.file;
    unsigned distance = 1;
    for (; on_board(r, f);
     bce:	4f9d                	li	t6,7
    const unsigned slider = (ray & 1u) ? CHESS_BISHOP : CHESS_ROOK;
     bd0:	4391                	li	t2,4
  for (unsigned ray = 0; ray < 8; ++ray) {
     bd2:	42a1                	li	t0,8
     bd4:	a809                	j	be6 <square_attacked+0xb2>
         r += direction.rank, f += direction.file, ++distance) {
      const uint8_t piece = piece_at(cb, r, f);
      if (piece == CHESS_EMPTY)
        continue;
      if ((piece & CHESS_BLACK) == attacker) {
     bd6:	0087f713          	andi	a4,a5,8
     bda:	06d70563          	beq	a4,a3,c44 <square_attacked+0x110>
  for (unsigned ray = 0; ray < 8; ++ray) {
     bde:	0e85                	addi	t4,t4,1
     be0:	0809                	addi	a6,a6,2
     be2:	045e8a63          	beq	t4,t0,c36 <square_attacked+0x102>
    int r = rank + direction.rank;
     be6:	00080403          	lb	s0,0(a6)
    int f = file + direction.file;
     bea:	00180483          	lb	s1,1(a6)
    int r = rank + direction.rank;
     bee:	00b40333          	add	t1,s0,a1
    int f = file + direction.file;
     bf2:	00c48733          	add	a4,s1,a2
  return (unsigned)rank < 8u && (unsigned)file < 8u;
     bf6:	00e367b3          	or	a5,t1,a4
    for (; on_board(r, f);
     bfa:	feffe2e3          	bltu	t6,a5,bde <square_attacked+0xaa>
    unsigned distance = 1;
     bfe:	4f05                	li	t5,1
     c00:	00231793          	slli	a5,t1,0x2
  unsigned byte_index = rank * 4u + file / 2u;
     c04:	00175513          	srli	a0,a4,0x1
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
     c08:	97f2                	add	a5,a5,t3
     c0a:	97aa                	add	a5,a5,a0
     c0c:	0007c783          	lbu	a5,0(a5)
  unsigned shift = (file & 1u) * 4u;
     c10:	00177893          	andi	a7,a4,1
     c14:	088a                	slli	a7,a7,0x2
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
     c16:	4117d7b3          	sra	a5,a5,a7
      if (piece == CHESS_EMPTY)
     c1a:	00f7f513          	andi	a0,a5,15
     c1e:	fd45                	bnez	a0,bd6 <square_attacked+0xa2>
         r += direction.rank, f += direction.file, ++distance) {
     c20:	9322                	add	t1,t1,s0
     c22:	9726                	add	a4,a4,s1
  return (unsigned)rank < 8u && (unsigned)file < 8u;
     c24:	00e367b3          	or	a5,t1,a4
         r += direction.rank, f += direction.file, ++distance) {
     c28:	0f05                	addi	t5,t5,1
    for (; on_board(r, f);
     c2a:	fcfffbe3          	bgeu	t6,a5,c00 <square_attacked+0xcc>
  for (unsigned ray = 0; ray < 8; ++ray) {
     c2e:	0e85                	addi	t4,t4,1
     c30:	0809                	addi	a6,a6,2
     c32:	fa5e9ae3          	bne	t4,t0,be6 <square_attacked+0xb2>
          return true;
      }
      break;
    }
  }
  return false;
     c36:	4501                	li	a0,0
}
     c38:	4432                	lw	s0,12(sp)
     c3a:	44a2                	lw	s1,8(sp)
     c3c:	0141                	addi	sp,sp,16
     c3e:	8082                	ret
      return true;
     c40:	4505                	li	a0,1
}
     c42:	8082                	ret
    const unsigned slider = (ray & 1u) ? CHESS_BISHOP : CHESS_ROOK;
     c44:	001ef513          	andi	a0,t4,1
     c48:	8b9d                	andi	a5,a5,7
     c4a:	40a38533          	sub	a0,t2,a0
        if (type == slider || type == CHESS_QUEEN ||
     c4e:	8d1d                	sub	a0,a0,a5
     c50:	ffb78713          	addi	a4,a5,-5
     c54:	00153513          	seqz	a0,a0
     c58:	00173713          	seqz	a4,a4
     c5c:	8d59                	or	a0,a0,a4
     c5e:	fd69                	bnez	a0,c38 <square_attacked+0x104>
            (type == CHESS_KING && distance == 1))
     c60:	17e9                	addi	a5,a5,-6
     c62:	1f7d                	addi	t5,t5,-1
     c64:	0017b793          	seqz	a5,a5
     c68:	001f3f13          	seqz	t5,t5
     c6c:	01e7f533          	and	a0,a5,t5
        if (type == slider || type == CHESS_QUEEN ||
     c70:	d53d                	beqz	a0,bde <square_attacked+0xaa>
     c72:	b7d9                	j	c38 <square_attacked+0x104>

00000c74 <get_new_move>:
  if (!on_board(rank, file) || !on_board(last_pos_r, last_pos_f))
     c74:	00e6e833          	or	a6,a3,a4
     c78:	00c5e8b3          	or	a7,a1,a2
     c7c:	01186833          	or	a6,a6,a7
     c80:	4e9d                	li	t4,7
     c82:	110ee063          	bltu	t4,a6,d82 <get_new_move+0x10e>
  unsigned byte_index = rank * 4u + file / 2u;
     c86:	00259813          	slli	a6,a1,0x2
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
     c8a:	010502b3          	add	t0,a0,a6
  unsigned byte_index = rank * 4u + file / 2u;
     c8e:	00165393          	srli	t2,a2,0x1
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
     c92:	00728833          	add	a6,t0,t2
     c96:	00084803          	lbu	a6,0(a6)
  unsigned shift = (file & 1u) * 4u;
     c9a:	00167893          	andi	a7,a2,1
     c9e:	00289f93          	slli	t6,a7,0x2
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
     ca2:	41f85833          	sra	a6,a6,t6
     ca6:	00f87893          	andi	a7,a6,15
  if (piece == CHESS_EMPTY || (piece & CHESS_BLACK) != color)
     caa:	0e088963          	beqz	a7,d9c <get_new_move+0x128>
      (cb->flags & CHESS_BLACK_TO_MOVE) != 0u ? CHESS_BLACK : CHESS_WHITE;
     cae:	02054f03          	lbu	t5,32(a0)
  if (piece == CHESS_EMPTY || (piece & CHESS_BLACK) != color)
     cb2:	00887893          	andi	a7,a6,8
      (cb->flags & CHESS_BLACK_TO_MOVE) != 0u ? CHESS_BLACK : CHESS_WHITE;
     cb6:	001f5e13          	srli	t3,t5,0x1
  const unsigned color =
     cba:	008e7e13          	andi	t3,t3,8
  if (piece == CHESS_EMPTY || (piece & CHESS_BLACK) != color)
     cbe:	0dc89263          	bne	a7,t3,d82 <get_new_move+0x10e>
  const unsigned type = piece & CHESS_TYPE_MASK;
     cc2:	00787813          	andi	a6,a6,7
  switch (type) {
     cc6:	4895                	li	a7,5
                               uint8_t last_promotion) {
     cc8:	7139                	addi	sp,sp,-64
  switch (type) {
     cca:	3d08ea63          	bltu	a7,a6,109e <get_new_move+0x42a>
     cce:	4889                	li	a7,2
     cd0:	2b08ee63          	bltu	a7,a6,f8c <get_new_move+0x318>
     cd4:	4305                	li	t1,1
     cd6:	0c680f63          	beq	a6,t1,db4 <get_new_move+0x140>
     cda:	19181563          	bne	a6,a7,e64 <get_new_move+0x1f0>
  const struct offset *steps = type == CHESS_KING ? king : knight_steps;
     cde:	6e95                	lui	t4,0x5
     ce0:	da4a                	sw	s2,52(sp)
     ce2:	de22                	sw	s0,60(sp)
     ce4:	dc26                	sw	s1,56(sp)
     ce6:	d652                	sw	s4,44(sp)
     ce8:	5a8e8e93          	addi	t4,t4,1448 # 55a8 <knight_steps>
  const unsigned count = type == CHESS_KING ? 10u : 8u;
     cec:	4921                	li	s2,8
  bool past_last = last_rank == rank && last_file == file;
     cee:	40d582b3          	sub	t0,a1,a3
     cf2:	40e607b3          	sub	a5,a2,a4
     cf6:	0017b793          	seqz	a5,a5
     cfa:	0012b293          	seqz	t0,t0
     cfe:	00f2f2b3          	and	t0,t0,a5
  if (rank != home_rank || file != 4)
     d02:	ffc60793          	addi	a5,a2,-4
     d06:	00f03a33          	snez	s4,a5
  for (unsigned i = 0; i < count; ++i) {
     d0a:	4f81                	li	t6,0
    const int to_rank = rank + steps[i].rank;
     d0c:	000e8783          	lb	a5,0(t4)
    const int to_file = file + steps[i].file;
     d10:	001e8803          	lb	a6,1(t4)
    const int to_rank = rank + steps[i].rank;
     d14:	97ae                	add	a5,a5,a1
    const int to_file = file + steps[i].file;
     d16:	9832                	add	a6,a6,a2
    if (!past_last) {
     d18:	12028463          	beqz	t0,e40 <get_new_move+0x1cc>
  return (unsigned)rank < 8u && (unsigned)file < 8u;
     d1c:	0107e8b3          	or	a7,a5,a6
    if (!on_board(to_rank, to_file))
     d20:	431d                	li	t1,7
     d22:	13136963          	bltu	t1,a7,e54 <get_new_move+0x1e0>
               : castle_path_clear(cb, rank, file, color, to_file > file);
     d26:	1df36f63          	bltu	t1,t6,f04 <get_new_move+0x290>
     d2a:	00279893          	slli	a7,a5,0x2
  unsigned byte_index = rank * 4u + file / 2u;
     d2e:	00185313          	srli	t1,a6,0x1
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
     d32:	98aa                	add	a7,a7,a0
     d34:	989a                	add	a7,a7,t1
     d36:	0008c883          	lbu	a7,0(a7)
  unsigned shift = (file & 1u) * 4u;
     d3a:	00187313          	andi	t1,a6,1
     d3e:	030a                	slli	t1,t1,0x2
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
     d40:	4068d8b3          	sra	a7,a7,t1
  return target == CHESS_EMPTY || can_capture(target, color);
     d44:	00f8f313          	andi	t1,a7,15
     d48:	00030b63          	beqz	t1,d5e <get_new_move+0xea>
  return target != CHESS_EMPTY && (target & CHESS_BLACK) != color &&
     d4c:	0088f313          	andi	t1,a7,8
     d50:	106e0263          	beq	t3,t1,e54 <get_new_move+0x1e0>
     d54:	0078f893          	andi	a7,a7,7
     d58:	4319                	li	t1,6
     d5a:	0e688d63          	beq	a7,t1,e54 <get_new_move+0x1e0>
      return destination(to_rank, to_file, CHESS_EMPTY);
     d5e:	5472                	lw	s0,60(sp)
     d60:	54e2                	lw	s1,56(sp)
     d62:	5952                	lw	s2,52(sp)
     d64:	5a32                	lw	s4,44(sp)
  return (struct chess_move){(int8_t)rank, (int8_t)file, promotion};
     d66:	86be                	mv	a3,a5
     d68:	8742                	mv	a4,a6
      return destination(to_rank, to_file, CHESS_EMPTY);
     d6a:	4881                	li	a7,0
}
     d6c:	0ff77713          	zext.b	a4,a4
     d70:	0722                	slli	a4,a4,0x8
     d72:	0ff6f513          	zext.b	a0,a3
     d76:	8d59                	or	a0,a0,a4
     d78:	08c2                	slli	a7,a7,0x10
     d7a:	01156533          	or	a0,a0,a7
     d7e:	6121                	addi	sp,sp,64
     d80:	8082                	ret
      return destination(to_rank, to_file, CHESS_EMPTY);
     d82:	56fd                	li	a3,-1
     d84:	8736                	mv	a4,a3
}
     d86:	0ff77713          	zext.b	a4,a4
     d8a:	0722                	slli	a4,a4,0x8
     d8c:	0ff6f513          	zext.b	a0,a3
      return destination(to_rank, to_file, CHESS_EMPTY);
     d90:	4881                	li	a7,0
}
     d92:	8d59                	or	a0,a0,a4
     d94:	08c2                	slli	a7,a7,0x10
     d96:	01156533          	or	a0,a0,a7
     d9a:	8082                	ret
  if (piece == CHESS_EMPTY || (piece & CHESS_BLACK) != color)
     d9c:	56fd                	li	a3,-1
     d9e:	8736                	mv	a4,a3
}
     da0:	0ff77713          	zext.b	a4,a4
     da4:	0722                	slli	a4,a4,0x8
     da6:	0ff6f513          	zext.b	a0,a3
     daa:	8d59                	or	a0,a0,a4
     dac:	08c2                	slli	a7,a7,0x10
     dae:	01156533          	or	a0,a0,a7
     db2:	8082                	ret
     db4:	de22                	sw	s0,60(sp)
     db6:	dc26                	sw	s1,56(sp)
     db8:	da4a                	sw	s2,52(sp)
     dba:	d84e                	sw	s3,48(sp)
     dbc:	d652                	sw	s4,44(sp)
     dbe:	d456                	sw	s5,40(sp)
     dc0:	d25a                	sw	s6,36(sp)
  const int forward = black ? -1 : 1;
     dc2:	340e1163          	bnez	t3,1104 <get_new_move+0x490>
  const int en_passant_rank = black ? 3 : 4;
     dc6:	4411                	li	s0,4
  const int forward = black ? -1 : 1;
     dc8:	8ac2                	mv	s5,a6
  const int promotion_rank = black ? 0 : 7;
     dca:	8a76                	mv	s4,t4
  const int forward = black ? -1 : 1;
     dcc:	8942                	mv	s2,a6
  const int en_passant_rank = black ? 3 : 4;
     dce:	8b22                	mv	s6,s0
  bool past_last = last_rank == rank && last_file == file;
     dd0:	40d58eb3          	sub	t4,a1,a3
     dd4:	40e60833          	sub	a6,a2,a4
     dd8:	6f19                	lui	t5,0x6
     dda:	001ebe93          	seqz	t4,t4
     dde:	00183813          	seqz	a6,a6
     de2:	010efeb3          	and	t4,t4,a6
  for (unsigned i = 0; i < sizeof steps / sizeof steps[0]; ++i) {
     de6:	8d4f0313          	addi	t1,t5,-1836 # 58d4 <steps.1>
    const struct offset step = steps[i];
     dea:	00030803          	lb	a6,0(t1)
     dee:	00130883          	lb	a7,1(t1)
     df2:	89c2                	mv	s3,a6
    const int to_rank = rank + forward * step.rank;
     df4:	03280833          	mul	a6,a6,s2
    const int to_file = file + step.file;
     df8:	00c88f33          	add	t5,a7,a2
    const int to_rank = rank + forward * step.rank;
     dfc:	982e                	add	a6,a6,a1
    if (!past_last) {
     dfe:	080e9163          	bnez	t4,e80 <get_new_move+0x20c>
      if (to_rank == last_rank && to_file == last_file) {
     e02:	410688b3          	sub	a7,a3,a6
     e06:	41e70eb3          	sub	t4,a4,t5
     e0a:	0018b893          	seqz	a7,a7
     e0e:	001ebe93          	seqz	t4,t4
     e12:	01d8feb3          	and	t4,a7,t4
     e16:	000e8463          	beqz	t4,e1e <get_new_move+0x1aa>
        if (to_rank == promotion_rank) {
     e1a:	2f480f63          	beq	a6,s4,1118 <get_new_move+0x4a4>
  for (unsigned i = 0; i < sizeof steps / sizeof steps[0]; ++i) {
     e1e:	6819                	lui	a6,0x6
     e20:	0309                	addi	t1,t1,2
     e22:	8dc80813          	addi	a6,a6,-1828 # 58dc <back_rank.1>
     e26:	fd0312e3          	bne	t1,a6,dea <get_new_move+0x176>
     e2a:	56fd                	li	a3,-1
     e2c:	8736                	mv	a4,a3
     e2e:	4881                	li	a7,0
     e30:	5472                	lw	s0,60(sp)
     e32:	54e2                	lw	s1,56(sp)
     e34:	5952                	lw	s2,52(sp)
     e36:	59c2                	lw	s3,48(sp)
     e38:	5a32                	lw	s4,44(sp)
     e3a:	5aa2                	lw	s5,40(sp)
     e3c:	5b12                	lw	s6,36(sp)
     e3e:	b73d                	j	d6c <get_new_move+0xf8>
      past_last = to_rank == last_rank && to_file == last_file;
     e40:	40f687b3          	sub	a5,a3,a5
     e44:	41070833          	sub	a6,a4,a6
     e48:	0017b793          	seqz	a5,a5
     e4c:	00183813          	seqz	a6,a6
     e50:	0107f2b3          	and	t0,a5,a6
  for (unsigned i = 0; i < count; ++i) {
     e54:	0f85                	addi	t6,t6,1
     e56:	0e89                	addi	t4,t4,2
     e58:	eb2f9ae3          	bne	t6,s2,d0c <get_new_move+0x98>
     e5c:	5472                	lw	s0,60(sp)
     e5e:	54e2                	lw	s1,56(sp)
     e60:	5952                	lw	s2,52(sp)
     e62:	5a32                	lw	s4,44(sp)
      return destination(to_rank, to_file, CHESS_EMPTY);
     e64:	56fd                	li	a3,-1
     e66:	8736                	mv	a4,a3
}
     e68:	0ff77713          	zext.b	a4,a4
      return destination(to_rank, to_file, CHESS_EMPTY);
     e6c:	4881                	li	a7,0
}
     e6e:	0722                	slli	a4,a4,0x8
     e70:	0ff6f513          	zext.b	a0,a3
     e74:	8d59                	or	a0,a0,a4
     e76:	08c2                	slli	a7,a7,0x10
     e78:	01156533          	or	a0,a0,a7
     e7c:	6121                	addi	sp,sp,64
     e7e:	8082                	ret
  return (unsigned)rank < 8u && (unsigned)file < 8u;
     e80:	01e86433          	or	s0,a6,t5
    if (!on_board(to_rank, to_file))
     e84:	449d                	li	s1,7
     e86:	f884ece3          	bltu	s1,s0,e1e <get_new_move+0x1aa>
     e8a:	00281413          	slli	s0,a6,0x2
     e8e:	008504b3          	add	s1,a0,s0
  unsigned byte_index = rank * 4u + file / 2u;
     e92:	001f5413          	srli	s0,t5,0x1
     e96:	d05e                	sw	s7,32(sp)
     e98:	ce62                	sw	s8,28(sp)
     e9a:	8ba2                	mv	s7,s0
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
     e9c:	9426                	add	s0,s0,s1
     e9e:	00044483          	lbu	s1,0(s0)
  unsigned shift = (file & 1u) * 4u;
     ea2:	001f7413          	andi	s0,t5,1
     ea6:	040a                	slli	s0,s0,0x2
     ea8:	8c22                	mv	s8,s0
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
     eaa:	4084d433          	sra	s0,s1,s0
     eae:	84a2                	mv	s1,s0
     eb0:	883d                	andi	s0,s0,15
    if (step.file == 0) {
     eb2:	20089263          	bnez	a7,10b6 <get_new_move+0x442>
      if (target != CHESS_EMPTY)
     eb6:	20041963          	bnez	s0,10c8 <get_new_move+0x454>
      if (step.rank == 2 && (rank != home_rank ||
     eba:	4489                	li	s1,2
     ebc:	02999063          	bne	s3,s1,edc <get_new_move+0x268>
     ec0:	21559463          	bne	a1,s5,10c8 <get_new_move+0x454>
  unsigned byte_index = rank * 4u + file / 2u;
     ec4:	01258433          	add	s0,a1,s2
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
     ec8:	040a                	slli	s0,s0,0x2
     eca:	942a                	add	s0,s0,a0
     ecc:	941e                	add	s0,s0,t2
     ece:	00044403          	lbu	s0,0(s0)
     ed2:	41f45433          	sra	s0,s0,t6
     ed6:	883d                	andi	s0,s0,15
     ed8:	1e041863          	bnez	s0,10c8 <get_new_move+0x454>
    const uint8_t promotion =
     edc:	414808b3          	sub	a7,a6,s4
     ee0:	0018b893          	seqz	a7,a7
     ee4:	411008b3          	neg	a7,a7
     ee8:	0058f893          	andi	a7,a7,5
    return destination(to_rank, to_file, promotion);
     eec:	5472                	lw	s0,60(sp)
     eee:	54e2                	lw	s1,56(sp)
     ef0:	5952                	lw	s2,52(sp)
     ef2:	59c2                	lw	s3,48(sp)
     ef4:	5a32                	lw	s4,44(sp)
     ef6:	5aa2                	lw	s5,40(sp)
     ef8:	5b12                	lw	s6,36(sp)
     efa:	5b82                	lw	s7,32(sp)
     efc:	4c72                	lw	s8,28(sp)
  return (struct chess_move){(int8_t)rank, (int8_t)file, promotion};
     efe:	86c2                	mv	a3,a6
     f00:	877a                	mv	a4,t5
    return destination(to_rank, to_file, promotion);
     f02:	b5ad                	j	d6c <get_new_move+0xf8>
  const int home_rank = black ? 7 : 0;
     f04:	1c0e1f63          	bnez	t3,10e2 <get_new_move+0x46e>
  if (rank != home_rank || file != 4)
     f08:	00b038b3          	snez	a7,a1
     f0c:	011a68b3          	or	a7,s4,a7
     f10:	1c089763          	bnez	a7,10de <get_new_move+0x46a>
                                  : (black ? CHESS_CASTLE_BLACK_QUEENSIDE
     f14:	4891                	li	a7,4
     f16:	2508dc63          	bge	a7,a6,116e <get_new_move+0x4fa>
  const int rook_file = kingside ? 7 : 0;
     f1a:	441d                	li	s0,7
  const unsigned right = kingside ? (black ? CHESS_CASTLE_BLACK_KINGSIDE
     f1c:	4885                	li	a7,1
  const int home_rank = black ? 7 : 0;
     f1e:	4301                	li	t1,0
  const int rook_file = kingside ? 7 : 0;
     f20:	84a2                	mv	s1,s0
  if ((cb->flags & right) == 0u ||
     f22:	011f78b3          	and	a7,t5,a7
     f26:	f20887e3          	beqz	a7,e54 <get_new_move+0x1e0>
  unsigned byte_index = rank * 4u + file / 2u;
     f2a:	030a                	slli	t1,t1,0x2
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
     f2c:	00650433          	add	s0,a0,t1
  unsigned byte_index = rank * 4u + file / 2u;
     f30:	0014d893          	srli	a7,s1,0x1
     f34:	d84e                	sw	s3,48(sp)
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
     f36:	98a2                	add	a7,a7,s0
     f38:	0008c303          	lbu	t1,0(a7)
  unsigned shift = (file & 1u) * 4u;
     f3c:	0014f893          	andi	a7,s1,1
     f40:	088a                	slli	a7,a7,0x2
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
     f42:	41135333          	sra	t1,t1,a7
      piece_at(cb, home_rank, rook_file) != (CHESS_ROOK | color))
     f46:	01c038b3          	snez	a7,t3
     f4a:	088e                	slli	a7,a7,0x3
     f4c:	00f37313          	andi	t1,t1,15
     f50:	0891                	addi	a7,a7,4
     f52:	89a2                	mv	s3,s0
  if ((cb->flags & right) == 0u ||
     f54:	1d131063          	bne	t1,a7,1114 <get_new_move+0x4a0>
  const int step = kingside ? 1 : -1;
     f58:	4891                	li	a7,4
     f5a:	430d                	li	t1,3
     f5c:	547d                	li	s0,-1
     f5e:	0108d463          	bge	a7,a6,f66 <get_new_move+0x2f2>
     f62:	4315                	li	t1,5
     f64:	4405                	li	s0,1
  unsigned byte_index = rank * 4u + file / 2u;
     f66:	00135893          	srli	a7,t1,0x1
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
     f6a:	98ce                	add	a7,a7,s3
     f6c:	0008c883          	lbu	a7,0(a7)
  unsigned shift = (file & 1u) * 4u;
     f70:	00137393          	andi	t2,t1,1
     f74:	038a                	slli	t2,t2,0x2
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
     f76:	4078d8b3          	sra	a7,a7,t2
    if (piece_at(cb, home_rank, f) != CHESS_EMPTY)
     f7a:	00f8f893          	andi	a7,a7,15
  for (int f = file + step; f != rook_file; f += step) {
     f7e:	9322                	add	t1,t1,s0
    if (piece_at(cb, home_rank, f) != CHESS_EMPTY)
     f80:	18089a63          	bnez	a7,1114 <get_new_move+0x4a0>
  for (int f = file + step; f != rook_file; f += step) {
     f84:	fe6491e3          	bne	s1,t1,f66 <get_new_move+0x2f2>
     f88:	59c2                	lw	s3,48(sp)
     f8a:	bbd1                	j	d5e <get_new_move+0xea>
  const int stride = type == CHESS_QUEEN ? 1 : 2;
     f8c:	ffb80e93          	addi	t4,a6,-5
  if (last_rank != rank || last_file != file) {
     f90:	40d587b3          	sub	a5,a1,a3
     f94:	40e60333          	sub	t1,a2,a4
  const int stride = type == CHESS_QUEEN ? 1 : 2;
     f98:	01d03eb3          	snez	t4,t4
  int ray = type == CHESS_BISHOP ? 1 : 0;
     f9c:	1875                	addi	a6,a6,-3
  if (last_rank != rank || last_file != file) {
     f9e:	0067e7b3          	or	a5,a5,t1
  const int stride = type == CHESS_QUEEN ? 1 : 2;
     fa2:	0e85                	addi	t4,t4,1
  int ray = type == CHESS_BISHOP ? 1 : 0;
     fa4:	00183893          	seqz	a7,a6
  if (last_rank != rank || last_file != file) {
     fa8:	12078363          	beqz	a5,10ce <get_new_move+0x45a>
    const int dr = last_rank - rank;
     fac:	40b68833          	sub	a6,a3,a1
    const int df = last_file - file;
     fb0:	40c70f33          	sub	t5,a4,a2
    if (dr != 0 && df != 0 && dr != df && dr != -df)
     fb4:	01003fb3          	snez	t6,a6
     fb8:	01e032b3          	snez	t0,t5
     fbc:	41e807b3          	sub	a5,a6,t5
     fc0:	005fffb3          	and	t6,t6,t0
     fc4:	00f037b3          	snez	a5,a5
     fc8:	01f7f7b3          	and	a5,a5,t6
     fcc:	1a079563          	bnez	a5,1176 <get_new_move+0x502>
    const int ray_rank = (dr > 0) - (dr < 0);
     fd0:	6295                	lui	t0,0x5
     fd2:	01002333          	sgtz	t1,a6
    const int ray_file = (df > 0) - (df < 0);
     fd6:	01e023b3          	sgtz	t2,t5
     fda:	5b828293          	addi	t0,t0,1464 # 55b8 <ray_directions>
     fde:	01ff5f13          	srli	t5,t5,0x1f
     fe2:	00189793          	slli	a5,a7,0x1
    const int ray_rank = (dr > 0) - (dr < 0);
     fe6:	01f85813          	srli	a6,a6,0x1f
    const int ray_file = (df > 0) - (df < 0);
     fea:	41e383b3          	sub	t2,t2,t5
    const int ray_rank = (dr > 0) - (dr < 0);
     fee:	41030333          	sub	t1,t1,a6
    for (; ray < 8; ray += stride) {
     ff2:	9796                	add	a5,a5,t0
     ff4:	001e9f13          	slli	t5,t4,0x1
     ff8:	4f9d                	li	t6,7
     ffa:	a029                	j	1004 <get_new_move+0x390>
     ffc:	98f6                	add	a7,a7,t4
     ffe:	97fa                	add	a5,a5,t5
    1000:	e71fc2e3          	blt	t6,a7,e64 <get_new_move+0x1f0>
      if (ray_directions[ray].rank == ray_rank &&
    1004:	00078803          	lb	a6,0(a5)
    1008:	ff031ae3          	bne	t1,a6,ffc <get_new_move+0x388>
          ray_directions[ray].file == ray_file)
    100c:	00178803          	lb	a6,1(a5)
      if (ray_directions[ray].rank == ray_rank &&
    1010:	ff0396e3          	bne	t2,a6,ffc <get_new_move+0x388>
    1014:	00269793          	slli	a5,a3,0x2
  unsigned byte_index = rank * 4u + file / 2u;
    1018:	00175813          	srli	a6,a4,0x1
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    101c:	97aa                	add	a5,a5,a0
    101e:	97c2                	add	a5,a5,a6
    1020:	0007c783          	lbu	a5,0(a5)
  unsigned shift = (file & 1u) * 4u;
    1024:	00177813          	andi	a6,a4,1
    1028:	080a                	slli	a6,a6,0x2
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    102a:	4107d7b3          	sra	a5,a5,a6
    if (piece_at(cb, last_rank, last_file) == CHESS_EMPTY) {
    102e:	8bbd                	andi	a5,a5,15
    1030:	c799                	beqz	a5,103e <get_new_move+0x3ca>
      ray += stride; /* A capture ended this ray. */
    1032:	98f6                	add	a7,a7,t4
  for (; ray < 8; ray += stride) {
    1034:	479d                	li	a5,7
    1036:	e317c7e3          	blt	a5,a7,e64 <get_new_move+0x1f0>
    103a:	8732                	mv	a4,a2
    103c:	86ae                	mv	a3,a1
    103e:	00189313          	slli	t1,a7,0x1
    1042:	9316                	add	t1,t1,t0
    if (on_board(to_rank, to_file) &&
    1044:	4f9d                	li	t6,7
    const int to_rank = base_rank + ray_directions[ray].rank;
    1046:	00030783          	lb	a5,0(t1)
    const int to_file = base_file + ray_directions[ray].file;
    104a:	00130803          	lb	a6,1(t1)
  for (; ray < 8; ray += stride) {
    104e:	98f6                	add	a7,a7,t4
    const int to_rank = base_rank + ray_directions[ray].rank;
    1050:	96be                	add	a3,a3,a5
    const int to_file = base_file + ray_directions[ray].file;
    1052:	9742                	add	a4,a4,a6
    1054:	00269793          	slli	a5,a3,0x2
  unsigned byte_index = rank * 4u + file / 2u;
    1058:	00175813          	srli	a6,a4,0x1
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    105c:	97aa                	add	a5,a5,a0
    105e:	97c2                	add	a5,a5,a6
  return (unsigned)rank < 8u && (unsigned)file < 8u;
    1060:	00e6e2b3          	or	t0,a3,a4
  unsigned shift = (file & 1u) * 4u;
    1064:	00177813          	andi	a6,a4,1
    1068:	080a                	slli	a6,a6,0x2
    if (on_board(to_rank, to_file) &&
    106a:	025fe463          	bltu	t6,t0,1092 <get_new_move+0x41e>
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    106e:	0007c783          	lbu	a5,0(a5)
    1072:	4107d7b3          	sra	a5,a5,a6
  return target == CHESS_EMPTY || can_capture(target, color);
    1076:	00f7f813          	andi	a6,a5,15
  return target != CHESS_EMPTY && (target & CHESS_BLACK) != color &&
    107a:	0087f293          	andi	t0,a5,8
  return target == CHESS_EMPTY || can_capture(target, color);
    107e:	00080863          	beqz	a6,108e <get_new_move+0x41a>
  return target != CHESS_EMPTY && (target & CHESS_BLACK) != color &&
    1082:	8b9d                	andi	a5,a5,7
    1084:	4819                	li	a6,6
    1086:	005e0663          	beq	t3,t0,1092 <get_new_move+0x41e>
    108a:	01078463          	beq	a5,a6,1092 <get_new_move+0x41e>
      return destination(to_rank, to_file, CHESS_EMPTY);
    108e:	4881                	li	a7,0
    1090:	b9f1                	j	d6c <get_new_move+0xf8>
  for (; ray < 8; ray += stride) {
    1092:	937a                	add	t1,t1,t5
    1094:	dd1fc8e3          	blt	t6,a7,e64 <get_new_move+0x1f0>
    1098:	8732                	mv	a4,a2
    109a:	86ae                	mv	a3,a1
    109c:	b76d                	j	1046 <get_new_move+0x3d2>
  switch (type) {
    109e:	4799                	li	a5,6
    10a0:	dcf812e3          	bne	a6,a5,e64 <get_new_move+0x1f0>
  const struct offset *steps = type == CHESS_KING ? king : knight_steps;
    10a4:	6e95                	lui	t4,0x5
    10a6:	da4a                	sw	s2,52(sp)
    10a8:	de22                	sw	s0,60(sp)
    10aa:	dc26                	sw	s1,56(sp)
    10ac:	d652                	sw	s4,44(sp)
    10ae:	5c8e8e93          	addi	t4,t4,1480 # 55c8 <king.2>
  const unsigned count = type == CHESS_KING ? 10u : 8u;
    10b2:	4929                	li	s2,10
    10b4:	b92d                	j	cee <get_new_move+0x7a>
  return target != CHESS_EMPTY && (target & CHESS_BLACK) != color &&
    10b6:	c059                	beqz	s0,113c <get_new_move+0x4c8>
    10b8:	8426                	mv	s0,s1
    10ba:	88a1                	andi	s1,s1,8
    10bc:	009e0663          	beq	t3,s1,10c8 <get_new_move+0x454>
    10c0:	881d                	andi	s0,s0,7
    10c2:	4499                	li	s1,6
    10c4:	e0941ce3          	bne	s0,s1,edc <get_new_move+0x268>
    10c8:	5b82                	lw	s7,32(sp)
    10ca:	4c72                	lw	s8,28(sp)
    10cc:	bb89                	j	e1e <get_new_move+0x1aa>
    10ce:	6295                	lui	t0,0x5
    10d0:	5b828293          	addi	t0,t0,1464 # 55b8 <ray_directions>
  int base_file = file;
    10d4:	8732                	mv	a4,a2
  int base_rank = rank;
    10d6:	86ae                	mv	a3,a1
    10d8:	001e9f13          	slli	t5,t4,0x1
    10dc:	b78d                	j	103e <get_new_move+0x3ca>
  if (rank != home_rank || file != 4)
    10de:	82c6                	mv	t0,a7
    10e0:	bb95                	j	e54 <get_new_move+0x1e0>
    10e2:	ff958893          	addi	a7,a1,-7
    10e6:	011038b3          	snez	a7,a7
    10ea:	011a68b3          	or	a7,s4,a7
    10ee:	fe0898e3          	bnez	a7,10de <get_new_move+0x46a>
  const int home_rank = black ? 7 : 0;
    10f2:	431d                	li	t1,7
                                  : (black ? CHESS_CASTLE_BLACK_QUEENSIDE
    10f4:	4891                	li	a7,4
  const int rook_file = kingside ? 7 : 0;
    10f6:	849a                	mv	s1,t1
                                  : (black ? CHESS_CASTLE_BLACK_QUEENSIDE
    10f8:	e308c5e3          	blt	a7,a6,f22 <get_new_move+0x2ae>
  const unsigned right = kingside ? (black ? CHESS_CASTLE_BLACK_KINGSIDE
    10fc:	48a1                	li	a7,8
  const int home_rank = black ? 7 : 0;
    10fe:	431d                	li	t1,7
  const int rook_file = kingside ? 7 : 0;
    1100:	4481                	li	s1,0
    1102:	b505                	j	f22 <get_new_move+0x2ae>
  const int forward = black ? -1 : 1;
    1104:	4419                	li	s0,6
    1106:	8aa2                	mv	s5,s0
    1108:	547d                	li	s0,-1
    110a:	8922                	mv	s2,s0
  const int en_passant_rank = black ? 3 : 4;
    110c:	440d                	li	s0,3
  const int promotion_rank = black ? 0 : 7;
    110e:	4a01                	li	s4,0
  const int en_passant_rank = black ? 3 : 4;
    1110:	8b22                	mv	s6,s0
    1112:	b97d                	j	dd0 <get_new_move+0x15c>
    1114:	59c2                	lw	s3,48(sp)
    1116:	bb3d                	j	e54 <get_new_move+0x1e0>
            if (promotions[p - 1u] == last_promotion)
    1118:	4815                	li	a6,5
    111a:	07078363          	beq	a5,a6,1180 <get_new_move+0x50c>
    111e:	4811                	li	a6,4
    1120:	05078e63          	beq	a5,a6,117c <get_new_move+0x508>
    1124:	480d                	li	a6,3
    1126:	cf079ce3          	bne	a5,a6,e1e <get_new_move+0x1aa>
              return destination(to_rank, to_file, promotions[p]);
    112a:	6719                	lui	a4,0x6
    112c:	8d070713          	addi	a4,a4,-1840 # 58d0 <promotions.0>
    1130:	97ba                	add	a5,a5,a4
    1132:	0007c883          	lbu	a7,0(a5)
  return (struct chess_move){(int8_t)rank, (int8_t)file, promotion};
    1136:	86d2                	mv	a3,s4
    1138:	877a                	mv	a4,t5
    113a:	b9dd                	j	e30 <get_new_move+0x1bc>
          cb->ep == CHESS_EN_PASSANT_BASE + (unsigned)to_file &&
    113c:	f96596e3          	bne	a1,s6,10c8 <get_new_move+0x454>
    1140:	02154403          	lbu	s0,33(a0)
    1144:	0f8f0493          	addi	s1,t5,248
          target == CHESS_EMPTY && rank == en_passant_rank &&
    1148:	f89410e3          	bne	s0,s1,10c8 <get_new_move+0x454>
    114c:	01728433          	add	s0,t0,s7
    1150:	00044403          	lbu	s0,0(s0)
          piece_at(cb, rank, to_file) == (CHESS_PAWN | opponent);
    1154:	01c034b3          	snez	s1,t3
    1158:	409004b3          	neg	s1,s1
    115c:	41845433          	sra	s0,s0,s8
    1160:	98e1                	andi	s1,s1,-8
    1162:	883d                	andi	s0,s0,15
    1164:	04a5                	addi	s1,s1,9
          cb->ep == CHESS_EN_PASSANT_BASE + (unsigned)to_file &&
    1166:	f69411e3          	bne	s0,s1,10c8 <get_new_move+0x454>
    const uint8_t promotion =
    116a:	4881                	li	a7,0
    116c:	b341                	j	eec <get_new_move+0x278>
  const unsigned right = kingside ? (black ? CHESS_CASTLE_BLACK_KINGSIDE
    116e:	4889                	li	a7,2
  const int home_rank = black ? 7 : 0;
    1170:	4301                	li	t1,0
  const int rook_file = kingside ? 7 : 0;
    1172:	4481                	li	s1,0
    1174:	b37d                	j	f22 <get_new_move+0x2ae>
    if (dr != 0 && df != 0 && dr != df && dr != -df)
    1176:	ce6817e3          	bne	a6,t1,e64 <get_new_move+0x1f0>
    117a:	bd99                	j	fd0 <get_new_move+0x35c>
               ++p) {
    117c:	4789                	li	a5,2
    117e:	b775                	j	112a <get_new_move+0x4b6>
          for (unsigned p = 1; p < sizeof promotions / sizeof promotions[0];
    1180:	4785                	li	a5,1
    1182:	b765                	j	112a <get_new_move+0x4b6>

00001184 <chessboard_in_check>:

bool chessboard_in_check(const struct chessboard *cb, unsigned color) {
  const unsigned king = CHESS_KING | color;
    1184:	0065e893          	ori	a7,a1,6
  for (int rank = 0; rank < 8; ++rank) {
    1188:	4e01                	li	t3,0
    for (int file = 0; file < 8; ++file) {
    118a:	4321                	li	t1,8
    118c:	002e1813          	slli	a6,t3,0x2
    1190:	982a                	add	a6,a6,a0
    1192:	4601                	li	a2,0
  unsigned byte_index = rank * 4u + file / 2u;
    1194:	00165793          	srli	a5,a2,0x1
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    1198:	97c2                	add	a5,a5,a6
    119a:	0007c783          	lbu	a5,0(a5)
  unsigned shift = (file & 1u) * 4u;
    119e:	00167713          	andi	a4,a2,1
    11a2:	070a                	slli	a4,a4,0x2
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    11a4:	40e7d7b3          	sra	a5,a5,a4
      if (piece_at(cb, rank, file) == king)
    11a8:	8bbd                	andi	a5,a5,15
    11aa:	01178a63          	beq	a5,a7,11be <chessboard_in_check+0x3a>
    for (int file = 0; file < 8; ++file) {
    11ae:	0605                	addi	a2,a2,1
    11b0:	fe6612e3          	bne	a2,t1,1194 <chessboard_in_check+0x10>
  for (int rank = 0; rank < 8; ++rank) {
    11b4:	0e05                	addi	t3,t3,1
    11b6:	fcce1be3          	bne	t3,a2,118c <chessboard_in_check+0x8>
        return square_attacked(cb, rank, file, color ^ CHESS_BLACK);
    }
  }
  return true; /* A board without the moving side's king is invalid. */
}
    11ba:	4505                	li	a0,1
    11bc:	8082                	ret
        return square_attacked(cb, rank, file, color ^ CHESS_BLACK);
    11be:	0085c693          	xori	a3,a1,8
    11c2:	85f2                	mv	a1,t3
    11c4:	ba85                	j	b34 <square_attacked>

000011c6 <chessboard_try_generated_move>:
  chessboard_set_piece(cb, (unsigned)rank, (unsigned)file, piece);
}

bool chessboard_try_generated_move(const struct chessboard *cb, int from_rank,
                                   int from_file, struct chess_move move,
                                   struct chessboard *next) {
    11c6:	7175                	addi	sp,sp,-144
    11c8:	c706                	sw	ra,140(sp)
    11ca:	d636                	sw	a3,44(sp)
  return (unsigned)rank < 8u && (unsigned)file < 8u;
    11cc:	00c5e7b3          	or	a5,a1,a2
  if (!on_board(from_rank, from_file) || !on_board(move.rank, move.file))
    11d0:	4e9d                	li	t4,7
    11d2:	00feec63          	bltu	t4,a5,11ea <chessboard_try_generated_move+0x24>
    11d6:	02c10f83          	lb	t6,44(sp)
    11da:	02d10f03          	lb	t5,45(sp)
  return (unsigned)rank < 8u && (unsigned)file < 8u;
    11de:	01efe7b3          	or	a5,t6,t5
  if (!on_board(from_rank, from_file) || !on_board(move.rank, move.file))
    11e2:	0ff7f793          	zext.b	a5,a5
    11e6:	00fef763          	bgeu	t4,a5,11f4 <chessboard_try_generated_move+0x2e>

  child.flags ^= CHESS_BLACK_TO_MOVE;
  if (next != NULL)
    *next = child;
  return true;
}
    11ea:	40ba                	lw	ra,140(sp)
    return false;
    11ec:	4701                	li	a4,0
}
    11ee:	853a                	mv	a0,a4
    11f0:	6149                	addi	sp,sp,144
    11f2:	8082                	ret
    11f4:	dcd2                	sw	s4,120(sp)
  unsigned byte_index = rank * 4u + file / 2u;
    11f6:	00259793          	slli	a5,a1,0x2
    11fa:	8a3a                	mv	s4,a4
    11fc:	00165713          	srli	a4,a2,0x1
    1200:	973e                	add	a4,a4,a5
    1202:	c522                	sw	s0,136(sp)
    1204:	c326                	sw	s1,132(sp)
    1206:	c14a                	sw	s2,128(sp)
    1208:	dece                	sw	s3,124(sp)
    120a:	dad6                	sw	s5,116(sp)
    120c:	d8da                	sw	s6,112(sp)
    120e:	d6de                	sw	s7,108(sp)
    1210:	d4e2                	sw	s8,104(sp)
    1212:	d2e6                	sw	s9,100(sp)
    1214:	8e32                	mv	t3,a2
    1216:	842e                	mv	s0,a1
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    1218:	00e50633          	add	a2,a0,a4
  unsigned byte_index = rank * 4u + file / 2u;
    121c:	001f5593          	srli	a1,t5,0x1
    1220:	8c3e                	mv	s8,a5
    1222:	002f9793          	slli	a5,t6,0x2
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    1226:	00064303          	lbu	t1,0(a2)
    122a:	d23a                	sw	a4,36(sp)
  unsigned byte_index = rank * 4u + file / 2u;
    122c:	00b78733          	add	a4,a5,a1
      (cb->flags & CHESS_BLACK_TO_MOVE) != 0u ? CHESS_BLACK : CHESS_WHITE;
    1230:	02054783          	lbu	a5,32(a0)
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    1234:	00e50633          	add	a2,a0,a4
  unsigned shift = (file & 1u) * 4u;
    1238:	001e7893          	andi	a7,t3,1
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    123c:	00064383          	lbu	t2,0(a2)
  unsigned shift = (file & 1u) * 4u;
    1240:	088a                	slli	a7,a7,0x2
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    1242:	411352b3          	sra	t0,t1,a7
  unsigned shift = (file & 1u) * 4u;
    1246:	001f7813          	andi	a6,t5,1
    124a:	0017d613          	srli	a2,a5,0x1
    124e:	080a                	slli	a6,a6,0x2
    1250:	cc3e                	sw	a5,24(sp)
  struct chessboard child = *cb;
    1252:	c62a                	sw	a0,12(sp)
  const unsigned color =
    1254:	00867793          	andi	a5,a2,8
  unsigned byte_index = rank * 4u + file / 2u;
    1258:	8cae                	mv	s9,a1
  struct chessboard child = *cb;
    125a:	02200613          	li	a2,34
    125e:	85aa                	mv	a1,a0
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    1260:	00f2fb93          	andi	s7,t0,15
    1264:	1868                	addi	a0,sp,60
    1266:	0072f293          	andi	t0,t0,7
    126a:	4103d9b3          	sra	s3,t2,a6
  unsigned byte_index = rank * 4u + file / 2u;
    126e:	d47e                	sw	t6,40(sp)
    1270:	8aba                	mv	s5,a4
  unsigned shift = (file & 1u) * 4u;
    1272:	d072                	sw	t3,32(sp)
    1274:	ce7a                	sw	t5,28(sp)
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    1276:	ca46                	sw	a7,20(sp)
    1278:	c81a                	sw	t1,16(sp)
  const unsigned color =
    127a:	893e                	mv	s2,a5
    127c:	c416                	sw	t0,8(sp)
    127e:	c242                	sw	a6,4(sp)
  const unsigned opponent = color ^ CHESS_BLACK;
    1280:	0087c493          	xori	s1,a5,8
    1284:	02e14b03          	lbu	s6,46(sp)
  struct chessboard child = *cb;
    1288:	59a030ef          	jal	4822 <memcpy>

static inline void chessboard_set_piece(struct chessboard *board, unsigned rank,
                                        unsigned file, uint8_t piece) {
  unsigned byte_index = rank * 4u + file / 2u;
  unsigned shift = (file & 1u) * 4u;
  unsigned mask = CHESS_PIECE_MASK << shift;
    128c:	48d2                	lw	a7,20(sp)
  unsigned shifted_piece = (piece & CHESS_PIECE_MASK) << shift;
  uint8_t *packed = &board->squares[byte_index];
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    128e:	5712                	lw	a4,36(sp)
    1290:	4342                	lw	t1,16(sp)
  unsigned mask = CHESS_PIECE_MASK << shift;
    1292:	43bd                	li	t2,15
    1294:	011398b3          	sll	a7,t2,a7
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    1298:	fff8c893          	not	a7,a7
  if (type == CHESS_KING) {
    129c:	42a2                	lw	t0,8(sp)
    129e:	970a                	add	a4,a4,sp
    12a0:	01137633          	and	a2,t1,a7
    12a4:	02c70e23          	sb	a2,60(a4)
  child.ep = 0;
    12a8:	04010ea3          	sb	zero,93(sp)
  if (type == CHESS_KING) {
    12ac:	4719                	li	a4,6
    12ae:	4812                	lw	a6,4(sp)
    12b0:	46b2                	lw	a3,12(sp)
    12b2:	47e2                	lw	a5,24(sp)
    12b4:	4f72                	lw	t5,28(sp)
    12b6:	5e02                	lw	t3,32(sp)
    12b8:	5fa2                	lw	t6,40(sp)
    12ba:	4e9d                	li	t4,7
    12bc:	10e28263          	beq	t0,a4,13c0 <chessboard_try_generated_move+0x1fa>
  unsigned mask = CHESS_PIECE_MASK << shift;
    12c0:	010393b3          	sll	t2,t2,a6
  } else if (type == CHESS_ROOK) {
    12c4:	4711                	li	a4,4
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    12c6:	fff3c393          	not	t2,t2
    12ca:	06e28c63          	beq	t0,a4,1342 <chessboard_try_generated_move+0x17c>
  } else if (type == CHESS_PAWN) {
    12ce:	4705                	li	a4,1
    12d0:	24e28463          	beq	t0,a4,1518 <chessboard_try_generated_move+0x352>
  if ((captured & CHESS_TYPE_MASK) == CHESS_ROOK)
    12d4:	0079f713          	andi	a4,s3,7
    12d8:	4691                	li	a3,4
    12da:	26d70d63          	beq	a4,a3,1554 <chessboard_try_generated_move+0x38e>
    12de:	109c                	addi	a5,sp,96
    12e0:	97d6                	add	a5,a5,s5
  const uint8_t placed =
    12e2:	120b0563          	beqz	s6,140c <chessboard_try_generated_move+0x246>
    12e6:	fdc7c683          	lbu	a3,-36(a5)
    12ea:	012b6733          	or	a4,s6,s2
  unsigned shifted_piece = (piece & CHESS_PIECE_MASK) << shift;
    12ee:	8b3d                	andi	a4,a4,15
    12f0:	01071733          	sll	a4,a4,a6
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    12f4:	00d3f3b3          	and	t2,t2,a3
    12f8:	00776733          	or	a4,a4,t2
    12fc:	fce78e23          	sb	a4,-36(a5)
          : chessboard_in_check(&child, color))
    1300:	85ca                	mv	a1,s2
    1302:	1868                	addi	a0,sp,60
    1304:	3541                	jal	1184 <chessboard_in_check>
  if (type == CHESS_KING
    1306:	e965                	bnez	a0,13f6 <chessboard_try_generated_move+0x230>
  child.flags ^= CHESS_BLACK_TO_MOVE;
    1308:	05c14783          	lbu	a5,92(sp)
    130c:	0107c793          	xori	a5,a5,16
    1310:	04f10e23          	sb	a5,92(sp)
  if (next != NULL)
    1314:	000a0863          	beqz	s4,1324 <chessboard_try_generated_move+0x15e>
    *next = child;
    1318:	186c                	addi	a1,sp,60
    131a:	8552                	mv	a0,s4
    131c:	02200613          	li	a2,34
    1320:	502030ef          	jal	4822 <memcpy>
  return true;
    1324:	4705                	li	a4,1
    1326:	442a                	lw	s0,136(sp)
}
    1328:	40ba                	lw	ra,140(sp)
    132a:	449a                	lw	s1,132(sp)
    132c:	490a                	lw	s2,128(sp)
    132e:	59f6                	lw	s3,124(sp)
    1330:	5a66                	lw	s4,120(sp)
    1332:	5ad6                	lw	s5,116(sp)
    1334:	5b46                	lw	s6,112(sp)
    1336:	5bb6                	lw	s7,108(sp)
    1338:	5c26                	lw	s8,104(sp)
    133a:	5c96                	lw	s9,100(sp)
    133c:	853a                	mv	a0,a4
    133e:	6149                	addi	sp,sp,144
    1340:	8082                	ret
  if (rank != (black ? 7 : 0))
    1342:	0079f713          	andi	a4,s3,7
    1346:	1a091163          	bnez	s2,14e8 <chessboard_try_generated_move+0x322>
    134a:	20041b63          	bnez	s0,1560 <chessboard_try_generated_move+0x39a>
  if (file == 0)
    134e:	200e0863          	beqz	t3,155e <chessboard_try_generated_move+0x398>
  if (file == 7)
    1352:	25de0963          	beq	t3,t4,15a4 <chessboard_try_generated_move+0x3de>
    child.flags &= (uint8_t)~rook_castling_right(from_rank, from_file, color);
    1356:	04f10e23          	sb	a5,92(sp)
    child.flags &=
    135a:	0ff7f793          	zext.b	a5,a5
  if ((captured & CHESS_TYPE_MASK) == CHESS_ROOK)
    135e:	f85710e3          	bne	a4,t0,12de <chessboard_try_generated_move+0x118>
  if (rank != (black ? 7 : 0))
    1362:	471d                	li	a4,7
    1364:	00ef9c63          	bne	t6,a4,137c <chessboard_try_generated_move+0x1b6>
  if (file == 0)
    1368:	220f0363          	beqz	t5,158e <chessboard_try_generated_move+0x3c8>
  if (file == 7)
    136c:	ff9f0713          	addi	a4,t5,-7
    1370:	00173713          	seqz	a4,a4
    1374:	070a                	slli	a4,a4,0x2
        (uint8_t)~rook_castling_right(move.rank, move.file, opponent);
    1376:	fff74713          	not	a4,a4
    child.flags &=
    137a:	8ff9                	and	a5,a5,a4
  unsigned mask = CHESS_PIECE_MASK << shift;
    137c:	473d                	li	a4,15
    137e:	01071733          	sll	a4,a4,a6
    1382:	04f10e23          	sb	a5,92(sp)
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    1386:	fff74713          	not	a4,a4
  const uint8_t placed =
    138a:	000b0663          	beqz	s6,1396 <chessboard_try_generated_move+0x1d0>
    138e:	012b66b3          	or	a3,s6,s2
    1392:	00f6fb93          	andi	s7,a3,15
    1396:	015107b3          	add	a5,sp,s5
    139a:	03c7c603          	lbu	a2,60(a5)
  unsigned shifted_piece = (piece & CHESS_PIECE_MASK) << shift;
    139e:	010b9833          	sll	a6,s7,a6
  if (type == CHESS_KING
    13a2:	4699                	li	a3,6
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    13a4:	8f71                	and	a4,a4,a2
    13a6:	01076733          	or	a4,a4,a6
    13aa:	02e78e23          	sb	a4,60(a5)
    13ae:	f4d299e3          	bne	t0,a3,1300 <chessboard_try_generated_move+0x13a>
          ? square_attacked(&child, move.rank, move.file, opponent)
    13b2:	86a6                	mv	a3,s1
    13b4:	867a                	mv	a2,t5
    13b6:	85fe                	mv	a1,t6
    13b8:	1868                	addi	a0,sp,60
    13ba:	f7aff0ef          	jal	b34 <square_attacked>
    13be:	b7a1                	j	1306 <chessboard_try_generated_move+0x140>
    const int file_change = move.file - from_file;
    13c0:	41cf0733          	sub	a4,t5,t3
    if (file_change == 2 || file_change == -2) {
    13c4:	00270613          	addi	a2,a4,2
    13c8:	9a6d                	andi	a2,a2,-5
    13ca:	ea69                	bnez	a2,149c <chessboard_try_generated_move+0x2d6>
      const int rook_file = file_change > 0 ? 7 : 0;
    13cc:	00172893          	slti	a7,a4,1
    13d0:	411008b3          	neg	a7,a7
    13d4:	ff98f893          	andi	a7,a7,-7
      if (square_attacked(cb, from_rank, from_file, opponent) ||
    13d8:	8536                	mv	a0,a3
      const int rook_file = file_change > 0 ? 7 : 0;
    13da:	98f6                	add	a7,a7,t4
      if (square_attacked(cb, from_rank, from_file, opponent) ||
    13dc:	86a6                	mv	a3,s1
    13de:	8672                	mv	a2,t3
    13e0:	85a2                	mv	a1,s0
    13e2:	ce3e                	sw	a5,28(sp)
    13e4:	cc16                	sw	t0,24(sp)
    13e6:	c47a                	sw	t5,8(sp)
    13e8:	ca42                	sw	a6,20(sp)
    13ea:	c87e                	sw	t6,16(sp)
    13ec:	c272                	sw	t3,4(sp)
      const int rook_file = file_change > 0 ? 7 : 0;
    13ee:	c646                	sw	a7,12(sp)
      if (square_attacked(cb, from_rank, from_file, opponent) ||
    13f0:	f44ff0ef          	jal	b34 <square_attacked>
    13f4:	c51d                	beqz	a0,1422 <chessboard_try_generated_move+0x25c>
    13f6:	442a                	lw	s0,136(sp)
    13f8:	449a                	lw	s1,132(sp)
    13fa:	490a                	lw	s2,128(sp)
    13fc:	59f6                	lw	s3,124(sp)
    13fe:	5a66                	lw	s4,120(sp)
    1400:	5ad6                	lw	s5,116(sp)
    1402:	5b46                	lw	s6,112(sp)
    1404:	5bb6                	lw	s7,108(sp)
    1406:	5c26                	lw	s8,104(sp)
    1408:	5c96                	lw	s9,100(sp)
    140a:	b3c5                	j	11ea <chessboard_try_generated_move+0x24>
    140c:	fdc7c703          	lbu	a4,-36(a5)
  unsigned shifted_piece = (piece & CHESS_PIECE_MASK) << shift;
    1410:	010b9833          	sll	a6,s7,a6
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    1414:	00e3f733          	and	a4,t2,a4
    1418:	01076733          	or	a4,a4,a6
    141c:	fce78e23          	sb	a4,-36(a5)
  if (type == CHESS_KING
    1420:	b5c5                	j	1300 <chessboard_try_generated_move+0x13a>
      const int transit_file = (from_file + move.file) / 2;
    1422:	4f22                	lw	t5,8(sp)
    1424:	4e12                	lw	t3,4(sp)
          square_attacked(&child, from_rank, transit_file, opponent))
    1426:	85a2                	mv	a1,s0
    1428:	c22a                	sw	a0,4(sp)
      const int transit_file = (from_file + move.file) / 2;
    142a:	01cf0633          	add	a2,t5,t3
    142e:	8605                	srai	a2,a2,0x1
          square_attacked(&child, from_rank, transit_file, opponent))
    1430:	86a6                	mv	a3,s1
    1432:	1868                	addi	a0,sp,60
      const int transit_file = (from_file + move.file) / 2;
    1434:	d07a                	sw	t5,32(sp)
          square_attacked(&child, from_rank, transit_file, opponent))
    1436:	c432                	sw	a2,8(sp)
    1438:	efcff0ef          	jal	b34 <square_attacked>
      if (square_attacked(cb, from_rank, from_file, opponent) ||
    143c:	4712                	lw	a4,4(sp)
    143e:	ee0514e3          	bnez	a0,1326 <chessboard_try_generated_move+0x160>
  unsigned byte_index = rank * 4u + file / 2u;
    1442:	48b2                	lw	a7,12(sp)
    1444:	4622                	lw	a2,8(sp)
  unsigned mask = CHESS_PIECE_MASK << shift;
    1446:	43bd                	li	t2,15
  unsigned byte_index = rank * 4u + file / 2u;
    1448:	0018d693          	srli	a3,a7,0x1
    144c:	96e2                	add	a3,a3,s8
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    144e:	968a                	add	a3,a3,sp
  unsigned shift = (file & 1u) * 4u;
    1450:	0018f713          	andi	a4,a7,1
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    1454:	03c6c583          	lbu	a1,60(a3)
  unsigned shift = (file & 1u) * 4u;
    1458:	070a                	slli	a4,a4,0x2
  unsigned mask = CHESS_PIECE_MASK << shift;
    145a:	00e39733          	sll	a4,t2,a4
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    145e:	fff74713          	not	a4,a4
    1462:	8f6d                	and	a4,a4,a1
  unsigned byte_index = rank * 4u + file / 2u;
    1464:	00165593          	srli	a1,a2,0x1
    1468:	95e2                	add	a1,a1,s8
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    146a:	02e68e23          	sb	a4,60(a3)
    146e:	958a                	add	a1,a1,sp
  unsigned shift = (file & 1u) * 4u;
    1470:	00167713          	andi	a4,a2,1
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    1474:	03c5c503          	lbu	a0,60(a1)
  unsigned shift = (file & 1u) * 4u;
    1478:	070a                	slli	a4,a4,0x2
  unsigned mask = CHESS_PIECE_MASK << shift;
    147a:	00e396b3          	sll	a3,t2,a4
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    147e:	fff6c693          	not	a3,a3
  unsigned shifted_piece = (piece & CHESS_PIECE_MASK) << shift;
    1482:	00496613          	ori	a2,s2,4
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    1486:	8ee9                	and	a3,a3,a0
  unsigned shifted_piece = (piece & CHESS_PIECE_MASK) << shift;
    1488:	00e61733          	sll	a4,a2,a4
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    148c:	47f2                	lw	a5,28(sp)
    148e:	42e2                	lw	t0,24(sp)
    1490:	4852                	lw	a6,20(sp)
    1492:	4fc2                	lw	t6,16(sp)
    1494:	5f02                	lw	t5,32(sp)
    1496:	8f55                	or	a4,a4,a3
    1498:	02e58e23          	sb	a4,60(a1)
    const unsigned rights =
    149c:	0079f713          	andi	a4,s3,7
            : CHESS_CASTLE_BLACK_KINGSIDE | CHESS_CASTLE_BLACK_QUEENSIDE;
    14a0:	02090d63          	beqz	s2,14da <chessboard_try_generated_move+0x314>
    child.flags &= (uint8_t)~rights;
    14a4:	9bcd                	andi	a5,a5,-13
    14a6:	04f10e23          	sb	a5,92(sp)
  if ((captured & CHESS_TYPE_MASK) == CHESS_ROOK)
    14aa:	4691                	li	a3,4
    14ac:	04d70a63          	beq	a4,a3,1500 <chessboard_try_generated_move+0x33a>
  unsigned mask = CHESS_PIECE_MASK << shift;
    14b0:	46bd                	li	a3,15
    14b2:	010696b3          	sll	a3,a3,a6
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    14b6:	109c                	addi	a5,sp,96
    14b8:	fff6c693          	not	a3,a3
    14bc:	97d6                	add	a5,a5,s5
  const uint8_t placed =
    14be:	0a0b0663          	beqz	s6,156a <chessboard_try_generated_move+0x3a4>
    14c2:	fdc7c603          	lbu	a2,-36(a5)
    14c6:	012b6733          	or	a4,s6,s2
  unsigned shifted_piece = (piece & CHESS_PIECE_MASK) << shift;
    14ca:	8b3d                	andi	a4,a4,15
    14cc:	01071733          	sll	a4,a4,a6
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    14d0:	8ef1                	and	a3,a3,a2
    14d2:	8f55                	or	a4,a4,a3
    14d4:	fce78e23          	sb	a4,-36(a5)
  if (type == CHESS_KING
    14d8:	bde9                	j	13b2 <chessboard_try_generated_move+0x1ec>
    child.flags &= (uint8_t)~rights;
    14da:	9bf1                	andi	a5,a5,-4
    14dc:	04f10e23          	sb	a5,92(sp)
  if ((captured & CHESS_TYPE_MASK) == CHESS_ROOK)
    14e0:	4691                	li	a3,4
    14e2:	fcd717e3          	bne	a4,a3,14b0 <chessboard_try_generated_move+0x2ea>
    14e6:	bdb5                	j	1362 <chessboard_try_generated_move+0x19c>
  if (rank != (black ? 7 : 0))
    14e8:	09d41c63          	bne	s0,t4,1580 <chessboard_try_generated_move+0x3ba>
  if (file == 0)
    14ec:	0a0e0363          	beqz	t3,1592 <chessboard_try_generated_move+0x3cc>
  if (file == 7)
    14f0:	088e0763          	beq	t3,s0,157e <chessboard_try_generated_move+0x3b8>
    child.flags &= (uint8_t)~rook_castling_right(from_rank, from_file, color);
    14f4:	04f10e23          	sb	a5,92(sp)
    child.flags &=
    14f8:	0ff7f793          	zext.b	a5,a5
  if ((captured & CHESS_TYPE_MASK) == CHESS_ROOK)
    14fc:	de5711e3          	bne	a4,t0,12de <chessboard_try_generated_move+0x118>
  if (rank != (black ? 7 : 0))
    1500:	e60f9ee3          	bnez	t6,137c <chessboard_try_generated_move+0x1b6>
  if (file == 0)
    1504:	080f0363          	beqz	t5,158a <chessboard_try_generated_move+0x3c4>
  if (file == 7)
    1508:	ff9f0713          	addi	a4,t5,-7
    150c:	00173713          	seqz	a4,a4
        (uint8_t)~rook_castling_right(move.rank, move.file, opponent);
    1510:	fff74713          	not	a4,a4
    child.flags &=
    1514:	8ff9                	and	a5,a5,a4
    1516:	b59d                	j	137c <chessboard_try_generated_move+0x1b6>
    const int rank_change = move.rank - from_rank;
    1518:	408f8733          	sub	a4,t6,s0
    if (rank_change == 2 || rank_change == -2)
    151c:	0709                	addi	a4,a4,2
    151e:	9b6d                	andi	a4,a4,-5
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    1520:	00f9f693          	andi	a3,s3,15
    1524:	e709                	bnez	a4,152e <chessboard_try_generated_move+0x368>
      child.ep = (uint8_t)(CHESS_EN_PASSANT_BASE + (unsigned)from_file);
    1526:	ff8e0713          	addi	a4,t3,-8
    152a:	04e10ea3          	sb	a4,93(sp)
    if (move.file != from_file && captured == CHESS_EMPTY)
    152e:	41cf0733          	sub	a4,t5,t3
    1532:	00e03733          	snez	a4,a4
    1536:	0016b693          	seqz	a3,a3
    153a:	8f75                	and	a4,a4,a3
    153c:	d8070ce3          	beqz	a4,12d4 <chessboard_try_generated_move+0x10e>
  unsigned byte_index = rank * 4u + file / 2u;
    1540:	018c8733          	add	a4,s9,s8
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    1544:	970a                	add	a4,a4,sp
    1546:	03c74683          	lbu	a3,60(a4)
    154a:	00d3f6b3          	and	a3,t2,a3
    154e:	02d70e23          	sb	a3,60(a4)
  if ((captured & CHESS_TYPE_MASK) == CHESS_ROOK)
    1552:	b371                	j	12de <chessboard_try_generated_move+0x118>
    child.flags &=
    1554:	05c14783          	lbu	a5,92(sp)
  if (rank != (black ? 7 : 0))
    1558:	fa0914e3          	bnez	s2,1500 <chessboard_try_generated_move+0x33a>
    155c:	b519                	j	1362 <chessboard_try_generated_move+0x19c>
    child.flags &= (uint8_t)~rook_castling_right(from_rank, from_file, color);
    155e:	9bf5                	andi	a5,a5,-3
    1560:	04f10e23          	sb	a5,92(sp)
  if ((captured & CHESS_TYPE_MASK) == CHESS_ROOK)
    1564:	d6571de3          	bne	a4,t0,12de <chessboard_try_generated_move+0x118>
    1568:	bbed                	j	1362 <chessboard_try_generated_move+0x19c>
    156a:	fdc7c703          	lbu	a4,-36(a5)
  unsigned shifted_piece = (piece & CHESS_PIECE_MASK) << shift;
    156e:	010b9833          	sll	a6,s7,a6
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    1572:	8ef9                	and	a3,a3,a4
    1574:	0106e6b3          	or	a3,a3,a6
    1578:	fcd78e23          	sb	a3,-36(a5)
  if (type == CHESS_KING
    157c:	bd1d                	j	13b2 <chessboard_try_generated_move+0x1ec>
    child.flags &= (uint8_t)~rook_castling_right(from_rank, from_file, color);
    157e:	9bed                	andi	a5,a5,-5
    1580:	04f10e23          	sb	a5,92(sp)
  if ((captured & CHESS_TYPE_MASK) == CHESS_ROOK)
    1584:	d4571de3          	bne	a4,t0,12de <chessboard_try_generated_move+0x118>
    1588:	bfa5                	j	1500 <chessboard_try_generated_move+0x33a>
    child.flags &=
    158a:	9bf5                	andi	a5,a5,-3
    158c:	bbc5                	j	137c <chessboard_try_generated_move+0x1b6>
    158e:	9bdd                	andi	a5,a5,-9
    1590:	b3f5                	j	137c <chessboard_try_generated_move+0x1b6>
    child.flags &= (uint8_t)~rook_castling_right(from_rank, from_file, color);
    1592:	ff77f693          	andi	a3,a5,-9
    1596:	04d10e23          	sb	a3,92(sp)
  if ((captured & CHESS_TYPE_MASK) == CHESS_ROOK)
    159a:	d45712e3          	bne	a4,t0,12de <chessboard_try_generated_move+0x118>
    child.flags &=
    159e:	05c14783          	lbu	a5,92(sp)
    15a2:	bfb9                	j	1500 <chessboard_try_generated_move+0x33a>
    child.flags &= (uint8_t)~rook_castling_right(from_rank, from_file, color);
    15a4:	9bf9                	andi	a5,a5,-2
    15a6:	bf6d                	j	1560 <chessboard_try_generated_move+0x39a>

000015a8 <chessboard_move_is_irreversible>:
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    15a8:	058a                	slli	a1,a1,0x2
  unsigned byte_index = rank * 4u + file / 2u;
    15aa:	00165793          	srli	a5,a2,0x1

bool chessboard_move_is_irreversible(const struct chessboard *before,
                                     int from_rank, int from_file,
                                     struct chess_move move,
                                     const struct chessboard *after) {
    15ae:	1141                	addi	sp,sp,-16
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    15b0:	95aa                	add	a1,a1,a0
    15b2:	c636                	sw	a3,12(sp)
    15b4:	95be                	add	a1,a1,a5
    15b6:	0005c783          	lbu	a5,0(a1)
  unsigned shift = (file & 1u) * 4u;
    15ba:	8a05                	andi	a2,a2,1
    15bc:	060a                	slli	a2,a2,0x2
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    15be:	40c7d7b3          	sra	a5,a5,a2
                           CHESS_CASTLE_WHITE_QUEENSIDE |
                           CHESS_CASTLE_BLACK_KINGSIDE |
                           CHESS_CASTLE_BLACK_QUEENSIDE;
  return (piece_at(before, from_rank, from_file) & CHESS_TYPE_MASK) ==
             CHESS_PAWN ||
         piece_at(before, move.rank, move.file) != CHESS_EMPTY ||
    15c2:	8b9d                	andi	a5,a5,7
    15c4:	4685                	li	a3,1
    15c6:	02d78363          	beq	a5,a3,15ec <chessboard_move_is_irreversible+0x44>
  return chessboard_get_piece(cb, (unsigned)rank, (unsigned)file);
    15ca:	00c10783          	lb	a5,12(sp)
         piece_at(before, move.rank, move.file) != CHESS_EMPTY ||
    15ce:	00d10683          	lb	a3,13(sp)
    15d2:	078a                	slli	a5,a5,0x2
  unsigned byte_index = rank * 4u + file / 2u;
    15d4:	0016d613          	srli	a2,a3,0x1
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    15d8:	97aa                	add	a5,a5,a0
    15da:	97b2                	add	a5,a5,a2
    15dc:	0007c783          	lbu	a5,0(a5)
  unsigned shift = (file & 1u) * 4u;
    15e0:	8a85                	andi	a3,a3,1
    15e2:	068a                	slli	a3,a3,0x2
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    15e4:	40d7d7b3          	sra	a5,a5,a3
             CHESS_PAWN ||
    15e8:	8bbd                	andi	a5,a5,15
    15ea:	c781                	beqz	a5,15f2 <chessboard_move_is_irreversible+0x4a>
                                     const struct chessboard *after) {
    15ec:	4505                	li	a0,1
         ((before->flags ^ after->flags) & castling) != 0;
}
    15ee:	0141                	addi	sp,sp,16
    15f0:	8082                	ret
         ((before->flags ^ after->flags) & castling) != 0;
    15f2:	02054503          	lbu	a0,32(a0)
    15f6:	02074783          	lbu	a5,32(a4)
}
    15fa:	0141                	addi	sp,sp,16
         ((before->flags ^ after->flags) & castling) != 0;
    15fc:	8d3d                	xor	a0,a0,a5
         piece_at(before, move.rank, move.file) != CHESS_EMPTY ||
    15fe:	893d                	andi	a0,a0,15
    1600:	00a03533          	snez	a0,a0
}
    1604:	8082                	ret

00001606 <chessboard_hash>:
  return chessboard_hash(&canonical);
}

uint64_t chessboard_hash(const struct chessboard *cb) {
  const uint64_t prime = UINT64_C(0x100000001b3);
  uint64_t key = UINT64_C(0xcbf29ce484222325);
    1606:	842227b7          	lui	a5,0x84222
    160a:	cbf2a737          	lui	a4,0xcbf2a
    160e:	86aa                	mv	a3,a0
    1610:	02050893          	addi	a7,a0,32
    1614:	32578793          	addi	a5,a5,805 # 84222325 <_stack_top+0x74212325>
    1618:	ce470713          	addi	a4,a4,-796 # cbf29ce4 <_stack_top+0xbbf19ce4>

  /* FNV-1a over the 32 packed piece bytes and two position-state bytes. */
  for (size_t i = 0; i < sizeof cb->squares; ++i)
    key = (key ^ cb->squares[i]) * prime;
    161c:	1b300593          	li	a1,435
    1620:	0006c803          	lbu	a6,0(a3)
    1624:	02b70633          	mul	a2,a4,a1
  for (size_t i = 0; i < sizeof cb->squares; ++i)
    1628:	0685                	addi	a3,a3,1
    key = (key ^ cb->squares[i]) * prime;
    162a:	00f847b3          	xor	a5,a6,a5
    162e:	00879813          	slli	a6,a5,0x8
    1632:	02b7b733          	mulhu	a4,a5,a1
    1636:	9642                	add	a2,a2,a6
    1638:	02b787b3          	mul	a5,a5,a1
    163c:	9732                	add	a4,a4,a2
  for (size_t i = 0; i < sizeof cb->squares; ++i)
    163e:	fed891e3          	bne	a7,a3,1620 <chessboard_hash+0x1a>
  const unsigned position_flags =
      CHESS_CASTLE_WHITE_KINGSIDE | CHESS_CASTLE_WHITE_QUEENSIDE |
      CHESS_CASTLE_BLACK_KINGSIDE | CHESS_CASTLE_BLACK_QUEENSIDE |
      CHESS_BLACK_TO_MOVE;
  const unsigned ep = cb->ep >= CHESS_EN_PASSANT_BASE ? cb->ep : 0u;
  key = (key ^ (cb->flags & position_flags)) * prime;
    1642:	02054683          	lbu	a3,32(a0)
    1646:	1b300613          	li	a2,435
    164a:	02c70733          	mul	a4,a4,a2
    164e:	8afd                	andi	a3,a3,31
    1650:	8ebd                	xor	a3,a3,a5
    1652:	00869593          	slli	a1,a3,0x8
  const unsigned ep = cb->ep >= CHESS_EN_PASSANT_BASE ? cb->ep : 0u;
    1656:	02154303          	lbu	t1,33(a0)
    165a:	0f700793          	li	a5,247
  key = (key ^ ep) * prime;

  /* MurmurHash3's finalizer mixes bits before power-of-two table indexing. */
  key ^= key >> 33;
  key *= UINT64_C(0xff51afd7ed558ccd);
    165e:	ff51b537          	lui	a0,0xff51b
  key = (key ^ (cb->flags & position_flags)) * prime;
    1662:	02c6b833          	mulhu	a6,a3,a2
  const unsigned ep = cb->ep >= CHESS_EN_PASSANT_BASE ? cb->ep : 0u;
    1666:	0067b7b3          	sltu	a5,a5,t1
    166a:	40f007b3          	neg	a5,a5
    166e:	00f37333          	and	t1,t1,a5
  key = (key ^ (cb->flags & position_flags)) * prime;
    1672:	00b707b3          	add	a5,a4,a1
  key *= UINT64_C(0xff51afd7ed558ccd);
    1676:	ed5595b7          	lui	a1,0xed559
    167a:	ccd58593          	addi	a1,a1,-819 # ed558ccd <_stack_top+0xdd548ccd>
  key = (key ^ (cb->flags & position_flags)) * prime;
    167e:	02c686b3          	mul	a3,a3,a2
  key *= UINT64_C(0xff51afd7ed558ccd);
    1682:	fd750513          	addi	a0,a0,-41 # ff51afd7 <_stack_top+0xef50afd7>
  key ^= key >> 33;
  key *= UINT64_C(0xc4ceb9fe1a85ec53);
    1686:	c4cec8b7          	lui	a7,0xc4cec
  key = (key ^ (cb->flags & position_flags)) * prime;
    168a:	97c2                	add	a5,a5,a6
  key *= UINT64_C(0xc4ceb9fe1a85ec53);
    168c:	1a85f837          	lui	a6,0x1a85f
    1690:	c5380813          	addi	a6,a6,-941 # 1a85ec53 <_stack_top+0xa84ec53>
    1694:	9fe88893          	addi	a7,a7,-1538 # c4ceb9fe <_stack_top+0xb4cdb9fe>
  key = (key ^ ep) * prime;
    1698:	02c787b3          	mul	a5,a5,a2
    169c:	0066c6b3          	xor	a3,a3,t1
    16a0:	00869313          	slli	t1,a3,0x8
    16a4:	02c6b733          	mulhu	a4,a3,a2
    16a8:	979a                	add	a5,a5,t1
    16aa:	02c686b3          	mul	a3,a3,a2
    16ae:	97ba                	add	a5,a5,a4
  key ^= key >> 33;
    16b0:	0017d713          	srli	a4,a5,0x1
  key *= UINT64_C(0xff51afd7ed558ccd);
    16b4:	02b787b3          	mul	a5,a5,a1
  key ^= key >> 33;
    16b8:	8f35                	xor	a4,a4,a3
  key *= UINT64_C(0xff51afd7ed558ccd);
    16ba:	02a706b3          	mul	a3,a4,a0
    16be:	02b73633          	mulhu	a2,a4,a1
    16c2:	97b6                	add	a5,a5,a3
    16c4:	02b70733          	mul	a4,a4,a1
    16c8:	97b2                	add	a5,a5,a2
  key ^= key >> 33;
    16ca:	0017d513          	srli	a0,a5,0x1
  key *= UINT64_C(0xc4ceb9fe1a85ec53);
    16ce:	030785b3          	mul	a1,a5,a6
  key ^= key >> 33;
    16d2:	8d39                	xor	a0,a0,a4
  key *= UINT64_C(0xc4ceb9fe1a85ec53);
    16d4:	031507b3          	mul	a5,a0,a7
    16d8:	03053733          	mulhu	a4,a0,a6
    16dc:	95be                	add	a1,a1,a5
    16de:	03050533          	mul	a0,a0,a6
    16e2:	95ba                	add	a1,a1,a4
  return key ^ (key >> 33);
    16e4:	0015d793          	srli	a5,a1,0x1
}
    16e8:	8d3d                	xor	a0,a0,a5
    16ea:	8082                	ret

000016ec <chessboard_repetition_key>:
uint64_t chessboard_repetition_key(const struct chessboard *cb) {
    16ec:	7159                	addi	sp,sp,-112
    16ee:	d686                	sw	ra,108(sp)
    16f0:	d2a6                	sw	s1,100(sp)
  if (cb->ep == 0)
    16f2:	02154483          	lbu	s1,33(a0)
    16f6:	12048063          	beqz	s1,1816 <chessboard_repetition_key+0x12a>
  const int rank = black ? 3 : 4;
    16fa:	ccd2                	sw	s4,88(sp)
    16fc:	d4a2                	sw	s0,104(sp)
    16fe:	d0ca                	sw	s2,96(sp)
    1700:	cece                	sw	s3,92(sp)
    1702:	cad6                	sw	s5,84(sp)
    1704:	c8da                	sw	s6,80(sp)
    1706:	c6de                	sw	s7,76(sp)
    1708:	c4e2                	sw	s8,72(sp)
    170a:	02054783          	lbu	a5,32(a0)
  const int to_file = (int)cb->ep - (int)CHESS_EN_PASSANT_BASE;
    170e:	f0848a13          	addi	s4,s1,-248
  const int rank = black ? 3 : 4;
    1712:	8bc1                	andi	a5,a5,16
    1714:	e7ad                	bnez	a5,177e <chessboard_repetition_key+0x92>
    1716:	47c1                	li	a5,16
    1718:	4911                	li	s2,4
  const int to_rank = black ? 2 : 5;
    171a:	4995                	li	s3,5
  const uint8_t pawn = CHESS_PAWN | (black ? CHESS_BLACK : CHESS_WHITE);
    171c:	4b85                	li	s7,1
    171e:	f0748b13          	addi	s6,s1,-249
    1722:	842a                	mv	s0,a0
    1724:	00f50c33          	add	s8,a0,a5
    1728:	f0b48493          	addi	s1,s1,-245
    if (!on_board(rank, file) || piece_at(cb, rank, file) != pawn)
    172c:	4a9d                	li	s5,7
    172e:	016aef63          	bltu	s5,s6,174c <chessboard_repetition_key+0x60>
  unsigned byte_index = rank * 4u + file / 2u;
    1732:	001b5793          	srli	a5,s6,0x1
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    1736:	97e2                	add	a5,a5,s8
    1738:	0007c783          	lbu	a5,0(a5)
  unsigned shift = (file & 1u) * 4u;
    173c:	001b7713          	andi	a4,s6,1
    1740:	070a                	slli	a4,a4,0x2
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    1742:	40e7d7b3          	sra	a5,a5,a4
    1746:	8bbd                	andi	a5,a5,15
    1748:	04fb8063          	beq	s7,a5,1788 <chessboard_repetition_key+0x9c>
  for (int offset = -1; offset <= 1; offset += 2) {
    174c:	0b09                	addi	s6,s6,2
    174e:	fe9b10e3          	bne	s6,s1,172e <chessboard_repetition_key+0x42>
  struct chessboard canonical = *cb;
    1752:	85a2                	mv	a1,s0
    1754:	0868                	addi	a0,sp,28
    1756:	02200613          	li	a2,34
    175a:	0c8030ef          	jal	4822 <memcpy>
  return chessboard_hash(&canonical);
    175e:	0868                	addi	a0,sp,28
  canonical.ep = 0;
    1760:	02010ea3          	sb	zero,61(sp)
  return chessboard_hash(&canonical);
    1764:	354d                	jal	1606 <chessboard_hash>
}
    1766:	50b6                	lw	ra,108(sp)
    1768:	5426                	lw	s0,104(sp)
    176a:	5906                	lw	s2,96(sp)
    176c:	49f6                	lw	s3,92(sp)
    176e:	4a66                	lw	s4,88(sp)
    1770:	4ad6                	lw	s5,84(sp)
    1772:	4b46                	lw	s6,80(sp)
    1774:	4bb6                	lw	s7,76(sp)
    1776:	4c26                	lw	s8,72(sp)
    1778:	5496                	lw	s1,100(sp)
    177a:	6165                	addi	sp,sp,112
    177c:	8082                	ret
  const int rank = black ? 3 : 4;
    177e:	47b1                	li	a5,12
    1780:	490d                	li	s2,3
  const int to_rank = black ? 2 : 5;
    1782:	4989                	li	s3,2
  const uint8_t pawn = CHESS_PAWN | (black ? CHESS_BLACK : CHESS_WHITE);
    1784:	4ba5                	li	s7,9
    1786:	bf61                	j	171e <chessboard_repetition_key+0x32>
  return (struct chess_move){(int8_t)rank, (int8_t)file, promotion};
    1788:	01891813          	slli	a6,s2,0x18
    178c:	018b1893          	slli	a7,s6,0x18
    1790:	41885813          	srai	a6,a6,0x18
    1794:	4188d893          	srai	a7,a7,0x18
    1798:	4781                	li	a5,0
    179a:	a019                	j	17a0 <chessboard_repetition_key+0xb4>
    } while (candidate.rank >= 0);
    179c:	fa0848e3          	bltz	a6,174c <chessboard_repetition_key+0x60>
      candidate = get_new_move(cb, rank, file, candidate.rank, candidate.file,
    17a0:	8746                	mv	a4,a7
    17a2:	86c2                	mv	a3,a6
    17a4:	865a                	mv	a2,s6
    17a6:	85ca                	mv	a1,s2
    17a8:	8522                	mv	a0,s0
    17aa:	ccaff0ef          	jal	c74 <get_new_move>
    17ae:	00855793          	srli	a5,a0,0x8
    17b2:	01879893          	slli	a7,a5,0x18
    17b6:	01851813          	slli	a6,a0,0x18
    17ba:	4188d893          	srai	a7,a7,0x18
    17be:	41885813          	srai	a6,a6,0x18
      if (candidate.rank == to_rank && candidate.file == to_file &&
    17c2:	414886b3          	sub	a3,a7,s4
    17c6:	41380733          	sub	a4,a6,s3
      candidate = get_new_move(cb, rank, file, candidate.rank, candidate.file,
    17ca:	00f10ca3          	sb	a5,25(sp)
      if (candidate.rank == to_rank && candidate.file == to_file &&
    17ce:	0016b693          	seqz	a3,a3
      candidate = get_new_move(cb, rank, file, candidate.rank, candidate.file,
    17d2:	01055793          	srli	a5,a0,0x10
      if (candidate.rank == to_rank && candidate.file == to_file &&
    17d6:	00173713          	seqz	a4,a4
      candidate = get_new_move(cb, rank, file, candidate.rank, candidate.file,
    17da:	00f10d23          	sb	a5,26(sp)
    17de:	00a10c23          	sb	a0,24(sp)
      if (candidate.rank == to_rank && candidate.file == to_file &&
    17e2:	8f75                	and	a4,a4,a3
      candidate = get_new_move(cb, rank, file, candidate.rank, candidate.file,
    17e4:	0ff7f793          	zext.b	a5,a5
      if (candidate.rank == to_rank && candidate.file == to_file &&
    17e8:	db55                	beqz	a4,179c <chessboard_repetition_key+0xb0>
          chessboard_try_generated_move(cb, rank, file, candidate, NULL))
    17ea:	46e2                	lw	a3,24(sp)
    17ec:	4701                	li	a4,0
    17ee:	865a                	mv	a2,s6
    17f0:	85ca                	mv	a1,s2
    17f2:	8522                	mv	a0,s0
    17f4:	c642                	sw	a6,12(sp)
    17f6:	c446                	sw	a7,8(sp)
    17f8:	c23e                	sw	a5,4(sp)
    17fa:	32f1                	jal	11c6 <chessboard_try_generated_move>
      if (candidate.rank == to_rank && candidate.file == to_file &&
    17fc:	4792                	lw	a5,4(sp)
    17fe:	48a2                	lw	a7,8(sp)
    1800:	4832                	lw	a6,12(sp)
    1802:	dd59                	beqz	a0,17a0 <chessboard_repetition_key+0xb4>
        return chessboard_hash(cb);
    1804:	8522                	mv	a0,s0
    1806:	5906                	lw	s2,96(sp)
    1808:	5426                	lw	s0,104(sp)
    180a:	49f6                	lw	s3,92(sp)
    180c:	4a66                	lw	s4,88(sp)
    180e:	4ad6                	lw	s5,84(sp)
    1810:	4b46                	lw	s6,80(sp)
    1812:	4bb6                	lw	s7,76(sp)
    1814:	4c26                	lw	s8,72(sp)
}
    1816:	50b6                	lw	ra,108(sp)
    1818:	5496                	lw	s1,100(sp)
    181a:	6165                	addi	sp,sp,112
        return chessboard_hash(cb);
    181c:	b3ed                	j	1606 <chessboard_hash>

0000181e <turn_stop_reason>:
  return (uint64_t)previous * growth <=
         (uint64_t)remaining_ms * older * 4u / 5u;
}

static search_stop_reason turn_stop_reason(void) {
  if (time_moving >= turn_budget_ms)
    181e:	8281a683          	lw	a3,-2008(gp) # 1000059c <time_moving>
    1822:	8201a783          	lw	a5,-2016(gp) # 10000594 <turn_budget_ms>
    return STOP_DEADLINE;
    1826:	4505                	li	a0,1
  if (time_moving >= turn_budget_ms)
    1828:	0cf6f463          	bgeu	a3,a5,18f0 <turn_stop_reason+0xd2>
  if (turn.stable_depths >= STABLE_DEPTHS &&
    182c:	10006737          	lui	a4,0x10006
    1830:	ac870713          	addi	a4,a4,-1336 # 10005ac8 <turn>
    1834:	574c                	lw	a1,44(a4)
    1836:	460d                	li	a2,3
    1838:	00b67e63          	bgeu	a2,a1,1854 <turn_stop_reason+0x36>
      time_moving >= turn_budget_ms * 4u / 5u)
    183c:	ccccd5b7          	lui	a1,0xccccd
    1840:	ccd58593          	addi	a1,a1,-819 # cccccccd <_stack_top+0xbccbcccd>
    1844:	00279613          	slli	a2,a5,0x2
    1848:	02b63633          	mulhu	a2,a2,a1
    return STOP_STABLE_MOVE;
    184c:	4509                	li	a0,2
      time_moving >= turn_budget_ms * 4u / 5u)
    184e:	8209                	srli	a2,a2,0x2
  if (turn.stable_depths >= STABLE_DEPTHS &&
    1850:	0ac6f063          	bgeu	a3,a2,18f0 <turn_stop_reason+0xd2>
  if (turn.iteration_pending &&
    1854:	03074603          	lbu	a2,48(a4)
    1858:	ce11                	beqz	a2,1874 <turn_stop_reason+0x56>
  const uint32_t previous = turn.iteration_ms[1];
    185a:	02472803          	lw	a6,36(a4)
  const uint32_t older = turn.iteration_ms[2];
    185e:	5708                	lw	a0,40(a4)
  const uint32_t recent = turn.iteration_ms[0];
    1860:	5318                	lw	a4,32(a4)
  if (older == 0 || previous == 0 || recent == 0)
    1862:	00183613          	seqz	a2,a6
    1866:	00153593          	seqz	a1,a0
    186a:	8dd1                	or	a1,a1,a2
    186c:	00173613          	seqz	a2,a4
    1870:	8e4d                	or	a2,a2,a1
    1872:	c219                	beqz	a2,1878 <turn_stop_reason+0x5a>
      !next_iteration_fits(turn_budget_ms - time_moving))
    return STOP_DEPTH_FORECAST;
  return SEARCH_CONTINUE;
    1874:	4501                	li	a0,0
    1876:	8082                	ret
  const uint32_t growth = recent > older ? recent : older;
    1878:	863a                	mv	a2,a4
    187a:	00a77363          	bgeu	a4,a0,1880 <turn_stop_reason+0x62>
    187e:	862a                	mv	a2,a0
      !next_iteration_fits(turn_budget_ms - time_moving))
    1880:	8f95                	sub	a5,a5,a3
         (uint64_t)remaining_ms * older * 4u / 5u;
    1882:	02a786b3          	mul	a3,a5,a0
    1886:	ccccd5b7          	lui	a1,0xccccd
    188a:	ccd58593          	addi	a1,a1,-819 # cccccccd <_stack_top+0xbccbcccd>
    188e:	ccccd8b7          	lui	a7,0xccccd
    1892:	ccc88893          	addi	a7,a7,-820 # cccccccc <_stack_top+0xbccbcccc>
    1896:	02a7b7b3          	mulhu	a5,a5,a0
    189a:	01e6d713          	srli	a4,a3,0x1e
    189e:	068a                	slli	a3,a3,0x2
  return (uint64_t)previous * growth <=
    18a0:	03063333          	mulhu	t1,a2,a6
         (uint64_t)remaining_ms * older * 4u / 5u;
    18a4:	078a                	slli	a5,a5,0x2
    18a6:	97ba                	add	a5,a5,a4
    18a8:	00f68733          	add	a4,a3,a5
    18ac:	00d73533          	sltu	a0,a4,a3
    18b0:	972a                	add	a4,a4,a0
    18b2:	02b73533          	mulhu	a0,a4,a1
  return (uint64_t)previous * growth <=
    18b6:	03060633          	mul	a2,a2,a6
         (uint64_t)remaining_ms * older * 4u / 5u;
    18ba:	00255813          	srli	a6,a0,0x2
    18be:	9971                	andi	a0,a0,-4
    18c0:	9542                	add	a0,a0,a6
    18c2:	8f09                	sub	a4,a4,a0
    18c4:	40e68733          	sub	a4,a3,a4
    18c8:	00e6b6b3          	sltu	a3,a3,a4
    18cc:	8f95                	sub	a5,a5,a3
    18ce:	02b787b3          	mul	a5,a5,a1
    18d2:	031706b3          	mul	a3,a4,a7
    18d6:	02b73533          	mulhu	a0,a4,a1
    18da:	97b6                	add	a5,a5,a3
    18dc:	02b70733          	mul	a4,a4,a1
    18e0:	97aa                	add	a5,a5,a0
  if (turn.iteration_pending &&
    18e2:	0067e663          	bltu	a5,t1,18ee <turn_stop_reason+0xd0>
    18e6:	f8f317e3          	bne	t1,a5,1874 <turn_stop_reason+0x56>
    18ea:	f8c775e3          	bgeu	a4,a2,1874 <turn_stop_reason+0x56>
    return STOP_DEPTH_FORECAST;
    18ee:	450d                	li	a0,3
}
    18f0:	8082                	ret

000018f2 <log_uint>:
static void log_uint(uint32_t value) {
    18f2:	1101                	addi	sp,sp,-32
    digits[count++] = (char)('0' + value % 10u);
    18f4:	ccccd5b7          	lui	a1,0xccccd
static void log_uint(uint32_t value) {
    18f8:	ca26                	sw	s1,20(sp)
    18fa:	ce06                	sw	ra,28(sp)
    18fc:	cc22                	sw	s0,24(sp)
    18fe:	c84a                	sw	s2,16(sp)
    digits[count++] = (char)('0' + value % 10u);
    1900:	ccd58593          	addi	a1,a1,-819 # cccccccd <_stack_top+0xbccbcccd>
  unsigned count = 0;
    1904:	4681                	li	a3,0
    1906:	0044                	addi	s1,sp,4
  } while (value != 0);
    1908:	4825                	li	a6,9
    digits[count++] = (char)('0' + value % 10u);
    190a:	02b537b3          	mulhu	a5,a0,a1
    190e:	0685                	addi	a3,a3,1
    1910:	862a                	mv	a2,a0
    1912:	00d48433          	add	s0,s1,a3
    1916:	838d                	srli	a5,a5,0x3
    1918:	00279713          	slli	a4,a5,0x2
    191c:	973e                	add	a4,a4,a5
    191e:	0706                	slli	a4,a4,0x1
    1920:	8d19                	sub	a0,a0,a4
    1922:	03050513          	addi	a0,a0,48
    1926:	fea40fa3          	sb	a0,-1(s0)
    value /= 10u;
    192a:	853e                	mv	a0,a5
  } while (value != 0);
    192c:	fcc86fe3          	bltu	a6,a2,190a <log_uint+0x18>
    log_byte(digits[--count]);
    1930:	fff44903          	lbu	s2,-1(s0)
  uart_putc((char)0xAAu);
    1934:	0aa00513          	li	a0,170
    1938:	6d1010ef          	jal	3808 <uart_putc>
  uart_putc(byte);
    193c:	854a                	mv	a0,s2
  while (count != 0)
    193e:	147d                	addi	s0,s0,-1
  uart_putc(byte);
    1940:	6c9010ef          	jal	3808 <uart_putc>
  while (count != 0)
    1944:	fe8496e3          	bne	s1,s0,1930 <log_uint+0x3e>
}
    1948:	40f2                	lw	ra,28(sp)
    194a:	4462                	lw	s0,24(sp)
    194c:	44d2                	lw	s1,20(sp)
    194e:	4942                	lw	s2,16(sp)
    1950:	6105                	addi	sp,sp,32
    1952:	8082                	ret

00001954 <log_move.isra.0>:
static void log_move(alpha_beta_move move) {
    1954:	1101                	addi	sp,sp,-32
    1956:	cc22                	sw	s0,24(sp)
    1958:	842a                	mv	s0,a0
  uart_putc((char)0xAAu);
    195a:	0aa00513          	li	a0,170
static void log_move(alpha_beta_move move) {
    195e:	c03a                	sw	a4,0(sp)
    1960:	ce06                	sw	ra,28(sp)
    1962:	c432                	sw	a2,8(sp)
    1964:	c236                	sw	a3,4(sp)
    1966:	c62e                	sw	a1,12(sp)
  uart_putc((char)0xAAu);
    1968:	6a1010ef          	jal	3808 <uart_putc>
  log_byte((char)('a' + move.from_file));
    196c:	45b2                	lw	a1,12(sp)
    196e:	06158593          	addi	a1,a1,97
  uart_putc(byte);
    1972:	0ff5f513          	zext.b	a0,a1
    1976:	693010ef          	jal	3808 <uart_putc>
  uart_putc((char)0xAAu);
    197a:	0aa00513          	li	a0,170
    197e:	68b010ef          	jal	3808 <uart_putc>
  log_byte((char)('1' + move.from_rank));
    1982:	03140513          	addi	a0,s0,49
  uart_putc(byte);
    1986:	0ff57513          	zext.b	a0,a0
    198a:	67f010ef          	jal	3808 <uart_putc>
  uart_putc((char)0xAAu);
    198e:	0aa00513          	li	a0,170
    1992:	677010ef          	jal	3808 <uart_putc>
  log_byte((char)('a' + move.to.file));
    1996:	4692                	lw	a3,4(sp)
    1998:	06168693          	addi	a3,a3,97
  uart_putc(byte);
    199c:	0ff6f513          	zext.b	a0,a3
    19a0:	669010ef          	jal	3808 <uart_putc>
  uart_putc((char)0xAAu);
    19a4:	0aa00513          	li	a0,170
    19a8:	661010ef          	jal	3808 <uart_putc>
  log_byte((char)('1' + move.to.rank));
    19ac:	4622                	lw	a2,8(sp)
    19ae:	03160613          	addi	a2,a2,49
  uart_putc(byte);
    19b2:	0ff67513          	zext.b	a0,a2
    19b6:	653010ef          	jal	3808 <uart_putc>
  if (move.to.promotion >= CHESS_KNIGHT && move.to.promotion <= CHESS_QUEEN)
    19ba:	4702                	lw	a4,0(sp)
    19bc:	468d                	li	a3,3
    19be:	ffe70793          	addi	a5,a4,-2
    19c2:	0ff7f793          	zext.b	a5,a5
    19c6:	00f6f663          	bgeu	a3,a5,19d2 <log_move.isra.0+0x7e>
}
    19ca:	40f2                	lw	ra,28(sp)
    19cc:	4462                	lw	s0,24(sp)
    19ce:	6105                	addi	sp,sp,32
    19d0:	8082                	ret
    log_byte(promotions[move.to.promotion]);
    19d2:	6799                	lui	a5,0x6
    19d4:	8e478793          	addi	a5,a5,-1820 # 58e4 <promotions.2>
    19d8:	97ba                	add	a5,a5,a4
    19da:	0007c783          	lbu	a5,0(a5)
  uart_putc((char)0xAAu);
    19de:	0aa00513          	li	a0,170
    log_byte(promotions[move.to.promotion]);
    19e2:	843e                	mv	s0,a5
  uart_putc((char)0xAAu);
    19e4:	625010ef          	jal	3808 <uart_putc>
  uart_putc(byte);
    19e8:	8522                	mv	a0,s0
}
    19ea:	4462                	lw	s0,24(sp)
    19ec:	40f2                	lw	ra,28(sp)
    19ee:	6105                	addi	sp,sp,32
  uart_putc(byte);
    19f0:	6190106f          	j	3808 <uart_putc>

000019f4 <start_turn_clock>:
  if (time_seconds <= 0)
    19f4:	0ca05163          	blez	a0,1ab6 <start_turn_clock+0xc2>
    gametime = time_seconds > INT_MAX / 1000 ? INT_MAX : time_seconds * 1000;
    19f8:	0020c7b7          	lui	a5,0x20c
    19fc:	49b78793          	addi	a5,a5,1179 # 20c49b <_data_load_start+0x206b73>
    1a00:	06a7cf63          	blt	a5,a0,1a7e <start_turn_clock+0x8a>
    1a04:	3e800793          	li	a5,1000
    1a08:	02f50533          	mul	a0,a0,a5
  move_to_play = (alpha_beta_result){0};
    1a0c:	100067b7          	lui	a5,0x10006
    1a10:	ac878793          	addi	a5,a5,-1336 # 10005ac8 <turn>
}

uint32_t estimate_max_think_time(void) {
  const uint32_t clock_remaining = gametime > 0 ? (uint32_t)gametime : 0u;
  const uint32_t reserved = RESERVE_TIME + SUBMISSION_MARGIN;
  if (clock_remaining <= reserved)
    1a14:	6705                	lui	a4,0x1
  move_to_play = (alpha_beta_result){0};
    1a16:	0207aa23          	sw	zero,52(a5)
    1a1a:	0207ac23          	sw	zero,56(a5)
    gametime = 0;
    1a1e:	82a1ac23          	sw	a0,-1992(gp) # 100005ac <gametime>
  move_to_play = (alpha_beta_result){0};
    1a22:	0207ae23          	sw	zero,60(a5)
    1a26:	0407a023          	sw	zero,64(a5)
    1a2a:	0407a223          	sw	zero,68(a5)
    1a2e:	0407a423          	sw	zero,72(a5)
  last_update_gametime = now_ms;
    1a32:	82b1aa23          	sw	a1,-1996(gp) # 100005a8 <last_update_gametime>
  time_moving = 0;
    1a36:	8201a423          	sw	zero,-2008(gp) # 1000059c <time_moving>
  move_ready = false;
    1a3a:	82018223          	sb	zero,-2012(gp) # 10000598 <move_ready>
  if (clock_remaining <= reserved)
    1a3e:	8ca70713          	addi	a4,a4,-1846 # 8ca <start_alpha_beta_with_history+0x84>
    1a42:	0aa75263          	bge	a4,a0,1ae6 <start_turn_clock+0xf2>
    return 0;

  const uint32_t usable_time = clock_remaining - reserved;
  const uint32_t moves_left = num_moves < 41 ? (uint32_t)(61 - num_moves) : 20u;
    1a46:	82c1a703          	lw	a4,-2004(gp) # 100005a0 <num_moves>
  const uint32_t usable_time = clock_remaining - reserved;
    1a4a:	f3650513          	addi	a0,a0,-202
  const uint32_t moves_left = num_moves < 41 ? (uint32_t)(61 - num_moves) : 20u;
    1a4e:	02800693          	li	a3,40
  const uint32_t usable_time = clock_remaining - reserved;
    1a52:	80050513          	addi	a0,a0,-2048
  const uint32_t moves_left = num_moves < 41 ? (uint32_t)(61 - num_moves) : 20u;
    1a56:	47d1                	li	a5,20
    1a58:	00e6c563          	blt	a3,a4,1a62 <start_turn_clock+0x6e>
    1a5c:	03d00793          	li	a5,61
    1a60:	8f99                	sub	a5,a5,a4
  const uint32_t hard_ms = 3u * (usable_time / moves_left);
    1a62:	02f55533          	divu	a0,a0,a5
  return hard_ms < MAX_THINK_TIME ? hard_ms : MAX_THINK_TIME;
    1a66:	673d                	lui	a4,0xf
    1a68:	a6070713          	addi	a4,a4,-1440 # ea60 <_data_load_start+0x9138>
  const uint32_t hard_ms = 3u * (usable_time / moves_left);
    1a6c:	00151793          	slli	a5,a0,0x1
    1a70:	97aa                	add	a5,a5,a0
  return hard_ms < MAX_THINK_TIME ? hard_ms : MAX_THINK_TIME;
    1a72:	00f77363          	bgeu	a4,a5,1a78 <start_turn_clock+0x84>
    1a76:	87ba                	mv	a5,a4
  turn_budget_ms = estimate_max_think_time();
    1a78:	82f1a023          	sw	a5,-2016(gp) # 10000594 <turn_budget_ms>
}
    1a7c:	8082                	ret
    gametime = 0;
    1a7e:	80000537          	lui	a0,0x80000
  move_to_play = (alpha_beta_result){0};
    1a82:	100067b7          	lui	a5,0x10006
    1a86:	ac878793          	addi	a5,a5,-1336 # 10005ac8 <turn>
    gametime = 0;
    1a8a:	157d                	addi	a0,a0,-1 # 7fffffff <_stack_top+0x6ffeffff>
    1a8c:	82a1ac23          	sw	a0,-1992(gp) # 100005ac <gametime>
  move_to_play = (alpha_beta_result){0};
    1a90:	0207aa23          	sw	zero,52(a5)
    1a94:	0207ac23          	sw	zero,56(a5)
    1a98:	0207ae23          	sw	zero,60(a5)
    1a9c:	0407a023          	sw	zero,64(a5)
    1aa0:	0407a223          	sw	zero,68(a5)
    1aa4:	0407a423          	sw	zero,72(a5)
  last_update_gametime = now_ms;
    1aa8:	82b1aa23          	sw	a1,-1996(gp) # 100005a8 <last_update_gametime>
  time_moving = 0;
    1aac:	8201a423          	sw	zero,-2008(gp) # 1000059c <time_moving>
  move_ready = false;
    1ab0:	82018223          	sb	zero,-2012(gp) # 10000598 <move_ready>
  if (clock_remaining <= reserved)
    1ab4:	bf49                	j	1a46 <start_turn_clock+0x52>
  move_to_play = (alpha_beta_result){0};
    1ab6:	100067b7          	lui	a5,0x10006
    1aba:	ac878793          	addi	a5,a5,-1336 # 10005ac8 <turn>
    1abe:	0207aa23          	sw	zero,52(a5)
    1ac2:	0207ac23          	sw	zero,56(a5)
    1ac6:	0207ae23          	sw	zero,60(a5)
    1aca:	0407a023          	sw	zero,64(a5)
    1ace:	0407a223          	sw	zero,68(a5)
    1ad2:	0407a423          	sw	zero,72(a5)
    gametime = 0;
    1ad6:	8201ac23          	sw	zero,-1992(gp) # 100005ac <gametime>
  last_update_gametime = now_ms;
    1ada:	82b1aa23          	sw	a1,-1996(gp) # 100005a8 <last_update_gametime>
  time_moving = 0;
    1ade:	8201a423          	sw	zero,-2008(gp) # 1000059c <time_moving>
  move_ready = false;
    1ae2:	82018223          	sb	zero,-2012(gp) # 10000598 <move_ready>
    return 0;
    1ae6:	4781                	li	a5,0
  turn_budget_ms = estimate_max_think_time();
    1ae8:	82f1a023          	sw	a5,-2016(gp) # 10000594 <turn_budget_ms>
}
    1aec:	8082                	ret

00001aee <log_result.isra.0>:
static void log_result(alpha_beta_result result) {
    1aee:	1101                	addi	sp,sp,-32
    1af0:	cc22                	sw	s0,24(sp)
    1af2:	c64e                	sw	s3,12(sp)
  while (*text)
    1af4:	6415                	lui	s0,0x5
    1af6:	6995                	lui	s3,0x5
static void log_result(alpha_beta_result result) {
    1af8:	ca26                	sw	s1,20(sp)
    1afa:	c84a                	sw	s2,16(sp)
    1afc:	c452                	sw	s4,8(sp)
    1afe:	c256                	sw	s5,4(sp)
    1b00:	c05a                	sw	s6,0(sp)
    1b02:	ce06                	sw	ra,28(sp)
    1b04:	8a2a                	mv	s4,a0
    1b06:	8aae                	mv	s5,a1
    1b08:	8932                	mv	s2,a2
    1b0a:	8b36                	mv	s6,a3
  while (*text)
    1b0c:	5dc40413          	addi	s0,s0,1500 # 55dc <king.2+0x14>
    1b10:	5e398993          	addi	s3,s3,1507 # 55e3 <king.2+0x1b>
    1b14:	02000493          	li	s1,32
  uart_putc((char)0xAAu);
    1b18:	0aa00513          	li	a0,170
    1b1c:	4ed010ef          	jal	3808 <uart_putc>
  uart_putc(byte);
    1b20:	8526                	mv	a0,s1
    log_byte(*text++);
    1b22:	0405                	addi	s0,s0,1
  uart_putc(byte);
    1b24:	4e5010ef          	jal	3808 <uart_putc>
  while (*text)
    1b28:	00044483          	lbu	s1,0(s0)
    1b2c:	ff3416e3          	bne	s0,s3,1b18 <log_result.isra.0+0x2a>
  log_uint((uint32_t)result.depth);
    1b30:	854a                	mv	a0,s2
    1b32:	6415                	lui	s0,0x5
    1b34:	6995                	lui	s3,0x5
    1b36:	3b75                	jal	18f2 <log_uint>
    1b38:	5e440413          	addi	s0,s0,1508 # 55e4 <king.2+0x1c>
    1b3c:	5ea98993          	addi	s3,s3,1514 # 55ea <king.2+0x22>
  while (*text)
    1b40:	02000493          	li	s1,32
  uart_putc((char)0xAAu);
    1b44:	0aa00513          	li	a0,170
    1b48:	4c1010ef          	jal	3808 <uart_putc>
  uart_putc(byte);
    1b4c:	8526                	mv	a0,s1
    log_byte(*text++);
    1b4e:	0405                	addi	s0,s0,1
  uart_putc(byte);
    1b50:	4b9010ef          	jal	3808 <uart_putc>
  while (*text)
    1b54:	00044483          	lbu	s1,0(s0)
    1b58:	ff3416e3          	bne	s0,s3,1b44 <log_result.isra.0+0x56>
  if (result.has_move)
    1b5c:	060b0063          	beqz	s6,1bbc <log_result.isra.0+0xce>
    log_move(result.move);
    1b60:	00aa4703          	lbu	a4,10(s4)
    1b64:	009a0683          	lb	a3,9(s4)
    1b68:	008a0603          	lb	a2,8(s4)
    1b6c:	004a2583          	lw	a1,4(s4)
    1b70:	000a2503          	lw	a0,0(s4)
    1b74:	33c5                	jal	1954 <log_move.isra.0>
  while (*text)
    1b76:	6415                	lui	s0,0x5
    1b78:	6995                	lui	s3,0x5
    1b7a:	5f440413          	addi	s0,s0,1524 # 55f4 <king.2+0x2c>
    1b7e:	5fe98993          	addi	s3,s3,1534 # 55fe <king.2+0x36>
    1b82:	02000493          	li	s1,32
  uart_putc((char)0xAAu);
    1b86:	0aa00513          	li	a0,170
    1b8a:	47f010ef          	jal	3808 <uart_putc>
  uart_putc(byte);
    1b8e:	8526                	mv	a0,s1
    log_byte(*text++);
    1b90:	0405                	addi	s0,s0,1
  uart_putc(byte);
    1b92:	477010ef          	jal	3808 <uart_putc>
  while (*text)
    1b96:	00044483          	lbu	s1,0(s0)
    1b9a:	ff3416e3          	bne	s0,s3,1b86 <log_result.isra.0+0x98>
  if (result.depth == 0) {
    1b9e:	04090f63          	beqz	s2,1bfc <log_result.isra.0+0x10e>
    log_uint((uint32_t)result.score);
    1ba2:	8556                	mv	a0,s5
  } else if (result.score < 0) {
    1ba4:	040ac163          	bltz	s5,1be6 <log_result.isra.0+0xf8>
}
    1ba8:	4462                	lw	s0,24(sp)
    1baa:	40f2                	lw	ra,28(sp)
    1bac:	44d2                	lw	s1,20(sp)
    1bae:	4942                	lw	s2,16(sp)
    1bb0:	49b2                	lw	s3,12(sp)
    1bb2:	4a22                	lw	s4,8(sp)
    1bb4:	4a92                	lw	s5,4(sp)
    1bb6:	4b02                	lw	s6,0(sp)
    1bb8:	6105                	addi	sp,sp,32
    log_uint((uint32_t)result.score);
    1bba:	bb25                	j	18f2 <log_uint>
  if (result.has_move)
    1bbc:	6415                	lui	s0,0x5
    1bbe:	6995                	lui	s3,0x5
    1bc0:	5ec40413          	addi	s0,s0,1516 # 55ec <king.2+0x24>
    1bc4:	5f098993          	addi	s3,s3,1520 # 55f0 <king.2+0x28>
  while (*text)
    1bc8:	06e00493          	li	s1,110
  uart_putc((char)0xAAu);
    1bcc:	0aa00513          	li	a0,170
    1bd0:	439010ef          	jal	3808 <uart_putc>
  uart_putc(byte);
    1bd4:	8526                	mv	a0,s1
    log_byte(*text++);
    1bd6:	0405                	addi	s0,s0,1
  uart_putc(byte);
    1bd8:	431010ef          	jal	3808 <uart_putc>
  while (*text)
    1bdc:	00044483          	lbu	s1,0(s0)
    1be0:	ff3416e3          	bne	s0,s3,1bcc <log_result.isra.0+0xde>
    1be4:	bf49                	j	1b76 <log_result.isra.0+0x88>
  uart_putc((char)0xAAu);
    1be6:	0aa00513          	li	a0,170
    1bea:	41f010ef          	jal	3808 <uart_putc>
  uart_putc(byte);
    1bee:	02d00513          	li	a0,45
    1bf2:	417010ef          	jal	3808 <uart_putc>
    log_uint(0u - (uint32_t)result.score);
    1bf6:	41500533          	neg	a0,s5
    1bfa:	b77d                	j	1ba8 <log_result.isra.0+0xba>
  if (result.depth == 0) {
    1bfc:	6415                	lui	s0,0x5
    1bfe:	6915                	lui	s2,0x5
    1c00:	60040413          	addi	s0,s0,1536 # 5600 <king.2+0x38>
    1c04:	60390913          	addi	s2,s2,1539 # 5603 <king.2+0x3b>
  while (*text)
    1c08:	06e00493          	li	s1,110
  uart_putc((char)0xAAu);
    1c0c:	0aa00513          	li	a0,170
    1c10:	3f9010ef          	jal	3808 <uart_putc>
  uart_putc(byte);
    1c14:	8526                	mv	a0,s1
    log_byte(*text++);
    1c16:	0405                	addi	s0,s0,1
  uart_putc(byte);
    1c18:	3f1010ef          	jal	3808 <uart_putc>
  while (*text)
    1c1c:	00044483          	lbu	s1,0(s0)
    1c20:	ff2416e3          	bne	s0,s2,1c0c <log_result.isra.0+0x11e>
}
    1c24:	40f2                	lw	ra,28(sp)
    1c26:	4462                	lw	s0,24(sp)
    1c28:	44d2                	lw	s1,20(sp)
    1c2a:	4942                	lw	s2,16(sp)
    1c2c:	49b2                	lw	s3,12(sp)
    1c2e:	4a22                	lw	s4,8(sp)
    1c30:	4a92                	lw	s5,4(sp)
    1c32:	4b02                	lw	s6,0(sp)
    1c34:	6105                	addi	sp,sp,32
    1c36:	8082                	ret

00001c38 <advance_reply_search>:
static uint32_t advance_reply_search(uint32_t now_ms) {
    1c38:	7119                	addi	sp,sp,-128
    1c3a:	dca2                	sw	s0,120(sp)
  if (turn.iteration_pending) {
    1c3c:	10006437          	lui	s0,0x10006
    1c40:	ac840413          	addi	s0,s0,-1336 # 10005ac8 <turn>
    1c44:	03044783          	lbu	a5,48(s0)
static uint32_t advance_reply_search(uint32_t now_ms) {
    1c48:	de86                	sw	ra,124(sp)
  if (turn.iteration_pending) {
    1c4a:	c781                	beqz	a5,1c52 <advance_reply_search+0x1a>
    turn.iteration_started_ms = now_ms;
    1c4c:	cc48                	sw	a0,28(s0)
    turn.iteration_pending = false;
    1c4e:	02040823          	sb	zero,48(s0)
  turn.status = run_next_step();
    1c52:	ce1fe0ef          	jal	932 <run_next_step>
    1c56:	cc08                	sw	a0,24(s0)
static uint32_t clock_ms(void) { return (uint32_t)TIMER_TO_MS(read_time()); }
    1c58:	66a010ef          	jal	32c2 <read_time>
    1c5c:	6661                	lui	a2,0x18
    1c5e:	6a060613          	addi	a2,a2,1696 # 186a0 <_data_load_start+0x12d78>
    1c62:	4681                	li	a3,0
    1c64:	547010ef          	jal	39aa <__udivdi3>
  if ((!my_move || now_ms - last_update_gametime <= turn_budget_ms) &&
    1c68:	83c1c703          	lbu	a4,-1988(gp) # 100005b0 <my_move>
static uint32_t clock_ms(void) { return (uint32_t)TIMER_TO_MS(read_time()); }
    1c6c:	87aa                	mv	a5,a0
  if ((!my_move || now_ms - last_update_gametime <= turn_budget_ms) &&
    1c6e:	cb09                	beqz	a4,1c80 <advance_reply_search+0x48>
    1c70:	8341a703          	lw	a4,-1996(gp) # 100005a8 <last_update_gametime>
    1c74:	8201a683          	lw	a3,-2016(gp) # 10000594 <turn_budget_ms>
    1c78:	40e50733          	sub	a4,a0,a4
    1c7c:	00e6ef63          	bltu	a3,a4,1c9a <advance_reply_search+0x62>
      get_alpha_beta_result(&result) && result.depth > turn.best.depth) {
    1c80:	1808                	addi	a0,sp,48
    1c82:	c63e                	sw	a5,12(sp)
    1c84:	c75fe0ef          	jal	8f8 <get_alpha_beta_result>
  if ((!my_move || now_ms - last_update_gametime <= turn_budget_ms) &&
    1c88:	47b2                	lw	a5,12(sp)
    1c8a:	c901                	beqz	a0,1c9a <advance_reply_search+0x62>
      get_alpha_beta_result(&result) && result.depth > turn.best.depth) {
    1c8c:	4686                	lw	a3,64(sp)
    1c8e:	4818                	lw	a4,16(s0)
    1c90:	d6ce                	sw	s3,108(sp)
    1c92:	89b6                	mv	s3,a3
    1c94:	00d74863          	blt	a4,a3,1ca4 <advance_reply_search+0x6c>
    1c98:	59b6                	lw	s3,108(sp)
}
    1c9a:	50f6                	lw	ra,124(sp)
    1c9c:	5466                	lw	s0,120(sp)
    1c9e:	853e                	mv	a0,a5
    1ca0:	6109                	addi	sp,sp,128
    1ca2:	8082                	ret
    1ca4:	4516                	lw	a0,68(sp)
    1ca6:	58f2                	lw	a7,60(sp)
    1ca8:	56c2                	lw	a3,48(sp)
    1caa:	5752                	lw	a4,52(sp)
    1cac:	5862                	lw	a6,56(sp)
    1cae:	ceaa                	sw	a0,92(sp)
  const bool stable = turn.best.has_move && result.has_move &&
    1cb0:	01444583          	lbu	a1,20(s0)
    1cb4:	04414503          	lbu	a0,68(sp)
    1cb8:	d4d2                	sw	s4,104(sp)
    1cba:	d0da                	sw	s6,96(sp)
    record_iteration(result, now_ms);
    1cbc:	daa6                	sw	s1,116(sp)
    1cbe:	d8ca                	sw	s2,112(sp)
    1cc0:	d2d6                	sw	s5,100(sp)
    1cc2:	ccce                	sw	s3,88(sp)
    1cc4:	c4b6                	sw	a3,72(sp)
    1cc6:	c6ba                	sw	a4,76(sp)
    1cc8:	c8c2                	sw	a6,80(sp)
    1cca:	cac6                	sw	a7,84(sp)
    1ccc:	8b46                	mv	s6,a7
  const bool stable = turn.best.has_move && result.has_move &&
    1cce:	8a2a                	mv	s4,a0
    1cd0:	c199                	beqz	a1,1cd6 <advance_reply_search+0x9e>
    1cd2:	0e051f63          	bnez	a0,1dd0 <advance_reply_search+0x198>
  turn.stable_depths = stable ? turn.stable_depths + 1u : 1u;
    1cd6:	4705                	li	a4,1
  turn.iteration_ms[0] = now_ms - turn.iteration_started_ms;
    1cd8:	4c54                	lw	a3,28(s0)
  turn.iteration_ms[1] = turn.iteration_ms[0];
    1cda:	02042e83          	lw	t4,32(s0)
  turn.iteration_ms[2] = turn.iteration_ms[1];
    1cde:	02442e03          	lw	t3,36(s0)
  turn.iteration_ms[0] = now_ms - turn.iteration_started_ms;
    1ce2:	8f95                	sub	a5,a5,a3
  turn.best = result;
    1ce4:	4326                	lw	t1,72(sp)
    1ce6:	48b6                	lw	a7,76(sp)
    1ce8:	4846                	lw	a6,80(sp)
    1cea:	4556                	lw	a0,84(sp)
    1cec:	45e6                	lw	a1,88(sp)
    1cee:	46f6                	lw	a3,92(sp)
  turn.stable_depths = stable ? turn.stable_depths + 1u : 1u;
    1cf0:	d458                	sw	a4,44(s0)
  log_iteration(my_move ? "own" : "ponder", turn.iteration_ms[0], result);
    1cf2:	83c1c703          	lbu	a4,-1988(gp) # 100005b0 <my_move>
  turn.iteration_ms[0] = now_ms - turn.iteration_started_ms;
    1cf6:	8abe                	mv	s5,a5
    1cf8:	d01c                	sw	a5,32(s0)
  turn.iteration_pending = true;
    1cfa:	4785                	li	a5,1
  turn.iteration_ms[1] = turn.iteration_ms[0];
    1cfc:	03d42223          	sw	t4,36(s0)
  turn.iteration_ms[2] = turn.iteration_ms[1];
    1d00:	03c42423          	sw	t3,40(s0)
  turn.best = result;
    1d04:	00642023          	sw	t1,0(s0)
    1d08:	01142223          	sw	a7,4(s0)
    1d0c:	01042423          	sw	a6,8(s0)
    1d10:	c448                	sw	a0,12(s0)
    1d12:	c80c                	sw	a1,16(s0)
    1d14:	c854                	sw	a3,20(s0)
  turn.iteration_pending = true;
    1d16:	02f40823          	sb	a5,48(s0)
  log_iteration(my_move ? "own" : "ponder", turn.iteration_ms[0], result);
    1d1a:	c74d                	beqz	a4,1dc4 <advance_reply_search+0x18c>
    1d1c:	6415                	lui	s0,0x5
    1d1e:	60c40413          	addi	s0,s0,1548 # 560c <king.2+0x44>
    1d22:	06f00793          	li	a5,111
    1d26:	4626                	lw	a2,72(sp)
    1d28:	46b6                	lw	a3,76(sp)
    1d2a:	4746                	lw	a4,80(sp)
    1d2c:	d232                	sw	a2,36(sp)
    1d2e:	d436                	sw	a3,40(sp)
    1d30:	d63a                	sw	a4,44(sp)
  uart_putc((char)0xAAu);
    1d32:	0aa00513          	li	a0,170
    1d36:	c63e                	sw	a5,12(sp)
    1d38:	2d1010ef          	jal	3808 <uart_putc>
  uart_putc(byte);
    1d3c:	4532                	lw	a0,12(sp)
    log_byte(*text++);
    1d3e:	0405                	addi	s0,s0,1
  uart_putc(byte);
    1d40:	2c9010ef          	jal	3808 <uart_putc>
  while (*text)
    1d44:	00044783          	lbu	a5,0(s0)
    1d48:	f7ed                	bnez	a5,1d32 <advance_reply_search+0xfa>
    1d4a:	6415                	lui	s0,0x5
    1d4c:	6795                	lui	a5,0x5
    1d4e:	61040413          	addi	s0,s0,1552 # 5610 <king.2+0x48>
    1d52:	61e78913          	addi	s2,a5,1566 # 561e <king.2+0x56>
    1d56:	02000493          	li	s1,32
  uart_putc((char)0xAAu);
    1d5a:	0aa00513          	li	a0,170
    1d5e:	2ab010ef          	jal	3808 <uart_putc>
  uart_putc(byte);
    1d62:	8526                	mv	a0,s1
    log_byte(*text++);
    1d64:	0405                	addi	s0,s0,1
  uart_putc(byte);
    1d66:	2a3010ef          	jal	3808 <uart_putc>
  while (*text)
    1d6a:	00044783          	lbu	a5,0(s0)
    1d6e:	84be                	mv	s1,a5
    1d70:	ff2415e3          	bne	s0,s2,1d5a <advance_reply_search+0x122>
  log_uint(elapsed_ms);
    1d74:	8556                	mv	a0,s5
    1d76:	3eb5                	jal	18f2 <log_uint>
  log_result(result);
    1d78:	57b2                	lw	a5,44(sp)
    1d7a:	5812                	lw	a6,36(sp)
    1d7c:	5722                	lw	a4,40(sp)
    1d7e:	86d2                	mv	a3,s4
    1d80:	864e                	mv	a2,s3
    1d82:	85da                	mv	a1,s6
    1d84:	0808                	addi	a0,sp,16
    1d86:	cc3e                	sw	a5,24(sp)
    1d88:	c842                	sw	a6,16(sp)
    1d8a:	ca3a                	sw	a4,20(sp)
    1d8c:	338d                	jal	1aee <log_result.isra.0>
  uart_putc((char)0xAAu);
    1d8e:	0aa00513          	li	a0,170
    1d92:	277010ef          	jal	3808 <uart_putc>
  uart_putc(byte);
    1d96:	4529                	li	a0,10
    1d98:	271010ef          	jal	3808 <uart_putc>
static uint32_t clock_ms(void) { return (uint32_t)TIMER_TO_MS(read_time()); }
    1d9c:	526010ef          	jal	32c2 <read_time>
    1da0:	6661                	lui	a2,0x18
    1da2:	6a060613          	addi	a2,a2,1696 # 186a0 <_data_load_start+0x12d78>
    1da6:	4681                	li	a3,0
    1da8:	403010ef          	jal	39aa <__udivdi3>
}
    1dac:	50f6                	lw	ra,124(sp)
    1dae:	5466                	lw	s0,120(sp)
static uint32_t clock_ms(void) { return (uint32_t)TIMER_TO_MS(read_time()); }
    1db0:	87aa                	mv	a5,a0
    1db2:	54d6                	lw	s1,116(sp)
    1db4:	5946                	lw	s2,112(sp)
    1db6:	59b6                	lw	s3,108(sp)
    1db8:	5a26                	lw	s4,104(sp)
    1dba:	5a96                	lw	s5,100(sp)
    1dbc:	5b06                	lw	s6,96(sp)
}
    1dbe:	853e                	mv	a0,a5
    1dc0:	6109                	addi	sp,sp,128
    1dc2:	8082                	ret
  log_iteration(my_move ? "own" : "ponder", turn.iteration_ms[0], result);
    1dc4:	6415                	lui	s0,0x5
    1dc6:	60440413          	addi	s0,s0,1540 # 5604 <king.2+0x3c>
    1dca:	07000793          	li	a5,112
    1dce:	bfa1                	j	1d26 <advance_reply_search+0xee>
  return a.from_rank == b.from_rank && a.from_file == b.from_file &&
    1dd0:	00442883          	lw	a7,4(s0)
    1dd4:	00042803          	lw	a6,0(s0)
  return a.rank == b.rank && a.file == b.file && a.promotion == b.promotion;
    1dd8:	00840503          	lb	a0,8(s0)
    1ddc:	03810e03          	lb	t3,56(sp)
    1de0:	00940583          	lb	a1,9(s0)
    1de4:	03910303          	lb	t1,57(sp)
  return a.from_rank == b.from_rank && a.from_file == b.from_file &&
    1de8:	40d80833          	sub	a6,a6,a3
    1dec:	41170733          	sub	a4,a4,a7
  return a.rank == b.rank && a.file == b.file && a.promotion == b.promotion;
    1df0:	00a44683          	lbu	a3,10(s0)
    1df4:	03a14883          	lbu	a7,58(sp)
  return a.from_rank == b.from_rank && a.from_file == b.from_file &&
    1df8:	00183813          	seqz	a6,a6
    1dfc:	00173713          	seqz	a4,a4
  return a.rank == b.rank && a.file == b.file && a.promotion == b.promotion;
    1e00:	41c50533          	sub	a0,a0,t3
  return a.from_rank == b.from_rank && a.from_file == b.from_file &&
    1e04:	00e87733          	and	a4,a6,a4
  return a.rank == b.rank && a.file == b.file && a.promotion == b.promotion;
    1e08:	00153513          	seqz	a0,a0
    1e0c:	406585b3          	sub	a1,a1,t1
    1e10:	8d79                	and	a0,a0,a4
    1e12:	0015b593          	seqz	a1,a1
    1e16:	41168733          	sub	a4,a3,a7
    1e1a:	00173713          	seqz	a4,a4
    1e1e:	00a5f6b3          	and	a3,a1,a0
    1e22:	8f75                	and	a4,a4,a3
    1e24:	ea0709e3          	beqz	a4,1cd6 <advance_reply_search+0x9e>
  turn.stable_depths = stable ? turn.stable_depths + 1u : 1u;
    1e28:	5458                	lw	a4,44(s0)
    1e2a:	0705                	addi	a4,a4,1
    1e2c:	b575                	j	1cd8 <advance_reply_search+0xa0>

00001e2e <finish_turn>:
static void finish_turn(search_stop_reason reason) {
    1e2e:	7115                	addi	sp,sp,-224
    1e30:	c5d2                	sw	s4,200(sp)
    1e32:	cf86                	sw	ra,220(sp)
    1e34:	10006a37          	lui	s4,0x10006
    1e38:	cda2                	sw	s0,216(sp)
    1e3a:	cba6                	sw	s1,212(sp)
    1e3c:	c9ca                	sw	s2,208(sp)
    1e3e:	c7ce                	sw	s3,204(sp)
    1e40:	c3d6                	sw	s5,196(sp)
    1e42:	df5e                	sw	s7,188(sp)
    1e44:	d76e                	sw	s11,172(sp)
    1e46:	ce2a                	sw	a0,28(sp)
      reason == STOP_DEPTH_FORECAST ? log_next_depth_ms() : 0u;
    1e48:	478d                	li	a5,3
    1e4a:	ac8a0a13          	addi	s4,s4,-1336 # 10005ac8 <turn>
    1e4e:	1af50563          	beq	a0,a5,1ff8 <finish_turn+0x1ca>
  const uint32_t forecast_ms =
    1e52:	d602                	sw	zero,44(sp)
  alpha_beta_result result = turn.best;
    1e54:	008a2783          	lw	a5,8(s4)
    1e58:	00ca2703          	lw	a4,12(s4)
    1e5c:	010a2403          	lw	s0,16(s4)
    1e60:	d6be                	sw	a5,108(sp)
    1e62:	014a2783          	lw	a5,20(s4)
    1e66:	014a4903          	lbu	s2,20(s4)
    1e6a:	004a2d83          	lw	s11,4(s4)
    1e6e:	dcbe                	sw	a5,120(sp)
    1e70:	000a2783          	lw	a5,0(s4)
    1e74:	d03a                	sw	a4,32(sp)
    1e76:	d222                	sw	s0,36(sp)
    1e78:	c63e                	sw	a5,12(sp)
    1e7a:	008a0783          	lb	a5,8(s4)
    1e7e:	d8ba                	sw	a4,112(sp)
    1e80:	daa2                	sw	s0,116(sp)
    1e82:	ca3e                	sw	a5,20(sp)
    1e84:	009a0783          	lb	a5,9(s4)
  if (result.has_move &&
    1e88:	8bca                	mv	s7,s2
  alpha_beta_result result = turn.best;
    1e8a:	cc3e                	sw	a5,24(sp)
    1e8c:	00aa4783          	lbu	a5,10(s4)
    1e90:	c83e                	sw	a5,16(sp)
  cancel_alpha_beta();
    1e92:	8cffe0ef          	jal	760 <cancel_alpha_beta>
  turn = (turn_search){0};
    1e96:	000a2023          	sw	zero,0(s4)
    1e9a:	000a2223          	sw	zero,4(s4)
    1e9e:	000a2423          	sw	zero,8(s4)
    1ea2:	000a2623          	sw	zero,12(s4)
    1ea6:	000a2823          	sw	zero,16(s4)
    1eaa:	000a2a23          	sw	zero,20(s4)
    1eae:	000a2c23          	sw	zero,24(s4)
    1eb2:	000a2e23          	sw	zero,28(s4)
    1eb6:	020a2023          	sw	zero,32(s4)
    1eba:	020a2223          	sw	zero,36(s4)
    1ebe:	020a2423          	sw	zero,40(s4)
    1ec2:	020a2623          	sw	zero,44(s4)
    1ec6:	020a2823          	sw	zero,48(s4)
  if (result.depth == 0)
    1eca:	1c040263          	beqz	s0,208e <finish_turn+0x260>
  const alpha_beta_move move = result.move;
    1ece:	47d2                	lw	a5,20(sp)
    1ed0:	46b2                	lw	a3,12(sp)
    1ed2:	d4ee                	sw	s11,104(sp)
    1ed4:	06f10623          	sb	a5,108(sp)
    1ed8:	47e2                	lw	a5,24(sp)
    1eda:	d2b6                	sw	a3,100(sp)
    1edc:	c6b6                	sw	a3,76(sp)
    1ede:	06f106a3          	sb	a5,109(sp)
    1ee2:	47c2                	lw	a5,16(sp)
    1ee4:	c8ee                	sw	s11,80(sp)
    1ee6:	06f10723          	sb	a5,110(sp)
    1eea:	5736                	lw	a4,108(sp)
  my_move = false;
    1eec:	82018e23          	sb	zero,-1988(gp) # 100005b0 <my_move>
  const alpha_beta_move move = result.move;
    1ef0:	caba                	sw	a4,84(sp)
  if (result.has_move &&
    1ef2:	360b9a63          	bnez	s7,2266 <finish_turn+0x438>
  log_text(result.has_move ? "play reason=" : "stop reason=");
    1ef6:	6415                	lui	s0,0x5
    game_started = false;
    1ef8:	82018823          	sb	zero,-2000(gp) # 100005a4 <game_started>
  log_text(result.has_move ? "play reason=" : "stop reason=");
    1efc:	62040413          	addi	s0,s0,1568 # 5620 <king.2+0x58>
    game_started = false;
    1f00:	07300913          	li	s2,115
    1f04:	4481                	li	s1,0
    1f06:	03010a93          	addi	s5,sp,48
    1f0a:	5696                	lw	a3,100(sp)
    1f0c:	5726                	lw	a4,104(sp)
    1f0e:	57b6                	lw	a5,108(sp)
    1f10:	ccb6                	sw	a3,88(sp)
    1f12:	ceba                	sw	a4,92(sp)
    1f14:	d0be                	sw	a5,96(sp)
  uart_putc((char)0xAAu);
    1f16:	0aa00513          	li	a0,170
    1f1a:	0ef010ef          	jal	3808 <uart_putc>
  uart_putc(byte);
    1f1e:	854a                	mv	a0,s2
    log_byte(*text++);
    1f20:	0405                	addi	s0,s0,1
  uart_putc(byte);
    1f22:	0e7010ef          	jal	3808 <uart_putc>
  while (*text)
    1f26:	00044903          	lbu	s2,0(s0)
    1f2a:	fe0916e3          	bnez	s2,1f16 <finish_turn+0xe8>
  log_text(reasons[reason]);
    1f2e:	4772                	lw	a4,28(sp)
    1f30:	6795                	lui	a5,0x5
    1f32:	7b478793          	addi	a5,a5,1972 # 57b4 <reasons.0>
    1f36:	070a                	slli	a4,a4,0x2
    1f38:	97ba                	add	a5,a5,a4
    1f3a:	0007a903          	lw	s2,0(a5)
  while (*text)
    1f3e:	00094403          	lbu	s0,0(s2)
    1f42:	cc01                	beqz	s0,1f5a <finish_turn+0x12c>
  uart_putc((char)0xAAu);
    1f44:	0aa00513          	li	a0,170
    1f48:	0c1010ef          	jal	3808 <uart_putc>
  uart_putc(byte);
    1f4c:	8522                	mv	a0,s0
    log_byte(*text++);
    1f4e:	0905                	addi	s2,s2,1
  uart_putc(byte);
    1f50:	0b9010ef          	jal	3808 <uart_putc>
  while (*text)
    1f54:	00094403          	lbu	s0,0(s2)
    1f58:	f475                	bnez	s0,1f44 <finish_turn+0x116>
    1f5a:	6415                	lui	s0,0x5
    1f5c:	6995                	lui	s3,0x5
    1f5e:	64040413          	addi	s0,s0,1600 # 5640 <king.2+0x78>
    1f62:	64c98993          	addi	s3,s3,1612 # 564c <king.2+0x84>
    1f66:	02000913          	li	s2,32
  uart_putc((char)0xAAu);
    1f6a:	0aa00513          	li	a0,170
    1f6e:	09b010ef          	jal	3808 <uart_putc>
  uart_putc(byte);
    1f72:	854a                	mv	a0,s2
    log_byte(*text++);
    1f74:	0405                	addi	s0,s0,1
  uart_putc(byte);
    1f76:	093010ef          	jal	3808 <uart_putc>
  while (*text)
    1f7a:	00044903          	lbu	s2,0(s0)
    1f7e:	ff3416e3          	bne	s0,s3,1f6a <finish_turn+0x13c>
  log_uint(time_moving);
    1f82:	8281a503          	lw	a0,-2008(gp) # 1000059c <time_moving>
    1f86:	6415                	lui	s0,0x5
    1f88:	6995                	lui	s3,0x5
    1f8a:	32a5                	jal	18f2 <log_uint>
    1f8c:	65040413          	addi	s0,s0,1616 # 5650 <king.2+0x88>
    1f90:	65b98993          	addi	s3,s3,1627 # 565b <king.2+0x93>
  while (*text)
    1f94:	02000913          	li	s2,32
  uart_putc((char)0xAAu);
    1f98:	0aa00513          	li	a0,170
    1f9c:	06d010ef          	jal	3808 <uart_putc>
  uart_putc(byte);
    1fa0:	854a                	mv	a0,s2
    log_byte(*text++);
    1fa2:	0405                	addi	s0,s0,1
  uart_putc(byte);
    1fa4:	065010ef          	jal	3808 <uart_putc>
  while (*text)
    1fa8:	00044903          	lbu	s2,0(s0)
    1fac:	ff3416e3          	bne	s0,s3,1f98 <finish_turn+0x16a>
  log_uint(turn_budget_ms);
    1fb0:	8201a503          	lw	a0,-2016(gp) # 10000594 <turn_budget_ms>
    1fb4:	3a3d                	jal	18f2 <log_uint>
  if (reason == STOP_DEPTH_FORECAST) {
    1fb6:	4772                	lw	a4,28(sp)
    1fb8:	478d                	li	a5,3
    1fba:	1ef70063          	beq	a4,a5,219a <finish_turn+0x36c>
  log_result(result);
    1fbe:	4866                	lw	a6,88(sp)
    1fc0:	4776                	lw	a4,92(sp)
    1fc2:	5786                	lw	a5,96(sp)
    1fc4:	5612                	lw	a2,36(sp)
    1fc6:	5582                	lw	a1,32(sp)
    1fc8:	86a6                	mv	a3,s1
    1fca:	8556                	mv	a0,s5
    1fcc:	d842                	sw	a6,48(sp)
    1fce:	da3a                	sw	a4,52(sp)
    1fd0:	dc3e                	sw	a5,56(sp)
    1fd2:	3e31                	jal	1aee <log_result.isra.0>
  uart_putc((char)0xAAu);
    1fd4:	0aa00513          	li	a0,170
    1fd8:	031010ef          	jal	3808 <uart_putc>
  uart_putc(byte);
    1fdc:	4529                	li	a0,10
    1fde:	02b010ef          	jal	3808 <uart_putc>
}
    1fe2:	40fe                	lw	ra,220(sp)
    1fe4:	446e                	lw	s0,216(sp)
    1fe6:	44de                	lw	s1,212(sp)
    1fe8:	494e                	lw	s2,208(sp)
    1fea:	49be                	lw	s3,204(sp)
    1fec:	4a2e                	lw	s4,200(sp)
    1fee:	4a9e                	lw	s5,196(sp)
    1ff0:	5bfa                	lw	s7,188(sp)
    1ff2:	5dba                	lw	s11,172(sp)
    1ff4:	612d                	addi	sp,sp,224
    1ff6:	8082                	ret
  const uint32_t older = turn.iteration_ms[2];
    1ff8:	028a2703          	lw	a4,40(s4)
  const uint64_t divisor = (uint64_t)older * 4u;
    1ffc:	01e75913          	srli	s2,a4,0x1e
    2000:	00271493          	slli	s1,a4,0x2
  if (divisor == 0)
    2004:	0124e7b3          	or	a5,s1,s2
    2008:	e40785e3          	beqz	a5,1e52 <finish_turn+0x24>
  const uint32_t growth = recent > older ? recent : older;
    200c:	020a2783          	lw	a5,32(s4)
    2010:	1ae7ed63          	bltu	a5,a4,21ca <finish_turn+0x39c>
  const uint64_t cost = (uint64_t)turn.iteration_ms[1] * growth;
    2014:	024a2703          	lw	a4,36(s4)
  const uint64_t whole = cost / divisor;
    2018:	8626                	mv	a2,s1
    201a:	86ca                	mv	a3,s2
  const uint64_t cost = (uint64_t)turn.iteration_ms[1] * growth;
    201c:	02e78ab3          	mul	s5,a5,a4
    2020:	02e7b433          	mulhu	s0,a5,a4
  const uint64_t whole = cost / divisor;
    2024:	8556                	mv	a0,s5
    2026:	85a2                	mv	a1,s0
    2028:	183010ef          	jal	39aa <__udivdi3>
    202c:	89aa                	mv	s3,a0
  if (whole >= UINT32_MAX / 5u)
    202e:	22059963          	bnez	a1,2260 <finish_turn+0x432>
    2032:	333337b7          	lui	a5,0x33333
    2036:	33278793          	addi	a5,a5,818 # 33333332 <_stack_top+0x23323332>
    203a:	22a7e363          	bltu	a5,a0,2260 <finish_turn+0x432>
                    ((cost % divisor) * 5u + divisor - 1u) / divisor);
    203e:	8626                	mv	a2,s1
    2040:	86ca                	mv	a3,s2
    2042:	8556                	mv	a0,s5
    2044:	85a2                	mv	a1,s0
    2046:	46b010ef          	jal	3cb0 <__umoddi3>
    204a:	00251713          	slli	a4,a0,0x2
    204e:	01e55793          	srli	a5,a0,0x1e
    2052:	00259693          	slli	a3,a1,0x2
    2056:	96be                	add	a3,a3,a5
    2058:	00a707b3          	add	a5,a4,a0
    205c:	96ae                	add	a3,a3,a1
    205e:	fff48513          	addi	a0,s1,-1
    2062:	00e7b5b3          	sltu	a1,a5,a4
    2066:	0014b713          	seqz	a4,s1
    206a:	95b6                	add	a1,a1,a3
    206c:	40e90733          	sub	a4,s2,a4
    2070:	953e                	add	a0,a0,a5
    2072:	00f537b3          	sltu	a5,a0,a5
    2076:	95ba                	add	a1,a1,a4
    2078:	95be                	add	a1,a1,a5
    207a:	86ca                	mv	a3,s2
    207c:	8626                	mv	a2,s1
    207e:	12d010ef          	jal	39aa <__udivdi3>
  return (uint32_t)(whole * 5u +
    2082:	00299793          	slli	a5,s3,0x2
    2086:	97ce                	add	a5,a5,s3
    2088:	97aa                	add	a5,a5,a0
    208a:	d63e                	sw	a5,44(sp)
    208c:	b3e1                	j	1e54 <finish_turn+0x26>
    208e:	100069b7          	lui	s3,0x10006
            chess_history_occurrences(&played_positions,
    2092:	070a0793          	addi	a5,s4,112
    2096:	db66                	sw	s9,180(sp)
    2098:	c1da                	sw	s6,192(sp)
    209a:	dd62                	sw	s8,184(sp)
    209c:	d96a                	sw	s10,176(sp)
    209e:	b1498993          	addi	s3,s3,-1260 # 10005b14 <current_board>
  for (int square = 0; square < 64; ++square) {
    20a2:	d402                	sw	zero,40(sp)
  bool has_fallback = false;
    20a4:	4b81                	li	s7,0
            chess_history_occurrences(&played_positions,
    20a6:	c43e                	sw	a5,8(sp)
                                            candidate, &next) ||
    20a8:	4c85                	li	s9,1
    const int rank = square / 8;
    20aa:	57a2                	lw	a5,40(sp)
    struct chess_move candidate = {(int8_t)rank, (int8_t)file, CHESS_EMPTY};
    20ac:	4a81                	li	s5,0
    const int rank = square / 8;
    20ae:	4037d413          	srai	s0,a5,0x3
    struct chess_move candidate = {(int8_t)rank, (int8_t)file, CHESS_EMPTY};
    20b2:	01841913          	slli	s2,s0,0x18
    const int file = square % 8;
    20b6:	0077f493          	andi	s1,a5,7
    struct chess_move candidate = {(int8_t)rank, (int8_t)file, CHESS_EMPTY};
    20ba:	41895913          	srai	s2,s2,0x18
    20be:	8b26                	mv	s6,s1
      candidate = get_new_move(&current_board, rank, file, candidate.rank,
    20c0:	86ca                	mv	a3,s2
    20c2:	87d6                	mv	a5,s5
    20c4:	875a                	mv	a4,s6
    20c6:	8626                	mv	a2,s1
    20c8:	85a2                	mv	a1,s0
    20ca:	854e                	mv	a0,s3
    20cc:	ba9fe0ef          	jal	c74 <get_new_move>
    20d0:	01851913          	slli	s2,a0,0x18
    20d4:	00855693          	srli	a3,a0,0x8
    20d8:	01055793          	srli	a5,a0,0x10
      if (chessboard_try_generated_move(&current_board, rank, file, candidate,
    20dc:	18f8                	addi	a4,sp,124
      candidate = get_new_move(&current_board, rank, file, candidate.rank,
    20de:	04a10423          	sb	a0,72(sp)
    20e2:	41895913          	srai	s2,s2,0x18
    20e6:	04d104a3          	sb	a3,73(sp)
    20ea:	04f10523          	sb	a5,74(sp)
      if (chessboard_try_generated_move(&current_board, rank, file, candidate,
    20ee:	8626                	mv	a2,s1
    20f0:	85a2                	mv	a1,s0
    20f2:	854e                	mv	a0,s3
    20f4:	8c3a                	mv	s8,a4
      if (candidate.rank < 0)
    20f6:	04094863          	bltz	s2,2146 <finish_turn+0x318>
      if (chessboard_try_generated_move(&current_board, rank, file, candidate,
    20fa:	46a6                	lw	a3,72(sp)
      candidate = get_new_move(&current_board, rank, file, candidate.rank,
    20fc:	04910b03          	lb	s6,73(sp)
    2100:	0ff7fa93          	zext.b	s5,a5
      if (chessboard_try_generated_move(&current_board, rank, file, candidate,
    2104:	8c2ff0ef          	jal	11c6 <chessboard_try_generated_move>
    2108:	8d2a                	mv	s10,a0
        if (chessboard_move_is_irreversible(&current_board, rank, file,
    210a:	8762                	mv	a4,s8
    210c:	8626                	mv	a2,s1
    210e:	85a2                	mv	a1,s0
    2110:	854e                	mv	a0,s3
      if (chessboard_try_generated_move(&current_board, rank, file, candidate,
    2112:	fa0d07e3          	beqz	s10,20c0 <finish_turn+0x292>
        if (!has_fallback) {
    2116:	000b9763          	bnez	s7,2124 <finish_turn+0x2f6>
          *move = legal;
    211a:	c856                	sw	s5,16(sp)
    211c:	cc5a                	sw	s6,24(sp)
    211e:	ca4a                	sw	s2,20(sp)
    2120:	8da6                	mv	s11,s1
    2122:	c622                	sw	s0,12(sp)
        if (chessboard_move_is_irreversible(&current_board, rank, file,
    2124:	46a6                	lw	a3,72(sp)
    2126:	c82ff0ef          	jal	15a8 <chessboard_move_is_irreversible>
    212a:	872a                	mv	a4,a0
            chess_history_occurrences(&played_positions,
    212c:	18e8                	addi	a0,sp,124
        if (chessboard_move_is_irreversible(&current_board, rank, file,
    212e:	eb0d                	bnez	a4,2160 <finish_turn+0x332>
            chess_history_occurrences(&played_positions,
    2130:	dbcff0ef          	jal	16ec <chessboard_repetition_key>
    2134:	862e                	mv	a2,a1
    2136:	85aa                	mv	a1,a0
    2138:	4522                	lw	a0,8(sp)
    213a:	dfefe0ef          	jal	738 <chess_history_occurrences>
                                            candidate, &next) ||
    213e:	02acf163          	bgeu	s9,a0,2160 <finish_turn+0x332>
    2142:	8bea                	mv	s7,s10
    do {
    2144:	bfb5                	j	20c0 <finish_turn+0x292>
  for (int square = 0; square < 64; ++square) {
    2146:	57a2                	lw	a5,40(sp)
    2148:	04000713          	li	a4,64
    214c:	0785                	addi	a5,a5,1
    214e:	d43e                	sw	a5,40(sp)
    2150:	f4e79de3          	bne	a5,a4,20aa <finish_turn+0x27c>
    result.has_move = find_fallback_move(&result.move);
    2154:	4b0e                	lw	s6,192(sp)
    2156:	5c6a                	lw	s8,184(sp)
    2158:	5cda                	lw	s9,180(sp)
    215a:	5d4a                	lw	s10,176(sp)
    215c:	895e                	mv	s2,s7
    215e:	bb85                	j	1ece <finish_turn+0xa0>
  const alpha_beta_move move = result.move;
    2160:	07210623          	sb	s2,108(sp)
    2164:	076106a3          	sb	s6,109(sp)
    2168:	07510723          	sb	s5,110(sp)
    216c:	5736                	lw	a4,108(sp)
    216e:	4b0e                	lw	s6,192(sp)
    2170:	5cda                	lw	s9,180(sp)
    2172:	5d4a                	lw	s10,176(sp)
    2174:	d2a2                	sw	s0,100(sp)
    2176:	d4a6                	sw	s1,104(sp)
    2178:	c6a2                	sw	s0,76(sp)
    217a:	c8a6                	sw	s1,80(sp)
    217c:	caba                	sw	a4,84(sp)
  my_move = false;
    217e:	82018e23          	sb	zero,-1988(gp) # 100005b0 <my_move>
    result.has_move = find_fallback_move(&result.move);
    2182:	4905                	li	s2,1
      chessboard_try_generated_move(&current_board, move.from_rank,
    2184:	46d6                	lw	a3,84(sp)
    2186:	8626                	mv	a2,s1
    2188:	85a2                	mv	a1,s0
    218a:	8762                	mv	a4,s8
    218c:	854e                	mv	a0,s3
    218e:	838ff0ef          	jal	11c6 <chessboard_try_generated_move>
    2192:	84aa                	mv	s1,a0
  if (result.has_move &&
    2194:	ed0d                	bnez	a0,21ce <finish_turn+0x3a0>
    2196:	5c6a                	lw	s8,184(sp)
    2198:	bbb9                	j	1ef6 <finish_turn+0xc8>
  if (reason == STOP_DEPTH_FORECAST) {
    219a:	6415                	lui	s0,0x5
    219c:	6995                	lui	s3,0x5
    219e:	65c40413          	addi	s0,s0,1628 # 565c <king.2+0x94>
    21a2:	66f98993          	addi	s3,s3,1647 # 566f <king.2+0xa7>
  while (*text)
    21a6:	02000913          	li	s2,32
  uart_putc((char)0xAAu);
    21aa:	0aa00513          	li	a0,170
    21ae:	65a010ef          	jal	3808 <uart_putc>
  uart_putc(byte);
    21b2:	854a                	mv	a0,s2
    log_byte(*text++);
    21b4:	0405                	addi	s0,s0,1
  uart_putc(byte);
    21b6:	652010ef          	jal	3808 <uart_putc>
  while (*text)
    21ba:	00044903          	lbu	s2,0(s0)
    21be:	ff3416e3          	bne	s0,s3,21aa <finish_turn+0x37c>
    log_uint(forecast_ms);
    21c2:	5532                	lw	a0,44(sp)
    21c4:	f2eff0ef          	jal	18f2 <log_uint>
    21c8:	bbdd                	j	1fbe <finish_turn+0x190>
  const uint32_t growth = recent > older ? recent : older;
    21ca:	87ba                	mv	a5,a4
    21cc:	b5a1                	j	2014 <finish_turn+0x1e6>
    chess_history_record(&played_positions, &current_board, move, &next);
    21ce:	4536                	lw	a0,76(sp)
    21d0:	4746                	lw	a4,80(sp)
    21d2:	47d6                	lw	a5,84(sp)
    21d4:	03010a93          	addi	s5,sp,48
    21d8:	86e2                	mv	a3,s8
    21da:	85ce                	mv	a1,s3
    21dc:	8656                	mv	a2,s5
    21de:	d82a                	sw	a0,48(sp)
    21e0:	070a0513          	addi	a0,s4,112
    21e4:	da3a                	sw	a4,52(sp)
    21e6:	dc3e                	sw	a5,56(sp)
    21e8:	cd2fe0ef          	jal	6ba <chess_history_record>
    current_board = next;
    21ec:	56f6                	lw	a3,124(sp)
    21ee:	478a                	lw	a5,128(sp)
    21f0:	471a                	lw	a4,132(sp)
    21f2:	482a                	lw	a6,136(sp)
    21f4:	453a                	lw	a0,140(sp)
    21f6:	45ca                	lw	a1,144(sp)
    21f8:	465a                	lw	a2,148(sp)
    21fa:	04da2623          	sw	a3,76(s4)
    21fe:	46ea                	lw	a3,152(sp)
    move_to_play = result;
    2200:	07210c23          	sb	s2,120(sp)
    current_board = next;
    2204:	04fa2823          	sw	a5,80(s4)
    2208:	04ea2a23          	sw	a4,84(s4)
    220c:	09c15783          	lhu	a5,156(sp)
    move_to_play = result;
    2210:	5716                	lw	a4,100(sp)
    current_board = next;
    2212:	050a2c23          	sw	a6,88(s4)
    2216:	04aa2e23          	sw	a0,92(s4)
    move_to_play = result;
    221a:	5826                	lw	a6,104(sp)
    221c:	5536                	lw	a0,108(sp)
    current_board = next;
    221e:	06ba2023          	sw	a1,96(s4)
    2222:	06ca2223          	sw	a2,100(s4)
    move_to_play = result;
    2226:	55c6                	lw	a1,112(sp)
    2228:	5656                	lw	a2,116(sp)
    current_board = next;
    222a:	06da2423          	sw	a3,104(s4)
    move_to_play = result;
    222e:	56e6                	lw	a3,120(sp)
    current_board = next;
    2230:	06fa1623          	sh	a5,108(s4)
    move_to_play = result;
    2234:	02ea2a23          	sw	a4,52(s4)
    move_ready = true;
    2238:	4705                	li	a4,1
  log_text(result.has_move ? "play reason=" : "stop reason=");
    223a:	6415                	lui	s0,0x5
    move_to_play = result;
    223c:	030a2c23          	sw	a6,56(s4)
    2240:	02aa2e23          	sw	a0,60(s4)
    2244:	04ba2023          	sw	a1,64(s4)
    2248:	04ca2223          	sw	a2,68(s4)
    224c:	04da2423          	sw	a3,72(s4)
    move_ready = true;
    2250:	82e18223          	sb	a4,-2012(gp) # 10000598 <move_ready>
  log_text(result.has_move ? "play reason=" : "stop reason=");
    2254:	63040413          	addi	s0,s0,1584 # 5630 <king.2+0x68>
    2258:	5c6a                	lw	s8,184(sp)
    move_ready = true;
    225a:	07000913          	li	s2,112
    225e:	b175                	j	1f0a <finish_turn+0xdc>
    return UINT32_MAX;
    2260:	57fd                	li	a5,-1
    2262:	d63e                	sw	a5,44(sp)
    2264:	bec5                	j	1e54 <finish_turn+0x26>
    2266:	100069b7          	lui	s3,0x10006
    226a:	dd62                	sw	s8,184(sp)
  if (result.has_move &&
    226c:	84ee                	mv	s1,s11
    226e:	8436                	mv	s0,a3
    2270:	b1498993          	addi	s3,s3,-1260 # 10005b14 <current_board>
    2274:	07c10c13          	addi	s8,sp,124
    2278:	b731                	j	2184 <finish_turn+0x356>

0000227a <ponder.part.0>:
void ponder(void) {
    227a:	ab010113          	addi	sp,sp,-1360
    227e:	54912223          	sw	s1,1348(sp)
    2282:	54812423          	sw	s0,1352(sp)
  switch (pondering) {
    2286:	81c1a403          	lw	s0,-2020(gp) # 10000590 <pondering>
void ponder(void) {
    228a:	54112623          	sw	ra,1356(sp)
  switch (pondering) {
    228e:	4785                	li	a5,1
    2290:	0af40c63          	beq	s0,a5,2348 <ponder.part.0+0xce>
    2294:	4709                	li	a4,2
    2296:	08e40263          	beq	s0,a4,231a <ponder.part.0+0xa0>
    229a:	e43d                	bnez	s0,2308 <ponder.part.0+0x8e>
    prediction_logged_depth = 0;
    229c:	8001ac23          	sw	zero,-2024(gp) # 1000058c <prediction_logged_depth>
static uint32_t clock_ms(void) { return (uint32_t)TIMER_TO_MS(read_time()); }
    22a0:	022010ef          	jal	32c2 <read_time>
    22a4:	6661                	lui	a2,0x18
    22a6:	6a060613          	addi	a2,a2,1696 # 186a0 <_data_load_start+0x12d78>
    22aa:	4681                	li	a3,0
    22ac:	6fe010ef          	jal	39aa <__udivdi3>
    pondering = start_alpha_beta_with_history(current_board,
    22b0:	10006637          	lui	a2,0x10006
    22b4:	ac860613          	addi	a2,a2,-1336 # 10005ac8 <turn>
    22b8:	04c62f03          	lw	t5,76(a2)
    22bc:	05062e83          	lw	t4,80(a2)
    22c0:	05462e03          	lw	t3,84(a2)
    22c4:	05862303          	lw	t1,88(a2)
    22c8:	05c62883          	lw	a7,92(a2)
    22cc:	06062803          	lw	a6,96(a2)
    22d0:	5274                	lw	a3,100(a2)
    22d2:	5638                	lw	a4,104(a2)
    22d4:	06c65783          	lhu	a5,108(a2)
static uint32_t clock_ms(void) { return (uint32_t)TIMER_TO_MS(read_time()); }
    22d8:	80a1aa23          	sw	a0,-2028(gp) # 10000588 <prediction_started_ms>
    pondering = start_alpha_beta_with_history(current_board,
    22dc:	07060613          	addi	a2,a2,112
    22e0:	1008                	addi	a0,sp,32
    22e2:	4591                	li	a1,4
    22e4:	d07a                	sw	t5,32(sp)
    22e6:	d276                	sw	t4,36(sp)
    22e8:	d472                	sw	t3,40(sp)
    22ea:	d61a                	sw	t1,44(sp)
    22ec:	d846                	sw	a7,48(sp)
    22ee:	da42                	sw	a6,52(sp)
    22f0:	dc36                	sw	a3,56(sp)
    22f2:	de3a                	sw	a4,60(sp)
    22f4:	04f11023          	sh	a5,64(sp)
    22f8:	d4efe0ef          	jal	846 <start_alpha_beta_with_history>
                    : PONDER_STOPPED;
    22fc:	00153513          	seqz	a0,a0
    2300:	0506                	slli	a0,a0,0x1
    2302:	0505                	addi	a0,a0,1
    pondering = start_alpha_beta_with_history(current_board,
    2304:	80a1ae23          	sw	a0,-2020(gp) # 10000590 <pondering>
}
    2308:	54c12083          	lw	ra,1356(sp)
    230c:	54812403          	lw	s0,1352(sp)
    2310:	54412483          	lw	s1,1348(sp)
    2314:	55010113          	addi	sp,sp,1360
    2318:	8082                	ret
    if (turn.status == ALPHA_BETA_RUNNING)
    231a:	10006737          	lui	a4,0x10006
    231e:	ae072703          	lw	a4,-1312(a4) # 10005ae0 <turn+0x18>
    2322:	fef713e3          	bne	a4,a5,2308 <ponder.part.0+0x8e>
static uint32_t clock_ms(void) { return (uint32_t)TIMER_TO_MS(read_time()); }
    2326:	79d000ef          	jal	32c2 <read_time>
    232a:	6661                	lui	a2,0x18
    232c:	6a060613          	addi	a2,a2,1696 # 186a0 <_data_load_start+0x12d78>
    2330:	4681                	li	a3,0
    2332:	678010ef          	jal	39aa <__udivdi3>
}
    2336:	54812403          	lw	s0,1352(sp)
    233a:	54c12083          	lw	ra,1356(sp)
    233e:	54412483          	lw	s1,1348(sp)
    2342:	55010113          	addi	sp,sp,1360
      advance_reply_search(clock_ms());
    2346:	b8cd                	j	1c38 <advance_reply_search>
    const alpha_beta_status status = run_next_step();
    2348:	53312e23          	sw	s3,1340(sp)
    234c:	de6fe0ef          	jal	932 <run_next_step>
    2350:	89aa                	mv	s3,a0
    if (get_alpha_beta_result(&prediction) &&
    2352:	0888                	addi	a0,sp,80
    2354:	da4fe0ef          	jal	8f8 <get_alpha_beta_result>
    2358:	c511                	beqz	a0,2364 <ponder.part.0+0xea>
    235a:	8181a683          	lw	a3,-2024(gp) # 1000058c <prediction_logged_depth>
        prediction.depth > prediction_logged_depth) {
    235e:	5706                	lw	a4,96(sp)
    if (get_alpha_beta_result(&prediction) &&
    2360:	02e6cb63          	blt	a3,a4,2396 <ponder.part.0+0x11c>
    if (status == ALPHA_BETA_RUNNING)
    2364:	4785                	li	a5,1
    2366:	00f98d63          	beq	s3,a5,2380 <ponder.part.0+0x106>
    pondering = PONDER_STOPPED;
    236a:	478d                	li	a5,3
    if (get_alpha_beta_result(&prediction) && prediction.has_move &&
    236c:	0888                	addi	a0,sp,80
    pondering = PONDER_STOPPED;
    236e:	80f1ae23          	sw	a5,-2020(gp) # 10000590 <pondering>
    if (get_alpha_beta_result(&prediction) && prediction.has_move &&
    2372:	d86fe0ef          	jal	8f8 <get_alpha_beta_result>
    2376:	c509                	beqz	a0,2380 <ponder.part.0+0x106>
    2378:	06414783          	lbu	a5,100(sp)
    237c:	10079c63          	bnez	a5,2494 <ponder.part.0+0x21a>
}
    2380:	54c12083          	lw	ra,1356(sp)
    2384:	54812403          	lw	s0,1352(sp)
    2388:	53c12983          	lw	s3,1340(sp)
    238c:	54412483          	lw	s1,1348(sp)
    2390:	55010113          	addi	sp,sp,1360
    2394:	8082                	ret
      prediction_logged_depth = prediction.depth;
    2396:	80e1ac23          	sw	a4,-2024(gp) # 1000058c <prediction_logged_depth>
static uint32_t clock_ms(void) { return (uint32_t)TIMER_TO_MS(read_time()); }
    239a:	55212023          	sw	s2,1344(sp)
    239e:	53412c23          	sw	s4,1336(sp)
    23a2:	53512a23          	sw	s5,1332(sp)
    23a6:	53612823          	sw	s6,1328(sp)
    23aa:	53712623          	sw	s7,1324(sp)
    23ae:	53812423          	sw	s8,1320(sp)
    23b2:	711000ef          	jal	32c2 <read_time>
    23b6:	6661                	lui	a2,0x18
    23b8:	4681                	li	a3,0
    23ba:	6a060613          	addi	a2,a2,1696 # 186a0 <_data_load_start+0x12d78>
    23be:	5ec010ef          	jal	39aa <__udivdi3>
    23c2:	47e6                	lw	a5,88(sp)
    23c4:	4756                	lw	a4,84(sp)
    23c6:	46c6                	lw	a3,80(sp)
    23c8:	d8be                	sw	a5,112(sp)
      log_iteration("predict", clock_ms() - prediction_started_ms, prediction);
    23ca:	8141a783          	lw	a5,-2028(gp) # 10000588 <prediction_started_ms>
    23ce:	4b76                	lw	s6,92(sp)
    23d0:	5b86                	lw	s7,96(sp)
    23d2:	06414c03          	lbu	s8,100(sp)
    23d6:	d6ba                	sw	a4,108(sp)
    23d8:	40f50ab3          	sub	s5,a0,a5
  while (*text)
    23dc:	6715                	lui	a4,0x5
      log_iteration("predict", clock_ms() - prediction_started_ms, prediction);
    23de:	6795                	lui	a5,0x5
    23e0:	d4b6                	sw	a3,104(sp)
    23e2:	67078793          	addi	a5,a5,1648 # 5670 <king.2+0xa8>
    23e6:	67770a13          	addi	s4,a4,1655 # 5677 <king.2+0xaf>
  while (*text)
    23ea:	07000913          	li	s2,112
    log_byte(*text++);
    23ee:	0785                	addi	a5,a5,1
  uart_putc((char)0xAAu);
    23f0:	0aa00513          	li	a0,170
    log_byte(*text++);
    23f4:	c63e                	sw	a5,12(sp)
  uart_putc((char)0xAAu);
    23f6:	412010ef          	jal	3808 <uart_putc>
  uart_putc(byte);
    23fa:	854a                	mv	a0,s2
    23fc:	40c010ef          	jal	3808 <uart_putc>
  while (*text)
    2400:	47b2                	lw	a5,12(sp)
    2402:	0007c703          	lbu	a4,0(a5)
    2406:	893a                	mv	s2,a4
    2408:	ff4793e3          	bne	a5,s4,23ee <ponder.part.0+0x174>
    240c:	6795                	lui	a5,0x5
    240e:	6715                	lui	a4,0x5
    2410:	61078793          	addi	a5,a5,1552 # 5610 <king.2+0x48>
    2414:	61e70a13          	addi	s4,a4,1566 # 561e <king.2+0x56>
    2418:	02000913          	li	s2,32
    log_byte(*text++);
    241c:	0785                	addi	a5,a5,1
  uart_putc((char)0xAAu);
    241e:	0aa00513          	li	a0,170
    log_byte(*text++);
    2422:	c63e                	sw	a5,12(sp)
  uart_putc((char)0xAAu);
    2424:	3e4010ef          	jal	3808 <uart_putc>
  uart_putc(byte);
    2428:	854a                	mv	a0,s2
    242a:	3de010ef          	jal	3808 <uart_putc>
  while (*text)
    242e:	47b2                	lw	a5,12(sp)
    2430:	0007c703          	lbu	a4,0(a5)
    2434:	893a                	mv	s2,a4
    2436:	ff4793e3          	bne	a5,s4,241c <ponder.part.0+0x1a2>
  log_uint(elapsed_ms);
    243a:	8556                	mv	a0,s5
    243c:	cb6ff0ef          	jal	18f2 <log_uint>
  log_result(result);
    2440:	57c6                	lw	a5,112(sp)
    2442:	5826                	lw	a6,104(sp)
    2444:	5736                	lw	a4,108(sp)
    2446:	86e2                	mv	a3,s8
    2448:	865e                	mv	a2,s7
    244a:	85da                	mv	a1,s6
    244c:	0808                	addi	a0,sp,16
    244e:	cc3e                	sw	a5,24(sp)
    2450:	c842                	sw	a6,16(sp)
    2452:	ca3a                	sw	a4,20(sp)
    2454:	e9aff0ef          	jal	1aee <log_result.isra.0>
  uart_putc((char)0xAAu);
    2458:	0aa00513          	li	a0,170
    245c:	3ac010ef          	jal	3808 <uart_putc>
  uart_putc(byte);
    2460:	4529                	li	a0,10
    2462:	3a6010ef          	jal	3808 <uart_putc>
static uint32_t clock_ms(void) { return (uint32_t)TIMER_TO_MS(read_time()); }
    2466:	65d000ef          	jal	32c2 <read_time>
    246a:	6661                	lui	a2,0x18
    246c:	6a060613          	addi	a2,a2,1696 # 186a0 <_data_load_start+0x12d78>
    2470:	4681                	li	a3,0
    2472:	538010ef          	jal	39aa <__udivdi3>
    2476:	54012903          	lw	s2,1344(sp)
    247a:	53812a03          	lw	s4,1336(sp)
    247e:	53412a83          	lw	s5,1332(sp)
    2482:	53012b03          	lw	s6,1328(sp)
    2486:	52c12b83          	lw	s7,1324(sp)
    248a:	52812c03          	lw	s8,1320(sp)
    248e:	80a1aa23          	sw	a0,-2028(gp) # 10000588 <prediction_started_ms>
    2492:	bdc9                	j	2364 <ponder.part.0+0xea>
        chessboard_try_generated_move(&current_board, prediction.move.from_rank,
    2494:	100067b7          	lui	a5,0x10006
    2498:	53412c23          	sw	s4,1336(sp)
    249c:	46e6                	lw	a3,88(sp)
    249e:	ac878a13          	addi	s4,a5,-1336 # 10005ac8 <turn>
    24a2:	4656                	lw	a2,84(sp)
    24a4:	100067b7          	lui	a5,0x10006
    24a8:	45c6                	lw	a1,80(sp)
    24aa:	ff078713          	addi	a4,a5,-16 # 10005ff0 <ponder_board>
    24ae:	100067b7          	lui	a5,0x10006
    24b2:	b1478513          	addi	a0,a5,-1260 # 10005b14 <current_board>
    24b6:	d11fe0ef          	jal	11c6 <chessboard_try_generated_move>
    if (get_alpha_beta_result(&prediction) && prediction.has_move &&
    24ba:	e511                	bnez	a0,24c6 <ponder.part.0+0x24c>
    24bc:	53c12983          	lw	s3,1340(sp)
    24c0:	53812a03          	lw	s4,1336(sp)
    24c4:	b591                	j	2308 <ponder.part.0+0x8e>
    24c6:	6795                	lui	a5,0x5
    24c8:	6715                	lui	a4,0x5
    24ca:	55212023          	sw	s2,1344(sp)
    24ce:	67878793          	addi	a5,a5,1656 # 5678 <king.2+0xb0>
    24d2:	68770993          	addi	s3,a4,1671 # 5687 <king.2+0xbf>
  while (*text)
    24d6:	07000913          	li	s2,112
    log_byte(*text++);
    24da:	0785                	addi	a5,a5,1
  uart_putc((char)0xAAu);
    24dc:	0aa00513          	li	a0,170
    log_byte(*text++);
    24e0:	c63e                	sw	a5,12(sp)
  uart_putc((char)0xAAu);
    24e2:	326010ef          	jal	3808 <uart_putc>
  uart_putc(byte);
    24e6:	854a                	mv	a0,s2
    24e8:	320010ef          	jal	3808 <uart_putc>
  while (*text)
    24ec:	47b2                	lw	a5,12(sp)
    24ee:	0007c703          	lbu	a4,0(a5)
    24f2:	893a                	mv	s2,a4
    24f4:	ff3793e3          	bne	a5,s3,24da <ponder.part.0+0x260>
      log_move(prediction.move);
    24f8:	05a14703          	lbu	a4,90(sp)
    24fc:	05910683          	lb	a3,89(sp)
    2500:	05810603          	lb	a2,88(sp)
    2504:	45d6                	lw	a1,84(sp)
    2506:	4546                	lw	a0,80(sp)
    2508:	c4cff0ef          	jal	1954 <log_move.isra.0>
  uart_putc((char)0xAAu);
    250c:	0aa00513          	li	a0,170
    2510:	2f8010ef          	jal	3808 <uart_putc>
  uart_putc(byte);
    2514:	4529                	li	a0,10
    2516:	2f2010ef          	jal	3808 <uart_putc>
      chess_history predicted_positions = played_positions;
    251a:	10b8                	addi	a4,sp,104
    251c:	070a0793          	addi	a5,s4,112
    2520:	520a0693          	addi	a3,s4,1312
    2524:	0007a803          	lw	a6,0(a5)
    2528:	43c8                	lw	a0,4(a5)
    252a:	478c                	lw	a1,8(a5)
    252c:	47d0                	lw	a2,12(a5)
    252e:	01072023          	sw	a6,0(a4)
    2532:	c348                	sw	a0,4(a4)
    2534:	c70c                	sw	a1,8(a4)
    2536:	c750                	sw	a2,12(a4)
    2538:	07c1                	addi	a5,a5,16
    253a:	0741                	addi	a4,a4,16
    253c:	fed794e3          	bne	a5,a3,2524 <ponder.part.0+0x2aa>
    2540:	4388                	lw	a0,0(a5)
    2542:	43d0                	lw	a2,4(a5)
      chess_history_record(&predicted_positions, &current_board,
    2544:	48c6                	lw	a7,80(sp)
    2546:	4856                	lw	a6,84(sp)
    2548:	47e6                	lw	a5,88(sp)
    254a:	100066b7          	lui	a3,0x10006
    254e:	100065b7          	lui	a1,0x10006
      chess_history predicted_positions = played_positions;
    2552:	c308                	sw	a0,0(a4)
    2554:	c350                	sw	a2,4(a4)
      chess_history_record(&predicted_positions, &current_board,
    2556:	ff068693          	addi	a3,a3,-16 # 10005ff0 <ponder_board>
    255a:	b1458593          	addi	a1,a1,-1260 # 10005b14 <current_board>
    255e:	0810                	addi	a2,sp,16
    2560:	10a8                	addi	a0,sp,104
    2562:	c846                	sw	a7,16(sp)
    2564:	ca42                	sw	a6,20(sp)
    2566:	cc3e                	sw	a5,24(sp)
    2568:	952fe0ef          	jal	6ba <chess_history_record>
      start_alpha_beta_with_history(board, GAME_MAX_SEARCH_DEPTH, history);
    256c:	528a2583          	lw	a1,1320(s4)
    2570:	52ca2e83          	lw	t4,1324(s4)
    2574:	530a2e03          	lw	t3,1328(s4)
    2578:	534a2303          	lw	t1,1332(s4)
    257c:	538a2883          	lw	a7,1336(s4)
    2580:	53ca2803          	lw	a6,1340(s4)
    2584:	540a2683          	lw	a3,1344(s4)
    2588:	544a2703          	lw	a4,1348(s4)
    258c:	548a5783          	lhu	a5,1352(s4)
    2590:	10b0                	addi	a2,sp,104
    2592:	d02e                	sw	a1,32(sp)
    2594:	1008                	addi	a0,sp,32
    2596:	02000593          	li	a1,32
    259a:	d276                	sw	t4,36(sp)
    259c:	d472                	sw	t3,40(sp)
    259e:	d61a                	sw	t1,44(sp)
    25a0:	d846                	sw	a7,48(sp)
    25a2:	da42                	sw	a6,52(sp)
    25a4:	dc36                	sw	a3,56(sp)
    25a6:	de3a                	sw	a4,60(sp)
    25a8:	04f11023          	sh	a5,64(sp)
    25ac:	a9afe0ef          	jal	846 <start_alpha_beta_with_history>
  turn.status = started ? ALPHA_BETA_RUNNING : ALPHA_BETA_ERROR;
    25b0:	cd19                	beqz	a0,25ce <ponder.part.0+0x354>
        pondering = PONDER_REPLY;
    25b2:	4789                	li	a5,2
    25b4:	80f1ae23          	sw	a5,-2020(gp) # 10000590 <pondering>
    25b8:	008a2c23          	sw	s0,24(s4)
    25bc:	02aa0823          	sb	a0,48(s4)
    25c0:	54012903          	lw	s2,1344(sp)
    25c4:	53c12983          	lw	s3,1340(sp)
    25c8:	53812a03          	lw	s4,1336(sp)
    25cc:	bb35                	j	2308 <ponder.part.0+0x8e>
  turn.status = started ? ALPHA_BETA_RUNNING : ALPHA_BETA_ERROR;
    25ce:	440d                	li	s0,3
    25d0:	b7e5                	j	25b8 <ponder.part.0+0x33e>

000025d2 <update_game_state>:
  if (!game_started || my_move || (unsigned)om.piece_rank_to >= 8u ||
    25d2:	8301c783          	lbu	a5,-2000(gp) # 100005a4 <game_started>
    25d6:	c3a1                	beqz	a5,2616 <update_game_state+0x44>
void update_game_state(opponent_move om, int time, uint8_t promotion) {
    25d8:	7171                	addi	sp,sp,-176
    25da:	d522                	sw	s0,168(sp)
    25dc:	d326                	sw	s1,164(sp)
    25de:	4100                	lw	s0,0(a0)
    25e0:	4144                	lw	s1,4(a0)
    25e2:	4518                	lw	a4,8(a0)
    25e4:	4554                	lw	a3,12(a0)
  if (!game_started || my_move || (unsigned)om.piece_rank_to >= 8u ||
    25e6:	0084e7b3          	or	a5,s1,s0
    25ea:	8fd9                	or	a5,a5,a4
void update_game_state(opponent_move om, int time, uint8_t promotion) {
    25ec:	c95a                	sw	s6,144(sp)
    25ee:	8b3a                	mv	s6,a4
      (unsigned)om.piece_file_to >= 8u || (unsigned)om.piece_rank_from >= 8u ||
    25f0:	83c1c703          	lbu	a4,-1988(gp) # 100005b0 <my_move>
  if (!game_started || my_move || (unsigned)om.piece_rank_to >= 8u ||
    25f4:	8fd5                	or	a5,a5,a3
    25f6:	0087b793          	sltiu	a5,a5,8
    25fa:	0017b793          	seqz	a5,a5
void update_game_state(opponent_move om, int time, uint8_t promotion) {
    25fe:	c75e                	sw	s7,140(sp)
    2600:	d706                	sw	ra,172(sp)
      (unsigned)om.piece_file_to >= 8u || (unsigned)om.piece_rank_from >= 8u ||
    2602:	8fd9                	or	a5,a5,a4
    2604:	8bb6                	mv	s7,a3
    2606:	cb89                	beqz	a5,2618 <update_game_state+0x46>
}
    2608:	50ba                	lw	ra,172(sp)
    260a:	542a                	lw	s0,168(sp)
    260c:	549a                	lw	s1,164(sp)
    260e:	4b4a                	lw	s6,144(sp)
    2610:	4bba                	lw	s7,140(sp)
    2612:	614d                	addi	sp,sp,176
    2614:	8082                	ret
    2616:	8082                	ret
static uint32_t clock_ms(void) { return (uint32_t)TIMER_TO_MS(read_time()); }
    2618:	d14a                	sw	s2,160(sp)
    261a:	cf4e                	sw	s3,156(sp)
    261c:	cd52                	sw	s4,152(sp)
    261e:	cb56                	sw	s5,148(sp)
    2620:	c562                	sw	s8,136(sp)
    2622:	c366                	sw	s9,132(sp)
    2624:	c16a                	sw	s10,128(sp)
    2626:	deee                	sw	s11,124(sp)
    2628:	c632                	sw	a2,12(sp)
    262a:	8cae                	mv	s9,a1
    262c:	497000ef          	jal	32c2 <read_time>
      .promotion = promotion & CHESS_TYPE_MASK,
    2630:	4632                	lw	a2,12(sp)
    2632:	100067b7          	lui	a5,0x10006
      .rank = (int8_t)om.piece_rank_to,
    2636:	018b1913          	slli	s2,s6,0x18
      .file = (int8_t)om.piece_file_to,
    263a:	018b9a13          	slli	s4,s7,0x18
  struct chess_move candidate = {(int8_t)rank, (int8_t)file, CHESS_EMPTY};
    263e:	01841813          	slli	a6,s0,0x18
    2642:	01849893          	slli	a7,s1,0x18
    2646:	10006737          	lui	a4,0x10006
    264a:	b1478993          	addi	s3,a5,-1260 # 10005b14 <current_board>
static uint32_t clock_ms(void) { return (uint32_t)TIMER_TO_MS(read_time()); }
    264e:	8d2a                	mv	s10,a0
    2650:	8dae                	mv	s11,a1
      .rank = (int8_t)om.piece_rank_to,
    2652:	41895913          	srai	s2,s2,0x18
      .file = (int8_t)om.piece_file_to,
    2656:	418a5a13          	srai	s4,s4,0x18
  struct chess_move candidate = {(int8_t)rank, (int8_t)file, CHESS_EMPTY};
    265a:	41885813          	srai	a6,a6,0x18
    265e:	4188d893          	srai	a7,a7,0x18
      .promotion = promotion & CHESS_TYPE_MASK,
    2662:	00767a93          	andi	s5,a2,7
  struct chess_move candidate = {(int8_t)rank, (int8_t)file, CHESS_EMPTY};
    2666:	ac870c13          	addi	s8,a4,-1336 # 10005ac8 <turn>
    266a:	4781                	li	a5,0
    candidate = get_new_move(&current_board, rank, file, candidate.rank,
    266c:	8746                	mv	a4,a7
    266e:	86c2                	mv	a3,a6
    2670:	8626                	mv	a2,s1
    2672:	85a2                	mv	a1,s0
    2674:	854e                	mv	a0,s3
    2676:	dfefe0ef          	jal	c74 <get_new_move>
    267a:	00855793          	srli	a5,a0,0x8
    267e:	01879893          	slli	a7,a5,0x18
    2682:	01851813          	slli	a6,a0,0x18
    2686:	4188d893          	srai	a7,a7,0x18
    268a:	41885813          	srai	a6,a6,0x18
    268e:	01055613          	srli	a2,a0,0x10
  return a.rank == b.rank && a.file == b.file && a.promotion == b.promotion;
    2692:	411a06b3          	sub	a3,s4,a7
    2696:	41090733          	sub	a4,s2,a6
    269a:	00173713          	seqz	a4,a4
    candidate = get_new_move(&current_board, rank, file, candidate.rank,
    269e:	02f10ea3          	sb	a5,61(sp)
  return a.rank == b.rank && a.file == b.file && a.promotion == b.promotion;
    26a2:	0016b693          	seqz	a3,a3
    candidate = get_new_move(&current_board, rank, file, candidate.rank,
    26a6:	0ff67793          	zext.b	a5,a2
  return a.rank == b.rank && a.file == b.file && a.promotion == b.promotion;
    26aa:	8ef9                	and	a3,a3,a4
    26ac:	40fa8733          	sub	a4,s5,a5
    26b0:	00173713          	seqz	a4,a4
    candidate = get_new_move(&current_board, rank, file, candidate.rank,
    26b4:	02a10e23          	sb	a0,60(sp)
    26b8:	02c10f23          	sb	a2,62(sp)
  return a.rank == b.rank && a.file == b.file && a.promotion == b.promotion;
    26bc:	8f75                	and	a4,a4,a3
    26be:	ef01                	bnez	a4,26d6 <update_game_state+0x104>
  } while (candidate.rank >= 0);
    26c0:	fa0856e3          	bgez	a6,266c <update_game_state+0x9a>
    26c4:	590a                	lw	s2,160(sp)
    26c6:	49fa                	lw	s3,156(sp)
    26c8:	4a6a                	lw	s4,152(sp)
    26ca:	4ada                	lw	s5,148(sp)
    26cc:	4c2a                	lw	s8,136(sp)
    26ce:	4c9a                	lw	s9,132(sp)
    26d0:	4d0a                	lw	s10,128(sp)
    26d2:	5df6                	lw	s11,124(sp)
    26d4:	bf15                	j	2608 <update_game_state+0x36>
        chessboard_try_generated_move(&current_board, rank, file, candidate,
    26d6:	56f2                	lw	a3,60(sp)
    26d8:	00f8                	addi	a4,sp,76
    26da:	8626                	mv	a2,s1
    26dc:	85a2                	mv	a1,s0
    26de:	854e                	mv	a0,s3
    26e0:	ca42                	sw	a6,20(sp)
    26e2:	c846                	sw	a7,16(sp)
    26e4:	c63e                	sw	a5,12(sp)
    26e6:	ae1fe0ef          	jal	11c6 <chessboard_try_generated_move>
    if (same_destination(candidate, wanted) &&
    26ea:	47b2                	lw	a5,12(sp)
    26ec:	48c2                	lw	a7,16(sp)
    26ee:	4852                	lw	a6,20(sp)
    26f0:	dd35                	beqz	a0,266c <update_game_state+0x9a>
static uint32_t clock_ms(void) { return (uint32_t)TIMER_TO_MS(read_time()); }
    26f2:	6661                	lui	a2,0x18
    26f4:	6a060613          	addi	a2,a2,1696 # 186a0 <_data_load_start+0x12d78>
    26f8:	4681                	li	a3,0
    26fa:	856a                	mv	a0,s10
    26fc:	85ee                	mv	a1,s11
    26fe:	2ac010ef          	jal	39aa <__udivdi3>
      const alpha_beta_move accepted = {
    2702:	4852                	lw	a6,20(sp)
    2704:	48c2                	lw	a7,16(sp)
    2706:	47b2                	lw	a5,12(sp)
    2708:	05010423          	sb	a6,72(sp)
    270c:	051104a3          	sb	a7,73(sp)
    2710:	04f10523          	sb	a5,74(sp)
      chess_history_record(&played_positions, &current_board, accepted, &next);
    2714:	4726                	lw	a4,72(sp)
    2716:	00f4                	addi	a3,sp,76
    2718:	1010                	addi	a2,sp,32
    271a:	85ce                	mv	a1,s3
static uint32_t clock_ms(void) { return (uint32_t)TIMER_TO_MS(read_time()); }
    271c:	8a2a                	mv	s4,a0
      chess_history_record(&played_positions, &current_board, accepted, &next);
    271e:	070c0513          	addi	a0,s8,112
    2722:	d43a                	sw	a4,40(sp)
      const alpha_beta_move accepted = {
    2724:	c0a2                	sw	s0,64(sp)
    2726:	c2a6                	sw	s1,68(sp)
      chess_history_record(&played_positions, &current_board, accepted, &next);
    2728:	d022                	sw	s0,32(sp)
    272a:	d226                	sw	s1,36(sp)
    272c:	f8ffd0ef          	jal	6ba <chess_history_record>
      current_board = next;
    2730:	4536                	lw	a0,76(sp)
    2732:	46c6                	lw	a3,80(sp)
    2734:	45d6                	lw	a1,84(sp)
    2736:	4366                	lw	t1,88(sp)
    2738:	04ac2623          	sw	a0,76(s8)
    273c:	04dc2823          	sw	a3,80(s8)
    2740:	4576                	lw	a0,92(sp)
    2742:	5686                	lw	a3,96(sp)
    2744:	04bc2a23          	sw	a1,84(s8)
    2748:	5596                	lw	a1,100(sp)
      ++num_moves;
    274a:	82c1a703          	lw	a4,-2004(gp) # 100005a0 <num_moves>
      current_board = next;
    274e:	046c2c23          	sw	t1,88(s8)
    2752:	04ac2e23          	sw	a0,92(s8)
    2756:	5326                	lw	t1,104(sp)
    2758:	06c15503          	lhu	a0,108(sp)
    275c:	06dc2023          	sw	a3,96(s8)
    2760:	06bc2223          	sw	a1,100(s8)
         current_board.ep == ponder_board.ep &&
    2764:	81c1a583          	lw	a1,-2020(gp) # 10000590 <pondering>
      ++num_moves;
    2768:	0705                	addi	a4,a4,1
    276a:	82e1a623          	sw	a4,-2004(gp) # 100005a0 <num_moves>
      last_move = om;
    276e:	556c2a23          	sw	s6,1364(s8)
    2772:	557c2c23          	sw	s7,1368(s8)
    2776:	548c2623          	sw	s0,1356(s8)
    277a:	549c2823          	sw	s1,1360(s8)
      current_board = next;
    277e:	066c2423          	sw	t1,104(s8)
    2782:	06ac1623          	sh	a0,108(s8)
         current_board.ep == ponder_board.ep &&
    2786:	4709                	li	a4,2
    2788:	47b2                	lw	a5,12(sp)
    278a:	48c2                	lw	a7,16(sp)
    278c:	4852                	lw	a6,20(sp)
    278e:	0ce58d63          	beq	a1,a4,2868 <update_game_state+0x296>
    2792:	ca42                	sw	a6,20(sp)
    2794:	c846                	sw	a7,16(sp)
    2796:	c63e                	sw	a5,12(sp)
  cancel_alpha_beta();
    2798:	fc9fd0ef          	jal	760 <cancel_alpha_beta>
      start_turn_clock(time, received_ms);
    279c:	85d2                	mv	a1,s4
    279e:	8566                	mv	a0,s9
  turn = (turn_search){0};
    27a0:	000c2023          	sw	zero,0(s8)
    27a4:	000c2223          	sw	zero,4(s8)
    27a8:	000c2423          	sw	zero,8(s8)
    27ac:	000c2623          	sw	zero,12(s8)
    27b0:	000c2823          	sw	zero,16(s8)
    27b4:	000c2a23          	sw	zero,20(s8)
    27b8:	000c2c23          	sw	zero,24(s8)
    27bc:	000c2e23          	sw	zero,28(s8)
    27c0:	020c2023          	sw	zero,32(s8)
    27c4:	020c2223          	sw	zero,36(s8)
    27c8:	020c2423          	sw	zero,40(s8)
    27cc:	020c2623          	sw	zero,44(s8)
    27d0:	020c2823          	sw	zero,48(s8)
      pondering = PONDER_IDLE;
    27d4:	8001ae23          	sw	zero,-2020(gp) # 10000590 <pondering>
      start_turn_clock(time, received_ms);
    27d8:	a1cff0ef          	jal	19f4 <start_turn_clock>
      log_text(hit ? "ponder hit actual=" : "ponder miss actual=");
    27dc:	4852                	lw	a6,20(sp)
    27de:	48c2                	lw	a7,16(sp)
    27e0:	47b2                	lw	a5,12(sp)
    27e2:	6715                	lui	a4,0x5
    27e4:	69c70713          	addi	a4,a4,1692 # 569c <king.2+0xd4>
    27e8:	4685                	li	a3,1
    27ea:	82d18e23          	sb	a3,-1988(gp) # 100005b0 <my_move>
  while (*text)
    27ee:	07000693          	li	a3,112
    log_byte(*text++);
    27f2:	0705                	addi	a4,a4,1
  uart_putc((char)0xAAu);
    27f4:	0aa00513          	li	a0,170
    27f8:	ce36                	sw	a3,28(sp)
    27fa:	cc42                	sw	a6,24(sp)
    27fc:	ca46                	sw	a7,20(sp)
    27fe:	c83e                	sw	a5,16(sp)
    log_byte(*text++);
    2800:	c63a                	sw	a4,12(sp)
  uart_putc((char)0xAAu);
    2802:	006010ef          	jal	3808 <uart_putc>
  uart_putc(byte);
    2806:	4572                	lw	a0,28(sp)
    2808:	000010ef          	jal	3808 <uart_putc>
  while (*text)
    280c:	4732                	lw	a4,12(sp)
    280e:	47c2                	lw	a5,16(sp)
    2810:	48d2                	lw	a7,20(sp)
    2812:	00074683          	lbu	a3,0(a4)
    2816:	4862                	lw	a6,24(sp)
    2818:	fee9                	bnez	a3,27f2 <update_game_state+0x220>
      log_move(accepted);
    281a:	873e                	mv	a4,a5
    281c:	85a6                	mv	a1,s1
    281e:	8522                	mv	a0,s0
    2820:	86c6                	mv	a3,a7
    2822:	8642                	mv	a2,a6
    2824:	930ff0ef          	jal	1954 <log_move.isra.0>
    2828:	6415                	lui	s0,0x5
    282a:	6795                	lui	a5,0x5
    282c:	6b040413          	addi	s0,s0,1712 # 56b0 <king.2+0xe8>
    2830:	6be78913          	addi	s2,a5,1726 # 56be <king.2+0xf6>
  while (*text)
    2834:	02000493          	li	s1,32
  uart_putc((char)0xAAu);
    2838:	0aa00513          	li	a0,170
    283c:	7cd000ef          	jal	3808 <uart_putc>
  uart_putc(byte);
    2840:	8526                	mv	a0,s1
    log_byte(*text++);
    2842:	0405                	addi	s0,s0,1
  uart_putc(byte);
    2844:	7c5000ef          	jal	3808 <uart_putc>
  while (*text)
    2848:	00044483          	lbu	s1,0(s0)
    284c:	ff2416e3          	bne	s0,s2,2838 <update_game_state+0x266>
      log_uint((uint32_t)turn.best.depth);
    2850:	010c2503          	lw	a0,16(s8)
    2854:	89eff0ef          	jal	18f2 <log_uint>
  uart_putc((char)0xAAu);
    2858:	0aa00513          	li	a0,170
    285c:	7ad000ef          	jal	3808 <uart_putc>
  uart_putc(byte);
    2860:	4529                	li	a0,10
    2862:	7a7000ef          	jal	3808 <uart_putc>
      return;
    2866:	bdb9                	j	26c4 <update_game_state+0xf2>
  return pondering == PONDER_REPLY &&
    2868:	018c2603          	lw	a2,24(s8)
    286c:	470d                	li	a4,3
    286e:	04e60a63          	beq	a2,a4,28c2 <update_game_state+0x2f0>
         (turn.status != ALPHA_BETA_ERROR || turn.best.depth > 0) &&
    2872:	06cc4603          	lbu	a2,108(s8)
    2876:	548c4703          	lbu	a4,1352(s8)
    287a:	f0e61ce3          	bne	a2,a4,2792 <update_game_state+0x1c0>
         current_board.flags == ponder_board.flags &&
    287e:	06dc4603          	lbu	a2,109(s8)
    2882:	549c4703          	lbu	a4,1353(s8)
    2886:	f0e616e3          	bne	a2,a4,2792 <update_game_state+0x1c0>
         memcmp(current_board.squares, ponder_board.squares,
    288a:	854e                	mv	a0,s3
    288c:	02000613          	li	a2,32
    2890:	528c0593          	addi	a1,s8,1320
    2894:	ca42                	sw	a6,20(sp)
    2896:	c846                	sw	a7,16(sp)
    2898:	c63e                	sw	a5,12(sp)
    289a:	58f010ef          	jal	4628 <memcmp>
         current_board.ep == ponder_board.ep &&
    289e:	47b2                	lw	a5,12(sp)
    28a0:	48c2                	lw	a7,16(sp)
    28a2:	4852                	lw	a6,20(sp)
    28a4:	ee0517e3          	bnez	a0,2792 <update_game_state+0x1c0>
      start_turn_clock(time, received_ms);
    28a8:	85d2                	mv	a1,s4
    28aa:	8566                	mv	a0,s9
      pondering = PONDER_IDLE;
    28ac:	8001ae23          	sw	zero,-2020(gp) # 10000590 <pondering>
      start_turn_clock(time, received_ms);
    28b0:	944ff0ef          	jal	19f4 <start_turn_clock>
      log_text(hit ? "ponder hit actual=" : "ponder miss actual=");
    28b4:	6715                	lui	a4,0x5
    28b6:	47b2                	lw	a5,12(sp)
    28b8:	48c2                	lw	a7,16(sp)
    28ba:	4852                	lw	a6,20(sp)
    28bc:	68870713          	addi	a4,a4,1672 # 5688 <king.2+0xc0>
    28c0:	b725                	j	27e8 <update_game_state+0x216>
         (turn.status != ALPHA_BETA_ERROR || turn.best.depth > 0) &&
    28c2:	010c2703          	lw	a4,16(s8)
    28c6:	fae046e3          	bgtz	a4,2872 <update_game_state+0x2a0>
    28ca:	b5e1                	j	2792 <update_game_state+0x1c0>

000028cc <start_game>:
void start_game(bool white, int time_seconds) {
    28cc:	711d                	addi	sp,sp,-96
    28ce:	ce86                	sw	ra,92(sp)
    28d0:	cca2                	sw	s0,88(sp)
    28d2:	c2d6                	sw	s5,68(sp)
    28d4:	c0da                	sw	s6,64(sp)
    28d6:	caa6                	sw	s1,84(sp)
    28d8:	c8ca                	sw	s2,80(sp)
    28da:	c6ce                	sw	s3,76(sp)
    28dc:	c4d2                	sw	s4,72(sp)
    28de:	8aaa                	mv	s5,a0
    28e0:	8b2e                	mv	s6,a1
static uint32_t clock_ms(void) { return (uint32_t)TIMER_TO_MS(read_time()); }
    28e2:	1e1000ef          	jal	32c2 <read_time>
    28e6:	6661                	lui	a2,0x18
    28e8:	6a060613          	addi	a2,a2,1696 # 186a0 <_data_load_start+0x12d78>
    28ec:	4681                	li	a3,0
    28ee:	0bc010ef          	jal	39aa <__udivdi3>
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    28f2:	4711                	li	a4,4
  struct chessboard board = {
    28f4:	ce02                	sw	zero,28(sp)
    28f6:	4785                	li	a5,1
    28f8:	d002                	sw	zero,32(sp)
    28fa:	da02                	sw	zero,52(sp)
    28fc:	dc02                	sw	zero,56(sp)
    28fe:	00e10e23          	sb	a4,28(sp)
    2902:	42a5                	li	t0,9
    2904:	4731                	li	a4,12
    2906:	6f19                	lui	t5,0x6
static uint32_t clock_ms(void) { return (uint32_t)TIMER_TO_MS(read_time()); }
    2908:	85aa                	mv	a1,a0
    290a:	02e10c23          	sb	a4,56(sp)
  for (unsigned file = 0; file < 8; ++file) {
    290e:	88be                	mv	a7,a5
    2910:	02f10023          	sb	a5,32(sp)
  struct chessboard board = {
    2914:	d202                	sw	zero,36(sp)
    2916:	d402                	sw	zero,40(sp)
    2918:	d602                	sw	zero,44(sp)
    291a:	d802                	sw	zero,48(sp)
    291c:	02011e23          	sh	zero,60(sp)
    2920:	02510a23          	sb	t0,52(sp)
  unsigned shifted_piece = (piece & CHESS_PIECE_MASK) << shift;
    2924:	843e                	mv	s0,a5
    2926:	8dcf0f13          	addi	t5,t5,-1828 # 58dc <back_rank.1>
  unsigned mask = CHESS_PIECE_MASK << shift;
    292a:	4fbd                	li	t6,15
  for (unsigned file = 0; file < 8; ++file) {
    292c:	43a1                	li	t2,8
  unsigned byte_index = rank * 4u + file / 2u;
    292e:	0018d693          	srli	a3,a7,0x1
    2932:	001f4603          	lbu	a2,1(t5)
    2936:	8e36                	mv	t3,a3
    2938:	8336                	mv	t1,a3
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    293a:	00d10eb3          	add	t4,sp,a3
  unsigned shift = (file & 1u) * 4u;
    293e:	0018f713          	andi	a4,a7,1
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    2942:	968a                	add	a3,a3,sp
    2944:	9e0a                	add	t3,t3,sp
    2946:	930a                	add	t1,t1,sp
  unsigned shift = (file & 1u) * 4u;
    2948:	070a                	slli	a4,a4,0x2
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    294a:	038ec903          	lbu	s2,56(t4)
    294e:	01c6c503          	lbu	a0,28(a3)
    2952:	020e4803          	lbu	a6,32(t3)
    2956:	03434983          	lbu	s3,52(t1)
  unsigned mask = CHESS_PIECE_MASK << shift;
    295a:	00ef97b3          	sll	a5,t6,a4
    295e:	8a3d                	andi	a2,a2,15
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    2960:	fff7c793          	not	a5,a5
  unsigned shifted_piece = (piece & CHESS_PIECE_MASK) << shift;
    2964:	00866493          	ori	s1,a2,8
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    2968:	0127f933          	and	s2,a5,s2
  unsigned shifted_piece = (piece & CHESS_PIECE_MASK) << shift;
    296c:	00e61633          	sll	a2,a2,a4
    2970:	00e494b3          	sll	s1,s1,a4
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    2974:	8d7d                	and	a0,a0,a5
    2976:	0107f833          	and	a6,a5,a6
  unsigned shifted_piece = (piece & CHESS_PIECE_MASK) << shift;
    297a:	00e41a33          	sll	s4,s0,a4
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    297e:	0137f7b3          	and	a5,a5,s3
  unsigned shifted_piece = (piece & CHESS_PIECE_MASK) << shift;
    2982:	00e29733          	sll	a4,t0,a4
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    2986:	8d51                	or	a0,a0,a2
    2988:	0124e4b3          	or	s1,s1,s2
    298c:	01486633          	or	a2,a6,s4
    2990:	8fd9                	or	a5,a5,a4
    2992:	0885                	addi	a7,a7,1
    2994:	029e8c23          	sb	s1,56(t4)
    2998:	00a68e23          	sb	a0,28(a3)
    299c:	02ce0023          	sb	a2,32(t3)
    29a0:	02f30a23          	sb	a5,52(t1)
    29a4:	0f05                	addi	t5,t5,1
    29a6:	f87894e3          	bne	a7,t2,292e <start_game+0x62>
  current_board = board;
    29aa:	03f10e23          	sb	t6,60(sp)
    29ae:	03c15783          	lhu	a5,60(sp)
    29b2:	5762                	lw	a4,56(sp)
    29b4:	4e72                	lw	t3,28(sp)
    29b6:	5302                	lw	t1,32(sp)
    29b8:	5892                	lw	a7,36(sp)
    29ba:	5822                	lw	a6,40(sp)
    29bc:	5532                	lw	a0,44(sp)
    29be:	5642                	lw	a2,48(sp)
    29c0:	56d2                	lw	a3,52(sp)
    29c2:	100064b7          	lui	s1,0x10006
    29c6:	ac848493          	addi	s1,s1,-1336 # 10005ac8 <turn>
    29ca:	06f49623          	sh	a5,108(s1)
    29ce:	d4b8                	sw	a4,104(s1)
    29d0:	c62e                	sw	a1,12(sp)
    29d2:	05c4a623          	sw	t3,76(s1)
    29d6:	0464a823          	sw	t1,80(s1)
    29da:	0514aa23          	sw	a7,84(s1)
    29de:	0504ac23          	sw	a6,88(s1)
    29e2:	cce8                	sw	a0,92(s1)
    29e4:	d0b0                	sw	a2,96(s1)
    29e6:	d0f4                	sw	a3,100(s1)
  last_move = (opponent_move){0};
    29e8:	5404a623          	sw	zero,1356(s1)
    29ec:	5404a823          	sw	zero,1360(s1)
    29f0:	5404aa23          	sw	zero,1364(s1)
    29f4:	5404ac23          	sw	zero,1368(s1)
  played_positions.count = 0;
    29f8:	5204a023          	sw	zero,1312(s1)
  played_positions.next = 0;
    29fc:	5204a223          	sw	zero,1316(s1)
  num_moves = 0;
    2a00:	8201a623          	sw	zero,-2004(gp) # 100005a0 <num_moves>
  cancel_alpha_beta();
    2a04:	d5dfd0ef          	jal	760 <cancel_alpha_beta>
  start_turn_clock(time_seconds, started_ms);
    2a08:	45b2                	lw	a1,12(sp)
    2a0a:	855a                	mv	a0,s6
  turn = (turn_search){0};
    2a0c:	0004a023          	sw	zero,0(s1)
    2a10:	0004a223          	sw	zero,4(s1)
    2a14:	0004a423          	sw	zero,8(s1)
    2a18:	0004a623          	sw	zero,12(s1)
    2a1c:	0004a823          	sw	zero,16(s1)
    2a20:	0004aa23          	sw	zero,20(s1)
    2a24:	0004ac23          	sw	zero,24(s1)
    2a28:	0004ae23          	sw	zero,28(s1)
    2a2c:	0204a023          	sw	zero,32(s1)
    2a30:	0204a223          	sw	zero,36(s1)
    2a34:	0204a423          	sw	zero,40(s1)
    2a38:	0204a623          	sw	zero,44(s1)
    2a3c:	0204a823          	sw	zero,48(s1)
  pondering = PONDER_IDLE;
    2a40:	8001ae23          	sw	zero,-2020(gp) # 10000590 <pondering>
  start_turn_clock(time_seconds, started_ms);
    2a44:	fb1fe0ef          	jal	19f4 <start_turn_clock>
}
    2a48:	40f6                	lw	ra,92(sp)
  game_started = true;
    2a4a:	82818823          	sb	s0,-2000(gp) # 100005a4 <game_started>
}
    2a4e:	4466                	lw	s0,88(sp)
  my_move = white;
    2a50:	83518e23          	sb	s5,-1988(gp) # 100005b0 <my_move>
}
    2a54:	44d6                	lw	s1,84(sp)
    2a56:	4946                	lw	s2,80(sp)
    2a58:	49b6                	lw	s3,76(sp)
    2a5a:	4a26                	lw	s4,72(sp)
    2a5c:	4a96                	lw	s5,68(sp)
    2a5e:	4b06                	lw	s6,64(sp)
    2a60:	6125                	addi	sp,sp,96
    2a62:	8082                	ret

00002a64 <act_on_my_time>:
  if (!game_started || !my_move)
    2a64:	8301c783          	lbu	a5,-2000(gp) # 100005a4 <game_started>
    2a68:	c781                	beqz	a5,2a70 <act_on_my_time+0xc>
    2a6a:	83c1c783          	lbu	a5,-1988(gp) # 100005b0 <my_move>
    2a6e:	e391                	bnez	a5,2a72 <act_on_my_time+0xe>
    2a70:	8082                	ret
void act_on_my_time(void) {
    2a72:	7139                	addi	sp,sp,-64
    2a74:	de06                	sw	ra,60(sp)
    2a76:	dc22                	sw	s0,56(sp)
static uint32_t clock_ms(void) { return (uint32_t)TIMER_TO_MS(read_time()); }
    2a78:	04b000ef          	jal	32c2 <read_time>
    2a7c:	6661                	lui	a2,0x18
    2a7e:	4681                	li	a3,0
    2a80:	6a060613          	addi	a2,a2,1696 # 186a0 <_data_load_start+0x12d78>
    2a84:	727000ef          	jal	39aa <__udivdi3>
  time_moving = now_ms - last_update_gametime;
    2a88:	8341a783          	lw	a5,-1996(gp) # 100005a8 <last_update_gametime>
static uint32_t clock_ms(void) { return (uint32_t)TIMER_TO_MS(read_time()); }
    2a8c:	842a                	mv	s0,a0
  time_moving = now_ms - last_update_gametime;
    2a8e:	40f507b3          	sub	a5,a0,a5
    2a92:	82f1a423          	sw	a5,-2008(gp) # 1000059c <time_moving>
  search_stop_reason reason = turn_stop_reason();
    2a96:	d89fe0ef          	jal	181e <turn_stop_reason>
  if (reason != SEARCH_CONTINUE) {
    2a9a:	ed19                	bnez	a0,2ab8 <act_on_my_time+0x54>
  if (turn.status == ALPHA_BETA_IDLE)
    2a9c:	10006737          	lui	a4,0x10006
    2aa0:	ac870713          	addi	a4,a4,-1336 # 10005ac8 <turn>
    2aa4:	4f1c                	lw	a5,24(a4)
    2aa6:	cf91                	beqz	a5,2ac2 <act_on_my_time+0x5e>
  if (turn.status == ALPHA_BETA_RUNNING)
    2aa8:	4605                	li	a2,1
    2aaa:	06c78663          	beq	a5,a2,2b16 <act_on_my_time+0xb2>
    reason = STOP_SEARCH_ERROR;
    2aae:	ffe78513          	addi	a0,a5,-2
    2ab2:	00a03533          	snez	a0,a0
    2ab6:	0511                	addi	a0,a0,4
}
    2ab8:	5462                	lw	s0,56(sp)
    2aba:	50f2                	lw	ra,60(sp)
    2abc:	6121                	addi	sp,sp,64
    finish_turn(reason);
    2abe:	b70ff06f          	j	1e2e <finish_turn>
      start_alpha_beta_with_history(board, GAME_MAX_SEARCH_DEPTH, history);
    2ac2:	476c                	lw	a1,76(a4)
    2ac4:	4b28                	lw	a0,80(a4)
    2ac6:	06c75783          	lhu	a5,108(a4)
    2aca:	05472f03          	lw	t5,84(a4)
    2ace:	05872e83          	lw	t4,88(a4)
    2ad2:	05c72e03          	lw	t3,92(a4)
    2ad6:	06072303          	lw	t1,96(a4)
    2ada:	06472883          	lw	a7,100(a4)
    2ade:	06872803          	lw	a6,104(a4)
    2ae2:	07070613          	addi	a2,a4,112
    2ae6:	c02e                	sw	a1,0(sp)
    2ae8:	c22a                	sw	a0,4(sp)
    2aea:	02000593          	li	a1,32
    2aee:	850a                	mv	a0,sp
    2af0:	02f11023          	sh	a5,32(sp)
    2af4:	c47a                	sw	t5,8(sp)
    2af6:	c676                	sw	t4,12(sp)
    2af8:	c872                	sw	t3,16(sp)
    2afa:	ca1a                	sw	t1,20(sp)
    2afc:	cc46                	sw	a7,24(sp)
    2afe:	ce42                	sw	a6,28(sp)
    2b00:	d47fd0ef          	jal	846 <start_alpha_beta_with_history>
  turn.status = started ? ALPHA_BETA_RUNNING : ALPHA_BETA_ERROR;
    2b04:	100067b7          	lui	a5,0x10006
    2b08:	ac878713          	addi	a4,a5,-1336 # 10005ac8 <turn>
    2b0c:	cd1d                	beqz	a0,2b4a <act_on_my_time+0xe6>
    2b0e:	4785                	li	a5,1
    2b10:	cf1c                	sw	a5,24(a4)
  turn.iteration_pending = started;
    2b12:	02f70823          	sb	a5,48(a4)
    time_moving = advance_reply_search(now_ms) - last_update_gametime;
    2b16:	8522                	mv	a0,s0
    2b18:	920ff0ef          	jal	1c38 <advance_reply_search>
    2b1c:	8341a683          	lw	a3,-1996(gp) # 100005a8 <last_update_gametime>
  if (turn.status == ALPHA_BETA_DONE)
    2b20:	100067b7          	lui	a5,0x10006
    2b24:	ac878713          	addi	a4,a5,-1336 # 10005ac8 <turn>
    2b28:	4f1c                	lw	a5,24(a4)
    time_moving = advance_reply_search(now_ms) - last_update_gametime;
    2b2a:	8d15                	sub	a0,a0,a3
  if (turn.status == ALPHA_BETA_DONE)
    2b2c:	4709                	li	a4,2
    time_moving = advance_reply_search(now_ms) - last_update_gametime;
    2b2e:	82a1a423          	sw	a0,-2008(gp) # 1000059c <time_moving>
  if (turn.status == ALPHA_BETA_DONE)
    2b32:	02e78263          	beq	a5,a4,2b56 <act_on_my_time+0xf2>
  else if (turn.status != ALPHA_BETA_RUNNING)
    2b36:	4705                	li	a4,1
    2b38:	00e79d63          	bne	a5,a4,2b52 <act_on_my_time+0xee>
    reason = turn_stop_reason();
    2b3c:	ce3fe0ef          	jal	181e <turn_stop_reason>
  if (reason != SEARCH_CONTINUE)
    2b40:	fd25                	bnez	a0,2ab8 <act_on_my_time+0x54>
}
    2b42:	50f2                	lw	ra,60(sp)
    2b44:	5462                	lw	s0,56(sp)
    2b46:	6121                	addi	sp,sp,64
    2b48:	8082                	ret
  turn.status = started ? ALPHA_BETA_RUNNING : ALPHA_BETA_ERROR;
    2b4a:	478d                	li	a5,3
  turn.iteration_pending = started;
    2b4c:	02070823          	sb	zero,48(a4)
  turn.status = started ? ALPHA_BETA_RUNNING : ALPHA_BETA_ERROR;
    2b50:	cf1c                	sw	a5,24(a4)
    reason = STOP_SEARCH_ERROR;
    2b52:	4515                	li	a0,5
    2b54:	b795                	j	2ab8 <act_on_my_time+0x54>
    reason = STOP_SEARCH_DONE;
    2b56:	4511                	li	a0,4
    2b58:	b785                	j	2ab8 <act_on_my_time+0x54>

00002b5a <control_loop>:
  if (!game_started)
    2b5a:	8301c783          	lbu	a5,-2000(gp) # 100005a4 <game_started>
    2b5e:	c789                	beqz	a5,2b68 <control_loop+0xe>
  if (my_move)
    2b60:	83c1c783          	lbu	a5,-1988(gp) # 100005b0 <my_move>
    2b64:	c399                	beqz	a5,2b6a <control_loop+0x10>
    act_on_my_time();
    2b66:	bdfd                	j	2a64 <act_on_my_time>
}
    2b68:	8082                	ret
  switch (pondering) {
    2b6a:	f10ff06f          	j	227a <ponder.part.0>

00002b6e <ponder>:
  if (!game_started || my_move || GAME_PONDER_PREDICTION_DEPTH == 0)
    2b6e:	8301c783          	lbu	a5,-2000(gp) # 100005a4 <game_started>
    2b72:	c791                	beqz	a5,2b7e <ponder+0x10>
    2b74:	83c1c783          	lbu	a5,-1988(gp) # 100005b0 <my_move>
    2b78:	e399                	bnez	a5,2b7e <ponder+0x10>
  switch (pondering) {
    2b7a:	f00ff06f          	j	227a <ponder.part.0>
}
    2b7e:	8082                	ret

00002b80 <estimate_max_think_time>:
  const uint32_t clock_remaining = gametime > 0 ? (uint32_t)gametime : 0u;
    2b80:	8381a783          	lw	a5,-1992(gp) # 100005ac <gametime>
  if (clock_remaining <= reserved)
    2b84:	6705                	lui	a4,0x1
    2b86:	8ca70713          	addi	a4,a4,-1846 # 8ca <start_alpha_beta_with_history+0x84>
    return 0;
    2b8a:	4501                	li	a0,0
  if (clock_remaining <= reserved)
    2b8c:	02f75a63          	bge	a4,a5,2bc0 <estimate_max_think_time+0x40>
  const uint32_t moves_left = num_moves < 41 ? (uint32_t)(61 - num_moves) : 20u;
    2b90:	82c1a683          	lw	a3,-2004(gp) # 100005a0 <num_moves>
  const uint32_t usable_time = clock_remaining - reserved;
    2b94:	f3678793          	addi	a5,a5,-202
  const uint32_t moves_left = num_moves < 41 ? (uint32_t)(61 - num_moves) : 20u;
    2b98:	02800613          	li	a2,40
  const uint32_t usable_time = clock_remaining - reserved;
    2b9c:	80078793          	addi	a5,a5,-2048
  const uint32_t moves_left = num_moves < 41 ? (uint32_t)(61 - num_moves) : 20u;
    2ba0:	4751                	li	a4,20
    2ba2:	00d64563          	blt	a2,a3,2bac <estimate_max_think_time+0x2c>
    2ba6:	03d00713          	li	a4,61
    2baa:	8f15                	sub	a4,a4,a3
  const uint32_t hard_ms = 3u * (usable_time / moves_left);
    2bac:	02e7d7b3          	divu	a5,a5,a4
  return hard_ms < MAX_THINK_TIME ? hard_ms : MAX_THINK_TIME;
    2bb0:	673d                	lui	a4,0xf
    2bb2:	a6070713          	addi	a4,a4,-1440 # ea60 <_data_load_start+0x9138>
  const uint32_t hard_ms = 3u * (usable_time / moves_left);
    2bb6:	00179513          	slli	a0,a5,0x1
    2bba:	953e                	add	a0,a0,a5
  return hard_ms < MAX_THINK_TIME ? hard_ms : MAX_THINK_TIME;
    2bbc:	00a76363          	bltu	a4,a0,2bc2 <estimate_max_think_time+0x42>
}
    2bc0:	8082                	ret
  return hard_ms < MAX_THINK_TIME ? hard_ms : MAX_THINK_TIME;
    2bc2:	853a                	mv	a0,a4
}
    2bc4:	8082                	ret

00002bc6 <MINA_interrupt_handler>:
  wait_halted();
  NPU_CLEAR_IRQ();
}

void MINA_interrupt_handler(void) {
  NPU_HALT();
    2bc6:	40000737          	lui	a4,0x40000
    2bca:	00072023          	sw	zero,0(a4) # 40000000 <_stack_top+0x2fff0000>
  NPU_CLEAR_IRQ();
    2bce:	431c                	lw	a5,0(a4)
  MINA_data_ready = true;
    2bd0:	4605                	li	a2,1
  NPU_CLEAR_IRQ();
    2bd2:	8ff1                	and	a5,a5,a2
    2bd4:	0087e793          	ori	a5,a5,8
    2bd8:	c31c                	sw	a5,0(a4)
  MINA_data_ready = true;
    2bda:	84c18423          	sb	a2,-1976(gp) # 100005bc <MINA_data_ready>
}
    2bde:	8082                	ret

00002be0 <MINA_score_init>:

void MINA_score_init(uint32_t input_vector_base, uint32_t output_vector) {
    2be0:	1141                	addi	sp,sp,-16
    2be2:	c422                	sw	s0,8(sp)
  input_base = input_vector_base;
  output_vector_addr = output_vector;
  NPU_HALT();
    2be4:	400006b7          	lui	a3,0x40000
void MINA_score_init(uint32_t input_vector_base, uint32_t output_vector) {
    2be8:	c606                	sw	ra,12(sp)
  input_base = input_vector_base;
    2bea:	84a1a223          	sw	a0,-1980(gp) # 100005b8 <input_base>
  output_vector_addr = output_vector;
    2bee:	84b1a023          	sw	a1,-1984(gp) # 100005b4 <output_vector_addr>
  NPU_HALT();
    2bf2:	0006a023          	sw	zero,0(a3) # 40000000 <_stack_top+0x2fff0000>
  while (!NPU_IS_HALTED()) {
    2bf6:	00468713          	addi	a4,a3,4
    2bfa:	431c                	lw	a5,0(a4)
    2bfc:	8b85                	andi	a5,a5,1
    2bfe:	dff5                	beqz	a5,2bfa <MINA_score_init+0x1a>
  NPU_RESET();
    2c00:	4789                	li	a5,2
    2c02:	c29c                	sw	a5,0(a3)
  while (NPU_RESET_BUSY()) {
    2c04:	40000737          	lui	a4,0x40000
  NPU_HALT();
    2c08:	0006a023          	sw	zero,0(a3)
  while (NPU_RESET_BUSY()) {
    2c0c:	0711                	addi	a4,a4,4 # 40000004 <_stack_top+0x2fff0004>
    2c0e:	431c                	lw	a5,0(a4)
    2c10:	8ba1                	andi	a5,a5,8
    2c12:	fff5                	bnez	a5,2c0e <MINA_score_init+0x2e>
  while (!NPU_IS_HALTED()) {
    2c14:	40000737          	lui	a4,0x40000
    2c18:	0711                	addi	a4,a4,4 # 40000004 <_stack_top+0x2fff0004>
    2c1a:	400006b7          	lui	a3,0x40000
    2c1e:	431c                	lw	a5,0(a4)
    2c20:	8b85                	andi	a5,a5,1
    2c22:	dff5                	beqz	a5,2c1e <MINA_score_init+0x3e>
  NPU_CLEAR_IRQ();
    2c24:	429c                	lw	a5,0(a3)
  wait_halted();
  reset_halted();
  MINA_data_ready = false;
  reg_NPU_irq(MINA_interrupt_handler, 1);
    2c26:	650d                	lui	a0,0x3
    2c28:	bc650513          	addi	a0,a0,-1082 # 2bc6 <MINA_interrupt_handler>
  NPU_CLEAR_IRQ();
    2c2c:	8b85                	andi	a5,a5,1
    2c2e:	0087e793          	ori	a5,a5,8
    2c32:	c29c                	sw	a5,0(a3)
  reg_NPU_irq(MINA_interrupt_handler, 1);
    2c34:	4641                	li	a2,16
    2c36:	4691                	li	a3,4
    2c38:	4585                	li	a1,1
  MINA_data_ready = false;
    2c3a:	84018423          	sb	zero,-1976(gp) # 100005bc <MINA_data_ready>
  reg_NPU_irq(MINA_interrupt_handler, 1);
    2c3e:	23e1                	jal	3206 <reg_irq_handler>

  /* Clear unused batch rows once, as in the MNIST scratchpad layout. */
  volatile uint32_t *sp = NPU_SCRATCHPAD_BASE;
  const uint32_t first_word = input_base * WORDS_PER_VECTOR;
  for (unsigned i = 0; i < INPUT_TILES * TILE_VECTORS * WORDS_PER_VECTOR; ++i)
    2c40:	8441a783          	lw	a5,-1980(gp) # 100005b8 <input_base>
    2c44:	080606b7          	lui	a3,0x8060
    2c48:	6709                	lui	a4,0x2
    2c4a:	97b6                	add	a5,a5,a3
    2c4c:	078e                	slli	a5,a5,0x3
    2c4e:	88070713          	addi	a4,a4,-1920 # 1880 <turn_stop_reason+0x62>
    2c52:	973e                	add	a4,a4,a5
    sp[first_word + i] = 0;
    2c54:	0007a023          	sw	zero,0(a5)
  for (unsigned i = 0; i < INPUT_TILES * TILE_VECTORS * WORDS_PER_VECTOR; ++i)
    2c58:	0791                	addi	a5,a5,4
    2c5a:	fee79de3          	bne	a5,a4,2c54 <MINA_score_init+0x74>
}
    2c5e:	40b2                	lw	ra,12(sp)
    2c60:	4422                	lw	s0,8(sp)
    2c62:	0141                	addi	sp,sp,16
    2c64:	8082                	ret

00002c66 <MINA_get_score>:
      sp[vector_addr * WORDS_PER_VECTOR + word] = packed;
    }
  }
}

int MINA_get_score(const struct chessboard *board) {
    2c66:	ce010113          	addi	sp,sp,-800
    2c6a:	30812c23          	sw	s0,792(sp)
  uint8_t input[INPUT_VALUES] = {0};
    2c6e:	31000613          	li	a2,784
int MINA_get_score(const struct chessboard *board) {
    2c72:	842a                	mv	s0,a0
  uint8_t input[INPUT_VALUES] = {0};
    2c74:	4581                	li	a1,0
    2c76:	850a                	mv	a0,sp
int MINA_get_score(const struct chessboard *board) {
    2c78:	30112e23          	sw	ra,796(sp)
  uint8_t input[INPUT_VALUES] = {0};
    2c7c:	221010ef          	jal	469c <memset>
  const bool black_to_move = (board->flags & CHESS_BLACK_TO_MOVE) != 0;
    2c80:	02044283          	lbu	t0,32(s0)
  for (unsigned rank = 0; rank < BOARD_SIZE; ++rank) {
    2c84:	4e81                	li	t4,0
    const unsigned row = black_to_move ? BOARD_SIZE - 1u - rank : rank;
    2c86:	439d                	li	t2,7
    2c88:	0102f293          	andi	t0,t0,16
  const bool black_to_move = (board->flags & CHESS_BLACK_TO_MOVE) != 0;
    2c8c:	0042df93          	srli	t6,t0,0x4
      if (type < CHESS_PAWN || type > CHESS_KING)
    2c90:	4315                	li	t1,5
        plane += PLANES_PER_SIDE;
    2c92:	4f31                	li	t5,12
          type == CHESS_KING && (board->flags & rights) != 0;
    2c94:	4e19                	li	t3,6
    for (unsigned file = 0; file < BOARD_SIZE; ++file) {
    2c96:	48a1                	li	a7,8
    const unsigned row = black_to_move ? BOARD_SIZE - 1u - rank : rank;
    2c98:	87f6                	mv	a5,t4
    2c9a:	00028463          	beqz	t0,2ca2 <MINA_get_score+0x3c>
    2c9e:	41d387b3          	sub	a5,t2,t4
    for (unsigned file = 0; file < BOARD_SIZE; ++file) {
    2ca2:	00179513          	slli	a0,a5,0x1
    2ca6:	953e                	add	a0,a0,a5
    2ca8:	002e9813          	slli	a6,t4,0x2
    2cac:	0516                	slli	a0,a0,0x5
    2cae:	9822                	add	a6,a6,s0
    2cb0:	4681                	li	a3,0
  unsigned byte_index = rank * 4u + file / 2u;
    2cb2:	0016d793          	srli	a5,a3,0x1
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    2cb6:	97c2                	add	a5,a5,a6
    2cb8:	0007c783          	lbu	a5,0(a5)
  unsigned shift = (file & 1u) * 4u;
    2cbc:	0016f713          	andi	a4,a3,1
    2cc0:	070a                	slli	a4,a4,0x2
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    2cc2:	40e7d7b3          	sra	a5,a5,a4
      const unsigned type = piece & CHESS_TYPE_MASK;
    2cc6:	0077f593          	andi	a1,a5,7
      if (type < CHESS_PAWN || type > CHESS_KING)
    2cca:	8ba1                	andi	a5,a5,8
      const unsigned rights = black ? black_rights : white_rights;
    2ccc:	0017b713          	seqz	a4,a5
    2cd0:	40e00733          	neg	a4,a4
      if (type < CHESS_PAWN || type > CHESS_KING)
    2cd4:	fff58613          	addi	a2,a1,-1
    for (unsigned file = 0; file < BOARD_SIZE; ++file) {
    2cd8:	0685                	addi	a3,a3,1 # 8060001 <_data_load_start+0x805a6d9>
      const unsigned rights = black ? black_rights : white_rights;
    2cda:	9b5d                	andi	a4,a4,-9
      if (black != black_to_move)
    2cdc:	838d                	srli	a5,a5,0x3
      if (type < CHESS_PAWN || type > CHESS_KING)
    2cde:	02c36163          	bltu	t1,a2,2d00 <MINA_get_score+0x9a>
        plane += PLANES_PER_SIDE;
    2ce2:	40bf0633          	sub	a2,t5,a1
      if (black != black_to_move)
    2ce6:	00ff9463          	bne	t6,a5,2cee <MINA_get_score+0x88>
      unsigned plane = CHESS_KING - type;
    2cea:	40be0633          	sub	a2,t3,a1
      input[index + plane] = can_castle ? 8u : 4u;
    2cee:	0e1c                	addi	a5,sp,784
    2cf0:	963e                	add	a2,a2,a5
    2cf2:	962a                	add	a2,a2,a0
      const unsigned rights = black ? black_rights : white_rights;
    2cf4:	0731                	addi	a4,a4,12
      input[index + plane] = can_castle ? 8u : 4u;
    2cf6:	4791                	li	a5,4
          type == CHESS_KING && (board->flags & rights) != 0;
    2cf8:	11c58163          	beq	a1,t3,2dfa <MINA_get_score+0x194>
      input[index + plane] = can_castle ? 8u : 4u;
    2cfc:	cef60823          	sb	a5,-784(a2)
    for (unsigned file = 0; file < BOARD_SIZE; ++file) {
    2d00:	0531                	addi	a0,a0,12
    2d02:	fb1698e3          	bne	a3,a7,2cb2 <MINA_get_score+0x4c>
  for (unsigned rank = 0; rank < BOARD_SIZE; ++rank) {
    2d06:	0e85                	addi	t4,t4,1
    2d08:	f8de98e3          	bne	t4,a3,2c98 <MINA_get_score+0x32>
  encode_board(board, input);

  NPU_HALT();
    2d0c:	400007b7          	lui	a5,0x40000
    2d10:	0007a023          	sw	zero,0(a5) # 40000000 <_stack_top+0x2fff0000>
  while (!NPU_IS_HALTED()) {
    2d14:	00478713          	addi	a4,a5,4
    2d18:	431c                	lw	a5,0(a4)
    2d1a:	8b85                	andi	a5,a5,1
    2d1c:	dff5                	beqz	a5,2d18 <MINA_get_score+0xb2>
    const uint32_t vector_addr = input_base + tile * TILE_VECTORS;
    2d1e:	8441a503          	lw	a0,-1980(gp) # 100005b8 <input_base>
    2d22:	403007b7          	lui	a5,0x40300
    2d26:	0791                	addi	a5,a5,4 # 40300004 <_stack_top+0x302f0004>
    2d28:	050e                	slli	a0,a0,0x3
    2d2a:	953e                	add	a0,a0,a5
    2d2c:	00410813          	addi	a6,sp,4
    2d30:	4891                	li	a7,4
      for (unsigned lane = 0; lane < LANES_PER_WORD; ++lane) {
    2d32:	02000593          	li	a1,32
  for (unsigned tile = 0; tile < INPUT_TILES; ++tile) {
    2d36:	31400313          	li	t1,788
      for (unsigned lane = 0; lane < LANES_PER_WORD; ++lane) {
    2d3a:	ffc80693          	addi	a3,a6,-4
    const uint32_t vector_addr = input_base + tile * TILE_VECTORS;
    2d3e:	4781                	li	a5,0
      uint32_t packed = 0;
    2d40:	4601                	li	a2,0
        packed |= (uint32_t)input[index] << (8u * lane);
    2d42:	0006c703          	lbu	a4,0(a3)
      for (unsigned lane = 0; lane < LANES_PER_WORD; ++lane) {
    2d46:	0685                	addi	a3,a3,1
        packed |= (uint32_t)input[index] << (8u * lane);
    2d48:	00f71733          	sll	a4,a4,a5
      for (unsigned lane = 0; lane < LANES_PER_WORD; ++lane) {
    2d4c:	07a1                	addi	a5,a5,8
        packed |= (uint32_t)input[index] << (8u * lane);
    2d4e:	8e59                	or	a2,a2,a4
      for (unsigned lane = 0; lane < LANES_PER_WORD; ++lane) {
    2d50:	feb799e3          	bne	a5,a1,2d42 <MINA_get_score+0xdc>
      sp[vector_addr * WORDS_PER_VECTOR + word] = packed;
    2d54:	fec52e23          	sw	a2,-4(a0)
    2d58:	86c2                	mv	a3,a6
    2d5a:	4781                	li	a5,0
      uint32_t packed = 0;
    2d5c:	4601                	li	a2,0
        packed |= (uint32_t)input[index] << (8u * lane);
    2d5e:	0006c703          	lbu	a4,0(a3)
      for (unsigned lane = 0; lane < LANES_PER_WORD; ++lane) {
    2d62:	0685                	addi	a3,a3,1
        packed |= (uint32_t)input[index] << (8u * lane);
    2d64:	00f71733          	sll	a4,a4,a5
      for (unsigned lane = 0; lane < LANES_PER_WORD; ++lane) {
    2d68:	07a1                	addi	a5,a5,8
        packed |= (uint32_t)input[index] << (8u * lane);
    2d6a:	8e59                	or	a2,a2,a4
      for (unsigned lane = 0; lane < LANES_PER_WORD; ++lane) {
    2d6c:	feb799e3          	bne	a5,a1,2d5e <MINA_get_score+0xf8>
      sp[vector_addr * WORDS_PER_VECTOR + word] = packed;
    2d70:	c110                	sw	a2,0(a0)
  for (unsigned tile = 0; tile < INPUT_TILES; ++tile) {
    2d72:	08a1                	addi	a7,a7,8
    2d74:	04050513          	addi	a0,a0,64
    2d78:	0821                	addi	a6,a6,8
    2d7a:	fc6890e3          	bne	a7,t1,2d3a <MINA_get_score+0xd4>
  NPU_RESET();
    2d7e:	400007b7          	lui	a5,0x40000
  wait_halted();
  write_input(input);

  MINA_data_ready = false;
    2d82:	84018423          	sb	zero,-1976(gp) # 100005bc <MINA_data_ready>
  NPU_RESET();
    2d86:	4709                	li	a4,2
    2d88:	c398                	sw	a4,0(a5)
  NPU_HALT();
    2d8a:	0007a023          	sw	zero,0(a5) # 40000000 <_stack_top+0x2fff0000>
  while (NPU_RESET_BUSY()) {
    2d8e:	00478713          	addi	a4,a5,4
    2d92:	431c                	lw	a5,0(a4)
    2d94:	8ba1                	andi	a5,a5,8
    2d96:	fff5                	bnez	a5,2d92 <MINA_get_score+0x12c>
  while (!NPU_IS_HALTED()) {
    2d98:	40000737          	lui	a4,0x40000
    2d9c:	0711                	addi	a4,a4,4 # 40000004 <_stack_top+0x2fff0004>
    2d9e:	40000637          	lui	a2,0x40000
    2da2:	431c                	lw	a5,0(a4)
    2da4:	8b85                	andi	a5,a5,1
    2da6:	dff5                	beqz	a5,2da2 <MINA_get_score+0x13c>
  NPU_CLEAR_IRQ();
    2da8:	421c                	lw	a5,0(a2)
  reset_halted();
  NPU_START();
    2daa:	4705                	li	a4,1
  NPU_CLEAR_IRQ();
    2dac:	8ff9                	and	a5,a5,a4
    2dae:	0087e793          	ori	a5,a5,8
    2db2:	c21c                	sw	a5,0(a2)
  NPU_START();
    2db4:	c218                	sw	a4,0(a2)
  while (!MINA_data_ready) {
    2db6:	8481c783          	lbu	a5,-1976(gp) # 100005bc <MINA_data_ready>
    2dba:	dff5                	beqz	a5,2db6 <MINA_get_score+0x150>
  while (!NPU_IS_HALTED()) {
    2dbc:	40000737          	lui	a4,0x40000
    2dc0:	0711                	addi	a4,a4,4 # 40000004 <_stack_top+0x2fff0004>
    2dc2:	431c                	lw	a5,0(a4)
    2dc4:	8b85                	andi	a5,a5,1
    2dc6:	dff5                	beqz	a5,2dc2 <MINA_get_score+0x15c>
  }

  wait_halted();
  const volatile uint32_t *sp = NPU_SCRATCHPAD_BASE;
  const unsigned raw = sp[output_vector_addr * WORDS_PER_VECTOR] & 0xffu;
    2dc8:	8401a783          	lw	a5,-1984(gp) # 100005b4 <output_vector_addr>
    2dcc:	40300737          	lui	a4,0x40300
    2dd0:	078e                	slli	a5,a5,0x3
    2dd2:	97ba                	add	a5,a5,a4
    2dd4:	439c                	lw	a5,0(a5)
  const int signed_score = raw < 128u ? (int)raw : (int)raw - 256;
    2dd6:	0807f713          	andi	a4,a5,128
  const unsigned raw = sp[output_vector_addr * WORDS_PER_VECTOR] & 0xffu;
    2dda:	0ff7f793          	zext.b	a5,a5
  const int signed_score = raw < 128u ? (int)raw : (int)raw - 256;
    2dde:	c319                	beqz	a4,2de4 <MINA_get_score+0x17e>
    2de0:	f0078793          	addi	a5,a5,-256
  return signed_score * CP_PER_UNIT;
}
    2de4:	31c12083          	lw	ra,796(sp)
    2de8:	31812403          	lw	s0,792(sp)
  return signed_score * CP_PER_UNIT;
    2dec:	00279513          	slli	a0,a5,0x2
    2df0:	953e                	add	a0,a0,a5
}
    2df2:	0506                	slli	a0,a0,0x1
    2df4:	32010113          	addi	sp,sp,800
    2df8:	8082                	ret
          type == CHESS_KING && (board->flags & rights) != 0;
    2dfa:	02044783          	lbu	a5,32(s0)
    2dfe:	8ff9                	and	a5,a5,a4
      input[index + plane] = can_castle ? 8u : 4u;
    2e00:	00f037b3          	snez	a5,a5
    2e04:	078a                	slli	a5,a5,0x2
    2e06:	0791                	addi	a5,a5,4
    2e08:	bdd5                	j	2cfc <MINA_get_score+0x96>

00002e0a <set_input>:
#include "../include/gpio.h"

void set_input(int gpio_num) { *GPIO_T |= (1 << gpio_num); }
    2e0a:	20003737          	lui	a4,0x20003
    2e0e:	4354                	lw	a3,4(a4)
    2e10:	4785                	li	a5,1
    2e12:	00a797b3          	sll	a5,a5,a0
    2e16:	8fd5                	or	a5,a5,a3
    2e18:	c35c                	sw	a5,4(a4)
    2e1a:	8082                	ret

00002e1c <set_output>:
void set_output(int gpio_num) { *GPIO_T &= ~(1 << gpio_num); }
    2e1c:	20003737          	lui	a4,0x20003
    2e20:	4354                	lw	a3,4(a4)
    2e22:	4785                	li	a5,1
    2e24:	00a797b3          	sll	a5,a5,a0
    2e28:	fff7c793          	not	a5,a5
    2e2c:	8ff5                	and	a5,a5,a3
    2e2e:	c35c                	sw	a5,4(a4)
    2e30:	8082                	ret
	...

00002e34 <init_interrupts>:
int plic_idx_sort[8] = {0, 1, 2, 3, 4, 5, 6, 7};
void (*timer_irq_handler)(void) = NULL;

void init_interrupts(void) {
  // A. Point mtvec to our handler (Direct mode: lowest 2 bits are 00)
  write_csr(mtvec, (unsigned long)trap_handler);
    2e34:	678d                	lui	a5,0x3
    2e36:	ed078793          	addi	a5,a5,-304 # 2ed0 <trap_handler>
    2e3a:	30579073          	csrw	mtvec,a5

  // B. Enable Machine External Interrupts in the 'mie' register
  set_csr(mie, MIE_MEIE);
    2e3e:	6785                	lui	a5,0x1
    2e40:	80078793          	addi	a5,a5,-2048 # 800 <start_alpha_beta+0x46>
    2e44:	3047a7f3          	csrrs	a5,mie,a5

  // C. Enable Global Machine Interrupts in the 'mstatus' register
  set_csr(mstatus, MSTATUS_MIE);
    2e48:	300467f3          	csrrsi	a5,mstatus,8
}
    2e4c:	8082                	ret

00002e4e <plic_irq_handler>:
      // Hang indefinitely for debugger attachment
    }
  }
}

void plic_irq_handler(void) {
    2e4e:	7179                	addi	sp,sp,-48

  uint32_t pending = *PLIC_IRQ_PEND;
    2e50:	200007b7          	lui	a5,0x20000
void plic_irq_handler(void) {
    2e54:	c85a                	sw	s6,16(sp)
    2e56:	c65e                	sw	s7,12(sp)
    2e58:	10000b37          	lui	s6,0x10000
  uint32_t pending = *PLIC_IRQ_PEND;
    2e5c:	0047ab83          	lw	s7,4(a5) # 20000004 <_stack_top+0xfff0004>

  for (int i = 0; i < 8; i++) {
    2e60:	000b0b13          	mv	s6,s6
void plic_irq_handler(void) {
    2e64:	d04a                	sw	s2,32(sp)
    2e66:	ca56                	sw	s5,20(sp)
    int current_idx = plic_idx_sort[i];

    if ((pending & (1 << current_idx)) != 0) {
      if (plic_irq_handlers[current_idx] &&
    2e68:	10006937          	lui	s2,0x10006
          plic_irq_priorities[current_idx] != -1) {
        plic_irq_handlers[current_idx]();

        // THIS ASSUMES THE HANDLER CLEARS THE STATE CAUSING THE INTERRUPT,
        // OTHERWISE THE IRQ WILL TRIGGER AGAIN
        *PLIC_CLAIM_REG = 1 << current_idx;
    2e6c:	20000ab7          	lui	s5,0x20000
void plic_irq_handler(void) {
    2e70:	d226                	sw	s1,36(sp)
    2e72:	ce4e                	sw	s3,28(sp)
    2e74:	cc52                	sw	s4,24(sp)
    2e76:	c462                	sw	s8,8(sp)
    2e78:	d606                	sw	ra,44(sp)
    2e7a:	d422                	sw	s0,40(sp)
    2e7c:	84da                	mv	s1,s6
    2e7e:	020b0a13          	addi	s4,s6,32 # 10000020 <plic_irq_priorities>
      if (plic_irq_handlers[current_idx] &&
    2e82:	02490913          	addi	s2,s2,36 # 10006024 <plic_irq_handlers>
        *PLIC_CLAIM_REG = 1 << current_idx;
    2e86:	0aa1                	addi	s5,s5,8 # 20000008 <_stack_top+0xfff0008>
    if ((pending & (1 << current_idx)) != 0) {
    2e88:	4985                	li	s3,1
      if (plic_irq_handlers[current_idx] &&
    2e8a:	5c7d                	li	s8,-1
    int current_idx = plic_idx_sort[i];
    2e8c:	409c                	lw	a5,0(s1)
    if ((pending & (1 << current_idx)) != 0) {
    2e8e:	00f99433          	sll	s0,s3,a5
      if (plic_irq_handlers[current_idx] &&
    2e92:	00279713          	slli	a4,a5,0x2
    if ((pending & (1 << current_idx)) != 0) {
    2e96:	017477b3          	and	a5,s0,s7
      if (plic_irq_handlers[current_idx] &&
    2e9a:	00e906b3          	add	a3,s2,a4
    if ((pending & (1 << current_idx)) != 0) {
    2e9e:	cb91                	beqz	a5,2eb2 <plic_irq_handler+0x64>
      if (plic_irq_handlers[current_idx] &&
    2ea0:	429c                	lw	a5,0(a3)
          plic_irq_priorities[current_idx] != -1) {
    2ea2:	975a                	add	a4,a4,s6
      if (plic_irq_handlers[current_idx] &&
    2ea4:	c799                	beqz	a5,2eb2 <plic_irq_handler+0x64>
    2ea6:	5318                	lw	a4,32(a4)
    2ea8:	01870563          	beq	a4,s8,2eb2 <plic_irq_handler+0x64>
        plic_irq_handlers[current_idx]();
    2eac:	9782                	jalr	a5
        *PLIC_CLAIM_REG = 1 << current_idx;
    2eae:	008aa023          	sw	s0,0(s5)
  for (int i = 0; i < 8; i++) {
    2eb2:	0491                	addi	s1,s1,4
    2eb4:	fd449ce3          	bne	s1,s4,2e8c <plic_irq_handler+0x3e>
      }
    }
  }
}
    2eb8:	50b2                	lw	ra,44(sp)
    2eba:	5422                	lw	s0,40(sp)
    2ebc:	5492                	lw	s1,36(sp)
    2ebe:	5902                	lw	s2,32(sp)
    2ec0:	49f2                	lw	s3,28(sp)
    2ec2:	4a62                	lw	s4,24(sp)
    2ec4:	4ad2                	lw	s5,20(sp)
    2ec6:	4b42                	lw	s6,16(sp)
    2ec8:	4bb2                	lw	s7,12(sp)
    2eca:	4c22                	lw	s8,8(sp)
    2ecc:	6145                	addi	sp,sp,48
    2ece:	8082                	ret

00002ed0 <trap_handler>:
void __attribute__((interrupt("machine"), aligned(4))) trap_handler(void) {
    2ed0:	7171                	addi	sp,sp,-176
    2ed2:	d706                	sw	ra,172(sp)
    2ed4:	d516                	sw	t0,168(sp)
    2ed6:	003022f3          	frcsr	t0
    2eda:	d316                	sw	t0,164(sp)
    2edc:	d11a                	sw	t1,160(sp)
    2ede:	cf1e                	sw	t2,156(sp)
    2ee0:	cd22                	sw	s0,152(sp)
    2ee2:	cb26                	sw	s1,148(sp)
    2ee4:	c92a                	sw	a0,144(sp)
    2ee6:	c72e                	sw	a1,140(sp)
    2ee8:	c532                	sw	a2,136(sp)
    2eea:	c336                	sw	a3,132(sp)
    2eec:	c13a                	sw	a4,128(sp)
    2eee:	debe                	sw	a5,124(sp)
    2ef0:	dcc2                	sw	a6,120(sp)
    2ef2:	dac6                	sw	a7,116(sp)
    2ef4:	d8ca                	sw	s2,112(sp)
    2ef6:	d6ce                	sw	s3,108(sp)
    2ef8:	d4f2                	sw	t3,104(sp)
    2efa:	d2f6                	sw	t4,100(sp)
    2efc:	d0fa                	sw	t5,96(sp)
    2efe:	cefe                	sw	t6,92(sp)
    2f00:	e682                	fsw	ft0,76(sp)
    2f02:	e486                	fsw	ft1,72(sp)
    2f04:	e28a                	fsw	ft2,68(sp)
    2f06:	e08e                	fsw	ft3,64(sp)
    2f08:	fe12                	fsw	ft4,60(sp)
    2f0a:	fc16                	fsw	ft5,56(sp)
    2f0c:	fa1a                	fsw	ft6,52(sp)
    2f0e:	f81e                	fsw	ft7,48(sp)
    2f10:	f62a                	fsw	fa0,44(sp)
    2f12:	f42e                	fsw	fa1,40(sp)
    2f14:	f232                	fsw	fa2,36(sp)
    2f16:	f036                	fsw	fa3,32(sp)
    2f18:	ee3a                	fsw	fa4,28(sp)
    2f1a:	ec3e                	fsw	fa5,24(sp)
    2f1c:	ea42                	fsw	fa6,20(sp)
    2f1e:	e846                	fsw	fa7,16(sp)
    2f20:	e672                	fsw	ft8,12(sp)
    2f22:	e476                	fsw	ft9,8(sp)
    2f24:	e27a                	fsw	ft10,4(sp)
    2f26:	e07e                	fsw	ft11,0(sp)
  unsigned long cause = read_csr(mcause);
    2f28:	34202473          	csrr	s0,mcause
  if ((long)cause < 0) {
    2f2c:	06045963          	bgez	s0,2f9e <trap_handler+0xce>
    unsigned long exception_code = cause & ~(1UL << (sizeof(long) * 8 - 1));
    2f30:	00141793          	slli	a5,s0,0x1
    2f34:	8385                	srli	a5,a5,0x1
    if (exception_code == IRQ_M_EXT) {
    2f36:	472d                	li	a4,11
    2f38:	0ce78f63          	beq	a5,a4,3016 <trap_handler+0x146>
    } else if (exception_code == IRQ_M_TIMER) {
    2f3c:	471d                	li	a4,7
    2f3e:	0ce78e63          	beq	a5,a4,301a <trap_handler+0x14a>
}
    2f42:	50ba                	lw	ra,172(sp)
    2f44:	529a                	lw	t0,164(sp)
    2f46:	00329073          	fscsr	t0
    2f4a:	446a                	lw	s0,152(sp)
    2f4c:	52aa                	lw	t0,168(sp)
    2f4e:	530a                	lw	t1,160(sp)
    2f50:	43fa                	lw	t2,156(sp)
    2f52:	44da                	lw	s1,148(sp)
    2f54:	454a                	lw	a0,144(sp)
    2f56:	45ba                	lw	a1,140(sp)
    2f58:	462a                	lw	a2,136(sp)
    2f5a:	469a                	lw	a3,132(sp)
    2f5c:	470a                	lw	a4,128(sp)
    2f5e:	57f6                	lw	a5,124(sp)
    2f60:	5866                	lw	a6,120(sp)
    2f62:	58d6                	lw	a7,116(sp)
    2f64:	5946                	lw	s2,112(sp)
    2f66:	59b6                	lw	s3,108(sp)
    2f68:	5e26                	lw	t3,104(sp)
    2f6a:	5e96                	lw	t4,100(sp)
    2f6c:	5f06                	lw	t5,96(sp)
    2f6e:	4ff6                	lw	t6,92(sp)
    2f70:	6036                	flw	ft0,76(sp)
    2f72:	60a6                	flw	ft1,72(sp)
    2f74:	6116                	flw	ft2,68(sp)
    2f76:	6186                	flw	ft3,64(sp)
    2f78:	7272                	flw	ft4,60(sp)
    2f7a:	72e2                	flw	ft5,56(sp)
    2f7c:	7352                	flw	ft6,52(sp)
    2f7e:	73c2                	flw	ft7,48(sp)
    2f80:	7532                	flw	fa0,44(sp)
    2f82:	75a2                	flw	fa1,40(sp)
    2f84:	7612                	flw	fa2,36(sp)
    2f86:	7682                	flw	fa3,32(sp)
    2f88:	6772                	flw	fa4,28(sp)
    2f8a:	67e2                	flw	fa5,24(sp)
    2f8c:	6852                	flw	fa6,20(sp)
    2f8e:	68c2                	flw	fa7,16(sp)
    2f90:	6e32                	flw	ft8,12(sp)
    2f92:	6ea2                	flw	ft9,8(sp)
    2f94:	6f12                	flw	ft10,4(sp)
    2f96:	6f82                	flw	ft11,0(sp)
    2f98:	614d                	addi	sp,sp,176
    2f9a:	30200073          	mret
    uart_polled_puts("\r\n\r\n=== CPU EXCEPTION / CRASH DETECTED ===\r\n");
    2f9e:	6515                	lui	a0,0x5
    2fa0:	70c50513          	addi	a0,a0,1804 # 570c <king.2+0x144>
    2fa4:	149000ef          	jal	38ec <uart_polled_puts>
    uart_print_hex("mcause: 0x", (uint32_t)cause);
    2fa8:	6515                	lui	a0,0x5
    2faa:	85a2                	mv	a1,s0
    2fac:	73c50513          	addi	a0,a0,1852 # 573c <king.2+0x174>
    2fb0:	161000ef          	jal	3910 <uart_print_hex>
    uart_print_hex("mepc  : 0x", (uint32_t)read_csr(mepc));
    2fb4:	341025f3          	csrr	a1,mepc
    2fb8:	6515                	lui	a0,0x5
    2fba:	74850513          	addi	a0,a0,1864 # 5748 <king.2+0x180>
    2fbe:	153000ef          	jal	3910 <uart_print_hex>
    uart_print_hex("mtval : 0x", (uint32_t)read_csr(mtval));
    2fc2:	343025f3          	csrr	a1,mtval
    2fc6:	6515                	lui	a0,0x5
    2fc8:	75450513          	addi	a0,a0,1876 # 5754 <king.2+0x18c>
    2fcc:	145000ef          	jal	3910 <uart_print_hex>
    uart_polled_puts("--- Stack Backtrace Search ---\r\n");
    2fd0:	6515                	lui	a0,0x5
    while (stack_ptr < stack_top_ptr) {
    2fd2:	100104b7          	lui	s1,0x10010
    uart_polled_puts("--- Stack Backtrace Search ---\r\n");
    2fd6:	76050513          	addi	a0,a0,1888 # 5760 <king.2+0x198>
    while (stack_ptr < stack_top_ptr) {
    2fda:	00048493          	mv	s1,s1
    uart_polled_puts("--- Stack Backtrace Search ---\r\n");
    2fde:	10f000ef          	jal	38ec <uart_polled_puts>
    while (stack_ptr < stack_top_ptr) {
    2fe2:	02917463          	bgeu	sp,s1,300a <trap_handler+0x13a>
    2fe6:	6795                	lui	a5,0x5
        uart_print_hex("  from instruction addr: 0x", val);
    2fe8:	78478993          	addi	s3,a5,1924 # 5784 <king.2+0x1bc>
    2fec:	840a                	mv	s0,sp
      if (val >= 0x00000000 && val < 0x00004000) {
    2fee:	6911                	lui	s2,0x4
    2ff0:	a021                	j	2ff8 <trap_handler+0x128>
    while (stack_ptr < stack_top_ptr) {
    2ff2:	0411                	addi	s0,s0,4
    2ff4:	00947b63          	bgeu	s0,s1,300a <trap_handler+0x13a>
      uint32_t val = *stack_ptr;
    2ff8:	400c                	lw	a1,0(s0)
      if (val >= 0x00000000 && val < 0x00004000) {
    2ffa:	ff25fce3          	bgeu	a1,s2,2ff2 <trap_handler+0x122>
        uart_print_hex("  from instruction addr: 0x", val);
    2ffe:	854e                	mv	a0,s3
    while (stack_ptr < stack_top_ptr) {
    3000:	0411                	addi	s0,s0,4
        uart_print_hex("  from instruction addr: 0x", val);
    3002:	10f000ef          	jal	3910 <uart_print_hex>
    while (stack_ptr < stack_top_ptr) {
    3006:	fe9469e3          	bltu	s0,s1,2ff8 <trap_handler+0x128>
    uart_polled_puts("System halted.\r\n");
    300a:	6515                	lui	a0,0x5
    300c:	7a050513          	addi	a0,a0,1952 # 57a0 <king.2+0x1d8>
    3010:	0dd000ef          	jal	38ec <uart_polled_puts>
    while (1) {
    3014:	a001                	j	3014 <trap_handler+0x144>
      plic_irq_handler();
    3016:	3d25                	jal	2e4e <plic_irq_handler>
    3018:	b72d                	j	2f42 <trap_handler+0x72>
      if (timer_irq_handler) {
    301a:	84c1a783          	lw	a5,-1972(gp) # 100005c0 <timer_irq_handler>
    301e:	f20782e3          	beqz	a5,2f42 <trap_handler+0x72>
        timer_irq_handler();
    3022:	9782                	jalr	a5
    3024:	bf39                	j	2f42 <trap_handler+0x72>

00003026 <resort_by_prior>:
  *PLIC_IRQ_ACTV |= actv_mask;

  resort_by_prior();
}

void resort_by_prior() {
    3026:	1141                	addi	sp,sp,-16

  for (int i = 0; i < 8; i++) {
    plic_idx_sort[i] = i;
    3028:	100007b7          	lui	a5,0x10000
    302c:	00078793          	mv	a5,a5
void resort_by_prior() {
    3030:	c622                	sw	s0,12(sp)
    3032:	c426                	sw	s1,8(sp)
    3034:	c24a                	sw	s2,4(sp)
    3036:	c04e                	sw	s3,0(sp)
    plic_idx_sort[i] = i;
    3038:	4709                	li	a4,2
    303a:	c798                	sw	a4,8(a5)
    303c:	470d                	li	a4,3
    303e:	c7d8                	sw	a4,12(a5)
    3040:	4711                	li	a4,4
    3042:	cb98                	sw	a4,16(a5)
    3044:	4715                	li	a4,5
    3046:	cbd8                	sw	a4,20(a5)
    3048:	4719                	li	a4,6
    304a:	cf98                	sw	a4,24(a5)
  }

  // 19-Comparator Sorting Network for N=8
  // Layer 1
  CS(0, 1);
    304c:	0207a283          	lw	t0,32(a5) # 10000020 <plic_irq_priorities>
    plic_idx_sort[i] = i;
    3050:	471d                	li	a4,7
  CS(0, 1);
    3052:	53c4                	lw	s1,36(a5)
    plic_idx_sort[i] = i;
    3054:	cfd8                	sw	a4,28(a5)
    3056:	4705                	li	a4,1
    3058:	0007a023          	sw	zero,0(a5)
    305c:	c3d8                	sw	a4,4(a5)
  CS(0, 1);
    305e:	8eba                	mv	t4,a4
    3060:	4401                	li	s0,0
    3062:	0092da63          	bge	t0,s1,3076 <resort_by_prior+0x50>
    3066:	8696                	mv	a3,t0
    3068:	c398                	sw	a4,0(a5)
    306a:	82a6                	mv	t0,s1
    306c:	0007a223          	sw	zero,4(a5)
    3070:	84b6                	mv	s1,a3
    3072:	843a                	mv	s0,a4
    3074:	4e81                	li	t4,0
  CS(2, 3);
    3076:	578c                	lw	a1,40(a5)
    3078:	57d8                	lw	a4,44(a5)
    307a:	4f0d                	li	t5,3
    307c:	4809                	li	a6,2
    307e:	00e5db63          	bge	a1,a4,3094 <resort_by_prior+0x6e>
    3082:	86ae                	mv	a3,a1
    3084:	01e7a423          	sw	t5,8(a5)
    3088:	0107a623          	sw	a6,12(a5)
    308c:	85ba                	mv	a1,a4
    308e:	8f42                	mv	t5,a6
    3090:	8736                	mv	a4,a3
    3092:	480d                	li	a6,3
  CS(4, 5);
    3094:	5b94                	lw	a3,48(a5)
    3096:	5bd0                	lw	a2,52(a5)
    3098:	4e15                	li	t3,5
    309a:	4311                	li	t1,4
    309c:	00c6db63          	bge	a3,a2,30b2 <resort_by_prior+0x8c>
    30a0:	8536                	mv	a0,a3
    30a2:	01c7a823          	sw	t3,16(a5)
    30a6:	0067aa23          	sw	t1,20(a5)
    30aa:	86b2                	mv	a3,a2
    30ac:	8e1a                	mv	t3,t1
    30ae:	862a                	mv	a2,a0
    30b0:	4315                	li	t1,5
  CS(6, 7);
    30b2:	5f88                	lw	a0,56(a5)
    30b4:	03c7af83          	lw	t6,60(a5)
    30b8:	439d                	li	t2,7
    30ba:	4899                	li	a7,6
    30bc:	01f55b63          	bge	a0,t6,30d2 <resort_by_prior+0xac>
    30c0:	892a                	mv	s2,a0
    30c2:	0077ac23          	sw	t2,24(a5)
    30c6:	0117ae23          	sw	a7,28(a5)
    30ca:	857e                	mv	a0,t6
    30cc:	83c6                	mv	t2,a7
    30ce:	8fca                	mv	t6,s2
    30d0:	489d                	li	a7,7
  // Layer 2
  CS(0, 2);
    30d2:	00b2db63          	bge	t0,a1,30e8 <resort_by_prior+0xc2>
    30d6:	89ae                	mv	s3,a1
    30d8:	8942                	mv	s2,a6
    30da:	0107a023          	sw	a6,0(a5)
    30de:	c780                	sw	s0,8(a5)
    30e0:	8596                	mv	a1,t0
    30e2:	8822                	mv	a6,s0
    30e4:	82ce                	mv	t0,s3
    30e6:	844a                	mv	s0,s2
  CS(1, 3);
    30e8:	00e4dc63          	bge	s1,a4,3100 <resort_by_prior+0xda>
    30ec:	89a6                	mv	s3,s1
    30ee:	8976                	mv	s2,t4
    30f0:	01d7a623          	sw	t4,12(a5)
    30f4:	01e7a223          	sw	t5,4(a5)
    30f8:	84ba                	mv	s1,a4
    30fa:	8efa                	mv	t4,t5
    30fc:	874e                	mv	a4,s3
    30fe:	8f4a                	mv	t5,s2
  CS(4, 6);
    3100:	00a6dc63          	bge	a3,a0,3118 <resort_by_prior+0xf2>
    3104:	89aa                	mv	s3,a0
    3106:	8946                	mv	s2,a7
    3108:	0117a823          	sw	a7,16(a5)
    310c:	0067ac23          	sw	t1,24(a5)
    3110:	8536                	mv	a0,a3
    3112:	889a                	mv	a7,t1
    3114:	86ce                	mv	a3,s3
    3116:	834a                	mv	t1,s2
  CS(5, 7);
    3118:	01f65c63          	bge	a2,t6,3130 <resort_by_prior+0x10a>
    311c:	89b2                	mv	s3,a2
    311e:	8972                	mv	s2,t3
    3120:	01c7ae23          	sw	t3,28(a5)
    3124:	0077aa23          	sw	t2,20(a5)
    3128:	867e                	mv	a2,t6
    312a:	8e1e                	mv	t3,t2
    312c:	8fce                	mv	t6,s3
    312e:	83ca                	mv	t2,s2
  // Layer 3
  CS(1, 2);
    3130:	00b4dc63          	bge	s1,a1,3148 <resort_by_prior+0x122>
    3134:	89a6                	mv	s3,s1
    3136:	8976                	mv	s2,t4
    3138:	01d7a423          	sw	t4,8(a5)
    313c:	0107a223          	sw	a6,4(a5)
    3140:	84ae                	mv	s1,a1
    3142:	8ec2                	mv	t4,a6
    3144:	85ce                	mv	a1,s3
    3146:	884a                	mv	a6,s2
  CS(5, 6);
    3148:	00a65c63          	bge	a2,a0,3160 <resort_by_prior+0x13a>
    314c:	89b2                	mv	s3,a2
    314e:	8972                	mv	s2,t3
    3150:	01c7ac23          	sw	t3,24(a5)
    3154:	0117aa23          	sw	a7,20(a5)
    3158:	862a                	mv	a2,a0
    315a:	8e46                	mv	t3,a7
    315c:	854e                	mv	a0,s3
    315e:	88ca                	mv	a7,s2
  CS(0, 4);
    3160:	00d2d763          	bge	t0,a3,316e <resort_by_prior+0x148>
    3164:	0067a023          	sw	t1,0(a5)
    3168:	cb80                	sw	s0,16(a5)
    316a:	8696                	mv	a3,t0
    316c:	8322                	mv	t1,s0
  CS(3, 7);
    316e:	01f75863          	bge	a4,t6,317e <resort_by_prior+0x158>
    3172:	01e7ae23          	sw	t5,28(a5)
    3176:	0077a623          	sw	t2,12(a5)
    317a:	877e                	mv	a4,t6
    317c:	8f1e                	mv	t5,t2
  // Layer 4
  CS(1, 5);
    317e:	00c4dc63          	bge	s1,a2,3196 <resort_by_prior+0x170>
    3182:	82a6                	mv	t0,s1
    3184:	8ff6                	mv	t6,t4
    3186:	01d7aa23          	sw	t4,20(a5)
    318a:	01c7a223          	sw	t3,4(a5)
    318e:	84b2                	mv	s1,a2
    3190:	8ef2                	mv	t4,t3
    3192:	8616                	mv	a2,t0
    3194:	8e7e                	mv	t3,t6
  CS(2, 6);
    3196:	00a5dc63          	bge	a1,a0,31ae <resort_by_prior+0x188>
    319a:	82aa                	mv	t0,a0
    319c:	8fc6                	mv	t6,a7
    319e:	0117a423          	sw	a7,8(a5)
    31a2:	0107ac23          	sw	a6,24(a5)
    31a6:	852e                	mv	a0,a1
    31a8:	88c2                	mv	a7,a6
    31aa:	8596                	mv	a1,t0
    31ac:	887e                	mv	a6,t6
  // Layer 5
  CS(1, 4);
    31ae:	00d4d863          	bge	s1,a3,31be <resort_by_prior+0x198>
    31b2:	0067a223          	sw	t1,4(a5)
    31b6:	01d7a823          	sw	t4,16(a5)
    31ba:	86a6                	mv	a3,s1
    31bc:	8376                	mv	t1,t4
  CS(3, 6);
    31be:	00a75863          	bge	a4,a0,31ce <resort_by_prior+0x1a8>
    31c2:	01e7ac23          	sw	t5,24(a5)
    31c6:	0117a623          	sw	a7,12(a5)
    31ca:	872a                	mv	a4,a0
    31cc:	8f46                	mv	t5,a7
  // Layer 6
  CS(2, 4);
    31ce:	00d5d863          	bge	a1,a3,31de <resort_by_prior+0x1b8>
    31d2:	0067a423          	sw	t1,8(a5)
    31d6:	0107a823          	sw	a6,16(a5)
    31da:	86ae                	mv	a3,a1
    31dc:	8342                	mv	t1,a6
  CS(3, 5);
    31de:	00c75863          	bge	a4,a2,31ee <resort_by_prior+0x1c8>
    31e2:	01e7aa23          	sw	t5,20(a5)
    31e6:	01c7a623          	sw	t3,12(a5)
    31ea:	8732                	mv	a4,a2
    31ec:	8f72                	mv	t5,t3
  // Layer 7
  CS(3, 4);
    31ee:	00d75663          	bge	a4,a3,31fa <resort_by_prior+0x1d4>
    31f2:	0067a623          	sw	t1,12(a5)
    31f6:	01e7a823          	sw	t5,16(a5)
}
    31fa:	4432                	lw	s0,12(sp)
    31fc:	44a2                	lw	s1,8(sp)
    31fe:	4912                	lw	s2,4(sp)
    3200:	4982                	lw	s3,0(sp)
    3202:	0141                	addi	sp,sp,16
    3204:	8082                	ret

00003206 <reg_irq_handler>:
  *PLIC_IRQ_ACTV |= actv_mask;
    3206:	200008b7          	lui	a7,0x20000
    320a:	0008a803          	lw	a6,0(a7) # 20000000 <_stack_top+0xfff0000>
  plic_irq_handlers[arr_idx] = _plic_irq_handler;
    320e:	10006737          	lui	a4,0x10006
  plic_irq_priorities[arr_idx] = priority;
    3212:	100007b7          	lui	a5,0x10000
  plic_irq_handlers[arr_idx] = _plic_irq_handler;
    3216:	068a                	slli	a3,a3,0x2
    3218:	02470713          	addi	a4,a4,36 # 10006024 <plic_irq_handlers>
  plic_irq_priorities[arr_idx] = priority;
    321c:	00078793          	mv	a5,a5
  plic_irq_handlers[arr_idx] = _plic_irq_handler;
    3220:	9736                	add	a4,a4,a3
  plic_irq_priorities[arr_idx] = priority;
    3222:	97b6                	add	a5,a5,a3
  plic_irq_handlers[arr_idx] = _plic_irq_handler;
    3224:	c308                	sw	a0,0(a4)
  plic_irq_priorities[arr_idx] = priority;
    3226:	d38c                	sw	a1,32(a5)
  *PLIC_IRQ_ACTV |= actv_mask;
    3228:	00c86833          	or	a6,a6,a2
    322c:	0108a023          	sw	a6,0(a7)
  resort_by_prior();
    3230:	bbdd                	j	3026 <resort_by_prior>

00003232 <reg_timer_irq>:

void reg_timer_irq(void (*_timer_irq_handler)(void)) {
  timer_irq_handler = _timer_irq_handler;
    3232:	84a1a623          	sw	a0,-1972(gp) # 100005c0 <timer_irq_handler>
}
    3236:	8082                	ret
    3238:	0001                	nop

0000323a <init_ring_buffer>:
#include "../include/ring_buff.h"

void init_ring_buffer(ring_buffer_t *rb) {
  // No malloc needed! The memory is already allocated as part of the struct.
  rb->head = 0;
    323a:	10050023          	sb	zero,256(a0)
  rb->tail = 0;
    323e:	100500a3          	sb	zero,257(a0)
}
    3242:	8082                	ret

00003244 <reset_ring_buffer>:

void reset_ring_buffer(ring_buffer_t *rb) {
    3244:	10050023          	sb	zero,256(a0)
    3248:	100500a3          	sb	zero,257(a0)
    324c:	8082                	ret

0000324e <insert_rb>:
}

bool insert_rb(ring_buffer_t *rb, char c) {
  // Calculate what the next head position will be.
  // uint8_t naturally wraps from 255 back to 0.
  uint8_t next_head = (uint8_t)(rb->head + 1);
    324e:	10054703          	lbu	a4,256(a0)

  // If the next head hits the tail, the buffer is full.
  // Note: This design sacrifices 1 byte of capacity, holding a max of 255
  // items.
  if (next_head == rb->tail) {
    3252:	10154683          	lbu	a3,257(a0)
  uint8_t next_head = (uint8_t)(rb->head + 1);
    3256:	00170793          	addi	a5,a4,1
    325a:	0ff7f793          	zext.b	a5,a5
  if (next_head == rb->tail) {
    325e:	00f68963          	beq	a3,a5,3270 <insert_rb+0x22>
    return false;
  }

  rb->buffer[rb->head] = c;
    3262:	972a                	add	a4,a4,a0
    3264:	00b70023          	sb	a1,0(a4)
  rb->head = next_head;
    3268:	10f50023          	sb	a5,256(a0)

  return true;
    326c:	4505                	li	a0,1
    326e:	8082                	ret
    return false;
    3270:	4501                	li	a0,0
}
    3272:	8082                	ret

00003274 <pop_rb>:

bool pop_rb(ring_buffer_t *rb, char *c) {
  // If head and tail are at the same position, the buffer is empty.
  if (rb->head == rb->tail) {
    3274:	10154703          	lbu	a4,257(a0)
    3278:	10054683          	lbu	a3,256(a0)
bool pop_rb(ring_buffer_t *rb, char *c) {
    327c:	87aa                	mv	a5,a0
  if (rb->head == rb->tail) {
    327e:	00e68e63          	beq	a3,a4,329a <pop_rb+0x26>
    return false;
  }

  *c = rb->buffer[rb->tail];
    3282:	972a                	add	a4,a4,a0
    3284:	00074703          	lbu	a4,0(a4)
  rb->tail = (uint8_t)(rb->tail + 1); // Naturally wraps back to 0

  return true;
    3288:	4505                	li	a0,1
  *c = rb->buffer[rb->tail];
    328a:	00e58023          	sb	a4,0(a1)
  rb->tail = (uint8_t)(rb->tail + 1); // Naturally wraps back to 0
    328e:	1017c703          	lbu	a4,257(a5) # 10000101 <__malloc_av_+0xc1>
    3292:	972a                	add	a4,a4,a0
    3294:	10e780a3          	sb	a4,257(a5)
  return true;
    3298:	8082                	ret
    return false;
    329a:	4501                	li	a0,0
}
    329c:	8082                	ret

0000329e <init_timers>:
#include "../include/timer.h"
#include <stdint.h>

void init_timers() {
    329e:	1141                	addi	sp,sp,-16
    32a0:	c606                	sw	ra,12(sp)

  *TIMER_COMP_PART1 = 0xFFFFFFFF;
    32a2:	20001737          	lui	a4,0x20001
    32a6:	56fd                	li	a3,-1
    32a8:	c714                	sw	a3,8(a4)
  *TIMER_COMP_PART2 = 0xFFFFFFFF;

  reg_timer_irq(master_timer_isr);
    32aa:	650d                	lui	a0,0x3
  *TIMER_COMP_PART2 = 0xFFFFFFFF;
    32ac:	c754                	sw	a3,12(a4)
  reg_timer_irq(master_timer_isr);
    32ae:	4ea50513          	addi	a0,a0,1258 # 34ea <master_timer_isr>
    32b2:	3741                	jal	3232 <reg_timer_irq>

  set_csr(mie, MIE_MTIE);
    32b4:	08000793          	li	a5,128
    32b8:	3047a7f3          	csrrs	a5,mie,a5
}
    32bc:	40b2                	lw	ra,12(sp)
    32be:	0141                	addi	sp,sp,16
    32c0:	8082                	ret

000032c2 <read_time>:

uint64_t read_time() {
  uint32_t lo = *TIMER_CLK_PART1;
    32c2:	200017b7          	lui	a5,0x20001
    32c6:	4388                	lw	a0,0(a5)

  uint32_t hi = *TIMER_CLK_PART2;

  return (((uint64_t)hi) << 32) | lo;
}
    32c8:	43cc                	lw	a1,4(a5)
    32ca:	8082                	ret

000032cc <set_compare>:

void set_compare(uint64_t comp) {
  *TIMER_COMP_PART1 = 0xFFFFFFFF;
    32cc:	200017b7          	lui	a5,0x20001
    32d0:	56fd                	li	a3,-1
    32d2:	c794                	sw	a3,8(a5)

  *TIMER_COMP_PART2 = (uint32_t)(comp >> 32);
    32d4:	c7cc                	sw	a1,12(a5)

  *TIMER_COMP_PART1 = (uint32_t)comp;
    32d6:	c788                	sw	a0,8(a5)
}
    32d8:	8082                	ret

000032da <swap_in_heap>:

void swap_in_heap(int a_i, int b_i) {
  irq_timer_t *temp = timer_heap[a_i];
    32da:	100067b7          	lui	a5,0x10006
    32de:	04878793          	addi	a5,a5,72 # 10006048 <timer_heap>
  timer_heap[a_i] = timer_heap[b_i];
    32e2:	058a                	slli	a1,a1,0x2
    32e4:	95be                	add	a1,a1,a5
  irq_timer_t *temp = timer_heap[a_i];
    32e6:	050a                	slli	a0,a0,0x2
  timer_heap[a_i] = timer_heap[b_i];
    32e8:	4194                	lw	a3,0(a1)
  irq_timer_t *temp = timer_heap[a_i];
    32ea:	97aa                	add	a5,a5,a0
    32ec:	4398                	lw	a4,0(a5)
  timer_heap[a_i] = timer_heap[b_i];
    32ee:	c394                	sw	a3,0(a5)
  timer_heap[b_i] = temp;
    32f0:	c198                	sw	a4,0(a1)
}
    32f2:	8082                	ret

000032f4 <min_heapify>:

// first call should be, num_timers, 0
void min_heapify(int sz, int i) {
  int smallest = i;
  int left = 2 * i + 1;
    32f4:	00159793          	slli	a5,a1,0x1
  int right = 2 * i + 2;

  if (left < sz &&
      timer_heap[left]->expires_at < timer_heap[smallest]->expires_at) {
    32f8:	10006837          	lui	a6,0x10006
  int left = 2 * i + 1;
    32fc:	00178693          	addi	a3,a5,1
      timer_heap[left]->expires_at < timer_heap[smallest]->expires_at) {
    3300:	04880813          	addi	a6,a6,72 # 10006048 <timer_heap>
  int right = 2 * i + 2;
    3304:	0789                	addi	a5,a5,2
  if (left < sz &&
    3306:	06a6de63          	bge	a3,a0,3382 <min_heapify+0x8e>
      timer_heap[left]->expires_at < timer_heap[smallest]->expires_at) {
    330a:	00269713          	slli	a4,a3,0x2
    330e:	00259613          	slli	a2,a1,0x2
    3312:	9742                	add	a4,a4,a6
    3314:	00c80333          	add	t1,a6,a2
    3318:	00072883          	lw	a7,0(a4) # 20001000 <_stack_top+0xfff1000>
    331c:	00032e03          	lw	t3,0(t1)
    3320:	0048a703          	lw	a4,4(a7)
  if (left < sz &&
    3324:	004e2303          	lw	t1,4(t3)
      timer_heap[left]->expires_at < timer_heap[smallest]->expires_at) {
    3328:	0008a883          	lw	a7,0(a7)
  if (left < sz &&
    332c:	00676863          	bltu	a4,t1,333c <min_heapify+0x48>
    3330:	04e31963          	bne	t1,a4,3382 <min_heapify+0x8e>
    3334:	000e2303          	lw	t1,0(t3)
    3338:	0468f563          	bgeu	a7,t1,3382 <min_heapify+0x8e>
    smallest = left;
  }

  if (right < sz &&
    333c:	00a7dd63          	bge	a5,a0,3356 <min_heapify+0x62>
      timer_heap[right]->expires_at < timer_heap[smallest]->expires_at) {
    3340:	00279313          	slli	t1,a5,0x2
    3344:	9342                	add	t1,t1,a6
    3346:	00032e03          	lw	t3,0(t1)
  if (right < sz &&
    334a:	004e2303          	lw	t1,4(t3)
    334e:	00e36563          	bltu	t1,a4,3358 <min_heapify+0x64>
    3352:	06e30563          	beq	t1,a4,33bc <min_heapify+0xc8>
    3356:	87b6                	mv	a5,a3
    smallest = right;
  }

  if (smallest != i) {
    3358:	06b78163          	beq	a5,a1,33ba <min_heapify+0xc6>
  timer_heap[a_i] = timer_heap[b_i];
    335c:	00279713          	slli	a4,a5,0x2
    3360:	9742                	add	a4,a4,a6
  irq_timer_t *temp = timer_heap[a_i];
    3362:	00c806b3          	add	a3,a6,a2
  timer_heap[a_i] = timer_heap[b_i];
    3366:	00072883          	lw	a7,0(a4)
  irq_timer_t *temp = timer_heap[a_i];
    336a:	4290                	lw	a2,0(a3)
    swap_in_heap(i, smallest);
    min_heapify(sz, smallest);
    336c:	85be                	mv	a1,a5
  timer_heap[a_i] = timer_heap[b_i];
    336e:	0116a023          	sw	a7,0(a3)
  int left = 2 * i + 1;
    3372:	00159793          	slli	a5,a1,0x1
    3376:	00178693          	addi	a3,a5,1
  timer_heap[b_i] = temp;
    337a:	c310                	sw	a2,0(a4)
  int right = 2 * i + 2;
    337c:	0789                	addi	a5,a5,2
  if (left < sz &&
    337e:	f8a6c6e3          	blt	a3,a0,330a <min_heapify+0x16>
  if (right < sz &&
    3382:	00a7c363          	blt	a5,a0,3388 <min_heapify+0x94>
    3386:	8082                	ret
      timer_heap[right]->expires_at < timer_heap[smallest]->expires_at) {
    3388:	00259613          	slli	a2,a1,0x2
    338c:	00279713          	slli	a4,a5,0x2
    3390:	00c806b3          	add	a3,a6,a2
    3394:	9742                	add	a4,a4,a6
    3396:	0006a303          	lw	t1,0(a3)
    339a:	00072883          	lw	a7,0(a4)
  if (right < sz &&
    339e:	00432683          	lw	a3,4(t1)
    33a2:	0048a703          	lw	a4,4(a7)
    33a6:	fad769e3          	bltu	a4,a3,3358 <min_heapify+0x64>
    33aa:	00e69863          	bne	a3,a4,33ba <min_heapify+0xc6>
    33ae:	00032683          	lw	a3,0(t1)
    33b2:	0008a703          	lw	a4,0(a7)
    33b6:	fad761e3          	bltu	a4,a3,3358 <min_heapify+0x64>
  }
}
    33ba:	8082                	ret
  if (right < sz &&
    33bc:	000e2703          	lw	a4,0(t3)
    33c0:	f9176ce3          	bltu	a4,a7,3358 <min_heapify+0x64>
    33c4:	87b6                	mv	a5,a3
    33c6:	bf49                	j	3358 <min_heapify+0x64>

000033c8 <sift_up>:

void sift_up(int i) {
  int parent = (i - 1) / 2;
  while (i > 0 && timer_heap[i]->expires_at < timer_heap[parent]->expires_at) {
    33c8:	06a05163          	blez	a0,342a <sift_up+0x62>
    33cc:	10006637          	lui	a2,0x10006
    33d0:	04860613          	addi	a2,a2,72 # 10006048 <timer_heap>
    33d4:	00251793          	slli	a5,a0,0x2
    33d8:	97b2                	add	a5,a5,a2
    33da:	0007a303          	lw	t1,0(a5)
  int parent = (i - 1) / 2;
    33de:	fff50713          	addi	a4,a0,-1
    33e2:	8705                	srai	a4,a4,0x1
  while (i > 0 && timer_heap[i]->expires_at < timer_heap[parent]->expires_at) {
    33e4:	00032e83          	lw	t4,0(t1)
    33e8:	00432e03          	lw	t3,4(t1)
    33ec:	a809                	j	33fe <sift_up+0x36>
  timer_heap[a_i] = timer_heap[b_i];
    33ee:	c10c                	sw	a1,0(a0)
  timer_heap[b_i] = temp;
    33f0:	0067a023          	sw	t1,0(a5)
    swap_in_heap(i, parent);

    // Move up the tree
    i = parent;
    parent = (i - 1) / 2;
    33f4:	96c2                	add	a3,a3,a6
  while (i > 0 && timer_heap[i]->expires_at < timer_heap[parent]->expires_at) {
    33f6:	853a                	mv	a0,a4
    33f8:	cb0d                	beqz	a4,342a <sift_up+0x62>
    33fa:	4016d713          	srai	a4,a3,0x1
    33fe:	00271793          	slli	a5,a4,0x2
    3402:	00f606b3          	add	a3,a2,a5
    3406:	428c                	lw	a1,0(a3)
  timer_heap[a_i] = timer_heap[b_i];
    3408:	050a                	slli	a0,a0,0x2
    parent = (i - 1) / 2;
    340a:	fff70813          	addi	a6,a4,-1
  while (i > 0 && timer_heap[i]->expires_at < timer_heap[parent]->expires_at) {
    340e:	0045a883          	lw	a7,4(a1)
  timer_heap[b_i] = temp;
    3412:	87b6                	mv	a5,a3
  timer_heap[a_i] = timer_heap[b_i];
    3414:	9532                	add	a0,a0,a2
    parent = (i - 1) / 2;
    3416:	01f85693          	srli	a3,a6,0x1f
  while (i > 0 && timer_heap[i]->expires_at < timer_heap[parent]->expires_at) {
    341a:	fd1e6ae3          	bltu	t3,a7,33ee <sift_up+0x26>
    341e:	01c89663          	bne	a7,t3,342a <sift_up+0x62>
    3422:	0005a883          	lw	a7,0(a1)
    3426:	fd1ee4e3          	bltu	t4,a7,33ee <sift_up+0x26>
  }
}
    342a:	8082                	ret

0000342c <_deactivate_timer.part.0>:
  // 1. Mark as inactive so the pool slot can be reused
  timer->active = false;

  // 2. Find the timer in the heap (O(N) search, but MAX_TIMERS is small)
  int heap_idx = -1;
  for (int i = 0; i < num_timers; i++) {
    342c:	8501a683          	lw	a3,-1968(gp) # 100005c4 <num_timers>
  timer->active = false;
    3430:	00050a23          	sb	zero,20(a0)
  for (int i = 0; i < num_timers; i++) {
    3434:	06d05263          	blez	a3,3498 <_deactivate_timer.part.0+0x6c>
    3438:	10006637          	lui	a2,0x10006
    343c:	04860613          	addi	a2,a2,72 # 10006048 <timer_heap>
    3440:	87b2                	mv	a5,a2
    3442:	4581                	li	a1,0
    3444:	a021                	j	344c <_deactivate_timer.part.0+0x20>
    3446:	0585                	addi	a1,a1,1
    3448:	04d58863          	beq	a1,a3,3498 <_deactivate_timer.part.0+0x6c>
    if (timer_heap[i] == timer) {
    344c:	4398                	lw	a4,0(a5)
  for (int i = 0; i < num_timers; i++) {
    344e:	0791                	addi	a5,a5,4
    if (timer_heap[i] == timer) {
    3450:	fee51be3          	bne	a0,a4,3446 <_deactivate_timer.part.0+0x1a>
  if (heap_idx == -1) {
    return false; // Timer was active but not in heap (state error)
  }

  // 3. Replace the removed timer with the last timer in the heap
  timer_heap[heap_idx] = timer_heap[num_timers - 1];
    3454:	fff68513          	addi	a0,a3,-1
    3458:	00251793          	slli	a5,a0,0x2
    345c:	97b2                	add	a5,a5,a2
    345e:	4398                	lw	a4,0(a5)
bool _deactivate_timer(irq_timer_t *timer) {
    3460:	1141                	addi	sp,sp,-16
  timer_heap[heap_idx] = timer_heap[num_timers - 1];
    3462:	00259793          	slli	a5,a1,0x2
bool _deactivate_timer(irq_timer_t *timer) {
    3466:	c606                	sw	ra,12(sp)
  timer_heap[heap_idx] = timer_heap[num_timers - 1];
    3468:	97b2                	add	a5,a5,a2
  num_timers--;
    346a:	84a1a823          	sw	a0,-1968(gp) # 100005c4 <num_timers>
  timer_heap[heap_idx] = timer_heap[num_timers - 1];
    346e:	c398                	sw	a4,0(a5)

  // 4. Restore the heap property
  if (heap_idx < num_timers) {
    3470:	02a5d663          	bge	a1,a0,349c <_deactivate_timer.part.0+0x70>
    int parent = (heap_idx - 1) / 2;

    // If the new node is smaller than its parent, it needs to bubble up
    if (heap_idx > 0 &&
    3474:	c5ad                	beqz	a1,34de <_deactivate_timer.part.0+0xb2>
    int parent = (heap_idx - 1) / 2;
    3476:	fff58793          	addi	a5,a1,-1
    347a:	8785                	srai	a5,a5,0x1
        timer_heap[heap_idx]->expires_at < timer_heap[parent]->expires_at) {
    347c:	078a                	slli	a5,a5,0x2
    347e:	963e                	add	a2,a2,a5
    3480:	4210                	lw	a2,0(a2)
    if (heap_idx > 0 &&
    3482:	435c                	lw	a5,4(a4)
    3484:	4254                	lw	a3,4(a2)
    3486:	04d7e963          	bltu	a5,a3,34d8 <_deactivate_timer.part.0+0xac>
    348a:	04f68363          	beq	a3,a5,34d0 <_deactivate_timer.part.0+0xa4>
      sift_up(heap_idx);
    }
    // Otherwise, it might need to bubble down
    else {
      min_heapify(num_timers, heap_idx);
    348e:	359d                	jal	32f4 <min_heapify>
      set_compare(0xFFFFFFFFFFFFFFFFULL);
    }
  }

  return true;
}
    3490:	40b2                	lw	ra,12(sp)
  return true;
    3492:	4505                	li	a0,1
}
    3494:	0141                	addi	sp,sp,16
    3496:	8082                	ret
    return false;
    3498:	4501                	li	a0,0
}
    349a:	8082                	ret
  if (heap_idx == 0 || num_timers == 0) {
    349c:	ed99                	bnez	a1,34ba <_deactivate_timer.part.0+0x8e>
    if (num_timers > 0) {
    349e:	cd19                	beqz	a0,34bc <_deactivate_timer.part.0+0x90>
      set_compare(timer_heap[0]->expires_at);
    34a0:	4218                	lw	a4,0(a2)
  *TIMER_COMP_PART1 = 0xFFFFFFFF;
    34a2:	200017b7          	lui	a5,0x20001
    34a6:	55fd                	li	a1,-1
      set_compare(timer_heap[0]->expires_at);
    34a8:	4350                	lw	a2,4(a4)
    34aa:	4314                	lw	a3,0(a4)
  *TIMER_COMP_PART1 = 0xFFFFFFFF;
    34ac:	c78c                	sw	a1,8(a5)
  *TIMER_COMP_PART2 = (uint32_t)(comp >> 32);
    34ae:	c7d0                	sw	a2,12(a5)
  *TIMER_COMP_PART1 = (uint32_t)comp;
    34b0:	c794                	sw	a3,8(a5)
}
    34b2:	40b2                	lw	ra,12(sp)
  return true;
    34b4:	4505                	li	a0,1
}
    34b6:	0141                	addi	sp,sp,16
    34b8:	8082                	ret
  if (heap_idx == 0 || num_timers == 0) {
    34ba:	fd65                	bnez	a0,34b2 <_deactivate_timer.part.0+0x86>
  *TIMER_COMP_PART1 = 0xFFFFFFFF;
    34bc:	200017b7          	lui	a5,0x20001
    34c0:	577d                	li	a4,-1
    34c2:	c798                	sw	a4,8(a5)
}
    34c4:	40b2                	lw	ra,12(sp)
  *TIMER_COMP_PART2 = (uint32_t)(comp >> 32);
    34c6:	c7d8                	sw	a4,12(a5)
  *TIMER_COMP_PART1 = (uint32_t)comp;
    34c8:	c798                	sw	a4,8(a5)
  return true;
    34ca:	4505                	li	a0,1
}
    34cc:	0141                	addi	sp,sp,16
    34ce:	8082                	ret
    if (heap_idx > 0 &&
    34d0:	4214                	lw	a3,0(a2)
    34d2:	431c                	lw	a5,0(a4)
    34d4:	fad7fde3          	bgeu	a5,a3,348e <_deactivate_timer.part.0+0x62>
      sift_up(heap_idx);
    34d8:	852e                	mv	a0,a1
    34da:	35fd                	jal	33c8 <sift_up>
  if (heap_idx == 0 || num_timers == 0) {
    34dc:	bfd9                	j	34b2 <_deactivate_timer.part.0+0x86>
      min_heapify(num_timers, heap_idx);
    34de:	3d19                	jal	32f4 <min_heapify>
  if (heap_idx == 0 || num_timers == 0) {
    34e0:	100067b7          	lui	a5,0x10006
    34e4:	04878613          	addi	a2,a5,72 # 10006048 <timer_heap>
    34e8:	bf65                	j	34a0 <_deactivate_timer.part.0+0x74>

000034ea <master_timer_isr>:

void master_timer_isr() {
    34ea:	1101                	addi	sp,sp,-32
    34ec:	c452                	sw	s4,8(sp)
  // Loop to handle cases where multiple timers expire at the same time,
  // or if a callback execution delays us past the next timer's expiration.
  while (num_timers > 0 && timer_heap[0]->expires_at <= read_time()) {
    34ee:	8501a783          	lw	a5,-1968(gp) # 100005c4 <num_timers>
void master_timer_isr() {
    34f2:	ce06                	sw	ra,28(sp)
  while (num_timers > 0 && timer_heap[0]->expires_at <= read_time()) {
    34f4:	06f05063          	blez	a5,3554 <master_timer_isr+0x6a>
    34f8:	ca26                	sw	s1,20(sp)
    34fa:	c84a                	sw	s2,16(sp)
    34fc:	100064b7          	lui	s1,0x10006
    3500:	20001937          	lui	s2,0x20001
    3504:	c64e                	sw	s3,12(sp)
    3506:	cc22                	sw	s0,24(sp)
    3508:	c256                	sw	s5,4(sp)
    350a:	04848493          	addi	s1,s1,72 # 10006048 <timer_heap>
    350e:	0911                	addi	s2,s2,4 # 20001004 <_stack_top+0xfff1004>
    3510:	200019b7          	lui	s3,0x20001
    3514:	4080                	lw	s0,0(s1)
  uint32_t lo = *TIMER_CLK_PART1;
    3516:	0009a683          	lw	a3,0(s3) # 20001000 <_stack_top+0xfff1000>
  uint32_t hi = *TIMER_CLK_PART2;
    351a:	00092783          	lw	a5,0(s2)
  while (num_timers > 0 && timer_heap[0]->expires_at <= read_time()) {
    351e:	4058                	lw	a4,4(s0)
    3520:	06e7e263          	bltu	a5,a4,3584 <master_timer_isr+0x9a>
    3524:	04f70d63          	beq	a4,a5,357e <master_timer_isr+0x94>

    // 1. Get the timer at the top of the heap
    irq_timer_t *top_timer = timer_heap[0];

    // 2. Run the callback function
    if (top_timer->callback_function != NULL) {
    3528:	481c                	lw	a5,16(s0)
    352a:	c391                	beqz	a5,352e <master_timer_isr+0x44>
      // Cast the void* to a function pointer and execute it
      void (*callback)(void) = (void (*)(void))top_timer->callback_function;
      callback();
    352c:	9782                	jalr	a5
    }

    // 3. Handle periodic vs absolute
    if (top_timer->period > 0) {
    352e:	441c                	lw	a5,8(s0)
    3530:	4454                	lw	a3,12(s0)
    3532:	00d7e733          	or	a4,a5,a3
    3536:	e31d                	bnez	a4,355c <master_timer_isr+0x72>
  if (timer == NULL || !timer->active) {
    3538:	01444783          	lbu	a5,20(s0)
    353c:	c399                	beqz	a5,3542 <master_timer_isr+0x58>
  timer->active = false;
    353e:	8522                	mv	a0,s0
    3540:	35f5                	jal	342c <_deactivate_timer.part.0>
  while (num_timers > 0 && timer_heap[0]->expires_at <= read_time()) {
    3542:	8501aa83          	lw	s5,-1968(gp) # 100005c4 <num_timers>
    3546:	fd5047e3          	bgtz	s5,3514 <master_timer_isr+0x2a>
    354a:	4462                	lw	s0,24(sp)
    354c:	44d2                	lw	s1,20(sp)
    354e:	4942                	lw	s2,16(sp)
    3550:	49b2                	lw	s3,12(sp)
    3552:	4a92                	lw	s5,4(sp)
  }

  if (num_timers > 0) {
    set_compare(timer_heap[0]->expires_at);
  }
}
    3554:	40f2                	lw	ra,28(sp)
    3556:	4a22                	lw	s4,8(sp)
    3558:	6105                	addi	sp,sp,32
    355a:	8082                	ret
      top_timer->expires_at += top_timer->period;
    355c:	4018                	lw	a4,0(s0)
    355e:	4050                	lw	a2,4(s0)
      min_heapify(num_timers, 0);
    3560:	8501aa83          	lw	s5,-1968(gp) # 100005c4 <num_timers>
      top_timer->expires_at += top_timer->period;
    3564:	97ba                	add	a5,a5,a4
    3566:	00e7b733          	sltu	a4,a5,a4
    356a:	96b2                	add	a3,a3,a2
    356c:	9736                	add	a4,a4,a3
    356e:	c01c                	sw	a5,0(s0)
    3570:	c058                	sw	a4,4(s0)
      min_heapify(num_timers, 0);
    3572:	8556                	mv	a0,s5
    3574:	4581                	li	a1,0
    3576:	3bbd                	jal	32f4 <min_heapify>
  while (num_timers > 0 && timer_heap[0]->expires_at <= read_time()) {
    3578:	f9504ee3          	bgtz	s5,3514 <master_timer_isr+0x2a>
    357c:	b7f9                	j	354a <master_timer_isr+0x60>
    357e:	401c                	lw	a5,0(s0)
    3580:	faf6f4e3          	bgeu	a3,a5,3528 <master_timer_isr+0x3e>
    set_compare(timer_heap[0]->expires_at);
    3584:	4098                	lw	a4,0(s1)
  *TIMER_COMP_PART1 = 0xFFFFFFFF;
    3586:	200017b7          	lui	a5,0x20001
    358a:	55fd                	li	a1,-1
    set_compare(timer_heap[0]->expires_at);
    358c:	4350                	lw	a2,4(a4)
    358e:	4314                	lw	a3,0(a4)
  *TIMER_COMP_PART1 = 0xFFFFFFFF;
    3590:	c78c                	sw	a1,8(a5)
  *TIMER_COMP_PART2 = (uint32_t)(comp >> 32);
    3592:	c7d0                	sw	a2,12(a5)
  *TIMER_COMP_PART1 = (uint32_t)comp;
    3594:	c794                	sw	a3,8(a5)
    3596:	bf55                	j	354a <master_timer_isr+0x60>

00003598 <register_isr_periodic>:
  if (num_timers == MAX_TIMERS) {
    3598:	8501a883          	lw	a7,-1968(gp) # 100005c4 <num_timers>
    359c:	04000793          	li	a5,64
    35a0:	0af88b63          	beq	a7,a5,3656 <register_isr_periodic+0xbe>
    if (timer_pool[i].active == false) {
    35a4:	10006837          	lui	a6,0x10006
    35a8:	04880813          	addi	a6,a6,72 # 10006048 <timer_heap>
    35ac:	11484783          	lbu	a5,276(a6)
irq_timer_handler register_isr_periodic(uint64_t period, void *cb) {
    35b0:	1101                	addi	sp,sp,-32
    35b2:	ce06                	sw	ra,28(sp)
    if (timer_pool[i].active == false) {
    35b4:	c3dd                	beqz	a5,365a <register_isr_periodic+0xc2>
    35b6:	12c80793          	addi	a5,a6,300
  int i = 0;
    35ba:	4701                	li	a4,0
    if (timer_pool[i].active == false) {
    35bc:	0007c683          	lbu	a3,0(a5) # 20001000 <_stack_top+0xfff1000>
    35c0:	07e1                	addi	a5,a5,24
      i++;
    35c2:	0705                	addi	a4,a4,1
    if (timer_pool[i].active == false) {
    35c4:	fee5                	bnez	a3,35bc <register_isr_periodic+0x24>
  timer_heap[num_timers - 1] = &timer_pool[i];
    35c6:	00171793          	slli	a5,a4,0x1
    35ca:	00e78333          	add	t1,a5,a4
    35ce:	030e                	slli	t1,t1,0x3
    35d0:	10080693          	addi	a3,a6,256
    35d4:	969a                	add	a3,a3,t1
  timer_pool[i].expires_at = read_time() + period;
    35d6:	97ba                	add	a5,a5,a4
  uint32_t lo = *TIMER_CLK_PART1;
    35d8:	20001737          	lui	a4,0x20001
    35dc:	832a                	mv	t1,a0
  uint32_t hi = *TIMER_CLK_PART2;
    35de:	00470513          	addi	a0,a4,4 # 20001004 <_stack_top+0xfff1004>
  uint32_t lo = *TIMER_CLK_PART1;
    35e2:	4318                	lw	a4,0(a4)
  uint32_t hi = *TIMER_CLK_PART2;
    35e4:	4108                	lw	a0,0(a0)
  timer_pool[i].active = true;
    35e6:	4285                	li	t0,1
  timer_pool[i].expires_at = read_time() + period;
    35e8:	00670f33          	add	t5,a4,t1
    35ec:	952e                	add	a0,a0,a1
    35ee:	00ef3733          	sltu	a4,t5,a4
  timer_heap[num_timers - 1] = &timer_pool[i];
    35f2:	00289e13          	slli	t3,a7,0x2
  timer_pool[i].expires_at = read_time() + period;
    35f6:	078e                	slli	a5,a5,0x3
    35f8:	97c2                	add	a5,a5,a6
    35fa:	972a                	add	a4,a4,a0
  timer_heap[num_timers - 1] = &timer_pool[i];
    35fc:	9e42                	add	t3,t3,a6
  num_timers++;
    35fe:	00588fb3          	add	t6,a7,t0
  sift_up(num_timers - 1);
    3602:	8546                	mv	a0,a7
  timer_pool[i].expires_at = read_time() + period;
    3604:	10e7a223          	sw	a4,260(a5)
    3608:	11e7a023          	sw	t5,256(a5)
  timer_pool[i].period = period;
    360c:	1067a423          	sw	t1,264(a5)
    3610:	10b7a623          	sw	a1,268(a5)
  timer_pool[i].callback_function = cb;
    3614:	10c7a823          	sw	a2,272(a5)
  timer_pool[i].active = true;
    3618:	10578a23          	sb	t0,276(a5)
  timer_heap[num_timers - 1] = &timer_pool[i];
    361c:	00de2023          	sw	a3,0(t3)
    3620:	c636                	sw	a3,12(sp)
  num_timers++;
    3622:	85f1a823          	sw	t6,-1968(gp) # 100005c4 <num_timers>
  sift_up(num_timers - 1);
    3626:	334d                	jal	33c8 <sift_up>
  if (timer_heap[0] == &timer_pool[i]) {
    3628:	100067b7          	lui	a5,0x10006
    362c:	0487a783          	lw	a5,72(a5) # 10006048 <timer_heap>
    3630:	46b2                	lw	a3,12(sp)
    3632:	00d78663          	beq	a5,a3,363e <register_isr_periodic+0xa6>
}
    3636:	40f2                	lw	ra,28(sp)
  return new_handler;
    3638:	8536                	mv	a0,a3
}
    363a:	6105                	addi	sp,sp,32
    363c:	8082                	ret
    set_compare(timer_heap[0]->expires_at);
    363e:	42cc                	lw	a1,4(a3)
    3640:	4290                	lw	a2,0(a3)
  *TIMER_COMP_PART1 = 0xFFFFFFFF;
    3642:	200017b7          	lui	a5,0x20001
    3646:	557d                	li	a0,-1
    3648:	c788                	sw	a0,8(a5)
}
    364a:	40f2                	lw	ra,28(sp)
  *TIMER_COMP_PART2 = (uint32_t)(comp >> 32);
    364c:	c7cc                	sw	a1,12(a5)
  *TIMER_COMP_PART1 = (uint32_t)comp;
    364e:	c790                	sw	a2,8(a5)
  return new_handler;
    3650:	8536                	mv	a0,a3
}
    3652:	6105                	addi	sp,sp,32
    3654:	8082                	ret
    return (irq_timer_handler){};
    3656:	4501                	li	a0,0
}
    3658:	8082                	ret
    if (timer_pool[i].active == false) {
    365a:	10080693          	addi	a3,a6,256
  int i = 0;
    365e:	4701                	li	a4,0
    3660:	bf9d                	j	35d6 <register_isr_periodic+0x3e>

00003662 <register_isr_abs>:
  if (num_timers == MAX_TIMERS) {
    3662:	8501a883          	lw	a7,-1968(gp) # 100005c4 <num_timers>
    3666:	04000793          	li	a5,64
    366a:	0af88d63          	beq	a7,a5,3724 <register_isr_abs+0xc2>
    if (timer_pool[i].active == false) {
    366e:	10006837          	lui	a6,0x10006
    3672:	04880813          	addi	a6,a6,72 # 10006048 <timer_heap>
    3676:	11484783          	lbu	a5,276(a6)
bool register_isr_abs(uint64_t offset, void *cb) {
    367a:	1101                	addi	sp,sp,-32
    367c:	ce06                	sw	ra,28(sp)
    if (timer_pool[i].active == false) {
    367e:	c7cd                	beqz	a5,3728 <register_isr_abs+0xc6>
    3680:	12c80793          	addi	a5,a6,300
  int i = 0;
    3684:	4701                	li	a4,0
    if (timer_pool[i].active == false) {
    3686:	0007c683          	lbu	a3,0(a5) # 20001000 <_stack_top+0xfff1000>
    368a:	07e1                	addi	a5,a5,24
      i++;
    368c:	0705                	addi	a4,a4,1
    if (timer_pool[i].active == false) {
    368e:	fee5                	bnez	a3,3686 <register_isr_abs+0x24>
  timer_heap[num_timers - 1] = &timer_pool[i];
    3690:	00171793          	slli	a5,a4,0x1
    3694:	00e786b3          	add	a3,a5,a4
    3698:	068e                	slli	a3,a3,0x3
    369a:	10080313          	addi	t1,a6,256
    369e:	9336                	add	t1,t1,a3
  uint32_t lo = *TIMER_CLK_PART1;
    36a0:	200016b7          	lui	a3,0x20001
  timer_pool[i].expires_at = read_time() + offset;
    36a4:	97ba                	add	a5,a5,a4
  uint32_t hi = *TIMER_CLK_PART2;
    36a6:	8736                	mv	a4,a3
  uint32_t lo = *TIMER_CLK_PART1;
    36a8:	4294                	lw	a3,0(a3)
  uint32_t hi = *TIMER_CLK_PART2;
    36aa:	00472e03          	lw	t3,4(a4)
  timer_pool[i].active = true;
    36ae:	4f05                	li	t5,1
  timer_pool[i].expires_at = read_time() + offset;
    36b0:	00a68733          	add	a4,a3,a0
    36b4:	00d736b3          	sltu	a3,a4,a3
    36b8:	00be0533          	add	a0,t3,a1
    36bc:	078e                	slli	a5,a5,0x3
  timer_heap[num_timers - 1] = &timer_pool[i];
    36be:	00289593          	slli	a1,a7,0x2
  timer_pool[i].expires_at = read_time() + offset;
    36c2:	97c2                	add	a5,a5,a6
    36c4:	96aa                	add	a3,a3,a0
  timer_heap[num_timers - 1] = &timer_pool[i];
    36c6:	95c2                	add	a1,a1,a6
  num_timers++;
    36c8:	01e88e33          	add	t3,a7,t5
  sift_up(num_timers - 1);
    36cc:	8546                	mv	a0,a7
  timer_pool[i].expires_at = read_time() + offset;
    36ce:	10d7a223          	sw	a3,260(a5)
    36d2:	10e7a023          	sw	a4,256(a5)
  timer_pool[i].period = 0;
    36d6:	1007a423          	sw	zero,264(a5)
    36da:	1007a623          	sw	zero,268(a5)
  timer_pool[i].callback_function = cb;
    36de:	10c7a823          	sw	a2,272(a5)
  timer_pool[i].active = true;
    36e2:	11e78a23          	sb	t5,276(a5)
  timer_heap[num_timers - 1] = &timer_pool[i];
    36e6:	0065a023          	sw	t1,0(a1)
    36ea:	c61a                	sw	t1,12(sp)
  num_timers++;
    36ec:	85c1a823          	sw	t3,-1968(gp) # 100005c4 <num_timers>
  sift_up(num_timers - 1);
    36f0:	39e1                	jal	33c8 <sift_up>
  if (timer_heap[0] == &timer_pool[i]) {
    36f2:	100067b7          	lui	a5,0x10006
    36f6:	0487a783          	lw	a5,72(a5) # 10006048 <timer_heap>
    36fa:	4332                	lw	t1,12(sp)
    36fc:	00678663          	beq	a5,t1,3708 <register_isr_abs+0xa6>
}
    3700:	40f2                	lw	ra,28(sp)
  return true;
    3702:	4505                	li	a0,1
}
    3704:	6105                	addi	sp,sp,32
    3706:	8082                	ret
    set_compare(timer_heap[0]->expires_at);
    3708:	00432603          	lw	a2,4(t1)
    370c:	00032683          	lw	a3,0(t1)
  *TIMER_COMP_PART1 = 0xFFFFFFFF;
    3710:	200017b7          	lui	a5,0x20001
    3714:	55fd                	li	a1,-1
    3716:	c78c                	sw	a1,8(a5)
}
    3718:	40f2                	lw	ra,28(sp)
  *TIMER_COMP_PART2 = (uint32_t)(comp >> 32);
    371a:	c7d0                	sw	a2,12(a5)
  *TIMER_COMP_PART1 = (uint32_t)comp;
    371c:	c794                	sw	a3,8(a5)
  return true;
    371e:	4505                	li	a0,1
}
    3720:	6105                	addi	sp,sp,32
    3722:	8082                	ret
    return false;
    3724:	4501                	li	a0,0
}
    3726:	8082                	ret
    if (timer_pool[i].active == false) {
    3728:	10080313          	addi	t1,a6,256
  int i = 0;
    372c:	4701                	li	a4,0
    372e:	bf8d                	j	36a0 <register_isr_abs+0x3e>

00003730 <deactivate_timer>:
  if (timer == NULL || !timer->active) {
    3730:	c509                	beqz	a0,373a <deactivate_timer+0xa>
    3732:	01454783          	lbu	a5,20(a0)
    3736:	c391                	beqz	a5,373a <deactivate_timer+0xa>
  timer->active = false;
    3738:	b9d5                	j	342c <_deactivate_timer.part.0>
}
    373a:	4501                	li	a0,0
    373c:	8082                	ret

0000373e <_deactivate_timer>:
  if (timer == NULL || !timer->active) {
    373e:	c509                	beqz	a0,3748 <_deactivate_timer+0xa>
    3740:	01454783          	lbu	a5,20(a0)
    3744:	c391                	beqz	a5,3748 <_deactivate_timer+0xa>
  timer->active = false;
    3746:	b1dd                	j	342c <_deactivate_timer.part.0>
}
    3748:	4501                	li	a0,0
    374a:	8082                	ret

0000374c <uart_isr>:
ring_buffer_t rx_buffer;
ring_buffer_t tx_buffer;

// Define the Interrupt Service Routine
void uart_isr(void) {
  uint32_t irq_status = *UART_IRQ_STATUS;
    374c:	200027b7          	lui	a5,0x20002
    3750:	07d1                	addi	a5,a5,20 # 20002014 <_stack_top+0xfff2014>
    3752:	439c                	lw	a5,0(a5)
void uart_isr(void) {
    3754:	7179                	addi	sp,sp,-48
    3756:	d606                	sw	ra,44(sp)

  // Handle Incoming Data
  if (irq_status & IRQ_RX_AVAIL) {
    3758:	0017f713          	andi	a4,a5,1
    375c:	e705                	bnez	a4,3784 <uart_isr+0x38>
    char c = (char)(*UART_RX_FIFO);
    insert_rb(&rx_buffer, c); // Push to RX buffer
  }

  // Handle Outgoing Data
  if ((irq_status & IRQ_TX_EMPTY) && (*UART_IRQ_EN & IRQ_TX_EMPTY)) {
    375e:	0027f713          	andi	a4,a5,2
    3762:	c711                	beqz	a4,376e <uart_isr+0x22>
    3764:	20002737          	lui	a4,0x20002
    3768:	4b14                	lw	a3,16(a4)
    376a:	8a89                	andi	a3,a3,2
    376c:	ea8d                	bnez	a3,379e <uart_isr+0x52>
      *UART_IRQ_EN &= ~IRQ_TX_EMPTY;
    }
  }

  // Handle Hardware Errors
  if (irq_status & (IRQ_RX_OVERRUN | IRQ_FRAME_ERROR)) {
    376e:	8bb1                	andi	a5,a5,12
    3770:	c799                	beqz	a5,377e <uart_isr+0x32>
    *UART_CTRL |= CTRL_CLR_ERRORS; // Clear the hardware error states
    3772:	200027b7          	lui	a5,0x20002
    3776:	47d8                	lw	a4,12(a5)
    3778:	00476713          	ori	a4,a4,4
    377c:	c7d8                	sw	a4,12(a5)
  }
}
    377e:	50b2                	lw	ra,44(sp)
    3780:	6145                	addi	sp,sp,48
    3782:	8082                	ret
    char c = (char)(*UART_RX_FIFO);
    3784:	200026b7          	lui	a3,0x20002
    3788:	428c                	lw	a1,0(a3)
    insert_rb(&rx_buffer, c); // Push to RX buffer
    378a:	10006537          	lui	a0,0x10006
    378e:	74850513          	addi	a0,a0,1864 # 10006748 <rx_buffer>
    3792:	0ff5f593          	zext.b	a1,a1
    3796:	c63e                	sw	a5,12(sp)
    3798:	3c5d                	jal	324e <insert_rb>
    379a:	47b2                	lw	a5,12(sp)
    379c:	b7c9                	j	375e <uart_isr+0x12>
    if (pop_rb(&tx_buffer, &c)) {
    379e:	10007537          	lui	a0,0x10007
    37a2:	84c50513          	addi	a0,a0,-1972 # 1000684c <tx_buffer>
    37a6:	01f10593          	addi	a1,sp,31
    37aa:	c63e                	sw	a5,12(sp)
    37ac:	34e1                	jal	3274 <pop_rb>
    37ae:	20002737          	lui	a4,0x20002
    37b2:	47b2                	lw	a5,12(sp)
    37b4:	0741                	addi	a4,a4,16 # 20002010 <_stack_top+0xfff2010>
    37b6:	c519                	beqz	a0,37c4 <uart_isr+0x78>
      *UART_TX_FIFO = (uint8_t)c;
    37b8:	01f14683          	lbu	a3,31(sp)
    37bc:	20002737          	lui	a4,0x20002
    37c0:	c354                	sw	a3,4(a4)
    37c2:	b775                	j	376e <uart_isr+0x22>
      *UART_IRQ_EN &= ~IRQ_TX_EMPTY;
    37c4:	4314                	lw	a3,0(a4)
    37c6:	9af5                	andi	a3,a3,-3
    37c8:	c314                	sw	a3,0(a4)
    37ca:	b755                	j	376e <uart_isr+0x22>

000037cc <uart_init>:

// Initialization function (Call this in main!)
void uart_init(void) {
  init_ring_buffer(&rx_buffer);
    37cc:	10006537          	lui	a0,0x10006
void uart_init(void) {
    37d0:	1141                	addi	sp,sp,-16
  init_ring_buffer(&rx_buffer);
    37d2:	74850513          	addi	a0,a0,1864 # 10006748 <rx_buffer>
void uart_init(void) {
    37d6:	c606                	sw	ra,12(sp)
  init_ring_buffer(&rx_buffer);
    37d8:	348d                	jal	323a <init_ring_buffer>
  init_ring_buffer(&tx_buffer);
    37da:	100067b7          	lui	a5,0x10006
    37de:	74878513          	addi	a0,a5,1864 # 10006748 <rx_buffer>
    37e2:	10450513          	addi	a0,a0,260
    37e6:	3c91                	jal	323a <init_ring_buffer>

  // Register ISR with the MINA PLIC at priority 1
  reg_UART_irq(uart_isr, 1);
    37e8:	4605                	li	a2,1
    37ea:	650d                	lui	a0,0x3
    37ec:	85b2                	mv	a1,a2
    37ee:	74c50513          	addi	a0,a0,1868 # 374c <uart_isr>
    37f2:	4681                	li	a3,0
    37f4:	3c09                	jal	3206 <reg_irq_handler>

  // Enable the RX interrupt permanently so we never miss incoming data
  *UART_IRQ_EN |= IRQ_RX_AVAIL;
    37f6:	200027b7          	lui	a5,0x20002
    37fa:	4b98                	lw	a4,16(a5)
}
    37fc:	40b2                	lw	ra,12(sp)
  *UART_IRQ_EN |= IRQ_RX_AVAIL;
    37fe:	00176713          	ori	a4,a4,1
    3802:	cb98                	sw	a4,16(a5)
}
    3804:	0141                	addi	sp,sp,16
    3806:	8082                	ret

00003808 <uart_putc>:

void uart_putc(char c) {
  // 1. Temporarily disable TX interrupts to check state safely
  *UART_IRQ_EN &= ~IRQ_TX_EMPTY;
    3808:	200027b7          	lui	a5,0x20002
    380c:	4b94                	lw	a3,16(a5)

  // 2. If the software buffer is empty AND the hardware TX FIFO is empty,
  // bypass the software buffer to kickstart the hardware transmission.
  if (tx_buffer.head == tx_buffer.tail && (*UART_STATUS & STATUS_TX_EMPTY)) {
    380e:	10006737          	lui	a4,0x10006
    3812:	74870713          	addi	a4,a4,1864 # 10006748 <rx_buffer>
    3816:	20474583          	lbu	a1,516(a4)
    381a:	20574603          	lbu	a2,517(a4)
  *UART_IRQ_EN &= ~IRQ_TX_EMPTY;
    381e:	ffd6f713          	andi	a4,a3,-3
    3822:	cb98                	sw	a4,16(a5)
  if (tx_buffer.head == tx_buffer.tail && (*UART_STATUS & STATUS_TX_EMPTY)) {
    3824:	04c58463          	beq	a1,a2,386c <uart_putc+0x64>
void uart_putc(char c) {
    3828:	1141                	addi	sp,sp,-16
    382a:	c422                	sw	s0,8(sp)
    382c:	c04a                	sw	s2,0(sp)
    *UART_IRQ_EN |= IRQ_TX_EMPTY;
  } else {
    // Try to insert while TX IRQ is masked; if the 256-byte buffer is full,
    // re-enable IRQ_TX_EMPTY while waiting so uart_isr() can drain it!
    while (!insert_rb(&tx_buffer, c)) {
      *UART_IRQ_EN |= IRQ_TX_EMPTY;
    382e:	20002437          	lui	s0,0x20002
    3832:	10007937          	lui	s2,0x10007
void uart_putc(char c) {
    3836:	c226                	sw	s1,4(sp)
    3838:	c606                	sw	ra,12(sp)
    383a:	84aa                	mv	s1,a0
    383c:	84c90913          	addi	s2,s2,-1972 # 1000684c <tx_buffer>
      *UART_IRQ_EN |= IRQ_TX_EMPTY;
    3840:	0441                	addi	s0,s0,16 # 20002010 <_stack_top+0xfff2010>
    3842:	a029                	j	384c <uart_putc+0x44>
    3844:	401c                	lw	a5,0(s0)
    3846:	0027e793          	ori	a5,a5,2
    384a:	c01c                	sw	a5,0(s0)
    while (!insert_rb(&tx_buffer, c)) {
    384c:	85a6                	mv	a1,s1
    384e:	854a                	mv	a0,s2
    3850:	3afd                	jal	324e <insert_rb>
    3852:	d96d                	beqz	a0,3844 <uart_putc+0x3c>
    }
    *UART_IRQ_EN |= IRQ_TX_EMPTY;
    3854:	200027b7          	lui	a5,0x20002
    3858:	4b98                	lw	a4,16(a5)
  }
}
    385a:	40b2                	lw	ra,12(sp)
    385c:	4422                	lw	s0,8(sp)
    *UART_IRQ_EN |= IRQ_TX_EMPTY;
    385e:	00276713          	ori	a4,a4,2
    3862:	cb98                	sw	a4,16(a5)
}
    3864:	4492                	lw	s1,4(sp)
    3866:	4902                	lw	s2,0(sp)
    3868:	0141                	addi	sp,sp,16
    386a:	8082                	ret
  if (tx_buffer.head == tx_buffer.tail && (*UART_STATUS & STATUS_TX_EMPTY)) {
    386c:	20002737          	lui	a4,0x20002
    3870:	0721                	addi	a4,a4,8 # 20002008 <_stack_top+0xfff2008>
    3872:	4318                	lw	a4,0(a4)
    3874:	8b11                	andi	a4,a4,4
    3876:	db4d                	beqz	a4,3828 <uart_putc+0x20>
    *UART_TX_FIFO = (uint8_t)c;
    3878:	20002737          	lui	a4,0x20002
    387c:	c348                	sw	a0,4(a4)
    *UART_IRQ_EN |= IRQ_TX_EMPTY;
    387e:	4b98                	lw	a4,16(a5)
    3880:	00276713          	ori	a4,a4,2
    3884:	cb98                	sw	a4,16(a5)
    3886:	8082                	ret

00003888 <uart_try_getc>:

bool uart_try_getc(char *c) { return pop_rb(&rx_buffer, c); }
    3888:	85aa                	mv	a1,a0
    388a:	10006537          	lui	a0,0x10006
    388e:	74850513          	addi	a0,a0,1864 # 10006748 <rx_buffer>
    3892:	b2cd                	j	3274 <pop_rb>

00003894 <uart_getc>:

char uart_getc(void) {
    3894:	1101                	addi	sp,sp,-32
    3896:	cc22                	sw	s0,24(sp)
    3898:	10006437          	lui	s0,0x10006
    389c:	ce06                	sw	ra,28(sp)
    389e:	74840413          	addi	s0,s0,1864 # 10006748 <rx_buffer>
bool uart_try_getc(char *c) { return pop_rb(&rx_buffer, c); }
    38a2:	00f10593          	addi	a1,sp,15
    38a6:	8522                	mv	a0,s0
    38a8:	32f1                	jal	3274 <pop_rb>
  char c;
  // Block only when the software buffer is completely empty
  while (!uart_try_getc(&c)) {
    38aa:	dd65                	beqz	a0,38a2 <uart_getc+0xe>
    // Busy wait until the ISR receives new data
  }
  return c;
}
    38ac:	40f2                	lw	ra,28(sp)
    38ae:	4462                	lw	s0,24(sp)
    38b0:	00f14503          	lbu	a0,15(sp)
    38b4:	6105                	addi	sp,sp,32
    38b6:	8082                	ret

000038b8 <uart_puts>:

void uart_puts(const char *str) {
    38b8:	1141                	addi	sp,sp,-16
    38ba:	c422                	sw	s0,8(sp)
    38bc:	c606                	sw	ra,12(sp)
    38be:	842a                	mv	s0,a0
  while (*str != '\0') {
    38c0:	00054503          	lbu	a0,0(a0)
    38c4:	c511                	beqz	a0,38d0 <uart_puts+0x18>
    uart_putc(*str);
    38c6:	3789                	jal	3808 <uart_putc>
  while (*str != '\0') {
    38c8:	00144503          	lbu	a0,1(s0)
    str++;
    38cc:	0405                	addi	s0,s0,1
  while (*str != '\0') {
    38ce:	fd65                	bnez	a0,38c6 <uart_puts+0xe>
  }
}
    38d0:	40b2                	lw	ra,12(sp)
    38d2:	4422                	lw	s0,8(sp)
    38d4:	0141                	addi	sp,sp,16
    38d6:	8082                	ret

000038d8 <uart_polled_putc>:

void uart_polled_putc(char c) {
  // Wait directly on the hardware status register until TX FIFO is empty
  while (!(*UART_STATUS & STATUS_TX_EMPTY))
    38d8:	20002737          	lui	a4,0x20002
    38dc:	0721                	addi	a4,a4,8 # 20002008 <_stack_top+0xfff2008>
    38de:	431c                	lw	a5,0(a4)
    38e0:	8b91                	andi	a5,a5,4
    38e2:	dff5                	beqz	a5,38de <uart_polled_putc+0x6>
    ;
  *UART_TX_FIFO = (uint32_t)c;
    38e4:	200027b7          	lui	a5,0x20002
    38e8:	c3c8                	sw	a0,4(a5)
}
    38ea:	8082                	ret

000038ec <uart_polled_puts>:

void uart_polled_puts(const char *str) {
  while (*str != '\0') {
    38ec:	00054683          	lbu	a3,0(a0)
    38f0:	ce99                	beqz	a3,390e <uart_polled_puts+0x22>
  while (!(*UART_STATUS & STATUS_TX_EMPTY))
    38f2:	20002737          	lui	a4,0x20002
  *UART_TX_FIFO = (uint32_t)c;
    38f6:	20002637          	lui	a2,0x20002
  while (!(*UART_STATUS & STATUS_TX_EMPTY))
    38fa:	0721                	addi	a4,a4,8 # 20002008 <_stack_top+0xfff2008>
  *UART_TX_FIFO = (uint32_t)c;
    38fc:	0611                	addi	a2,a2,4 # 20002004 <_stack_top+0xfff2004>
  while (!(*UART_STATUS & STATUS_TX_EMPTY))
    38fe:	431c                	lw	a5,0(a4)
    3900:	8b91                	andi	a5,a5,4
    3902:	dff5                	beqz	a5,38fe <uart_polled_puts+0x12>
  *UART_TX_FIFO = (uint32_t)c;
    3904:	c214                	sw	a3,0(a2)
  while (*str != '\0') {
    3906:	00154683          	lbu	a3,1(a0)
    uart_polled_putc(*str);
    str++;
    390a:	0505                	addi	a0,a0,1
  while (*str != '\0') {
    390c:	faed                	bnez	a3,38fe <uart_polled_puts+0x12>
  }
}
    390e:	8082                	ret

00003910 <uart_print_hex>:
  while (*str != '\0') {
    3910:	00054683          	lbu	a3,0(a0)

void uart_print_hex(const char *prefix, uint32_t val) {
    3914:	1141                	addi	sp,sp,-16
  while (*str != '\0') {
    3916:	ce99                	beqz	a3,3934 <uart_print_hex+0x24>
  while (!(*UART_STATUS & STATUS_TX_EMPTY))
    3918:	20002737          	lui	a4,0x20002
  *UART_TX_FIFO = (uint32_t)c;
    391c:	20002637          	lui	a2,0x20002
  while (!(*UART_STATUS & STATUS_TX_EMPTY))
    3920:	0721                	addi	a4,a4,8 # 20002008 <_stack_top+0xfff2008>
  *UART_TX_FIFO = (uint32_t)c;
    3922:	0611                	addi	a2,a2,4 # 20002004 <_stack_top+0xfff2004>
  while (!(*UART_STATUS & STATUS_TX_EMPTY))
    3924:	431c                	lw	a5,0(a4)
    3926:	8b91                	andi	a5,a5,4
    3928:	dff5                	beqz	a5,3924 <uart_print_hex+0x14>
  *UART_TX_FIFO = (uint32_t)c;
    392a:	c214                	sw	a3,0(a2)
  while (*str != '\0') {
    392c:	00154683          	lbu	a3,1(a0)
    str++;
    3930:	0505                	addi	a0,a0,1
  while (*str != '\0') {
    3932:	faed                	bnez	a3,3924 <uart_print_hex+0x14>
  uart_polled_puts(prefix);
  char buf[9];
  buf[8] = '\0';
    3934:	00010623          	sb	zero,12(sp)
  for (int i = 7; i >= 0; i--) {
    3938:	005c                	addi	a5,sp,4
    393a:	ffc10513          	addi	a0,sp,-4
    uint32_t nibble = val & 0xF;
    buf[i] = (nibble < 10) ? ('0' + nibble) : ('a' + nibble - 10);
    393e:	4625                	li	a2,9
    uint32_t nibble = val & 0xF;
    3940:	00f5f713          	andi	a4,a1,15
    buf[i] = (nibble < 10) ? ('0' + nibble) : ('a' + nibble - 10);
    3944:	05770693          	addi	a3,a4,87
    3948:	00e66463          	bltu	a2,a4,3950 <uart_print_hex+0x40>
    394c:	03070693          	addi	a3,a4,48
    3950:	00d783a3          	sb	a3,7(a5) # 20002007 <_stack_top+0xfff2007>
  for (int i = 7; i >= 0; i--) {
    3954:	17fd                	addi	a5,a5,-1
    val >>= 4;
    3956:	8191                	srli	a1,a1,0x4
  for (int i = 7; i >= 0; i--) {
    3958:	fef514e3          	bne	a0,a5,3940 <uart_print_hex+0x30>
  while (*str != '\0') {
    395c:	00414683          	lbu	a3,4(sp)
    3960:	c285                	beqz	a3,3980 <uart_print_hex+0x70>
  while (!(*UART_STATUS & STATUS_TX_EMPTY))
    3962:	20002737          	lui	a4,0x20002
  *UART_TX_FIFO = (uint32_t)c;
    3966:	200025b7          	lui	a1,0x20002
  while (!(*UART_STATUS & STATUS_TX_EMPTY))
    396a:	0721                	addi	a4,a4,8 # 20002008 <_stack_top+0xfff2008>
  *UART_TX_FIFO = (uint32_t)c;
    396c:	0591                	addi	a1,a1,4 # 20002004 <_stack_top+0xfff2004>
  while (*str != '\0') {
    396e:	0050                	addi	a2,sp,4
  while (!(*UART_STATUS & STATUS_TX_EMPTY))
    3970:	431c                	lw	a5,0(a4)
    3972:	8b91                	andi	a5,a5,4
    3974:	dff5                	beqz	a5,3970 <uart_print_hex+0x60>
  *UART_TX_FIFO = (uint32_t)c;
    3976:	c194                	sw	a3,0(a1)
  while (*str != '\0') {
    3978:	00164683          	lbu	a3,1(a2)
    str++;
    397c:	0605                	addi	a2,a2,1
  while (*str != '\0') {
    397e:	faed                	bnez	a3,3970 <uart_print_hex+0x60>
  while (!(*UART_STATUS & STATUS_TX_EMPTY))
    3980:	20002737          	lui	a4,0x20002
    3984:	0721                	addi	a4,a4,8 # 20002008 <_stack_top+0xfff2008>
    3986:	431c                	lw	a5,0(a4)
    3988:	8b91                	andi	a5,a5,4
    398a:	dff5                	beqz	a5,3986 <uart_print_hex+0x76>
  *UART_TX_FIFO = (uint32_t)c;
    398c:	200027b7          	lui	a5,0x20002
    3990:	46b5                	li	a3,13
    3992:	c3d4                	sw	a3,4(a5)
  while (!(*UART_STATUS & STATUS_TX_EMPTY))
    3994:	00878713          	addi	a4,a5,8 # 20002008 <_stack_top+0xfff2008>
    3998:	431c                	lw	a5,0(a4)
    399a:	8b91                	andi	a5,a5,4
    399c:	dff5                	beqz	a5,3998 <uart_print_hex+0x88>
  *UART_TX_FIFO = (uint32_t)c;
    399e:	200027b7          	lui	a5,0x20002
    39a2:	4729                	li	a4,10
    39a4:	c3d8                	sw	a4,4(a5)
  }
  uart_polled_puts(buf);
  uart_polled_puts("\r\n");
}
    39a6:	0141                	addi	sp,sp,16
    39a8:	8082                	ret

000039aa <__udivdi3>:
  DWunion rr;
  UWtype d0, d1, n0, n1, n2;
  UWtype q0, q1;
  UWtype b, bm;

  d0 = dd.s.low;
    39aa:	8732                	mv	a4,a2
  d1 = dd.s.high;
    39ac:	88b6                	mv	a7,a3
  n0 = nn.s.low;
    39ae:	882a                	mv	a6,a0
  n1 = nn.s.high;
    39b0:	832e                	mv	t1,a1
	}
    }

#else /* UDIV_NEEDS_NORMALIZATION */

  if (d1 == 0)
    39b2:	1c069263          	bnez	a3,3b76 <__udivdi3+0x1cc>
    {
      if (d0 > n1)
    39b6:	6795                	lui	a5,0x5
    39b8:	7cc78793          	addi	a5,a5,1996 # 57cc <__clz_tab>
    39bc:	0ac5fb63          	bgeu	a1,a2,3a72 <__udivdi3+0xc8>
	{
	  /* 0q = nn / 0D */

	  count_leading_zeros (bm, d0);
    39c0:	66c1                	lui	a3,0x10
    39c2:	08d67e63          	bgeu	a2,a3,3a5e <__udivdi3+0xb4>
    39c6:	10063693          	sltiu	a3,a2,256
    39ca:	0016b693          	seqz	a3,a3
    39ce:	068e                	slli	a3,a3,0x3
    39d0:	00d65e33          	srl	t3,a2,a3
    39d4:	97f2                	add	a5,a5,t3
    39d6:	0007c783          	lbu	a5,0(a5)
    39da:	97b6                	add	a5,a5,a3

	  if (bm != 0)
    39dc:	02000693          	li	a3,32
    39e0:	00d78d63          	beq	a5,a3,39fa <__udivdi3+0x50>
	  count_leading_zeros (bm, d0);
    39e4:	8e9d                	sub	a3,a3,a5
	    {
	      /* Normalize, i.e. make the most significant bit of the
		 denominator set.  */

	      d0 = d0 << bm;
	      n1 = (n1 << bm) | (n0 >> (W_TYPE_SIZE - bm));
    39e6:	00d59333          	sll	t1,a1,a3
    39ea:	00f557b3          	srl	a5,a0,a5
	      d0 = d0 << bm;
    39ee:	00d61733          	sll	a4,a2,a3
	      n1 = (n1 << bm) | (n0 >> (W_TYPE_SIZE - bm));
    39f2:	0067e333          	or	t1,a5,t1
	      n0 = n0 << bm;
    39f6:	00d51833          	sll	a6,a0,a3
	    }

	  udiv_qrnnd (q0, n0, n1, n0, d0);
    39fa:	01075513          	srli	a0,a4,0x10
    39fe:	02a357b3          	divu	a5,t1,a0
    3a02:	01071593          	slli	a1,a4,0x10
    3a06:	81c1                	srli	a1,a1,0x10
    3a08:	01085693          	srli	a3,a6,0x10
    3a0c:	02a37333          	remu	t1,t1,a0
    3a10:	02f58633          	mul	a2,a1,a5
    3a14:	0342                	slli	t1,t1,0x10
    3a16:	0066e6b3          	or	a3,a3,t1
    3a1a:	00c6f863          	bgeu	a3,a2,3a2a <__udivdi3+0x80>
    3a1e:	96ba                	add	a3,a3,a4
    3a20:	00c6f463          	bgeu	a3,a2,3a28 <__udivdi3+0x7e>
    3a24:	04e6f463          	bgeu	a3,a4,3a6c <__udivdi3+0xc2>
    3a28:	17fd                	addi	a5,a5,-1
    3a2a:	8e91                	sub	a3,a3,a2
	      udiv_qrnnd (q1, n1, n2, n1, d0);
	    }

	  /* n1 != d0...  */

	  udiv_qrnnd (q0, n0, n1, n0, d0);
    3a2c:	02a6d633          	divu	a2,a3,a0
    3a30:	0842                	slli	a6,a6,0x10
    3a32:	01085813          	srli	a6,a6,0x10
    3a36:	02a6f6b3          	remu	a3,a3,a0
    3a3a:	02c585b3          	mul	a1,a1,a2
    3a3e:	06c2                	slli	a3,a3,0x10
    3a40:	00d86833          	or	a6,a6,a3
    3a44:	00b87863          	bgeu	a6,a1,3a54 <__udivdi3+0xaa>
    3a48:	983a                	add	a6,a6,a4
    3a4a:	00b87463          	bgeu	a6,a1,3a52 <__udivdi3+0xa8>
    3a4e:	12e87263          	bgeu	a6,a4,3b72 <__udivdi3+0x1c8>
    3a52:	167d                	addi	a2,a2,-1
    3a54:	07c2                	slli	a5,a5,0x10
    3a56:	8fd1                	or	a5,a5,a2
#ifdef L_udivdi3
UDWtype
__udivdi3 (UDWtype n, UDWtype d)
{
  return __udivmoddi4 (n, d, (UDWtype *) 0);
}
    3a58:	853e                	mv	a0,a5
    3a5a:	85c6                	mv	a1,a7
    3a5c:	8082                	ret
	  count_leading_zeros (bm, d0);
    3a5e:	01000e37          	lui	t3,0x1000
    3a62:	46e1                	li	a3,24
    3a64:	f7c676e3          	bgeu	a2,t3,39d0 <__udivdi3+0x26>
    3a68:	46c1                	li	a3,16
    3a6a:	b79d                	j	39d0 <__udivdi3+0x26>
	  udiv_qrnnd (q0, n0, n1, n0, d0);
    3a6c:	17f9                	addi	a5,a5,-2
    3a6e:	96ba                	add	a3,a3,a4
    3a70:	bf6d                	j	3a2a <__udivdi3+0x80>
	  count_leading_zeros (bm, d0);
    3a72:	4681                	li	a3,0
	  if (d0 == 0)
    3a74:	ca09                	beqz	a2,3a86 <__udivdi3+0xdc>
	  count_leading_zeros (bm, d0);
    3a76:	66c1                	lui	a3,0x10
    3a78:	04d67e63          	bgeu	a2,a3,3ad4 <__udivdi3+0x12a>
    3a7c:	10063693          	sltiu	a3,a2,256
    3a80:	0016b693          	seqz	a3,a3
    3a84:	068e                	slli	a3,a3,0x3
    3a86:	00d658b3          	srl	a7,a2,a3
    3a8a:	97c6                	add	a5,a5,a7
    3a8c:	0007c783          	lbu	a5,0(a5)
    3a90:	97b6                	add	a5,a5,a3
	  if (bm == 0)
    3a92:	02000693          	li	a3,32
    3a96:	04d79663          	bne	a5,a3,3ae2 <__udivdi3+0x138>
	      n1 -= d0;
    3a9a:	40c58633          	sub	a2,a1,a2
	      q1 = 1;
    3a9e:	4885                	li	a7,1
	  udiv_qrnnd (q0, n0, n1, n0, d0);
    3aa0:	01075513          	srli	a0,a4,0x10
    3aa4:	02a657b3          	divu	a5,a2,a0
    3aa8:	01071593          	slli	a1,a4,0x10
    3aac:	81c1                	srli	a1,a1,0x10
    3aae:	01085693          	srli	a3,a6,0x10
    3ab2:	02a67633          	remu	a2,a2,a0
    3ab6:	02f58333          	mul	t1,a1,a5
    3aba:	0642                	slli	a2,a2,0x10
    3abc:	8ed1                	or	a3,a3,a2
    3abe:	0066f863          	bgeu	a3,t1,3ace <__udivdi3+0x124>
    3ac2:	96ba                	add	a3,a3,a4
    3ac4:	0066f463          	bgeu	a3,t1,3acc <__udivdi3+0x122>
    3ac8:	0ae6f263          	bgeu	a3,a4,3b6c <__udivdi3+0x1c2>
    3acc:	17fd                	addi	a5,a5,-1
    3ace:	406686b3          	sub	a3,a3,t1
    3ad2:	bfa9                	j	3a2c <__udivdi3+0x82>
	  count_leading_zeros (bm, d0);
    3ad4:	010008b7          	lui	a7,0x1000
    3ad8:	46e1                	li	a3,24
    3ada:	fb1676e3          	bgeu	a2,a7,3a86 <__udivdi3+0xdc>
    3ade:	46c1                	li	a3,16
    3ae0:	b75d                	j	3a86 <__udivdi3+0xdc>
    3ae2:	40f68833          	sub	a6,a3,a5
	      d0 = d0 << bm;
    3ae6:	01061733          	sll	a4,a2,a6
	      n2 = n1 >> b;
    3aea:	00f5d6b3          	srl	a3,a1,a5
	      n1 = (n1 << bm) | (n0 >> b);
    3aee:	010595b3          	sll	a1,a1,a6
    3af2:	00f557b3          	srl	a5,a0,a5
	      n0 = n0 << bm;
    3af6:	01051833          	sll	a6,a0,a6
	      udiv_qrnnd (q1, n1, n2, n1, d0);
    3afa:	01075513          	srli	a0,a4,0x10
    3afe:	02a6d8b3          	divu	a7,a3,a0
    3b02:	01071613          	slli	a2,a4,0x10
    3b06:	8241                	srli	a2,a2,0x10
	      n1 = (n1 << bm) | (n0 >> b);
    3b08:	8fcd                	or	a5,a5,a1
	      udiv_qrnnd (q1, n1, n2, n1, d0);
    3b0a:	02a6f6b3          	remu	a3,a3,a0
    3b0e:	03160333          	mul	t1,a2,a7
    3b12:	01069593          	slli	a1,a3,0x10
    3b16:	0107d693          	srli	a3,a5,0x10
    3b1a:	8ecd                	or	a3,a3,a1
    3b1c:	0066f863          	bgeu	a3,t1,3b2c <__udivdi3+0x182>
    3b20:	96ba                	add	a3,a3,a4
    3b22:	0066f463          	bgeu	a3,t1,3b2a <__udivdi3+0x180>
    3b26:	02e6fd63          	bgeu	a3,a4,3b60 <__udivdi3+0x1b6>
    3b2a:	18fd                	addi	a7,a7,-1 # ffffff <_data_load_start+0xffa6d7>
    3b2c:	406686b3          	sub	a3,a3,t1
    3b30:	02a6d5b3          	divu	a1,a3,a0
    3b34:	07c2                	slli	a5,a5,0x10
    3b36:	83c1                	srli	a5,a5,0x10
    3b38:	02a6f6b3          	remu	a3,a3,a0
    3b3c:	02b60633          	mul	a2,a2,a1
    3b40:	06c2                	slli	a3,a3,0x10
    3b42:	8fd5                	or	a5,a5,a3
    3b44:	00c7f863          	bgeu	a5,a2,3b54 <__udivdi3+0x1aa>
    3b48:	97ba                	add	a5,a5,a4
    3b4a:	00c7f463          	bgeu	a5,a2,3b52 <__udivdi3+0x1a8>
    3b4e:	00e7fc63          	bgeu	a5,a4,3b66 <__udivdi3+0x1bc>
    3b52:	15fd                	addi	a1,a1,-1
    3b54:	08c2                	slli	a7,a7,0x10
    3b56:	40c78633          	sub	a2,a5,a2
    3b5a:	00b8e8b3          	or	a7,a7,a1
    3b5e:	b789                	j	3aa0 <__udivdi3+0xf6>
    3b60:	18f9                	addi	a7,a7,-2
    3b62:	96ba                	add	a3,a3,a4
    3b64:	b7e1                	j	3b2c <__udivdi3+0x182>
    3b66:	15f9                	addi	a1,a1,-2
    3b68:	97ba                	add	a5,a5,a4
    3b6a:	b7ed                	j	3b54 <__udivdi3+0x1aa>
	  udiv_qrnnd (q0, n0, n1, n0, d0);
    3b6c:	17f9                	addi	a5,a5,-2
    3b6e:	96ba                	add	a3,a3,a4
    3b70:	bfb9                	j	3ace <__udivdi3+0x124>
    3b72:	1679                	addi	a2,a2,-2
    3b74:	b5c5                	j	3a54 <__udivdi3+0xaa>
      if (d1 > n1)
    3b76:	12d5ea63          	bltu	a1,a3,3caa <__udivdi3+0x300>
	  count_leading_zeros (bm, d1);
    3b7a:	67c1                	lui	a5,0x10
    3b7c:	02f6fd63          	bgeu	a3,a5,3bb6 <__udivdi3+0x20c>
    3b80:	1006b793          	sltiu	a5,a3,256
    3b84:	0017b793          	seqz	a5,a5
    3b88:	078e                	slli	a5,a5,0x3
    3b8a:	6715                	lui	a4,0x5
    3b8c:	00f6d833          	srl	a6,a3,a5
    3b90:	7cc70713          	addi	a4,a4,1996 # 57cc <__clz_tab>
    3b94:	9742                	add	a4,a4,a6
    3b96:	00074703          	lbu	a4,0(a4)
	  if (bm == 0)
    3b9a:	02000813          	li	a6,32
	  count_leading_zeros (bm, d1);
    3b9e:	973e                	add	a4,a4,a5
	  if (bm == 0)
    3ba0:	03071263          	bne	a4,a6,3bc4 <__udivdi3+0x21a>
	      if (n1 > d1 || n0 >= d0)
    3ba4:	00c537b3          	sltu	a5,a0,a2
    3ba8:	0017b793          	seqz	a5,a5
    3bac:	00b6b6b3          	sltu	a3,a3,a1
    3bb0:	8fd5                	or	a5,a5,a3
	      q1 = 0;
    3bb2:	4881                	li	a7,0
    3bb4:	b555                	j	3a58 <__udivdi3+0xae>
	  count_leading_zeros (bm, d1);
    3bb6:	01000737          	lui	a4,0x1000
    3bba:	47e1                	li	a5,24
    3bbc:	fce6f7e3          	bgeu	a3,a4,3b8a <__udivdi3+0x1e0>
    3bc0:	47c1                	li	a5,16
    3bc2:	b7e1                	j	3b8a <__udivdi3+0x1e0>
    3bc4:	40e80833          	sub	a6,a6,a4
	      d1 = (d1 << bm) | (d0 >> b);
    3bc8:	00e658b3          	srl	a7,a2,a4
    3bcc:	010696b3          	sll	a3,a3,a6
    3bd0:	00d8e8b3          	or	a7,a7,a3
	      udiv_qrnnd (q0, n1, n2, n1, d1);
    3bd4:	0108de13          	srli	t3,a7,0x10
	      n2 = n1 >> b;
    3bd8:	00e5d6b3          	srl	a3,a1,a4
	      udiv_qrnnd (q0, n1, n2, n1, d1);
    3bdc:	03c6d7b3          	divu	a5,a3,t3
    3be0:	01089313          	slli	t1,a7,0x10
    3be4:	01035313          	srli	t1,t1,0x10
	      n1 = (n1 << bm) | (n0 >> b);
    3be8:	010595b3          	sll	a1,a1,a6
    3bec:	00e55733          	srl	a4,a0,a4
    3bf0:	8f4d                	or	a4,a4,a1
	      d0 = d0 << bm;
    3bf2:	01061633          	sll	a2,a2,a6
	      udiv_qrnnd (q0, n1, n2, n1, d1);
    3bf6:	03c6f6b3          	remu	a3,a3,t3
    3bfa:	02f30eb3          	mul	t4,t1,a5
    3bfe:	01069593          	slli	a1,a3,0x10
    3c02:	01075693          	srli	a3,a4,0x10
    3c06:	8ecd                	or	a3,a3,a1
    3c08:	01d6f863          	bgeu	a3,t4,3c18 <__udivdi3+0x26e>
    3c0c:	96c6                	add	a3,a3,a7
    3c0e:	01d6f463          	bgeu	a3,t4,3c16 <__udivdi3+0x26c>
    3c12:	0916f663          	bgeu	a3,a7,3c9e <__udivdi3+0x2f4>
    3c16:	17fd                	addi	a5,a5,-1 # ffff <_data_load_start+0xa6d7>
    3c18:	41d686b3          	sub	a3,a3,t4
    3c1c:	03c6d5b3          	divu	a1,a3,t3
    3c20:	0742                	slli	a4,a4,0x10
    3c22:	8341                	srli	a4,a4,0x10
    3c24:	03c6f6b3          	remu	a3,a3,t3
    3c28:	02b30333          	mul	t1,t1,a1
    3c2c:	06c2                	slli	a3,a3,0x10
    3c2e:	8f55                	or	a4,a4,a3
    3c30:	00677863          	bgeu	a4,t1,3c40 <__udivdi3+0x296>
    3c34:	9746                	add	a4,a4,a7
    3c36:	00677463          	bgeu	a4,t1,3c3e <__udivdi3+0x294>
    3c3a:	07177563          	bgeu	a4,a7,3ca4 <__udivdi3+0x2fa>
    3c3e:	15fd                	addi	a1,a1,-1
    3c40:	07c2                	slli	a5,a5,0x10
    3c42:	8fcd                	or	a5,a5,a1
    3c44:	40670733          	sub	a4,a4,t1
	      umul_ppmm (m1, m0, q0, d0);
    3c48:	05c2                	slli	a1,a1,0x10
    3c4a:	01061313          	slli	t1,a2,0x10
    3c4e:	81c1                	srli	a1,a1,0x10
    3c50:	0107d893          	srli	a7,a5,0x10
    3c54:	01035313          	srli	t1,t1,0x10
    3c58:	8241                	srli	a2,a2,0x10
    3c5a:	02658e33          	mul	t3,a1,t1
    3c5e:	02688333          	mul	t1,a7,t1
    3c62:	010e5693          	srli	a3,t3,0x10
    3c66:	02c585b3          	mul	a1,a1,a2
    3c6a:	02c888b3          	mul	a7,a7,a2
    3c6e:	959a                	add	a1,a1,t1
    3c70:	96ae                	add	a3,a3,a1
    3c72:	0066f463          	bgeu	a3,t1,3c7a <__udivdi3+0x2d0>
    3c76:	6641                	lui	a2,0x10
    3c78:	98b2                	add	a7,a7,a2
    3c7a:	0106d613          	srli	a2,a3,0x10
    3c7e:	9646                	add	a2,a2,a7
	      if (m1 > n1 || (m1 == n1 && m0 > n0))
    3c80:	00c76d63          	bltu	a4,a2,3c9a <__udivdi3+0x2f0>
	      umul_ppmm (m1, m0, q0, d0);
    3c84:	0e42                	slli	t3,t3,0x10
    3c86:	06c2                	slli	a3,a3,0x10
    3c88:	010e5e13          	srli	t3,t3,0x10
	      n0 = n0 << bm;
    3c8c:	01051533          	sll	a0,a0,a6
	      umul_ppmm (m1, m0, q0, d0);
    3c90:	96f2                	add	a3,a3,t3
	      if (m1 > n1 || (m1 == n1 && m0 > n0))
    3c92:	f2d570e3          	bgeu	a0,a3,3bb2 <__udivdi3+0x208>
    3c96:	f0c71ee3          	bne	a4,a2,3bb2 <__udivdi3+0x208>
		  q0--;
    3c9a:	17fd                	addi	a5,a5,-1
		  sub_ddmmss (m1, m0, m1, m0, d1, d0);
    3c9c:	bf19                	j	3bb2 <__udivdi3+0x208>
	      udiv_qrnnd (q0, n1, n2, n1, d1);
    3c9e:	17f9                	addi	a5,a5,-2
    3ca0:	96c6                	add	a3,a3,a7
    3ca2:	bf9d                	j	3c18 <__udivdi3+0x26e>
    3ca4:	15f9                	addi	a1,a1,-2
    3ca6:	9746                	add	a4,a4,a7
    3ca8:	bf61                	j	3c40 <__udivdi3+0x296>
	  q1 = 0;
    3caa:	4881                	li	a7,0
	  q0 = 0;
    3cac:	4781                	li	a5,0
    3cae:	b36d                	j	3a58 <__udivdi3+0xae>

00003cb0 <__umoddi3>:
  d0 = dd.s.low;
    3cb0:	8832                	mv	a6,a2
  n0 = nn.s.low;
    3cb2:	87aa                	mv	a5,a0
  n1 = nn.s.high;
    3cb4:	872e                	mv	a4,a1
  if (d1 == 0)
    3cb6:	1c069f63          	bnez	a3,3e94 <__umoddi3+0x1e4>
      if (d0 > n1)
    3cba:	6695                	lui	a3,0x5
    3cbc:	7cc68693          	addi	a3,a3,1996 # 57cc <__clz_tab>
    3cc0:	0cc5f263          	bgeu	a1,a2,3d84 <__umoddi3+0xd4>
	  count_leading_zeros (bm, d0);
    3cc4:	68c1                	lui	a7,0x10
    3cc6:	0b167863          	bgeu	a2,a7,3d76 <__umoddi3+0xc6>
    3cca:	10063893          	sltiu	a7,a2,256
    3cce:	0018b893          	seqz	a7,a7
    3cd2:	088e                	slli	a7,a7,0x3
    3cd4:	01165333          	srl	t1,a2,a7
    3cd8:	969a                	add	a3,a3,t1
    3cda:	0006c683          	lbu	a3,0(a3)
    3cde:	02000313          	li	t1,32
    3ce2:	96c6                	add	a3,a3,a7
    3ce4:	40d308b3          	sub	a7,t1,a3
	  if (bm != 0)
    3ce8:	00668b63          	beq	a3,t1,3cfe <__umoddi3+0x4e>
	      n1 = (n1 << bm) | (n0 >> (W_TYPE_SIZE - bm));
    3cec:	01159733          	sll	a4,a1,a7
    3cf0:	00d556b3          	srl	a3,a0,a3
	      d0 = d0 << bm;
    3cf4:	01161833          	sll	a6,a2,a7
	      n1 = (n1 << bm) | (n0 >> (W_TYPE_SIZE - bm));
    3cf8:	8f55                	or	a4,a4,a3
	      n0 = n0 << bm;
    3cfa:	011517b3          	sll	a5,a0,a7
	  udiv_qrnnd (q0, n0, n1, n0, d0);
    3cfe:	01085513          	srli	a0,a6,0x10
    3d02:	02a756b3          	divu	a3,a4,a0
    3d06:	01081313          	slli	t1,a6,0x10
    3d0a:	01035313          	srli	t1,t1,0x10
    3d0e:	02a77733          	remu	a4,a4,a0
    3d12:	026686b3          	mul	a3,a3,t1
    3d16:	01071593          	slli	a1,a4,0x10
    3d1a:	0107d713          	srli	a4,a5,0x10
    3d1e:	8f4d                	or	a4,a4,a1
    3d20:	00d77d63          	bgeu	a4,a3,3d3a <__umoddi3+0x8a>
    3d24:	9742                	add	a4,a4,a6
    3d26:	010735b3          	sltu	a1,a4,a6
    3d2a:	00d73633          	sltu	a2,a4,a3
    3d2e:	0015b593          	seqz	a1,a1
    3d32:	8e6d                	and	a2,a2,a1
    3d34:	03060633          	mul	a2,a2,a6
    3d38:	9732                	add	a4,a4,a2
    3d3a:	8f15                	sub	a4,a4,a3
    3d3c:	02a756b3          	divu	a3,a4,a0
    3d40:	02a77733          	remu	a4,a4,a0
    3d44:	026686b3          	mul	a3,a3,t1
	  udiv_qrnnd (q0, n0, n1, n0, d0);
    3d48:	01079513          	slli	a0,a5,0x10
    3d4c:	0742                	slli	a4,a4,0x10
    3d4e:	8141                	srli	a0,a0,0x10
    3d50:	8d59                	or	a0,a0,a4
    3d52:	00d57d63          	bgeu	a0,a3,3d6c <__umoddi3+0xbc>
    3d56:	9542                	add	a0,a0,a6
    3d58:	01053733          	sltu	a4,a0,a6
    3d5c:	00d537b3          	sltu	a5,a0,a3
    3d60:	00173713          	seqz	a4,a4
    3d64:	8ff9                	and	a5,a5,a4
    3d66:	030787b3          	mul	a5,a5,a6
    3d6a:	953e                	add	a0,a0,a5
    3d6c:	8d15                	sub	a0,a0,a3
	  rr.s.low = n0 >> bm;
    3d6e:	01155533          	srl	a0,a0,a7
	  *rp = rr.ll;
    3d72:	4581                	li	a1,0
    3d74:	8082                	ret
	  count_leading_zeros (bm, d0);
    3d76:	01000337          	lui	t1,0x1000
    3d7a:	48e1                	li	a7,24
    3d7c:	f4667ce3          	bgeu	a2,t1,3cd4 <__umoddi3+0x24>
    3d80:	48c1                	li	a7,16
    3d82:	bf89                	j	3cd4 <__umoddi3+0x24>
	  count_leading_zeros (bm, d0);
    3d84:	4701                	li	a4,0
	  if (d0 == 0)
    3d86:	ca09                	beqz	a2,3d98 <__umoddi3+0xe8>
	  count_leading_zeros (bm, d0);
    3d88:	6741                	lui	a4,0x10
    3d8a:	06e67a63          	bgeu	a2,a4,3dfe <__umoddi3+0x14e>
    3d8e:	10063713          	sltiu	a4,a2,256
    3d92:	00173713          	seqz	a4,a4
    3d96:	070e                	slli	a4,a4,0x3
    3d98:	00e658b3          	srl	a7,a2,a4
    3d9c:	96c6                	add	a3,a3,a7
    3d9e:	0006c683          	lbu	a3,0(a3)
    3da2:	96ba                	add	a3,a3,a4
    3da4:	02000713          	li	a4,32
    3da8:	40d708b3          	sub	a7,a4,a3
	  if (bm == 0)
    3dac:	06e69063          	bne	a3,a4,3e0c <__umoddi3+0x15c>
	      n1 -= d0;
    3db0:	40c586b3          	sub	a3,a1,a2
	  udiv_qrnnd (q0, n0, n1, n0, d0);
    3db4:	01085593          	srli	a1,a6,0x10
    3db8:	02b6d633          	divu	a2,a3,a1
    3dbc:	01081313          	slli	t1,a6,0x10
    3dc0:	01035313          	srli	t1,t1,0x10
    3dc4:	0107d713          	srli	a4,a5,0x10
    3dc8:	02b6f6b3          	remu	a3,a3,a1
    3dcc:	02660633          	mul	a2,a2,t1
    3dd0:	06c2                	slli	a3,a3,0x10
    3dd2:	8f55                	or	a4,a4,a3
    3dd4:	00c77d63          	bgeu	a4,a2,3dee <__umoddi3+0x13e>
    3dd8:	9742                	add	a4,a4,a6
    3dda:	01073533          	sltu	a0,a4,a6
    3dde:	00c736b3          	sltu	a3,a4,a2
    3de2:	00153513          	seqz	a0,a0
    3de6:	8ee9                	and	a3,a3,a0
    3de8:	030686b3          	mul	a3,a3,a6
    3dec:	9736                	add	a4,a4,a3
    3dee:	8f11                	sub	a4,a4,a2
    3df0:	02b756b3          	divu	a3,a4,a1
    3df4:	02b77733          	remu	a4,a4,a1
    3df8:	026686b3          	mul	a3,a3,t1
    3dfc:	b7b1                	j	3d48 <__umoddi3+0x98>
	  count_leading_zeros (bm, d0);
    3dfe:	010008b7          	lui	a7,0x1000
    3e02:	4761                	li	a4,24
    3e04:	f9167ae3          	bgeu	a2,a7,3d98 <__umoddi3+0xe8>
    3e08:	4741                	li	a4,16
    3e0a:	b779                	j	3d98 <__umoddi3+0xe8>
	      d0 = d0 << bm;
    3e0c:	01161833          	sll	a6,a2,a7
	      n2 = n1 >> b;
    3e10:	00d5d733          	srl	a4,a1,a3
	      n0 = n0 << bm;
    3e14:	011517b3          	sll	a5,a0,a7
	      n1 = (n1 << bm) | (n0 >> b);
    3e18:	011595b3          	sll	a1,a1,a7
    3e1c:	00d556b3          	srl	a3,a0,a3
	      udiv_qrnnd (q1, n1, n2, n1, d0);
    3e20:	01085513          	srli	a0,a6,0x10
	      n1 = (n1 << bm) | (n0 >> b);
    3e24:	8ecd                	or	a3,a3,a1
	      udiv_qrnnd (q1, n1, n2, n1, d0);
    3e26:	02a755b3          	divu	a1,a4,a0
    3e2a:	01081e13          	slli	t3,a6,0x10
    3e2e:	010e5e13          	srli	t3,t3,0x10
    3e32:	02a77733          	remu	a4,a4,a0
    3e36:	03c585b3          	mul	a1,a1,t3
    3e3a:	01071613          	slli	a2,a4,0x10
    3e3e:	0106d713          	srli	a4,a3,0x10
    3e42:	8f51                	or	a4,a4,a2
    3e44:	00b77e63          	bgeu	a4,a1,3e60 <__umoddi3+0x1b0>
    3e48:	9742                	add	a4,a4,a6
    3e4a:	01073333          	sltu	t1,a4,a6
    3e4e:	00b73633          	sltu	a2,a4,a1
    3e52:	00133313          	seqz	t1,t1
    3e56:	00667633          	and	a2,a2,t1
    3e5a:	03060633          	mul	a2,a2,a6
    3e5e:	9732                	add	a4,a4,a2
    3e60:	8f0d                	sub	a4,a4,a1
    3e62:	02a75633          	divu	a2,a4,a0
    3e66:	06c2                	slli	a3,a3,0x10
    3e68:	82c1                	srli	a3,a3,0x10
    3e6a:	02a77733          	remu	a4,a4,a0
    3e6e:	03c60633          	mul	a2,a2,t3
    3e72:	0742                	slli	a4,a4,0x10
    3e74:	8ed9                	or	a3,a3,a4
    3e76:	00c6fd63          	bgeu	a3,a2,3e90 <__umoddi3+0x1e0>
    3e7a:	96c2                	add	a3,a3,a6
    3e7c:	0106b5b3          	sltu	a1,a3,a6
    3e80:	00c6b733          	sltu	a4,a3,a2
    3e84:	0015b593          	seqz	a1,a1
    3e88:	8f6d                	and	a4,a4,a1
    3e8a:	03070733          	mul	a4,a4,a6
    3e8e:	96ba                	add	a3,a3,a4
    3e90:	8e91                	sub	a3,a3,a2
    3e92:	b70d                	j	3db4 <__umoddi3+0x104>
      if (d1 > n1)
    3e94:	14d5ee63          	bltu	a1,a3,3ff0 <__umoddi3+0x340>
	  count_leading_zeros (bm, d1);
    3e98:	6841                	lui	a6,0x10
    3e9a:	0506f463          	bgeu	a3,a6,3ee2 <__umoddi3+0x232>
    3e9e:	1006b893          	sltiu	a7,a3,256
    3ea2:	0018b893          	seqz	a7,a7
    3ea6:	088e                	slli	a7,a7,0x3
    3ea8:	6815                	lui	a6,0x5
    3eaa:	0116d333          	srl	t1,a3,a7
    3eae:	7cc80813          	addi	a6,a6,1996 # 57cc <__clz_tab>
    3eb2:	981a                	add	a6,a6,t1
    3eb4:	00084803          	lbu	a6,0(a6)
    3eb8:	9846                	add	a6,a6,a7
	  if (bm == 0)
    3eba:	02000893          	li	a7,32
    3ebe:	03181963          	bne	a6,a7,3ef0 <__umoddi3+0x240>
	      if (n1 > d1 || n0 >= d0)
    3ec2:	00c57463          	bgeu	a0,a2,3eca <__umoddi3+0x21a>
    3ec6:	00b6fb63          	bgeu	a3,a1,3edc <__umoddi3+0x22c>
		  sub_ddmmss (n1, n0, n1, n0, d1, d0);
    3eca:	40c50733          	sub	a4,a0,a2
    3ece:	87ba                	mv	a5,a4
    3ed0:	40d586b3          	sub	a3,a1,a3
    3ed4:	00e53733          	sltu	a4,a0,a4
    3ed8:	40e68733          	sub	a4,a3,a4
		  *rp = rr.ll;
    3edc:	853e                	mv	a0,a5
    3ede:	85ba                	mv	a1,a4
    3ee0:	8082                	ret
	  count_leading_zeros (bm, d1);
    3ee2:	01000837          	lui	a6,0x1000
    3ee6:	48e1                	li	a7,24
    3ee8:	fd06f0e3          	bgeu	a3,a6,3ea8 <__umoddi3+0x1f8>
    3eec:	48c1                	li	a7,16
    3eee:	bf6d                	j	3ea8 <__umoddi3+0x1f8>
    3ef0:	410888b3          	sub	a7,a7,a6
	      d1 = (d1 << bm) | (d0 >> b);
    3ef4:	011696b3          	sll	a3,a3,a7
    3ef8:	01065333          	srl	t1,a2,a6
    3efc:	00d36333          	or	t1,t1,a3
	      n2 = n1 >> b;
    3f00:	0105d733          	srl	a4,a1,a6
	      udiv_qrnnd (q0, n1, n2, n1, d1);
    3f04:	01035e93          	srli	t4,t1,0x10
    3f08:	03d756b3          	divu	a3,a4,t4
    3f0c:	01031e13          	slli	t3,t1,0x10
    3f10:	010e5e13          	srli	t3,t3,0x10
	      n1 = (n1 << bm) | (n0 >> b);
    3f14:	011597b3          	sll	a5,a1,a7
    3f18:	010555b3          	srl	a1,a0,a6
    3f1c:	8ddd                	or	a1,a1,a5
	      udiv_qrnnd (q0, n1, n2, n1, d1);
    3f1e:	0105d793          	srli	a5,a1,0x10
    3f22:	03d77733          	remu	a4,a4,t4
	      d0 = d0 << bm;
    3f26:	01161633          	sll	a2,a2,a7
	      n0 = n0 << bm;
    3f2a:	01151533          	sll	a0,a0,a7
	      udiv_qrnnd (q0, n1, n2, n1, d1);
    3f2e:	02de0f33          	mul	t5,t3,a3
    3f32:	0742                	slli	a4,a4,0x10
    3f34:	8fd9                	or	a5,a5,a4
    3f36:	01e7f863          	bgeu	a5,t5,3f46 <__umoddi3+0x296>
    3f3a:	979a                	add	a5,a5,t1
    3f3c:	01e7f463          	bgeu	a5,t5,3f44 <__umoddi3+0x294>
    3f40:	0a67f963          	bgeu	a5,t1,3ff2 <__umoddi3+0x342>
    3f44:	16fd                	addi	a3,a3,-1
    3f46:	41e787b3          	sub	a5,a5,t5
    3f4a:	03d7d733          	divu	a4,a5,t4
    3f4e:	05c2                	slli	a1,a1,0x10
    3f50:	81c1                	srli	a1,a1,0x10
    3f52:	03d7f7b3          	remu	a5,a5,t4
    3f56:	02ee0e33          	mul	t3,t3,a4
    3f5a:	07c2                	slli	a5,a5,0x10
    3f5c:	8ddd                	or	a1,a1,a5
    3f5e:	01c5f863          	bgeu	a1,t3,3f6e <__umoddi3+0x2be>
    3f62:	959a                	add	a1,a1,t1
    3f64:	01c5f463          	bgeu	a1,t3,3f6c <__umoddi3+0x2bc>
    3f68:	0865f863          	bgeu	a1,t1,3ff8 <__umoddi3+0x348>
    3f6c:	177d                	addi	a4,a4,-1 # ffff <_data_load_start+0xa6d7>
    3f6e:	06c2                	slli	a3,a3,0x10
    3f70:	8ed9                	or	a3,a3,a4
    3f72:	41c585b3          	sub	a1,a1,t3
	      umul_ppmm (m1, m0, q0, d0);
    3f76:	0742                	slli	a4,a4,0x10
    3f78:	01061e13          	slli	t3,a2,0x10
    3f7c:	01065793          	srli	a5,a2,0x10
    3f80:	8341                	srli	a4,a4,0x10
    3f82:	82c1                	srli	a3,a3,0x10
    3f84:	010e5e13          	srli	t3,t3,0x10
    3f88:	03c70eb3          	mul	t4,a4,t3
    3f8c:	03c68e33          	mul	t3,a3,t3
    3f90:	02f70733          	mul	a4,a4,a5
    3f94:	02f686b3          	mul	a3,a3,a5
    3f98:	01c707b3          	add	a5,a4,t3
    3f9c:	010ed713          	srli	a4,t4,0x10
    3fa0:	973e                	add	a4,a4,a5
    3fa2:	01c77463          	bgeu	a4,t3,3faa <__umoddi3+0x2fa>
    3fa6:	67c1                	lui	a5,0x10
    3fa8:	96be                	add	a3,a3,a5
    3faa:	01075793          	srli	a5,a4,0x10
    3fae:	0ec2                	slli	t4,t4,0x10
    3fb0:	0742                	slli	a4,a4,0x10
    3fb2:	010ede93          	srli	t4,t4,0x10
    3fb6:	97b6                	add	a5,a5,a3
    3fb8:	9776                	add	a4,a4,t4
	      if (m1 > n1 || (m1 == n1 && m0 > n0))
    3fba:	00f5e663          	bltu	a1,a5,3fc6 <__umoddi3+0x316>
    3fbe:	00e57b63          	bgeu	a0,a4,3fd4 <__umoddi3+0x324>
    3fc2:	00f59963          	bne	a1,a5,3fd4 <__umoddi3+0x324>
		  sub_ddmmss (m1, m0, m1, m0, d1, d0);
    3fc6:	40c70633          	sub	a2,a4,a2
    3fca:	00c736b3          	sltu	a3,a4,a2
    3fce:	969a                	add	a3,a3,t1
    3fd0:	8732                	mv	a4,a2
    3fd2:	8f95                	sub	a5,a5,a3
		  sub_ddmmss (n1, n0, n1, n0, m1, m0);
    3fd4:	40e50733          	sub	a4,a0,a4
    3fd8:	00e53533          	sltu	a0,a0,a4
    3fdc:	8d9d                	sub	a1,a1,a5
    3fde:	8d89                	sub	a1,a1,a0
		  rr.s.low = (n1 << b) | (n0 >> bm);
    3fe0:	01059833          	sll	a6,a1,a6
    3fe4:	01175733          	srl	a4,a4,a7
		  *rp = rr.ll;
    3fe8:	00e86533          	or	a0,a6,a4
    3fec:	0115d5b3          	srl	a1,a1,a7
}
    3ff0:	8082                	ret
	      udiv_qrnnd (q0, n1, n2, n1, d1);
    3ff2:	16f9                	addi	a3,a3,-2
    3ff4:	979a                	add	a5,a5,t1
    3ff6:	bf81                	j	3f46 <__umoddi3+0x296>
    3ff8:	1779                	addi	a4,a4,-2
    3ffa:	959a                	add	a1,a1,t1
    3ffc:	bf8d                	j	3f6e <__umoddi3+0x2be>

00003ffe <malloc>:
    3ffe:	100007b7          	lui	a5,0x10000
    4002:	85aa                	mv	a1,a0
    4004:	57c7a503          	lw	a0,1404(a5) # 1000057c <_impure_ptr>
    4008:	a801                	j	4018 <_malloc_r>

0000400a <free>:
    400a:	100007b7          	lui	a5,0x10000
    400e:	85aa                	mv	a1,a0
    4010:	57c7a503          	lw	a0,1404(a5) # 1000057c <_impure_ptr>
    4014:	2450006f          	j	4a58 <_free_r>

00004018 <_malloc_r>:
    4018:	7139                	addi	sp,sp,-64
    401a:	dc22                	sw	s0,56(sp)
    401c:	de06                	sw	ra,60(sp)
    401e:	00b58793          	addi	a5,a1,11
    4022:	4759                	li	a4,22
    4024:	842a                	mv	s0,a0
    4026:	04f76f63          	bltu	a4,a5,4084 <_malloc_r+0x6c>
    402a:	46c1                	li	a3,16
    402c:	04b6e563          	bltu	a3,a1,4076 <_malloc_r+0x5e>
    4030:	2bd5                	jal	4624 <__malloc_lock>
    4032:	46c1                	li	a3,16
    4034:	4761                	li	a4,24
    4036:	4889                	li	a7,2
    4038:	10000837          	lui	a6,0x10000
    403c:	04080813          	addi	a6,a6,64 # 10000040 <__malloc_av_>
    4040:	9742                	add	a4,a4,a6
    4042:	435c                	lw	a5,4(a4)
    4044:	ff870613          	addi	a2,a4,-8
    4048:	32c78363          	beq	a5,a2,436e <_malloc_r+0x356>
    404c:	43d8                	lw	a4,4(a5)
    404e:	47d0                	lw	a2,12(a5)
    4050:	478c                	lw	a1,8(a5)
    4052:	9b71                	andi	a4,a4,-4
    4054:	973e                	add	a4,a4,a5
    4056:	4354                	lw	a3,4(a4)
    4058:	c5d0                	sw	a2,12(a1)
    405a:	c63e                	sw	a5,12(sp)
    405c:	c60c                	sw	a1,8(a2)
    405e:	0016e693          	ori	a3,a3,1
    4062:	8522                	mv	a0,s0
    4064:	c354                	sw	a3,4(a4)
    4066:	23c1                	jal	4626 <__malloc_unlock>
    4068:	47b2                	lw	a5,12(sp)
    406a:	50f2                	lw	ra,60(sp)
    406c:	5462                	lw	s0,56(sp)
    406e:	00878513          	addi	a0,a5,8
    4072:	6121                	addi	sp,sp,64
    4074:	8082                	ret
    4076:	47b1                	li	a5,12
    4078:	c01c                	sw	a5,0(s0)
    407a:	4501                	li	a0,0
    407c:	50f2                	lw	ra,60(sp)
    407e:	5462                	lw	s0,56(sp)
    4080:	6121                	addi	sp,sp,64
    4082:	8082                	ret
    4084:	ff87f693          	andi	a3,a5,-8
    4088:	00b6b5b3          	sltu	a1,a3,a1
    408c:	83fd                	srli	a5,a5,0x1f
    408e:	8ddd                	or	a1,a1,a5
    4090:	f1fd                	bnez	a1,4076 <_malloc_r+0x5e>
    4092:	c636                	sw	a3,12(sp)
    4094:	2b41                	jal	4624 <__malloc_lock>
    4096:	46b2                	lw	a3,12(sp)
    4098:	1f700793          	li	a5,503
    409c:	38d7f263          	bgeu	a5,a3,4420 <_malloc_r+0x408>
    40a0:	0096d893          	srli	a7,a3,0x9
    40a4:	10088b63          	beqz	a7,41ba <_malloc_r+0x1a2>
    40a8:	4791                	li	a5,4
    40aa:	3117e763          	bltu	a5,a7,43b8 <_malloc_r+0x3a0>
    40ae:	0066d893          	srli	a7,a3,0x6
    40b2:	03988e13          	addi	t3,a7,57 # 1000039 <_data_load_start+0xffa711>
    40b6:	003e1513          	slli	a0,t3,0x3
    40ba:	03888893          	addi	a7,a7,56
    40be:	10000837          	lui	a6,0x10000
    40c2:	04080813          	addi	a6,a6,64 # 10000040 <__malloc_av_>
    40c6:	9542                	add	a0,a0,a6
    40c8:	415c                	lw	a5,4(a0)
    40ca:	1561                	addi	a0,a0,-8
    40cc:	26f50d63          	beq	a0,a5,4346 <_malloc_r+0x32e>
    40d0:	433d                	li	t1,15
    40d2:	a039                	j	40e0 <_malloc_r+0xc8>
    40d4:	47cc                	lw	a1,12(a5)
    40d6:	26065a63          	bgez	a2,434a <_malloc_r+0x332>
    40da:	26b50663          	beq	a0,a1,4346 <_malloc_r+0x32e>
    40de:	87ae                	mv	a5,a1
    40e0:	43d8                	lw	a4,4(a5)
    40e2:	9b71                	andi	a4,a4,-4
    40e4:	40d70633          	sub	a2,a4,a3
    40e8:	fec356e3          	bge	t1,a2,40d4 <_malloc_r+0xbc>
    40ec:	01082783          	lw	a5,16(a6)
    40f0:	10000e37          	lui	t3,0x10000
    40f4:	048e0e13          	addi	t3,t3,72 # 10000048 <__malloc_av_+0x8>
    40f8:	25c78463          	beq	a5,t3,4340 <_malloc_r+0x328>
    40fc:	43c8                	lw	a0,4(a5)
    40fe:	463d                	li	a2,15
    4100:	9971                	andi	a0,a0,-4
    4102:	40d50733          	sub	a4,a0,a3
    4106:	32e64f63          	blt	a2,a4,4444 <_malloc_r+0x42c>
    410a:	01c82a23          	sw	t3,20(a6)
    410e:	01c82823          	sw	t3,16(a6)
    4112:	30075c63          	bgez	a4,442a <_malloc_r+0x412>
    4116:	1ff00713          	li	a4,511
    411a:	00482303          	lw	t1,4(a6)
    411e:	24a76d63          	bltu	a4,a0,4378 <_malloc_r+0x360>
    4122:	ff857713          	andi	a4,a0,-8
    4126:	0721                	addi	a4,a4,8
    4128:	9742                	add	a4,a4,a6
    412a:	430c                	lw	a1,0(a4)
    412c:	8115                	srli	a0,a0,0x5
    412e:	4605                	li	a2,1
    4130:	00a61633          	sll	a2,a2,a0
    4134:	00c36333          	or	t1,t1,a2
    4138:	ff870613          	addi	a2,a4,-8
    413c:	c78c                	sw	a1,8(a5)
    413e:	c7d0                	sw	a2,12(a5)
    4140:	00682223          	sw	t1,4(a6)
    4144:	c31c                	sw	a5,0(a4)
    4146:	c5dc                	sw	a5,12(a1)
    4148:	4028d793          	srai	a5,a7,0x2
    414c:	4505                	li	a0,1
    414e:	00f51533          	sll	a0,a0,a5
    4152:	06a36b63          	bltu	t1,a0,41c8 <_malloc_r+0x1b0>
    4156:	006577b3          	and	a5,a0,t1
    415a:	ef89                	bnez	a5,4174 <_malloc_r+0x15c>
    415c:	0506                	slli	a0,a0,0x1
    415e:	ffc8f893          	andi	a7,a7,-4
    4162:	006577b3          	and	a5,a0,t1
    4166:	0891                	addi	a7,a7,4
    4168:	e791                	bnez	a5,4174 <_malloc_r+0x15c>
    416a:	0506                	slli	a0,a0,0x1
    416c:	006577b3          	and	a5,a0,t1
    4170:	0891                	addi	a7,a7,4
    4172:	dfe5                	beqz	a5,416a <_malloc_r+0x152>
    4174:	4ebd                	li	t4,15
    4176:	00389f13          	slli	t5,a7,0x3
    417a:	9f42                	add	t5,t5,a6
    417c:	837a                	mv	t1,t5
    417e:	00c32703          	lw	a4,12(t1) # 100000c <_data_load_start+0xffa6e4>
    4182:	8fc6                	mv	t6,a7
    4184:	24e30a63          	beq	t1,a4,43d8 <_malloc_r+0x3c0>
    4188:	4350                	lw	a2,4(a4)
    418a:	87ba                	mv	a5,a4
    418c:	4758                	lw	a4,12(a4)
    418e:	9a71                	andi	a2,a2,-4
    4190:	40d605b3          	sub	a1,a2,a3
    4194:	24beca63          	blt	t4,a1,43e8 <_malloc_r+0x3d0>
    4198:	fe05c6e3          	bltz	a1,4184 <_malloc_r+0x16c>
    419c:	963e                	add	a2,a2,a5
    419e:	4254                	lw	a3,4(a2)
    41a0:	478c                	lw	a1,8(a5)
    41a2:	8522                	mv	a0,s0
    41a4:	0016e693          	ori	a3,a3,1
    41a8:	c254                	sw	a3,4(a2)
    41aa:	c5d8                	sw	a4,12(a1)
    41ac:	c70c                	sw	a1,8(a4)
    41ae:	c63e                	sw	a5,12(sp)
    41b0:	299d                	jal	4626 <__malloc_unlock>
    41b2:	47b2                	lw	a5,12(sp)
    41b4:	00878513          	addi	a0,a5,8
    41b8:	b5d1                	j	407c <_malloc_r+0x64>
    41ba:	20000513          	li	a0,512
    41be:	04000e13          	li	t3,64
    41c2:	03f00893          	li	a7,63
    41c6:	bde5                	j	40be <_malloc_r+0xa6>
    41c8:	00882783          	lw	a5,8(a6)
    41cc:	43d8                	lw	a4,4(a5)
    41ce:	ffc77893          	andi	a7,a4,-4
    41d2:	40d88733          	sub	a4,a7,a3
    41d6:	01072593          	slti	a1,a4,16
    41da:	00d8b633          	sltu	a2,a7,a3
    41de:	8e4d                	or	a2,a2,a1
    41e0:	12060d63          	beqz	a2,431a <_malloc_r+0x302>
    41e4:	10000337          	lui	t1,0x10000
    41e8:	85c1a603          	lw	a2,-1956(gp) # 100005d0 <__malloc_top_pad>
    41ec:	57432583          	lw	a1,1396(t1) # 10000574 <__malloc_sbrk_base>
    41f0:	577d                	li	a4,-1
    41f2:	9636                	add	a2,a2,a3
    41f4:	30e58063          	beq	a1,a4,44f4 <_malloc_r+0x4dc>
    41f8:	6705                	lui	a4,0x1
    41fa:	073d                	addi	a4,a4,15 # 100f <get_new_move+0x39b>
    41fc:	963a                	add	a2,a2,a4
    41fe:	777d                	lui	a4,0xfffff
    4200:	8e79                	and	a2,a2,a4
    4202:	85b2                	mv	a1,a2
    4204:	8522                	mv	a0,s0
    4206:	c842                	sw	a6,16(sp)
    4208:	c636                	sw	a3,12(sp)
    420a:	ce3e                	sw	a5,28(sp)
    420c:	cc46                	sw	a7,24(sp)
    420e:	ca32                	sw	a2,20(sp)
    4210:	2991                	jal	4664 <_sbrk_r>
    4212:	55fd                	li	a1,-1
    4214:	46b2                	lw	a3,12(sp)
    4216:	4842                	lw	a6,16(sp)
    4218:	872a                	mv	a4,a0
    421a:	0eb50363          	beq	a0,a1,4300 <_malloc_r+0x2e8>
    421e:	48e2                	lw	a7,24(sp)
    4220:	47f2                	lw	a5,28(sp)
    4222:	4652                	lw	a2,20(sp)
    4224:	10000337          	lui	t1,0x10000
    4228:	01178533          	add	a0,a5,a7
    422c:	24a76d63          	bltu	a4,a0,4486 <_malloc_r+0x46e>
    4230:	10007e37          	lui	t3,0x10007
    4234:	950e0e13          	addi	t3,t3,-1712 # 10006950 <__malloc_current_mallinfo>
    4238:	000e2583          	lw	a1,0(t3)
    423c:	95b2                	add	a1,a1,a2
    423e:	00be2023          	sw	a1,0(t3)
    4242:	32e50d63          	beq	a0,a4,457c <_malloc_r+0x564>
    4246:	57432f03          	lw	t5,1396(t1) # 10000574 <__malloc_sbrk_base>
    424a:	5efd                	li	t4,-1
    424c:	35df0463          	beq	t5,t4,4594 <_malloc_r+0x57c>
    4250:	40a70533          	sub	a0,a4,a0
    4254:	95aa                	add	a1,a1,a0
    4256:	00be2023          	sw	a1,0(t3)
    425a:	00777313          	andi	t1,a4,7
    425e:	2a030663          	beqz	t1,450a <_malloc_r+0x4f2>
    4262:	9b61                	andi	a4,a4,-8
    4264:	6585                	lui	a1,0x1
    4266:	0721                	addi	a4,a4,8 # fffff008 <_stack_top+0xeffef008>
    4268:	05a1                	addi	a1,a1,8 # 1008 <get_new_move+0x394>
    426a:	963a                	add	a2,a2,a4
    426c:	406585b3          	sub	a1,a1,t1
    4270:	8d91                	sub	a1,a1,a2
    4272:	05d2                	slli	a1,a1,0x14
    4274:	81d1                	srli	a1,a1,0x14
    4276:	8522                	mv	a0,s0
    4278:	d442                	sw	a6,40(sp)
    427a:	d272                	sw	t3,36(sp)
    427c:	d036                	sw	a3,32(sp)
    427e:	ce3e                	sw	a5,28(sp)
    4280:	cc46                	sw	a7,24(sp)
    4282:	ca3a                	sw	a4,20(sp)
    4284:	c81a                	sw	t1,16(sp)
    4286:	c632                	sw	a2,12(sp)
    4288:	d62e                	sw	a1,44(sp)
    428a:	2ee9                	jal	4664 <_sbrk_r>
    428c:	5efd                	li	t4,-1
    428e:	4632                	lw	a2,12(sp)
    4290:	4342                	lw	t1,16(sp)
    4292:	4752                	lw	a4,20(sp)
    4294:	48e2                	lw	a7,24(sp)
    4296:	47f2                	lw	a5,28(sp)
    4298:	5682                	lw	a3,32(sp)
    429a:	5e12                	lw	t3,36(sp)
    429c:	5822                	lw	a6,40(sp)
    429e:	35d50463          	beq	a0,t4,45e6 <_malloc_r+0x5ce>
    42a2:	55b2                	lw	a1,44(sp)
    42a4:	8d19                	sub	a0,a0,a4
    42a6:	00b50633          	add	a2,a0,a1
    42aa:	000e2503          	lw	a0,0(t3)
    42ae:	00e82423          	sw	a4,8(a6)
    42b2:	00166613          	ori	a2,a2,1
    42b6:	95aa                	add	a1,a1,a0
    42b8:	c350                	sw	a2,4(a4)
    42ba:	00be2023          	sw	a1,0(t3)
    42be:	03078563          	beq	a5,a6,42e8 <_malloc_r+0x2d0>
    42c2:	453d                	li	a0,15
    42c4:	23157363          	bgeu	a0,a7,44ea <_malloc_r+0x4d2>
    42c8:	43d0                	lw	a2,4(a5)
    42ca:	ff488713          	addi	a4,a7,-12
    42ce:	9b61                	andi	a4,a4,-8
    42d0:	8a05                	andi	a2,a2,1
    42d2:	8e59                	or	a2,a2,a4
    42d4:	c3d0                	sw	a2,4(a5)
    42d6:	4895                	li	a7,5
    42d8:	00e78633          	add	a2,a5,a4
    42dc:	01162223          	sw	a7,4(a2) # 10004 <_data_load_start+0xa6dc>
    42e0:	01162423          	sw	a7,8(a2)
    42e4:	2ee56463          	bltu	a0,a4,45cc <_malloc_r+0x5b4>
    42e8:	8581a703          	lw	a4,-1960(gp) # 100005cc <__malloc_max_sbrked_mem>
    42ec:	00b77463          	bgeu	a4,a1,42f4 <_malloc_r+0x2dc>
    42f0:	84b1ac23          	sw	a1,-1960(gp) # 100005cc <__malloc_max_sbrked_mem>
    42f4:	8541a703          	lw	a4,-1964(gp) # 100005c8 <__malloc_max_total_mem>
    42f8:	00b77463          	bgeu	a4,a1,4300 <_malloc_r+0x2e8>
    42fc:	84b1aa23          	sw	a1,-1964(gp) # 100005c8 <__malloc_max_total_mem>
    4300:	00882783          	lw	a5,8(a6)
    4304:	43d0                	lw	a2,4(a5)
    4306:	9a71                	andi	a2,a2,-4
    4308:	40d60733          	sub	a4,a2,a3
    430c:	01072593          	slti	a1,a4,16
    4310:	00d63633          	sltu	a2,a2,a3
    4314:	8e4d                	or	a2,a2,a1
    4316:	1c061c63          	bnez	a2,44ee <_malloc_r+0x4d6>
    431a:	0016e613          	ori	a2,a3,1
    431e:	c3d0                	sw	a2,4(a5)
    4320:	96be                	add	a3,a3,a5
    4322:	c63e                	sw	a5,12(sp)
    4324:	00176713          	ori	a4,a4,1
    4328:	00d82423          	sw	a3,8(a6)
    432c:	8522                	mv	a0,s0
    432e:	c2d8                	sw	a4,4(a3)
    4330:	2cdd                	jal	4626 <__malloc_unlock>
    4332:	47b2                	lw	a5,12(sp)
    4334:	50f2                	lw	ra,60(sp)
    4336:	5462                	lw	s0,56(sp)
    4338:	00878513          	addi	a0,a5,8
    433c:	6121                	addi	sp,sp,64
    433e:	8082                	ret
    4340:	00482303          	lw	t1,4(a6)
    4344:	b511                	j	4148 <_malloc_r+0x130>
    4346:	88f2                	mv	a7,t3
    4348:	b355                	j	40ec <_malloc_r+0xd4>
    434a:	4790                	lw	a2,8(a5)
    434c:	973e                	add	a4,a4,a5
    434e:	4354                	lw	a3,4(a4)
    4350:	c64c                	sw	a1,12(a2)
    4352:	c63e                	sw	a5,12(sp)
    4354:	0016e693          	ori	a3,a3,1
    4358:	c590                	sw	a2,8(a1)
    435a:	8522                	mv	a0,s0
    435c:	c354                	sw	a3,4(a4)
    435e:	24e1                	jal	4626 <__malloc_unlock>
    4360:	47b2                	lw	a5,12(sp)
    4362:	50f2                	lw	ra,60(sp)
    4364:	5462                	lw	s0,56(sp)
    4366:	00878513          	addi	a0,a5,8
    436a:	6121                	addi	sp,sp,64
    436c:	8082                	ret
    436e:	475c                	lw	a5,12(a4)
    4370:	0889                	addi	a7,a7,2
    4372:	d6f70de3          	beq	a4,a5,40ec <_malloc_r+0xd4>
    4376:	b9d9                	j	404c <_malloc_r+0x34>
    4378:	00955713          	srli	a4,a0,0x9
    437c:	4611                	li	a2,4
    437e:	0ee67c63          	bgeu	a2,a4,4476 <_malloc_r+0x45e>
    4382:	4651                	li	a2,20
    4384:	1ce66363          	bltu	a2,a4,454a <_malloc_r+0x532>
    4388:	05c70593          	addi	a1,a4,92
    438c:	058e                	slli	a1,a1,0x3
    438e:	05b70613          	addi	a2,a4,91
    4392:	95c2                	add	a1,a1,a6
    4394:	4198                	lw	a4,0(a1)
    4396:	15e1                	addi	a1,a1,-8
    4398:	00e59663          	bne	a1,a4,43a4 <_malloc_r+0x38c>
    439c:	aab1                	j	44f8 <_malloc_r+0x4e0>
    439e:	4718                	lw	a4,8(a4)
    43a0:	00e58663          	beq	a1,a4,43ac <_malloc_r+0x394>
    43a4:	4350                	lw	a2,4(a4)
    43a6:	9a71                	andi	a2,a2,-4
    43a8:	fec56be3          	bltu	a0,a2,439e <_malloc_r+0x386>
    43ac:	474c                	lw	a1,12(a4)
    43ae:	c7cc                	sw	a1,12(a5)
    43b0:	c798                	sw	a4,8(a5)
    43b2:	c59c                	sw	a5,8(a1)
    43b4:	c75c                	sw	a5,12(a4)
    43b6:	bb49                	j	4148 <_malloc_r+0x130>
    43b8:	47d1                	li	a5,20
    43ba:	0f17f263          	bgeu	a5,a7,449e <_malloc_r+0x486>
    43be:	05400793          	li	a5,84
    43c2:	1b17e063          	bltu	a5,a7,4562 <_malloc_r+0x54a>
    43c6:	00c6d893          	srli	a7,a3,0xc
    43ca:	06f88e13          	addi	t3,a7,111
    43ce:	003e1513          	slli	a0,t3,0x3
    43d2:	06e88893          	addi	a7,a7,110
    43d6:	b1e5                	j	40be <_malloc_r+0xa6>
    43d8:	0f85                	addi	t6,t6,1
    43da:	003ff793          	andi	a5,t6,3
    43de:	0321                	addi	t1,t1,8
    43e0:	cbf9                	beqz	a5,44b6 <_malloc_r+0x49e>
    43e2:	00c32703          	lw	a4,12(t1)
    43e6:	bb79                	j	4184 <_malloc_r+0x16c>
    43e8:	4788                	lw	a0,8(a5)
    43ea:	0016e893          	ori	a7,a3,1
    43ee:	0117a223          	sw	a7,4(a5)
    43f2:	c558                	sw	a4,12(a0)
    43f4:	c708                	sw	a0,8(a4)
    43f6:	96be                	add	a3,a3,a5
    43f8:	00d82a23          	sw	a3,20(a6)
    43fc:	00d82823          	sw	a3,16(a6)
    4400:	0015e713          	ori	a4,a1,1
    4404:	963e                	add	a2,a2,a5
    4406:	01c6a623          	sw	t3,12(a3)
    440a:	01c6a423          	sw	t3,8(a3)
    440e:	c2d8                	sw	a4,4(a3)
    4410:	8522                	mv	a0,s0
    4412:	c20c                	sw	a1,0(a2)
    4414:	c63e                	sw	a5,12(sp)
    4416:	2c01                	jal	4626 <__malloc_unlock>
    4418:	47b2                	lw	a5,12(sp)
    441a:	00878513          	addi	a0,a5,8
    441e:	b9b9                	j	407c <_malloc_r+0x64>
    4420:	0036d893          	srli	a7,a3,0x3
    4424:	00868713          	addi	a4,a3,8
    4428:	b901                	j	4038 <_malloc_r+0x20>
    442a:	00a786b3          	add	a3,a5,a0
    442e:	42d8                	lw	a4,4(a3)
    4430:	c63e                	sw	a5,12(sp)
    4432:	8522                	mv	a0,s0
    4434:	00176713          	ori	a4,a4,1
    4438:	c2d8                	sw	a4,4(a3)
    443a:	22f5                	jal	4626 <__malloc_unlock>
    443c:	47b2                	lw	a5,12(sp)
    443e:	00878513          	addi	a0,a5,8
    4442:	b92d                	j	407c <_malloc_r+0x64>
    4444:	0016e613          	ori	a2,a3,1
    4448:	c3d0                	sw	a2,4(a5)
    444a:	96be                	add	a3,a3,a5
    444c:	00d82a23          	sw	a3,20(a6)
    4450:	00d82823          	sw	a3,16(a6)
    4454:	00176593          	ori	a1,a4,1
    4458:	00a78633          	add	a2,a5,a0
    445c:	01c6a623          	sw	t3,12(a3)
    4460:	01c6a423          	sw	t3,8(a3)
    4464:	c2cc                	sw	a1,4(a3)
    4466:	8522                	mv	a0,s0
    4468:	c218                	sw	a4,0(a2)
    446a:	c63e                	sw	a5,12(sp)
    446c:	2a6d                	jal	4626 <__malloc_unlock>
    446e:	47b2                	lw	a5,12(sp)
    4470:	00878513          	addi	a0,a5,8
    4474:	b121                	j	407c <_malloc_r+0x64>
    4476:	00655713          	srli	a4,a0,0x6
    447a:	03970593          	addi	a1,a4,57
    447e:	058e                	slli	a1,a1,0x3
    4480:	03870613          	addi	a2,a4,56
    4484:	b739                	j	4392 <_malloc_r+0x37a>
    4486:	e7079de3          	bne	a5,a6,4300 <_malloc_r+0x2e8>
    448a:	10007e37          	lui	t3,0x10007
    448e:	950e0e13          	addi	t3,t3,-1712 # 10006950 <__malloc_current_mallinfo>
    4492:	000e2583          	lw	a1,0(t3)
    4496:	95b2                	add	a1,a1,a2
    4498:	00be2023          	sw	a1,0(t3)
    449c:	b36d                	j	4246 <_malloc_r+0x22e>
    449e:	05c88e13          	addi	t3,a7,92
    44a2:	003e1513          	slli	a0,t3,0x3
    44a6:	05b88893          	addi	a7,a7,91
    44aa:	b911                	j	40be <_malloc_r+0xa6>
    44ac:	008f2783          	lw	a5,8(t5)
    44b0:	18fd                	addi	a7,a7,-1
    44b2:	17e79663          	bne	a5,t5,461e <_malloc_r+0x606>
    44b6:	0038f793          	andi	a5,a7,3
    44ba:	1f61                	addi	t5,t5,-8
    44bc:	fbe5                	bnez	a5,44ac <_malloc_r+0x494>
    44be:	00482703          	lw	a4,4(a6)
    44c2:	fff54793          	not	a5,a0
    44c6:	8ff9                	and	a5,a5,a4
    44c8:	00f82223          	sw	a5,4(a6)
    44cc:	0506                	slli	a0,a0,0x1
    44ce:	cea7ede3          	bltu	a5,a0,41c8 <_malloc_r+0x1b0>
    44d2:	ce050be3          	beqz	a0,41c8 <_malloc_r+0x1b0>
    44d6:	00f57733          	and	a4,a0,a5
    44da:	e711                	bnez	a4,44e6 <_malloc_r+0x4ce>
    44dc:	0506                	slli	a0,a0,0x1
    44de:	00f57733          	and	a4,a0,a5
    44e2:	0f91                	addi	t6,t6,4
    44e4:	df65                	beqz	a4,44dc <_malloc_r+0x4c4>
    44e6:	88fe                	mv	a7,t6
    44e8:	b179                	j	4176 <_malloc_r+0x15e>
    44ea:	4785                	li	a5,1
    44ec:	c35c                	sw	a5,4(a4)
    44ee:	8522                	mv	a0,s0
    44f0:	2a1d                	jal	4626 <__malloc_unlock>
    44f2:	b661                	j	407a <_malloc_r+0x62>
    44f4:	0641                	addi	a2,a2,16
    44f6:	b331                	j	4202 <_malloc_r+0x1ea>
    44f8:	8609                	srai	a2,a2,0x2
    44fa:	4505                	li	a0,1
    44fc:	00c51633          	sll	a2,a0,a2
    4500:	00c36333          	or	t1,t1,a2
    4504:	00682223          	sw	t1,4(a6)
    4508:	b55d                	j	43ae <_malloc_r+0x396>
    450a:	00c705b3          	add	a1,a4,a2
    450e:	40b005b3          	neg	a1,a1
    4512:	05d2                	slli	a1,a1,0x14
    4514:	81d1                	srli	a1,a1,0x14
    4516:	8522                	mv	a0,s0
    4518:	d242                	sw	a6,36(sp)
    451a:	d072                	sw	t3,32(sp)
    451c:	ce36                	sw	a3,28(sp)
    451e:	cc3e                	sw	a5,24(sp)
    4520:	ca46                	sw	a7,20(sp)
    4522:	c832                	sw	a2,16(sp)
    4524:	c63a                	sw	a4,12(sp)
    4526:	d42e                	sw	a1,40(sp)
    4528:	2a35                	jal	4664 <_sbrk_r>
    452a:	537d                	li	t1,-1
    452c:	4732                	lw	a4,12(sp)
    452e:	4642                	lw	a2,16(sp)
    4530:	48d2                	lw	a7,20(sp)
    4532:	47e2                	lw	a5,24(sp)
    4534:	46f2                	lw	a3,28(sp)
    4536:	5e02                	lw	t3,32(sp)
    4538:	5812                	lw	a6,36(sp)
    453a:	4581                	li	a1,0
    453c:	d66507e3          	beq	a0,t1,42aa <_malloc_r+0x292>
    4540:	55a2                	lw	a1,40(sp)
    4542:	8d19                	sub	a0,a0,a4
    4544:	00b50633          	add	a2,a0,a1
    4548:	b38d                	j	42aa <_malloc_r+0x292>
    454a:	05400613          	li	a2,84
    454e:	04e66663          	bltu	a2,a4,459a <_malloc_r+0x582>
    4552:	00c55713          	srli	a4,a0,0xc
    4556:	06f70593          	addi	a1,a4,111
    455a:	058e                	slli	a1,a1,0x3
    455c:	06e70613          	addi	a2,a4,110
    4560:	bd0d                	j	4392 <_malloc_r+0x37a>
    4562:	15400793          	li	a5,340
    4566:	0517e663          	bltu	a5,a7,45b2 <_malloc_r+0x59a>
    456a:	00f6d893          	srli	a7,a3,0xf
    456e:	07888e13          	addi	t3,a7,120
    4572:	003e1513          	slli	a0,t3,0x3
    4576:	07788893          	addi	a7,a7,119
    457a:	b691                	j	40be <_malloc_r+0xa6>
    457c:	01451e93          	slli	t4,a0,0x14
    4580:	cc0e93e3          	bnez	t4,4246 <_malloc_r+0x22e>
    4584:	00882703          	lw	a4,8(a6)
    4588:	00c887b3          	add	a5,a7,a2
    458c:	0017e793          	ori	a5,a5,1
    4590:	c35c                	sw	a5,4(a4)
    4592:	bb99                	j	42e8 <_malloc_r+0x2d0>
    4594:	56e32a23          	sw	a4,1396(t1)
    4598:	b1c9                	j	425a <_malloc_r+0x242>
    459a:	15400613          	li	a2,340
    459e:	04e66963          	bltu	a2,a4,45f0 <_malloc_r+0x5d8>
    45a2:	00f55713          	srli	a4,a0,0xf
    45a6:	07870593          	addi	a1,a4,120
    45aa:	058e                	slli	a1,a1,0x3
    45ac:	07770613          	addi	a2,a4,119
    45b0:	b3cd                	j	4392 <_malloc_r+0x37a>
    45b2:	55400793          	li	a5,1364
    45b6:	0517ed63          	bltu	a5,a7,4610 <_malloc_r+0x5f8>
    45ba:	0126d893          	srli	a7,a3,0x12
    45be:	07d88e13          	addi	t3,a7,125
    45c2:	003e1513          	slli	a0,t3,0x3
    45c6:	07c88893          	addi	a7,a7,124
    45ca:	bcd5                	j	40be <_malloc_r+0xa6>
    45cc:	00878593          	addi	a1,a5,8
    45d0:	8522                	mv	a0,s0
    45d2:	ca42                	sw	a6,20(sp)
    45d4:	c872                	sw	t3,16(sp)
    45d6:	c636                	sw	a3,12(sp)
    45d8:	2141                	jal	4a58 <_free_r>
    45da:	4e42                	lw	t3,16(sp)
    45dc:	4852                	lw	a6,20(sp)
    45de:	46b2                	lw	a3,12(sp)
    45e0:	000e2583          	lw	a1,0(t3)
    45e4:	b311                	j	42e8 <_malloc_r+0x2d0>
    45e6:	1361                	addi	t1,t1,-8
    45e8:	961a                	add	a2,a2,t1
    45ea:	8e19                	sub	a2,a2,a4
    45ec:	4581                	li	a1,0
    45ee:	b975                	j	42aa <_malloc_r+0x292>
    45f0:	55400e93          	li	t4,1364
    45f4:	3f800593          	li	a1,1016
    45f8:	07e00613          	li	a2,126
    45fc:	d8eeebe3          	bltu	t4,a4,4392 <_malloc_r+0x37a>
    4600:	01255713          	srli	a4,a0,0x12
    4604:	07d70593          	addi	a1,a4,125
    4608:	058e                	slli	a1,a1,0x3
    460a:	07c70613          	addi	a2,a4,124
    460e:	b351                	j	4392 <_malloc_r+0x37a>
    4610:	3f800513          	li	a0,1016
    4614:	07f00e13          	li	t3,127
    4618:	07e00893          	li	a7,126
    461c:	b44d                	j	40be <_malloc_r+0xa6>
    461e:	00482783          	lw	a5,4(a6)
    4622:	b56d                	j	44cc <_malloc_r+0x4b4>

00004624 <__malloc_lock>:
    4624:	8082                	ret

00004626 <__malloc_unlock>:
    4626:	8082                	ret

00004628 <memcmp>:
    4628:	468d                	li	a3,3
    462a:	00c6fb63          	bgeu	a3,a2,4640 <memcmp+0x18>
    462e:	4118                	lw	a4,0(a0)
    4630:	419c                	lw	a5,0(a1)
    4632:	00f71863          	bne	a4,a5,4642 <memcmp+0x1a>
    4636:	1671                	addi	a2,a2,-4
    4638:	0511                	addi	a0,a0,4
    463a:	0591                	addi	a1,a1,4
    463c:	fec6e9e3          	bltu	a3,a2,462e <memcmp+0x6>
    4640:	c205                	beqz	a2,4660 <memcmp+0x38>
    4642:	962a                	add	a2,a2,a0
    4644:	a019                	j	464a <memcmp+0x22>
    4646:	00c50d63          	beq	a0,a2,4660 <memcmp+0x38>
    464a:	00054783          	lbu	a5,0(a0)
    464e:	0005c703          	lbu	a4,0(a1)
    4652:	0505                	addi	a0,a0,1
    4654:	0585                	addi	a1,a1,1
    4656:	fee788e3          	beq	a5,a4,4646 <memcmp+0x1e>
    465a:	40e78533          	sub	a0,a5,a4
    465e:	8082                	ret
    4660:	4501                	li	a0,0
    4662:	8082                	ret

00004664 <_sbrk_r>:
    4664:	1141                	addi	sp,sp,-16
    4666:	c422                	sw	s0,8(sp)
    4668:	c226                	sw	s1,4(sp)
    466a:	84aa                	mv	s1,a0
    466c:	852e                	mv	a0,a1
    466e:	c606                	sw	ra,12(sp)
    4670:	8601a223          	sw	zero,-1948(gp) # 100005d8 <errno>
    4674:	6af000ef          	jal	5522 <_sbrk>
    4678:	57fd                	li	a5,-1
    467a:	00f50763          	beq	a0,a5,4688 <_sbrk_r+0x24>
    467e:	40b2                	lw	ra,12(sp)
    4680:	4422                	lw	s0,8(sp)
    4682:	4492                	lw	s1,4(sp)
    4684:	0141                	addi	sp,sp,16
    4686:	8082                	ret
    4688:	8641a783          	lw	a5,-1948(gp) # 100005d8 <errno>
    468c:	dbed                	beqz	a5,467e <_sbrk_r+0x1a>
    468e:	40b2                	lw	ra,12(sp)
    4690:	4422                	lw	s0,8(sp)
    4692:	c09c                	sw	a5,0(s1)
    4694:	4492                	lw	s1,4(sp)
    4696:	0141                	addi	sp,sp,16
    4698:	8082                	ret
	...

0000469c <memset>:
    469c:	47fd                	li	a5,31
    469e:	86aa                	mv	a3,a0
    46a0:	0ec7fa63          	bgeu	a5,a2,4794 <memset+0xf8>
    46a4:	0036f713          	andi	a4,a3,3
    46a8:	cf19                	beqz	a4,46c6 <memset+0x2a>
    46aa:	00000297          	auipc	t0,0x0
    46ae:	00271313          	slli	t1,a4,0x2
    46b2:	929a                	add	t0,t0,t1
    46b4:	8306                	mv	t1,ra
    46b6:	166280e7          	jalr	358(t0) # 4810 <memset+0x174>
    46ba:	809a                	mv	ra,t1
    46bc:	1771                	addi	a4,a4,-4
    46be:	963a                	add	a2,a2,a4
    46c0:	8e99                	sub	a3,a3,a4
    46c2:	0cc7f963          	bgeu	a5,a2,4794 <memset+0xf8>
    46c6:	e199                	bnez	a1,46cc <memset+0x30>
    46c8:	a821                	j	46e0 <memset+0x44>
    46ca:	0001                	nop
    46cc:	0ff5f593          	zext.b	a1,a1
    46d0:	00859293          	slli	t0,a1,0x8
    46d4:	0055e5b3          	or	a1,a1,t0
    46d8:	01059293          	slli	t0,a1,0x10
    46dc:	0055e5b3          	or	a1,a1,t0
    46e0:	ffc67293          	andi	t0,a2,-4
    46e4:	00568333          	add	t1,a3,t0
    46e8:	07c2f293          	andi	t0,t0,124
    46ec:	00028e63          	beqz	t0,4708 <memset+0x6c>
    46f0:	405002b3          	neg	t0,t0
    46f4:	08028293          	addi	t0,t0,128
    46f8:	405686b3          	sub	a3,a3,t0
    46fc:	00000397          	auipc	t2,0x0
    4700:	9396                	add	t2,t2,t0
    4702:	00c38067          	jr	12(t2) # 4708 <memset+0x6c>
    4706:	0001                	nop
    4708:	00b6a023          	sw	a1,0(a3)
    470c:	00b6a223          	sw	a1,4(a3)
    4710:	00b6a423          	sw	a1,8(a3)
    4714:	00b6a623          	sw	a1,12(a3)
    4718:	00b6a823          	sw	a1,16(a3)
    471c:	00b6aa23          	sw	a1,20(a3)
    4720:	00b6ac23          	sw	a1,24(a3)
    4724:	00b6ae23          	sw	a1,28(a3)
    4728:	02b6a023          	sw	a1,32(a3)
    472c:	02b6a223          	sw	a1,36(a3)
    4730:	02b6a423          	sw	a1,40(a3)
    4734:	02b6a623          	sw	a1,44(a3)
    4738:	02b6a823          	sw	a1,48(a3)
    473c:	02b6aa23          	sw	a1,52(a3)
    4740:	02b6ac23          	sw	a1,56(a3)
    4744:	02b6ae23          	sw	a1,60(a3)
    4748:	04b6a023          	sw	a1,64(a3)
    474c:	04b6a223          	sw	a1,68(a3)
    4750:	04b6a423          	sw	a1,72(a3)
    4754:	04b6a623          	sw	a1,76(a3)
    4758:	04b6a823          	sw	a1,80(a3)
    475c:	04b6aa23          	sw	a1,84(a3)
    4760:	04b6ac23          	sw	a1,88(a3)
    4764:	04b6ae23          	sw	a1,92(a3)
    4768:	06b6a023          	sw	a1,96(a3)
    476c:	06b6a223          	sw	a1,100(a3)
    4770:	06b6a423          	sw	a1,104(a3)
    4774:	06b6a623          	sw	a1,108(a3)
    4778:	06b6a823          	sw	a1,112(a3)
    477c:	06b6aa23          	sw	a1,116(a3)
    4780:	06b6ac23          	sw	a1,120(a3)
    4784:	06b6ae23          	sw	a1,124(a3)
    4788:	08068693          	addi	a3,a3,128
    478c:	f666eee3          	bltu	a3,t1,4708 <memset+0x6c>
    4790:	8a0d                	andi	a2,a2,3
    4792:	c659                	beqz	a2,4820 <memset+0x184>
    4794:	00000297          	auipc	t0,0x0
    4798:	40c78633          	sub	a2,a5,a2
    479c:	060a                	slli	a2,a2,0x2
    479e:	92b2                	add	t0,t0,a2
    47a0:	01028067          	jr	16(t0) # 47a4 <memset+0x108>
    47a4:	00b68f23          	sb	a1,30(a3)
    47a8:	00b68ea3          	sb	a1,29(a3)
    47ac:	00b68e23          	sb	a1,28(a3)
    47b0:	00b68da3          	sb	a1,27(a3)
    47b4:	00b68d23          	sb	a1,26(a3)
    47b8:	00b68ca3          	sb	a1,25(a3)
    47bc:	00b68c23          	sb	a1,24(a3)
    47c0:	00b68ba3          	sb	a1,23(a3)
    47c4:	00b68b23          	sb	a1,22(a3)
    47c8:	00b68aa3          	sb	a1,21(a3)
    47cc:	00b68a23          	sb	a1,20(a3)
    47d0:	00b689a3          	sb	a1,19(a3)
    47d4:	00b68923          	sb	a1,18(a3)
    47d8:	00b688a3          	sb	a1,17(a3)
    47dc:	00b68823          	sb	a1,16(a3)
    47e0:	00b687a3          	sb	a1,15(a3)
    47e4:	00b68723          	sb	a1,14(a3)
    47e8:	00b686a3          	sb	a1,13(a3)
    47ec:	00b68623          	sb	a1,12(a3)
    47f0:	00b685a3          	sb	a1,11(a3)
    47f4:	00b68523          	sb	a1,10(a3)
    47f8:	00b684a3          	sb	a1,9(a3)
    47fc:	00b68423          	sb	a1,8(a3)
    4800:	00b683a3          	sb	a1,7(a3)
    4804:	00b68323          	sb	a1,6(a3)
    4808:	00b682a3          	sb	a1,5(a3)
    480c:	00b68223          	sb	a1,4(a3)
    4810:	00b681a3          	sb	a1,3(a3)
    4814:	00b68123          	sb	a1,2(a3)
    4818:	00b680a3          	sb	a1,1(a3)
    481c:	00b68023          	sb	a1,0(a3)
    4820:	8082                	ret

00004822 <memcpy>:
    4822:	478d                	li	a5,3
    4824:	00c50733          	add	a4,a0,a2
    4828:	08c7f363          	bgeu	a5,a2,48ae <memcpy+0x8c>
    482c:	00a5c7b3          	xor	a5,a1,a0
    4830:	8b8d                	andi	a5,a5,3
    4832:	e7d5                	bnez	a5,48de <memcpy+0xbc>
    4834:	00357693          	andi	a3,a0,3
    4838:	87aa                	mv	a5,a0
    483a:	12069863          	bnez	a3,496a <memcpy+0x148>
    483e:	ffc77613          	andi	a2,a4,-4
    4842:	40f60833          	sub	a6,a2,a5
    4846:	02000693          	li	a3,32
    484a:	0106c563          	blt	a3,a6,4854 <memcpy+0x32>
    484e:	06e7ed63          	bltu	a5,a4,48c8 <memcpy+0xa6>
    4852:	8082                	ret
    4854:	0005a803          	lw	a6,0(a1)
    4858:	0045a283          	lw	t0,4(a1)
    485c:	0085af83          	lw	t6,8(a1)
    4860:	00c5af03          	lw	t5,12(a1)
    4864:	0105ae83          	lw	t4,16(a1)
    4868:	0145ae03          	lw	t3,20(a1)
    486c:	0185a303          	lw	t1,24(a1)
    4870:	01c5a883          	lw	a7,28(a1)
    4874:	02458593          	addi	a1,a1,36
    4878:	0107a023          	sw	a6,0(a5)
    487c:	ffc5a803          	lw	a6,-4(a1)
    4880:	0057a223          	sw	t0,4(a5)
    4884:	01f7a423          	sw	t6,8(a5)
    4888:	01e7a623          	sw	t5,12(a5)
    488c:	01d7a823          	sw	t4,16(a5)
    4890:	01c7aa23          	sw	t3,20(a5)
    4894:	0067ac23          	sw	t1,24(a5)
    4898:	0117ae23          	sw	a7,28(a5)
    489c:	02478793          	addi	a5,a5,36
    48a0:	ff07ae23          	sw	a6,-4(a5)
    48a4:	40f60833          	sub	a6,a2,a5
    48a8:	fb06c6e3          	blt	a3,a6,4854 <memcpy+0x32>
    48ac:	b74d                	j	484e <memcpy+0x2c>
    48ae:	fae572e3          	bgeu	a0,a4,4852 <memcpy+0x30>
    48b2:	962e                	add	a2,a2,a1
    48b4:	87aa                	mv	a5,a0
    48b6:	0005c703          	lbu	a4,0(a1)
    48ba:	0585                	addi	a1,a1,1
    48bc:	0785                	addi	a5,a5,1
    48be:	fee78fa3          	sb	a4,-1(a5)
    48c2:	fec59ae3          	bne	a1,a2,48b6 <memcpy+0x94>
    48c6:	8082                	ret
    48c8:	8f1d                	sub	a4,a4,a5
    48ca:	972e                	add	a4,a4,a1
    48cc:	0005c683          	lbu	a3,0(a1)
    48d0:	0585                	addi	a1,a1,1
    48d2:	0785                	addi	a5,a5,1
    48d4:	fed78fa3          	sb	a3,-1(a5)
    48d8:	feb71ae3          	bne	a4,a1,48cc <memcpy+0xaa>
    48dc:	8082                	ret
    48de:	40a008b3          	neg	a7,a0
    48e2:	0038f893          	andi	a7,a7,3
    48e6:	01150eb3          	add	t4,a0,a7
    48ea:	87aa                	mv	a5,a0
    48ec:	98ae                	add	a7,a7,a1
    48ee:	01d57a63          	bgeu	a0,t4,4902 <memcpy+0xe0>
    48f2:	0005c683          	lbu	a3,0(a1)
    48f6:	0585                	addi	a1,a1,1
    48f8:	0785                	addi	a5,a5,1
    48fa:	fed78fa3          	sb	a3,-1(a5)
    48fe:	feb89ae3          	bne	a7,a1,48f2 <memcpy+0xd0>
    4902:	ffc77313          	andi	t1,a4,-4
    4906:	86c6                	mv	a3,a7
    4908:	046ef363          	bgeu	t4,t1,494e <memcpy+0x12c>
    490c:	87c6                	mv	a5,a7
    490e:	8876                	mv	a6,t4
    4910:	0017c583          	lbu	a1,1(a5)
    4914:	0007ce03          	lbu	t3,0(a5)
    4918:	0027c603          	lbu	a2,2(a5)
    491c:	0037c683          	lbu	a3,3(a5)
    4920:	05a2                	slli	a1,a1,0x8
    4922:	01c5e5b3          	or	a1,a1,t3
    4926:	0642                	slli	a2,a2,0x10
    4928:	8e4d                	or	a2,a2,a1
    492a:	06e2                	slli	a3,a3,0x18
    492c:	0811                	addi	a6,a6,4
    492e:	8ed1                	or	a3,a3,a2
    4930:	fed82e23          	sw	a3,-4(a6)
    4934:	0791                	addi	a5,a5,4
    4936:	fc686de3          	bltu	a6,t1,4910 <memcpy+0xee>
    493a:	fff30793          	addi	a5,t1,-1
    493e:	41d787b3          	sub	a5,a5,t4
    4942:	9bf1                	andi	a5,a5,-4
    4944:	0891                	addi	a7,a7,4
    4946:	0e91                	addi	t4,t4,4
    4948:	00f886b3          	add	a3,a7,a5
    494c:	9ebe                	add	t4,t4,a5
    494e:	f0eef2e3          	bgeu	t4,a4,4852 <memcpy+0x30>
    4952:	41d70733          	sub	a4,a4,t4
    4956:	9736                	add	a4,a4,a3
    4958:	0006c783          	lbu	a5,0(a3)
    495c:	0685                	addi	a3,a3,1
    495e:	0e85                	addi	t4,t4,1
    4960:	fefe8fa3          	sb	a5,-1(t4)
    4964:	fee69ae3          	bne	a3,a4,4958 <memcpy+0x136>
    4968:	8082                	ret
    496a:	4811                	li	a6,4
    496c:	40d80833          	sub	a6,a6,a3
    4970:	010507b3          	add	a5,a0,a6
    4974:	86aa                	mv	a3,a0
    4976:	982e                	add	a6,a6,a1
    4978:	00f57a63          	bgeu	a0,a5,498c <memcpy+0x16a>
    497c:	0005c603          	lbu	a2,0(a1)
    4980:	0585                	addi	a1,a1,1
    4982:	0685                	addi	a3,a3,1
    4984:	fec68fa3          	sb	a2,-1(a3)
    4988:	feb81ae3          	bne	a6,a1,497c <memcpy+0x15a>
    498c:	85c2                	mv	a1,a6
    498e:	bd45                	j	483e <memcpy+0x1c>

00004990 <_malloc_trim_r>:
    4990:	1101                	addi	sp,sp,-32
    4992:	c84a                	sw	s2,16(sp)
    4994:	10000937          	lui	s2,0x10000
    4998:	cc22                	sw	s0,24(sp)
    499a:	ca26                	sw	s1,20(sp)
    499c:	c64e                	sw	s3,12(sp)
    499e:	842e                	mv	s0,a1
    49a0:	ce06                	sw	ra,28(sp)
    49a2:	89aa                	mv	s3,a0
    49a4:	04090913          	addi	s2,s2,64 # 10000040 <__malloc_av_>
    49a8:	39b5                	jal	4624 <__malloc_lock>
    49aa:	00892783          	lw	a5,8(s2)
    49ae:	6705                	lui	a4,0x1
    49b0:	43c4                	lw	s1,4(a5)
    49b2:	98f1                	andi	s1,s1,-4
    49b4:	7f048793          	addi	a5,s1,2032
    49b8:	7ff78793          	addi	a5,a5,2047
    49bc:	40878433          	sub	s0,a5,s0
    49c0:	8031                	srli	s0,s0,0xc
    49c2:	147d                	addi	s0,s0,-1
    49c4:	0432                	slli	s0,s0,0xc
    49c6:	00e44a63          	blt	s0,a4,49da <_malloc_trim_r+0x4a>
    49ca:	4581                	li	a1,0
    49cc:	854e                	mv	a0,s3
    49ce:	3959                	jal	4664 <_sbrk_r>
    49d0:	00892783          	lw	a5,8(s2)
    49d4:	97a6                	add	a5,a5,s1
    49d6:	00f50c63          	beq	a0,a5,49ee <_malloc_trim_r+0x5e>
    49da:	854e                	mv	a0,s3
    49dc:	31a9                	jal	4626 <__malloc_unlock>
    49de:	40f2                	lw	ra,28(sp)
    49e0:	4462                	lw	s0,24(sp)
    49e2:	44d2                	lw	s1,20(sp)
    49e4:	4942                	lw	s2,16(sp)
    49e6:	49b2                	lw	s3,12(sp)
    49e8:	4501                	li	a0,0
    49ea:	6105                	addi	sp,sp,32
    49ec:	8082                	ret
    49ee:	408005b3          	neg	a1,s0
    49f2:	854e                	mv	a0,s3
    49f4:	3985                	jal	4664 <_sbrk_r>
    49f6:	57fd                	li	a5,-1
    49f8:	02f50963          	beq	a0,a5,4a2a <_malloc_trim_r+0x9a>
    49fc:	10007737          	lui	a4,0x10007
    4a00:	00892683          	lw	a3,8(s2)
    4a04:	95072783          	lw	a5,-1712(a4) # 10006950 <__malloc_current_mallinfo>
    4a08:	8c81                	sub	s1,s1,s0
    4a0a:	0014e493          	ori	s1,s1,1
    4a0e:	854e                	mv	a0,s3
    4a10:	8f81                	sub	a5,a5,s0
    4a12:	c2c4                	sw	s1,4(a3)
    4a14:	94f72823          	sw	a5,-1712(a4)
    4a18:	3139                	jal	4626 <__malloc_unlock>
    4a1a:	40f2                	lw	ra,28(sp)
    4a1c:	4462                	lw	s0,24(sp)
    4a1e:	44d2                	lw	s1,20(sp)
    4a20:	4942                	lw	s2,16(sp)
    4a22:	49b2                	lw	s3,12(sp)
    4a24:	4505                	li	a0,1
    4a26:	6105                	addi	sp,sp,32
    4a28:	8082                	ret
    4a2a:	4581                	li	a1,0
    4a2c:	854e                	mv	a0,s3
    4a2e:	391d                	jal	4664 <_sbrk_r>
    4a30:	00892703          	lw	a4,8(s2)
    4a34:	46bd                	li	a3,15
    4a36:	40e507b3          	sub	a5,a0,a4
    4a3a:	faf6d0e3          	bge	a3,a5,49da <_malloc_trim_r+0x4a>
    4a3e:	100006b7          	lui	a3,0x10000
    4a42:	5746a603          	lw	a2,1396(a3) # 10000574 <__malloc_sbrk_base>
    4a46:	0017e793          	ori	a5,a5,1
    4a4a:	100076b7          	lui	a3,0x10007
    4a4e:	8d11                	sub	a0,a0,a2
    4a50:	c35c                	sw	a5,4(a4)
    4a52:	94a6a823          	sw	a0,-1712(a3) # 10006950 <__malloc_current_mallinfo>
    4a56:	b751                	j	49da <_malloc_trim_r+0x4a>

00004a58 <_free_r>:
    4a58:	c1e5                	beqz	a1,4b38 <_free_r+0xe0>
    4a5a:	1101                	addi	sp,sp,-32
    4a5c:	cc22                	sw	s0,24(sp)
    4a5e:	c62e                	sw	a1,12(sp)
    4a60:	842a                	mv	s0,a0
    4a62:	ce06                	sw	ra,28(sp)
    4a64:	36c1                	jal	4624 <__malloc_lock>
    4a66:	45b2                	lw	a1,12(sp)
    4a68:	10000837          	lui	a6,0x10000
    4a6c:	04080813          	addi	a6,a6,64 # 10000040 <__malloc_av_>
    4a70:	ffc5a503          	lw	a0,-4(a1)
    4a74:	ff858713          	addi	a4,a1,-8
    4a78:	00882883          	lw	a7,8(a6)
    4a7c:	ffe57793          	andi	a5,a0,-2
    4a80:	00f70633          	add	a2,a4,a5
    4a84:	4254                	lw	a3,4(a2)
    4a86:	00157313          	andi	t1,a0,1
    4a8a:	9af1                	andi	a3,a3,-4
    4a8c:	12c88063          	beq	a7,a2,4bac <_free_r+0x154>
    4a90:	c254                	sw	a3,4(a2)
    4a92:	00d608b3          	add	a7,a2,a3
    4a96:	0048a883          	lw	a7,4(a7)
    4a9a:	0018f893          	andi	a7,a7,1
    4a9e:	06031863          	bnez	t1,4b0e <_free_r+0xb6>
    4aa2:	ff85a303          	lw	t1,-8(a1)
    4aa6:	100005b7          	lui	a1,0x10000
    4aaa:	04858593          	addi	a1,a1,72 # 10000048 <__malloc_av_+0x8>
    4aae:	40670733          	sub	a4,a4,t1
    4ab2:	4708                	lw	a0,8(a4)
    4ab4:	979a                	add	a5,a5,t1
    4ab6:	0cb50e63          	beq	a0,a1,4b92 <_free_r+0x13a>
    4aba:	00c72303          	lw	t1,12(a4)
    4abe:	00652623          	sw	t1,12(a0)
    4ac2:	00a32423          	sw	a0,8(t1)
    4ac6:	10088e63          	beqz	a7,4be2 <_free_r+0x18a>
    4aca:	0017e693          	ori	a3,a5,1
    4ace:	c354                	sw	a3,4(a4)
    4ad0:	c21c                	sw	a5,0(a2)
    4ad2:	1ff00693          	li	a3,511
    4ad6:	06f6eb63          	bltu	a3,a5,4b4c <_free_r+0xf4>
    4ada:	ff87f693          	andi	a3,a5,-8
    4ade:	06a1                	addi	a3,a3,8
    4ae0:	00482583          	lw	a1,4(a6)
    4ae4:	96c2                	add	a3,a3,a6
    4ae6:	4290                	lw	a2,0(a3)
    4ae8:	0057d513          	srli	a0,a5,0x5
    4aec:	4785                	li	a5,1
    4aee:	00a797b3          	sll	a5,a5,a0
    4af2:	8fcd                	or	a5,a5,a1
    4af4:	ff868593          	addi	a1,a3,-8
    4af8:	c710                	sw	a2,8(a4)
    4afa:	c74c                	sw	a1,12(a4)
    4afc:	00f82223          	sw	a5,4(a6)
    4b00:	c298                	sw	a4,0(a3)
    4b02:	c658                	sw	a4,12(a2)
    4b04:	8522                	mv	a0,s0
    4b06:	4462                	lw	s0,24(sp)
    4b08:	40f2                	lw	ra,28(sp)
    4b0a:	6105                	addi	sp,sp,32
    4b0c:	be29                	j	4626 <__malloc_unlock>
    4b0e:	02089663          	bnez	a7,4b3a <_free_r+0xe2>
    4b12:	100005b7          	lui	a1,0x10000
    4b16:	97b6                	add	a5,a5,a3
    4b18:	04858593          	addi	a1,a1,72 # 10000048 <__malloc_av_+0x8>
    4b1c:	4614                	lw	a3,8(a2)
    4b1e:	0017e893          	ori	a7,a5,1
    4b22:	00f70533          	add	a0,a4,a5
    4b26:	0eb68a63          	beq	a3,a1,4c1a <_free_r+0x1c2>
    4b2a:	4650                	lw	a2,12(a2)
    4b2c:	c6d0                	sw	a2,12(a3)
    4b2e:	c614                	sw	a3,8(a2)
    4b30:	01172223          	sw	a7,4(a4)
    4b34:	c11c                	sw	a5,0(a0)
    4b36:	bf71                	j	4ad2 <_free_r+0x7a>
    4b38:	8082                	ret
    4b3a:	00156513          	ori	a0,a0,1
    4b3e:	fea5ae23          	sw	a0,-4(a1)
    4b42:	c21c                	sw	a5,0(a2)
    4b44:	1ff00693          	li	a3,511
    4b48:	f8f6f9e3          	bgeu	a3,a5,4ada <_free_r+0x82>
    4b4c:	0097d693          	srli	a3,a5,0x9
    4b50:	4611                	li	a2,4
    4b52:	08d66a63          	bltu	a2,a3,4be6 <_free_r+0x18e>
    4b56:	0067d693          	srli	a3,a5,0x6
    4b5a:	03968593          	addi	a1,a3,57
    4b5e:	058e                	slli	a1,a1,0x3
    4b60:	03868613          	addi	a2,a3,56
    4b64:	95c2                	add	a1,a1,a6
    4b66:	4194                	lw	a3,0(a1)
    4b68:	15e1                	addi	a1,a1,-8
    4b6a:	00d59663          	bne	a1,a3,4b76 <_free_r+0x11e>
    4b6e:	a0c1                	j	4c2e <_free_r+0x1d6>
    4b70:	4694                	lw	a3,8(a3)
    4b72:	00d58663          	beq	a1,a3,4b7e <_free_r+0x126>
    4b76:	42d0                	lw	a2,4(a3)
    4b78:	9a71                	andi	a2,a2,-4
    4b7a:	fec7ebe3          	bltu	a5,a2,4b70 <_free_r+0x118>
    4b7e:	46cc                	lw	a1,12(a3)
    4b80:	c74c                	sw	a1,12(a4)
    4b82:	c714                	sw	a3,8(a4)
    4b84:	8522                	mv	a0,s0
    4b86:	4462                	lw	s0,24(sp)
    4b88:	40f2                	lw	ra,28(sp)
    4b8a:	c598                	sw	a4,8(a1)
    4b8c:	c6d8                	sw	a4,12(a3)
    4b8e:	6105                	addi	sp,sp,32
    4b90:	bc59                	j	4626 <__malloc_unlock>
    4b92:	06089963          	bnez	a7,4c04 <_free_r+0x1ac>
    4b96:	464c                	lw	a1,12(a2)
    4b98:	4610                	lw	a2,8(a2)
    4b9a:	96be                	add	a3,a3,a5
    4b9c:	0016e793          	ori	a5,a3,1
    4ba0:	c64c                	sw	a1,12(a2)
    4ba2:	c590                	sw	a2,8(a1)
    4ba4:	c35c                	sw	a5,4(a4)
    4ba6:	9736                	add	a4,a4,a3
    4ba8:	c314                	sw	a3,0(a4)
    4baa:	bfa9                	j	4b04 <_free_r+0xac>
    4bac:	96be                	add	a3,a3,a5
    4bae:	00031a63          	bnez	t1,4bc2 <_free_r+0x16a>
    4bb2:	ff85a783          	lw	a5,-8(a1)
    4bb6:	8f1d                	sub	a4,a4,a5
    4bb8:	4710                	lw	a2,8(a4)
    4bba:	96be                	add	a3,a3,a5
    4bbc:	475c                	lw	a5,12(a4)
    4bbe:	c65c                	sw	a5,12(a2)
    4bc0:	c790                	sw	a2,8(a5)
    4bc2:	100007b7          	lui	a5,0x10000
    4bc6:	0016e613          	ori	a2,a3,1
    4bca:	5787a783          	lw	a5,1400(a5) # 10000578 <__malloc_trim_threshold>
    4bce:	c350                	sw	a2,4(a4)
    4bd0:	00e82423          	sw	a4,8(a6)
    4bd4:	f2f6e8e3          	bltu	a3,a5,4b04 <_free_r+0xac>
    4bd8:	85c1a583          	lw	a1,-1956(gp) # 100005d0 <__malloc_top_pad>
    4bdc:	8522                	mv	a0,s0
    4bde:	3b4d                	jal	4990 <_malloc_trim_r>
    4be0:	b715                	j	4b04 <_free_r+0xac>
    4be2:	97b6                	add	a5,a5,a3
    4be4:	bf25                	j	4b1c <_free_r+0xc4>
    4be6:	4651                	li	a2,20
    4be8:	02d67363          	bgeu	a2,a3,4c0e <_free_r+0x1b6>
    4bec:	05400613          	li	a2,84
    4bf0:	04d66963          	bltu	a2,a3,4c42 <_free_r+0x1ea>
    4bf4:	00c7d693          	srli	a3,a5,0xc
    4bf8:	06f68593          	addi	a1,a3,111
    4bfc:	058e                	slli	a1,a1,0x3
    4bfe:	06e68613          	addi	a2,a3,110
    4c02:	b78d                	j	4b64 <_free_r+0x10c>
    4c04:	0017e693          	ori	a3,a5,1
    4c08:	c354                	sw	a3,4(a4)
    4c0a:	c21c                	sw	a5,0(a2)
    4c0c:	bde5                	j	4b04 <_free_r+0xac>
    4c0e:	05c68593          	addi	a1,a3,92
    4c12:	058e                	slli	a1,a1,0x3
    4c14:	05b68613          	addi	a2,a3,91
    4c18:	b7b1                	j	4b64 <_free_r+0x10c>
    4c1a:	00e82a23          	sw	a4,20(a6)
    4c1e:	00e82823          	sw	a4,16(a6)
    4c22:	c74c                	sw	a1,12(a4)
    4c24:	c70c                	sw	a1,8(a4)
    4c26:	01172223          	sw	a7,4(a4)
    4c2a:	c11c                	sw	a5,0(a0)
    4c2c:	bde1                	j	4b04 <_free_r+0xac>
    4c2e:	00482503          	lw	a0,4(a6)
    4c32:	8609                	srai	a2,a2,0x2
    4c34:	4785                	li	a5,1
    4c36:	00c797b3          	sll	a5,a5,a2
    4c3a:	8fc9                	or	a5,a5,a0
    4c3c:	00f82223          	sw	a5,4(a6)
    4c40:	b781                	j	4b80 <_free_r+0x128>
    4c42:	15400613          	li	a2,340
    4c46:	00d66a63          	bltu	a2,a3,4c5a <_free_r+0x202>
    4c4a:	00f7d693          	srli	a3,a5,0xf
    4c4e:	07868593          	addi	a1,a3,120
    4c52:	058e                	slli	a1,a1,0x3
    4c54:	07768613          	addi	a2,a3,119
    4c58:	b731                	j	4b64 <_free_r+0x10c>
    4c5a:	55400513          	li	a0,1364
    4c5e:	3f800593          	li	a1,1016
    4c62:	07e00613          	li	a2,126
    4c66:	eed56fe3          	bltu	a0,a3,4b64 <_free_r+0x10c>
    4c6a:	0127d693          	srli	a3,a5,0x12
    4c6e:	07d68593          	addi	a1,a3,125
    4c72:	058e                	slli	a1,a1,0x3
    4c74:	07c68613          	addi	a2,a3,124
    4c78:	b5f5                	j	4b64 <_free_r+0x10c>

00004c7a <__fp_lock>:
    4c7a:	4501                	li	a0,0
    4c7c:	8082                	ret

00004c7e <stdio_exit_handler>:
    4c7e:	10000637          	lui	a2,0x10000
    4c82:	6595                	lui	a1,0x5
    4c84:	10000537          	lui	a0,0x10000
    4c88:	56860613          	addi	a2,a2,1384 # 10000568 <__sglue>
    4c8c:	1b458593          	addi	a1,a1,436 # 51b4 <_fclose_r>
    4c90:	44850513          	addi	a0,a0,1096 # 10000448 <_impure_data>
    4c94:	a441                	j	4f14 <_fwalk_sglue>

00004c96 <cleanup_stdio>:
    4c96:	414c                	lw	a1,4(a0)
    4c98:	1141                	addi	sp,sp,-16
    4c9a:	100077b7          	lui	a5,0x10007
    4c9e:	c422                	sw	s0,8(sp)
    4ca0:	c606                	sw	ra,12(sp)
    4ca2:	97878793          	addi	a5,a5,-1672 # 10006978 <__sf>
    4ca6:	842a                	mv	s0,a0
    4ca8:	00f58363          	beq	a1,a5,4cae <cleanup_stdio+0x18>
    4cac:	2321                	jal	51b4 <_fclose_r>
    4cae:	440c                	lw	a1,8(s0)
    4cb0:	100077b7          	lui	a5,0x10007
    4cb4:	9e078793          	addi	a5,a5,-1568 # 100069e0 <__sf+0x68>
    4cb8:	00f58463          	beq	a1,a5,4cc0 <cleanup_stdio+0x2a>
    4cbc:	8522                	mv	a0,s0
    4cbe:	29dd                	jal	51b4 <_fclose_r>
    4cc0:	444c                	lw	a1,12(s0)
    4cc2:	100077b7          	lui	a5,0x10007
    4cc6:	a4878793          	addi	a5,a5,-1464 # 10006a48 <__sf+0xd0>
    4cca:	00f58763          	beq	a1,a5,4cd8 <cleanup_stdio+0x42>
    4cce:	8522                	mv	a0,s0
    4cd0:	4422                	lw	s0,8(sp)
    4cd2:	40b2                	lw	ra,12(sp)
    4cd4:	0141                	addi	sp,sp,16
    4cd6:	a9f9                	j	51b4 <_fclose_r>
    4cd8:	40b2                	lw	ra,12(sp)
    4cda:	4422                	lw	s0,8(sp)
    4cdc:	0141                	addi	sp,sp,16
    4cde:	8082                	ret

00004ce0 <__fp_unlock>:
    4ce0:	4501                	li	a0,0
    4ce2:	8082                	ret

00004ce4 <global_stdio_init.part.0>:
    4ce4:	1101                	addi	sp,sp,-32
    4ce6:	6795                	lui	a5,0x5
    4ce8:	cc22                	sw	s0,24(sp)
    4cea:	c7e78793          	addi	a5,a5,-898 # 4c7e <stdio_exit_handler>
    4cee:	10007437          	lui	s0,0x10007
    4cf2:	10007537          	lui	a0,0x10007
    4cf6:	97840413          	addi	s0,s0,-1672 # 10006978 <__sf>
    4cfa:	ce06                	sw	ra,28(sp)
    4cfc:	ca26                	sw	s1,20(sp)
    4cfe:	c84a                	sw	s2,16(sp)
    4d00:	c64e                	sw	s3,12(sp)
    4d02:	c452                	sw	s4,8(sp)
    4d04:	86f1a023          	sw	a5,-1952(gp) # 100005d4 <__stdio_exit_handler>
    4d08:	4621                	li	a2,8
    4d0a:	4791                	li	a5,4
    4d0c:	4581                	li	a1,0
    4d0e:	9d450513          	addi	a0,a0,-1580 # 100069d4 <__sf+0x5c>
    4d12:	c45c                	sw	a5,12(s0)
    4d14:	00042023          	sw	zero,0(s0)
    4d18:	00042223          	sw	zero,4(s0)
    4d1c:	00042423          	sw	zero,8(s0)
    4d20:	06042223          	sw	zero,100(s0)
    4d24:	00042823          	sw	zero,16(s0)
    4d28:	00042a23          	sw	zero,20(s0)
    4d2c:	00042c23          	sw	zero,24(s0)
    4d30:	32b5                	jal	469c <memset>
    4d32:	6a15                	lui	s4,0x5
    4d34:	6995                	lui	s3,0x5
    4d36:	6915                	lui	s2,0x5
    4d38:	6495                	lui	s1,0x5
    4d3a:	10007537          	lui	a0,0x10007
    4d3e:	67c1                	lui	a5,0x10
    4d40:	f86a0a13          	addi	s4,s4,-122 # 4f86 <__sread>
    4d44:	fc098993          	addi	s3,s3,-64 # 4fc0 <__swrite>
    4d48:	01090913          	addi	s2,s2,16 # 5010 <__sseek>
    4d4c:	04c48493          	addi	s1,s1,76 # 504c <__sclose>
    4d50:	07a5                	addi	a5,a5,9 # 10009 <_data_load_start+0xa6e1>
    4d52:	4621                	li	a2,8
    4d54:	4581                	li	a1,0
    4d56:	a3c50513          	addi	a0,a0,-1476 # 10006a3c <__sf+0xc4>
    4d5a:	d87c                	sw	a5,116(s0)
    4d5c:	03442023          	sw	s4,32(s0)
    4d60:	03342223          	sw	s3,36(s0)
    4d64:	03242423          	sw	s2,40(s0)
    4d68:	d444                	sw	s1,44(s0)
    4d6a:	cc40                	sw	s0,28(s0)
    4d6c:	06042423          	sw	zero,104(s0)
    4d70:	06042623          	sw	zero,108(s0)
    4d74:	06042823          	sw	zero,112(s0)
    4d78:	0c042623          	sw	zero,204(s0)
    4d7c:	06042c23          	sw	zero,120(s0)
    4d80:	06042e23          	sw	zero,124(s0)
    4d84:	08042023          	sw	zero,128(s0)
    4d88:	3a11                	jal	469c <memset>
    4d8a:	10007737          	lui	a4,0x10007
    4d8e:	10007537          	lui	a0,0x10007
    4d92:	000207b7          	lui	a5,0x20
    4d96:	07c9                	addi	a5,a5,18 # 20012 <_data_load_start+0x1a6ea>
    4d98:	9e070713          	addi	a4,a4,-1568 # 100069e0 <__sf+0x68>
    4d9c:	aa450513          	addi	a0,a0,-1372 # 10006aa4 <__sf+0x12c>
    4da0:	4621                	li	a2,8
    4da2:	4581                	li	a1,0
    4da4:	09442423          	sw	s4,136(s0)
    4da8:	09342623          	sw	s3,140(s0)
    4dac:	09242823          	sw	s2,144(s0)
    4db0:	08942a23          	sw	s1,148(s0)
    4db4:	0cf42e23          	sw	a5,220(s0)
    4db8:	0c042823          	sw	zero,208(s0)
    4dbc:	0c042a23          	sw	zero,212(s0)
    4dc0:	0c042c23          	sw	zero,216(s0)
    4dc4:	12042a23          	sw	zero,308(s0)
    4dc8:	0e042023          	sw	zero,224(s0)
    4dcc:	0e042223          	sw	zero,228(s0)
    4dd0:	0e042423          	sw	zero,232(s0)
    4dd4:	08e42223          	sw	a4,132(s0)
    4dd8:	30d1                	jal	469c <memset>
    4dda:	100077b7          	lui	a5,0x10007
    4dde:	a4878793          	addi	a5,a5,-1464 # 10006a48 <__sf+0xd0>
    4de2:	0f442823          	sw	s4,240(s0)
    4de6:	0f342a23          	sw	s3,244(s0)
    4dea:	0f242c23          	sw	s2,248(s0)
    4dee:	0e942e23          	sw	s1,252(s0)
    4df2:	40f2                	lw	ra,28(sp)
    4df4:	0ef42623          	sw	a5,236(s0)
    4df8:	4462                	lw	s0,24(sp)
    4dfa:	44d2                	lw	s1,20(sp)
    4dfc:	4942                	lw	s2,16(sp)
    4dfe:	49b2                	lw	s3,12(sp)
    4e00:	4a22                	lw	s4,8(sp)
    4e02:	6105                	addi	sp,sp,32
    4e04:	8082                	ret

00004e06 <__sfp>:
    4e06:	8601a783          	lw	a5,-1952(gp) # 100005d4 <__stdio_exit_handler>
    4e0a:	1101                	addi	sp,sp,-32
    4e0c:	ca26                	sw	s1,20(sp)
    4e0e:	ce06                	sw	ra,28(sp)
    4e10:	cc22                	sw	s0,24(sp)
    4e12:	84aa                	mv	s1,a0
    4e14:	cbd5                	beqz	a5,4ec8 <__sfp+0xc2>
    4e16:	10000837          	lui	a6,0x10000
    4e1a:	56880813          	addi	a6,a6,1384 # 10000568 <__sglue>
    4e1e:	56fd                	li	a3,-1
    4e20:	00482783          	lw	a5,4(a6)
    4e24:	17fd                	addi	a5,a5,-1
    4e26:	0607c163          	bltz	a5,4e88 <__sfp+0x82>
    4e2a:	00882403          	lw	s0,8(a6)
    4e2e:	a029                	j	4e38 <__sfp+0x32>
    4e30:	06840413          	addi	s0,s0,104
    4e34:	04d78a63          	beq	a5,a3,4e88 <__sfp+0x82>
    4e38:	00c41703          	lh	a4,12(s0)
    4e3c:	17fd                	addi	a5,a5,-1
    4e3e:	fb6d                	bnez	a4,4e30 <__sfp+0x2a>
    4e40:	77c1                	lui	a5,0xffff0
    4e42:	0785                	addi	a5,a5,1 # ffff0001 <_stack_top+0xeffe0001>
    4e44:	c45c                	sw	a5,12(s0)
    4e46:	06042223          	sw	zero,100(s0)
    4e4a:	00042023          	sw	zero,0(s0)
    4e4e:	00042423          	sw	zero,8(s0)
    4e52:	00042223          	sw	zero,4(s0)
    4e56:	00042823          	sw	zero,16(s0)
    4e5a:	00042a23          	sw	zero,20(s0)
    4e5e:	00042c23          	sw	zero,24(s0)
    4e62:	4621                	li	a2,8
    4e64:	4581                	li	a1,0
    4e66:	05c40513          	addi	a0,s0,92
    4e6a:	380d                	jal	469c <memset>
    4e6c:	02042823          	sw	zero,48(s0)
    4e70:	02042a23          	sw	zero,52(s0)
    4e74:	04042223          	sw	zero,68(s0)
    4e78:	04042423          	sw	zero,72(s0)
    4e7c:	40f2                	lw	ra,28(sp)
    4e7e:	8522                	mv	a0,s0
    4e80:	4462                	lw	s0,24(sp)
    4e82:	44d2                	lw	s1,20(sp)
    4e84:	6105                	addi	sp,sp,32
    4e86:	8082                	ret
    4e88:	00082403          	lw	s0,0(a6)
    4e8c:	c019                	beqz	s0,4e92 <__sfp+0x8c>
    4e8e:	8822                	mv	a6,s0
    4e90:	bf41                	j	4e20 <__sfp+0x1a>
    4e92:	1ac00593          	li	a1,428
    4e96:	8526                	mv	a0,s1
    4e98:	c642                	sw	a6,12(sp)
    4e9a:	97eff0ef          	jal	4018 <_malloc_r>
    4e9e:	4832                	lw	a6,12(sp)
    4ea0:	842a                	mv	s0,a0
    4ea2:	c50d                	beqz	a0,4ecc <__sfp+0xc6>
    4ea4:	4791                	li	a5,4
    4ea6:	c15c                	sw	a5,4(a0)
    4ea8:	0531                	addi	a0,a0,12
    4eaa:	00042023          	sw	zero,0(s0)
    4eae:	c408                	sw	a0,8(s0)
    4eb0:	1a000613          	li	a2,416
    4eb4:	4581                	li	a1,0
    4eb6:	c642                	sw	a6,12(sp)
    4eb8:	fe4ff0ef          	jal	469c <memset>
    4ebc:	4832                	lw	a6,12(sp)
    4ebe:	56fd                	li	a3,-1
    4ec0:	00882023          	sw	s0,0(a6)
    4ec4:	8822                	mv	a6,s0
    4ec6:	bfa9                	j	4e20 <__sfp+0x1a>
    4ec8:	3d31                	jal	4ce4 <global_stdio_init.part.0>
    4eca:	b7b1                	j	4e16 <__sfp+0x10>
    4ecc:	00082023          	sw	zero,0(a6)
    4ed0:	47b1                	li	a5,12
    4ed2:	c09c                	sw	a5,0(s1)
    4ed4:	b765                	j	4e7c <__sfp+0x76>

00004ed6 <__sinit>:
    4ed6:	595c                	lw	a5,52(a0)
    4ed8:	c391                	beqz	a5,4edc <__sinit+0x6>
    4eda:	8082                	ret
    4edc:	6795                	lui	a5,0x5
    4ede:	8601a703          	lw	a4,-1952(gp) # 100005d4 <__stdio_exit_handler>
    4ee2:	c9678793          	addi	a5,a5,-874 # 4c96 <cleanup_stdio>
    4ee6:	d95c                	sw	a5,52(a0)
    4ee8:	fb6d                	bnez	a4,4eda <__sinit+0x4>
    4eea:	bbed                	j	4ce4 <global_stdio_init.part.0>

00004eec <__sfp_lock_acquire>:
    4eec:	8082                	ret

00004eee <__sfp_lock_release>:
    4eee:	8082                	ret

00004ef0 <__fp_lock_all>:
    4ef0:	10000637          	lui	a2,0x10000
    4ef4:	6595                	lui	a1,0x5
    4ef6:	56860613          	addi	a2,a2,1384 # 10000568 <__sglue>
    4efa:	c7a58593          	addi	a1,a1,-902 # 4c7a <__fp_lock>
    4efe:	4501                	li	a0,0
    4f00:	a811                	j	4f14 <_fwalk_sglue>

00004f02 <__fp_unlock_all>:
    4f02:	10000637          	lui	a2,0x10000
    4f06:	6595                	lui	a1,0x5
    4f08:	56860613          	addi	a2,a2,1384 # 10000568 <__sglue>
    4f0c:	ce058593          	addi	a1,a1,-800 # 4ce0 <__fp_unlock>
    4f10:	4501                	li	a0,0
    4f12:	a009                	j	4f14 <_fwalk_sglue>

00004f14 <_fwalk_sglue>:
    4f14:	7179                	addi	sp,sp,-48
    4f16:	d04a                	sw	s2,32(sp)
    4f18:	ce4e                	sw	s3,28(sp)
    4f1a:	cc52                	sw	s4,24(sp)
    4f1c:	ca56                	sw	s5,20(sp)
    4f1e:	c85a                	sw	s6,16(sp)
    4f20:	c65e                	sw	s7,12(sp)
    4f22:	d606                	sw	ra,44(sp)
    4f24:	d422                	sw	s0,40(sp)
    4f26:	d226                	sw	s1,36(sp)
    4f28:	8ab2                	mv	s5,a2
    4f2a:	8b2a                	mv	s6,a0
    4f2c:	8bae                	mv	s7,a1
    4f2e:	4a01                	li	s4,0
    4f30:	4985                	li	s3,1
    4f32:	597d                	li	s2,-1
    4f34:	004aa483          	lw	s1,4(s5)
    4f38:	14fd                	addi	s1,s1,-1
    4f3a:	0204c663          	bltz	s1,4f66 <_fwalk_sglue+0x52>
    4f3e:	008aa403          	lw	s0,8(s5)
    4f42:	00c45783          	lhu	a5,12(s0)
    4f46:	00f9fb63          	bgeu	s3,a5,4f5c <_fwalk_sglue+0x48>
    4f4a:	00e41783          	lh	a5,14(s0)
    4f4e:	85a2                	mv	a1,s0
    4f50:	855a                	mv	a0,s6
    4f52:	01278563          	beq	a5,s2,4f5c <_fwalk_sglue+0x48>
    4f56:	9b82                	jalr	s7
    4f58:	00aa6a33          	or	s4,s4,a0
    4f5c:	14fd                	addi	s1,s1,-1
    4f5e:	06840413          	addi	s0,s0,104
    4f62:	ff2490e3          	bne	s1,s2,4f42 <_fwalk_sglue+0x2e>
    4f66:	000aaa83          	lw	s5,0(s5)
    4f6a:	fc0a95e3          	bnez	s5,4f34 <_fwalk_sglue+0x20>
    4f6e:	50b2                	lw	ra,44(sp)
    4f70:	5422                	lw	s0,40(sp)
    4f72:	5492                	lw	s1,36(sp)
    4f74:	5902                	lw	s2,32(sp)
    4f76:	49f2                	lw	s3,28(sp)
    4f78:	4ad2                	lw	s5,20(sp)
    4f7a:	4b42                	lw	s6,16(sp)
    4f7c:	4bb2                	lw	s7,12(sp)
    4f7e:	8552                	mv	a0,s4
    4f80:	4a62                	lw	s4,24(sp)
    4f82:	6145                	addi	sp,sp,48
    4f84:	8082                	ret

00004f86 <__sread>:
    4f86:	1141                	addi	sp,sp,-16
    4f88:	c422                	sw	s0,8(sp)
    4f8a:	842e                	mv	s0,a1
    4f8c:	00e59583          	lh	a1,14(a1)
    4f90:	c606                	sw	ra,12(sp)
    4f92:	227d                	jal	5140 <_read_r>
    4f94:	00054963          	bltz	a0,4fa6 <__sread+0x20>
    4f98:	483c                	lw	a5,80(s0)
    4f9a:	40b2                	lw	ra,12(sp)
    4f9c:	97aa                	add	a5,a5,a0
    4f9e:	c83c                	sw	a5,80(s0)
    4fa0:	4422                	lw	s0,8(sp)
    4fa2:	0141                	addi	sp,sp,16
    4fa4:	8082                	ret
    4fa6:	00c45783          	lhu	a5,12(s0)
    4faa:	777d                	lui	a4,0xfffff
    4fac:	177d                	addi	a4,a4,-1 # ffffefff <_stack_top+0xeffeefff>
    4fae:	8ff9                	and	a5,a5,a4
    4fb0:	40b2                	lw	ra,12(sp)
    4fb2:	00f41623          	sh	a5,12(s0)
    4fb6:	4422                	lw	s0,8(sp)
    4fb8:	0141                	addi	sp,sp,16
    4fba:	8082                	ret

00004fbc <__seofread>:
    4fbc:	4501                	li	a0,0
    4fbe:	8082                	ret

00004fc0 <__swrite>:
    4fc0:	00c59783          	lh	a5,12(a1)
    4fc4:	1101                	addi	sp,sp,-32
    4fc6:	8336                	mv	t1,a3
    4fc8:	ce06                	sw	ra,28(sp)
    4fca:	1007f693          	andi	a3,a5,256
    4fce:	872e                	mv	a4,a1
    4fd0:	88b2                	mv	a7,a2
    4fd2:	882a                	mv	a6,a0
    4fd4:	ee91                	bnez	a3,4ff0 <__swrite+0x30>
    4fd6:	76fd                	lui	a3,0xfffff
    4fd8:	16fd                	addi	a3,a3,-1 # ffffefff <_stack_top+0xeffeefff>
    4fda:	40f2                	lw	ra,28(sp)
    4fdc:	8ff5                	and	a5,a5,a3
    4fde:	00e71583          	lh	a1,14(a4)
    4fe2:	00f71623          	sh	a5,12(a4)
    4fe6:	869a                	mv	a3,t1
    4fe8:	8646                	mv	a2,a7
    4fea:	8542                	mv	a0,a6
    4fec:	6105                	addi	sp,sp,32
    4fee:	a271                	j	517a <_write_r>
    4ff0:	00e59583          	lh	a1,14(a1)
    4ff4:	c432                	sw	a2,8(sp)
    4ff6:	4689                	li	a3,2
    4ff8:	4601                	li	a2,0
    4ffa:	c61a                	sw	t1,12(sp)
    4ffc:	c03a                	sw	a4,0(sp)
    4ffe:	c22a                	sw	a0,4(sp)
    5000:	2219                	jal	5106 <_lseek_r>
    5002:	4702                	lw	a4,0(sp)
    5004:	4332                	lw	t1,12(sp)
    5006:	48a2                	lw	a7,8(sp)
    5008:	00c71783          	lh	a5,12(a4)
    500c:	4812                	lw	a6,4(sp)
    500e:	b7e1                	j	4fd6 <__swrite+0x16>

00005010 <__sseek>:
    5010:	1141                	addi	sp,sp,-16
    5012:	c422                	sw	s0,8(sp)
    5014:	842e                	mv	s0,a1
    5016:	00e59583          	lh	a1,14(a1)
    501a:	c606                	sw	ra,12(sp)
    501c:	20ed                	jal	5106 <_lseek_r>
    501e:	577d                	li	a4,-1
    5020:	00c41783          	lh	a5,12(s0)
    5024:	00e50b63          	beq	a0,a4,503a <__sseek+0x2a>
    5028:	6705                	lui	a4,0x1
    502a:	8fd9                	or	a5,a5,a4
    502c:	40b2                	lw	ra,12(sp)
    502e:	c828                	sw	a0,80(s0)
    5030:	00f41623          	sh	a5,12(s0)
    5034:	4422                	lw	s0,8(sp)
    5036:	0141                	addi	sp,sp,16
    5038:	8082                	ret
    503a:	777d                	lui	a4,0xfffff
    503c:	972a                	add	a4,a4,a0
    503e:	8ff9                	and	a5,a5,a4
    5040:	40b2                	lw	ra,12(sp)
    5042:	00f41623          	sh	a5,12(s0)
    5046:	4422                	lw	s0,8(sp)
    5048:	0141                	addi	sp,sp,16
    504a:	8082                	ret

0000504c <__sclose>:
    504c:	00e59583          	lh	a1,14(a1)
    5050:	a009                	j	5052 <_close_r>

00005052 <_close_r>:
    5052:	1141                	addi	sp,sp,-16
    5054:	c422                	sw	s0,8(sp)
    5056:	c226                	sw	s1,4(sp)
    5058:	84aa                	mv	s1,a0
    505a:	852e                	mv	a0,a1
    505c:	c606                	sw	ra,12(sp)
    505e:	8601a223          	sw	zero,-1948(gp) # 100005d8 <errno>
    5062:	21a1                	jal	54aa <_close>
    5064:	57fd                	li	a5,-1
    5066:	00f50763          	beq	a0,a5,5074 <_close_r+0x22>
    506a:	40b2                	lw	ra,12(sp)
    506c:	4422                	lw	s0,8(sp)
    506e:	4492                	lw	s1,4(sp)
    5070:	0141                	addi	sp,sp,16
    5072:	8082                	ret
    5074:	8641a783          	lw	a5,-1948(gp) # 100005d8 <errno>
    5078:	dbed                	beqz	a5,506a <_close_r+0x18>
    507a:	40b2                	lw	ra,12(sp)
    507c:	4422                	lw	s0,8(sp)
    507e:	c09c                	sw	a5,0(s1)
    5080:	4492                	lw	s1,4(sp)
    5082:	0141                	addi	sp,sp,16
    5084:	8082                	ret

00005086 <_reclaim_reent>:
    5086:	100007b7          	lui	a5,0x10000
    508a:	57c7a783          	lw	a5,1404(a5) # 1000057c <_impure_ptr>
    508e:	06a78b63          	beq	a5,a0,5104 <_reclaim_reent+0x7e>
    5092:	416c                	lw	a1,68(a0)
    5094:	1101                	addi	sp,sp,-32
    5096:	ca26                	sw	s1,20(sp)
    5098:	ce06                	sw	ra,28(sp)
    509a:	cc22                	sw	s0,24(sp)
    509c:	84aa                	mv	s1,a0
    509e:	c59d                	beqz	a1,50cc <_reclaim_reent+0x46>
    50a0:	c84a                	sw	s2,16(sp)
    50a2:	c64e                	sw	s3,12(sp)
    50a4:	4901                	li	s2,0
    50a6:	08000993          	li	s3,128
    50aa:	012587b3          	add	a5,a1,s2
    50ae:	4380                	lw	s0,0(a5)
    50b0:	c419                	beqz	s0,50be <_reclaim_reent+0x38>
    50b2:	85a2                	mv	a1,s0
    50b4:	4000                	lw	s0,0(s0)
    50b6:	8526                	mv	a0,s1
    50b8:	3245                	jal	4a58 <_free_r>
    50ba:	fc65                	bnez	s0,50b2 <_reclaim_reent+0x2c>
    50bc:	40ec                	lw	a1,68(s1)
    50be:	0911                	addi	s2,s2,4
    50c0:	ff3915e3          	bne	s2,s3,50aa <_reclaim_reent+0x24>
    50c4:	8526                	mv	a0,s1
    50c6:	3a49                	jal	4a58 <_free_r>
    50c8:	4942                	lw	s2,16(sp)
    50ca:	49b2                	lw	s3,12(sp)
    50cc:	5c8c                	lw	a1,56(s1)
    50ce:	c199                	beqz	a1,50d4 <_reclaim_reent+0x4e>
    50d0:	8526                	mv	a0,s1
    50d2:	3259                	jal	4a58 <_free_r>
    50d4:	40a0                	lw	s0,64(s1)
    50d6:	c411                	beqz	s0,50e2 <_reclaim_reent+0x5c>
    50d8:	85a2                	mv	a1,s0
    50da:	4000                	lw	s0,0(s0)
    50dc:	8526                	mv	a0,s1
    50de:	3aad                	jal	4a58 <_free_r>
    50e0:	fc65                	bnez	s0,50d8 <_reclaim_reent+0x52>
    50e2:	44ec                	lw	a1,76(s1)
    50e4:	c199                	beqz	a1,50ea <_reclaim_reent+0x64>
    50e6:	8526                	mv	a0,s1
    50e8:	3a85                	jal	4a58 <_free_r>
    50ea:	58dc                	lw	a5,52(s1)
    50ec:	c799                	beqz	a5,50fa <_reclaim_reent+0x74>
    50ee:	4462                	lw	s0,24(sp)
    50f0:	40f2                	lw	ra,28(sp)
    50f2:	8526                	mv	a0,s1
    50f4:	44d2                	lw	s1,20(sp)
    50f6:	6105                	addi	sp,sp,32
    50f8:	8782                	jr	a5
    50fa:	40f2                	lw	ra,28(sp)
    50fc:	4462                	lw	s0,24(sp)
    50fe:	44d2                	lw	s1,20(sp)
    5100:	6105                	addi	sp,sp,32
    5102:	8082                	ret
    5104:	8082                	ret

00005106 <_lseek_r>:
    5106:	1141                	addi	sp,sp,-16
    5108:	87ae                	mv	a5,a1
    510a:	c422                	sw	s0,8(sp)
    510c:	c226                	sw	s1,4(sp)
    510e:	85b2                	mv	a1,a2
    5110:	84aa                	mv	s1,a0
    5112:	8636                	mv	a2,a3
    5114:	853e                	mv	a0,a5
    5116:	c606                	sw	ra,12(sp)
    5118:	8601a223          	sw	zero,-1948(gp) # 100005d8 <errno>
    511c:	2e5d                	jal	54d2 <_lseek>
    511e:	57fd                	li	a5,-1
    5120:	00f50763          	beq	a0,a5,512e <_lseek_r+0x28>
    5124:	40b2                	lw	ra,12(sp)
    5126:	4422                	lw	s0,8(sp)
    5128:	4492                	lw	s1,4(sp)
    512a:	0141                	addi	sp,sp,16
    512c:	8082                	ret
    512e:	8641a783          	lw	a5,-1948(gp) # 100005d8 <errno>
    5132:	dbed                	beqz	a5,5124 <_lseek_r+0x1e>
    5134:	40b2                	lw	ra,12(sp)
    5136:	4422                	lw	s0,8(sp)
    5138:	c09c                	sw	a5,0(s1)
    513a:	4492                	lw	s1,4(sp)
    513c:	0141                	addi	sp,sp,16
    513e:	8082                	ret

00005140 <_read_r>:
    5140:	1141                	addi	sp,sp,-16
    5142:	87ae                	mv	a5,a1
    5144:	c422                	sw	s0,8(sp)
    5146:	c226                	sw	s1,4(sp)
    5148:	85b2                	mv	a1,a2
    514a:	84aa                	mv	s1,a0
    514c:	8636                	mv	a2,a3
    514e:	853e                	mv	a0,a5
    5150:	c606                	sw	ra,12(sp)
    5152:	8601a223          	sw	zero,-1948(gp) # 100005d8 <errno>
    5156:	2655                	jal	54fa <_read>
    5158:	57fd                	li	a5,-1
    515a:	00f50763          	beq	a0,a5,5168 <_read_r+0x28>
    515e:	40b2                	lw	ra,12(sp)
    5160:	4422                	lw	s0,8(sp)
    5162:	4492                	lw	s1,4(sp)
    5164:	0141                	addi	sp,sp,16
    5166:	8082                	ret
    5168:	8641a783          	lw	a5,-1948(gp) # 100005d8 <errno>
    516c:	dbed                	beqz	a5,515e <_read_r+0x1e>
    516e:	40b2                	lw	ra,12(sp)
    5170:	4422                	lw	s0,8(sp)
    5172:	c09c                	sw	a5,0(s1)
    5174:	4492                	lw	s1,4(sp)
    5176:	0141                	addi	sp,sp,16
    5178:	8082                	ret

0000517a <_write_r>:
    517a:	1141                	addi	sp,sp,-16
    517c:	87ae                	mv	a5,a1
    517e:	c422                	sw	s0,8(sp)
    5180:	c226                	sw	s1,4(sp)
    5182:	85b2                	mv	a1,a2
    5184:	84aa                	mv	s1,a0
    5186:	8636                	mv	a2,a3
    5188:	853e                	mv	a0,a5
    518a:	c606                	sw	ra,12(sp)
    518c:	8601a223          	sw	zero,-1948(gp) # 100005d8 <errno>
    5190:	26d5                	jal	5574 <_write>
    5192:	57fd                	li	a5,-1
    5194:	00f50763          	beq	a0,a5,51a2 <_write_r+0x28>
    5198:	40b2                	lw	ra,12(sp)
    519a:	4422                	lw	s0,8(sp)
    519c:	4492                	lw	s1,4(sp)
    519e:	0141                	addi	sp,sp,16
    51a0:	8082                	ret
    51a2:	8641a783          	lw	a5,-1948(gp) # 100005d8 <errno>
    51a6:	dbed                	beqz	a5,5198 <_write_r+0x1e>
    51a8:	40b2                	lw	ra,12(sp)
    51aa:	4422                	lw	s0,8(sp)
    51ac:	c09c                	sw	a5,0(s1)
    51ae:	4492                	lw	s1,4(sp)
    51b0:	0141                	addi	sp,sp,16
    51b2:	8082                	ret

000051b4 <_fclose_r>:
    51b4:	1141                	addi	sp,sp,-16
    51b6:	c606                	sw	ra,12(sp)
    51b8:	c04a                	sw	s2,0(sp)
    51ba:	c9ad                	beqz	a1,522c <_fclose_r+0x78>
    51bc:	c422                	sw	s0,8(sp)
    51be:	c226                	sw	s1,4(sp)
    51c0:	842e                	mv	s0,a1
    51c2:	84aa                	mv	s1,a0
    51c4:	c119                	beqz	a0,51ca <_fclose_r+0x16>
    51c6:	595c                	lw	a5,52(a0)
    51c8:	c7c9                	beqz	a5,5252 <_fclose_r+0x9e>
    51ca:	330d                	jal	4eec <__sfp_lock_acquire>
    51cc:	00c41783          	lh	a5,12(s0)
    51d0:	cbb9                	beqz	a5,5226 <_fclose_r+0x72>
    51d2:	85a2                	mv	a1,s0
    51d4:	8526                	mv	a0,s1
    51d6:	2071                	jal	5262 <__sflush_r>
    51d8:	545c                	lw	a5,44(s0)
    51da:	892a                	mv	s2,a0
    51dc:	c791                	beqz	a5,51e8 <_fclose_r+0x34>
    51de:	4c4c                	lw	a1,28(s0)
    51e0:	8526                	mv	a0,s1
    51e2:	9782                	jalr	a5
    51e4:	06054063          	bltz	a0,5244 <_fclose_r+0x90>
    51e8:	00c45783          	lhu	a5,12(s0)
    51ec:	0807f793          	andi	a5,a5,128
    51f0:	e7a1                	bnez	a5,5238 <_fclose_r+0x84>
    51f2:	580c                	lw	a1,48(s0)
    51f4:	c989                	beqz	a1,5206 <_fclose_r+0x52>
    51f6:	04040793          	addi	a5,s0,64
    51fa:	00f58463          	beq	a1,a5,5202 <_fclose_r+0x4e>
    51fe:	8526                	mv	a0,s1
    5200:	38a1                	jal	4a58 <_free_r>
    5202:	02042823          	sw	zero,48(s0)
    5206:	406c                	lw	a1,68(s0)
    5208:	c589                	beqz	a1,5212 <_fclose_r+0x5e>
    520a:	8526                	mv	a0,s1
    520c:	30b1                	jal	4a58 <_free_r>
    520e:	04042223          	sw	zero,68(s0)
    5212:	00041623          	sh	zero,12(s0)
    5216:	39e1                	jal	4eee <__sfp_lock_release>
    5218:	40b2                	lw	ra,12(sp)
    521a:	4422                	lw	s0,8(sp)
    521c:	4492                	lw	s1,4(sp)
    521e:	854a                	mv	a0,s2
    5220:	4902                	lw	s2,0(sp)
    5222:	0141                	addi	sp,sp,16
    5224:	8082                	ret
    5226:	31e1                	jal	4eee <__sfp_lock_release>
    5228:	4422                	lw	s0,8(sp)
    522a:	4492                	lw	s1,4(sp)
    522c:	40b2                	lw	ra,12(sp)
    522e:	4901                	li	s2,0
    5230:	854a                	mv	a0,s2
    5232:	4902                	lw	s2,0(sp)
    5234:	0141                	addi	sp,sp,16
    5236:	8082                	ret
    5238:	480c                	lw	a1,16(s0)
    523a:	8526                	mv	a0,s1
    523c:	3831                	jal	4a58 <_free_r>
    523e:	580c                	lw	a1,48(s0)
    5240:	f9dd                	bnez	a1,51f6 <_fclose_r+0x42>
    5242:	b7d1                	j	5206 <_fclose_r+0x52>
    5244:	00c45783          	lhu	a5,12(s0)
    5248:	597d                	li	s2,-1
    524a:	0807f793          	andi	a5,a5,128
    524e:	d3d5                	beqz	a5,51f2 <_fclose_r+0x3e>
    5250:	b7e5                	j	5238 <_fclose_r+0x84>
    5252:	3151                	jal	4ed6 <__sinit>
    5254:	bf9d                	j	51ca <_fclose_r+0x16>

00005256 <fclose>:
    5256:	100007b7          	lui	a5,0x10000
    525a:	85aa                	mv	a1,a0
    525c:	57c7a503          	lw	a0,1404(a5) # 1000057c <_impure_ptr>
    5260:	bf91                	j	51b4 <_fclose_r>

00005262 <__sflush_r>:
    5262:	00c59703          	lh	a4,12(a1)
    5266:	1101                	addi	sp,sp,-32
    5268:	cc22                	sw	s0,24(sp)
    526a:	c64e                	sw	s3,12(sp)
    526c:	ce06                	sw	ra,28(sp)
    526e:	00877793          	andi	a5,a4,8
    5272:	842e                	mv	s0,a1
    5274:	89aa                	mv	s3,a0
    5276:	e7f9                	bnez	a5,5344 <__sflush_r+0xe2>
    5278:	6785                	lui	a5,0x1
    527a:	80078793          	addi	a5,a5,-2048 # 800 <start_alpha_beta+0x46>
    527e:	41d4                	lw	a3,4(a1)
    5280:	8fd9                	or	a5,a5,a4
    5282:	00f59623          	sh	a5,12(a1)
    5286:	10d05c63          	blez	a3,539e <__sflush_r+0x13c>
    528a:	02842803          	lw	a6,40(s0)
    528e:	0a080563          	beqz	a6,5338 <__sflush_r+0xd6>
    5292:	ca26                	sw	s1,20(sp)
    5294:	01371693          	slli	a3,a4,0x13
    5298:	0009a483          	lw	s1,0(s3)
    529c:	0009a023          	sw	zero,0(s3)
    52a0:	1006c663          	bltz	a3,53ac <__sflush_r+0x14a>
    52a4:	4c4c                	lw	a1,28(s0)
    52a6:	4685                	li	a3,1
    52a8:	4601                	li	a2,0
    52aa:	854e                	mv	a0,s3
    52ac:	9802                	jalr	a6
    52ae:	57fd                	li	a5,-1
    52b0:	12f50563          	beq	a0,a5,53da <__sflush_r+0x178>
    52b4:	00c41783          	lh	a5,12(s0)
    52b8:	02842803          	lw	a6,40(s0)
    52bc:	8b91                	andi	a5,a5,4
    52be:	c799                	beqz	a5,52cc <__sflush_r+0x6a>
    52c0:	4058                	lw	a4,4(s0)
    52c2:	581c                	lw	a5,48(s0)
    52c4:	8d19                	sub	a0,a0,a4
    52c6:	c399                	beqz	a5,52cc <__sflush_r+0x6a>
    52c8:	5c5c                	lw	a5,60(s0)
    52ca:	8d1d                	sub	a0,a0,a5
    52cc:	4c4c                	lw	a1,28(s0)
    52ce:	862a                	mv	a2,a0
    52d0:	4681                	li	a3,0
    52d2:	854e                	mv	a0,s3
    52d4:	9802                	jalr	a6
    52d6:	57fd                	li	a5,-1
    52d8:	00c41703          	lh	a4,12(s0)
    52dc:	0cf51a63          	bne	a0,a5,53b0 <__sflush_r+0x14e>
    52e0:	0009a683          	lw	a3,0(s3)
    52e4:	47f5                	li	a5,29
    52e6:	12d7e363          	bltu	a5,a3,540c <__sflush_r+0x1aa>
    52ea:	204007b7          	lui	a5,0x20400
    52ee:	0785                	addi	a5,a5,1 # 20400001 <_stack_top+0x103f0001>
    52f0:	00d7d7b3          	srl	a5,a5,a3
    52f4:	8b85                	andi	a5,a5,1
    52f6:	10078b63          	beqz	a5,540c <__sflush_r+0x1aa>
    52fa:	4814                	lw	a3,16(s0)
    52fc:	77fd                	lui	a5,0xfffff
    52fe:	7ff78793          	addi	a5,a5,2047 # fffff7ff <_stack_top+0xeffef7ff>
    5302:	8ff9                	and	a5,a5,a4
    5304:	00f41623          	sh	a5,12(s0)
    5308:	00042223          	sw	zero,4(s0)
    530c:	c014                	sw	a3,0(s0)
    530e:	01371793          	slli	a5,a4,0x13
    5312:	0007d563          	bgez	a5,531c <__sflush_r+0xba>
    5316:	0009a783          	lw	a5,0(s3)
    531a:	cbcd                	beqz	a5,53cc <__sflush_r+0x16a>
    531c:	580c                	lw	a1,48(s0)
    531e:	0099a023          	sw	s1,0(s3)
    5322:	c9d5                	beqz	a1,53d6 <__sflush_r+0x174>
    5324:	04040793          	addi	a5,s0,64
    5328:	00f58563          	beq	a1,a5,5332 <__sflush_r+0xd0>
    532c:	854e                	mv	a0,s3
    532e:	f2aff0ef          	jal	4a58 <_free_r>
    5332:	44d2                	lw	s1,20(sp)
    5334:	02042823          	sw	zero,48(s0)
    5338:	4501                	li	a0,0
    533a:	40f2                	lw	ra,28(sp)
    533c:	4462                	lw	s0,24(sp)
    533e:	49b2                	lw	s3,12(sp)
    5340:	6105                	addi	sp,sp,32
    5342:	8082                	ret
    5344:	c84a                	sw	s2,16(sp)
    5346:	0105a903          	lw	s2,16(a1)
    534a:	04090f63          	beqz	s2,53a8 <__sflush_r+0x146>
    534e:	ca26                	sw	s1,20(sp)
    5350:	4184                	lw	s1,0(a1)
    5352:	8b0d                	andi	a4,a4,3
    5354:	0125a023          	sw	s2,0(a1)
    5358:	412484b3          	sub	s1,s1,s2
    535c:	4781                	li	a5,0
    535e:	e311                	bnez	a4,5362 <__sflush_r+0x100>
    5360:	49dc                	lw	a5,20(a1)
    5362:	c41c                	sw	a5,8(s0)
    5364:	00904663          	bgtz	s1,5370 <__sflush_r+0x10e>
    5368:	a83d                	j	53a6 <__sflush_r+0x144>
    536a:	992a                	add	s2,s2,a0
    536c:	02905d63          	blez	s1,53a6 <__sflush_r+0x144>
    5370:	505c                	lw	a5,36(s0)
    5372:	4c4c                	lw	a1,28(s0)
    5374:	86a6                	mv	a3,s1
    5376:	864a                	mv	a2,s2
    5378:	854e                	mv	a0,s3
    537a:	9782                	jalr	a5
    537c:	8c89                	sub	s1,s1,a0
    537e:	fea046e3          	bgtz	a0,536a <__sflush_r+0x108>
    5382:	00c45783          	lhu	a5,12(s0)
    5386:	40f2                	lw	ra,28(sp)
    5388:	44d2                	lw	s1,20(sp)
    538a:	0407e793          	ori	a5,a5,64
    538e:	00f41623          	sh	a5,12(s0)
    5392:	4462                	lw	s0,24(sp)
    5394:	4942                	lw	s2,16(sp)
    5396:	49b2                	lw	s3,12(sp)
    5398:	557d                	li	a0,-1
    539a:	6105                	addi	sp,sp,32
    539c:	8082                	ret
    539e:	5dd4                	lw	a3,60(a1)
    53a0:	eed045e3          	bgtz	a3,528a <__sflush_r+0x28>
    53a4:	bf51                	j	5338 <__sflush_r+0xd6>
    53a6:	44d2                	lw	s1,20(sp)
    53a8:	4942                	lw	s2,16(sp)
    53aa:	b779                	j	5338 <__sflush_r+0xd6>
    53ac:	4828                	lw	a0,80(s0)
    53ae:	b739                	j	52bc <__sflush_r+0x5a>
    53b0:	4814                	lw	a3,16(s0)
    53b2:	77fd                	lui	a5,0xfffff
    53b4:	7ff78793          	addi	a5,a5,2047 # fffff7ff <_stack_top+0xeffef7ff>
    53b8:	8ff9                	and	a5,a5,a4
    53ba:	00f41623          	sh	a5,12(s0)
    53be:	00042223          	sw	zero,4(s0)
    53c2:	c014                	sw	a3,0(s0)
    53c4:	01371793          	slli	a5,a4,0x13
    53c8:	f407dae3          	bgez	a5,531c <__sflush_r+0xba>
    53cc:	580c                	lw	a1,48(s0)
    53ce:	c828                	sw	a0,80(s0)
    53d0:	0099a023          	sw	s1,0(s3)
    53d4:	f9a1                	bnez	a1,5324 <__sflush_r+0xc2>
    53d6:	44d2                	lw	s1,20(sp)
    53d8:	b785                	j	5338 <__sflush_r+0xd6>
    53da:	0009a783          	lw	a5,0(s3)
    53de:	ec078be3          	beqz	a5,52b4 <__sflush_r+0x52>
    53e2:	fe378713          	addi	a4,a5,-29
    53e6:	17a9                	addi	a5,a5,-22
    53e8:	00173713          	seqz	a4,a4
    53ec:	0017b793          	seqz	a5,a5
    53f0:	8fd9                	or	a5,a5,a4
    53f2:	c789                	beqz	a5,53fc <__sflush_r+0x19a>
    53f4:	0099a023          	sw	s1,0(s3)
    53f8:	44d2                	lw	s1,20(sp)
    53fa:	bf3d                	j	5338 <__sflush_r+0xd6>
    53fc:	00c45783          	lhu	a5,12(s0)
    5400:	44d2                	lw	s1,20(sp)
    5402:	0407e793          	ori	a5,a5,64
    5406:	00f41623          	sh	a5,12(s0)
    540a:	bf05                	j	533a <__sflush_r+0xd8>
    540c:	04076713          	ori	a4,a4,64
    5410:	44d2                	lw	s1,20(sp)
    5412:	00e41623          	sh	a4,12(s0)
    5416:	b715                	j	533a <__sflush_r+0xd8>

00005418 <_fflush_r>:
    5418:	87aa                	mv	a5,a0
    541a:	c119                	beqz	a0,5420 <_fflush_r+0x8>
    541c:	5958                	lw	a4,52(a0)
    541e:	cb01                	beqz	a4,542e <_fflush_r+0x16>
    5420:	00c59703          	lh	a4,12(a1)
    5424:	e319                	bnez	a4,542a <_fflush_r+0x12>
    5426:	4501                	li	a0,0
    5428:	8082                	ret
    542a:	853e                	mv	a0,a5
    542c:	bd1d                	j	5262 <__sflush_r>
    542e:	1101                	addi	sp,sp,-32
    5430:	c62e                	sw	a1,12(sp)
    5432:	ce06                	sw	ra,28(sp)
    5434:	c42a                	sw	a0,8(sp)
    5436:	3445                	jal	4ed6 <__sinit>
    5438:	45b2                	lw	a1,12(sp)
    543a:	47a2                	lw	a5,8(sp)
    543c:	00c59703          	lh	a4,12(a1)
    5440:	c709                	beqz	a4,544a <_fflush_r+0x32>
    5442:	40f2                	lw	ra,28(sp)
    5444:	853e                	mv	a0,a5
    5446:	6105                	addi	sp,sp,32
    5448:	bd29                	j	5262 <__sflush_r>
    544a:	40f2                	lw	ra,28(sp)
    544c:	4501                	li	a0,0
    544e:	6105                	addi	sp,sp,32
    5450:	8082                	ret

00005452 <fflush>:
    5452:	cd05                	beqz	a0,548a <fflush+0x38>
    5454:	100007b7          	lui	a5,0x10000
    5458:	85aa                	mv	a1,a0
    545a:	57c7a503          	lw	a0,1404(a5) # 1000057c <_impure_ptr>
    545e:	c119                	beqz	a0,5464 <fflush+0x12>
    5460:	595c                	lw	a5,52(a0)
    5462:	c799                	beqz	a5,5470 <fflush+0x1e>
    5464:	00c59783          	lh	a5,12(a1)
    5468:	e399                	bnez	a5,546e <fflush+0x1c>
    546a:	4501                	li	a0,0
    546c:	8082                	ret
    546e:	bbd5                	j	5262 <__sflush_r>
    5470:	1101                	addi	sp,sp,-32
    5472:	c62e                	sw	a1,12(sp)
    5474:	c42a                	sw	a0,8(sp)
    5476:	ce06                	sw	ra,28(sp)
    5478:	3cb9                	jal	4ed6 <__sinit>
    547a:	45b2                	lw	a1,12(sp)
    547c:	4522                	lw	a0,8(sp)
    547e:	00c59783          	lh	a5,12(a1)
    5482:	c385                	beqz	a5,54a2 <fflush+0x50>
    5484:	40f2                	lw	ra,28(sp)
    5486:	6105                	addi	sp,sp,32
    5488:	bbe9                	j	5262 <__sflush_r>
    548a:	10000637          	lui	a2,0x10000
    548e:	6595                	lui	a1,0x5
    5490:	10000537          	lui	a0,0x10000
    5494:	56860613          	addi	a2,a2,1384 # 10000568 <__sglue>
    5498:	41858593          	addi	a1,a1,1048 # 5418 <_fflush_r>
    549c:	44850513          	addi	a0,a0,1096 # 10000448 <_impure_data>
    54a0:	bc95                	j	4f14 <_fwalk_sglue>
    54a2:	40f2                	lw	ra,28(sp)
    54a4:	4501                	li	a0,0
    54a6:	6105                	addi	sp,sp,32
    54a8:	8082                	ret

000054aa <_close>:
    54aa:	03900893          	li	a7,57
    54ae:	00000073          	ecall
    54b2:	00054363          	bltz	a0,54b8 <_close+0xe>
    54b6:	8082                	ret
    54b8:	1101                	addi	sp,sp,-32
    54ba:	ce06                	sw	ra,28(sp)
    54bc:	c62a                	sw	a0,12(sp)
    54be:	28f9                	jal	559c <__errno>
    54c0:	47b2                	lw	a5,12(sp)
    54c2:	40f2                	lw	ra,28(sp)
    54c4:	40f007b3          	neg	a5,a5
    54c8:	c11c                	sw	a5,0(a0)
    54ca:	57fd                	li	a5,-1
    54cc:	853e                	mv	a0,a5
    54ce:	6105                	addi	sp,sp,32
    54d0:	8082                	ret

000054d2 <_lseek>:
    54d2:	03e00893          	li	a7,62
    54d6:	00000073          	ecall
    54da:	00054363          	bltz	a0,54e0 <_lseek+0xe>
    54de:	8082                	ret
    54e0:	1101                	addi	sp,sp,-32
    54e2:	ce06                	sw	ra,28(sp)
    54e4:	c62a                	sw	a0,12(sp)
    54e6:	285d                	jal	559c <__errno>
    54e8:	47b2                	lw	a5,12(sp)
    54ea:	40f2                	lw	ra,28(sp)
    54ec:	40f007b3          	neg	a5,a5
    54f0:	c11c                	sw	a5,0(a0)
    54f2:	57fd                	li	a5,-1
    54f4:	853e                	mv	a0,a5
    54f6:	6105                	addi	sp,sp,32
    54f8:	8082                	ret

000054fa <_read>:
    54fa:	03f00893          	li	a7,63
    54fe:	00000073          	ecall
    5502:	00054363          	bltz	a0,5508 <_read+0xe>
    5506:	8082                	ret
    5508:	1101                	addi	sp,sp,-32
    550a:	ce06                	sw	ra,28(sp)
    550c:	c62a                	sw	a0,12(sp)
    550e:	2079                	jal	559c <__errno>
    5510:	47b2                	lw	a5,12(sp)
    5512:	40f2                	lw	ra,28(sp)
    5514:	40f007b3          	neg	a5,a5
    5518:	c11c                	sw	a5,0(a0)
    551a:	57fd                	li	a5,-1
    551c:	853e                	mv	a0,a5
    551e:	6105                	addi	sp,sp,32
    5520:	8082                	ret

00005522 <_sbrk>:
    5522:	8681a783          	lw	a5,-1944(gp) # 100005dc <heap_end.0>
    5526:	1141                	addi	sp,sp,-16
    5528:	c606                	sw	ra,12(sp)
    552a:	872a                	mv	a4,a0
    552c:	ef81                	bnez	a5,5544 <_sbrk+0x22>
    552e:	0d600893          	li	a7,214
    5532:	4501                	li	a0,0
    5534:	00000073          	ecall
    5538:	57fd                	li	a5,-1
    553a:	02f50663          	beq	a0,a5,5566 <_sbrk+0x44>
    553e:	87aa                	mv	a5,a0
    5540:	86a1a423          	sw	a0,-1944(gp) # 100005dc <heap_end.0>
    5544:	00f70533          	add	a0,a4,a5
    5548:	0d600893          	li	a7,214
    554c:	00000073          	ecall
    5550:	8681a783          	lw	a5,-1944(gp) # 100005dc <heap_end.0>
    5554:	973e                	add	a4,a4,a5
    5556:	00e51863          	bne	a0,a4,5566 <_sbrk+0x44>
    555a:	40b2                	lw	ra,12(sp)
    555c:	86a1a423          	sw	a0,-1944(gp) # 100005dc <heap_end.0>
    5560:	853e                	mv	a0,a5
    5562:	0141                	addi	sp,sp,16
    5564:	8082                	ret
    5566:	281d                	jal	559c <__errno>
    5568:	40b2                	lw	ra,12(sp)
    556a:	47b1                	li	a5,12
    556c:	c11c                	sw	a5,0(a0)
    556e:	557d                	li	a0,-1
    5570:	0141                	addi	sp,sp,16
    5572:	8082                	ret

00005574 <_write>:
    5574:	04000893          	li	a7,64
    5578:	00000073          	ecall
    557c:	00054363          	bltz	a0,5582 <_write+0xe>
    5580:	8082                	ret
    5582:	1101                	addi	sp,sp,-32
    5584:	ce06                	sw	ra,28(sp)
    5586:	c62a                	sw	a0,12(sp)
    5588:	2811                	jal	559c <__errno>
    558a:	47b2                	lw	a5,12(sp)
    558c:	40f2                	lw	ra,28(sp)
    558e:	40f007b3          	neg	a5,a5
    5592:	c11c                	sw	a5,0(a0)
    5594:	57fd                	li	a5,-1
    5596:	853e                	mv	a0,a5
    5598:	6105                	addi	sp,sp,32
    559a:	8082                	ret

0000559c <__errno>:
    559c:	100007b7          	lui	a5,0x10000
    55a0:	57c7a503          	lw	a0,1404(a5) # 1000057c <_impure_ptr>
    55a4:	8082                	ret
