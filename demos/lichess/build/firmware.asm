
/tmp/mina_build_FRt9fv/firmware.elf:     file format elf32-littleriscv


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
      18:	90450513          	addi	a0,a0,-1788 # 5918 <_data_load_start>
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
  uart_putc((char)move.to.rank);
  uart_putc((char)move.to.file);
  uart_putc((char)move.to.promotion);
}

int main(void) {
      68:	7119                	addi	sp,sp,-128
      6a:	de86                	sw	ra,124(sp)
      6c:	dca2                	sw	s0,120(sp)
      6e:	daa6                	sw	s1,116(sp)
      70:	d6ce                	sw	s3,108(sp)
      72:	d4d2                	sw	s4,104(sp)
      74:	d2d6                	sw	s5,100(sp)
      76:	d0da                	sw	s6,96(sp)
      78:	cede                	sw	s7,92(sp)
      7a:	d8ca                	sw	s2,112(sp)
      7c:	cce2                	sw	s8,88(sp)
      7e:	cae6                	sw	s9,84(sp)
      80:	c8ea                	sw	s10,80(sp)
      82:	c6ee                	sw	s11,76(sp)
  init_interrupts();
      84:	5f1020ef          	jal	2e74 <init_interrupts>
  uart_init();
      88:	784030ef          	jal	380c <uart_init>
  MINA_score_init(CHESS_INPUT_VECTOR, CHESS_OUTPUT_VECTOR);
      8c:	38800593          	li	a1,904
      90:	4501                	li	a0,0
      92:	10006ab7          	lui	s5,0x10006
      96:	339020ef          	jal	2bce <MINA_score_init>

  uart_command rx = {0};
      9a:	afca8413          	addi	s0,s5,-1284 # 10005afc <move_to_play>
      9e:	d402                	sw	zero,40(sp)
      a0:	d602                	sw	zero,44(sp)
      a2:	4981                	li	s3,0
      a4:	4a01                	li	s4,0
      rx->command == CMD_START_GAME ? START_PAYLOAD_SIZE : UPDATE_PAYLOAD_SIZE;
      a6:	04400b13          	li	s6,68
  if (rx->received < payload_size)
      aa:	4b99                	li	s7,6
  for (;;) {
    char byte;
    if (uart_try_getc(&byte))
      ac:	01f10513          	addi	a0,sp,31
      b0:	019030ef          	jal	38c8 <uart_try_getc>
      b4:	ed31                	bnez	a0,110 <main+0xa8>
      receive_command_byte(&rx, (uint8_t)byte);
    control_loop();
      b6:	293020ef          	jal	2b48 <control_loop>
    if (move_ready) {
      ba:	8241c783          	lbu	a5,-2012(gp) # 10000598 <move_ready>
      be:	d7fd                	beqz	a5,ac <main+0x44>
      send_bot_move(move_to_play.move);
      c0:	afcaac03          	lw	s8,-1284(s5)
  uart_putc((char)CMD_BOT_MOVE);
      c4:	05500513          	li	a0,85
      c8:	00442c83          	lw	s9,4(s0)
      cc:	00840d83          	lb	s11,8(s0)
      d0:	00940d03          	lb	s10,9(s0)
      d4:	00a44903          	lbu	s2,10(s0)
      d8:	770030ef          	jal	3848 <uart_putc>
  uart_putc((char)move.from_rank);
      dc:	0ffc7513          	zext.b	a0,s8
      e0:	768030ef          	jal	3848 <uart_putc>
  uart_putc((char)move.from_file);
      e4:	0ffcf513          	zext.b	a0,s9
      e8:	760030ef          	jal	3848 <uart_putc>
  uart_putc((char)move.to.rank);
      ec:	0ffdf513          	zext.b	a0,s11
      f0:	758030ef          	jal	3848 <uart_putc>
  uart_putc((char)move.to.file);
      f4:	0ffd7513          	zext.b	a0,s10
      f8:	750030ef          	jal	3848 <uart_putc>
  uart_putc((char)move.to.promotion);
      fc:	854a                	mv	a0,s2
      fe:	74a030ef          	jal	3848 <uart_putc>
    if (uart_try_getc(&byte))
     102:	01f10513          	addi	a0,sp,31
      move_ready = false;
     106:	82018223          	sb	zero,-2012(gp) # 10000598 <move_ready>
    if (uart_try_getc(&byte))
     10a:	7be030ef          	jal	38c8 <uart_try_getc>
     10e:	d545                	beqz	a0,b6 <main+0x4e>
      receive_command_byte(&rx, (uint8_t)byte);
     110:	01f14703          	lbu	a4,31(sp)
  if (rx->command == 0) {
     114:	040a0263          	beqz	s4,158 <main+0xf0>
  rx->payload[rx->received++] = byte;
     118:	013107b3          	add	a5,sp,s3
     11c:	02e78423          	sb	a4,40(a5)
     120:	00198913          	addi	s2,s3,1
      rx->command == CMD_START_GAME ? START_PAYLOAD_SIZE : UPDATE_PAYLOAD_SIZE;
     124:	056a0763          	beq	s4,s6,172 <main+0x10a>
  if (rx->received < payload_size)
     128:	072bf863          	bgeu	s7,s2,198 <main+0x130>
        .piece_rank_from = payload[2],
     12c:	02a14803          	lbu	a6,42(sp)
        .piece_file_from = payload[3],
     130:	02b14683          	lbu	a3,43(sp)
        .piece_rank_to = payload[4],
     134:	02c14703          	lbu	a4,44(sp)
        .piece_file_to = payload[5],
     138:	02d14783          	lbu	a5,45(sp)
    update_game_state(move, seconds, payload[6]);
     13c:	02e14603          	lbu	a2,46(sp)
     140:	02815583          	lhu	a1,40(sp)
     144:	850a                	mv	a0,sp
     146:	c042                	sw	a6,0(sp)
     148:	c236                	sw	a3,4(sp)
     14a:	c43a                	sw	a4,8(sp)
     14c:	c63e                	sw	a5,12(sp)
     14e:	472020ef          	jal	25c0 <update_game_state>
  rx->payload[rx->received++] = byte;
     152:	89ca                	mv	s3,s2
  rx->command = 0;
     154:	4a01                	li	s4,0
     156:	b785                	j	b6 <main+0x4e>
    if (byte == CMD_START_GAME || byte == CMD_UPDATE_BOARD) {
     158:	fbc70793          	addi	a5,a4,-68
     15c:	fcd70693          	addi	a3,a4,-51
     160:	0017b793          	seqz	a5,a5
     164:	0016b693          	seqz	a3,a3
     168:	8fd5                	or	a5,a5,a3
     16a:	d7b1                	beqz	a5,b6 <main+0x4e>
      rx->command = byte;
     16c:	8a3a                	mv	s4,a4
      rx->received = 0;
     16e:	4981                	li	s3,0
     170:	b799                	j	b6 <main+0x4e>
  if (rx->received < payload_size)
     172:	4789                	li	a5,2
  rx->payload[rx->received++] = byte;
     174:	89ca                	mv	s3,s2
  if (rx->received < payload_size)
     176:	f527f0e3          	bgeu	a5,s2,b6 <main+0x4e>
    const uint8_t engine_is_white = payload[2];
     17a:	02a14503          	lbu	a0,42(sp)
    if (engine_is_white <= 1u) {
     17e:	4785                	li	a5,1
     180:	fca7e9e3          	bltu	a5,a0,152 <main+0xea>
      start_game(engine_is_white == 1u, seconds);
     184:	02815583          	lhu	a1,40(sp)
     188:	8905                	andi	a0,a0,1
     18a:	730020ef          	jal	28ba <start_game>
      uart_putc((char)CMD_GAME_STARTED);
     18e:	04500513          	li	a0,69
     192:	6b6030ef          	jal	3848 <uart_putc>
     196:	bf75                	j	152 <main+0xea>
  rx->payload[rx->received++] = byte;
     198:	89ca                	mv	s3,s2
  if (rx->received < payload_size)
     19a:	03300a13          	li	s4,51
     19e:	bf21                	j	b6 <main+0x4e>

000001a0 <push_frame>:
      .repetition_key = key,
  };
}

static bool push_frame(struct chessboard cb, int depth, int alpha, int beta,
                       bool irreversible) {
     1a0:	7131                	addi	sp,sp,-192
     1a2:	d74e                	sw	s3,172(sp)
     1a4:	89aa                	mv	s3,a0
  move_node *node = malloc(sizeof *node);
     1a6:	06000513          	li	a0,96
                       bool irreversible) {
     1aa:	d552                	sw	s4,168(sp)
     1ac:	d356                	sw	s5,164(sp)
     1ae:	d15a                	sw	s6,160(sp)
     1b0:	cf5e                	sw	s7,156(sp)
     1b2:	df06                	sw	ra,188(sp)
     1b4:	8a2e                	mv	s4,a1
     1b6:	8ab2                	mv	s5,a2
     1b8:	8b36                	mv	s6,a3
     1ba:	8bba                	mv	s7,a4
  move_node *node = malloc(sizeof *node);
     1bc:	683030ef          	jal	403e <malloc>
  if (node == NULL)
     1c0:	10050163          	beqz	a0,2c2 <push_frame+0x122>
    return false;

  const uint64_t key = chessboard_repetition_key(&cb);
     1c4:	db26                	sw	s1,180(sp)
     1c6:	84aa                	mv	s1,a0
     1c8:	854e                	mv	a0,s3
     1ca:	dd22                	sw	s0,184(sp)
     1cc:	d94a                	sw	s2,176(sp)
     1ce:	50c010ef          	jal	16da <chessboard_repetition_key>
     1d2:	842a                	mv	s0,a0
     1d4:	892e                	mv	s2,a1
  *node = initial_node(cb, depth, alpha, beta, key);
     1d6:	02200613          	li	a2,34
     1da:	85ce                	mv	a1,s3
     1dc:	0068                	addi	a0,sp,12
     1de:	68c040ef          	jal	486a <memcpy>
  return (move_node){
     1e2:	04000613          	li	a2,64
     1e6:	4581                	li	a1,0
     1e8:	0888                	addi	a0,sp,80
     1ea:	4fa040ef          	jal	46e4 <memset>
     1ee:	02c15703          	lhu	a4,44(sp)
     1f2:	4e32                	lw	t3,12(sp)
     1f4:	4342                	lw	t1,16(sp)
     1f6:	48d2                	lw	a7,20(sp)
     1f8:	4862                	lw	a6,24(sp)
     1fa:	4572                	lw	a0,28(sp)
     1fc:	5582                	lw	a1,32(sp)
     1fe:	5612                	lw	a2,36(sp)
     200:	56a2                	lw	a3,40(sp)
     202:	77e1                	lui	a5,0xffff8
     204:	0785                	addi	a5,a5,1 # ffff8001 <_stack_top+0xeffe8001>
     206:	04e11823          	sh	a4,80(sp)
     20a:	d4be                	sw	a5,104(sp)
     20c:	ced2                	sw	s4,92(sp)
     20e:	d0d6                	sw	s5,96(sp)
     210:	d2da                	sw	s6,100(sp)
     212:	c122                	sw	s0,128(sp)
     214:	c34a                	sw	s2,132(sp)
     216:	d872                	sw	t3,48(sp)
     218:	da1a                	sw	t1,52(sp)
     21a:	dc46                	sw	a7,56(sp)
     21c:	de42                	sw	a6,60(sp)
     21e:	c0aa                	sw	a0,64(sp)
     220:	c2ae                	sw	a1,68(sp)
     222:	c4b2                	sw	a2,72(sp)
     224:	c6b6                	sw	a3,76(sp)
  *node = initial_node(cb, depth, alpha, beta, key);
     226:	181c                	addi	a5,sp,48
     228:	8726                	mv	a4,s1
     22a:	4794                	lw	a3,8(a5)
     22c:	438c                	lw	a1,0(a5)
     22e:	43d0                	lw	a2,4(a5)
     230:	c714                	sw	a3,8(a4)
     232:	c30c                	sw	a1,0(a4)
     234:	c350                	sw	a2,4(a4)
     236:	47d4                	lw	a3,12(a5)
     238:	07c1                	addi	a5,a5,16
     23a:	0741                	addi	a4,a4,16
     23c:	fed72e23          	sw	a3,-4(a4)
     240:	0914                	addi	a3,sp,144
     242:	fed794e3          	bne	a5,a3,22a <push_frame+0x8a>
  node->irreversible = irreversible;
     246:	05748c23          	sb	s7,88(s1)
  node->repeated_threefold =
      !irreversible && !stack_empty() && is_threefold(key);
     24a:	020b9a63          	bnez	s7,27e <push_frame+0xde>
bool stack_empty(void) { return movestack.top == NULL; }
     24e:	8101a783          	lw	a5,-2032(gp) # 10000584 <movestack+0x4>
      !irreversible && !stack_empty() && is_threefold(key);
     252:	c795                	beqz	a5,27e <push_frame+0xde>
  unsigned matches = 0;
     254:	4601                	li	a2,0
    if (node->repetition_key == key && ++matches == 2)
     256:	4589                	li	a1,2
     258:	a031                	j	264 <push_frame+0xc4>
    if (node->irreversible)
     25a:	05874703          	lbu	a4,88(a4)
     25e:	e305                	bnez	a4,27e <push_frame+0xde>
       frame = frame->next) {
     260:	43dc                	lw	a5,4(a5)
  for (move_node_stack_wrapper *frame = movestack.top; frame;
     262:	cbad                	beqz	a5,2d4 <push_frame+0x134>
    const move_node *node = frame->mn;
     264:	4398                	lw	a4,0(a5)
    if (node->repetition_key == key && ++matches == 2)
     266:	4b34                	lw	a3,80(a4)
     268:	fe8699e3          	bne	a3,s0,25a <push_frame+0xba>
     26c:	4b74                	lw	a3,84(a4)
     26e:	ff2696e3          	bne	a3,s2,25a <push_frame+0xba>
     272:	0605                	addi	a2,a2,1
     274:	feb613e3          	bne	a2,a1,25a <push_frame+0xba>
  node->repeated_threefold =
     278:	4785                	li	a5,1
     27a:	04f48ca3          	sb	a5,89(s1)
  move_node_stack_wrapper *wrapper = malloc(sizeof *wrapper);
     27e:	4521                	li	a0,8
     280:	5bf030ef          	jal	403e <malloc>
     284:	872a                	mv	a4,a0
  if (wrapper == NULL) {
     286:	c905                	beqz	a0,2b6 <push_frame+0x116>
  wrapper->next = movestack.top;
     288:	100007b7          	lui	a5,0x10000
     28c:	58078793          	addi	a5,a5,1408 # 10000580 <movestack>
  ++movestack.stack_size;
     290:	4394                	lw	a3,0(a5)
  wrapper->next = movestack.top;
     292:	43d0                	lw	a2,4(a5)
  wrapper->mn = new_move;
     294:	c104                	sw	s1,0(a0)
  movestack.top = wrapper;
     296:	546a                	lw	s0,184(sp)
  if (push_move(node))
    return true;

  free(node);
  return false;
}
     298:	50fa                	lw	ra,188(sp)
    return true;
     29a:	4505                	li	a0,1
  ++movestack.stack_size;
     29c:	96aa                	add	a3,a3,a0
     29e:	c394                	sw	a3,0(a5)
  wrapper->next = movestack.top;
     2a0:	c350                	sw	a2,4(a4)
  movestack.top = wrapper;
     2a2:	c3d8                	sw	a4,4(a5)
     2a4:	54da                	lw	s1,180(sp)
     2a6:	594a                	lw	s2,176(sp)
}
     2a8:	59ba                	lw	s3,172(sp)
     2aa:	5a2a                	lw	s4,168(sp)
     2ac:	5a9a                	lw	s5,164(sp)
     2ae:	5b0a                	lw	s6,160(sp)
     2b0:	4bfa                	lw	s7,156(sp)
     2b2:	6129                	addi	sp,sp,192
     2b4:	8082                	ret
  free(node);
     2b6:	8526                	mv	a0,s1
     2b8:	593030ef          	jal	404a <free>
     2bc:	546a                	lw	s0,184(sp)
     2be:	54da                	lw	s1,180(sp)
     2c0:	594a                	lw	s2,176(sp)
}
     2c2:	50fa                	lw	ra,188(sp)
     2c4:	59ba                	lw	s3,172(sp)
     2c6:	5a2a                	lw	s4,168(sp)
     2c8:	5a9a                	lw	s5,164(sp)
     2ca:	5b0a                	lw	s6,160(sp)
     2cc:	4bfa                	lw	s7,156(sp)
    return false;
     2ce:	4501                	li	a0,0
}
     2d0:	6129                	addi	sp,sp,192
     2d2:	8082                	ret
  for (unsigned i = 0; i < history->count; ++i)
     2d4:	86c18793          	addi	a5,gp,-1940 # 100005e0 <search>
     2d8:	4d87a683          	lw	a3,1240(a5)
     2dc:	c29d                	beqz	a3,302 <push_frame+0x162>
     2de:	02878793          	addi	a5,a5,40
     2e2:	068e                	slli	a3,a3,0x3
     2e4:	96be                	add	a3,a3,a5
  unsigned matches = 0;
     2e6:	4581                	li	a1,0
    if (history->keys[i] == key)
     2e8:	4398                	lw	a4,0(a5)
     2ea:	00871863          	bne	a4,s0,2fa <push_frame+0x15a>
     2ee:	43d8                	lw	a4,4(a5)
      ++matches;
     2f0:	41270733          	sub	a4,a4,s2
     2f4:	00173713          	seqz	a4,a4
     2f8:	95ba                	add	a1,a1,a4
  for (unsigned i = 0; i < history->count; ++i)
     2fa:	07a1                	addi	a5,a5,8
     2fc:	fef696e3          	bne	a3,a5,2e8 <push_frame+0x148>
  return matches + chess_history_occurrences(&search.history, key) >= 2;
     300:	962e                	add	a2,a2,a1
      !irreversible && !stack_empty() && is_threefold(key);
     302:	4785                	li	a5,1
     304:	f6c7fde3          	bgeu	a5,a2,27e <push_frame+0xde>
     308:	bf85                	j	278 <push_frame+0xd8>

0000030a <finish_frame>:

  return 0;
}

static alpha_beta_status finish_frame(int score) {
  move_node *node = movestack.top->mn;
     30a:	100007b7          	lui	a5,0x10000
     30e:	58078793          	addi	a5,a5,1408 # 10000580 <movestack>
     312:	43d0                	lw	a2,4(a5)
static alpha_beta_status finish_frame(int score) {
     314:	7155                	addi	sp,sp,-208
     316:	c5a2                	sw	s0,200(sp)
  if (movestack.top->next == NULL) {
     318:	424c                	lw	a1,4(a2)
static alpha_beta_status finish_frame(int score) {
     31a:	c786                	sw	ra,204(sp)
  move_node *node = movestack.top->mn;
     31c:	4200                	lw	s0,0(a2)
  if (movestack.top->next == NULL) {
     31e:	c9b5                	beqz	a1,392 <finish_frame+0x88>
  --movestack.stack_size;
     320:	4394                	lw	a3,0(a5)
     322:	c42a                	sw	a0,8(sp)
  free(wrapper);
     324:	8532                	mv	a0,a2
  --movestack.stack_size;
     326:	16fd                	addi	a3,a3,-1
  movestack.top = wrapper->next;
     328:	c3cc                	sw	a1,4(a5)
  --movestack.stack_size;
     32a:	c394                	sw	a3,0(a5)
  free(wrapper);
     32c:	51f030ef          	jal	404a <free>
                           SEARCH_INFINITY, node->repetition_key);
    }
    return search.status;
  }

  free(pop_move());
     330:	8522                	mv	a0,s0
     332:	519030ef          	jal	404a <free>
  move_node *parent = movestack.top->mn;
     336:	100007b7          	lui	a5,0x10000
     33a:	58078793          	addi	a5,a5,1408 # 10000580 <movestack>
     33e:	43dc                	lw	a5,4(a5)
  const int parent_score = -score;
     340:	4722                	lw	a4,8(sp)
  move_node *parent = movestack.top->mn;
     342:	439c                	lw	a5,0(a5)
  const int parent_score = -score;
     344:	40e00533          	neg	a0,a4
  /* The parent's cursor still identifies the move that led to this child. */
  if (!parent->has_move || parent_score > parent->best_score) {
     348:	0487c703          	lbu	a4,72(a5)
     34c:	ef1d                	bnez	a4,38a <finish_frame+0x80>
    parent->has_move = true;
    parent->best_score = parent_score;
    parent->best_move = (alpha_beta_move){
        .from_rank = (int)(parent->source_square / 8),
     34e:	5798                	lw	a4,40(a5)
        .from_file = (int)(parent->source_square % 8),
        .to = parent->cm,
     350:	0227d583          	lhu	a1,34(a5)
     354:	0247c603          	lbu	a2,36(a5)
        .from_rank = (int)(parent->source_square / 8),
     358:	00375813          	srli	a6,a4,0x3
    parent->has_move = true;
     35c:	4685                	li	a3,1
        .from_file = (int)(parent->source_square % 8),
     35e:	8b1d                	andi	a4,a4,7
    parent->best_score = parent_score;
     360:	df88                	sw	a0,56(a5)
    parent->best_move = (alpha_beta_move){
     362:	0307ae23          	sw	a6,60(a5)
     366:	c3b8                	sw	a4,64(a5)
     368:	04b79223          	sh	a1,68(a5)
     36c:	04c78323          	sb	a2,70(a5)
    parent->has_move = true;
     370:	04d78423          	sb	a3,72(a5)
    };
  }
  if (parent_score > parent->alpha)
     374:	5b98                	lw	a4,48(a5)
     376:	00a74863          	blt	a4,a0,386 <finish_frame+0x7c>
    parent->alpha = parent_score;
  return search.status;
     37a:	86c1a503          	lw	a0,-1940(gp) # 100005e0 <search>
}
     37e:	40be                	lw	ra,204(sp)
     380:	442e                	lw	s0,200(sp)
     382:	6169                	addi	sp,sp,208
     384:	8082                	ret
    parent->alpha = parent_score;
     386:	db88                	sw	a0,48(a5)
     388:	bfcd                	j	37a <finish_frame+0x70>
  if (!parent->has_move || parent_score > parent->best_score) {
     38a:	5f98                	lw	a4,56(a5)
     38c:	fea754e3          	bge	a4,a0,374 <finish_frame+0x6a>
     390:	bf7d                	j	34e <finish_frame+0x44>
        .depth = search.iteration_depth,
     392:	86c18693          	addi	a3,gp,-1940 # 100005e0 <search>
     396:	468c                	lw	a1,8(a3)
    if (search.iteration_depth == search.max_depth || !node->has_move) {
     398:	42d8                	lw	a4,4(a3)
    search.result = (alpha_beta_result){
     39a:	03c42e03          	lw	t3,60(s0)
     39e:	04042303          	lw	t1,64(s0)
     3a2:	04442883          	lw	a7,68(s0)
     3a6:	ce88                	sw	a0,24(a3)
        .has_move = node->has_move,
     3a8:	04844503          	lbu	a0,72(s0)
    if (search.iteration_depth == search.max_depth || !node->has_move) {
     3ac:	8f0d                	sub	a4,a4,a1
    search.has_result = true;
     3ae:	4805                	li	a6,1
    if (search.iteration_depth == search.max_depth || !node->has_move) {
     3b0:	00e03733          	snez	a4,a4
    search.result = (alpha_beta_result){
     3b4:	01c6a623          	sw	t3,12(a3)
     3b8:	0066a823          	sw	t1,16(a3)
     3bc:	0116aa23          	sw	a7,20(a3)
    search.has_result = true;
     3c0:	03068223          	sb	a6,36(a3)
    search.result = (alpha_beta_result){
     3c4:	cecc                	sw	a1,28(a3)
    if (search.iteration_depth == search.max_depth || !node->has_move) {
     3c6:	8f69                	and	a4,a4,a0
    search.result = (alpha_beta_result){
     3c8:	02a68023          	sb	a0,32(a3)
    if (search.iteration_depth == search.max_depth || !node->has_move) {
     3cc:	e31d                	bnez	a4,3f2 <finish_frame+0xe8>
  --movestack.stack_size;
     3ce:	4398                	lw	a4,0(a5)
  free(wrapper);
     3d0:	8532                	mv	a0,a2
  movestack.top = wrapper->next;
     3d2:	0007a223          	sw	zero,4(a5)
  --movestack.stack_size;
     3d6:	177d                	addi	a4,a4,-1
     3d8:	c398                	sw	a4,0(a5)
  free(wrapper);
     3da:	471030ef          	jal	404a <free>
      free(pop_move());
     3de:	8522                	mv	a0,s0
     3e0:	46b030ef          	jal	404a <free>
}
     3e4:	40be                	lw	ra,204(sp)
     3e6:	442e                	lw	s0,200(sp)
      search.status = ALPHA_BETA_DONE;
     3e8:	4509                	li	a0,2
     3ea:	86a1a623          	sw	a0,-1940(gp) # 100005e0 <search>
}
     3ee:	6169                	addi	sp,sp,208
     3f0:	8082                	ret
      *node = initial_node(node->cb, search.iteration_depth, -SEARCH_INFINITY,
     3f2:	00042883          	lw	a7,0(s0)
     3f6:	00442803          	lw	a6,4(s0)
     3fa:	00842383          	lw	t2,8(s0)
     3fe:	00c42283          	lw	t0,12(s0)
     402:	01042f83          	lw	t6,16(s0)
     406:	01442f03          	lw	t5,20(s0)
     40a:	01842e83          	lw	t4,24(s0)
     40e:	01c42e03          	lw	t3,28(s0)
     412:	02045303          	lhu	t1,32(s0)
      ++search.iteration_depth;
     416:	00158793          	addi	a5,a1,1
     41a:	c3ca                	sw	s2,196(sp)
     41c:	c1ce                	sw	s3,192(sp)
  return (move_node){
     41e:	04000613          	li	a2,64
     422:	4581                	li	a1,0
     424:	0108                	addi	a0,sp,128
      ++search.iteration_depth;
     426:	c69c                	sw	a5,8(a3)
     428:	d63e                	sw	a5,44(sp)
     42a:	de46                	sw	a7,60(sp)
     42c:	d446                	sw	a7,40(sp)
     42e:	c0c2                	sw	a6,64(sp)
     430:	d242                	sw	a6,36(sp)
     432:	c29e                	sw	t2,68(sp)
     434:	d01e                	sw	t2,32(sp)
     436:	c496                	sw	t0,72(sp)
     438:	ce16                	sw	t0,28(sp)
     43a:	c6fe                	sw	t6,76(sp)
     43c:	cc7e                	sw	t6,24(sp)
     43e:	c8fa                	sw	t5,80(sp)
     440:	ca7a                	sw	t5,20(sp)
     442:	caf6                	sw	t4,84(sp)
     444:	c876                	sw	t4,16(sp)
     446:	ccf2                	sw	t3,88(sp)
     448:	c672                	sw	t3,12(sp)
     44a:	04611e23          	sh	t1,92(sp)
     44e:	c41a                	sw	t1,8(sp)
      *node = initial_node(node->cb, search.iteration_depth, -SEARCH_INFINITY,
     450:	05042903          	lw	s2,80(s0)
     454:	05442983          	lw	s3,84(s0)
  return (move_node){
     458:	28c040ef          	jal	46e4 <memset>
     45c:	57b2                	lw	a5,44(sp)
     45e:	58a2                	lw	a7,40(sp)
     460:	5812                	lw	a6,36(sp)
     462:	5382                	lw	t2,32(sp)
     464:	42f2                	lw	t0,28(sp)
     466:	4fe2                	lw	t6,24(sp)
     468:	4f52                	lw	t5,20(sp)
     46a:	4ec2                	lw	t4,16(sp)
     46c:	4e32                	lw	t3,12(sp)
     46e:	4322                	lw	t1,8(sp)
     470:	7761                	lui	a4,0xffff8
     472:	0705                	addi	a4,a4,1 # ffff8001 <_stack_top+0xeffe8001>
     474:	6621                	lui	a2,0x8
     476:	167d                	addi	a2,a2,-1 # 7fff <_data_load_start+0x26e7>
     478:	c93a                	sw	a4,144(sp)
     47a:	cd3a                	sw	a4,152(sp)
     47c:	c73e                	sw	a5,140(sp)
     47e:	d0c6                	sw	a7,96(sp)
     480:	d2c2                	sw	a6,100(sp)
     482:	d49e                	sw	t2,104(sp)
     484:	d696                	sw	t0,108(sp)
     486:	d8fe                	sw	t6,112(sp)
     488:	dafa                	sw	t5,116(sp)
     48a:	dcf6                	sw	t4,120(sp)
     48c:	def2                	sw	t3,124(sp)
     48e:	08611023          	sh	t1,128(sp)
     492:	d94a                	sw	s2,176(sp)
     494:	db4e                	sw	s3,180(sp)
     496:	cb32                	sw	a2,148(sp)
      *node = initial_node(node->cb, search.iteration_depth, -SEARCH_INFINITY,
     498:	109c                	addi	a5,sp,96
     49a:	86c18693          	addi	a3,gp,-1940 # 100005e0 <search>
     49e:	4798                	lw	a4,8(a5)
     4a0:	438c                	lw	a1,0(a5)
     4a2:	43d0                	lw	a2,4(a5)
     4a4:	c418                	sw	a4,8(s0)
     4a6:	c00c                	sw	a1,0(s0)
     4a8:	c050                	sw	a2,4(s0)
     4aa:	47d8                	lw	a4,12(a5)
     4ac:	07c1                	addi	a5,a5,16
     4ae:	0441                	addi	s0,s0,16
     4b0:	fee42e23          	sw	a4,-4(s0)
     4b4:	0198                	addi	a4,sp,192
     4b6:	fee794e3          	bne	a5,a4,49e <finish_frame+0x194>
    return search.status;
     4ba:	4288                	lw	a0,0(a3)
     4bc:	491e                	lw	s2,196(sp)
     4be:	498e                	lw	s3,192(sp)
     4c0:	bd7d                	j	37e <finish_frame+0x74>

000004c2 <hash_map_clear>:
void hash_map_clear(hash_map *map) {
     4c2:	1141                	addi	sp,sp,-16
     4c4:	c422                	sw	s0,8(sp)
  memset(map->bucket_heads, 0, sizeof map->bucket_heads);
     4c6:	6605                	lui	a2,0x1
void hash_map_clear(hash_map *map) {
     4c8:	842a                	mv	s0,a0
  memset(map->bucket_heads, 0, sizeof map->bucket_heads);
     4ca:	6511                	lui	a0,0x4
     4cc:	9522                	add	a0,a0,s0
     4ce:	80060613          	addi	a2,a2,-2048 # 800 <start_alpha_beta+0x58>
     4d2:	4581                	li	a1,0
void hash_map_clear(hash_map *map) {
     4d4:	c606                	sw	ra,12(sp)
  memset(map->bucket_heads, 0, sizeof map->bucket_heads);
     4d6:	20e040ef          	jal	46e4 <memset>
  map->next_slot = 0u;
     4da:	6795                	lui	a5,0x5
     4dc:	943e                	add	s0,s0,a5
}
     4de:	40b2                	lw	ra,12(sp)
  map->next_slot = 0u;
     4e0:	00041023          	sh	zero,0(s0)
  map->full = false;
     4e4:	00040123          	sb	zero,2(s0)
}
     4e8:	4422                	lw	s0,8(sp)
     4ea:	0141                	addi	sp,sp,16
     4ec:	8082                	ret

000004ee <hash_map_get>:
  for (hash_map_slot slot = map->bucket_heads[hash_map_bucket(hash)];
     4ee:	6709                	lui	a4,0x2
  return (size_t)(hash & (ALPHA_BETA_HASH_MAP_CAPACITY - 1u));
     4f0:	3ff5f793          	andi	a5,a1,1023
  for (hash_map_slot slot = map->bucket_heads[hash_map_bucket(hash)];
     4f4:	97ba                	add	a5,a5,a4
     4f6:	0786                	slli	a5,a5,0x1
     4f8:	97aa                	add	a5,a5,a0
     4fa:	0007d783          	lhu	a5,0(a5) # 5000 <__sread+0x32>
       slot != 0u; slot = map->next[slot - 1u]) {
     4fe:	40070893          	addi	a7,a4,1024 # 2400 <ponder.part.0+0x198>
     502:	e789                	bnez	a5,50c <hash_map_get+0x1e>
     504:	a805                	j	534 <hash_map_get+0x46>
     506:	00075783          	lhu	a5,0(a4)
     50a:	c78d                	beqz	a5,534 <hash_map_get+0x46>
    if (map->entries[slot - 1u].hash == hash)
     50c:	17fd                	addi	a5,a5,-1
       slot != 0u; slot = map->next[slot - 1u]) {
     50e:	01178733          	add	a4,a5,a7
    if (map->entries[slot - 1u].hash == hash)
     512:	0792                	slli	a5,a5,0x4
     514:	97aa                	add	a5,a5,a0
     516:	0007a803          	lw	a6,0(a5)
       slot != 0u; slot = map->next[slot - 1u]) {
     51a:	0706                	slli	a4,a4,0x1
     51c:	972a                	add	a4,a4,a0
    if (map->entries[slot - 1u].hash == hash)
     51e:	feb814e3          	bne	a6,a1,506 <hash_map_get+0x18>
     522:	0047a803          	lw	a6,4(a5)
     526:	fec810e3          	bne	a6,a2,506 <hash_map_get+0x18>
  if (score != NULL)
     52a:	c299                	beqz	a3,530 <hash_map_get+0x42>
    *score = map->entries[slot - 1u].score;
     52c:	479c                	lw	a5,8(a5)
     52e:	c29c                	sw	a5,0(a3)
  return true;
     530:	4505                	li	a0,1
}
     532:	8082                	ret
    return false;
     534:	4501                	li	a0,0
     536:	8082                	ret

00000538 <hash_map_put>:
  return (size_t)(hash & (ALPHA_BETA_HASH_MAP_CAPACITY - 1u));
     538:	3ff5f313          	andi	t1,a1,1023
     53c:	0306                	slli	t1,t1,0x1
     53e:	932a                	add	t1,t1,a0
  for (hash_map_slot slot = map->bucket_heads[hash_map_bucket(hash)];
     540:	6791                	lui	a5,0x4
     542:	979a                	add	a5,a5,t1
     544:	0007df83          	lhu	t6,0(a5) # 4000 <__umoddi3+0x310>
       slot != 0u; slot = map->next[slot - 1u]) {
     548:	020f8b63          	beqz	t6,57e <hash_map_put+0x46>
     54c:	6889                	lui	a7,0x2
     54e:	40088893          	addi	a7,a7,1024 # 2400 <ponder.part.0+0x198>
  for (hash_map_slot slot = map->bucket_heads[hash_map_bucket(hash)];
     552:	87fe                	mv	a5,t6
     554:	a021                	j	55c <hash_map_put+0x24>
       slot != 0u; slot = map->next[slot - 1u]) {
     556:	00075783          	lhu	a5,0(a4)
     55a:	c395                	beqz	a5,57e <hash_map_put+0x46>
    if (map->entries[slot - 1u].hash == hash)
     55c:	17fd                	addi	a5,a5,-1
       slot != 0u; slot = map->next[slot - 1u]) {
     55e:	01178733          	add	a4,a5,a7
    if (map->entries[slot - 1u].hash == hash)
     562:	0792                	slli	a5,a5,0x4
     564:	97aa                	add	a5,a5,a0
     566:	0007a803          	lw	a6,0(a5)
       slot != 0u; slot = map->next[slot - 1u]) {
     56a:	0706                	slli	a4,a4,0x1
     56c:	972a                	add	a4,a4,a0
    if (map->entries[slot - 1u].hash == hash)
     56e:	feb814e3          	bne	a6,a1,556 <hash_map_put+0x1e>
     572:	0047a803          	lw	a6,4(a5)
     576:	fec810e3          	bne	a6,a2,556 <hash_map_put+0x1e>
    map->entries[existing - 1u].score = score;
     57a:	c794                	sw	a3,8(a5)
}
     57c:	8082                	ret
  const size_t index = map->next_slot;
     57e:	6795                	lui	a5,0x5
     580:	97aa                	add	a5,a5,a0
     582:	0007d883          	lhu	a7,0(a5) # 5000 <__sread+0x32>
  if (map->full) {
     586:	0027cf03          	lbu	t5,2(a5)
  const hash_map_slot slot = (hash_map_slot)(index + 1u);
     58a:	00188e13          	addi	t3,a7,1
     58e:	0e42                	slli	t3,t3,0x10
     590:	010e5e13          	srli	t3,t3,0x10
  if (map->full) {
     594:	00489e93          	slli	t4,a7,0x4
     598:	040f0d63          	beqz	t5,5f2 <hash_map_put+0xba>
    const size_t old_bucket = hash_map_bucket(map->entries[index].hash);
     59c:	01d507b3          	add	a5,a0,t4
  return (size_t)(hash & (ALPHA_BETA_HASH_MAP_CAPACITY - 1u));
     5a0:	439c                	lw	a5,0(a5)
    hash_map_slot *link = &map->bucket_heads[old_bucket];
     5a2:	6709                	lui	a4,0x2
  return (size_t)(hash & (ALPHA_BETA_HASH_MAP_CAPACITY - 1u));
     5a4:	3ff7f793          	andi	a5,a5,1023
    hash_map_slot *link = &map->bucket_heads[old_bucket];
     5a8:	97ba                	add	a5,a5,a4
     5aa:	0786                	slli	a5,a5,0x1
     5ac:	97aa                	add	a5,a5,a0
     5ae:	0007d703          	lhu	a4,0(a5)
    while (*link != slot)
     5b2:	02ee0263          	beq	t3,a4,5d6 <hash_map_put+0x9e>
      link = &map->next[*link - 1u];
     5b6:	6f89                	lui	t6,0x2
     5b8:	3fff8f93          	addi	t6,t6,1023 # 23ff <ponder.part.0+0x197>
     5bc:	01f707b3          	add	a5,a4,t6
     5c0:	0786                	slli	a5,a5,0x1
     5c2:	97aa                	add	a5,a5,a0
     5c4:	883a                	mv	a6,a4
     5c6:	0007d703          	lhu	a4,0(a5)
    while (*link != slot)
     5ca:	feee19e3          	bne	t3,a4,5bc <hash_map_put+0x84>
      link = &map->next[*link - 1u];
     5ce:	01f807b3          	add	a5,a6,t6
     5d2:	0786                	slli	a5,a5,0x1
     5d4:	97aa                	add	a5,a5,a0
    *link = map->next[index];
     5d6:	6709                	lui	a4,0x2
     5d8:	40070713          	addi	a4,a4,1024 # 2400 <ponder.part.0+0x198>
     5dc:	9746                	add	a4,a4,a7
     5de:	0706                	slli	a4,a4,0x1
     5e0:	972a                	add	a4,a4,a0
     5e2:	00075803          	lhu	a6,0(a4)
  map->next[index] = *head;
     5e6:	6711                	lui	a4,0x4
     5e8:	971a                	add	a4,a4,t1
    *link = map->next[index];
     5ea:	01079023          	sh	a6,0(a5)
  map->next[index] = *head;
     5ee:	00075f83          	lhu	t6,0(a4) # 4000 <__umoddi3+0x310>
     5f2:	6789                	lui	a5,0x2
     5f4:	40078793          	addi	a5,a5,1024 # 2400 <ponder.part.0+0x198>
     5f8:	98be                	add	a7,a7,a5
     5fa:	0886                	slli	a7,a7,0x1
     5fc:	01d507b3          	add	a5,a0,t4
  map->entries[index] = (hash_map_entry){.hash = hash, .score = score};
     600:	c794                	sw	a3,8(a5)
     602:	c38c                	sw	a1,0(a5)
     604:	c3d0                	sw	a2,4(a5)
  map->next[index] = *head;
     606:	98aa                	add	a7,a7,a0
  *head = slot;
     608:	6711                	lui	a4,0x4
  map->next_slot = (hash_map_slot)(slot & (ALPHA_BETA_HASH_MAP_CAPACITY - 1u));
     60a:	3ffe7793          	andi	a5,t3,1023
  map->next[index] = *head;
     60e:	01f89023          	sh	t6,0(a7)
  *head = slot;
     612:	933a                	add	t1,t1,a4
  map->full = map->full || map->next_slot == 0u;
     614:	0017b693          	seqz	a3,a5
  map->next_slot = (hash_map_slot)(slot & (ALPHA_BETA_HASH_MAP_CAPACITY - 1u));
     618:	6715                	lui	a4,0x5
  *head = slot;
     61a:	01c31023          	sh	t3,0(t1)
  map->next_slot = (hash_map_slot)(slot & (ALPHA_BETA_HASH_MAP_CAPACITY - 1u));
     61e:	953a                	add	a0,a0,a4
  map->full = map->full || map->next_slot == 0u;
     620:	00df6f33          	or	t5,t5,a3
     624:	01e50123          	sb	t5,2(a0) # 4002 <__umoddi3+0x312>
  map->next_slot = (hash_map_slot)(slot & (ALPHA_BETA_HASH_MAP_CAPACITY - 1u));
     628:	00f51023          	sh	a5,0(a0)
  map->full = map->full || map->next_slot == 0u;
     62c:	8082                	ret

0000062e <push_move>:
  if (new_move == NULL) {
     62e:	c90d                	beqz	a0,660 <push_move+0x32>
bool push_move(move_node *new_move) {
     630:	1101                	addi	sp,sp,-32
     632:	c62a                	sw	a0,12(sp)
  move_node_stack_wrapper *wrapper = malloc(sizeof *wrapper);
     634:	4521                	li	a0,8
bool push_move(move_node *new_move) {
     636:	ce06                	sw	ra,28(sp)
  move_node_stack_wrapper *wrapper = malloc(sizeof *wrapper);
     638:	207030ef          	jal	403e <malloc>
     63c:	872a                	mv	a4,a0
  if (wrapper == NULL) {
     63e:	c11d                	beqz	a0,664 <push_move+0x36>
  wrapper->mn = new_move;
     640:	47b2                	lw	a5,12(sp)
}
     642:	40f2                	lw	ra,28(sp)
  wrapper->mn = new_move;
     644:	c11c                	sw	a5,0(a0)
  wrapper->next = movestack.top;
     646:	100007b7          	lui	a5,0x10000
     64a:	58078793          	addi	a5,a5,1408 # 10000580 <movestack>
  ++movestack.stack_size;
     64e:	4394                	lw	a3,0(a5)
  wrapper->next = movestack.top;
     650:	43d0                	lw	a2,4(a5)
  return true;
     652:	4505                	li	a0,1
  ++movestack.stack_size;
     654:	96aa                	add	a3,a3,a0
     656:	c394                	sw	a3,0(a5)
  wrapper->next = movestack.top;
     658:	c350                	sw	a2,4(a4)
  movestack.top = wrapper;
     65a:	c3d8                	sw	a4,4(a5)
}
     65c:	6105                	addi	sp,sp,32
     65e:	8082                	ret
    return false;
     660:	4501                	li	a0,0
}
     662:	8082                	ret
     664:	40f2                	lw	ra,28(sp)
    return false;
     666:	4501                	li	a0,0
}
     668:	6105                	addi	sp,sp,32
     66a:	8082                	ret

0000066c <pop_move>:
  move_node_stack_wrapper *wrapper = movestack.top;
     66c:	100007b7          	lui	a5,0x10000
     670:	58078793          	addi	a5,a5,1408 # 10000580 <movestack>
     674:	43c8                	lw	a0,4(a5)
  if (wrapper == NULL) {
     676:	c10d                	beqz	a0,698 <pop_move+0x2c>
  --movestack.stack_size;
     678:	4398                	lw	a4,0(a5)
  move_node *node = wrapper->mn;
     67a:	4114                	lw	a3,0(a0)
  movestack.top = wrapper->next;
     67c:	4150                	lw	a2,4(a0)
move_node *pop_move(void) {
     67e:	1101                	addi	sp,sp,-32
     680:	ce06                	sw	ra,28(sp)
  --movestack.stack_size;
     682:	177d                	addi	a4,a4,-1 # 4fff <__sread+0x31>
  move_node *node = wrapper->mn;
     684:	c636                	sw	a3,12(sp)
  --movestack.stack_size;
     686:	c398                	sw	a4,0(a5)
  movestack.top = wrapper->next;
     688:	c3d0                	sw	a2,4(a5)
  free(wrapper);
     68a:	1c1030ef          	jal	404a <free>
     68e:	46b2                	lw	a3,12(sp)
}
     690:	40f2                	lw	ra,28(sp)
     692:	8536                	mv	a0,a3
     694:	6105                	addi	sp,sp,32
     696:	8082                	ret
     698:	4681                	li	a3,0
     69a:	8536                	mv	a0,a3
     69c:	8082                	ret

0000069e <stack_empty>:
bool stack_empty(void) { return movestack.top == NULL; }
     69e:	8101a503          	lw	a0,-2032(gp) # 10000584 <movestack+0x4>
     6a2:	00153513          	seqz	a0,a0
     6a6:	8082                	ret

000006a8 <chess_history_record>:
                          const struct chessboard *after) {
     6a8:	1101                	addi	sp,sp,-32
     6aa:	87b2                	mv	a5,a2
     6ac:	ca26                	sw	s1,20(sp)
     6ae:	882e                	mv	a6,a1
     6b0:	84ae                	mv	s1,a1
     6b2:	8736                	mv	a4,a3
  if (chessboard_move_is_irreversible(before, move.from_rank, move.from_file,
     6b4:	4250                	lw	a2,4(a2)
     6b6:	4794                	lw	a3,8(a5)
     6b8:	438c                	lw	a1,0(a5)
                          const struct chessboard *after) {
     6ba:	cc22                	sw	s0,24(sp)
     6bc:	842a                	mv	s0,a0
  if (chessboard_move_is_irreversible(before, move.from_rank, move.from_file,
     6be:	8542                	mv	a0,a6
                          const struct chessboard *after) {
     6c0:	ce06                	sw	ra,28(sp)
  if (chessboard_move_is_irreversible(before, move.from_rank, move.from_file,
     6c2:	6d5000ef          	jal	1596 <chessboard_move_is_irreversible>
     6c6:	c911                	beqz	a0,6da <chess_history_record+0x32>
    history->count = 0;
     6c8:	4a042823          	sw	zero,1200(s0)
    history->next = 0;
     6cc:	4a042a23          	sw	zero,1204(s0)
}
     6d0:	40f2                	lw	ra,28(sp)
     6d2:	4462                	lw	s0,24(sp)
     6d4:	44d2                	lw	s1,20(sp)
     6d6:	6105                	addi	sp,sp,32
     6d8:	8082                	ret
  history->keys[history->next] = chessboard_repetition_key(before);
     6da:	4b442703          	lw	a4,1204(s0)
     6de:	8526                	mv	a0,s1
     6e0:	c63a                	sw	a4,12(sp)
     6e2:	7f9000ef          	jal	16da <chessboard_repetition_key>
     6e6:	4732                	lw	a4,12(sp)
  if (++history->next == CHESS_HISTORY_CAPACITY)
     6e8:	4b442783          	lw	a5,1204(s0)
  if (history->count < CHESS_HISTORY_CAPACITY)
     6ec:	4b042603          	lw	a2,1200(s0)
  history->keys[history->next] = chessboard_repetition_key(before);
     6f0:	070e                	slli	a4,a4,0x3
     6f2:	00e406b3          	add	a3,s0,a4
    history->next = 0;
     6f6:	f6b78713          	addi	a4,a5,-149
     6fa:	00e03733          	snez	a4,a4
     6fe:	40e00733          	neg	a4,a4
  if (++history->next == CHESS_HISTORY_CAPACITY)
     702:	0785                	addi	a5,a5,1
    history->next = 0;
     704:	8ff9                	and	a5,a5,a4
  history->keys[history->next] = chessboard_repetition_key(before);
     706:	c288                	sw	a0,0(a3)
     708:	c2cc                	sw	a1,4(a3)
  if (++history->next == CHESS_HISTORY_CAPACITY)
     70a:	4af42a23          	sw	a5,1204(s0)
  if (history->count < CHESS_HISTORY_CAPACITY)
     70e:	09500793          	li	a5,149
     712:	fac7efe3          	bltu	a5,a2,6d0 <chess_history_record+0x28>
    ++history->count;
     716:	0605                	addi	a2,a2,1
}
     718:	40f2                	lw	ra,28(sp)
    ++history->count;
     71a:	4ac42823          	sw	a2,1200(s0)
}
     71e:	4462                	lw	s0,24(sp)
     720:	44d2                	lw	s1,20(sp)
     722:	6105                	addi	sp,sp,32
     724:	8082                	ret

00000726 <chess_history_occurrences>:
unsigned chess_history_occurrences(const chess_history *history, uint64_t key) {
     726:	87aa                	mv	a5,a0
  for (unsigned i = 0; i < history->count; ++i)
     728:	4b052503          	lw	a0,1200(a0)
     72c:	c105                	beqz	a0,74c <chess_history_occurrences+0x26>
     72e:	050e                	slli	a0,a0,0x3
     730:	00a786b3          	add	a3,a5,a0
  unsigned matches = 0;
     734:	4501                	li	a0,0
    if (history->keys[i] == key)
     736:	4398                	lw	a4,0(a5)
     738:	00b71763          	bne	a4,a1,746 <chess_history_occurrences+0x20>
     73c:	43d8                	lw	a4,4(a5)
      ++matches;
     73e:	8f11                	sub	a4,a4,a2
     740:	00173713          	seqz	a4,a4
     744:	953a                	add	a0,a0,a4
  for (unsigned i = 0; i < history->count; ++i)
     746:	07a1                	addi	a5,a5,8
     748:	fed797e3          	bne	a5,a3,736 <chess_history_occurrences+0x10>
}
     74c:	8082                	ret

0000074e <cancel_alpha_beta>:
void cancel_alpha_beta(void) {
     74e:	1141                	addi	sp,sp,-16
     750:	c04a                	sw	s2,0(sp)
  if (search.status == ALPHA_BETA_RUNNING) {
     752:	86c1a703          	lw	a4,-1940(gp) # 100005e0 <search>
void cancel_alpha_beta(void) {
     756:	c606                	sw	ra,12(sp)
  if (search.status == ALPHA_BETA_RUNNING) {
     758:	4785                	li	a5,1
     75a:	00f70863          	beq	a4,a5,76a <cancel_alpha_beta+0x1c>
}
     75e:	40b2                	lw	ra,12(sp)
  search.status = ALPHA_BETA_IDLE;
     760:	8601a623          	sw	zero,-1940(gp) # 100005e0 <search>
}
     764:	4902                	lw	s2,0(sp)
     766:	0141                	addi	sp,sp,16
     768:	8082                	ret
     76a:	c422                	sw	s0,8(sp)
bool stack_empty(void) { return movestack.top == NULL; }
     76c:	10000437          	lui	s0,0x10000
     770:	58040413          	addi	s0,s0,1408 # 10000580 <movestack>
     774:	4048                	lw	a0,4(s0)
    while (!stack_empty())
     776:	c51d                	beqz	a0,7a4 <cancel_alpha_beta+0x56>
     778:	c226                	sw	s1,4(sp)
  --movestack.stack_size;
     77a:	401c                	lw	a5,0(s0)
  movestack.top = wrapper->next;
     77c:	4158                	lw	a4,4(a0)
  move_node *node = wrapper->mn;
     77e:	4104                	lw	s1,0(a0)
  --movestack.stack_size;
     780:	17fd                	addi	a5,a5,-1
     782:	c01c                	sw	a5,0(s0)
  movestack.top = wrapper->next;
     784:	c058                	sw	a4,4(s0)
  free(wrapper);
     786:	0c5030ef          	jal	404a <free>
      free(pop_move());
     78a:	8526                	mv	a0,s1
     78c:	0bf030ef          	jal	404a <free>
bool stack_empty(void) { return movestack.top == NULL; }
     790:	4048                	lw	a0,4(s0)
    while (!stack_empty())
     792:	f565                	bnez	a0,77a <cancel_alpha_beta+0x2c>
     794:	4422                	lw	s0,8(sp)
}
     796:	40b2                	lw	ra,12(sp)
  search.status = ALPHA_BETA_IDLE;
     798:	8601a623          	sw	zero,-1940(gp) # 100005e0 <search>
     79c:	4492                	lw	s1,4(sp)
}
     79e:	4902                	lw	s2,0(sp)
     7a0:	0141                	addi	sp,sp,16
     7a2:	8082                	ret
     7a4:	4422                	lw	s0,8(sp)
     7a6:	bf65                	j	75e <cancel_alpha_beta+0x10>

000007a8 <start_alpha_beta>:
bool start_alpha_beta(struct chessboard cb, int max_depth) {
     7a8:	7159                	addi	sp,sp,-112
     7aa:	d4a2                	sw	s0,104(sp)
     7ac:	02200613          	li	a2,34
     7b0:	842e                	mv	s0,a1
     7b2:	85aa                	mv	a1,a0
     7b4:	1868                	addi	a0,sp,60
     7b6:	d686                	sw	ra,108(sp)
     7b8:	0b2040ef          	jal	486a <memcpy>
  if (max_depth < 0)
     7bc:	00044663          	bltz	s0,7c8 <start_alpha_beta+0x20>
  cancel_alpha_beta();
     7c0:	3779                	jal	74e <cancel_alpha_beta>
  if (!stack_empty())
     7c2:	8101a783          	lw	a5,-2032(gp) # 10000584 <movestack+0x4>
     7c6:	c791                	beqz	a5,7d2 <start_alpha_beta+0x2a>
    return false;
     7c8:	4501                	li	a0,0
}
     7ca:	50b6                	lw	ra,108(sp)
     7cc:	5426                	lw	s0,104(sp)
     7ce:	6165                	addi	sp,sp,112
     7d0:	8082                	ret
  if (!push_frame(cb, search.iteration_depth, -SEARCH_INFINITY, SEARCH_INFINITY,
     7d2:	56f2                	lw	a3,60(sp)
     7d4:	4796                	lw	a5,68(sp)
     7d6:	4706                	lw	a4,64(sp)
     7d8:	c036                	sw	a3,0(sp)
     7da:	c43e                	sw	a5,8(sp)
     7dc:	46a6                	lw	a3,72(sp)
     7de:	47c6                	lw	a5,80(sp)
     7e0:	c23a                	sw	a4,4(sp)
     7e2:	4736                	lw	a4,76(sp)
     7e4:	c636                	sw	a3,12(sp)
     7e6:	ca3e                	sw	a5,20(sp)
     7e8:	46d6                	lw	a3,84(sp)
     7ea:	05c15783          	lhu	a5,92(sp)
     7ee:	c83a                	sw	a4,16(sp)
     7f0:	4766                	lw	a4,88(sp)
     7f2:	cc36                	sw	a3,24(sp)
     7f4:	02f11023          	sh	a5,32(sp)
     7f8:	66a1                	lui	a3,0x8
     7fa:	7661                	lui	a2,0xffff8
     7fc:	ce3a                	sw	a4,28(sp)
  search.has_result = false;
     7fe:	86c18793          	addi	a5,gp,-1940 # 100005e0 <search>
  search.iteration_depth = max_depth == 0 ? 0 : 1;
     802:	008035b3          	snez	a1,s0
  if (!push_frame(cb, search.iteration_depth, -SEARCH_INFINITY, SEARCH_INFINITY,
     806:	16fd                	addi	a3,a3,-1 # 7fff <_data_load_start+0x26e7>
     808:	0605                	addi	a2,a2,1 # ffff8001 <_stack_top+0xeffe8001>
     80a:	4701                	li	a4,0
     80c:	850a                	mv	a0,sp
  search.max_depth = max_depth;
     80e:	c3c0                	sw	s0,4(a5)
  search.iteration_depth = max_depth == 0 ? 0 : 1;
     810:	c78c                	sw	a1,8(a5)
  search.has_result = false;
     812:	02078223          	sb	zero,36(a5)
    search.history.count = 0;
     816:	4c07ac23          	sw	zero,1240(a5)
  if (!push_frame(cb, search.iteration_depth, -SEARCH_INFINITY, SEARCH_INFINITY,
     81a:	3259                	jal	1a0 <push_frame>
     81c:	86c18793          	addi	a5,gp,-1940 # 100005e0 <search>
     820:	c519                	beqz	a0,82e <start_alpha_beta+0x86>
}
     822:	50b6                	lw	ra,108(sp)
     824:	5426                	lw	s0,104(sp)
  search.status = ALPHA_BETA_RUNNING;
     826:	4705                	li	a4,1
     828:	c398                	sw	a4,0(a5)
}
     82a:	6165                	addi	sp,sp,112
     82c:	8082                	ret
    search.status = ALPHA_BETA_ERROR;
     82e:	470d                	li	a4,3
     830:	c398                	sw	a4,0(a5)
    return false;
     832:	bf61                	j	7ca <start_alpha_beta+0x22>

00000834 <start_alpha_beta_with_history>:
  if (max_depth < 0)
     834:	0605c463          	bltz	a1,89c <start_alpha_beta_with_history+0x68>
                                   const chess_history *history) {
     838:	715d                	addi	sp,sp,-80
     83a:	c4a2                	sw	s0,72(sp)
     83c:	c2a6                	sw	s1,68(sp)
     83e:	c0ca                	sw	s2,64(sp)
     840:	84aa                	mv	s1,a0
     842:	c686                	sw	ra,76(sp)
     844:	8932                	mv	s2,a2
     846:	842e                	mv	s0,a1
  cancel_alpha_beta();
     848:	3719                	jal	74e <cancel_alpha_beta>
  if (!stack_empty())
     84a:	8101a783          	lw	a5,-2032(gp) # 10000584 <movestack+0x4>
    return false;
     84e:	4501                	li	a0,0
  if (!stack_empty())
     850:	c799                	beqz	a5,85e <start_alpha_beta_with_history+0x2a>
}
     852:	40b6                	lw	ra,76(sp)
     854:	4426                	lw	s0,72(sp)
     856:	4496                	lw	s1,68(sp)
     858:	4906                	lw	s2,64(sp)
     85a:	6161                	addi	sp,sp,80
     85c:	8082                	ret
  search.has_result = false;
     85e:	86c18793          	addi	a5,gp,-1940 # 100005e0 <search>
     862:	02078223          	sb	zero,36(a5)
  if (history)
     866:	864a                	mv	a2,s2
     868:	02090c63          	beqz	s2,8a0 <start_alpha_beta_with_history+0x6c>
    search.history = *history;
     86c:	4b090693          	addi	a3,s2,1200
     870:	02878713          	addi	a4,a5,40
     874:	460c                	lw	a1,8(a2)
     876:	00062803          	lw	a6,0(a2)
     87a:	4248                	lw	a0,4(a2)
     87c:	c70c                	sw	a1,8(a4)
     87e:	01072023          	sw	a6,0(a4)
     882:	c348                	sw	a0,4(a4)
     884:	464c                	lw	a1,12(a2)
     886:	0641                	addi	a2,a2,16
     888:	0741                	addi	a4,a4,16
     88a:	feb72e23          	sw	a1,-4(a4)
     88e:	fed613e3          	bne	a2,a3,874 <start_alpha_beta_with_history+0x40>
     892:	4214                	lw	a3,0(a2)
     894:	c314                	sw	a3,0(a4)
     896:	4254                	lw	a3,4(a2)
     898:	c354                	sw	a3,4(a4)
     89a:	a029                	j	8a4 <start_alpha_beta_with_history+0x70>
    return false;
     89c:	4501                	li	a0,0
}
     89e:	8082                	ret
    search.history.count = 0;
     8a0:	4c07ac23          	sw	zero,1240(a5)
  search.iteration_depth = max_depth == 0 ? 0 : 1;
     8a4:	00803733          	snez	a4,s0
  if (!push_frame(cb, search.iteration_depth, -SEARCH_INFINITY, SEARCH_INFINITY,
     8a8:	85a6                	mv	a1,s1
     8aa:	02200613          	li	a2,34
     8ae:	0808                	addi	a0,sp,16
  search.iteration_depth = max_depth == 0 ? 0 : 1;
     8b0:	c798                	sw	a4,8(a5)
  search.max_depth = max_depth;
     8b2:	c3c0                	sw	s0,4(a5)
  search.iteration_depth = max_depth == 0 ? 0 : 1;
     8b4:	c63a                	sw	a4,12(sp)
  if (!push_frame(cb, search.iteration_depth, -SEARCH_INFINITY, SEARCH_INFINITY,
     8b6:	7b5030ef          	jal	486a <memcpy>
     8ba:	45b2                	lw	a1,12(sp)
     8bc:	66a1                	lui	a3,0x8
     8be:	7661                	lui	a2,0xffff8
     8c0:	0808                	addi	a0,sp,16
     8c2:	16fd                	addi	a3,a3,-1 # 7fff <_data_load_start+0x26e7>
     8c4:	0605                	addi	a2,a2,1 # ffff8001 <_stack_top+0xeffe8001>
     8c6:	4701                	li	a4,0
     8c8:	38e1                	jal	1a0 <push_frame>
     8ca:	86c18793          	addi	a5,gp,-1940 # 100005e0 <search>
     8ce:	c909                	beqz	a0,8e0 <start_alpha_beta_with_history+0xac>
}
     8d0:	40b6                	lw	ra,76(sp)
     8d2:	4426                	lw	s0,72(sp)
  search.status = ALPHA_BETA_RUNNING;
     8d4:	4705                	li	a4,1
     8d6:	c398                	sw	a4,0(a5)
}
     8d8:	4496                	lw	s1,68(sp)
     8da:	4906                	lw	s2,64(sp)
     8dc:	6161                	addi	sp,sp,80
     8de:	8082                	ret
    search.status = ALPHA_BETA_ERROR;
     8e0:	470d                	li	a4,3
     8e2:	c398                	sw	a4,0(a5)
    return false;
     8e4:	b7bd                	j	852 <start_alpha_beta_with_history+0x1e>

000008e6 <get_alpha_beta_result>:
  if (!search.has_result || result == NULL)
     8e6:	86c18793          	addi	a5,gp,-1940 # 100005e0 <search>
     8ea:	0247c603          	lbu	a2,36(a5)
     8ee:	00153693          	seqz	a3,a0
bool get_alpha_beta_result(alpha_beta_result *result) {
     8f2:	872a                	mv	a4,a0
  if (!search.has_result || result == NULL)
     8f4:	00164613          	xori	a2,a2,1
     8f8:	8ed1                	or	a3,a3,a2
     8fa:	e28d                	bnez	a3,91c <get_alpha_beta_result+0x36>
  *result = search.result;
     8fc:	4b88                	lw	a0,16(a5)
     8fe:	00c7a803          	lw	a6,12(a5)
     902:	4bcc                	lw	a1,20(a5)
     904:	4f90                	lw	a2,24(a5)
     906:	4fd4                	lw	a3,28(a5)
     908:	c348                	sw	a0,4(a4)
     90a:	01072023          	sw	a6,0(a4)
     90e:	c70c                	sw	a1,8(a4)
     910:	c750                	sw	a2,12(a4)
     912:	cb14                	sw	a3,16(a4)
     914:	539c                	lw	a5,32(a5)
  return true;
     916:	4505                	li	a0,1
  *result = search.result;
     918:	cb5c                	sw	a5,20(a4)
  return true;
     91a:	8082                	ret
    return false;
     91c:	4501                	li	a0,0
}
     91e:	8082                	ret

00000920 <run_next_step>:

alpha_beta_status run_next_step(void) {
     920:	7119                	addi	sp,sp,-128
     922:	daa6                	sw	s1,116(sp)
  if (search.status != ALPHA_BETA_RUNNING)
     924:	86c18493          	addi	s1,gp,-1940 # 100005e0 <search>
     928:	4088                	lw	a0,0(s1)
alpha_beta_status run_next_step(void) {
     92a:	de86                	sw	ra,124(sp)
  if (search.status != ALPHA_BETA_RUNNING)
     92c:	4785                	li	a5,1
     92e:	10f51763          	bne	a0,a5,a3c <run_next_step+0x11c>
    return search.status;

  move_node *node = movestack.top->mn;
     932:	8101a783          	lw	a5,-2032(gp) # 10000584 <movestack+0x4>
     936:	dca2                	sw	s0,120(sp)
     938:	4380                	lw	s0,0(a5)
  if (node->repeated_threefold) {
     93a:	05944783          	lbu	a5,89(s0)
     93e:	10079363          	bnez	a5,a44 <run_next_step+0x124>
    /* Score the draw one centipawn below equality from the root side's view. */
    const int ply = search.iteration_depth - node->depth;
    return finish_frame((ply & 1) ? -REPETITION_SCORE : REPETITION_SCORE);
  }
  if (node->alpha >= node->beta)
     942:	5818                	lw	a4,48(s0)
     944:	585c                	lw	a5,52(s0)
     946:	14f75663          	bge	a4,a5,a92 <run_next_step+0x172>
  while (node->source_square < 64) {
     94a:	5408                	lw	a0,40(s0)
     94c:	d8ca                	sw	s2,112(sp)
     94e:	03f00913          	li	s2,63
     952:	10a96463          	bltu	s2,a0,a5a <run_next_step+0x13a>
    node->cm = get_new_move(&node->cb, rank, file, node->cm.rank, node->cm.file,
     956:	02240683          	lb	a3,34(s0)
     95a:	02340703          	lb	a4,35(s0)
     95e:	02444783          	lbu	a5,36(s0)
     962:	00757613          	andi	a2,a0,7
     966:	00355593          	srli	a1,a0,0x3
     96a:	a02d                	j	994 <run_next_step+0x74>
    ++node->source_square;
     96c:	5408                	lw	a0,40(s0)
    node->cm =
     96e:	02040223          	sb	zero,36(s0)
     972:	4781                	li	a5,0
    ++node->source_square;
     974:	0505                	addi	a0,a0,1
        (struct chess_move){(int8_t)(node->source_square / 8),
     976:	00355593          	srli	a1,a0,0x3
     97a:	01859693          	slli	a3,a1,0x18
                            (int8_t)(node->source_square % 8), CHESS_EMPTY};
     97e:	00757613          	andi	a2,a0,7
        (struct chess_move){(int8_t)(node->source_square / 8),
     982:	86e1                	srai	a3,a3,0x18
    ++node->source_square;
     984:	d408                	sw	a0,40(s0)
    node->cm =
     986:	02d40123          	sb	a3,34(s0)
     98a:	02c401a3          	sb	a2,35(s0)
                            (int8_t)(node->source_square % 8), CHESS_EMPTY};
     98e:	8732                	mv	a4,a2
  while (node->source_square < 64) {
     990:	0ca96563          	bltu	s2,a0,a5a <run_next_step+0x13a>
    node->cm = get_new_move(&node->cb, rank, file, node->cm.rank, node->cm.file,
     994:	8522                	mv	a0,s0
     996:	24f1                	jal	c62 <get_new_move>
    if (node->cm.rank >= 0)
     998:	01851793          	slli	a5,a0,0x18
    node->cm = get_new_move(&node->cb, rank, file, node->cm.rank, node->cm.file,
     99c:	00855693          	srli	a3,a0,0x8
     9a0:	01055713          	srli	a4,a0,0x10
    if (node->cm.rank >= 0)
     9a4:	87e1                	srai	a5,a5,0x18
    node->cm = get_new_move(&node->cb, rank, file, node->cm.rank, node->cm.file,
     9a6:	02a40123          	sb	a0,34(s0)
     9aa:	02d401a3          	sb	a3,35(s0)
     9ae:	02e40223          	sb	a4,36(s0)
    if (node->cm.rank >= 0)
     9b2:	fa07cde3          	bltz	a5,96c <run_next_step+0x4c>
    const int ply = search.iteration_depth - node->depth;
    return finish_frame(-MATE_SCORE +
                        (ply < MAX_MATE_PLY ? ply : MAX_MATE_PLY));
  }

  const int from_rank = (int)(node->source_square / 8);
     9b6:	5410                	lw	a2,40(s0)
  const int from_file = (int)(node->source_square % 8);
  struct chessboard child;
  if (!chessboard_try_generated_move(&node->cb, from_rank, from_file, node->cm,
     9b8:	02444783          	lbu	a5,36(s0)
     9bc:	02245683          	lhu	a3,34(s0)
  const int from_file = (int)(node->source_square % 8);
     9c0:	00767913          	andi	s2,a2,7
  if (!chessboard_try_generated_move(&node->cb, from_rank, from_file, node->cm,
     9c4:	07c2                	slli	a5,a5,0x10
  const int from_rank = (int)(node->source_square / 8);
     9c6:	00365593          	srli	a1,a2,0x3
  if (!chessboard_try_generated_move(&node->cb, from_rank, from_file, node->cm,
     9ca:	8edd                	or	a3,a3,a5
     9cc:	864a                	mv	a2,s2
     9ce:	00f8                	addi	a4,sp,76
     9d0:	8522                	mv	a0,s0
     9d2:	c62e                	sw	a1,12(sp)
     9d4:	27c5                	jal	11b4 <chessboard_try_generated_move>
     9d6:	45b2                	lw	a1,12(sp)
     9d8:	cd39                	beqz	a0,a36 <run_next_step+0x116>
                                     &child))
    return search.status;

  if (node->depth == 0)
     9da:	545c                	lw	a5,44(s0)
     9dc:	cfdd                	beqz	a5,a9a <run_next_step+0x17a>
    return finish_frame(get_score(node));

  const bool irreversible = chessboard_move_is_irreversible(
     9de:	02444783          	lbu	a5,36(s0)
     9e2:	02245683          	lhu	a3,34(s0)
     9e6:	00f8                	addi	a4,sp,76
     9e8:	07c2                	slli	a5,a5,0x10
     9ea:	8edd                	or	a3,a3,a5
     9ec:	864a                	mv	a2,s2
     9ee:	8522                	mv	a0,s0
     9f0:	3a7000ef          	jal	1596 <chessboard_move_is_irreversible>
      &node->cb, from_rank, from_file, node->cm, &child);
  if (!push_frame(child, node->depth - 1, -node->beta, -node->alpha,
     9f4:	5814                	lw	a3,48(s0)
     9f6:	5850                	lw	a2,52(s0)
     9f8:	544c                	lw	a1,44(s0)
     9fa:	42b6                	lw	t0,76(sp)
     9fc:	4fc6                	lw	t6,80(sp)
     9fe:	4f56                	lw	t5,84(sp)
     a00:	4ee6                	lw	t4,88(sp)
     a02:	4e76                	lw	t3,92(sp)
     a04:	5306                	lw	t1,96(sp)
     a06:	5896                	lw	a7,100(sp)
     a08:	5826                	lw	a6,104(sp)
     a0a:	06c15783          	lhu	a5,108(sp)
  const bool irreversible = chessboard_move_is_irreversible(
     a0e:	872a                	mv	a4,a0
  if (!push_frame(child, node->depth - 1, -node->beta, -node->alpha,
     a10:	40d006b3          	neg	a3,a3
     a14:	40c00633          	neg	a2,a2
     a18:	15fd                	addi	a1,a1,-1
     a1a:	0808                	addi	a0,sp,16
     a1c:	c816                	sw	t0,16(sp)
     a1e:	ca7e                	sw	t6,20(sp)
     a20:	cc7a                	sw	t5,24(sp)
     a22:	ce76                	sw	t4,28(sp)
     a24:	d072                	sw	t3,32(sp)
     a26:	d21a                	sw	t1,36(sp)
     a28:	d446                	sw	a7,40(sp)
     a2a:	d642                	sw	a6,44(sp)
     a2c:	02f11823          	sh	a5,48(sp)
     a30:	f70ff0ef          	jal	1a0 <push_frame>
     a34:	cd5d                	beqz	a0,af2 <run_next_step+0x1d2>
                  irreversible)) {
    cancel_alpha_beta();
    search.status = ALPHA_BETA_ERROR;
  }
  return search.status;
     a36:	4088                	lw	a0,0(s1)
     a38:	5466                	lw	s0,120(sp)
     a3a:	5946                	lw	s2,112(sp)
}
     a3c:	50f6                	lw	ra,124(sp)
     a3e:	54d6                	lw	s1,116(sp)
     a40:	6109                	addi	sp,sp,128
     a42:	8082                	ret
    const int ply = search.iteration_depth - node->depth;
     a44:	4488                	lw	a0,8(s1)
     a46:	545c                	lw	a5,44(s0)
     a48:	8d1d                	sub	a0,a0,a5
    return finish_frame((ply & 1) ? -REPETITION_SCORE : REPETITION_SCORE);
     a4a:	8905                	andi	a0,a0,1
     a4c:	e111                	bnez	a0,a50 <run_next_step+0x130>
     a4e:	557d                	li	a0,-1
    return finish_frame(node->best_score);
     a50:	5466                	lw	s0,120(sp)
}
     a52:	50f6                	lw	ra,124(sp)
     a54:	54d6                	lw	s1,116(sp)
     a56:	6109                	addi	sp,sp,128
    return finish_frame(-MATE_SCORE +
     a58:	b84d                	j	30a <finish_frame>
    if (node->has_move)
     a5a:	04844783          	lbu	a5,72(s0)
     a5e:	ef85                	bnez	a5,a96 <run_next_step+0x176>
        (node->cb.flags & CHESS_BLACK_TO_MOVE) ? CHESS_BLACK : CHESS_WHITE;
     a60:	02044583          	lbu	a1,32(s0)
    if (!chessboard_in_check(&node->cb, color))
     a64:	8522                	mv	a0,s0
        (node->cb.flags & CHESS_BLACK_TO_MOVE) ? CHESS_BLACK : CHESS_WHITE;
     a66:	8185                	srli	a1,a1,0x1
    if (!chessboard_in_check(&node->cb, color))
     a68:	89a1                	andi	a1,a1,8
     a6a:	2721                	jal	1172 <chessboard_in_check>
     a6c:	cd09                	beqz	a0,a86 <run_next_step+0x166>
    const int ply = search.iteration_depth - node->depth;
     a6e:	449c                	lw	a5,8(s1)
     a70:	5454                	lw	a3,44(s0)
                        (ply < MAX_MATE_PLY ? ply : MAX_MATE_PLY));
     a72:	3e800713          	li	a4,1000
    const int ply = search.iteration_depth - node->depth;
     a76:	8f95                	sub	a5,a5,a3
                        (ply < MAX_MATE_PLY ? ply : MAX_MATE_PLY));
     a78:	00f75363          	bge	a4,a5,a7e <run_next_step+0x15e>
     a7c:	87ba                	mv	a5,a4
    return finish_frame(-MATE_SCORE +
     a7e:	7565                	lui	a0,0xffff9
     a80:	ad050513          	addi	a0,a0,-1328 # ffff8ad0 <_stack_top+0xeffe8ad0>
     a84:	953e                	add	a0,a0,a5
     a86:	5466                	lw	s0,120(sp)
     a88:	5946                	lw	s2,112(sp)
}
     a8a:	50f6                	lw	ra,124(sp)
     a8c:	54d6                	lw	s1,116(sp)
     a8e:	6109                	addi	sp,sp,128
    return finish_frame(-MATE_SCORE +
     a90:	b8ad                	j	30a <finish_frame>
    return finish_frame(node->best_score);
     a92:	5c08                	lw	a0,56(s0)
     a94:	bf75                	j	a50 <run_next_step+0x130>
      return finish_frame(node->best_score);
     a96:	5c08                	lw	a0,56(s0)
     a98:	b7fd                	j	a86 <run_next_step+0x166>
      cb->ep == 0 ? node->repetition_key : chessboard_hash(cb);
     a9a:	02144783          	lbu	a5,33(s0)
     a9e:	efa5                	bnez	a5,b16 <run_next_step+0x1f6>
  const uint64_t hash =
     aa0:	4824                	lw	s1,80(s0)
     aa2:	4870                	lw	a2,84(s0)
  return (size_t)(hash & (ALPHA_BETA_HASH_MAP_CAPACITY - 1u));
     aa4:	3ff4f793          	andi	a5,s1,1023
  for (hash_map_slot slot = map->bucket_heads[hash_map_bucket(hash)];
     aa8:	6709                	lui	a4,0x2
     aaa:	97ba                	add	a5,a5,a4
     aac:	10001937          	lui	s2,0x10001
     ab0:	0786                	slli	a5,a5,0x1
     ab2:	ac090693          	addi	a3,s2,-1344 # 10000ac0 <hm>
     ab6:	97b6                	add	a5,a5,a3
     ab8:	0007d783          	lhu	a5,0(a5)
       slot != 0u; slot = map->next[slot - 1u]) {
     abc:	c3a9                	beqz	a5,afe <run_next_step+0x1de>
     abe:	40070513          	addi	a0,a4,1024 # 2400 <ponder.part.0+0x198>
     ac2:	a021                	j	aca <run_next_step+0x1aa>
     ac4:	00075783          	lhu	a5,0(a4)
     ac8:	cb9d                	beqz	a5,afe <run_next_step+0x1de>
    if (map->entries[slot - 1u].hash == hash)
     aca:	17fd                	addi	a5,a5,-1
       slot != 0u; slot = map->next[slot - 1u]) {
     acc:	00a78733          	add	a4,a5,a0
    if (map->entries[slot - 1u].hash == hash)
     ad0:	0792                	slli	a5,a5,0x4
     ad2:	97b6                	add	a5,a5,a3
     ad4:	0007a803          	lw	a6,0(a5)
       slot != 0u; slot = map->next[slot - 1u]) {
     ad8:	0706                	slli	a4,a4,0x1
     ada:	9736                	add	a4,a4,a3
    if (map->entries[slot - 1u].hash == hash)
     adc:	fe9814e3          	bne	a6,s1,ac4 <run_next_step+0x1a4>
     ae0:	43cc                	lw	a1,4(a5)
     ae2:	fec591e3          	bne	a1,a2,ac4 <run_next_step+0x1a4>
    memcpy(&score, &cached_score, sizeof score);
     ae6:	4780                	lw	s0,8(a5)
    return finish_frame(get_score(node));
     ae8:	8522                	mv	a0,s0
     aea:	3005                	jal	30a <finish_frame>
     aec:	5466                	lw	s0,120(sp)
     aee:	5946                	lw	s2,112(sp)
     af0:	b7b1                	j	a3c <run_next_step+0x11c>
    cancel_alpha_beta();
     af2:	39b1                	jal	74e <cancel_alpha_beta>
    search.status = ALPHA_BETA_ERROR;
     af4:	450d                	li	a0,3
     af6:	5466                	lw	s0,120(sp)
     af8:	5946                	lw	s2,112(sp)
     afa:	c088                	sw	a0,0(s1)
     afc:	b781                	j	a3c <run_next_step+0x11c>
  int32_t score = MINA_get_score(cb);
     afe:	8522                	mv	a0,s0
     b00:	c632                	sw	a2,12(sp)
     b02:	152020ef          	jal	2c54 <MINA_get_score>
  hash_map_put(&hm, hash, cached_score);
     b06:	4632                	lw	a2,12(sp)
  int32_t score = MINA_get_score(cb);
     b08:	842a                	mv	s0,a0
  hash_map_put(&hm, hash, cached_score);
     b0a:	85a6                	mv	a1,s1
     b0c:	ac090513          	addi	a0,s2,-1344
     b10:	86a2                	mv	a3,s0
     b12:	341d                	jal	538 <hash_map_put>
  return score;
     b14:	bfd1                	j	ae8 <run_next_step+0x1c8>
      cb->ep == 0 ? node->repetition_key : chessboard_hash(cb);
     b16:	8522                	mv	a0,s0
     b18:	2dd000ef          	jal	15f4 <chessboard_hash>
     b1c:	862e                	mv	a2,a1
     b1e:	84aa                	mv	s1,a0
     b20:	b751                	j	aa4 <run_next_step+0x184>

00000b22 <square_attacked>:
  }
}

static bool square_attacked(const struct chessboard *cb, int rank, int file,
                            unsigned attacker) {
  const int pawn_rank = rank + (attacker == CHESS_WHITE ? -1 : 1);
     b22:	00d037b3          	snez	a5,a3
     b26:	0786                	slli	a5,a5,0x1
     b28:	17fd                	addi	a5,a5,-1
                            unsigned attacker) {
     b2a:	8e2a                	mv	t3,a0
     b2c:	fff60713          	addi	a4,a2,-1
  const int pawn_rank = rank + (attacker == CHESS_WHITE ? -1 : 1);
     b30:	00b78533          	add	a0,a5,a1
  for (int file_offset = -1; file_offset <= 1; file_offset += 2) {
     b34:	00360e93          	addi	t4,a2,3
    const int pawn_file = file + file_offset;
    if (on_board(pawn_rank, pawn_file) &&
     b38:	431d                	li	t1,7

static inline uint8_t chessboard_get_piece(const struct chessboard *board,
                                           unsigned rank, unsigned file) {
  unsigned byte_index = rank * 4u + file / 2u;
  unsigned shift = (file & 1u) * 4u;
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
     b3a:	00251793          	slli	a5,a0,0x2
  unsigned byte_index = rank * 4u + file / 2u;
     b3e:	00175813          	srli	a6,a4,0x1
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
     b42:	97f2                	add	a5,a5,t3
     b44:	97c2                	add	a5,a5,a6
  return (unsigned)rank < 8u && (unsigned)file < 8u;
     b46:	00a768b3          	or	a7,a4,a0
  unsigned shift = (file & 1u) * 4u;
     b4a:	00177813          	andi	a6,a4,1
     b4e:	080a                	slli	a6,a6,0x2
  for (int file_offset = -1; file_offset <= 1; file_offset += 2) {
     b50:	0709                	addi	a4,a4,2
        piece_at(cb, pawn_rank, pawn_file) == (CHESS_PAWN | attacker))
     b52:	0016ef13          	ori	t5,a3,1
    if (on_board(pawn_rank, pawn_file) &&
     b56:	01136963          	bltu	t1,a7,b68 <square_attacked+0x46>
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
     b5a:	0007c783          	lbu	a5,0(a5)
     b5e:	4107d7b3          	sra	a5,a5,a6
        piece_at(cb, pawn_rank, pawn_file) == (CHESS_PAWN | attacker))
     b62:	8bbd                	andi	a5,a5,15
    if (on_board(pawn_rank, pawn_file) &&
     b64:	0de78563          	beq	a5,t5,c2e <square_attacked+0x10c>
  for (int file_offset = -1; file_offset <= 1; file_offset += 2) {
     b68:	fdd719e3          	bne	a4,t4,b3a <square_attacked+0x18>
     b6c:	6815                	lui	a6,0x5
     b6e:	59c80813          	addi	a6,a6,1436 # 559c <knight_steps>
     b72:	01080e93          	addi	t4,a6,16
  }

  for (unsigned i = 0; i < 8; ++i) {
    const int knight_rank = rank + knight_steps[i].rank;
    const int knight_file = file + knight_steps[i].file;
    if (on_board(knight_rank, knight_file) &&
     b76:	431d                	li	t1,7
        piece_at(cb, knight_rank, knight_file) == (CHESS_KNIGHT | attacker))
     b78:	0026ef13          	ori	t5,a3,2
    const int knight_rank = rank + knight_steps[i].rank;
     b7c:	00080783          	lb	a5,0(a6)
    const int knight_file = file + knight_steps[i].file;
     b80:	00180703          	lb	a4,1(a6)
  for (unsigned i = 0; i < 8; ++i) {
     b84:	0809                	addi	a6,a6,2
    const int knight_rank = rank + knight_steps[i].rank;
     b86:	97ae                	add	a5,a5,a1
    const int knight_file = file + knight_steps[i].file;
     b88:	9732                	add	a4,a4,a2
     b8a:	00279893          	slli	a7,a5,0x2
  unsigned byte_index = rank * 4u + file / 2u;
     b8e:	00175513          	srli	a0,a4,0x1
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
     b92:	98f2                	add	a7,a7,t3
     b94:	98aa                	add	a7,a7,a0
  return (unsigned)rank < 8u && (unsigned)file < 8u;
     b96:	8fd9                	or	a5,a5,a4
  unsigned shift = (file & 1u) * 4u;
     b98:	00177513          	andi	a0,a4,1
     b9c:	050a                	slli	a0,a0,0x2
    if (on_board(knight_rank, knight_file) &&
     b9e:	00f36963          	bltu	t1,a5,bb0 <square_attacked+0x8e>
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
     ba2:	0008c783          	lbu	a5,0(a7)
     ba6:	40a7d7b3          	sra	a5,a5,a0
        piece_at(cb, knight_rank, knight_file) == (CHESS_KNIGHT | attacker))
     baa:	8bbd                	andi	a5,a5,15
    if (on_board(knight_rank, knight_file) &&
     bac:	09e78163          	beq	a5,t5,c2e <square_attacked+0x10c>
  for (unsigned i = 0; i < 8; ++i) {
     bb0:	fdd816e3          	bne	a6,t4,b7c <square_attacked+0x5a>
                            unsigned attacker) {
     bb4:	1141                	addi	sp,sp,-16
     bb6:	c622                	sw	s0,12(sp)
     bb8:	c426                	sw	s1,8(sp)
      return true;
  }

  for (unsigned ray = 0; ray < 8; ++ray) {
     bba:	4e81                	li	t4,0
    const struct offset direction = ray_directions[ray];
    const unsigned slider = (ray & 1u) ? CHESS_BISHOP : CHESS_ROOK;
    int r = rank + direction.rank;
    int f = file + direction.file;
    unsigned distance = 1;
    for (; on_board(r, f);
     bbc:	4f9d                	li	t6,7
    const unsigned slider = (ray & 1u) ? CHESS_BISHOP : CHESS_ROOK;
     bbe:	4391                	li	t2,4
  for (unsigned ray = 0; ray < 8; ++ray) {
     bc0:	42a1                	li	t0,8
     bc2:	a809                	j	bd4 <square_attacked+0xb2>
         r += direction.rank, f += direction.file, ++distance) {
      const uint8_t piece = piece_at(cb, r, f);
      if (piece == CHESS_EMPTY)
        continue;
      if ((piece & CHESS_BLACK) == attacker) {
     bc4:	0087f713          	andi	a4,a5,8
     bc8:	06d70563          	beq	a4,a3,c32 <square_attacked+0x110>
  for (unsigned ray = 0; ray < 8; ++ray) {
     bcc:	0e85                	addi	t4,t4,1
     bce:	0809                	addi	a6,a6,2
     bd0:	045e8a63          	beq	t4,t0,c24 <square_attacked+0x102>
    int r = rank + direction.rank;
     bd4:	00080403          	lb	s0,0(a6)
    int f = file + direction.file;
     bd8:	00180483          	lb	s1,1(a6)
    int r = rank + direction.rank;
     bdc:	00b40333          	add	t1,s0,a1
    int f = file + direction.file;
     be0:	00c48733          	add	a4,s1,a2
  return (unsigned)rank < 8u && (unsigned)file < 8u;
     be4:	00e367b3          	or	a5,t1,a4
    for (; on_board(r, f);
     be8:	feffe2e3          	bltu	t6,a5,bcc <square_attacked+0xaa>
    unsigned distance = 1;
     bec:	4f05                	li	t5,1
     bee:	00231793          	slli	a5,t1,0x2
  unsigned byte_index = rank * 4u + file / 2u;
     bf2:	00175513          	srli	a0,a4,0x1
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
     bf6:	97f2                	add	a5,a5,t3
     bf8:	97aa                	add	a5,a5,a0
     bfa:	0007c783          	lbu	a5,0(a5)
  unsigned shift = (file & 1u) * 4u;
     bfe:	00177893          	andi	a7,a4,1
     c02:	088a                	slli	a7,a7,0x2
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
     c04:	4117d7b3          	sra	a5,a5,a7
      if (piece == CHESS_EMPTY)
     c08:	00f7f513          	andi	a0,a5,15
     c0c:	fd45                	bnez	a0,bc4 <square_attacked+0xa2>
         r += direction.rank, f += direction.file, ++distance) {
     c0e:	9322                	add	t1,t1,s0
     c10:	9726                	add	a4,a4,s1
  return (unsigned)rank < 8u && (unsigned)file < 8u;
     c12:	00e367b3          	or	a5,t1,a4
         r += direction.rank, f += direction.file, ++distance) {
     c16:	0f05                	addi	t5,t5,1
    for (; on_board(r, f);
     c18:	fcfffbe3          	bgeu	t6,a5,bee <square_attacked+0xcc>
  for (unsigned ray = 0; ray < 8; ++ray) {
     c1c:	0e85                	addi	t4,t4,1
     c1e:	0809                	addi	a6,a6,2
     c20:	fa5e9ae3          	bne	t4,t0,bd4 <square_attacked+0xb2>
          return true;
      }
      break;
    }
  }
  return false;
     c24:	4501                	li	a0,0
}
     c26:	4432                	lw	s0,12(sp)
     c28:	44a2                	lw	s1,8(sp)
     c2a:	0141                	addi	sp,sp,16
     c2c:	8082                	ret
      return true;
     c2e:	4505                	li	a0,1
}
     c30:	8082                	ret
    const unsigned slider = (ray & 1u) ? CHESS_BISHOP : CHESS_ROOK;
     c32:	001ef513          	andi	a0,t4,1
     c36:	8b9d                	andi	a5,a5,7
     c38:	40a38533          	sub	a0,t2,a0
        if (type == slider || type == CHESS_QUEEN ||
     c3c:	8d1d                	sub	a0,a0,a5
     c3e:	ffb78713          	addi	a4,a5,-5
     c42:	00153513          	seqz	a0,a0
     c46:	00173713          	seqz	a4,a4
     c4a:	8d59                	or	a0,a0,a4
     c4c:	fd69                	bnez	a0,c26 <square_attacked+0x104>
            (type == CHESS_KING && distance == 1))
     c4e:	17e9                	addi	a5,a5,-6
     c50:	1f7d                	addi	t5,t5,-1
     c52:	0017b793          	seqz	a5,a5
     c56:	001f3f13          	seqz	t5,t5
     c5a:	01e7f533          	and	a0,a5,t5
        if (type == slider || type == CHESS_QUEEN ||
     c5e:	d53d                	beqz	a0,bcc <square_attacked+0xaa>
     c60:	b7d9                	j	c26 <square_attacked+0x104>

00000c62 <get_new_move>:
  if (!on_board(rank, file) || !on_board(last_pos_r, last_pos_f))
     c62:	00e6e833          	or	a6,a3,a4
     c66:	00c5e8b3          	or	a7,a1,a2
     c6a:	01186833          	or	a6,a6,a7
     c6e:	4e9d                	li	t4,7
     c70:	110ee063          	bltu	t4,a6,d70 <get_new_move+0x10e>
  unsigned byte_index = rank * 4u + file / 2u;
     c74:	00259813          	slli	a6,a1,0x2
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
     c78:	010502b3          	add	t0,a0,a6
  unsigned byte_index = rank * 4u + file / 2u;
     c7c:	00165393          	srli	t2,a2,0x1
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
     c80:	00728833          	add	a6,t0,t2
     c84:	00084803          	lbu	a6,0(a6)
  unsigned shift = (file & 1u) * 4u;
     c88:	00167893          	andi	a7,a2,1
     c8c:	00289f93          	slli	t6,a7,0x2
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
     c90:	41f85833          	sra	a6,a6,t6
     c94:	00f87893          	andi	a7,a6,15
  if (piece == CHESS_EMPTY || (piece & CHESS_BLACK) != color)
     c98:	0e088963          	beqz	a7,d8a <get_new_move+0x128>
      (cb->flags & CHESS_BLACK_TO_MOVE) != 0u ? CHESS_BLACK : CHESS_WHITE;
     c9c:	02054f03          	lbu	t5,32(a0)
  if (piece == CHESS_EMPTY || (piece & CHESS_BLACK) != color)
     ca0:	00887893          	andi	a7,a6,8
      (cb->flags & CHESS_BLACK_TO_MOVE) != 0u ? CHESS_BLACK : CHESS_WHITE;
     ca4:	001f5e13          	srli	t3,t5,0x1
  const unsigned color =
     ca8:	008e7e13          	andi	t3,t3,8
  if (piece == CHESS_EMPTY || (piece & CHESS_BLACK) != color)
     cac:	0dc89263          	bne	a7,t3,d70 <get_new_move+0x10e>
  const unsigned type = piece & CHESS_TYPE_MASK;
     cb0:	00787813          	andi	a6,a6,7
  switch (type) {
     cb4:	4895                	li	a7,5
                               uint8_t last_promotion) {
     cb6:	7139                	addi	sp,sp,-64
  switch (type) {
     cb8:	3d08ea63          	bltu	a7,a6,108c <get_new_move+0x42a>
     cbc:	4889                	li	a7,2
     cbe:	2b08ee63          	bltu	a7,a6,f7a <get_new_move+0x318>
     cc2:	4305                	li	t1,1
     cc4:	0c680f63          	beq	a6,t1,da2 <get_new_move+0x140>
     cc8:	19181563          	bne	a6,a7,e52 <get_new_move+0x1f0>
  const struct offset *steps = type == CHESS_KING ? king : knight_steps;
     ccc:	6e95                	lui	t4,0x5
     cce:	da4a                	sw	s2,52(sp)
     cd0:	de22                	sw	s0,60(sp)
     cd2:	dc26                	sw	s1,56(sp)
     cd4:	d652                	sw	s4,44(sp)
     cd6:	59ce8e93          	addi	t4,t4,1436 # 559c <knight_steps>
  const unsigned count = type == CHESS_KING ? 10u : 8u;
     cda:	4921                	li	s2,8
  bool past_last = last_rank == rank && last_file == file;
     cdc:	40d582b3          	sub	t0,a1,a3
     ce0:	40e607b3          	sub	a5,a2,a4
     ce4:	0017b793          	seqz	a5,a5
     ce8:	0012b293          	seqz	t0,t0
     cec:	00f2f2b3          	and	t0,t0,a5
  if (rank != home_rank || file != 4)
     cf0:	ffc60793          	addi	a5,a2,-4
     cf4:	00f03a33          	snez	s4,a5
  for (unsigned i = 0; i < count; ++i) {
     cf8:	4f81                	li	t6,0
    const int to_rank = rank + steps[i].rank;
     cfa:	000e8783          	lb	a5,0(t4)
    const int to_file = file + steps[i].file;
     cfe:	001e8803          	lb	a6,1(t4)
    const int to_rank = rank + steps[i].rank;
     d02:	97ae                	add	a5,a5,a1
    const int to_file = file + steps[i].file;
     d04:	9832                	add	a6,a6,a2
    if (!past_last) {
     d06:	12028463          	beqz	t0,e2e <get_new_move+0x1cc>
  return (unsigned)rank < 8u && (unsigned)file < 8u;
     d0a:	0107e8b3          	or	a7,a5,a6
    if (!on_board(to_rank, to_file))
     d0e:	431d                	li	t1,7
     d10:	13136963          	bltu	t1,a7,e42 <get_new_move+0x1e0>
               : castle_path_clear(cb, rank, file, color, to_file > file);
     d14:	1df36f63          	bltu	t1,t6,ef2 <get_new_move+0x290>
     d18:	00279893          	slli	a7,a5,0x2
  unsigned byte_index = rank * 4u + file / 2u;
     d1c:	00185313          	srli	t1,a6,0x1
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
     d20:	98aa                	add	a7,a7,a0
     d22:	989a                	add	a7,a7,t1
     d24:	0008c883          	lbu	a7,0(a7)
  unsigned shift = (file & 1u) * 4u;
     d28:	00187313          	andi	t1,a6,1
     d2c:	030a                	slli	t1,t1,0x2
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
     d2e:	4068d8b3          	sra	a7,a7,t1
  return target == CHESS_EMPTY || can_capture(target, color);
     d32:	00f8f313          	andi	t1,a7,15
     d36:	00030b63          	beqz	t1,d4c <get_new_move+0xea>
  return target != CHESS_EMPTY && (target & CHESS_BLACK) != color &&
     d3a:	0088f313          	andi	t1,a7,8
     d3e:	106e0263          	beq	t3,t1,e42 <get_new_move+0x1e0>
     d42:	0078f893          	andi	a7,a7,7
     d46:	4319                	li	t1,6
     d48:	0e688d63          	beq	a7,t1,e42 <get_new_move+0x1e0>
      return destination(to_rank, to_file, CHESS_EMPTY);
     d4c:	5472                	lw	s0,60(sp)
     d4e:	54e2                	lw	s1,56(sp)
     d50:	5952                	lw	s2,52(sp)
     d52:	5a32                	lw	s4,44(sp)
  return (struct chess_move){(int8_t)rank, (int8_t)file, promotion};
     d54:	86be                	mv	a3,a5
     d56:	8742                	mv	a4,a6
      return destination(to_rank, to_file, CHESS_EMPTY);
     d58:	4881                	li	a7,0
}
     d5a:	0ff77713          	zext.b	a4,a4
     d5e:	0722                	slli	a4,a4,0x8
     d60:	0ff6f513          	zext.b	a0,a3
     d64:	8d59                	or	a0,a0,a4
     d66:	08c2                	slli	a7,a7,0x10
     d68:	01156533          	or	a0,a0,a7
     d6c:	6121                	addi	sp,sp,64
     d6e:	8082                	ret
      return destination(to_rank, to_file, CHESS_EMPTY);
     d70:	56fd                	li	a3,-1
     d72:	8736                	mv	a4,a3
}
     d74:	0ff77713          	zext.b	a4,a4
     d78:	0722                	slli	a4,a4,0x8
     d7a:	0ff6f513          	zext.b	a0,a3
      return destination(to_rank, to_file, CHESS_EMPTY);
     d7e:	4881                	li	a7,0
}
     d80:	8d59                	or	a0,a0,a4
     d82:	08c2                	slli	a7,a7,0x10
     d84:	01156533          	or	a0,a0,a7
     d88:	8082                	ret
  if (piece == CHESS_EMPTY || (piece & CHESS_BLACK) != color)
     d8a:	56fd                	li	a3,-1
     d8c:	8736                	mv	a4,a3
}
     d8e:	0ff77713          	zext.b	a4,a4
     d92:	0722                	slli	a4,a4,0x8
     d94:	0ff6f513          	zext.b	a0,a3
     d98:	8d59                	or	a0,a0,a4
     d9a:	08c2                	slli	a7,a7,0x10
     d9c:	01156533          	or	a0,a0,a7
     da0:	8082                	ret
     da2:	de22                	sw	s0,60(sp)
     da4:	dc26                	sw	s1,56(sp)
     da6:	da4a                	sw	s2,52(sp)
     da8:	d84e                	sw	s3,48(sp)
     daa:	d652                	sw	s4,44(sp)
     dac:	d456                	sw	s5,40(sp)
     dae:	d25a                	sw	s6,36(sp)
  const int forward = black ? -1 : 1;
     db0:	340e1163          	bnez	t3,10f2 <get_new_move+0x490>
  const int en_passant_rank = black ? 3 : 4;
     db4:	4411                	li	s0,4
  const int forward = black ? -1 : 1;
     db6:	8ac2                	mv	s5,a6
  const int promotion_rank = black ? 0 : 7;
     db8:	8a76                	mv	s4,t4
  const int forward = black ? -1 : 1;
     dba:	8942                	mv	s2,a6
  const int en_passant_rank = black ? 3 : 4;
     dbc:	8b22                	mv	s6,s0
  bool past_last = last_rank == rank && last_file == file;
     dbe:	40d58eb3          	sub	t4,a1,a3
     dc2:	40e60833          	sub	a6,a2,a4
     dc6:	6f19                	lui	t5,0x6
     dc8:	001ebe93          	seqz	t4,t4
     dcc:	00183813          	seqz	a6,a6
     dd0:	010efeb3          	and	t4,t4,a6
  for (unsigned i = 0; i < sizeof steps / sizeof steps[0]; ++i) {
     dd4:	8c4f0313          	addi	t1,t5,-1852 # 58c4 <steps.1>
    const struct offset step = steps[i];
     dd8:	00030803          	lb	a6,0(t1)
     ddc:	00130883          	lb	a7,1(t1)
     de0:	89c2                	mv	s3,a6
    const int to_rank = rank + forward * step.rank;
     de2:	03280833          	mul	a6,a6,s2
    const int to_file = file + step.file;
     de6:	00c88f33          	add	t5,a7,a2
    const int to_rank = rank + forward * step.rank;
     dea:	982e                	add	a6,a6,a1
    if (!past_last) {
     dec:	080e9163          	bnez	t4,e6e <get_new_move+0x20c>
      if (to_rank == last_rank && to_file == last_file) {
     df0:	410688b3          	sub	a7,a3,a6
     df4:	41e70eb3          	sub	t4,a4,t5
     df8:	0018b893          	seqz	a7,a7
     dfc:	001ebe93          	seqz	t4,t4
     e00:	01d8feb3          	and	t4,a7,t4
     e04:	000e8463          	beqz	t4,e0c <get_new_move+0x1aa>
        if (to_rank == promotion_rank) {
     e08:	2f480f63          	beq	a6,s4,1106 <get_new_move+0x4a4>
  for (unsigned i = 0; i < sizeof steps / sizeof steps[0]; ++i) {
     e0c:	6819                	lui	a6,0x6
     e0e:	0309                	addi	t1,t1,2
     e10:	8cc80813          	addi	a6,a6,-1844 # 58cc <back_rank.1>
     e14:	fd0312e3          	bne	t1,a6,dd8 <get_new_move+0x176>
     e18:	56fd                	li	a3,-1
     e1a:	8736                	mv	a4,a3
     e1c:	4881                	li	a7,0
     e1e:	5472                	lw	s0,60(sp)
     e20:	54e2                	lw	s1,56(sp)
     e22:	5952                	lw	s2,52(sp)
     e24:	59c2                	lw	s3,48(sp)
     e26:	5a32                	lw	s4,44(sp)
     e28:	5aa2                	lw	s5,40(sp)
     e2a:	5b12                	lw	s6,36(sp)
     e2c:	b73d                	j	d5a <get_new_move+0xf8>
      past_last = to_rank == last_rank && to_file == last_file;
     e2e:	40f687b3          	sub	a5,a3,a5
     e32:	41070833          	sub	a6,a4,a6
     e36:	0017b793          	seqz	a5,a5
     e3a:	00183813          	seqz	a6,a6
     e3e:	0107f2b3          	and	t0,a5,a6
  for (unsigned i = 0; i < count; ++i) {
     e42:	0f85                	addi	t6,t6,1
     e44:	0e89                	addi	t4,t4,2
     e46:	eb2f9ae3          	bne	t6,s2,cfa <get_new_move+0x98>
     e4a:	5472                	lw	s0,60(sp)
     e4c:	54e2                	lw	s1,56(sp)
     e4e:	5952                	lw	s2,52(sp)
     e50:	5a32                	lw	s4,44(sp)
      return destination(to_rank, to_file, CHESS_EMPTY);
     e52:	56fd                	li	a3,-1
     e54:	8736                	mv	a4,a3
}
     e56:	0ff77713          	zext.b	a4,a4
      return destination(to_rank, to_file, CHESS_EMPTY);
     e5a:	4881                	li	a7,0
}
     e5c:	0722                	slli	a4,a4,0x8
     e5e:	0ff6f513          	zext.b	a0,a3
     e62:	8d59                	or	a0,a0,a4
     e64:	08c2                	slli	a7,a7,0x10
     e66:	01156533          	or	a0,a0,a7
     e6a:	6121                	addi	sp,sp,64
     e6c:	8082                	ret
  return (unsigned)rank < 8u && (unsigned)file < 8u;
     e6e:	01e86433          	or	s0,a6,t5
    if (!on_board(to_rank, to_file))
     e72:	449d                	li	s1,7
     e74:	f884ece3          	bltu	s1,s0,e0c <get_new_move+0x1aa>
     e78:	00281413          	slli	s0,a6,0x2
     e7c:	008504b3          	add	s1,a0,s0
  unsigned byte_index = rank * 4u + file / 2u;
     e80:	001f5413          	srli	s0,t5,0x1
     e84:	d05e                	sw	s7,32(sp)
     e86:	ce62                	sw	s8,28(sp)
     e88:	8ba2                	mv	s7,s0
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
     e8a:	9426                	add	s0,s0,s1
     e8c:	00044483          	lbu	s1,0(s0)
  unsigned shift = (file & 1u) * 4u;
     e90:	001f7413          	andi	s0,t5,1
     e94:	040a                	slli	s0,s0,0x2
     e96:	8c22                	mv	s8,s0
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
     e98:	4084d433          	sra	s0,s1,s0
     e9c:	84a2                	mv	s1,s0
     e9e:	883d                	andi	s0,s0,15
    if (step.file == 0) {
     ea0:	20089263          	bnez	a7,10a4 <get_new_move+0x442>
      if (target != CHESS_EMPTY)
     ea4:	20041963          	bnez	s0,10b6 <get_new_move+0x454>
      if (step.rank == 2 && (rank != home_rank ||
     ea8:	4489                	li	s1,2
     eaa:	02999063          	bne	s3,s1,eca <get_new_move+0x268>
     eae:	21559463          	bne	a1,s5,10b6 <get_new_move+0x454>
  unsigned byte_index = rank * 4u + file / 2u;
     eb2:	01258433          	add	s0,a1,s2
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
     eb6:	040a                	slli	s0,s0,0x2
     eb8:	942a                	add	s0,s0,a0
     eba:	941e                	add	s0,s0,t2
     ebc:	00044403          	lbu	s0,0(s0)
     ec0:	41f45433          	sra	s0,s0,t6
     ec4:	883d                	andi	s0,s0,15
     ec6:	1e041863          	bnez	s0,10b6 <get_new_move+0x454>
    const uint8_t promotion =
     eca:	414808b3          	sub	a7,a6,s4
     ece:	0018b893          	seqz	a7,a7
     ed2:	411008b3          	neg	a7,a7
     ed6:	0058f893          	andi	a7,a7,5
    return destination(to_rank, to_file, promotion);
     eda:	5472                	lw	s0,60(sp)
     edc:	54e2                	lw	s1,56(sp)
     ede:	5952                	lw	s2,52(sp)
     ee0:	59c2                	lw	s3,48(sp)
     ee2:	5a32                	lw	s4,44(sp)
     ee4:	5aa2                	lw	s5,40(sp)
     ee6:	5b12                	lw	s6,36(sp)
     ee8:	5b82                	lw	s7,32(sp)
     eea:	4c72                	lw	s8,28(sp)
  return (struct chess_move){(int8_t)rank, (int8_t)file, promotion};
     eec:	86c2                	mv	a3,a6
     eee:	877a                	mv	a4,t5
    return destination(to_rank, to_file, promotion);
     ef0:	b5ad                	j	d5a <get_new_move+0xf8>
  const int home_rank = black ? 7 : 0;
     ef2:	1c0e1f63          	bnez	t3,10d0 <get_new_move+0x46e>
  if (rank != home_rank || file != 4)
     ef6:	00b038b3          	snez	a7,a1
     efa:	011a68b3          	or	a7,s4,a7
     efe:	1c089763          	bnez	a7,10cc <get_new_move+0x46a>
                                  : (black ? CHESS_CASTLE_BLACK_QUEENSIDE
     f02:	4891                	li	a7,4
     f04:	2508dc63          	bge	a7,a6,115c <get_new_move+0x4fa>
  const int rook_file = kingside ? 7 : 0;
     f08:	441d                	li	s0,7
  const unsigned right = kingside ? (black ? CHESS_CASTLE_BLACK_KINGSIDE
     f0a:	4885                	li	a7,1
  const int home_rank = black ? 7 : 0;
     f0c:	4301                	li	t1,0
  const int rook_file = kingside ? 7 : 0;
     f0e:	84a2                	mv	s1,s0
  if ((cb->flags & right) == 0u ||
     f10:	011f78b3          	and	a7,t5,a7
     f14:	f20887e3          	beqz	a7,e42 <get_new_move+0x1e0>
  unsigned byte_index = rank * 4u + file / 2u;
     f18:	030a                	slli	t1,t1,0x2
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
     f1a:	00650433          	add	s0,a0,t1
  unsigned byte_index = rank * 4u + file / 2u;
     f1e:	0014d893          	srli	a7,s1,0x1
     f22:	d84e                	sw	s3,48(sp)
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
     f24:	98a2                	add	a7,a7,s0
     f26:	0008c303          	lbu	t1,0(a7)
  unsigned shift = (file & 1u) * 4u;
     f2a:	0014f893          	andi	a7,s1,1
     f2e:	088a                	slli	a7,a7,0x2
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
     f30:	41135333          	sra	t1,t1,a7
      piece_at(cb, home_rank, rook_file) != (CHESS_ROOK | color))
     f34:	01c038b3          	snez	a7,t3
     f38:	088e                	slli	a7,a7,0x3
     f3a:	00f37313          	andi	t1,t1,15
     f3e:	0891                	addi	a7,a7,4
     f40:	89a2                	mv	s3,s0
  if ((cb->flags & right) == 0u ||
     f42:	1d131063          	bne	t1,a7,1102 <get_new_move+0x4a0>
  const int step = kingside ? 1 : -1;
     f46:	4891                	li	a7,4
     f48:	430d                	li	t1,3
     f4a:	547d                	li	s0,-1
     f4c:	0108d463          	bge	a7,a6,f54 <get_new_move+0x2f2>
     f50:	4315                	li	t1,5
     f52:	4405                	li	s0,1
  unsigned byte_index = rank * 4u + file / 2u;
     f54:	00135893          	srli	a7,t1,0x1
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
     f58:	98ce                	add	a7,a7,s3
     f5a:	0008c883          	lbu	a7,0(a7)
  unsigned shift = (file & 1u) * 4u;
     f5e:	00137393          	andi	t2,t1,1
     f62:	038a                	slli	t2,t2,0x2
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
     f64:	4078d8b3          	sra	a7,a7,t2
    if (piece_at(cb, home_rank, f) != CHESS_EMPTY)
     f68:	00f8f893          	andi	a7,a7,15
  for (int f = file + step; f != rook_file; f += step) {
     f6c:	9322                	add	t1,t1,s0
    if (piece_at(cb, home_rank, f) != CHESS_EMPTY)
     f6e:	18089a63          	bnez	a7,1102 <get_new_move+0x4a0>
  for (int f = file + step; f != rook_file; f += step) {
     f72:	fe6491e3          	bne	s1,t1,f54 <get_new_move+0x2f2>
     f76:	59c2                	lw	s3,48(sp)
     f78:	bbd1                	j	d4c <get_new_move+0xea>
  const int stride = type == CHESS_QUEEN ? 1 : 2;
     f7a:	ffb80e93          	addi	t4,a6,-5
  if (last_rank != rank || last_file != file) {
     f7e:	40d587b3          	sub	a5,a1,a3
     f82:	40e60333          	sub	t1,a2,a4
  const int stride = type == CHESS_QUEEN ? 1 : 2;
     f86:	01d03eb3          	snez	t4,t4
  int ray = type == CHESS_BISHOP ? 1 : 0;
     f8a:	1875                	addi	a6,a6,-3
  if (last_rank != rank || last_file != file) {
     f8c:	0067e7b3          	or	a5,a5,t1
  const int stride = type == CHESS_QUEEN ? 1 : 2;
     f90:	0e85                	addi	t4,t4,1
  int ray = type == CHESS_BISHOP ? 1 : 0;
     f92:	00183893          	seqz	a7,a6
  if (last_rank != rank || last_file != file) {
     f96:	12078363          	beqz	a5,10bc <get_new_move+0x45a>
    const int dr = last_rank - rank;
     f9a:	40b68833          	sub	a6,a3,a1
    const int df = last_file - file;
     f9e:	40c70f33          	sub	t5,a4,a2
    if (dr != 0 && df != 0 && dr != df && dr != -df)
     fa2:	01003fb3          	snez	t6,a6
     fa6:	01e032b3          	snez	t0,t5
     faa:	41e807b3          	sub	a5,a6,t5
     fae:	005fffb3          	and	t6,t6,t0
     fb2:	00f037b3          	snez	a5,a5
     fb6:	01f7f7b3          	and	a5,a5,t6
     fba:	1a079563          	bnez	a5,1164 <get_new_move+0x502>
    const int ray_rank = (dr > 0) - (dr < 0);
     fbe:	6295                	lui	t0,0x5
     fc0:	01002333          	sgtz	t1,a6
    const int ray_file = (df > 0) - (df < 0);
     fc4:	01e023b3          	sgtz	t2,t5
     fc8:	5ac28293          	addi	t0,t0,1452 # 55ac <ray_directions>
     fcc:	01ff5f13          	srli	t5,t5,0x1f
     fd0:	00189793          	slli	a5,a7,0x1
    const int ray_rank = (dr > 0) - (dr < 0);
     fd4:	01f85813          	srli	a6,a6,0x1f
    const int ray_file = (df > 0) - (df < 0);
     fd8:	41e383b3          	sub	t2,t2,t5
    const int ray_rank = (dr > 0) - (dr < 0);
     fdc:	41030333          	sub	t1,t1,a6
    for (; ray < 8; ray += stride) {
     fe0:	9796                	add	a5,a5,t0
     fe2:	001e9f13          	slli	t5,t4,0x1
     fe6:	4f9d                	li	t6,7
     fe8:	a029                	j	ff2 <get_new_move+0x390>
     fea:	98f6                	add	a7,a7,t4
     fec:	97fa                	add	a5,a5,t5
     fee:	e71fc2e3          	blt	t6,a7,e52 <get_new_move+0x1f0>
      if (ray_directions[ray].rank == ray_rank &&
     ff2:	00078803          	lb	a6,0(a5)
     ff6:	ff031ae3          	bne	t1,a6,fea <get_new_move+0x388>
          ray_directions[ray].file == ray_file)
     ffa:	00178803          	lb	a6,1(a5)
      if (ray_directions[ray].rank == ray_rank &&
     ffe:	ff0396e3          	bne	t2,a6,fea <get_new_move+0x388>
    1002:	00269793          	slli	a5,a3,0x2
  unsigned byte_index = rank * 4u + file / 2u;
    1006:	00175813          	srli	a6,a4,0x1
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    100a:	97aa                	add	a5,a5,a0
    100c:	97c2                	add	a5,a5,a6
    100e:	0007c783          	lbu	a5,0(a5)
  unsigned shift = (file & 1u) * 4u;
    1012:	00177813          	andi	a6,a4,1
    1016:	080a                	slli	a6,a6,0x2
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    1018:	4107d7b3          	sra	a5,a5,a6
    if (piece_at(cb, last_rank, last_file) == CHESS_EMPTY) {
    101c:	8bbd                	andi	a5,a5,15
    101e:	c799                	beqz	a5,102c <get_new_move+0x3ca>
      ray += stride; /* A capture ended this ray. */
    1020:	98f6                	add	a7,a7,t4
  for (; ray < 8; ray += stride) {
    1022:	479d                	li	a5,7
    1024:	e317c7e3          	blt	a5,a7,e52 <get_new_move+0x1f0>
    1028:	8732                	mv	a4,a2
    102a:	86ae                	mv	a3,a1
    102c:	00189313          	slli	t1,a7,0x1
    1030:	9316                	add	t1,t1,t0
    if (on_board(to_rank, to_file) &&
    1032:	4f9d                	li	t6,7
    const int to_rank = base_rank + ray_directions[ray].rank;
    1034:	00030783          	lb	a5,0(t1)
    const int to_file = base_file + ray_directions[ray].file;
    1038:	00130803          	lb	a6,1(t1)
  for (; ray < 8; ray += stride) {
    103c:	98f6                	add	a7,a7,t4
    const int to_rank = base_rank + ray_directions[ray].rank;
    103e:	96be                	add	a3,a3,a5
    const int to_file = base_file + ray_directions[ray].file;
    1040:	9742                	add	a4,a4,a6
    1042:	00269793          	slli	a5,a3,0x2
  unsigned byte_index = rank * 4u + file / 2u;
    1046:	00175813          	srli	a6,a4,0x1
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    104a:	97aa                	add	a5,a5,a0
    104c:	97c2                	add	a5,a5,a6
  return (unsigned)rank < 8u && (unsigned)file < 8u;
    104e:	00e6e2b3          	or	t0,a3,a4
  unsigned shift = (file & 1u) * 4u;
    1052:	00177813          	andi	a6,a4,1
    1056:	080a                	slli	a6,a6,0x2
    if (on_board(to_rank, to_file) &&
    1058:	025fe463          	bltu	t6,t0,1080 <get_new_move+0x41e>
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    105c:	0007c783          	lbu	a5,0(a5)
    1060:	4107d7b3          	sra	a5,a5,a6
  return target == CHESS_EMPTY || can_capture(target, color);
    1064:	00f7f813          	andi	a6,a5,15
  return target != CHESS_EMPTY && (target & CHESS_BLACK) != color &&
    1068:	0087f293          	andi	t0,a5,8
  return target == CHESS_EMPTY || can_capture(target, color);
    106c:	00080863          	beqz	a6,107c <get_new_move+0x41a>
  return target != CHESS_EMPTY && (target & CHESS_BLACK) != color &&
    1070:	8b9d                	andi	a5,a5,7
    1072:	4819                	li	a6,6
    1074:	005e0663          	beq	t3,t0,1080 <get_new_move+0x41e>
    1078:	01078463          	beq	a5,a6,1080 <get_new_move+0x41e>
      return destination(to_rank, to_file, CHESS_EMPTY);
    107c:	4881                	li	a7,0
    107e:	b9f1                	j	d5a <get_new_move+0xf8>
  for (; ray < 8; ray += stride) {
    1080:	937a                	add	t1,t1,t5
    1082:	dd1fc8e3          	blt	t6,a7,e52 <get_new_move+0x1f0>
    1086:	8732                	mv	a4,a2
    1088:	86ae                	mv	a3,a1
    108a:	b76d                	j	1034 <get_new_move+0x3d2>
  switch (type) {
    108c:	4799                	li	a5,6
    108e:	dcf812e3          	bne	a6,a5,e52 <get_new_move+0x1f0>
  const struct offset *steps = type == CHESS_KING ? king : knight_steps;
    1092:	6e95                	lui	t4,0x5
    1094:	da4a                	sw	s2,52(sp)
    1096:	de22                	sw	s0,60(sp)
    1098:	dc26                	sw	s1,56(sp)
    109a:	d652                	sw	s4,44(sp)
    109c:	5bce8e93          	addi	t4,t4,1468 # 55bc <king.2>
  const unsigned count = type == CHESS_KING ? 10u : 8u;
    10a0:	4929                	li	s2,10
    10a2:	b92d                	j	cdc <get_new_move+0x7a>
  return target != CHESS_EMPTY && (target & CHESS_BLACK) != color &&
    10a4:	c059                	beqz	s0,112a <get_new_move+0x4c8>
    10a6:	8426                	mv	s0,s1
    10a8:	88a1                	andi	s1,s1,8
    10aa:	009e0663          	beq	t3,s1,10b6 <get_new_move+0x454>
    10ae:	881d                	andi	s0,s0,7
    10b0:	4499                	li	s1,6
    10b2:	e0941ce3          	bne	s0,s1,eca <get_new_move+0x268>
    10b6:	5b82                	lw	s7,32(sp)
    10b8:	4c72                	lw	s8,28(sp)
    10ba:	bb89                	j	e0c <get_new_move+0x1aa>
    10bc:	6295                	lui	t0,0x5
    10be:	5ac28293          	addi	t0,t0,1452 # 55ac <ray_directions>
  int base_file = file;
    10c2:	8732                	mv	a4,a2
  int base_rank = rank;
    10c4:	86ae                	mv	a3,a1
    10c6:	001e9f13          	slli	t5,t4,0x1
    10ca:	b78d                	j	102c <get_new_move+0x3ca>
  if (rank != home_rank || file != 4)
    10cc:	82c6                	mv	t0,a7
    10ce:	bb95                	j	e42 <get_new_move+0x1e0>
    10d0:	ff958893          	addi	a7,a1,-7
    10d4:	011038b3          	snez	a7,a7
    10d8:	011a68b3          	or	a7,s4,a7
    10dc:	fe0898e3          	bnez	a7,10cc <get_new_move+0x46a>
  const int home_rank = black ? 7 : 0;
    10e0:	431d                	li	t1,7
                                  : (black ? CHESS_CASTLE_BLACK_QUEENSIDE
    10e2:	4891                	li	a7,4
  const int rook_file = kingside ? 7 : 0;
    10e4:	849a                	mv	s1,t1
                                  : (black ? CHESS_CASTLE_BLACK_QUEENSIDE
    10e6:	e308c5e3          	blt	a7,a6,f10 <get_new_move+0x2ae>
  const unsigned right = kingside ? (black ? CHESS_CASTLE_BLACK_KINGSIDE
    10ea:	48a1                	li	a7,8
  const int home_rank = black ? 7 : 0;
    10ec:	431d                	li	t1,7
  const int rook_file = kingside ? 7 : 0;
    10ee:	4481                	li	s1,0
    10f0:	b505                	j	f10 <get_new_move+0x2ae>
  const int forward = black ? -1 : 1;
    10f2:	4419                	li	s0,6
    10f4:	8aa2                	mv	s5,s0
    10f6:	547d                	li	s0,-1
    10f8:	8922                	mv	s2,s0
  const int en_passant_rank = black ? 3 : 4;
    10fa:	440d                	li	s0,3
  const int promotion_rank = black ? 0 : 7;
    10fc:	4a01                	li	s4,0
  const int en_passant_rank = black ? 3 : 4;
    10fe:	8b22                	mv	s6,s0
    1100:	b97d                	j	dbe <get_new_move+0x15c>
    1102:	59c2                	lw	s3,48(sp)
    1104:	bb3d                	j	e42 <get_new_move+0x1e0>
            if (promotions[p - 1u] == last_promotion)
    1106:	4815                	li	a6,5
    1108:	07078363          	beq	a5,a6,116e <get_new_move+0x50c>
    110c:	4811                	li	a6,4
    110e:	05078e63          	beq	a5,a6,116a <get_new_move+0x508>
    1112:	480d                	li	a6,3
    1114:	cf079ce3          	bne	a5,a6,e0c <get_new_move+0x1aa>
              return destination(to_rank, to_file, promotions[p]);
    1118:	6719                	lui	a4,0x6
    111a:	8c070713          	addi	a4,a4,-1856 # 58c0 <promotions.0>
    111e:	97ba                	add	a5,a5,a4
    1120:	0007c883          	lbu	a7,0(a5)
  return (struct chess_move){(int8_t)rank, (int8_t)file, promotion};
    1124:	86d2                	mv	a3,s4
    1126:	877a                	mv	a4,t5
    1128:	b9dd                	j	e1e <get_new_move+0x1bc>
          cb->ep == CHESS_EN_PASSANT_BASE + (unsigned)to_file &&
    112a:	f96596e3          	bne	a1,s6,10b6 <get_new_move+0x454>
    112e:	02154403          	lbu	s0,33(a0)
    1132:	0f8f0493          	addi	s1,t5,248
          target == CHESS_EMPTY && rank == en_passant_rank &&
    1136:	f89410e3          	bne	s0,s1,10b6 <get_new_move+0x454>
    113a:	01728433          	add	s0,t0,s7
    113e:	00044403          	lbu	s0,0(s0)
          piece_at(cb, rank, to_file) == (CHESS_PAWN | opponent);
    1142:	01c034b3          	snez	s1,t3
    1146:	409004b3          	neg	s1,s1
    114a:	41845433          	sra	s0,s0,s8
    114e:	98e1                	andi	s1,s1,-8
    1150:	883d                	andi	s0,s0,15
    1152:	04a5                	addi	s1,s1,9
          cb->ep == CHESS_EN_PASSANT_BASE + (unsigned)to_file &&
    1154:	f69411e3          	bne	s0,s1,10b6 <get_new_move+0x454>
    const uint8_t promotion =
    1158:	4881                	li	a7,0
    115a:	b341                	j	eda <get_new_move+0x278>
  const unsigned right = kingside ? (black ? CHESS_CASTLE_BLACK_KINGSIDE
    115c:	4889                	li	a7,2
  const int home_rank = black ? 7 : 0;
    115e:	4301                	li	t1,0
  const int rook_file = kingside ? 7 : 0;
    1160:	4481                	li	s1,0
    1162:	b37d                	j	f10 <get_new_move+0x2ae>
    if (dr != 0 && df != 0 && dr != df && dr != -df)
    1164:	ce6817e3          	bne	a6,t1,e52 <get_new_move+0x1f0>
    1168:	bd99                	j	fbe <get_new_move+0x35c>
               ++p) {
    116a:	4789                	li	a5,2
    116c:	b775                	j	1118 <get_new_move+0x4b6>
          for (unsigned p = 1; p < sizeof promotions / sizeof promotions[0];
    116e:	4785                	li	a5,1
    1170:	b765                	j	1118 <get_new_move+0x4b6>

00001172 <chessboard_in_check>:

bool chessboard_in_check(const struct chessboard *cb, unsigned color) {
  const unsigned king = CHESS_KING | color;
    1172:	0065e893          	ori	a7,a1,6
  for (int rank = 0; rank < 8; ++rank) {
    1176:	4e01                	li	t3,0
    for (int file = 0; file < 8; ++file) {
    1178:	4321                	li	t1,8
    117a:	002e1813          	slli	a6,t3,0x2
    117e:	982a                	add	a6,a6,a0
    1180:	4601                	li	a2,0
  unsigned byte_index = rank * 4u + file / 2u;
    1182:	00165793          	srli	a5,a2,0x1
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    1186:	97c2                	add	a5,a5,a6
    1188:	0007c783          	lbu	a5,0(a5)
  unsigned shift = (file & 1u) * 4u;
    118c:	00167713          	andi	a4,a2,1
    1190:	070a                	slli	a4,a4,0x2
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    1192:	40e7d7b3          	sra	a5,a5,a4
      if (piece_at(cb, rank, file) == king)
    1196:	8bbd                	andi	a5,a5,15
    1198:	01178a63          	beq	a5,a7,11ac <chessboard_in_check+0x3a>
    for (int file = 0; file < 8; ++file) {
    119c:	0605                	addi	a2,a2,1
    119e:	fe6612e3          	bne	a2,t1,1182 <chessboard_in_check+0x10>
  for (int rank = 0; rank < 8; ++rank) {
    11a2:	0e05                	addi	t3,t3,1
    11a4:	fcce1be3          	bne	t3,a2,117a <chessboard_in_check+0x8>
        return square_attacked(cb, rank, file, color ^ CHESS_BLACK);
    }
  }
  return true; /* A board without the moving side's king is invalid. */
}
    11a8:	4505                	li	a0,1
    11aa:	8082                	ret
        return square_attacked(cb, rank, file, color ^ CHESS_BLACK);
    11ac:	0085c693          	xori	a3,a1,8
    11b0:	85f2                	mv	a1,t3
    11b2:	ba85                	j	b22 <square_attacked>

000011b4 <chessboard_try_generated_move>:
  chessboard_set_piece(cb, (unsigned)rank, (unsigned)file, piece);
}

bool chessboard_try_generated_move(const struct chessboard *cb, int from_rank,
                                   int from_file, struct chess_move move,
                                   struct chessboard *next) {
    11b4:	7175                	addi	sp,sp,-144
    11b6:	c706                	sw	ra,140(sp)
    11b8:	d636                	sw	a3,44(sp)
  return (unsigned)rank < 8u && (unsigned)file < 8u;
    11ba:	00c5e7b3          	or	a5,a1,a2
  if (!on_board(from_rank, from_file) || !on_board(move.rank, move.file))
    11be:	4e9d                	li	t4,7
    11c0:	00feec63          	bltu	t4,a5,11d8 <chessboard_try_generated_move+0x24>
    11c4:	02c10f83          	lb	t6,44(sp)
    11c8:	02d10f03          	lb	t5,45(sp)
  return (unsigned)rank < 8u && (unsigned)file < 8u;
    11cc:	01efe7b3          	or	a5,t6,t5
  if (!on_board(from_rank, from_file) || !on_board(move.rank, move.file))
    11d0:	0ff7f793          	zext.b	a5,a5
    11d4:	00fef763          	bgeu	t4,a5,11e2 <chessboard_try_generated_move+0x2e>

  child.flags ^= CHESS_BLACK_TO_MOVE;
  if (next != NULL)
    *next = child;
  return true;
}
    11d8:	40ba                	lw	ra,140(sp)
    return false;
    11da:	4701                	li	a4,0
}
    11dc:	853a                	mv	a0,a4
    11de:	6149                	addi	sp,sp,144
    11e0:	8082                	ret
    11e2:	dcd2                	sw	s4,120(sp)
  unsigned byte_index = rank * 4u + file / 2u;
    11e4:	00259793          	slli	a5,a1,0x2
    11e8:	8a3a                	mv	s4,a4
    11ea:	00165713          	srli	a4,a2,0x1
    11ee:	973e                	add	a4,a4,a5
    11f0:	c522                	sw	s0,136(sp)
    11f2:	c326                	sw	s1,132(sp)
    11f4:	c14a                	sw	s2,128(sp)
    11f6:	dece                	sw	s3,124(sp)
    11f8:	dad6                	sw	s5,116(sp)
    11fa:	d8da                	sw	s6,112(sp)
    11fc:	d6de                	sw	s7,108(sp)
    11fe:	d4e2                	sw	s8,104(sp)
    1200:	d2e6                	sw	s9,100(sp)
    1202:	8e32                	mv	t3,a2
    1204:	842e                	mv	s0,a1
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    1206:	00e50633          	add	a2,a0,a4
  unsigned byte_index = rank * 4u + file / 2u;
    120a:	001f5593          	srli	a1,t5,0x1
    120e:	8c3e                	mv	s8,a5
    1210:	002f9793          	slli	a5,t6,0x2
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    1214:	00064303          	lbu	t1,0(a2)
    1218:	d23a                	sw	a4,36(sp)
  unsigned byte_index = rank * 4u + file / 2u;
    121a:	00b78733          	add	a4,a5,a1
      (cb->flags & CHESS_BLACK_TO_MOVE) != 0u ? CHESS_BLACK : CHESS_WHITE;
    121e:	02054783          	lbu	a5,32(a0)
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    1222:	00e50633          	add	a2,a0,a4
  unsigned shift = (file & 1u) * 4u;
    1226:	001e7893          	andi	a7,t3,1
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    122a:	00064383          	lbu	t2,0(a2)
  unsigned shift = (file & 1u) * 4u;
    122e:	088a                	slli	a7,a7,0x2
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    1230:	411352b3          	sra	t0,t1,a7
  unsigned shift = (file & 1u) * 4u;
    1234:	001f7813          	andi	a6,t5,1
    1238:	0017d613          	srli	a2,a5,0x1
    123c:	080a                	slli	a6,a6,0x2
    123e:	cc3e                	sw	a5,24(sp)
  struct chessboard child = *cb;
    1240:	c62a                	sw	a0,12(sp)
  const unsigned color =
    1242:	00867793          	andi	a5,a2,8
  unsigned byte_index = rank * 4u + file / 2u;
    1246:	8cae                	mv	s9,a1
  struct chessboard child = *cb;
    1248:	02200613          	li	a2,34
    124c:	85aa                	mv	a1,a0
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    124e:	00f2fb93          	andi	s7,t0,15
    1252:	1868                	addi	a0,sp,60
    1254:	0072f293          	andi	t0,t0,7
    1258:	4103d9b3          	sra	s3,t2,a6
  unsigned byte_index = rank * 4u + file / 2u;
    125c:	d47e                	sw	t6,40(sp)
    125e:	8aba                	mv	s5,a4
  unsigned shift = (file & 1u) * 4u;
    1260:	d072                	sw	t3,32(sp)
    1262:	ce7a                	sw	t5,28(sp)
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    1264:	ca46                	sw	a7,20(sp)
    1266:	c81a                	sw	t1,16(sp)
  const unsigned color =
    1268:	893e                	mv	s2,a5
    126a:	c416                	sw	t0,8(sp)
    126c:	c242                	sw	a6,4(sp)
  const unsigned opponent = color ^ CHESS_BLACK;
    126e:	0087c493          	xori	s1,a5,8
    1272:	02e14b03          	lbu	s6,46(sp)
  struct chessboard child = *cb;
    1276:	5f4030ef          	jal	486a <memcpy>

static inline void chessboard_set_piece(struct chessboard *board, unsigned rank,
                                        unsigned file, uint8_t piece) {
  unsigned byte_index = rank * 4u + file / 2u;
  unsigned shift = (file & 1u) * 4u;
  unsigned mask = CHESS_PIECE_MASK << shift;
    127a:	48d2                	lw	a7,20(sp)
  unsigned shifted_piece = (piece & CHESS_PIECE_MASK) << shift;
  uint8_t *packed = &board->squares[byte_index];
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    127c:	5712                	lw	a4,36(sp)
    127e:	4342                	lw	t1,16(sp)
  unsigned mask = CHESS_PIECE_MASK << shift;
    1280:	43bd                	li	t2,15
    1282:	011398b3          	sll	a7,t2,a7
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    1286:	fff8c893          	not	a7,a7
  if (type == CHESS_KING) {
    128a:	42a2                	lw	t0,8(sp)
    128c:	970a                	add	a4,a4,sp
    128e:	01137633          	and	a2,t1,a7
    1292:	02c70e23          	sb	a2,60(a4)
  child.ep = 0;
    1296:	04010ea3          	sb	zero,93(sp)
  if (type == CHESS_KING) {
    129a:	4719                	li	a4,6
    129c:	4812                	lw	a6,4(sp)
    129e:	46b2                	lw	a3,12(sp)
    12a0:	47e2                	lw	a5,24(sp)
    12a2:	4f72                	lw	t5,28(sp)
    12a4:	5e02                	lw	t3,32(sp)
    12a6:	5fa2                	lw	t6,40(sp)
    12a8:	4e9d                	li	t4,7
    12aa:	10e28263          	beq	t0,a4,13ae <chessboard_try_generated_move+0x1fa>
  unsigned mask = CHESS_PIECE_MASK << shift;
    12ae:	010393b3          	sll	t2,t2,a6
  } else if (type == CHESS_ROOK) {
    12b2:	4711                	li	a4,4
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    12b4:	fff3c393          	not	t2,t2
    12b8:	06e28c63          	beq	t0,a4,1330 <chessboard_try_generated_move+0x17c>
  } else if (type == CHESS_PAWN) {
    12bc:	4705                	li	a4,1
    12be:	24e28463          	beq	t0,a4,1506 <chessboard_try_generated_move+0x352>
  if ((captured & CHESS_TYPE_MASK) == CHESS_ROOK)
    12c2:	0079f713          	andi	a4,s3,7
    12c6:	4691                	li	a3,4
    12c8:	26d70d63          	beq	a4,a3,1542 <chessboard_try_generated_move+0x38e>
    12cc:	109c                	addi	a5,sp,96
    12ce:	97d6                	add	a5,a5,s5
  const uint8_t placed =
    12d0:	120b0563          	beqz	s6,13fa <chessboard_try_generated_move+0x246>
    12d4:	fdc7c683          	lbu	a3,-36(a5)
    12d8:	012b6733          	or	a4,s6,s2
  unsigned shifted_piece = (piece & CHESS_PIECE_MASK) << shift;
    12dc:	8b3d                	andi	a4,a4,15
    12de:	01071733          	sll	a4,a4,a6
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    12e2:	00d3f3b3          	and	t2,t2,a3
    12e6:	00776733          	or	a4,a4,t2
    12ea:	fce78e23          	sb	a4,-36(a5)
          : chessboard_in_check(&child, color))
    12ee:	85ca                	mv	a1,s2
    12f0:	1868                	addi	a0,sp,60
    12f2:	3541                	jal	1172 <chessboard_in_check>
  if (type == CHESS_KING
    12f4:	e965                	bnez	a0,13e4 <chessboard_try_generated_move+0x230>
  child.flags ^= CHESS_BLACK_TO_MOVE;
    12f6:	05c14783          	lbu	a5,92(sp)
    12fa:	0107c793          	xori	a5,a5,16
    12fe:	04f10e23          	sb	a5,92(sp)
  if (next != NULL)
    1302:	000a0863          	beqz	s4,1312 <chessboard_try_generated_move+0x15e>
    *next = child;
    1306:	186c                	addi	a1,sp,60
    1308:	8552                	mv	a0,s4
    130a:	02200613          	li	a2,34
    130e:	55c030ef          	jal	486a <memcpy>
  return true;
    1312:	4705                	li	a4,1
    1314:	442a                	lw	s0,136(sp)
}
    1316:	40ba                	lw	ra,140(sp)
    1318:	449a                	lw	s1,132(sp)
    131a:	490a                	lw	s2,128(sp)
    131c:	59f6                	lw	s3,124(sp)
    131e:	5a66                	lw	s4,120(sp)
    1320:	5ad6                	lw	s5,116(sp)
    1322:	5b46                	lw	s6,112(sp)
    1324:	5bb6                	lw	s7,108(sp)
    1326:	5c26                	lw	s8,104(sp)
    1328:	5c96                	lw	s9,100(sp)
    132a:	853a                	mv	a0,a4
    132c:	6149                	addi	sp,sp,144
    132e:	8082                	ret
  if (rank != (black ? 7 : 0))
    1330:	0079f713          	andi	a4,s3,7
    1334:	1a091163          	bnez	s2,14d6 <chessboard_try_generated_move+0x322>
    1338:	20041b63          	bnez	s0,154e <chessboard_try_generated_move+0x39a>
  if (file == 0)
    133c:	200e0863          	beqz	t3,154c <chessboard_try_generated_move+0x398>
  if (file == 7)
    1340:	25de0963          	beq	t3,t4,1592 <chessboard_try_generated_move+0x3de>
    child.flags &= (uint8_t)~rook_castling_right(from_rank, from_file, color);
    1344:	04f10e23          	sb	a5,92(sp)
    child.flags &=
    1348:	0ff7f793          	zext.b	a5,a5
  if ((captured & CHESS_TYPE_MASK) == CHESS_ROOK)
    134c:	f85710e3          	bne	a4,t0,12cc <chessboard_try_generated_move+0x118>
  if (rank != (black ? 7 : 0))
    1350:	471d                	li	a4,7
    1352:	00ef9c63          	bne	t6,a4,136a <chessboard_try_generated_move+0x1b6>
  if (file == 0)
    1356:	220f0363          	beqz	t5,157c <chessboard_try_generated_move+0x3c8>
  if (file == 7)
    135a:	ff9f0713          	addi	a4,t5,-7
    135e:	00173713          	seqz	a4,a4
    1362:	070a                	slli	a4,a4,0x2
        (uint8_t)~rook_castling_right(move.rank, move.file, opponent);
    1364:	fff74713          	not	a4,a4
    child.flags &=
    1368:	8ff9                	and	a5,a5,a4
  unsigned mask = CHESS_PIECE_MASK << shift;
    136a:	473d                	li	a4,15
    136c:	01071733          	sll	a4,a4,a6
    1370:	04f10e23          	sb	a5,92(sp)
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    1374:	fff74713          	not	a4,a4
  const uint8_t placed =
    1378:	000b0663          	beqz	s6,1384 <chessboard_try_generated_move+0x1d0>
    137c:	012b66b3          	or	a3,s6,s2
    1380:	00f6fb93          	andi	s7,a3,15
    1384:	015107b3          	add	a5,sp,s5
    1388:	03c7c603          	lbu	a2,60(a5)
  unsigned shifted_piece = (piece & CHESS_PIECE_MASK) << shift;
    138c:	010b9833          	sll	a6,s7,a6
  if (type == CHESS_KING
    1390:	4699                	li	a3,6
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    1392:	8f71                	and	a4,a4,a2
    1394:	01076733          	or	a4,a4,a6
    1398:	02e78e23          	sb	a4,60(a5)
    139c:	f4d299e3          	bne	t0,a3,12ee <chessboard_try_generated_move+0x13a>
          ? square_attacked(&child, move.rank, move.file, opponent)
    13a0:	86a6                	mv	a3,s1
    13a2:	867a                	mv	a2,t5
    13a4:	85fe                	mv	a1,t6
    13a6:	1868                	addi	a0,sp,60
    13a8:	f7aff0ef          	jal	b22 <square_attacked>
    13ac:	b7a1                	j	12f4 <chessboard_try_generated_move+0x140>
    const int file_change = move.file - from_file;
    13ae:	41cf0733          	sub	a4,t5,t3
    if (file_change == 2 || file_change == -2) {
    13b2:	00270613          	addi	a2,a4,2
    13b6:	9a6d                	andi	a2,a2,-5
    13b8:	ea69                	bnez	a2,148a <chessboard_try_generated_move+0x2d6>
      const int rook_file = file_change > 0 ? 7 : 0;
    13ba:	00172893          	slti	a7,a4,1
    13be:	411008b3          	neg	a7,a7
    13c2:	ff98f893          	andi	a7,a7,-7
      if (square_attacked(cb, from_rank, from_file, opponent) ||
    13c6:	8536                	mv	a0,a3
      const int rook_file = file_change > 0 ? 7 : 0;
    13c8:	98f6                	add	a7,a7,t4
      if (square_attacked(cb, from_rank, from_file, opponent) ||
    13ca:	86a6                	mv	a3,s1
    13cc:	8672                	mv	a2,t3
    13ce:	85a2                	mv	a1,s0
    13d0:	ce3e                	sw	a5,28(sp)
    13d2:	cc16                	sw	t0,24(sp)
    13d4:	c47a                	sw	t5,8(sp)
    13d6:	ca42                	sw	a6,20(sp)
    13d8:	c87e                	sw	t6,16(sp)
    13da:	c272                	sw	t3,4(sp)
      const int rook_file = file_change > 0 ? 7 : 0;
    13dc:	c646                	sw	a7,12(sp)
      if (square_attacked(cb, from_rank, from_file, opponent) ||
    13de:	f44ff0ef          	jal	b22 <square_attacked>
    13e2:	c51d                	beqz	a0,1410 <chessboard_try_generated_move+0x25c>
    13e4:	442a                	lw	s0,136(sp)
    13e6:	449a                	lw	s1,132(sp)
    13e8:	490a                	lw	s2,128(sp)
    13ea:	59f6                	lw	s3,124(sp)
    13ec:	5a66                	lw	s4,120(sp)
    13ee:	5ad6                	lw	s5,116(sp)
    13f0:	5b46                	lw	s6,112(sp)
    13f2:	5bb6                	lw	s7,108(sp)
    13f4:	5c26                	lw	s8,104(sp)
    13f6:	5c96                	lw	s9,100(sp)
    13f8:	b3c5                	j	11d8 <chessboard_try_generated_move+0x24>
    13fa:	fdc7c703          	lbu	a4,-36(a5)
  unsigned shifted_piece = (piece & CHESS_PIECE_MASK) << shift;
    13fe:	010b9833          	sll	a6,s7,a6
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    1402:	00e3f733          	and	a4,t2,a4
    1406:	01076733          	or	a4,a4,a6
    140a:	fce78e23          	sb	a4,-36(a5)
  if (type == CHESS_KING
    140e:	b5c5                	j	12ee <chessboard_try_generated_move+0x13a>
      const int transit_file = (from_file + move.file) / 2;
    1410:	4f22                	lw	t5,8(sp)
    1412:	4e12                	lw	t3,4(sp)
          square_attacked(&child, from_rank, transit_file, opponent))
    1414:	85a2                	mv	a1,s0
    1416:	c22a                	sw	a0,4(sp)
      const int transit_file = (from_file + move.file) / 2;
    1418:	01cf0633          	add	a2,t5,t3
    141c:	8605                	srai	a2,a2,0x1
          square_attacked(&child, from_rank, transit_file, opponent))
    141e:	86a6                	mv	a3,s1
    1420:	1868                	addi	a0,sp,60
      const int transit_file = (from_file + move.file) / 2;
    1422:	d07a                	sw	t5,32(sp)
          square_attacked(&child, from_rank, transit_file, opponent))
    1424:	c432                	sw	a2,8(sp)
    1426:	efcff0ef          	jal	b22 <square_attacked>
      if (square_attacked(cb, from_rank, from_file, opponent) ||
    142a:	4712                	lw	a4,4(sp)
    142c:	ee0514e3          	bnez	a0,1314 <chessboard_try_generated_move+0x160>
  unsigned byte_index = rank * 4u + file / 2u;
    1430:	48b2                	lw	a7,12(sp)
    1432:	4622                	lw	a2,8(sp)
  unsigned mask = CHESS_PIECE_MASK << shift;
    1434:	43bd                	li	t2,15
  unsigned byte_index = rank * 4u + file / 2u;
    1436:	0018d693          	srli	a3,a7,0x1
    143a:	96e2                	add	a3,a3,s8
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    143c:	968a                	add	a3,a3,sp
  unsigned shift = (file & 1u) * 4u;
    143e:	0018f713          	andi	a4,a7,1
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    1442:	03c6c583          	lbu	a1,60(a3)
  unsigned shift = (file & 1u) * 4u;
    1446:	070a                	slli	a4,a4,0x2
  unsigned mask = CHESS_PIECE_MASK << shift;
    1448:	00e39733          	sll	a4,t2,a4
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    144c:	fff74713          	not	a4,a4
    1450:	8f6d                	and	a4,a4,a1
  unsigned byte_index = rank * 4u + file / 2u;
    1452:	00165593          	srli	a1,a2,0x1
    1456:	95e2                	add	a1,a1,s8
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    1458:	02e68e23          	sb	a4,60(a3)
    145c:	958a                	add	a1,a1,sp
  unsigned shift = (file & 1u) * 4u;
    145e:	00167713          	andi	a4,a2,1
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    1462:	03c5c503          	lbu	a0,60(a1)
  unsigned shift = (file & 1u) * 4u;
    1466:	070a                	slli	a4,a4,0x2
  unsigned mask = CHESS_PIECE_MASK << shift;
    1468:	00e396b3          	sll	a3,t2,a4
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    146c:	fff6c693          	not	a3,a3
  unsigned shifted_piece = (piece & CHESS_PIECE_MASK) << shift;
    1470:	00496613          	ori	a2,s2,4
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    1474:	8ee9                	and	a3,a3,a0
  unsigned shifted_piece = (piece & CHESS_PIECE_MASK) << shift;
    1476:	00e61733          	sll	a4,a2,a4
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    147a:	47f2                	lw	a5,28(sp)
    147c:	42e2                	lw	t0,24(sp)
    147e:	4852                	lw	a6,20(sp)
    1480:	4fc2                	lw	t6,16(sp)
    1482:	5f02                	lw	t5,32(sp)
    1484:	8f55                	or	a4,a4,a3
    1486:	02e58e23          	sb	a4,60(a1)
    const unsigned rights =
    148a:	0079f713          	andi	a4,s3,7
            : CHESS_CASTLE_BLACK_KINGSIDE | CHESS_CASTLE_BLACK_QUEENSIDE;
    148e:	02090d63          	beqz	s2,14c8 <chessboard_try_generated_move+0x314>
    child.flags &= (uint8_t)~rights;
    1492:	9bcd                	andi	a5,a5,-13
    1494:	04f10e23          	sb	a5,92(sp)
  if ((captured & CHESS_TYPE_MASK) == CHESS_ROOK)
    1498:	4691                	li	a3,4
    149a:	04d70a63          	beq	a4,a3,14ee <chessboard_try_generated_move+0x33a>
  unsigned mask = CHESS_PIECE_MASK << shift;
    149e:	46bd                	li	a3,15
    14a0:	010696b3          	sll	a3,a3,a6
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    14a4:	109c                	addi	a5,sp,96
    14a6:	fff6c693          	not	a3,a3
    14aa:	97d6                	add	a5,a5,s5
  const uint8_t placed =
    14ac:	0a0b0663          	beqz	s6,1558 <chessboard_try_generated_move+0x3a4>
    14b0:	fdc7c603          	lbu	a2,-36(a5)
    14b4:	012b6733          	or	a4,s6,s2
  unsigned shifted_piece = (piece & CHESS_PIECE_MASK) << shift;
    14b8:	8b3d                	andi	a4,a4,15
    14ba:	01071733          	sll	a4,a4,a6
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    14be:	8ef1                	and	a3,a3,a2
    14c0:	8f55                	or	a4,a4,a3
    14c2:	fce78e23          	sb	a4,-36(a5)
  if (type == CHESS_KING
    14c6:	bde9                	j	13a0 <chessboard_try_generated_move+0x1ec>
    child.flags &= (uint8_t)~rights;
    14c8:	9bf1                	andi	a5,a5,-4
    14ca:	04f10e23          	sb	a5,92(sp)
  if ((captured & CHESS_TYPE_MASK) == CHESS_ROOK)
    14ce:	4691                	li	a3,4
    14d0:	fcd717e3          	bne	a4,a3,149e <chessboard_try_generated_move+0x2ea>
    14d4:	bdb5                	j	1350 <chessboard_try_generated_move+0x19c>
  if (rank != (black ? 7 : 0))
    14d6:	09d41c63          	bne	s0,t4,156e <chessboard_try_generated_move+0x3ba>
  if (file == 0)
    14da:	0a0e0363          	beqz	t3,1580 <chessboard_try_generated_move+0x3cc>
  if (file == 7)
    14de:	088e0763          	beq	t3,s0,156c <chessboard_try_generated_move+0x3b8>
    child.flags &= (uint8_t)~rook_castling_right(from_rank, from_file, color);
    14e2:	04f10e23          	sb	a5,92(sp)
    child.flags &=
    14e6:	0ff7f793          	zext.b	a5,a5
  if ((captured & CHESS_TYPE_MASK) == CHESS_ROOK)
    14ea:	de5711e3          	bne	a4,t0,12cc <chessboard_try_generated_move+0x118>
  if (rank != (black ? 7 : 0))
    14ee:	e60f9ee3          	bnez	t6,136a <chessboard_try_generated_move+0x1b6>
  if (file == 0)
    14f2:	080f0363          	beqz	t5,1578 <chessboard_try_generated_move+0x3c4>
  if (file == 7)
    14f6:	ff9f0713          	addi	a4,t5,-7
    14fa:	00173713          	seqz	a4,a4
        (uint8_t)~rook_castling_right(move.rank, move.file, opponent);
    14fe:	fff74713          	not	a4,a4
    child.flags &=
    1502:	8ff9                	and	a5,a5,a4
    1504:	b59d                	j	136a <chessboard_try_generated_move+0x1b6>
    const int rank_change = move.rank - from_rank;
    1506:	408f8733          	sub	a4,t6,s0
    if (rank_change == 2 || rank_change == -2)
    150a:	0709                	addi	a4,a4,2
    150c:	9b6d                	andi	a4,a4,-5
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    150e:	00f9f693          	andi	a3,s3,15
    1512:	e709                	bnez	a4,151c <chessboard_try_generated_move+0x368>
      child.ep = (uint8_t)(CHESS_EN_PASSANT_BASE + (unsigned)from_file);
    1514:	ff8e0713          	addi	a4,t3,-8
    1518:	04e10ea3          	sb	a4,93(sp)
    if (move.file != from_file && captured == CHESS_EMPTY)
    151c:	41cf0733          	sub	a4,t5,t3
    1520:	00e03733          	snez	a4,a4
    1524:	0016b693          	seqz	a3,a3
    1528:	8f75                	and	a4,a4,a3
    152a:	d8070ce3          	beqz	a4,12c2 <chessboard_try_generated_move+0x10e>
  unsigned byte_index = rank * 4u + file / 2u;
    152e:	018c8733          	add	a4,s9,s8
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    1532:	970a                	add	a4,a4,sp
    1534:	03c74683          	lbu	a3,60(a4)
    1538:	00d3f6b3          	and	a3,t2,a3
    153c:	02d70e23          	sb	a3,60(a4)
  if ((captured & CHESS_TYPE_MASK) == CHESS_ROOK)
    1540:	b371                	j	12cc <chessboard_try_generated_move+0x118>
    child.flags &=
    1542:	05c14783          	lbu	a5,92(sp)
  if (rank != (black ? 7 : 0))
    1546:	fa0914e3          	bnez	s2,14ee <chessboard_try_generated_move+0x33a>
    154a:	b519                	j	1350 <chessboard_try_generated_move+0x19c>
    child.flags &= (uint8_t)~rook_castling_right(from_rank, from_file, color);
    154c:	9bf5                	andi	a5,a5,-3
    154e:	04f10e23          	sb	a5,92(sp)
  if ((captured & CHESS_TYPE_MASK) == CHESS_ROOK)
    1552:	d6571de3          	bne	a4,t0,12cc <chessboard_try_generated_move+0x118>
    1556:	bbed                	j	1350 <chessboard_try_generated_move+0x19c>
    1558:	fdc7c703          	lbu	a4,-36(a5)
  unsigned shifted_piece = (piece & CHESS_PIECE_MASK) << shift;
    155c:	010b9833          	sll	a6,s7,a6
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    1560:	8ef9                	and	a3,a3,a4
    1562:	0106e6b3          	or	a3,a3,a6
    1566:	fcd78e23          	sb	a3,-36(a5)
  if (type == CHESS_KING
    156a:	bd1d                	j	13a0 <chessboard_try_generated_move+0x1ec>
    child.flags &= (uint8_t)~rook_castling_right(from_rank, from_file, color);
    156c:	9bed                	andi	a5,a5,-5
    156e:	04f10e23          	sb	a5,92(sp)
  if ((captured & CHESS_TYPE_MASK) == CHESS_ROOK)
    1572:	d4571de3          	bne	a4,t0,12cc <chessboard_try_generated_move+0x118>
    1576:	bfa5                	j	14ee <chessboard_try_generated_move+0x33a>
    child.flags &=
    1578:	9bf5                	andi	a5,a5,-3
    157a:	bbc5                	j	136a <chessboard_try_generated_move+0x1b6>
    157c:	9bdd                	andi	a5,a5,-9
    157e:	b3f5                	j	136a <chessboard_try_generated_move+0x1b6>
    child.flags &= (uint8_t)~rook_castling_right(from_rank, from_file, color);
    1580:	ff77f693          	andi	a3,a5,-9
    1584:	04d10e23          	sb	a3,92(sp)
  if ((captured & CHESS_TYPE_MASK) == CHESS_ROOK)
    1588:	d45712e3          	bne	a4,t0,12cc <chessboard_try_generated_move+0x118>
    child.flags &=
    158c:	05c14783          	lbu	a5,92(sp)
    1590:	bfb9                	j	14ee <chessboard_try_generated_move+0x33a>
    child.flags &= (uint8_t)~rook_castling_right(from_rank, from_file, color);
    1592:	9bf9                	andi	a5,a5,-2
    1594:	bf6d                	j	154e <chessboard_try_generated_move+0x39a>

00001596 <chessboard_move_is_irreversible>:
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    1596:	058a                	slli	a1,a1,0x2
  unsigned byte_index = rank * 4u + file / 2u;
    1598:	00165793          	srli	a5,a2,0x1

bool chessboard_move_is_irreversible(const struct chessboard *before,
                                     int from_rank, int from_file,
                                     struct chess_move move,
                                     const struct chessboard *after) {
    159c:	1141                	addi	sp,sp,-16
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    159e:	95aa                	add	a1,a1,a0
    15a0:	c636                	sw	a3,12(sp)
    15a2:	95be                	add	a1,a1,a5
    15a4:	0005c783          	lbu	a5,0(a1)
  unsigned shift = (file & 1u) * 4u;
    15a8:	8a05                	andi	a2,a2,1
    15aa:	060a                	slli	a2,a2,0x2
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    15ac:	40c7d7b3          	sra	a5,a5,a2
                           CHESS_CASTLE_WHITE_QUEENSIDE |
                           CHESS_CASTLE_BLACK_KINGSIDE |
                           CHESS_CASTLE_BLACK_QUEENSIDE;
  return (piece_at(before, from_rank, from_file) & CHESS_TYPE_MASK) ==
             CHESS_PAWN ||
         piece_at(before, move.rank, move.file) != CHESS_EMPTY ||
    15b0:	8b9d                	andi	a5,a5,7
    15b2:	4685                	li	a3,1
    15b4:	02d78363          	beq	a5,a3,15da <chessboard_move_is_irreversible+0x44>
  return chessboard_get_piece(cb, (unsigned)rank, (unsigned)file);
    15b8:	00c10783          	lb	a5,12(sp)
         piece_at(before, move.rank, move.file) != CHESS_EMPTY ||
    15bc:	00d10683          	lb	a3,13(sp)
    15c0:	078a                	slli	a5,a5,0x2
  unsigned byte_index = rank * 4u + file / 2u;
    15c2:	0016d613          	srli	a2,a3,0x1
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    15c6:	97aa                	add	a5,a5,a0
    15c8:	97b2                	add	a5,a5,a2
    15ca:	0007c783          	lbu	a5,0(a5)
  unsigned shift = (file & 1u) * 4u;
    15ce:	8a85                	andi	a3,a3,1
    15d0:	068a                	slli	a3,a3,0x2
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    15d2:	40d7d7b3          	sra	a5,a5,a3
             CHESS_PAWN ||
    15d6:	8bbd                	andi	a5,a5,15
    15d8:	c781                	beqz	a5,15e0 <chessboard_move_is_irreversible+0x4a>
                                     const struct chessboard *after) {
    15da:	4505                	li	a0,1
         ((before->flags ^ after->flags) & castling) != 0;
}
    15dc:	0141                	addi	sp,sp,16
    15de:	8082                	ret
         ((before->flags ^ after->flags) & castling) != 0;
    15e0:	02054503          	lbu	a0,32(a0)
    15e4:	02074783          	lbu	a5,32(a4)
}
    15e8:	0141                	addi	sp,sp,16
         ((before->flags ^ after->flags) & castling) != 0;
    15ea:	8d3d                	xor	a0,a0,a5
         piece_at(before, move.rank, move.file) != CHESS_EMPTY ||
    15ec:	893d                	andi	a0,a0,15
    15ee:	00a03533          	snez	a0,a0
}
    15f2:	8082                	ret

000015f4 <chessboard_hash>:
  return chessboard_hash(&canonical);
}

uint64_t chessboard_hash(const struct chessboard *cb) {
  const uint64_t prime = UINT64_C(0x100000001b3);
  uint64_t key = UINT64_C(0xcbf29ce484222325);
    15f4:	842227b7          	lui	a5,0x84222
    15f8:	cbf2a737          	lui	a4,0xcbf2a
    15fc:	86aa                	mv	a3,a0
    15fe:	02050893          	addi	a7,a0,32
    1602:	32578793          	addi	a5,a5,805 # 84222325 <_stack_top+0x74212325>
    1606:	ce470713          	addi	a4,a4,-796 # cbf29ce4 <_stack_top+0xbbf19ce4>

  /* FNV-1a over the 32 packed piece bytes and two position-state bytes. */
  for (size_t i = 0; i < sizeof cb->squares; ++i)
    key = (key ^ cb->squares[i]) * prime;
    160a:	1b300593          	li	a1,435
    160e:	0006c803          	lbu	a6,0(a3)
    1612:	02b70633          	mul	a2,a4,a1
  for (size_t i = 0; i < sizeof cb->squares; ++i)
    1616:	0685                	addi	a3,a3,1
    key = (key ^ cb->squares[i]) * prime;
    1618:	00f847b3          	xor	a5,a6,a5
    161c:	00879813          	slli	a6,a5,0x8
    1620:	02b7b733          	mulhu	a4,a5,a1
    1624:	9642                	add	a2,a2,a6
    1626:	02b787b3          	mul	a5,a5,a1
    162a:	9732                	add	a4,a4,a2
  for (size_t i = 0; i < sizeof cb->squares; ++i)
    162c:	fed891e3          	bne	a7,a3,160e <chessboard_hash+0x1a>
  const unsigned position_flags =
      CHESS_CASTLE_WHITE_KINGSIDE | CHESS_CASTLE_WHITE_QUEENSIDE |
      CHESS_CASTLE_BLACK_KINGSIDE | CHESS_CASTLE_BLACK_QUEENSIDE |
      CHESS_BLACK_TO_MOVE;
  const unsigned ep = cb->ep >= CHESS_EN_PASSANT_BASE ? cb->ep : 0u;
  key = (key ^ (cb->flags & position_flags)) * prime;
    1630:	02054683          	lbu	a3,32(a0)
    1634:	1b300613          	li	a2,435
    1638:	02c70733          	mul	a4,a4,a2
    163c:	8afd                	andi	a3,a3,31
    163e:	8ebd                	xor	a3,a3,a5
    1640:	00869593          	slli	a1,a3,0x8
  const unsigned ep = cb->ep >= CHESS_EN_PASSANT_BASE ? cb->ep : 0u;
    1644:	02154303          	lbu	t1,33(a0)
    1648:	0f700793          	li	a5,247
  key = (key ^ ep) * prime;

  /* MurmurHash3's finalizer mixes bits before power-of-two table indexing. */
  key ^= key >> 33;
  key *= UINT64_C(0xff51afd7ed558ccd);
    164c:	ff51b537          	lui	a0,0xff51b
  key = (key ^ (cb->flags & position_flags)) * prime;
    1650:	02c6b833          	mulhu	a6,a3,a2
  const unsigned ep = cb->ep >= CHESS_EN_PASSANT_BASE ? cb->ep : 0u;
    1654:	0067b7b3          	sltu	a5,a5,t1
    1658:	40f007b3          	neg	a5,a5
    165c:	00f37333          	and	t1,t1,a5
  key = (key ^ (cb->flags & position_flags)) * prime;
    1660:	00b707b3          	add	a5,a4,a1
  key *= UINT64_C(0xff51afd7ed558ccd);
    1664:	ed5595b7          	lui	a1,0xed559
    1668:	ccd58593          	addi	a1,a1,-819 # ed558ccd <_stack_top+0xdd548ccd>
  key = (key ^ (cb->flags & position_flags)) * prime;
    166c:	02c686b3          	mul	a3,a3,a2
  key *= UINT64_C(0xff51afd7ed558ccd);
    1670:	fd750513          	addi	a0,a0,-41 # ff51afd7 <_stack_top+0xef50afd7>
  key ^= key >> 33;
  key *= UINT64_C(0xc4ceb9fe1a85ec53);
    1674:	c4cec8b7          	lui	a7,0xc4cec
  key = (key ^ (cb->flags & position_flags)) * prime;
    1678:	97c2                	add	a5,a5,a6
  key *= UINT64_C(0xc4ceb9fe1a85ec53);
    167a:	1a85f837          	lui	a6,0x1a85f
    167e:	c5380813          	addi	a6,a6,-941 # 1a85ec53 <_stack_top+0xa84ec53>
    1682:	9fe88893          	addi	a7,a7,-1538 # c4ceb9fe <_stack_top+0xb4cdb9fe>
  key = (key ^ ep) * prime;
    1686:	02c787b3          	mul	a5,a5,a2
    168a:	0066c6b3          	xor	a3,a3,t1
    168e:	00869313          	slli	t1,a3,0x8
    1692:	02c6b733          	mulhu	a4,a3,a2
    1696:	979a                	add	a5,a5,t1
    1698:	02c686b3          	mul	a3,a3,a2
    169c:	97ba                	add	a5,a5,a4
  key ^= key >> 33;
    169e:	0017d713          	srli	a4,a5,0x1
  key *= UINT64_C(0xff51afd7ed558ccd);
    16a2:	02b787b3          	mul	a5,a5,a1
  key ^= key >> 33;
    16a6:	8f35                	xor	a4,a4,a3
  key *= UINT64_C(0xff51afd7ed558ccd);
    16a8:	02a706b3          	mul	a3,a4,a0
    16ac:	02b73633          	mulhu	a2,a4,a1
    16b0:	97b6                	add	a5,a5,a3
    16b2:	02b70733          	mul	a4,a4,a1
    16b6:	97b2                	add	a5,a5,a2
  key ^= key >> 33;
    16b8:	0017d513          	srli	a0,a5,0x1
  key *= UINT64_C(0xc4ceb9fe1a85ec53);
    16bc:	030785b3          	mul	a1,a5,a6
  key ^= key >> 33;
    16c0:	8d39                	xor	a0,a0,a4
  key *= UINT64_C(0xc4ceb9fe1a85ec53);
    16c2:	031507b3          	mul	a5,a0,a7
    16c6:	03053733          	mulhu	a4,a0,a6
    16ca:	95be                	add	a1,a1,a5
    16cc:	03050533          	mul	a0,a0,a6
    16d0:	95ba                	add	a1,a1,a4
  return key ^ (key >> 33);
    16d2:	0015d793          	srli	a5,a1,0x1
}
    16d6:	8d3d                	xor	a0,a0,a5
    16d8:	8082                	ret

000016da <chessboard_repetition_key>:
uint64_t chessboard_repetition_key(const struct chessboard *cb) {
    16da:	7159                	addi	sp,sp,-112
    16dc:	d686                	sw	ra,108(sp)
    16de:	d2a6                	sw	s1,100(sp)
  if (cb->ep == 0)
    16e0:	02154483          	lbu	s1,33(a0)
    16e4:	12048063          	beqz	s1,1804 <chessboard_repetition_key+0x12a>
  const int rank = black ? 3 : 4;
    16e8:	ccd2                	sw	s4,88(sp)
    16ea:	d4a2                	sw	s0,104(sp)
    16ec:	d0ca                	sw	s2,96(sp)
    16ee:	cece                	sw	s3,92(sp)
    16f0:	cad6                	sw	s5,84(sp)
    16f2:	c8da                	sw	s6,80(sp)
    16f4:	c6de                	sw	s7,76(sp)
    16f6:	c4e2                	sw	s8,72(sp)
    16f8:	02054783          	lbu	a5,32(a0)
  const int to_file = (int)cb->ep - (int)CHESS_EN_PASSANT_BASE;
    16fc:	f0848a13          	addi	s4,s1,-248
  const int rank = black ? 3 : 4;
    1700:	8bc1                	andi	a5,a5,16
    1702:	e7ad                	bnez	a5,176c <chessboard_repetition_key+0x92>
    1704:	47c1                	li	a5,16
    1706:	4911                	li	s2,4
  const int to_rank = black ? 2 : 5;
    1708:	4995                	li	s3,5
  const uint8_t pawn = CHESS_PAWN | (black ? CHESS_BLACK : CHESS_WHITE);
    170a:	4b85                	li	s7,1
    170c:	f0748b13          	addi	s6,s1,-249
    1710:	842a                	mv	s0,a0
    1712:	00f50c33          	add	s8,a0,a5
    1716:	f0b48493          	addi	s1,s1,-245
    if (!on_board(rank, file) || piece_at(cb, rank, file) != pawn)
    171a:	4a9d                	li	s5,7
    171c:	016aef63          	bltu	s5,s6,173a <chessboard_repetition_key+0x60>
  unsigned byte_index = rank * 4u + file / 2u;
    1720:	001b5793          	srli	a5,s6,0x1
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    1724:	97e2                	add	a5,a5,s8
    1726:	0007c783          	lbu	a5,0(a5)
  unsigned shift = (file & 1u) * 4u;
    172a:	001b7713          	andi	a4,s6,1
    172e:	070a                	slli	a4,a4,0x2
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    1730:	40e7d7b3          	sra	a5,a5,a4
    1734:	8bbd                	andi	a5,a5,15
    1736:	04fb8063          	beq	s7,a5,1776 <chessboard_repetition_key+0x9c>
  for (int offset = -1; offset <= 1; offset += 2) {
    173a:	0b09                	addi	s6,s6,2
    173c:	fe9b10e3          	bne	s6,s1,171c <chessboard_repetition_key+0x42>
  struct chessboard canonical = *cb;
    1740:	85a2                	mv	a1,s0
    1742:	0868                	addi	a0,sp,28
    1744:	02200613          	li	a2,34
    1748:	122030ef          	jal	486a <memcpy>
  return chessboard_hash(&canonical);
    174c:	0868                	addi	a0,sp,28
  canonical.ep = 0;
    174e:	02010ea3          	sb	zero,61(sp)
  return chessboard_hash(&canonical);
    1752:	354d                	jal	15f4 <chessboard_hash>
}
    1754:	50b6                	lw	ra,108(sp)
    1756:	5426                	lw	s0,104(sp)
    1758:	5906                	lw	s2,96(sp)
    175a:	49f6                	lw	s3,92(sp)
    175c:	4a66                	lw	s4,88(sp)
    175e:	4ad6                	lw	s5,84(sp)
    1760:	4b46                	lw	s6,80(sp)
    1762:	4bb6                	lw	s7,76(sp)
    1764:	4c26                	lw	s8,72(sp)
    1766:	5496                	lw	s1,100(sp)
    1768:	6165                	addi	sp,sp,112
    176a:	8082                	ret
  const int rank = black ? 3 : 4;
    176c:	47b1                	li	a5,12
    176e:	490d                	li	s2,3
  const int to_rank = black ? 2 : 5;
    1770:	4989                	li	s3,2
  const uint8_t pawn = CHESS_PAWN | (black ? CHESS_BLACK : CHESS_WHITE);
    1772:	4ba5                	li	s7,9
    1774:	bf61                	j	170c <chessboard_repetition_key+0x32>
  return (struct chess_move){(int8_t)rank, (int8_t)file, promotion};
    1776:	01891813          	slli	a6,s2,0x18
    177a:	018b1893          	slli	a7,s6,0x18
    177e:	41885813          	srai	a6,a6,0x18
    1782:	4188d893          	srai	a7,a7,0x18
    1786:	4781                	li	a5,0
    1788:	a019                	j	178e <chessboard_repetition_key+0xb4>
    } while (candidate.rank >= 0);
    178a:	fa0848e3          	bltz	a6,173a <chessboard_repetition_key+0x60>
      candidate = get_new_move(cb, rank, file, candidate.rank, candidate.file,
    178e:	8746                	mv	a4,a7
    1790:	86c2                	mv	a3,a6
    1792:	865a                	mv	a2,s6
    1794:	85ca                	mv	a1,s2
    1796:	8522                	mv	a0,s0
    1798:	ccaff0ef          	jal	c62 <get_new_move>
    179c:	00855793          	srli	a5,a0,0x8
    17a0:	01879893          	slli	a7,a5,0x18
    17a4:	01851813          	slli	a6,a0,0x18
    17a8:	4188d893          	srai	a7,a7,0x18
    17ac:	41885813          	srai	a6,a6,0x18
      if (candidate.rank == to_rank && candidate.file == to_file &&
    17b0:	414886b3          	sub	a3,a7,s4
    17b4:	41380733          	sub	a4,a6,s3
      candidate = get_new_move(cb, rank, file, candidate.rank, candidate.file,
    17b8:	00f10ca3          	sb	a5,25(sp)
      if (candidate.rank == to_rank && candidate.file == to_file &&
    17bc:	0016b693          	seqz	a3,a3
      candidate = get_new_move(cb, rank, file, candidate.rank, candidate.file,
    17c0:	01055793          	srli	a5,a0,0x10
      if (candidate.rank == to_rank && candidate.file == to_file &&
    17c4:	00173713          	seqz	a4,a4
      candidate = get_new_move(cb, rank, file, candidate.rank, candidate.file,
    17c8:	00f10d23          	sb	a5,26(sp)
    17cc:	00a10c23          	sb	a0,24(sp)
      if (candidate.rank == to_rank && candidate.file == to_file &&
    17d0:	8f75                	and	a4,a4,a3
      candidate = get_new_move(cb, rank, file, candidate.rank, candidate.file,
    17d2:	0ff7f793          	zext.b	a5,a5
      if (candidate.rank == to_rank && candidate.file == to_file &&
    17d6:	db55                	beqz	a4,178a <chessboard_repetition_key+0xb0>
          chessboard_try_generated_move(cb, rank, file, candidate, NULL))
    17d8:	46e2                	lw	a3,24(sp)
    17da:	4701                	li	a4,0
    17dc:	865a                	mv	a2,s6
    17de:	85ca                	mv	a1,s2
    17e0:	8522                	mv	a0,s0
    17e2:	c642                	sw	a6,12(sp)
    17e4:	c446                	sw	a7,8(sp)
    17e6:	c23e                	sw	a5,4(sp)
    17e8:	32f1                	jal	11b4 <chessboard_try_generated_move>
      if (candidate.rank == to_rank && candidate.file == to_file &&
    17ea:	4792                	lw	a5,4(sp)
    17ec:	48a2                	lw	a7,8(sp)
    17ee:	4832                	lw	a6,12(sp)
    17f0:	dd59                	beqz	a0,178e <chessboard_repetition_key+0xb4>
        return chessboard_hash(cb);
    17f2:	8522                	mv	a0,s0
    17f4:	5906                	lw	s2,96(sp)
    17f6:	5426                	lw	s0,104(sp)
    17f8:	49f6                	lw	s3,92(sp)
    17fa:	4a66                	lw	s4,88(sp)
    17fc:	4ad6                	lw	s5,84(sp)
    17fe:	4b46                	lw	s6,80(sp)
    1800:	4bb6                	lw	s7,76(sp)
    1802:	4c26                	lw	s8,72(sp)
}
    1804:	50b6                	lw	ra,108(sp)
    1806:	5496                	lw	s1,100(sp)
    1808:	6165                	addi	sp,sp,112
        return chessboard_hash(cb);
    180a:	b3ed                	j	15f4 <chessboard_hash>

0000180c <turn_stop_reason>:
  return (uint64_t)previous * growth <=
         (uint64_t)remaining_ms * older * 4u / 5u;
}

static search_stop_reason turn_stop_reason(void) {
  if (time_moving >= turn_budget_ms)
    180c:	8281a683          	lw	a3,-2008(gp) # 1000059c <time_moving>
    1810:	8201a783          	lw	a5,-2016(gp) # 10000594 <turn_budget_ms>
    return STOP_DEADLINE;
    1814:	4505                	li	a0,1
  if (time_moving >= turn_budget_ms)
    1816:	0cf6f463          	bgeu	a3,a5,18de <turn_stop_reason+0xd2>
  if (turn.stable_depths >= STABLE_DEPTHS &&
    181a:	10006737          	lui	a4,0x10006
    181e:	ac870713          	addi	a4,a4,-1336 # 10005ac8 <turn>
    1822:	574c                	lw	a1,44(a4)
    1824:	460d                	li	a2,3
    1826:	00b67e63          	bgeu	a2,a1,1842 <turn_stop_reason+0x36>
      time_moving >= turn_budget_ms * 4u / 5u)
    182a:	ccccd5b7          	lui	a1,0xccccd
    182e:	ccd58593          	addi	a1,a1,-819 # cccccccd <_stack_top+0xbccbcccd>
    1832:	00279613          	slli	a2,a5,0x2
    1836:	02b63633          	mulhu	a2,a2,a1
    return STOP_STABLE_MOVE;
    183a:	4509                	li	a0,2
      time_moving >= turn_budget_ms * 4u / 5u)
    183c:	8209                	srli	a2,a2,0x2
  if (turn.stable_depths >= STABLE_DEPTHS &&
    183e:	0ac6f063          	bgeu	a3,a2,18de <turn_stop_reason+0xd2>
  if (turn.iteration_pending &&
    1842:	03074603          	lbu	a2,48(a4)
    1846:	ce11                	beqz	a2,1862 <turn_stop_reason+0x56>
  const uint32_t previous = turn.iteration_ms[1];
    1848:	02472803          	lw	a6,36(a4)
  const uint32_t older = turn.iteration_ms[2];
    184c:	5708                	lw	a0,40(a4)
  const uint32_t recent = turn.iteration_ms[0];
    184e:	5318                	lw	a4,32(a4)
  if (older == 0 || previous == 0 || recent == 0)
    1850:	00183613          	seqz	a2,a6
    1854:	00153593          	seqz	a1,a0
    1858:	8dd1                	or	a1,a1,a2
    185a:	00173613          	seqz	a2,a4
    185e:	8e4d                	or	a2,a2,a1
    1860:	c219                	beqz	a2,1866 <turn_stop_reason+0x5a>
      !next_iteration_fits(turn_budget_ms - time_moving))
    return STOP_DEPTH_FORECAST;
  return SEARCH_CONTINUE;
    1862:	4501                	li	a0,0
    1864:	8082                	ret
  const uint32_t growth = recent > older ? recent : older;
    1866:	863a                	mv	a2,a4
    1868:	00a77363          	bgeu	a4,a0,186e <turn_stop_reason+0x62>
    186c:	862a                	mv	a2,a0
      !next_iteration_fits(turn_budget_ms - time_moving))
    186e:	8f95                	sub	a5,a5,a3
         (uint64_t)remaining_ms * older * 4u / 5u;
    1870:	02a786b3          	mul	a3,a5,a0
    1874:	ccccd5b7          	lui	a1,0xccccd
    1878:	ccd58593          	addi	a1,a1,-819 # cccccccd <_stack_top+0xbccbcccd>
    187c:	ccccd8b7          	lui	a7,0xccccd
    1880:	ccc88893          	addi	a7,a7,-820 # cccccccc <_stack_top+0xbccbcccc>
    1884:	02a7b7b3          	mulhu	a5,a5,a0
    1888:	01e6d713          	srli	a4,a3,0x1e
    188c:	068a                	slli	a3,a3,0x2
  return (uint64_t)previous * growth <=
    188e:	03063333          	mulhu	t1,a2,a6
         (uint64_t)remaining_ms * older * 4u / 5u;
    1892:	078a                	slli	a5,a5,0x2
    1894:	97ba                	add	a5,a5,a4
    1896:	00f68733          	add	a4,a3,a5
    189a:	00d73533          	sltu	a0,a4,a3
    189e:	972a                	add	a4,a4,a0
    18a0:	02b73533          	mulhu	a0,a4,a1
  return (uint64_t)previous * growth <=
    18a4:	03060633          	mul	a2,a2,a6
         (uint64_t)remaining_ms * older * 4u / 5u;
    18a8:	00255813          	srli	a6,a0,0x2
    18ac:	9971                	andi	a0,a0,-4
    18ae:	9542                	add	a0,a0,a6
    18b0:	8f09                	sub	a4,a4,a0
    18b2:	40e68733          	sub	a4,a3,a4
    18b6:	00e6b6b3          	sltu	a3,a3,a4
    18ba:	8f95                	sub	a5,a5,a3
    18bc:	02b787b3          	mul	a5,a5,a1
    18c0:	031706b3          	mul	a3,a4,a7
    18c4:	02b73533          	mulhu	a0,a4,a1
    18c8:	97b6                	add	a5,a5,a3
    18ca:	02b70733          	mul	a4,a4,a1
    18ce:	97aa                	add	a5,a5,a0
  if (turn.iteration_pending &&
    18d0:	0067e663          	bltu	a5,t1,18dc <turn_stop_reason+0xd0>
    18d4:	f8f317e3          	bne	t1,a5,1862 <turn_stop_reason+0x56>
    18d8:	f8c775e3          	bgeu	a4,a2,1862 <turn_stop_reason+0x56>
    return STOP_DEPTH_FORECAST;
    18dc:	450d                	li	a0,3
}
    18de:	8082                	ret

000018e0 <log_uint>:
static void log_uint(uint32_t value) {
    18e0:	1101                	addi	sp,sp,-32
    digits[count++] = (char)('0' + value % 10u);
    18e2:	ccccd5b7          	lui	a1,0xccccd
static void log_uint(uint32_t value) {
    18e6:	ca26                	sw	s1,20(sp)
    18e8:	ce06                	sw	ra,28(sp)
    18ea:	cc22                	sw	s0,24(sp)
    18ec:	c84a                	sw	s2,16(sp)
    digits[count++] = (char)('0' + value % 10u);
    18ee:	ccd58593          	addi	a1,a1,-819 # cccccccd <_stack_top+0xbccbcccd>
  unsigned count = 0;
    18f2:	4681                	li	a3,0
    18f4:	0044                	addi	s1,sp,4
  } while (value != 0);
    18f6:	4825                	li	a6,9
    digits[count++] = (char)('0' + value % 10u);
    18f8:	02b537b3          	mulhu	a5,a0,a1
    18fc:	0685                	addi	a3,a3,1
    18fe:	862a                	mv	a2,a0
    1900:	00d48433          	add	s0,s1,a3
    1904:	838d                	srli	a5,a5,0x3
    1906:	00279713          	slli	a4,a5,0x2
    190a:	973e                	add	a4,a4,a5
    190c:	0706                	slli	a4,a4,0x1
    190e:	8d19                	sub	a0,a0,a4
    1910:	03050513          	addi	a0,a0,48
    1914:	fea40fa3          	sb	a0,-1(s0)
    value /= 10u;
    1918:	853e                	mv	a0,a5
  } while (value != 0);
    191a:	fcc86fe3          	bltu	a6,a2,18f8 <log_uint+0x18>
    log_byte(digits[--count]);
    191e:	fff44903          	lbu	s2,-1(s0)
  uart_putc((char)0xAAu);
    1922:	0aa00513          	li	a0,170
    1926:	723010ef          	jal	3848 <uart_putc>
  uart_putc(byte);
    192a:	854a                	mv	a0,s2
  while (count != 0)
    192c:	147d                	addi	s0,s0,-1
  uart_putc(byte);
    192e:	71b010ef          	jal	3848 <uart_putc>
  while (count != 0)
    1932:	fe8496e3          	bne	s1,s0,191e <log_uint+0x3e>
}
    1936:	40f2                	lw	ra,28(sp)
    1938:	4462                	lw	s0,24(sp)
    193a:	44d2                	lw	s1,20(sp)
    193c:	4942                	lw	s2,16(sp)
    193e:	6105                	addi	sp,sp,32
    1940:	8082                	ret

00001942 <log_move.isra.0>:
static void log_move(alpha_beta_move move) {
    1942:	1101                	addi	sp,sp,-32
    1944:	cc22                	sw	s0,24(sp)
    1946:	842a                	mv	s0,a0
  uart_putc((char)0xAAu);
    1948:	0aa00513          	li	a0,170
static void log_move(alpha_beta_move move) {
    194c:	c03a                	sw	a4,0(sp)
    194e:	ce06                	sw	ra,28(sp)
    1950:	c432                	sw	a2,8(sp)
    1952:	c236                	sw	a3,4(sp)
    1954:	c62e                	sw	a1,12(sp)
  uart_putc((char)0xAAu);
    1956:	6f3010ef          	jal	3848 <uart_putc>
  log_byte((char)('a' + move.from_file));
    195a:	45b2                	lw	a1,12(sp)
    195c:	06158593          	addi	a1,a1,97
  uart_putc(byte);
    1960:	0ff5f513          	zext.b	a0,a1
    1964:	6e5010ef          	jal	3848 <uart_putc>
  uart_putc((char)0xAAu);
    1968:	0aa00513          	li	a0,170
    196c:	6dd010ef          	jal	3848 <uart_putc>
  log_byte((char)('1' + move.from_rank));
    1970:	03140513          	addi	a0,s0,49
  uart_putc(byte);
    1974:	0ff57513          	zext.b	a0,a0
    1978:	6d1010ef          	jal	3848 <uart_putc>
  uart_putc((char)0xAAu);
    197c:	0aa00513          	li	a0,170
    1980:	6c9010ef          	jal	3848 <uart_putc>
  log_byte((char)('a' + move.to.file));
    1984:	4692                	lw	a3,4(sp)
    1986:	06168693          	addi	a3,a3,97
  uart_putc(byte);
    198a:	0ff6f513          	zext.b	a0,a3
    198e:	6bb010ef          	jal	3848 <uart_putc>
  uart_putc((char)0xAAu);
    1992:	0aa00513          	li	a0,170
    1996:	6b3010ef          	jal	3848 <uart_putc>
  log_byte((char)('1' + move.to.rank));
    199a:	4622                	lw	a2,8(sp)
    199c:	03160613          	addi	a2,a2,49
  uart_putc(byte);
    19a0:	0ff67513          	zext.b	a0,a2
    19a4:	6a5010ef          	jal	3848 <uart_putc>
  if (move.to.promotion >= CHESS_KNIGHT && move.to.promotion <= CHESS_QUEEN)
    19a8:	4702                	lw	a4,0(sp)
    19aa:	468d                	li	a3,3
    19ac:	ffe70793          	addi	a5,a4,-2
    19b0:	0ff7f793          	zext.b	a5,a5
    19b4:	00f6f663          	bgeu	a3,a5,19c0 <log_move.isra.0+0x7e>
}
    19b8:	40f2                	lw	ra,28(sp)
    19ba:	4462                	lw	s0,24(sp)
    19bc:	6105                	addi	sp,sp,32
    19be:	8082                	ret
    log_byte(promotions[move.to.promotion]);
    19c0:	6799                	lui	a5,0x6
    19c2:	8d478793          	addi	a5,a5,-1836 # 58d4 <promotions.2>
    19c6:	97ba                	add	a5,a5,a4
    19c8:	0007c783          	lbu	a5,0(a5)
  uart_putc((char)0xAAu);
    19cc:	0aa00513          	li	a0,170
    log_byte(promotions[move.to.promotion]);
    19d0:	843e                	mv	s0,a5
  uart_putc((char)0xAAu);
    19d2:	677010ef          	jal	3848 <uart_putc>
  uart_putc(byte);
    19d6:	8522                	mv	a0,s0
}
    19d8:	4462                	lw	s0,24(sp)
    19da:	40f2                	lw	ra,28(sp)
    19dc:	6105                	addi	sp,sp,32
  uart_putc(byte);
    19de:	66b0106f          	j	3848 <uart_putc>

000019e2 <start_turn_clock>:
  if (time_seconds <= 0)
    19e2:	0ca05163          	blez	a0,1aa4 <start_turn_clock+0xc2>
    gametime = time_seconds > INT_MAX / 1000 ? INT_MAX : time_seconds * 1000;
    19e6:	0020c7b7          	lui	a5,0x20c
    19ea:	49b78793          	addi	a5,a5,1179 # 20c49b <_data_load_start+0x206b83>
    19ee:	06a7cf63          	blt	a5,a0,1a6c <start_turn_clock+0x8a>
    19f2:	3e800793          	li	a5,1000
    19f6:	02f50533          	mul	a0,a0,a5
  move_to_play = (alpha_beta_result){0};
    19fa:	100067b7          	lui	a5,0x10006
    19fe:	ac878793          	addi	a5,a5,-1336 # 10005ac8 <turn>
}

uint32_t estimate_max_think_time(void) {
  const uint32_t clock_remaining = gametime > 0 ? (uint32_t)gametime : 0u;
  const uint32_t reserved = RESERVE_TIME + SUBMISSION_MARGIN;
  if (clock_remaining <= reserved)
    1a02:	6705                	lui	a4,0x1
  move_to_play = (alpha_beta_result){0};
    1a04:	0207aa23          	sw	zero,52(a5)
    1a08:	0207ac23          	sw	zero,56(a5)
    gametime = 0;
    1a0c:	82a1ac23          	sw	a0,-1992(gp) # 100005ac <gametime>
  move_to_play = (alpha_beta_result){0};
    1a10:	0207ae23          	sw	zero,60(a5)
    1a14:	0407a023          	sw	zero,64(a5)
    1a18:	0407a223          	sw	zero,68(a5)
    1a1c:	0407a423          	sw	zero,72(a5)
  last_update_gametime = now_ms;
    1a20:	82b1aa23          	sw	a1,-1996(gp) # 100005a8 <last_update_gametime>
  time_moving = 0;
    1a24:	8201a423          	sw	zero,-2008(gp) # 1000059c <time_moving>
  move_ready = false;
    1a28:	82018223          	sb	zero,-2012(gp) # 10000598 <move_ready>
  if (clock_remaining <= reserved)
    1a2c:	8ca70713          	addi	a4,a4,-1846 # 8ca <start_alpha_beta_with_history+0x96>
    1a30:	0aa75263          	bge	a4,a0,1ad4 <start_turn_clock+0xf2>
    return 0;

  const uint32_t usable_time = clock_remaining - reserved;
  const uint32_t moves_left = num_moves < 41 ? (uint32_t)(61 - num_moves) : 20u;
    1a34:	82c1a703          	lw	a4,-2004(gp) # 100005a0 <num_moves>
  const uint32_t usable_time = clock_remaining - reserved;
    1a38:	f3650513          	addi	a0,a0,-202
  const uint32_t moves_left = num_moves < 41 ? (uint32_t)(61 - num_moves) : 20u;
    1a3c:	02800693          	li	a3,40
  const uint32_t usable_time = clock_remaining - reserved;
    1a40:	80050513          	addi	a0,a0,-2048
  const uint32_t moves_left = num_moves < 41 ? (uint32_t)(61 - num_moves) : 20u;
    1a44:	47d1                	li	a5,20
    1a46:	00e6c563          	blt	a3,a4,1a50 <start_turn_clock+0x6e>
    1a4a:	03d00793          	li	a5,61
    1a4e:	8f99                	sub	a5,a5,a4
  const uint32_t hard_ms = 3u * (usable_time / moves_left);
    1a50:	02f55533          	divu	a0,a0,a5
  return hard_ms < MAX_THINK_TIME ? hard_ms : MAX_THINK_TIME;
    1a54:	673d                	lui	a4,0xf
    1a56:	a6070713          	addi	a4,a4,-1440 # ea60 <_data_load_start+0x9148>
  const uint32_t hard_ms = 3u * (usable_time / moves_left);
    1a5a:	00151793          	slli	a5,a0,0x1
    1a5e:	97aa                	add	a5,a5,a0
  return hard_ms < MAX_THINK_TIME ? hard_ms : MAX_THINK_TIME;
    1a60:	00f77363          	bgeu	a4,a5,1a66 <start_turn_clock+0x84>
    1a64:	87ba                	mv	a5,a4
  turn_budget_ms = estimate_max_think_time();
    1a66:	82f1a023          	sw	a5,-2016(gp) # 10000594 <turn_budget_ms>
}
    1a6a:	8082                	ret
    gametime = 0;
    1a6c:	80000537          	lui	a0,0x80000
  move_to_play = (alpha_beta_result){0};
    1a70:	100067b7          	lui	a5,0x10006
    1a74:	ac878793          	addi	a5,a5,-1336 # 10005ac8 <turn>
    gametime = 0;
    1a78:	157d                	addi	a0,a0,-1 # 7fffffff <_stack_top+0x6ffeffff>
    1a7a:	82a1ac23          	sw	a0,-1992(gp) # 100005ac <gametime>
  move_to_play = (alpha_beta_result){0};
    1a7e:	0207aa23          	sw	zero,52(a5)
    1a82:	0207ac23          	sw	zero,56(a5)
    1a86:	0207ae23          	sw	zero,60(a5)
    1a8a:	0407a023          	sw	zero,64(a5)
    1a8e:	0407a223          	sw	zero,68(a5)
    1a92:	0407a423          	sw	zero,72(a5)
  last_update_gametime = now_ms;
    1a96:	82b1aa23          	sw	a1,-1996(gp) # 100005a8 <last_update_gametime>
  time_moving = 0;
    1a9a:	8201a423          	sw	zero,-2008(gp) # 1000059c <time_moving>
  move_ready = false;
    1a9e:	82018223          	sb	zero,-2012(gp) # 10000598 <move_ready>
  if (clock_remaining <= reserved)
    1aa2:	bf49                	j	1a34 <start_turn_clock+0x52>
  move_to_play = (alpha_beta_result){0};
    1aa4:	100067b7          	lui	a5,0x10006
    1aa8:	ac878793          	addi	a5,a5,-1336 # 10005ac8 <turn>
    1aac:	0207aa23          	sw	zero,52(a5)
    1ab0:	0207ac23          	sw	zero,56(a5)
    1ab4:	0207ae23          	sw	zero,60(a5)
    1ab8:	0407a023          	sw	zero,64(a5)
    1abc:	0407a223          	sw	zero,68(a5)
    1ac0:	0407a423          	sw	zero,72(a5)
    gametime = 0;
    1ac4:	8201ac23          	sw	zero,-1992(gp) # 100005ac <gametime>
  last_update_gametime = now_ms;
    1ac8:	82b1aa23          	sw	a1,-1996(gp) # 100005a8 <last_update_gametime>
  time_moving = 0;
    1acc:	8201a423          	sw	zero,-2008(gp) # 1000059c <time_moving>
  move_ready = false;
    1ad0:	82018223          	sb	zero,-2012(gp) # 10000598 <move_ready>
    return 0;
    1ad4:	4781                	li	a5,0
  turn_budget_ms = estimate_max_think_time();
    1ad6:	82f1a023          	sw	a5,-2016(gp) # 10000594 <turn_budget_ms>
}
    1ada:	8082                	ret

00001adc <log_result.isra.0>:
static void log_result(alpha_beta_result result) {
    1adc:	1101                	addi	sp,sp,-32
    1ade:	cc22                	sw	s0,24(sp)
    1ae0:	c64e                	sw	s3,12(sp)
  while (*text)
    1ae2:	6415                	lui	s0,0x5
    1ae4:	6995                	lui	s3,0x5
static void log_result(alpha_beta_result result) {
    1ae6:	ca26                	sw	s1,20(sp)
    1ae8:	c84a                	sw	s2,16(sp)
    1aea:	c452                	sw	s4,8(sp)
    1aec:	c256                	sw	s5,4(sp)
    1aee:	c05a                	sw	s6,0(sp)
    1af0:	ce06                	sw	ra,28(sp)
    1af2:	8a2a                	mv	s4,a0
    1af4:	8aae                	mv	s5,a1
    1af6:	8932                	mv	s2,a2
    1af8:	8b36                	mv	s6,a3
  while (*text)
    1afa:	5d040413          	addi	s0,s0,1488 # 55d0 <king.2+0x14>
    1afe:	5d798993          	addi	s3,s3,1495 # 55d7 <king.2+0x1b>
    1b02:	02000493          	li	s1,32
  uart_putc((char)0xAAu);
    1b06:	0aa00513          	li	a0,170
    1b0a:	53f010ef          	jal	3848 <uart_putc>
  uart_putc(byte);
    1b0e:	8526                	mv	a0,s1
    log_byte(*text++);
    1b10:	0405                	addi	s0,s0,1
  uart_putc(byte);
    1b12:	537010ef          	jal	3848 <uart_putc>
  while (*text)
    1b16:	00044483          	lbu	s1,0(s0)
    1b1a:	ff3416e3          	bne	s0,s3,1b06 <log_result.isra.0+0x2a>
  log_uint((uint32_t)result.depth);
    1b1e:	854a                	mv	a0,s2
    1b20:	6415                	lui	s0,0x5
    1b22:	6995                	lui	s3,0x5
    1b24:	3b75                	jal	18e0 <log_uint>
    1b26:	5d840413          	addi	s0,s0,1496 # 55d8 <king.2+0x1c>
    1b2a:	5de98993          	addi	s3,s3,1502 # 55de <king.2+0x22>
  while (*text)
    1b2e:	02000493          	li	s1,32
  uart_putc((char)0xAAu);
    1b32:	0aa00513          	li	a0,170
    1b36:	513010ef          	jal	3848 <uart_putc>
  uart_putc(byte);
    1b3a:	8526                	mv	a0,s1
    log_byte(*text++);
    1b3c:	0405                	addi	s0,s0,1
  uart_putc(byte);
    1b3e:	50b010ef          	jal	3848 <uart_putc>
  while (*text)
    1b42:	00044483          	lbu	s1,0(s0)
    1b46:	ff3416e3          	bne	s0,s3,1b32 <log_result.isra.0+0x56>
  if (result.has_move)
    1b4a:	060b0063          	beqz	s6,1baa <log_result.isra.0+0xce>
    log_move(result.move);
    1b4e:	00aa4703          	lbu	a4,10(s4)
    1b52:	009a0683          	lb	a3,9(s4)
    1b56:	008a0603          	lb	a2,8(s4)
    1b5a:	004a2583          	lw	a1,4(s4)
    1b5e:	000a2503          	lw	a0,0(s4)
    1b62:	33c5                	jal	1942 <log_move.isra.0>
  while (*text)
    1b64:	6415                	lui	s0,0x5
    1b66:	6995                	lui	s3,0x5
    1b68:	5e840413          	addi	s0,s0,1512 # 55e8 <king.2+0x2c>
    1b6c:	5f298993          	addi	s3,s3,1522 # 55f2 <king.2+0x36>
    1b70:	02000493          	li	s1,32
  uart_putc((char)0xAAu);
    1b74:	0aa00513          	li	a0,170
    1b78:	4d1010ef          	jal	3848 <uart_putc>
  uart_putc(byte);
    1b7c:	8526                	mv	a0,s1
    log_byte(*text++);
    1b7e:	0405                	addi	s0,s0,1
  uart_putc(byte);
    1b80:	4c9010ef          	jal	3848 <uart_putc>
  while (*text)
    1b84:	00044483          	lbu	s1,0(s0)
    1b88:	ff3416e3          	bne	s0,s3,1b74 <log_result.isra.0+0x98>
  if (result.depth == 0) {
    1b8c:	04090f63          	beqz	s2,1bea <log_result.isra.0+0x10e>
    log_uint((uint32_t)result.score);
    1b90:	8556                	mv	a0,s5
  } else if (result.score < 0) {
    1b92:	040ac163          	bltz	s5,1bd4 <log_result.isra.0+0xf8>
}
    1b96:	4462                	lw	s0,24(sp)
    1b98:	40f2                	lw	ra,28(sp)
    1b9a:	44d2                	lw	s1,20(sp)
    1b9c:	4942                	lw	s2,16(sp)
    1b9e:	49b2                	lw	s3,12(sp)
    1ba0:	4a22                	lw	s4,8(sp)
    1ba2:	4a92                	lw	s5,4(sp)
    1ba4:	4b02                	lw	s6,0(sp)
    1ba6:	6105                	addi	sp,sp,32
    log_uint((uint32_t)result.score);
    1ba8:	bb25                	j	18e0 <log_uint>
  if (result.has_move)
    1baa:	6415                	lui	s0,0x5
    1bac:	6995                	lui	s3,0x5
    1bae:	5e040413          	addi	s0,s0,1504 # 55e0 <king.2+0x24>
    1bb2:	5e498993          	addi	s3,s3,1508 # 55e4 <king.2+0x28>
  while (*text)
    1bb6:	06e00493          	li	s1,110
  uart_putc((char)0xAAu);
    1bba:	0aa00513          	li	a0,170
    1bbe:	48b010ef          	jal	3848 <uart_putc>
  uart_putc(byte);
    1bc2:	8526                	mv	a0,s1
    log_byte(*text++);
    1bc4:	0405                	addi	s0,s0,1
  uart_putc(byte);
    1bc6:	483010ef          	jal	3848 <uart_putc>
  while (*text)
    1bca:	00044483          	lbu	s1,0(s0)
    1bce:	ff3416e3          	bne	s0,s3,1bba <log_result.isra.0+0xde>
    1bd2:	bf49                	j	1b64 <log_result.isra.0+0x88>
  uart_putc((char)0xAAu);
    1bd4:	0aa00513          	li	a0,170
    1bd8:	471010ef          	jal	3848 <uart_putc>
  uart_putc(byte);
    1bdc:	02d00513          	li	a0,45
    1be0:	469010ef          	jal	3848 <uart_putc>
    log_uint(0u - (uint32_t)result.score);
    1be4:	41500533          	neg	a0,s5
    1be8:	b77d                	j	1b96 <log_result.isra.0+0xba>
  if (result.depth == 0) {
    1bea:	6415                	lui	s0,0x5
    1bec:	6915                	lui	s2,0x5
    1bee:	5f440413          	addi	s0,s0,1524 # 55f4 <king.2+0x38>
    1bf2:	5f790913          	addi	s2,s2,1527 # 55f7 <king.2+0x3b>
  while (*text)
    1bf6:	06e00493          	li	s1,110
  uart_putc((char)0xAAu);
    1bfa:	0aa00513          	li	a0,170
    1bfe:	44b010ef          	jal	3848 <uart_putc>
  uart_putc(byte);
    1c02:	8526                	mv	a0,s1
    log_byte(*text++);
    1c04:	0405                	addi	s0,s0,1
  uart_putc(byte);
    1c06:	443010ef          	jal	3848 <uart_putc>
  while (*text)
    1c0a:	00044483          	lbu	s1,0(s0)
    1c0e:	ff2416e3          	bne	s0,s2,1bfa <log_result.isra.0+0x11e>
}
    1c12:	40f2                	lw	ra,28(sp)
    1c14:	4462                	lw	s0,24(sp)
    1c16:	44d2                	lw	s1,20(sp)
    1c18:	4942                	lw	s2,16(sp)
    1c1a:	49b2                	lw	s3,12(sp)
    1c1c:	4a22                	lw	s4,8(sp)
    1c1e:	4a92                	lw	s5,4(sp)
    1c20:	4b02                	lw	s6,0(sp)
    1c22:	6105                	addi	sp,sp,32
    1c24:	8082                	ret

00001c26 <advance_reply_search>:
static uint32_t advance_reply_search(uint32_t now_ms) {
    1c26:	7119                	addi	sp,sp,-128
    1c28:	dca2                	sw	s0,120(sp)
  if (turn.iteration_pending) {
    1c2a:	10006437          	lui	s0,0x10006
    1c2e:	ac840413          	addi	s0,s0,-1336 # 10005ac8 <turn>
    1c32:	03044783          	lbu	a5,48(s0)
static uint32_t advance_reply_search(uint32_t now_ms) {
    1c36:	de86                	sw	ra,124(sp)
  if (turn.iteration_pending) {
    1c38:	c781                	beqz	a5,1c40 <advance_reply_search+0x1a>
    turn.iteration_started_ms = now_ms;
    1c3a:	cc48                	sw	a0,28(s0)
    turn.iteration_pending = false;
    1c3c:	02040823          	sb	zero,48(s0)
  turn.status = run_next_step();
    1c40:	ce1fe0ef          	jal	920 <run_next_step>
    1c44:	cc08                	sw	a0,24(s0)
static uint32_t clock_ms(void) { return (uint32_t)TIMER_TO_MS(read_time()); }
    1c46:	6bc010ef          	jal	3302 <read_time>
    1c4a:	6661                	lui	a2,0x18
    1c4c:	6a060613          	addi	a2,a2,1696 # 186a0 <_data_load_start+0x12d88>
    1c50:	4681                	li	a3,0
    1c52:	599010ef          	jal	39ea <__udivdi3>
  if ((!my_move || now_ms - last_update_gametime <= turn_budget_ms) &&
    1c56:	83c1c703          	lbu	a4,-1988(gp) # 100005b0 <my_move>
static uint32_t clock_ms(void) { return (uint32_t)TIMER_TO_MS(read_time()); }
    1c5a:	87aa                	mv	a5,a0
  if ((!my_move || now_ms - last_update_gametime <= turn_budget_ms) &&
    1c5c:	cb09                	beqz	a4,1c6e <advance_reply_search+0x48>
    1c5e:	8341a703          	lw	a4,-1996(gp) # 100005a8 <last_update_gametime>
    1c62:	8201a683          	lw	a3,-2016(gp) # 10000594 <turn_budget_ms>
    1c66:	40e50733          	sub	a4,a0,a4
    1c6a:	00e6ef63          	bltu	a3,a4,1c88 <advance_reply_search+0x62>
      get_alpha_beta_result(&result) && result.depth > turn.best.depth) {
    1c6e:	1808                	addi	a0,sp,48
    1c70:	c63e                	sw	a5,12(sp)
    1c72:	c75fe0ef          	jal	8e6 <get_alpha_beta_result>
  if ((!my_move || now_ms - last_update_gametime <= turn_budget_ms) &&
    1c76:	47b2                	lw	a5,12(sp)
    1c78:	c901                	beqz	a0,1c88 <advance_reply_search+0x62>
      get_alpha_beta_result(&result) && result.depth > turn.best.depth) {
    1c7a:	4686                	lw	a3,64(sp)
    1c7c:	4818                	lw	a4,16(s0)
    1c7e:	d6ce                	sw	s3,108(sp)
    1c80:	89b6                	mv	s3,a3
    1c82:	00d74863          	blt	a4,a3,1c92 <advance_reply_search+0x6c>
    1c86:	59b6                	lw	s3,108(sp)
}
    1c88:	50f6                	lw	ra,124(sp)
    1c8a:	5466                	lw	s0,120(sp)
    1c8c:	853e                	mv	a0,a5
    1c8e:	6109                	addi	sp,sp,128
    1c90:	8082                	ret
    1c92:	4516                	lw	a0,68(sp)
    1c94:	58f2                	lw	a7,60(sp)
    1c96:	56c2                	lw	a3,48(sp)
    1c98:	5752                	lw	a4,52(sp)
    1c9a:	5862                	lw	a6,56(sp)
    1c9c:	ceaa                	sw	a0,92(sp)
  const bool stable = turn.best.has_move && result.has_move &&
    1c9e:	01444583          	lbu	a1,20(s0)
    1ca2:	04414503          	lbu	a0,68(sp)
    1ca6:	d4d2                	sw	s4,104(sp)
    1ca8:	d0da                	sw	s6,96(sp)
    record_iteration(result, now_ms);
    1caa:	daa6                	sw	s1,116(sp)
    1cac:	d8ca                	sw	s2,112(sp)
    1cae:	d2d6                	sw	s5,100(sp)
    1cb0:	ccce                	sw	s3,88(sp)
    1cb2:	c4b6                	sw	a3,72(sp)
    1cb4:	c6ba                	sw	a4,76(sp)
    1cb6:	c8c2                	sw	a6,80(sp)
    1cb8:	cac6                	sw	a7,84(sp)
    1cba:	8b46                	mv	s6,a7
  const bool stable = turn.best.has_move && result.has_move &&
    1cbc:	8a2a                	mv	s4,a0
    1cbe:	c199                	beqz	a1,1cc4 <advance_reply_search+0x9e>
    1cc0:	0e051f63          	bnez	a0,1dbe <advance_reply_search+0x198>
  turn.stable_depths = stable ? turn.stable_depths + 1u : 1u;
    1cc4:	4705                	li	a4,1
  turn.iteration_ms[0] = now_ms - turn.iteration_started_ms;
    1cc6:	4c54                	lw	a3,28(s0)
  turn.iteration_ms[1] = turn.iteration_ms[0];
    1cc8:	02042e83          	lw	t4,32(s0)
  turn.iteration_ms[2] = turn.iteration_ms[1];
    1ccc:	02442e03          	lw	t3,36(s0)
  turn.iteration_ms[0] = now_ms - turn.iteration_started_ms;
    1cd0:	8f95                	sub	a5,a5,a3
  turn.best = result;
    1cd2:	4326                	lw	t1,72(sp)
    1cd4:	48b6                	lw	a7,76(sp)
    1cd6:	4846                	lw	a6,80(sp)
    1cd8:	4556                	lw	a0,84(sp)
    1cda:	45e6                	lw	a1,88(sp)
    1cdc:	46f6                	lw	a3,92(sp)
  turn.stable_depths = stable ? turn.stable_depths + 1u : 1u;
    1cde:	d458                	sw	a4,44(s0)
  log_iteration(my_move ? "own" : "ponder", turn.iteration_ms[0], result);
    1ce0:	83c1c703          	lbu	a4,-1988(gp) # 100005b0 <my_move>
  turn.iteration_ms[0] = now_ms - turn.iteration_started_ms;
    1ce4:	8abe                	mv	s5,a5
    1ce6:	d01c                	sw	a5,32(s0)
  turn.iteration_pending = true;
    1ce8:	4785                	li	a5,1
  turn.iteration_ms[1] = turn.iteration_ms[0];
    1cea:	03d42223          	sw	t4,36(s0)
  turn.iteration_ms[2] = turn.iteration_ms[1];
    1cee:	03c42423          	sw	t3,40(s0)
  turn.best = result;
    1cf2:	00642023          	sw	t1,0(s0)
    1cf6:	01142223          	sw	a7,4(s0)
    1cfa:	01042423          	sw	a6,8(s0)
    1cfe:	c448                	sw	a0,12(s0)
    1d00:	c80c                	sw	a1,16(s0)
    1d02:	c854                	sw	a3,20(s0)
  turn.iteration_pending = true;
    1d04:	02f40823          	sb	a5,48(s0)
  log_iteration(my_move ? "own" : "ponder", turn.iteration_ms[0], result);
    1d08:	c74d                	beqz	a4,1db2 <advance_reply_search+0x18c>
    1d0a:	6415                	lui	s0,0x5
    1d0c:	60040413          	addi	s0,s0,1536 # 5600 <king.2+0x44>
    1d10:	06f00793          	li	a5,111
    1d14:	4626                	lw	a2,72(sp)
    1d16:	46b6                	lw	a3,76(sp)
    1d18:	4746                	lw	a4,80(sp)
    1d1a:	d232                	sw	a2,36(sp)
    1d1c:	d436                	sw	a3,40(sp)
    1d1e:	d63a                	sw	a4,44(sp)
  uart_putc((char)0xAAu);
    1d20:	0aa00513          	li	a0,170
    1d24:	c63e                	sw	a5,12(sp)
    1d26:	323010ef          	jal	3848 <uart_putc>
  uart_putc(byte);
    1d2a:	4532                	lw	a0,12(sp)
    log_byte(*text++);
    1d2c:	0405                	addi	s0,s0,1
  uart_putc(byte);
    1d2e:	31b010ef          	jal	3848 <uart_putc>
  while (*text)
    1d32:	00044783          	lbu	a5,0(s0)
    1d36:	f7ed                	bnez	a5,1d20 <advance_reply_search+0xfa>
    1d38:	6415                	lui	s0,0x5
    1d3a:	6795                	lui	a5,0x5
    1d3c:	60440413          	addi	s0,s0,1540 # 5604 <king.2+0x48>
    1d40:	61278913          	addi	s2,a5,1554 # 5612 <king.2+0x56>
    1d44:	02000493          	li	s1,32
  uart_putc((char)0xAAu);
    1d48:	0aa00513          	li	a0,170
    1d4c:	2fd010ef          	jal	3848 <uart_putc>
  uart_putc(byte);
    1d50:	8526                	mv	a0,s1
    log_byte(*text++);
    1d52:	0405                	addi	s0,s0,1
  uart_putc(byte);
    1d54:	2f5010ef          	jal	3848 <uart_putc>
  while (*text)
    1d58:	00044783          	lbu	a5,0(s0)
    1d5c:	84be                	mv	s1,a5
    1d5e:	ff2415e3          	bne	s0,s2,1d48 <advance_reply_search+0x122>
  log_uint(elapsed_ms);
    1d62:	8556                	mv	a0,s5
    1d64:	3eb5                	jal	18e0 <log_uint>
  log_result(result);
    1d66:	57b2                	lw	a5,44(sp)
    1d68:	5812                	lw	a6,36(sp)
    1d6a:	5722                	lw	a4,40(sp)
    1d6c:	86d2                	mv	a3,s4
    1d6e:	864e                	mv	a2,s3
    1d70:	85da                	mv	a1,s6
    1d72:	0808                	addi	a0,sp,16
    1d74:	cc3e                	sw	a5,24(sp)
    1d76:	c842                	sw	a6,16(sp)
    1d78:	ca3a                	sw	a4,20(sp)
    1d7a:	338d                	jal	1adc <log_result.isra.0>
  uart_putc((char)0xAAu);
    1d7c:	0aa00513          	li	a0,170
    1d80:	2c9010ef          	jal	3848 <uart_putc>
  uart_putc(byte);
    1d84:	4529                	li	a0,10
    1d86:	2c3010ef          	jal	3848 <uart_putc>
static uint32_t clock_ms(void) { return (uint32_t)TIMER_TO_MS(read_time()); }
    1d8a:	578010ef          	jal	3302 <read_time>
    1d8e:	6661                	lui	a2,0x18
    1d90:	6a060613          	addi	a2,a2,1696 # 186a0 <_data_load_start+0x12d88>
    1d94:	4681                	li	a3,0
    1d96:	455010ef          	jal	39ea <__udivdi3>
}
    1d9a:	50f6                	lw	ra,124(sp)
    1d9c:	5466                	lw	s0,120(sp)
static uint32_t clock_ms(void) { return (uint32_t)TIMER_TO_MS(read_time()); }
    1d9e:	87aa                	mv	a5,a0
    1da0:	54d6                	lw	s1,116(sp)
    1da2:	5946                	lw	s2,112(sp)
    1da4:	59b6                	lw	s3,108(sp)
    1da6:	5a26                	lw	s4,104(sp)
    1da8:	5a96                	lw	s5,100(sp)
    1daa:	5b06                	lw	s6,96(sp)
}
    1dac:	853e                	mv	a0,a5
    1dae:	6109                	addi	sp,sp,128
    1db0:	8082                	ret
  log_iteration(my_move ? "own" : "ponder", turn.iteration_ms[0], result);
    1db2:	6415                	lui	s0,0x5
    1db4:	5f840413          	addi	s0,s0,1528 # 55f8 <king.2+0x3c>
    1db8:	07000793          	li	a5,112
    1dbc:	bfa1                	j	1d14 <advance_reply_search+0xee>
  return a.from_rank == b.from_rank && a.from_file == b.from_file &&
    1dbe:	00442883          	lw	a7,4(s0)
    1dc2:	00042803          	lw	a6,0(s0)
  return a.rank == b.rank && a.file == b.file && a.promotion == b.promotion;
    1dc6:	00840503          	lb	a0,8(s0)
    1dca:	03810e03          	lb	t3,56(sp)
    1dce:	00940583          	lb	a1,9(s0)
    1dd2:	03910303          	lb	t1,57(sp)
  return a.from_rank == b.from_rank && a.from_file == b.from_file &&
    1dd6:	40d80833          	sub	a6,a6,a3
    1dda:	41170733          	sub	a4,a4,a7
  return a.rank == b.rank && a.file == b.file && a.promotion == b.promotion;
    1dde:	00a44683          	lbu	a3,10(s0)
    1de2:	03a14883          	lbu	a7,58(sp)
  return a.from_rank == b.from_rank && a.from_file == b.from_file &&
    1de6:	00183813          	seqz	a6,a6
    1dea:	00173713          	seqz	a4,a4
  return a.rank == b.rank && a.file == b.file && a.promotion == b.promotion;
    1dee:	41c50533          	sub	a0,a0,t3
  return a.from_rank == b.from_rank && a.from_file == b.from_file &&
    1df2:	00e87733          	and	a4,a6,a4
  return a.rank == b.rank && a.file == b.file && a.promotion == b.promotion;
    1df6:	00153513          	seqz	a0,a0
    1dfa:	406585b3          	sub	a1,a1,t1
    1dfe:	8d79                	and	a0,a0,a4
    1e00:	0015b593          	seqz	a1,a1
    1e04:	41168733          	sub	a4,a3,a7
    1e08:	00173713          	seqz	a4,a4
    1e0c:	00a5f6b3          	and	a3,a1,a0
    1e10:	8f75                	and	a4,a4,a3
    1e12:	ea0709e3          	beqz	a4,1cc4 <advance_reply_search+0x9e>
  turn.stable_depths = stable ? turn.stable_depths + 1u : 1u;
    1e16:	5458                	lw	a4,44(s0)
    1e18:	0705                	addi	a4,a4,1
    1e1a:	b575                	j	1cc6 <advance_reply_search+0xa0>

00001e1c <finish_turn>:
static void finish_turn(search_stop_reason reason) {
    1e1c:	7115                	addi	sp,sp,-224
    1e1e:	c5d2                	sw	s4,200(sp)
    1e20:	cf86                	sw	ra,220(sp)
    1e22:	10006a37          	lui	s4,0x10006
    1e26:	cda2                	sw	s0,216(sp)
    1e28:	cba6                	sw	s1,212(sp)
    1e2a:	c9ca                	sw	s2,208(sp)
    1e2c:	c7ce                	sw	s3,204(sp)
    1e2e:	c3d6                	sw	s5,196(sp)
    1e30:	df5e                	sw	s7,188(sp)
    1e32:	d76e                	sw	s11,172(sp)
    1e34:	ce2a                	sw	a0,28(sp)
      reason == STOP_DEPTH_FORECAST ? log_next_depth_ms() : 0u;
    1e36:	478d                	li	a5,3
    1e38:	ac8a0a13          	addi	s4,s4,-1336 # 10005ac8 <turn>
    1e3c:	1af50563          	beq	a0,a5,1fe6 <finish_turn+0x1ca>
  const uint32_t forecast_ms =
    1e40:	d602                	sw	zero,44(sp)
  alpha_beta_result result = turn.best;
    1e42:	008a2783          	lw	a5,8(s4)
    1e46:	00ca2703          	lw	a4,12(s4)
    1e4a:	010a2403          	lw	s0,16(s4)
    1e4e:	d6be                	sw	a5,108(sp)
    1e50:	014a2783          	lw	a5,20(s4)
    1e54:	014a4903          	lbu	s2,20(s4)
    1e58:	004a2d83          	lw	s11,4(s4)
    1e5c:	dcbe                	sw	a5,120(sp)
    1e5e:	000a2783          	lw	a5,0(s4)
    1e62:	d03a                	sw	a4,32(sp)
    1e64:	d222                	sw	s0,36(sp)
    1e66:	c63e                	sw	a5,12(sp)
    1e68:	008a0783          	lb	a5,8(s4)
    1e6c:	d8ba                	sw	a4,112(sp)
    1e6e:	daa2                	sw	s0,116(sp)
    1e70:	ca3e                	sw	a5,20(sp)
    1e72:	009a0783          	lb	a5,9(s4)
  if (result.has_move &&
    1e76:	8bca                	mv	s7,s2
  alpha_beta_result result = turn.best;
    1e78:	cc3e                	sw	a5,24(sp)
    1e7a:	00aa4783          	lbu	a5,10(s4)
    1e7e:	c83e                	sw	a5,16(sp)
  cancel_alpha_beta();
    1e80:	8cffe0ef          	jal	74e <cancel_alpha_beta>
  turn = (turn_search){0};
    1e84:	000a2023          	sw	zero,0(s4)
    1e88:	000a2223          	sw	zero,4(s4)
    1e8c:	000a2423          	sw	zero,8(s4)
    1e90:	000a2623          	sw	zero,12(s4)
    1e94:	000a2823          	sw	zero,16(s4)
    1e98:	000a2a23          	sw	zero,20(s4)
    1e9c:	000a2c23          	sw	zero,24(s4)
    1ea0:	000a2e23          	sw	zero,28(s4)
    1ea4:	020a2023          	sw	zero,32(s4)
    1ea8:	020a2223          	sw	zero,36(s4)
    1eac:	020a2423          	sw	zero,40(s4)
    1eb0:	020a2623          	sw	zero,44(s4)
    1eb4:	020a2823          	sw	zero,48(s4)
  if (result.depth == 0)
    1eb8:	1c040263          	beqz	s0,207c <_stack_size+0x7c>
  const alpha_beta_move move = result.move;
    1ebc:	47d2                	lw	a5,20(sp)
    1ebe:	46b2                	lw	a3,12(sp)
    1ec0:	d4ee                	sw	s11,104(sp)
    1ec2:	06f10623          	sb	a5,108(sp)
    1ec6:	47e2                	lw	a5,24(sp)
    1ec8:	d2b6                	sw	a3,100(sp)
    1eca:	c6b6                	sw	a3,76(sp)
    1ecc:	06f106a3          	sb	a5,109(sp)
    1ed0:	47c2                	lw	a5,16(sp)
    1ed2:	c8ee                	sw	s11,80(sp)
    1ed4:	06f10723          	sb	a5,110(sp)
    1ed8:	5736                	lw	a4,108(sp)
  my_move = false;
    1eda:	82018e23          	sb	zero,-1988(gp) # 100005b0 <my_move>
  const alpha_beta_move move = result.move;
    1ede:	caba                	sw	a4,84(sp)
  if (result.has_move &&
    1ee0:	360b9a63          	bnez	s7,2254 <_stack_size+0x254>
  log_text(result.has_move ? "play reason=" : "stop reason=");
    1ee4:	6415                	lui	s0,0x5
    game_started = false;
    1ee6:	82018823          	sb	zero,-2000(gp) # 100005a4 <game_started>
  log_text(result.has_move ? "play reason=" : "stop reason=");
    1eea:	61440413          	addi	s0,s0,1556 # 5614 <king.2+0x58>
    game_started = false;
    1eee:	07300913          	li	s2,115
    1ef2:	4481                	li	s1,0
    1ef4:	03010a93          	addi	s5,sp,48
    1ef8:	5696                	lw	a3,100(sp)
    1efa:	5726                	lw	a4,104(sp)
    1efc:	57b6                	lw	a5,108(sp)
    1efe:	ccb6                	sw	a3,88(sp)
    1f00:	ceba                	sw	a4,92(sp)
    1f02:	d0be                	sw	a5,96(sp)
  uart_putc((char)0xAAu);
    1f04:	0aa00513          	li	a0,170
    1f08:	141010ef          	jal	3848 <uart_putc>
  uart_putc(byte);
    1f0c:	854a                	mv	a0,s2
    log_byte(*text++);
    1f0e:	0405                	addi	s0,s0,1
  uart_putc(byte);
    1f10:	139010ef          	jal	3848 <uart_putc>
  while (*text)
    1f14:	00044903          	lbu	s2,0(s0)
    1f18:	fe0916e3          	bnez	s2,1f04 <finish_turn+0xe8>
  log_text(reasons[reason]);
    1f1c:	4772                	lw	a4,28(sp)
    1f1e:	6795                	lui	a5,0x5
    1f20:	7a878793          	addi	a5,a5,1960 # 57a8 <reasons.0>
    1f24:	070a                	slli	a4,a4,0x2
    1f26:	97ba                	add	a5,a5,a4
    1f28:	0007a903          	lw	s2,0(a5)
  while (*text)
    1f2c:	00094403          	lbu	s0,0(s2)
    1f30:	cc01                	beqz	s0,1f48 <finish_turn+0x12c>
  uart_putc((char)0xAAu);
    1f32:	0aa00513          	li	a0,170
    1f36:	113010ef          	jal	3848 <uart_putc>
  uart_putc(byte);
    1f3a:	8522                	mv	a0,s0
    log_byte(*text++);
    1f3c:	0905                	addi	s2,s2,1
  uart_putc(byte);
    1f3e:	10b010ef          	jal	3848 <uart_putc>
  while (*text)
    1f42:	00094403          	lbu	s0,0(s2)
    1f46:	f475                	bnez	s0,1f32 <finish_turn+0x116>
    1f48:	6415                	lui	s0,0x5
    1f4a:	6995                	lui	s3,0x5
    1f4c:	63440413          	addi	s0,s0,1588 # 5634 <king.2+0x78>
    1f50:	64098993          	addi	s3,s3,1600 # 5640 <king.2+0x84>
    1f54:	02000913          	li	s2,32
  uart_putc((char)0xAAu);
    1f58:	0aa00513          	li	a0,170
    1f5c:	0ed010ef          	jal	3848 <uart_putc>
  uart_putc(byte);
    1f60:	854a                	mv	a0,s2
    log_byte(*text++);
    1f62:	0405                	addi	s0,s0,1
  uart_putc(byte);
    1f64:	0e5010ef          	jal	3848 <uart_putc>
  while (*text)
    1f68:	00044903          	lbu	s2,0(s0)
    1f6c:	ff3416e3          	bne	s0,s3,1f58 <finish_turn+0x13c>
  log_uint(time_moving);
    1f70:	8281a503          	lw	a0,-2008(gp) # 1000059c <time_moving>
    1f74:	6415                	lui	s0,0x5
    1f76:	6995                	lui	s3,0x5
    1f78:	32a5                	jal	18e0 <log_uint>
    1f7a:	64440413          	addi	s0,s0,1604 # 5644 <king.2+0x88>
    1f7e:	64f98993          	addi	s3,s3,1615 # 564f <king.2+0x93>
  while (*text)
    1f82:	02000913          	li	s2,32
  uart_putc((char)0xAAu);
    1f86:	0aa00513          	li	a0,170
    1f8a:	0bf010ef          	jal	3848 <uart_putc>
  uart_putc(byte);
    1f8e:	854a                	mv	a0,s2
    log_byte(*text++);
    1f90:	0405                	addi	s0,s0,1
  uart_putc(byte);
    1f92:	0b7010ef          	jal	3848 <uart_putc>
  while (*text)
    1f96:	00044903          	lbu	s2,0(s0)
    1f9a:	ff3416e3          	bne	s0,s3,1f86 <finish_turn+0x16a>
  log_uint(turn_budget_ms);
    1f9e:	8201a503          	lw	a0,-2016(gp) # 10000594 <turn_budget_ms>
    1fa2:	3a3d                	jal	18e0 <log_uint>
  if (reason == STOP_DEPTH_FORECAST) {
    1fa4:	4772                	lw	a4,28(sp)
    1fa6:	478d                	li	a5,3
    1fa8:	1ef70063          	beq	a4,a5,2188 <_stack_size+0x188>
  log_result(result);
    1fac:	4866                	lw	a6,88(sp)
    1fae:	4776                	lw	a4,92(sp)
    1fb0:	5786                	lw	a5,96(sp)
    1fb2:	5612                	lw	a2,36(sp)
    1fb4:	5582                	lw	a1,32(sp)
    1fb6:	86a6                	mv	a3,s1
    1fb8:	8556                	mv	a0,s5
    1fba:	d842                	sw	a6,48(sp)
    1fbc:	da3a                	sw	a4,52(sp)
    1fbe:	dc3e                	sw	a5,56(sp)
    1fc0:	3e31                	jal	1adc <log_result.isra.0>
  uart_putc((char)0xAAu);
    1fc2:	0aa00513          	li	a0,170
    1fc6:	083010ef          	jal	3848 <uart_putc>
  uart_putc(byte);
    1fca:	4529                	li	a0,10
    1fcc:	07d010ef          	jal	3848 <uart_putc>
}
    1fd0:	40fe                	lw	ra,220(sp)
    1fd2:	446e                	lw	s0,216(sp)
    1fd4:	44de                	lw	s1,212(sp)
    1fd6:	494e                	lw	s2,208(sp)
    1fd8:	49be                	lw	s3,204(sp)
    1fda:	4a2e                	lw	s4,200(sp)
    1fdc:	4a9e                	lw	s5,196(sp)
    1fde:	5bfa                	lw	s7,188(sp)
    1fe0:	5dba                	lw	s11,172(sp)
    1fe2:	612d                	addi	sp,sp,224
    1fe4:	8082                	ret
  const uint32_t older = turn.iteration_ms[2];
    1fe6:	028a2703          	lw	a4,40(s4)
  const uint64_t divisor = (uint64_t)older * 4u;
    1fea:	01e75913          	srli	s2,a4,0x1e
    1fee:	00271493          	slli	s1,a4,0x2
  if (divisor == 0)
    1ff2:	0124e7b3          	or	a5,s1,s2
    1ff6:	e40785e3          	beqz	a5,1e40 <finish_turn+0x24>
  const uint32_t growth = recent > older ? recent : older;
    1ffa:	020a2783          	lw	a5,32(s4)
    1ffe:	1ae7ed63          	bltu	a5,a4,21b8 <_stack_size+0x1b8>
  const uint64_t cost = (uint64_t)turn.iteration_ms[1] * growth;
    2002:	024a2703          	lw	a4,36(s4)
  const uint64_t whole = cost / divisor;
    2006:	8626                	mv	a2,s1
    2008:	86ca                	mv	a3,s2
  const uint64_t cost = (uint64_t)turn.iteration_ms[1] * growth;
    200a:	02e78ab3          	mul	s5,a5,a4
    200e:	02e7b433          	mulhu	s0,a5,a4
  const uint64_t whole = cost / divisor;
    2012:	8556                	mv	a0,s5
    2014:	85a2                	mv	a1,s0
    2016:	1d5010ef          	jal	39ea <__udivdi3>
    201a:	89aa                	mv	s3,a0
  if (whole >= UINT32_MAX / 5u)
    201c:	22059963          	bnez	a1,224e <_stack_size+0x24e>
    2020:	333337b7          	lui	a5,0x33333
    2024:	33278793          	addi	a5,a5,818 # 33333332 <_stack_top+0x23323332>
    2028:	22a7e363          	bltu	a5,a0,224e <_stack_size+0x24e>
                    ((cost % divisor) * 5u + divisor - 1u) / divisor);
    202c:	8626                	mv	a2,s1
    202e:	86ca                	mv	a3,s2
    2030:	8556                	mv	a0,s5
    2032:	85a2                	mv	a1,s0
    2034:	4bd010ef          	jal	3cf0 <__umoddi3>
    2038:	00251713          	slli	a4,a0,0x2
    203c:	01e55793          	srli	a5,a0,0x1e
    2040:	00259693          	slli	a3,a1,0x2
    2044:	96be                	add	a3,a3,a5
    2046:	00a707b3          	add	a5,a4,a0
    204a:	96ae                	add	a3,a3,a1
    204c:	fff48513          	addi	a0,s1,-1
    2050:	00e7b5b3          	sltu	a1,a5,a4
    2054:	0014b713          	seqz	a4,s1
    2058:	95b6                	add	a1,a1,a3
    205a:	40e90733          	sub	a4,s2,a4
    205e:	953e                	add	a0,a0,a5
    2060:	00f537b3          	sltu	a5,a0,a5
    2064:	95ba                	add	a1,a1,a4
    2066:	95be                	add	a1,a1,a5
    2068:	86ca                	mv	a3,s2
    206a:	8626                	mv	a2,s1
    206c:	17f010ef          	jal	39ea <__udivdi3>
  return (uint32_t)(whole * 5u +
    2070:	00299793          	slli	a5,s3,0x2
    2074:	97ce                	add	a5,a5,s3
    2076:	97aa                	add	a5,a5,a0
    2078:	d63e                	sw	a5,44(sp)
    207a:	b3e1                	j	1e42 <finish_turn+0x26>
    207c:	100069b7          	lui	s3,0x10006
            chess_history_occurrences(&played_positions,
    2080:	070a0793          	addi	a5,s4,112
    2084:	db66                	sw	s9,180(sp)
    2086:	c1da                	sw	s6,192(sp)
    2088:	dd62                	sw	s8,184(sp)
    208a:	d96a                	sw	s10,176(sp)
    208c:	b1498993          	addi	s3,s3,-1260 # 10005b14 <current_board>
  for (int square = 0; square < 64; ++square) {
    2090:	d402                	sw	zero,40(sp)
  bool has_fallback = false;
    2092:	4b81                	li	s7,0
            chess_history_occurrences(&played_positions,
    2094:	c43e                	sw	a5,8(sp)
                                            candidate, &next) ||
    2096:	4c85                	li	s9,1
    const int rank = square / 8;
    2098:	57a2                	lw	a5,40(sp)
    struct chess_move candidate = {(int8_t)rank, (int8_t)file, CHESS_EMPTY};
    209a:	4a81                	li	s5,0
    const int rank = square / 8;
    209c:	4037d413          	srai	s0,a5,0x3
    struct chess_move candidate = {(int8_t)rank, (int8_t)file, CHESS_EMPTY};
    20a0:	01841913          	slli	s2,s0,0x18
    const int file = square % 8;
    20a4:	0077f493          	andi	s1,a5,7
    struct chess_move candidate = {(int8_t)rank, (int8_t)file, CHESS_EMPTY};
    20a8:	41895913          	srai	s2,s2,0x18
    20ac:	8b26                	mv	s6,s1
      candidate = get_new_move(&current_board, rank, file, candidate.rank,
    20ae:	86ca                	mv	a3,s2
    20b0:	87d6                	mv	a5,s5
    20b2:	875a                	mv	a4,s6
    20b4:	8626                	mv	a2,s1
    20b6:	85a2                	mv	a1,s0
    20b8:	854e                	mv	a0,s3
    20ba:	ba9fe0ef          	jal	c62 <get_new_move>
    20be:	01851913          	slli	s2,a0,0x18
    20c2:	00855693          	srli	a3,a0,0x8
    20c6:	01055793          	srli	a5,a0,0x10
      if (chessboard_try_generated_move(&current_board, rank, file, candidate,
    20ca:	18f8                	addi	a4,sp,124
      candidate = get_new_move(&current_board, rank, file, candidate.rank,
    20cc:	04a10423          	sb	a0,72(sp)
    20d0:	41895913          	srai	s2,s2,0x18
    20d4:	04d104a3          	sb	a3,73(sp)
    20d8:	04f10523          	sb	a5,74(sp)
      if (chessboard_try_generated_move(&current_board, rank, file, candidate,
    20dc:	8626                	mv	a2,s1
    20de:	85a2                	mv	a1,s0
    20e0:	854e                	mv	a0,s3
    20e2:	8c3a                	mv	s8,a4
      if (candidate.rank < 0)
    20e4:	04094863          	bltz	s2,2134 <_stack_size+0x134>
      if (chessboard_try_generated_move(&current_board, rank, file, candidate,
    20e8:	46a6                	lw	a3,72(sp)
      candidate = get_new_move(&current_board, rank, file, candidate.rank,
    20ea:	04910b03          	lb	s6,73(sp)
    20ee:	0ff7fa93          	zext.b	s5,a5
      if (chessboard_try_generated_move(&current_board, rank, file, candidate,
    20f2:	8c2ff0ef          	jal	11b4 <chessboard_try_generated_move>
    20f6:	8d2a                	mv	s10,a0
        if (chessboard_move_is_irreversible(&current_board, rank, file,
    20f8:	8762                	mv	a4,s8
    20fa:	8626                	mv	a2,s1
    20fc:	85a2                	mv	a1,s0
    20fe:	854e                	mv	a0,s3
      if (chessboard_try_generated_move(&current_board, rank, file, candidate,
    2100:	fa0d07e3          	beqz	s10,20ae <_stack_size+0xae>
        if (!has_fallback) {
    2104:	000b9763          	bnez	s7,2112 <_stack_size+0x112>
          *move = legal;
    2108:	c856                	sw	s5,16(sp)
    210a:	cc5a                	sw	s6,24(sp)
    210c:	ca4a                	sw	s2,20(sp)
    210e:	8da6                	mv	s11,s1
    2110:	c622                	sw	s0,12(sp)
        if (chessboard_move_is_irreversible(&current_board, rank, file,
    2112:	46a6                	lw	a3,72(sp)
    2114:	c82ff0ef          	jal	1596 <chessboard_move_is_irreversible>
    2118:	872a                	mv	a4,a0
            chess_history_occurrences(&played_positions,
    211a:	18e8                	addi	a0,sp,124
        if (chessboard_move_is_irreversible(&current_board, rank, file,
    211c:	eb0d                	bnez	a4,214e <_stack_size+0x14e>
            chess_history_occurrences(&played_positions,
    211e:	dbcff0ef          	jal	16da <chessboard_repetition_key>
    2122:	862e                	mv	a2,a1
    2124:	85aa                	mv	a1,a0
    2126:	4522                	lw	a0,8(sp)
    2128:	dfefe0ef          	jal	726 <chess_history_occurrences>
                                            candidate, &next) ||
    212c:	02acf163          	bgeu	s9,a0,214e <_stack_size+0x14e>
    2130:	8bea                	mv	s7,s10
    do {
    2132:	bfb5                	j	20ae <_stack_size+0xae>
  for (int square = 0; square < 64; ++square) {
    2134:	57a2                	lw	a5,40(sp)
    2136:	04000713          	li	a4,64
    213a:	0785                	addi	a5,a5,1
    213c:	d43e                	sw	a5,40(sp)
    213e:	f4e79de3          	bne	a5,a4,2098 <_stack_size+0x98>
    result.has_move = find_fallback_move(&result.move);
    2142:	4b0e                	lw	s6,192(sp)
    2144:	5c6a                	lw	s8,184(sp)
    2146:	5cda                	lw	s9,180(sp)
    2148:	5d4a                	lw	s10,176(sp)
    214a:	895e                	mv	s2,s7
    214c:	bb85                	j	1ebc <finish_turn+0xa0>
  const alpha_beta_move move = result.move;
    214e:	07210623          	sb	s2,108(sp)
    2152:	076106a3          	sb	s6,109(sp)
    2156:	07510723          	sb	s5,110(sp)
    215a:	5736                	lw	a4,108(sp)
    215c:	4b0e                	lw	s6,192(sp)
    215e:	5cda                	lw	s9,180(sp)
    2160:	5d4a                	lw	s10,176(sp)
    2162:	d2a2                	sw	s0,100(sp)
    2164:	d4a6                	sw	s1,104(sp)
    2166:	c6a2                	sw	s0,76(sp)
    2168:	c8a6                	sw	s1,80(sp)
    216a:	caba                	sw	a4,84(sp)
  my_move = false;
    216c:	82018e23          	sb	zero,-1988(gp) # 100005b0 <my_move>
    result.has_move = find_fallback_move(&result.move);
    2170:	4905                	li	s2,1
      chessboard_try_generated_move(&current_board, move.from_rank,
    2172:	46d6                	lw	a3,84(sp)
    2174:	8626                	mv	a2,s1
    2176:	85a2                	mv	a1,s0
    2178:	8762                	mv	a4,s8
    217a:	854e                	mv	a0,s3
    217c:	838ff0ef          	jal	11b4 <chessboard_try_generated_move>
    2180:	84aa                	mv	s1,a0
  if (result.has_move &&
    2182:	ed0d                	bnez	a0,21bc <_stack_size+0x1bc>
    2184:	5c6a                	lw	s8,184(sp)
    2186:	bbb9                	j	1ee4 <finish_turn+0xc8>
  if (reason == STOP_DEPTH_FORECAST) {
    2188:	6415                	lui	s0,0x5
    218a:	6995                	lui	s3,0x5
    218c:	65040413          	addi	s0,s0,1616 # 5650 <king.2+0x94>
    2190:	66398993          	addi	s3,s3,1635 # 5663 <king.2+0xa7>
  while (*text)
    2194:	02000913          	li	s2,32
  uart_putc((char)0xAAu);
    2198:	0aa00513          	li	a0,170
    219c:	6ac010ef          	jal	3848 <uart_putc>
  uart_putc(byte);
    21a0:	854a                	mv	a0,s2
    log_byte(*text++);
    21a2:	0405                	addi	s0,s0,1
  uart_putc(byte);
    21a4:	6a4010ef          	jal	3848 <uart_putc>
  while (*text)
    21a8:	00044903          	lbu	s2,0(s0)
    21ac:	ff3416e3          	bne	s0,s3,2198 <_stack_size+0x198>
    log_uint(forecast_ms);
    21b0:	5532                	lw	a0,44(sp)
    21b2:	f2eff0ef          	jal	18e0 <log_uint>
    21b6:	bbdd                	j	1fac <finish_turn+0x190>
  const uint32_t growth = recent > older ? recent : older;
    21b8:	87ba                	mv	a5,a4
    21ba:	b5a1                	j	2002 <_stack_size+0x2>
    chess_history_record(&played_positions, &current_board, move, &next);
    21bc:	4536                	lw	a0,76(sp)
    21be:	4746                	lw	a4,80(sp)
    21c0:	47d6                	lw	a5,84(sp)
    21c2:	03010a93          	addi	s5,sp,48
    21c6:	86e2                	mv	a3,s8
    21c8:	85ce                	mv	a1,s3
    21ca:	8656                	mv	a2,s5
    21cc:	d82a                	sw	a0,48(sp)
    21ce:	070a0513          	addi	a0,s4,112
    21d2:	da3a                	sw	a4,52(sp)
    21d4:	dc3e                	sw	a5,56(sp)
    21d6:	cd2fe0ef          	jal	6a8 <chess_history_record>
    current_board = next;
    21da:	56f6                	lw	a3,124(sp)
    21dc:	478a                	lw	a5,128(sp)
    21de:	471a                	lw	a4,132(sp)
    21e0:	482a                	lw	a6,136(sp)
    21e2:	453a                	lw	a0,140(sp)
    21e4:	45ca                	lw	a1,144(sp)
    21e6:	465a                	lw	a2,148(sp)
    21e8:	04da2623          	sw	a3,76(s4)
    21ec:	46ea                	lw	a3,152(sp)
    move_to_play = result;
    21ee:	07210c23          	sb	s2,120(sp)
    current_board = next;
    21f2:	04fa2823          	sw	a5,80(s4)
    21f6:	04ea2a23          	sw	a4,84(s4)
    21fa:	09c15783          	lhu	a5,156(sp)
    move_to_play = result;
    21fe:	5716                	lw	a4,100(sp)
    current_board = next;
    2200:	050a2c23          	sw	a6,88(s4)
    2204:	04aa2e23          	sw	a0,92(s4)
    move_to_play = result;
    2208:	5826                	lw	a6,104(sp)
    220a:	5536                	lw	a0,108(sp)
    current_board = next;
    220c:	06ba2023          	sw	a1,96(s4)
    2210:	06ca2223          	sw	a2,100(s4)
    move_to_play = result;
    2214:	55c6                	lw	a1,112(sp)
    2216:	5656                	lw	a2,116(sp)
    current_board = next;
    2218:	06da2423          	sw	a3,104(s4)
    move_to_play = result;
    221c:	56e6                	lw	a3,120(sp)
    current_board = next;
    221e:	06fa1623          	sh	a5,108(s4)
    move_to_play = result;
    2222:	02ea2a23          	sw	a4,52(s4)
    move_ready = true;
    2226:	4705                	li	a4,1
  log_text(result.has_move ? "play reason=" : "stop reason=");
    2228:	6415                	lui	s0,0x5
    move_to_play = result;
    222a:	030a2c23          	sw	a6,56(s4)
    222e:	02aa2e23          	sw	a0,60(s4)
    2232:	04ba2023          	sw	a1,64(s4)
    2236:	04ca2223          	sw	a2,68(s4)
    223a:	04da2423          	sw	a3,72(s4)
    move_ready = true;
    223e:	82e18223          	sb	a4,-2012(gp) # 10000598 <move_ready>
  log_text(result.has_move ? "play reason=" : "stop reason=");
    2242:	62440413          	addi	s0,s0,1572 # 5624 <king.2+0x68>
    2246:	5c6a                	lw	s8,184(sp)
    move_ready = true;
    2248:	07000913          	li	s2,112
    224c:	b175                	j	1ef8 <finish_turn+0xdc>
    return UINT32_MAX;
    224e:	57fd                	li	a5,-1
    2250:	d63e                	sw	a5,44(sp)
    2252:	bec5                	j	1e42 <finish_turn+0x26>
    2254:	100069b7          	lui	s3,0x10006
    2258:	dd62                	sw	s8,184(sp)
  if (result.has_move &&
    225a:	84ee                	mv	s1,s11
    225c:	8436                	mv	s0,a3
    225e:	b1498993          	addi	s3,s3,-1260 # 10005b14 <current_board>
    2262:	07c10c13          	addi	s8,sp,124
    2266:	b731                	j	2172 <_stack_size+0x172>

00002268 <ponder.part.0>:
void ponder(void) {
    2268:	ab010113          	addi	sp,sp,-1360
    226c:	54912223          	sw	s1,1348(sp)
    2270:	54812423          	sw	s0,1352(sp)
  switch (pondering) {
    2274:	81c1a403          	lw	s0,-2020(gp) # 10000590 <pondering>
void ponder(void) {
    2278:	54112623          	sw	ra,1356(sp)
  switch (pondering) {
    227c:	4785                	li	a5,1
    227e:	0af40c63          	beq	s0,a5,2336 <ponder.part.0+0xce>
    2282:	4709                	li	a4,2
    2284:	08e40263          	beq	s0,a4,2308 <ponder.part.0+0xa0>
    2288:	e43d                	bnez	s0,22f6 <ponder.part.0+0x8e>
    prediction_logged_depth = 0;
    228a:	8001ac23          	sw	zero,-2024(gp) # 1000058c <prediction_logged_depth>
static uint32_t clock_ms(void) { return (uint32_t)TIMER_TO_MS(read_time()); }
    228e:	074010ef          	jal	3302 <read_time>
    2292:	6661                	lui	a2,0x18
    2294:	6a060613          	addi	a2,a2,1696 # 186a0 <_data_load_start+0x12d88>
    2298:	4681                	li	a3,0
    229a:	750010ef          	jal	39ea <__udivdi3>
    pondering = start_alpha_beta_with_history(current_board,
    229e:	10006637          	lui	a2,0x10006
    22a2:	ac860613          	addi	a2,a2,-1336 # 10005ac8 <turn>
    22a6:	04c62f03          	lw	t5,76(a2)
    22aa:	05062e83          	lw	t4,80(a2)
    22ae:	05462e03          	lw	t3,84(a2)
    22b2:	05862303          	lw	t1,88(a2)
    22b6:	05c62883          	lw	a7,92(a2)
    22ba:	06062803          	lw	a6,96(a2)
    22be:	5274                	lw	a3,100(a2)
    22c0:	5638                	lw	a4,104(a2)
    22c2:	06c65783          	lhu	a5,108(a2)
static uint32_t clock_ms(void) { return (uint32_t)TIMER_TO_MS(read_time()); }
    22c6:	80a1aa23          	sw	a0,-2028(gp) # 10000588 <prediction_started_ms>
    pondering = start_alpha_beta_with_history(current_board,
    22ca:	07060613          	addi	a2,a2,112
    22ce:	1008                	addi	a0,sp,32
    22d0:	4591                	li	a1,4
    22d2:	d07a                	sw	t5,32(sp)
    22d4:	d276                	sw	t4,36(sp)
    22d6:	d472                	sw	t3,40(sp)
    22d8:	d61a                	sw	t1,44(sp)
    22da:	d846                	sw	a7,48(sp)
    22dc:	da42                	sw	a6,52(sp)
    22de:	dc36                	sw	a3,56(sp)
    22e0:	de3a                	sw	a4,60(sp)
    22e2:	04f11023          	sh	a5,64(sp)
    22e6:	d4efe0ef          	jal	834 <start_alpha_beta_with_history>
                    : PONDER_STOPPED;
    22ea:	00153513          	seqz	a0,a0
    22ee:	0506                	slli	a0,a0,0x1
    22f0:	0505                	addi	a0,a0,1
    pondering = start_alpha_beta_with_history(current_board,
    22f2:	80a1ae23          	sw	a0,-2020(gp) # 10000590 <pondering>
}
    22f6:	54c12083          	lw	ra,1356(sp)
    22fa:	54812403          	lw	s0,1352(sp)
    22fe:	54412483          	lw	s1,1348(sp)
    2302:	55010113          	addi	sp,sp,1360
    2306:	8082                	ret
    if (turn.status == ALPHA_BETA_RUNNING)
    2308:	10006737          	lui	a4,0x10006
    230c:	ae072703          	lw	a4,-1312(a4) # 10005ae0 <turn+0x18>
    2310:	fef713e3          	bne	a4,a5,22f6 <ponder.part.0+0x8e>
static uint32_t clock_ms(void) { return (uint32_t)TIMER_TO_MS(read_time()); }
    2314:	7ef000ef          	jal	3302 <read_time>
    2318:	6661                	lui	a2,0x18
    231a:	6a060613          	addi	a2,a2,1696 # 186a0 <_data_load_start+0x12d88>
    231e:	4681                	li	a3,0
    2320:	6ca010ef          	jal	39ea <__udivdi3>
}
    2324:	54812403          	lw	s0,1352(sp)
    2328:	54c12083          	lw	ra,1356(sp)
    232c:	54412483          	lw	s1,1348(sp)
    2330:	55010113          	addi	sp,sp,1360
      advance_reply_search(clock_ms());
    2334:	b8cd                	j	1c26 <advance_reply_search>
    const alpha_beta_status status = run_next_step();
    2336:	53312e23          	sw	s3,1340(sp)
    233a:	de6fe0ef          	jal	920 <run_next_step>
    233e:	89aa                	mv	s3,a0
    if (get_alpha_beta_result(&prediction) &&
    2340:	0888                	addi	a0,sp,80
    2342:	da4fe0ef          	jal	8e6 <get_alpha_beta_result>
    2346:	c511                	beqz	a0,2352 <ponder.part.0+0xea>
    2348:	8181a683          	lw	a3,-2024(gp) # 1000058c <prediction_logged_depth>
        prediction.depth > prediction_logged_depth) {
    234c:	5706                	lw	a4,96(sp)
    if (get_alpha_beta_result(&prediction) &&
    234e:	02e6cb63          	blt	a3,a4,2384 <ponder.part.0+0x11c>
    if (status == ALPHA_BETA_RUNNING)
    2352:	4785                	li	a5,1
    2354:	00f98d63          	beq	s3,a5,236e <ponder.part.0+0x106>
    pondering = PONDER_STOPPED;
    2358:	478d                	li	a5,3
    if (get_alpha_beta_result(&prediction) && prediction.has_move &&
    235a:	0888                	addi	a0,sp,80
    pondering = PONDER_STOPPED;
    235c:	80f1ae23          	sw	a5,-2020(gp) # 10000590 <pondering>
    if (get_alpha_beta_result(&prediction) && prediction.has_move &&
    2360:	d86fe0ef          	jal	8e6 <get_alpha_beta_result>
    2364:	c509                	beqz	a0,236e <ponder.part.0+0x106>
    2366:	06414783          	lbu	a5,100(sp)
    236a:	10079c63          	bnez	a5,2482 <ponder.part.0+0x21a>
}
    236e:	54c12083          	lw	ra,1356(sp)
    2372:	54812403          	lw	s0,1352(sp)
    2376:	53c12983          	lw	s3,1340(sp)
    237a:	54412483          	lw	s1,1348(sp)
    237e:	55010113          	addi	sp,sp,1360
    2382:	8082                	ret
      prediction_logged_depth = prediction.depth;
    2384:	80e1ac23          	sw	a4,-2024(gp) # 1000058c <prediction_logged_depth>
static uint32_t clock_ms(void) { return (uint32_t)TIMER_TO_MS(read_time()); }
    2388:	55212023          	sw	s2,1344(sp)
    238c:	53412c23          	sw	s4,1336(sp)
    2390:	53512a23          	sw	s5,1332(sp)
    2394:	53612823          	sw	s6,1328(sp)
    2398:	53712623          	sw	s7,1324(sp)
    239c:	53812423          	sw	s8,1320(sp)
    23a0:	763000ef          	jal	3302 <read_time>
    23a4:	6661                	lui	a2,0x18
    23a6:	4681                	li	a3,0
    23a8:	6a060613          	addi	a2,a2,1696 # 186a0 <_data_load_start+0x12d88>
    23ac:	63e010ef          	jal	39ea <__udivdi3>
    23b0:	47e6                	lw	a5,88(sp)
    23b2:	4756                	lw	a4,84(sp)
    23b4:	46c6                	lw	a3,80(sp)
    23b6:	d8be                	sw	a5,112(sp)
      log_iteration("predict", clock_ms() - prediction_started_ms, prediction);
    23b8:	8141a783          	lw	a5,-2028(gp) # 10000588 <prediction_started_ms>
    23bc:	4b76                	lw	s6,92(sp)
    23be:	5b86                	lw	s7,96(sp)
    23c0:	06414c03          	lbu	s8,100(sp)
    23c4:	d6ba                	sw	a4,108(sp)
    23c6:	40f50ab3          	sub	s5,a0,a5
  while (*text)
    23ca:	6715                	lui	a4,0x5
      log_iteration("predict", clock_ms() - prediction_started_ms, prediction);
    23cc:	6795                	lui	a5,0x5
    23ce:	d4b6                	sw	a3,104(sp)
    23d0:	66478793          	addi	a5,a5,1636 # 5664 <king.2+0xa8>
    23d4:	66b70a13          	addi	s4,a4,1643 # 566b <king.2+0xaf>
  while (*text)
    23d8:	07000913          	li	s2,112
    log_byte(*text++);
    23dc:	0785                	addi	a5,a5,1
  uart_putc((char)0xAAu);
    23de:	0aa00513          	li	a0,170
    log_byte(*text++);
    23e2:	c63e                	sw	a5,12(sp)
  uart_putc((char)0xAAu);
    23e4:	464010ef          	jal	3848 <uart_putc>
  uart_putc(byte);
    23e8:	854a                	mv	a0,s2
    23ea:	45e010ef          	jal	3848 <uart_putc>
  while (*text)
    23ee:	47b2                	lw	a5,12(sp)
    23f0:	0007c703          	lbu	a4,0(a5)
    23f4:	893a                	mv	s2,a4
    23f6:	ff4793e3          	bne	a5,s4,23dc <ponder.part.0+0x174>
    23fa:	6795                	lui	a5,0x5
    23fc:	6715                	lui	a4,0x5
    23fe:	60478793          	addi	a5,a5,1540 # 5604 <king.2+0x48>
    2402:	61270a13          	addi	s4,a4,1554 # 5612 <king.2+0x56>
    2406:	02000913          	li	s2,32
    log_byte(*text++);
    240a:	0785                	addi	a5,a5,1
  uart_putc((char)0xAAu);
    240c:	0aa00513          	li	a0,170
    log_byte(*text++);
    2410:	c63e                	sw	a5,12(sp)
  uart_putc((char)0xAAu);
    2412:	436010ef          	jal	3848 <uart_putc>
  uart_putc(byte);
    2416:	854a                	mv	a0,s2
    2418:	430010ef          	jal	3848 <uart_putc>
  while (*text)
    241c:	47b2                	lw	a5,12(sp)
    241e:	0007c703          	lbu	a4,0(a5)
    2422:	893a                	mv	s2,a4
    2424:	ff4793e3          	bne	a5,s4,240a <ponder.part.0+0x1a2>
  log_uint(elapsed_ms);
    2428:	8556                	mv	a0,s5
    242a:	cb6ff0ef          	jal	18e0 <log_uint>
  log_result(result);
    242e:	57c6                	lw	a5,112(sp)
    2430:	5826                	lw	a6,104(sp)
    2432:	5736                	lw	a4,108(sp)
    2434:	86e2                	mv	a3,s8
    2436:	865e                	mv	a2,s7
    2438:	85da                	mv	a1,s6
    243a:	0808                	addi	a0,sp,16
    243c:	cc3e                	sw	a5,24(sp)
    243e:	c842                	sw	a6,16(sp)
    2440:	ca3a                	sw	a4,20(sp)
    2442:	e9aff0ef          	jal	1adc <log_result.isra.0>
  uart_putc((char)0xAAu);
    2446:	0aa00513          	li	a0,170
    244a:	3fe010ef          	jal	3848 <uart_putc>
  uart_putc(byte);
    244e:	4529                	li	a0,10
    2450:	3f8010ef          	jal	3848 <uart_putc>
static uint32_t clock_ms(void) { return (uint32_t)TIMER_TO_MS(read_time()); }
    2454:	6af000ef          	jal	3302 <read_time>
    2458:	6661                	lui	a2,0x18
    245a:	6a060613          	addi	a2,a2,1696 # 186a0 <_data_load_start+0x12d88>
    245e:	4681                	li	a3,0
    2460:	58a010ef          	jal	39ea <__udivdi3>
    2464:	54012903          	lw	s2,1344(sp)
    2468:	53812a03          	lw	s4,1336(sp)
    246c:	53412a83          	lw	s5,1332(sp)
    2470:	53012b03          	lw	s6,1328(sp)
    2474:	52c12b83          	lw	s7,1324(sp)
    2478:	52812c03          	lw	s8,1320(sp)
    247c:	80a1aa23          	sw	a0,-2028(gp) # 10000588 <prediction_started_ms>
    2480:	bdc9                	j	2352 <ponder.part.0+0xea>
        chessboard_try_generated_move(&current_board, prediction.move.from_rank,
    2482:	100067b7          	lui	a5,0x10006
    2486:	53412c23          	sw	s4,1336(sp)
    248a:	46e6                	lw	a3,88(sp)
    248c:	ac878a13          	addi	s4,a5,-1336 # 10005ac8 <turn>
    2490:	4656                	lw	a2,84(sp)
    2492:	100067b7          	lui	a5,0x10006
    2496:	45c6                	lw	a1,80(sp)
    2498:	ff078713          	addi	a4,a5,-16 # 10005ff0 <ponder_board>
    249c:	100067b7          	lui	a5,0x10006
    24a0:	b1478513          	addi	a0,a5,-1260 # 10005b14 <current_board>
    24a4:	d11fe0ef          	jal	11b4 <chessboard_try_generated_move>
    if (get_alpha_beta_result(&prediction) && prediction.has_move &&
    24a8:	e511                	bnez	a0,24b4 <ponder.part.0+0x24c>
    24aa:	53c12983          	lw	s3,1340(sp)
    24ae:	53812a03          	lw	s4,1336(sp)
    24b2:	b591                	j	22f6 <ponder.part.0+0x8e>
    24b4:	6795                	lui	a5,0x5
    24b6:	6715                	lui	a4,0x5
    24b8:	55212023          	sw	s2,1344(sp)
    24bc:	66c78793          	addi	a5,a5,1644 # 566c <king.2+0xb0>
    24c0:	67b70993          	addi	s3,a4,1659 # 567b <king.2+0xbf>
  while (*text)
    24c4:	07000913          	li	s2,112
    log_byte(*text++);
    24c8:	0785                	addi	a5,a5,1
  uart_putc((char)0xAAu);
    24ca:	0aa00513          	li	a0,170
    log_byte(*text++);
    24ce:	c63e                	sw	a5,12(sp)
  uart_putc((char)0xAAu);
    24d0:	378010ef          	jal	3848 <uart_putc>
  uart_putc(byte);
    24d4:	854a                	mv	a0,s2
    24d6:	372010ef          	jal	3848 <uart_putc>
  while (*text)
    24da:	47b2                	lw	a5,12(sp)
    24dc:	0007c703          	lbu	a4,0(a5)
    24e0:	893a                	mv	s2,a4
    24e2:	ff3793e3          	bne	a5,s3,24c8 <ponder.part.0+0x260>
      log_move(prediction.move);
    24e6:	05a14703          	lbu	a4,90(sp)
    24ea:	05910683          	lb	a3,89(sp)
    24ee:	05810603          	lb	a2,88(sp)
    24f2:	45d6                	lw	a1,84(sp)
    24f4:	4546                	lw	a0,80(sp)
    24f6:	c4cff0ef          	jal	1942 <log_move.isra.0>
  uart_putc((char)0xAAu);
    24fa:	0aa00513          	li	a0,170
    24fe:	34a010ef          	jal	3848 <uart_putc>
  uart_putc(byte);
    2502:	4529                	li	a0,10
    2504:	344010ef          	jal	3848 <uart_putc>
      chess_history predicted_positions = played_positions;
    2508:	10b8                	addi	a4,sp,104
    250a:	070a0793          	addi	a5,s4,112
    250e:	520a0693          	addi	a3,s4,1312
    2512:	0007a803          	lw	a6,0(a5)
    2516:	43c8                	lw	a0,4(a5)
    2518:	478c                	lw	a1,8(a5)
    251a:	47d0                	lw	a2,12(a5)
    251c:	01072023          	sw	a6,0(a4)
    2520:	c348                	sw	a0,4(a4)
    2522:	c70c                	sw	a1,8(a4)
    2524:	c750                	sw	a2,12(a4)
    2526:	07c1                	addi	a5,a5,16
    2528:	0741                	addi	a4,a4,16
    252a:	fed794e3          	bne	a5,a3,2512 <ponder.part.0+0x2aa>
    252e:	4388                	lw	a0,0(a5)
    2530:	43d0                	lw	a2,4(a5)
      chess_history_record(&predicted_positions, &current_board,
    2532:	48c6                	lw	a7,80(sp)
    2534:	4856                	lw	a6,84(sp)
    2536:	47e6                	lw	a5,88(sp)
    2538:	100066b7          	lui	a3,0x10006
    253c:	100065b7          	lui	a1,0x10006
      chess_history predicted_positions = played_positions;
    2540:	c308                	sw	a0,0(a4)
    2542:	c350                	sw	a2,4(a4)
      chess_history_record(&predicted_positions, &current_board,
    2544:	ff068693          	addi	a3,a3,-16 # 10005ff0 <ponder_board>
    2548:	b1458593          	addi	a1,a1,-1260 # 10005b14 <current_board>
    254c:	0810                	addi	a2,sp,16
    254e:	10a8                	addi	a0,sp,104
    2550:	c846                	sw	a7,16(sp)
    2552:	ca42                	sw	a6,20(sp)
    2554:	cc3e                	sw	a5,24(sp)
    2556:	952fe0ef          	jal	6a8 <chess_history_record>
      start_alpha_beta_with_history(board, GAME_MAX_SEARCH_DEPTH, history);
    255a:	528a2583          	lw	a1,1320(s4)
    255e:	52ca2e83          	lw	t4,1324(s4)
    2562:	530a2e03          	lw	t3,1328(s4)
    2566:	534a2303          	lw	t1,1332(s4)
    256a:	538a2883          	lw	a7,1336(s4)
    256e:	53ca2803          	lw	a6,1340(s4)
    2572:	540a2683          	lw	a3,1344(s4)
    2576:	544a2703          	lw	a4,1348(s4)
    257a:	548a5783          	lhu	a5,1352(s4)
    257e:	10b0                	addi	a2,sp,104
    2580:	d02e                	sw	a1,32(sp)
    2582:	1008                	addi	a0,sp,32
    2584:	02000593          	li	a1,32
    2588:	d276                	sw	t4,36(sp)
    258a:	d472                	sw	t3,40(sp)
    258c:	d61a                	sw	t1,44(sp)
    258e:	d846                	sw	a7,48(sp)
    2590:	da42                	sw	a6,52(sp)
    2592:	dc36                	sw	a3,56(sp)
    2594:	de3a                	sw	a4,60(sp)
    2596:	04f11023          	sh	a5,64(sp)
    259a:	a9afe0ef          	jal	834 <start_alpha_beta_with_history>
  turn.status = started ? ALPHA_BETA_RUNNING : ALPHA_BETA_ERROR;
    259e:	cd19                	beqz	a0,25bc <ponder.part.0+0x354>
        pondering = PONDER_REPLY;
    25a0:	4789                	li	a5,2
    25a2:	80f1ae23          	sw	a5,-2020(gp) # 10000590 <pondering>
    25a6:	008a2c23          	sw	s0,24(s4)
    25aa:	02aa0823          	sb	a0,48(s4)
    25ae:	54012903          	lw	s2,1344(sp)
    25b2:	53c12983          	lw	s3,1340(sp)
    25b6:	53812a03          	lw	s4,1336(sp)
    25ba:	bb35                	j	22f6 <ponder.part.0+0x8e>
  turn.status = started ? ALPHA_BETA_RUNNING : ALPHA_BETA_ERROR;
    25bc:	440d                	li	s0,3
    25be:	b7e5                	j	25a6 <ponder.part.0+0x33e>

000025c0 <update_game_state>:
  if (!game_started || my_move || (unsigned)om.piece_rank_to >= 8u ||
    25c0:	8301c783          	lbu	a5,-2000(gp) # 100005a4 <game_started>
    25c4:	c3a1                	beqz	a5,2604 <update_game_state+0x44>
void update_game_state(opponent_move om, int time, uint8_t promotion) {
    25c6:	7171                	addi	sp,sp,-176
    25c8:	d522                	sw	s0,168(sp)
    25ca:	d326                	sw	s1,164(sp)
    25cc:	4100                	lw	s0,0(a0)
    25ce:	4144                	lw	s1,4(a0)
    25d0:	4518                	lw	a4,8(a0)
    25d2:	4554                	lw	a3,12(a0)
  if (!game_started || my_move || (unsigned)om.piece_rank_to >= 8u ||
    25d4:	0084e7b3          	or	a5,s1,s0
    25d8:	8fd9                	or	a5,a5,a4
void update_game_state(opponent_move om, int time, uint8_t promotion) {
    25da:	c95a                	sw	s6,144(sp)
    25dc:	8b3a                	mv	s6,a4
      (unsigned)om.piece_file_to >= 8u || (unsigned)om.piece_rank_from >= 8u ||
    25de:	83c1c703          	lbu	a4,-1988(gp) # 100005b0 <my_move>
  if (!game_started || my_move || (unsigned)om.piece_rank_to >= 8u ||
    25e2:	8fd5                	or	a5,a5,a3
    25e4:	0087b793          	sltiu	a5,a5,8
    25e8:	0017b793          	seqz	a5,a5
void update_game_state(opponent_move om, int time, uint8_t promotion) {
    25ec:	c75e                	sw	s7,140(sp)
    25ee:	d706                	sw	ra,172(sp)
      (unsigned)om.piece_file_to >= 8u || (unsigned)om.piece_rank_from >= 8u ||
    25f0:	8fd9                	or	a5,a5,a4
    25f2:	8bb6                	mv	s7,a3
    25f4:	cb89                	beqz	a5,2606 <update_game_state+0x46>
}
    25f6:	50ba                	lw	ra,172(sp)
    25f8:	542a                	lw	s0,168(sp)
    25fa:	549a                	lw	s1,164(sp)
    25fc:	4b4a                	lw	s6,144(sp)
    25fe:	4bba                	lw	s7,140(sp)
    2600:	614d                	addi	sp,sp,176
    2602:	8082                	ret
    2604:	8082                	ret
static uint32_t clock_ms(void) { return (uint32_t)TIMER_TO_MS(read_time()); }
    2606:	d14a                	sw	s2,160(sp)
    2608:	cf4e                	sw	s3,156(sp)
    260a:	cd52                	sw	s4,152(sp)
    260c:	cb56                	sw	s5,148(sp)
    260e:	c562                	sw	s8,136(sp)
    2610:	c366                	sw	s9,132(sp)
    2612:	c16a                	sw	s10,128(sp)
    2614:	deee                	sw	s11,124(sp)
    2616:	c632                	sw	a2,12(sp)
    2618:	8cae                	mv	s9,a1
    261a:	4e9000ef          	jal	3302 <read_time>
      .promotion = promotion & CHESS_TYPE_MASK,
    261e:	4632                	lw	a2,12(sp)
    2620:	100067b7          	lui	a5,0x10006
      .rank = (int8_t)om.piece_rank_to,
    2624:	018b1913          	slli	s2,s6,0x18
      .file = (int8_t)om.piece_file_to,
    2628:	018b9a13          	slli	s4,s7,0x18
  struct chess_move candidate = {(int8_t)rank, (int8_t)file, CHESS_EMPTY};
    262c:	01841813          	slli	a6,s0,0x18
    2630:	01849893          	slli	a7,s1,0x18
    2634:	10006737          	lui	a4,0x10006
    2638:	b1478993          	addi	s3,a5,-1260 # 10005b14 <current_board>
static uint32_t clock_ms(void) { return (uint32_t)TIMER_TO_MS(read_time()); }
    263c:	8d2a                	mv	s10,a0
    263e:	8dae                	mv	s11,a1
      .rank = (int8_t)om.piece_rank_to,
    2640:	41895913          	srai	s2,s2,0x18
      .file = (int8_t)om.piece_file_to,
    2644:	418a5a13          	srai	s4,s4,0x18
  struct chess_move candidate = {(int8_t)rank, (int8_t)file, CHESS_EMPTY};
    2648:	41885813          	srai	a6,a6,0x18
    264c:	4188d893          	srai	a7,a7,0x18
      .promotion = promotion & CHESS_TYPE_MASK,
    2650:	00767a93          	andi	s5,a2,7
  struct chess_move candidate = {(int8_t)rank, (int8_t)file, CHESS_EMPTY};
    2654:	ac870c13          	addi	s8,a4,-1336 # 10005ac8 <turn>
    2658:	4781                	li	a5,0
    candidate = get_new_move(&current_board, rank, file, candidate.rank,
    265a:	8746                	mv	a4,a7
    265c:	86c2                	mv	a3,a6
    265e:	8626                	mv	a2,s1
    2660:	85a2                	mv	a1,s0
    2662:	854e                	mv	a0,s3
    2664:	dfefe0ef          	jal	c62 <get_new_move>
    2668:	00855793          	srli	a5,a0,0x8
    266c:	01879893          	slli	a7,a5,0x18
    2670:	01851813          	slli	a6,a0,0x18
    2674:	4188d893          	srai	a7,a7,0x18
    2678:	41885813          	srai	a6,a6,0x18
    267c:	01055613          	srli	a2,a0,0x10
  return a.rank == b.rank && a.file == b.file && a.promotion == b.promotion;
    2680:	411a06b3          	sub	a3,s4,a7
    2684:	41090733          	sub	a4,s2,a6
    2688:	00173713          	seqz	a4,a4
    candidate = get_new_move(&current_board, rank, file, candidate.rank,
    268c:	02f10ea3          	sb	a5,61(sp)
  return a.rank == b.rank && a.file == b.file && a.promotion == b.promotion;
    2690:	0016b693          	seqz	a3,a3
    candidate = get_new_move(&current_board, rank, file, candidate.rank,
    2694:	0ff67793          	zext.b	a5,a2
  return a.rank == b.rank && a.file == b.file && a.promotion == b.promotion;
    2698:	8ef9                	and	a3,a3,a4
    269a:	40fa8733          	sub	a4,s5,a5
    269e:	00173713          	seqz	a4,a4
    candidate = get_new_move(&current_board, rank, file, candidate.rank,
    26a2:	02a10e23          	sb	a0,60(sp)
    26a6:	02c10f23          	sb	a2,62(sp)
  return a.rank == b.rank && a.file == b.file && a.promotion == b.promotion;
    26aa:	8f75                	and	a4,a4,a3
    26ac:	ef01                	bnez	a4,26c4 <update_game_state+0x104>
  } while (candidate.rank >= 0);
    26ae:	fa0856e3          	bgez	a6,265a <update_game_state+0x9a>
    26b2:	590a                	lw	s2,160(sp)
    26b4:	49fa                	lw	s3,156(sp)
    26b6:	4a6a                	lw	s4,152(sp)
    26b8:	4ada                	lw	s5,148(sp)
    26ba:	4c2a                	lw	s8,136(sp)
    26bc:	4c9a                	lw	s9,132(sp)
    26be:	4d0a                	lw	s10,128(sp)
    26c0:	5df6                	lw	s11,124(sp)
    26c2:	bf15                	j	25f6 <update_game_state+0x36>
        chessboard_try_generated_move(&current_board, rank, file, candidate,
    26c4:	56f2                	lw	a3,60(sp)
    26c6:	00f8                	addi	a4,sp,76
    26c8:	8626                	mv	a2,s1
    26ca:	85a2                	mv	a1,s0
    26cc:	854e                	mv	a0,s3
    26ce:	ca42                	sw	a6,20(sp)
    26d0:	c846                	sw	a7,16(sp)
    26d2:	c63e                	sw	a5,12(sp)
    26d4:	ae1fe0ef          	jal	11b4 <chessboard_try_generated_move>
    if (same_destination(candidate, wanted) &&
    26d8:	47b2                	lw	a5,12(sp)
    26da:	48c2                	lw	a7,16(sp)
    26dc:	4852                	lw	a6,20(sp)
    26de:	dd35                	beqz	a0,265a <update_game_state+0x9a>
static uint32_t clock_ms(void) { return (uint32_t)TIMER_TO_MS(read_time()); }
    26e0:	6661                	lui	a2,0x18
    26e2:	6a060613          	addi	a2,a2,1696 # 186a0 <_data_load_start+0x12d88>
    26e6:	4681                	li	a3,0
    26e8:	856a                	mv	a0,s10
    26ea:	85ee                	mv	a1,s11
    26ec:	2fe010ef          	jal	39ea <__udivdi3>
      const alpha_beta_move accepted = {
    26f0:	4852                	lw	a6,20(sp)
    26f2:	48c2                	lw	a7,16(sp)
    26f4:	47b2                	lw	a5,12(sp)
    26f6:	05010423          	sb	a6,72(sp)
    26fa:	051104a3          	sb	a7,73(sp)
    26fe:	04f10523          	sb	a5,74(sp)
      chess_history_record(&played_positions, &current_board, accepted, &next);
    2702:	4726                	lw	a4,72(sp)
    2704:	00f4                	addi	a3,sp,76
    2706:	1010                	addi	a2,sp,32
    2708:	85ce                	mv	a1,s3
static uint32_t clock_ms(void) { return (uint32_t)TIMER_TO_MS(read_time()); }
    270a:	8a2a                	mv	s4,a0
      chess_history_record(&played_positions, &current_board, accepted, &next);
    270c:	070c0513          	addi	a0,s8,112
    2710:	d43a                	sw	a4,40(sp)
      const alpha_beta_move accepted = {
    2712:	c0a2                	sw	s0,64(sp)
    2714:	c2a6                	sw	s1,68(sp)
      chess_history_record(&played_positions, &current_board, accepted, &next);
    2716:	d022                	sw	s0,32(sp)
    2718:	d226                	sw	s1,36(sp)
    271a:	f8ffd0ef          	jal	6a8 <chess_history_record>
      current_board = next;
    271e:	4536                	lw	a0,76(sp)
    2720:	46c6                	lw	a3,80(sp)
    2722:	45d6                	lw	a1,84(sp)
    2724:	4366                	lw	t1,88(sp)
    2726:	04ac2623          	sw	a0,76(s8)
    272a:	04dc2823          	sw	a3,80(s8)
    272e:	4576                	lw	a0,92(sp)
    2730:	5686                	lw	a3,96(sp)
    2732:	04bc2a23          	sw	a1,84(s8)
    2736:	5596                	lw	a1,100(sp)
      ++num_moves;
    2738:	82c1a703          	lw	a4,-2004(gp) # 100005a0 <num_moves>
      current_board = next;
    273c:	046c2c23          	sw	t1,88(s8)
    2740:	04ac2e23          	sw	a0,92(s8)
    2744:	5326                	lw	t1,104(sp)
    2746:	06c15503          	lhu	a0,108(sp)
    274a:	06dc2023          	sw	a3,96(s8)
    274e:	06bc2223          	sw	a1,100(s8)
         current_board.ep == ponder_board.ep &&
    2752:	81c1a583          	lw	a1,-2020(gp) # 10000590 <pondering>
      ++num_moves;
    2756:	0705                	addi	a4,a4,1
    2758:	82e1a623          	sw	a4,-2004(gp) # 100005a0 <num_moves>
      last_move = om;
    275c:	556c2a23          	sw	s6,1364(s8)
    2760:	557c2c23          	sw	s7,1368(s8)
    2764:	548c2623          	sw	s0,1356(s8)
    2768:	549c2823          	sw	s1,1360(s8)
      current_board = next;
    276c:	066c2423          	sw	t1,104(s8)
    2770:	06ac1623          	sh	a0,108(s8)
         current_board.ep == ponder_board.ep &&
    2774:	4709                	li	a4,2
    2776:	47b2                	lw	a5,12(sp)
    2778:	48c2                	lw	a7,16(sp)
    277a:	4852                	lw	a6,20(sp)
    277c:	0ce58d63          	beq	a1,a4,2856 <update_game_state+0x296>
    2780:	ca42                	sw	a6,20(sp)
    2782:	c846                	sw	a7,16(sp)
    2784:	c63e                	sw	a5,12(sp)
  cancel_alpha_beta();
    2786:	fc9fd0ef          	jal	74e <cancel_alpha_beta>
      start_turn_clock(time, received_ms);
    278a:	85d2                	mv	a1,s4
    278c:	8566                	mv	a0,s9
  turn = (turn_search){0};
    278e:	000c2023          	sw	zero,0(s8)
    2792:	000c2223          	sw	zero,4(s8)
    2796:	000c2423          	sw	zero,8(s8)
    279a:	000c2623          	sw	zero,12(s8)
    279e:	000c2823          	sw	zero,16(s8)
    27a2:	000c2a23          	sw	zero,20(s8)
    27a6:	000c2c23          	sw	zero,24(s8)
    27aa:	000c2e23          	sw	zero,28(s8)
    27ae:	020c2023          	sw	zero,32(s8)
    27b2:	020c2223          	sw	zero,36(s8)
    27b6:	020c2423          	sw	zero,40(s8)
    27ba:	020c2623          	sw	zero,44(s8)
    27be:	020c2823          	sw	zero,48(s8)
      pondering = PONDER_IDLE;
    27c2:	8001ae23          	sw	zero,-2020(gp) # 10000590 <pondering>
      start_turn_clock(time, received_ms);
    27c6:	a1cff0ef          	jal	19e2 <start_turn_clock>
      log_text(hit ? "ponder hit actual=" : "ponder miss actual=");
    27ca:	4852                	lw	a6,20(sp)
    27cc:	48c2                	lw	a7,16(sp)
    27ce:	47b2                	lw	a5,12(sp)
    27d0:	6715                	lui	a4,0x5
    27d2:	69070713          	addi	a4,a4,1680 # 5690 <king.2+0xd4>
    27d6:	4685                	li	a3,1
    27d8:	82d18e23          	sb	a3,-1988(gp) # 100005b0 <my_move>
  while (*text)
    27dc:	07000693          	li	a3,112
    log_byte(*text++);
    27e0:	0705                	addi	a4,a4,1
  uart_putc((char)0xAAu);
    27e2:	0aa00513          	li	a0,170
    27e6:	ce36                	sw	a3,28(sp)
    27e8:	cc42                	sw	a6,24(sp)
    27ea:	ca46                	sw	a7,20(sp)
    27ec:	c83e                	sw	a5,16(sp)
    log_byte(*text++);
    27ee:	c63a                	sw	a4,12(sp)
  uart_putc((char)0xAAu);
    27f0:	058010ef          	jal	3848 <uart_putc>
  uart_putc(byte);
    27f4:	4572                	lw	a0,28(sp)
    27f6:	052010ef          	jal	3848 <uart_putc>
  while (*text)
    27fa:	4732                	lw	a4,12(sp)
    27fc:	47c2                	lw	a5,16(sp)
    27fe:	48d2                	lw	a7,20(sp)
    2800:	00074683          	lbu	a3,0(a4)
    2804:	4862                	lw	a6,24(sp)
    2806:	fee9                	bnez	a3,27e0 <update_game_state+0x220>
      log_move(accepted);
    2808:	873e                	mv	a4,a5
    280a:	85a6                	mv	a1,s1
    280c:	8522                	mv	a0,s0
    280e:	86c6                	mv	a3,a7
    2810:	8642                	mv	a2,a6
    2812:	930ff0ef          	jal	1942 <log_move.isra.0>
    2816:	6415                	lui	s0,0x5
    2818:	6795                	lui	a5,0x5
    281a:	6a440413          	addi	s0,s0,1700 # 56a4 <king.2+0xe8>
    281e:	6b278913          	addi	s2,a5,1714 # 56b2 <king.2+0xf6>
  while (*text)
    2822:	02000493          	li	s1,32
  uart_putc((char)0xAAu);
    2826:	0aa00513          	li	a0,170
    282a:	01e010ef          	jal	3848 <uart_putc>
  uart_putc(byte);
    282e:	8526                	mv	a0,s1
    log_byte(*text++);
    2830:	0405                	addi	s0,s0,1
  uart_putc(byte);
    2832:	016010ef          	jal	3848 <uart_putc>
  while (*text)
    2836:	00044483          	lbu	s1,0(s0)
    283a:	ff2416e3          	bne	s0,s2,2826 <update_game_state+0x266>
      log_uint((uint32_t)turn.best.depth);
    283e:	010c2503          	lw	a0,16(s8)
    2842:	89eff0ef          	jal	18e0 <log_uint>
  uart_putc((char)0xAAu);
    2846:	0aa00513          	li	a0,170
    284a:	7ff000ef          	jal	3848 <uart_putc>
  uart_putc(byte);
    284e:	4529                	li	a0,10
    2850:	7f9000ef          	jal	3848 <uart_putc>
      return;
    2854:	bdb9                	j	26b2 <update_game_state+0xf2>
  return pondering == PONDER_REPLY &&
    2856:	018c2603          	lw	a2,24(s8)
    285a:	470d                	li	a4,3
    285c:	04e60a63          	beq	a2,a4,28b0 <update_game_state+0x2f0>
         (turn.status != ALPHA_BETA_ERROR || turn.best.depth > 0) &&
    2860:	06cc4603          	lbu	a2,108(s8)
    2864:	548c4703          	lbu	a4,1352(s8)
    2868:	f0e61ce3          	bne	a2,a4,2780 <update_game_state+0x1c0>
         current_board.flags == ponder_board.flags &&
    286c:	06dc4603          	lbu	a2,109(s8)
    2870:	549c4703          	lbu	a4,1353(s8)
    2874:	f0e616e3          	bne	a2,a4,2780 <update_game_state+0x1c0>
         memcmp(current_board.squares, ponder_board.squares,
    2878:	854e                	mv	a0,s3
    287a:	02000613          	li	a2,32
    287e:	528c0593          	addi	a1,s8,1320
    2882:	ca42                	sw	a6,20(sp)
    2884:	c846                	sw	a7,16(sp)
    2886:	c63e                	sw	a5,12(sp)
    2888:	5e1010ef          	jal	4668 <memcmp>
         current_board.ep == ponder_board.ep &&
    288c:	47b2                	lw	a5,12(sp)
    288e:	48c2                	lw	a7,16(sp)
    2890:	4852                	lw	a6,20(sp)
    2892:	ee0517e3          	bnez	a0,2780 <update_game_state+0x1c0>
      start_turn_clock(time, received_ms);
    2896:	85d2                	mv	a1,s4
    2898:	8566                	mv	a0,s9
      pondering = PONDER_IDLE;
    289a:	8001ae23          	sw	zero,-2020(gp) # 10000590 <pondering>
      start_turn_clock(time, received_ms);
    289e:	944ff0ef          	jal	19e2 <start_turn_clock>
      log_text(hit ? "ponder hit actual=" : "ponder miss actual=");
    28a2:	6715                	lui	a4,0x5
    28a4:	47b2                	lw	a5,12(sp)
    28a6:	48c2                	lw	a7,16(sp)
    28a8:	4852                	lw	a6,20(sp)
    28aa:	67c70713          	addi	a4,a4,1660 # 567c <king.2+0xc0>
    28ae:	b725                	j	27d6 <update_game_state+0x216>
         (turn.status != ALPHA_BETA_ERROR || turn.best.depth > 0) &&
    28b0:	010c2703          	lw	a4,16(s8)
    28b4:	fae046e3          	bgtz	a4,2860 <update_game_state+0x2a0>
    28b8:	b5e1                	j	2780 <update_game_state+0x1c0>

000028ba <start_game>:
void start_game(bool white, int time_seconds) {
    28ba:	711d                	addi	sp,sp,-96
    28bc:	ce86                	sw	ra,92(sp)
    28be:	cca2                	sw	s0,88(sp)
    28c0:	c2d6                	sw	s5,68(sp)
    28c2:	c0da                	sw	s6,64(sp)
    28c4:	caa6                	sw	s1,84(sp)
    28c6:	c8ca                	sw	s2,80(sp)
    28c8:	c6ce                	sw	s3,76(sp)
    28ca:	c4d2                	sw	s4,72(sp)
    28cc:	8aaa                	mv	s5,a0
    28ce:	8b2e                	mv	s6,a1
static uint32_t clock_ms(void) { return (uint32_t)TIMER_TO_MS(read_time()); }
    28d0:	233000ef          	jal	3302 <read_time>
    28d4:	6661                	lui	a2,0x18
    28d6:	6a060613          	addi	a2,a2,1696 # 186a0 <_data_load_start+0x12d88>
    28da:	4681                	li	a3,0
    28dc:	10e010ef          	jal	39ea <__udivdi3>
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    28e0:	4711                	li	a4,4
  struct chessboard board = {
    28e2:	ce02                	sw	zero,28(sp)
    28e4:	4785                	li	a5,1
    28e6:	d002                	sw	zero,32(sp)
    28e8:	da02                	sw	zero,52(sp)
    28ea:	dc02                	sw	zero,56(sp)
    28ec:	00e10e23          	sb	a4,28(sp)
    28f0:	42a5                	li	t0,9
    28f2:	4731                	li	a4,12
    28f4:	6f19                	lui	t5,0x6
static uint32_t clock_ms(void) { return (uint32_t)TIMER_TO_MS(read_time()); }
    28f6:	85aa                	mv	a1,a0
    28f8:	02e10c23          	sb	a4,56(sp)
  for (unsigned file = 0; file < 8; ++file) {
    28fc:	88be                	mv	a7,a5
    28fe:	02f10023          	sb	a5,32(sp)
  struct chessboard board = {
    2902:	d202                	sw	zero,36(sp)
    2904:	d402                	sw	zero,40(sp)
    2906:	d602                	sw	zero,44(sp)
    2908:	d802                	sw	zero,48(sp)
    290a:	02011e23          	sh	zero,60(sp)
    290e:	02510a23          	sb	t0,52(sp)
  unsigned shifted_piece = (piece & CHESS_PIECE_MASK) << shift;
    2912:	843e                	mv	s0,a5
    2914:	8ccf0f13          	addi	t5,t5,-1844 # 58cc <back_rank.1>
  unsigned mask = CHESS_PIECE_MASK << shift;
    2918:	4fbd                	li	t6,15
  for (unsigned file = 0; file < 8; ++file) {
    291a:	43a1                	li	t2,8
  unsigned byte_index = rank * 4u + file / 2u;
    291c:	0018d693          	srli	a3,a7,0x1
    2920:	001f4603          	lbu	a2,1(t5)
    2924:	8e36                	mv	t3,a3
    2926:	8336                	mv	t1,a3
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    2928:	00d10eb3          	add	t4,sp,a3
  unsigned shift = (file & 1u) * 4u;
    292c:	0018f713          	andi	a4,a7,1
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    2930:	968a                	add	a3,a3,sp
    2932:	9e0a                	add	t3,t3,sp
    2934:	930a                	add	t1,t1,sp
  unsigned shift = (file & 1u) * 4u;
    2936:	070a                	slli	a4,a4,0x2
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    2938:	038ec903          	lbu	s2,56(t4)
    293c:	01c6c503          	lbu	a0,28(a3)
    2940:	020e4803          	lbu	a6,32(t3)
    2944:	03434983          	lbu	s3,52(t1)
  unsigned mask = CHESS_PIECE_MASK << shift;
    2948:	00ef97b3          	sll	a5,t6,a4
    294c:	8a3d                	andi	a2,a2,15
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    294e:	fff7c793          	not	a5,a5
  unsigned shifted_piece = (piece & CHESS_PIECE_MASK) << shift;
    2952:	00866493          	ori	s1,a2,8
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    2956:	0127f933          	and	s2,a5,s2
  unsigned shifted_piece = (piece & CHESS_PIECE_MASK) << shift;
    295a:	00e61633          	sll	a2,a2,a4
    295e:	00e494b3          	sll	s1,s1,a4
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    2962:	8d7d                	and	a0,a0,a5
    2964:	0107f833          	and	a6,a5,a6
  unsigned shifted_piece = (piece & CHESS_PIECE_MASK) << shift;
    2968:	00e41a33          	sll	s4,s0,a4
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    296c:	0137f7b3          	and	a5,a5,s3
  unsigned shifted_piece = (piece & CHESS_PIECE_MASK) << shift;
    2970:	00e29733          	sll	a4,t0,a4
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    2974:	8d51                	or	a0,a0,a2
    2976:	0124e4b3          	or	s1,s1,s2
    297a:	01486633          	or	a2,a6,s4
    297e:	8fd9                	or	a5,a5,a4
    2980:	0885                	addi	a7,a7,1
    2982:	029e8c23          	sb	s1,56(t4)
    2986:	00a68e23          	sb	a0,28(a3)
    298a:	02ce0023          	sb	a2,32(t3)
    298e:	02f30a23          	sb	a5,52(t1)
    2992:	0f05                	addi	t5,t5,1
    2994:	f87894e3          	bne	a7,t2,291c <start_game+0x62>
  current_board = board;
    2998:	03f10e23          	sb	t6,60(sp)
    299c:	03c15783          	lhu	a5,60(sp)
    29a0:	5762                	lw	a4,56(sp)
    29a2:	4e72                	lw	t3,28(sp)
    29a4:	5302                	lw	t1,32(sp)
    29a6:	5892                	lw	a7,36(sp)
    29a8:	5822                	lw	a6,40(sp)
    29aa:	5532                	lw	a0,44(sp)
    29ac:	5642                	lw	a2,48(sp)
    29ae:	56d2                	lw	a3,52(sp)
    29b0:	100064b7          	lui	s1,0x10006
    29b4:	ac848493          	addi	s1,s1,-1336 # 10005ac8 <turn>
    29b8:	06f49623          	sh	a5,108(s1)
    29bc:	d4b8                	sw	a4,104(s1)
    29be:	c62e                	sw	a1,12(sp)
    29c0:	05c4a623          	sw	t3,76(s1)
    29c4:	0464a823          	sw	t1,80(s1)
    29c8:	0514aa23          	sw	a7,84(s1)
    29cc:	0504ac23          	sw	a6,88(s1)
    29d0:	cce8                	sw	a0,92(s1)
    29d2:	d0b0                	sw	a2,96(s1)
    29d4:	d0f4                	sw	a3,100(s1)
  last_move = (opponent_move){0};
    29d6:	5404a623          	sw	zero,1356(s1)
    29da:	5404a823          	sw	zero,1360(s1)
    29de:	5404aa23          	sw	zero,1364(s1)
    29e2:	5404ac23          	sw	zero,1368(s1)
  played_positions.count = 0;
    29e6:	5204a023          	sw	zero,1312(s1)
  played_positions.next = 0;
    29ea:	5204a223          	sw	zero,1316(s1)
  num_moves = 0;
    29ee:	8201a623          	sw	zero,-2004(gp) # 100005a0 <num_moves>
  cancel_alpha_beta();
    29f2:	d5dfd0ef          	jal	74e <cancel_alpha_beta>
  start_turn_clock(time_seconds, started_ms);
    29f6:	45b2                	lw	a1,12(sp)
    29f8:	855a                	mv	a0,s6
  turn = (turn_search){0};
    29fa:	0004a023          	sw	zero,0(s1)
    29fe:	0004a223          	sw	zero,4(s1)
    2a02:	0004a423          	sw	zero,8(s1)
    2a06:	0004a623          	sw	zero,12(s1)
    2a0a:	0004a823          	sw	zero,16(s1)
    2a0e:	0004aa23          	sw	zero,20(s1)
    2a12:	0004ac23          	sw	zero,24(s1)
    2a16:	0004ae23          	sw	zero,28(s1)
    2a1a:	0204a023          	sw	zero,32(s1)
    2a1e:	0204a223          	sw	zero,36(s1)
    2a22:	0204a423          	sw	zero,40(s1)
    2a26:	0204a623          	sw	zero,44(s1)
    2a2a:	0204a823          	sw	zero,48(s1)
  pondering = PONDER_IDLE;
    2a2e:	8001ae23          	sw	zero,-2020(gp) # 10000590 <pondering>
  start_turn_clock(time_seconds, started_ms);
    2a32:	fb1fe0ef          	jal	19e2 <start_turn_clock>
}
    2a36:	40f6                	lw	ra,92(sp)
  game_started = true;
    2a38:	82818823          	sb	s0,-2000(gp) # 100005a4 <game_started>
}
    2a3c:	4466                	lw	s0,88(sp)
  my_move = white;
    2a3e:	83518e23          	sb	s5,-1988(gp) # 100005b0 <my_move>
}
    2a42:	44d6                	lw	s1,84(sp)
    2a44:	4946                	lw	s2,80(sp)
    2a46:	49b6                	lw	s3,76(sp)
    2a48:	4a26                	lw	s4,72(sp)
    2a4a:	4a96                	lw	s5,68(sp)
    2a4c:	4b06                	lw	s6,64(sp)
    2a4e:	6125                	addi	sp,sp,96
    2a50:	8082                	ret

00002a52 <act_on_my_time>:
  if (!game_started || !my_move)
    2a52:	8301c783          	lbu	a5,-2000(gp) # 100005a4 <game_started>
    2a56:	c781                	beqz	a5,2a5e <act_on_my_time+0xc>
    2a58:	83c1c783          	lbu	a5,-1988(gp) # 100005b0 <my_move>
    2a5c:	e391                	bnez	a5,2a60 <act_on_my_time+0xe>
    2a5e:	8082                	ret
void act_on_my_time(void) {
    2a60:	7139                	addi	sp,sp,-64
    2a62:	de06                	sw	ra,60(sp)
    2a64:	dc22                	sw	s0,56(sp)
static uint32_t clock_ms(void) { return (uint32_t)TIMER_TO_MS(read_time()); }
    2a66:	09d000ef          	jal	3302 <read_time>
    2a6a:	6661                	lui	a2,0x18
    2a6c:	4681                	li	a3,0
    2a6e:	6a060613          	addi	a2,a2,1696 # 186a0 <_data_load_start+0x12d88>
    2a72:	779000ef          	jal	39ea <__udivdi3>
  time_moving = now_ms - last_update_gametime;
    2a76:	8341a783          	lw	a5,-1996(gp) # 100005a8 <last_update_gametime>
static uint32_t clock_ms(void) { return (uint32_t)TIMER_TO_MS(read_time()); }
    2a7a:	842a                	mv	s0,a0
  time_moving = now_ms - last_update_gametime;
    2a7c:	40f507b3          	sub	a5,a0,a5
    2a80:	82f1a423          	sw	a5,-2008(gp) # 1000059c <time_moving>
  search_stop_reason reason = turn_stop_reason();
    2a84:	d89fe0ef          	jal	180c <turn_stop_reason>
  if (reason != SEARCH_CONTINUE) {
    2a88:	ed19                	bnez	a0,2aa6 <act_on_my_time+0x54>
  if (turn.status == ALPHA_BETA_IDLE)
    2a8a:	10006737          	lui	a4,0x10006
    2a8e:	ac870713          	addi	a4,a4,-1336 # 10005ac8 <turn>
    2a92:	4f1c                	lw	a5,24(a4)
    2a94:	cf91                	beqz	a5,2ab0 <act_on_my_time+0x5e>
  if (turn.status == ALPHA_BETA_RUNNING)
    2a96:	4605                	li	a2,1
    2a98:	06c78663          	beq	a5,a2,2b04 <act_on_my_time+0xb2>
    reason = STOP_SEARCH_ERROR;
    2a9c:	ffe78513          	addi	a0,a5,-2
    2aa0:	00a03533          	snez	a0,a0
    2aa4:	0511                	addi	a0,a0,4
}
    2aa6:	5462                	lw	s0,56(sp)
    2aa8:	50f2                	lw	ra,60(sp)
    2aaa:	6121                	addi	sp,sp,64
    finish_turn(reason);
    2aac:	b70ff06f          	j	1e1c <finish_turn>
      start_alpha_beta_with_history(board, GAME_MAX_SEARCH_DEPTH, history);
    2ab0:	476c                	lw	a1,76(a4)
    2ab2:	4b28                	lw	a0,80(a4)
    2ab4:	06c75783          	lhu	a5,108(a4)
    2ab8:	05472f03          	lw	t5,84(a4)
    2abc:	05872e83          	lw	t4,88(a4)
    2ac0:	05c72e03          	lw	t3,92(a4)
    2ac4:	06072303          	lw	t1,96(a4)
    2ac8:	06472883          	lw	a7,100(a4)
    2acc:	06872803          	lw	a6,104(a4)
    2ad0:	07070613          	addi	a2,a4,112
    2ad4:	c02e                	sw	a1,0(sp)
    2ad6:	c22a                	sw	a0,4(sp)
    2ad8:	02000593          	li	a1,32
    2adc:	850a                	mv	a0,sp
    2ade:	02f11023          	sh	a5,32(sp)
    2ae2:	c47a                	sw	t5,8(sp)
    2ae4:	c676                	sw	t4,12(sp)
    2ae6:	c872                	sw	t3,16(sp)
    2ae8:	ca1a                	sw	t1,20(sp)
    2aea:	cc46                	sw	a7,24(sp)
    2aec:	ce42                	sw	a6,28(sp)
    2aee:	d47fd0ef          	jal	834 <start_alpha_beta_with_history>
  turn.status = started ? ALPHA_BETA_RUNNING : ALPHA_BETA_ERROR;
    2af2:	100067b7          	lui	a5,0x10006
    2af6:	ac878713          	addi	a4,a5,-1336 # 10005ac8 <turn>
    2afa:	cd1d                	beqz	a0,2b38 <act_on_my_time+0xe6>
    2afc:	4785                	li	a5,1
    2afe:	cf1c                	sw	a5,24(a4)
  turn.iteration_pending = started;
    2b00:	02f70823          	sb	a5,48(a4)
    time_moving = advance_reply_search(now_ms) - last_update_gametime;
    2b04:	8522                	mv	a0,s0
    2b06:	920ff0ef          	jal	1c26 <advance_reply_search>
    2b0a:	8341a683          	lw	a3,-1996(gp) # 100005a8 <last_update_gametime>
  if (turn.status == ALPHA_BETA_DONE)
    2b0e:	100067b7          	lui	a5,0x10006
    2b12:	ac878713          	addi	a4,a5,-1336 # 10005ac8 <turn>
    2b16:	4f1c                	lw	a5,24(a4)
    time_moving = advance_reply_search(now_ms) - last_update_gametime;
    2b18:	8d15                	sub	a0,a0,a3
  if (turn.status == ALPHA_BETA_DONE)
    2b1a:	4709                	li	a4,2
    time_moving = advance_reply_search(now_ms) - last_update_gametime;
    2b1c:	82a1a423          	sw	a0,-2008(gp) # 1000059c <time_moving>
  if (turn.status == ALPHA_BETA_DONE)
    2b20:	02e78263          	beq	a5,a4,2b44 <act_on_my_time+0xf2>
  else if (turn.status != ALPHA_BETA_RUNNING)
    2b24:	4705                	li	a4,1
    2b26:	00e79d63          	bne	a5,a4,2b40 <act_on_my_time+0xee>
    reason = turn_stop_reason();
    2b2a:	ce3fe0ef          	jal	180c <turn_stop_reason>
  if (reason != SEARCH_CONTINUE)
    2b2e:	fd25                	bnez	a0,2aa6 <act_on_my_time+0x54>
}
    2b30:	50f2                	lw	ra,60(sp)
    2b32:	5462                	lw	s0,56(sp)
    2b34:	6121                	addi	sp,sp,64
    2b36:	8082                	ret
  turn.status = started ? ALPHA_BETA_RUNNING : ALPHA_BETA_ERROR;
    2b38:	478d                	li	a5,3
  turn.iteration_pending = started;
    2b3a:	02070823          	sb	zero,48(a4)
  turn.status = started ? ALPHA_BETA_RUNNING : ALPHA_BETA_ERROR;
    2b3e:	cf1c                	sw	a5,24(a4)
    reason = STOP_SEARCH_ERROR;
    2b40:	4515                	li	a0,5
    2b42:	b795                	j	2aa6 <act_on_my_time+0x54>
    reason = STOP_SEARCH_DONE;
    2b44:	4511                	li	a0,4
    2b46:	b785                	j	2aa6 <act_on_my_time+0x54>

00002b48 <control_loop>:
  if (!game_started)
    2b48:	8301c783          	lbu	a5,-2000(gp) # 100005a4 <game_started>
    2b4c:	c789                	beqz	a5,2b56 <control_loop+0xe>
  if (my_move)
    2b4e:	83c1c783          	lbu	a5,-1988(gp) # 100005b0 <my_move>
    2b52:	c399                	beqz	a5,2b58 <control_loop+0x10>
    act_on_my_time();
    2b54:	bdfd                	j	2a52 <act_on_my_time>
}
    2b56:	8082                	ret
  switch (pondering) {
    2b58:	f10ff06f          	j	2268 <ponder.part.0>

00002b5c <ponder>:
  if (!game_started || my_move || GAME_PONDER_PREDICTION_DEPTH == 0)
    2b5c:	8301c783          	lbu	a5,-2000(gp) # 100005a4 <game_started>
    2b60:	c791                	beqz	a5,2b6c <ponder+0x10>
    2b62:	83c1c783          	lbu	a5,-1988(gp) # 100005b0 <my_move>
    2b66:	e399                	bnez	a5,2b6c <ponder+0x10>
  switch (pondering) {
    2b68:	f00ff06f          	j	2268 <ponder.part.0>
}
    2b6c:	8082                	ret

00002b6e <estimate_max_think_time>:
  const uint32_t clock_remaining = gametime > 0 ? (uint32_t)gametime : 0u;
    2b6e:	8381a783          	lw	a5,-1992(gp) # 100005ac <gametime>
  if (clock_remaining <= reserved)
    2b72:	6705                	lui	a4,0x1
    2b74:	8ca70713          	addi	a4,a4,-1846 # 8ca <start_alpha_beta_with_history+0x96>
    return 0;
    2b78:	4501                	li	a0,0
  if (clock_remaining <= reserved)
    2b7a:	02f75a63          	bge	a4,a5,2bae <estimate_max_think_time+0x40>
  const uint32_t moves_left = num_moves < 41 ? (uint32_t)(61 - num_moves) : 20u;
    2b7e:	82c1a683          	lw	a3,-2004(gp) # 100005a0 <num_moves>
  const uint32_t usable_time = clock_remaining - reserved;
    2b82:	f3678793          	addi	a5,a5,-202
  const uint32_t moves_left = num_moves < 41 ? (uint32_t)(61 - num_moves) : 20u;
    2b86:	02800613          	li	a2,40
  const uint32_t usable_time = clock_remaining - reserved;
    2b8a:	80078793          	addi	a5,a5,-2048
  const uint32_t moves_left = num_moves < 41 ? (uint32_t)(61 - num_moves) : 20u;
    2b8e:	4751                	li	a4,20
    2b90:	00d64563          	blt	a2,a3,2b9a <estimate_max_think_time+0x2c>
    2b94:	03d00713          	li	a4,61
    2b98:	8f15                	sub	a4,a4,a3
  const uint32_t hard_ms = 3u * (usable_time / moves_left);
    2b9a:	02e7d7b3          	divu	a5,a5,a4
  return hard_ms < MAX_THINK_TIME ? hard_ms : MAX_THINK_TIME;
    2b9e:	673d                	lui	a4,0xf
    2ba0:	a6070713          	addi	a4,a4,-1440 # ea60 <_data_load_start+0x9148>
  const uint32_t hard_ms = 3u * (usable_time / moves_left);
    2ba4:	00179513          	slli	a0,a5,0x1
    2ba8:	953e                	add	a0,a0,a5
  return hard_ms < MAX_THINK_TIME ? hard_ms : MAX_THINK_TIME;
    2baa:	00a76363          	bltu	a4,a0,2bb0 <estimate_max_think_time+0x42>
}
    2bae:	8082                	ret
  return hard_ms < MAX_THINK_TIME ? hard_ms : MAX_THINK_TIME;
    2bb0:	853a                	mv	a0,a4
}
    2bb2:	8082                	ret

00002bb4 <MINA_interrupt_handler>:
  wait_halted();
  NPU_CLEAR_IRQ();
}

void MINA_interrupt_handler(void) {
  NPU_HALT();
    2bb4:	40000737          	lui	a4,0x40000
    2bb8:	00072023          	sw	zero,0(a4) # 40000000 <_stack_top+0x2fff0000>
  NPU_CLEAR_IRQ();
    2bbc:	431c                	lw	a5,0(a4)
  MINA_data_ready = true;
    2bbe:	4605                	li	a2,1
  NPU_CLEAR_IRQ();
    2bc0:	8ff1                	and	a5,a5,a2
    2bc2:	0087e793          	ori	a5,a5,8
    2bc6:	c31c                	sw	a5,0(a4)
  MINA_data_ready = true;
    2bc8:	84c18423          	sb	a2,-1976(gp) # 100005bc <MINA_data_ready>
}
    2bcc:	8082                	ret

00002bce <MINA_score_init>:

void MINA_score_init(uint32_t input_vector_base, uint32_t output_vector) {
    2bce:	1141                	addi	sp,sp,-16
    2bd0:	c422                	sw	s0,8(sp)
  input_base = input_vector_base;
  output_vector_addr = output_vector;
  NPU_HALT();
    2bd2:	400006b7          	lui	a3,0x40000
void MINA_score_init(uint32_t input_vector_base, uint32_t output_vector) {
    2bd6:	c606                	sw	ra,12(sp)
  input_base = input_vector_base;
    2bd8:	84a1a223          	sw	a0,-1980(gp) # 100005b8 <input_base>
  output_vector_addr = output_vector;
    2bdc:	84b1a023          	sw	a1,-1984(gp) # 100005b4 <output_vector_addr>
  NPU_HALT();
    2be0:	0006a023          	sw	zero,0(a3) # 40000000 <_stack_top+0x2fff0000>
  while (!NPU_IS_HALTED()) {
    2be4:	00468713          	addi	a4,a3,4
    2be8:	431c                	lw	a5,0(a4)
    2bea:	8b85                	andi	a5,a5,1
    2bec:	dff5                	beqz	a5,2be8 <MINA_score_init+0x1a>
  NPU_RESET();
    2bee:	4789                	li	a5,2
    2bf0:	c29c                	sw	a5,0(a3)
  while (NPU_RESET_BUSY()) {
    2bf2:	40000737          	lui	a4,0x40000
  NPU_HALT();
    2bf6:	0006a023          	sw	zero,0(a3)
  while (NPU_RESET_BUSY()) {
    2bfa:	0711                	addi	a4,a4,4 # 40000004 <_stack_top+0x2fff0004>
    2bfc:	431c                	lw	a5,0(a4)
    2bfe:	8ba1                	andi	a5,a5,8
    2c00:	fff5                	bnez	a5,2bfc <MINA_score_init+0x2e>
  while (!NPU_IS_HALTED()) {
    2c02:	40000737          	lui	a4,0x40000
    2c06:	0711                	addi	a4,a4,4 # 40000004 <_stack_top+0x2fff0004>
    2c08:	400006b7          	lui	a3,0x40000
    2c0c:	431c                	lw	a5,0(a4)
    2c0e:	8b85                	andi	a5,a5,1
    2c10:	dff5                	beqz	a5,2c0c <MINA_score_init+0x3e>
  NPU_CLEAR_IRQ();
    2c12:	429c                	lw	a5,0(a3)
  wait_halted();
  reset_halted();
  MINA_data_ready = false;
  reg_NPU_irq(MINA_interrupt_handler, 1);
    2c14:	650d                	lui	a0,0x3
    2c16:	bb450513          	addi	a0,a0,-1100 # 2bb4 <MINA_interrupt_handler>
  NPU_CLEAR_IRQ();
    2c1a:	8b85                	andi	a5,a5,1
    2c1c:	0087e793          	ori	a5,a5,8
    2c20:	c29c                	sw	a5,0(a3)
  reg_NPU_irq(MINA_interrupt_handler, 1);
    2c22:	4641                	li	a2,16
    2c24:	4691                	li	a3,4
    2c26:	4585                	li	a1,1
  MINA_data_ready = false;
    2c28:	84018423          	sb	zero,-1976(gp) # 100005bc <MINA_data_ready>
  reg_NPU_irq(MINA_interrupt_handler, 1);
    2c2c:	2d29                	jal	3246 <reg_irq_handler>

  /* Clear unused batch rows once, as in the MNIST scratchpad layout. */
  volatile uint32_t *sp = NPU_SCRATCHPAD_BASE;
  const uint32_t first_word = input_base * WORDS_PER_VECTOR;
  for (unsigned i = 0; i < INPUT_TILES * TILE_VECTORS * WORDS_PER_VECTOR; ++i)
    2c2e:	8441a783          	lw	a5,-1980(gp) # 100005b8 <input_base>
    2c32:	080606b7          	lui	a3,0x8060
    2c36:	6709                	lui	a4,0x2
    2c38:	97b6                	add	a5,a5,a3
    2c3a:	078e                	slli	a5,a5,0x3
    2c3c:	88070713          	addi	a4,a4,-1920 # 1880 <turn_stop_reason+0x74>
    2c40:	973e                	add	a4,a4,a5
    sp[first_word + i] = 0;
    2c42:	0007a023          	sw	zero,0(a5)
  for (unsigned i = 0; i < INPUT_TILES * TILE_VECTORS * WORDS_PER_VECTOR; ++i)
    2c46:	0791                	addi	a5,a5,4
    2c48:	fee79de3          	bne	a5,a4,2c42 <MINA_score_init+0x74>
}
    2c4c:	40b2                	lw	ra,12(sp)
    2c4e:	4422                	lw	s0,8(sp)
    2c50:	0141                	addi	sp,sp,16
    2c52:	8082                	ret

00002c54 <MINA_get_score>:
      sp[vector_addr * WORDS_PER_VECTOR + word] = packed;
    }
  }
}

int MINA_get_score(const struct chessboard *board) {
    2c54:	ce010113          	addi	sp,sp,-800
    2c58:	30812c23          	sw	s0,792(sp)
  uint8_t input[INPUT_VALUES] = {0};
    2c5c:	31000613          	li	a2,784
int MINA_get_score(const struct chessboard *board) {
    2c60:	842a                	mv	s0,a0
  uint8_t input[INPUT_VALUES] = {0};
    2c62:	4581                	li	a1,0
    2c64:	850a                	mv	a0,sp
int MINA_get_score(const struct chessboard *board) {
    2c66:	30112e23          	sw	ra,796(sp)
  uint8_t input[INPUT_VALUES] = {0};
    2c6a:	27b010ef          	jal	46e4 <memset>
  const bool black_to_move = (board->flags & CHESS_BLACK_TO_MOVE) != 0;
    2c6e:	02044283          	lbu	t0,32(s0)
  for (unsigned rank = 0; rank < BOARD_SIZE; ++rank) {
    2c72:	4e81                	li	t4,0
    const unsigned row = black_to_move ? BOARD_SIZE - 1u - rank : rank;
    2c74:	439d                	li	t2,7
    2c76:	0102f293          	andi	t0,t0,16
  const bool black_to_move = (board->flags & CHESS_BLACK_TO_MOVE) != 0;
    2c7a:	0042df93          	srli	t6,t0,0x4
      if (type < CHESS_PAWN || type > CHESS_KING)
    2c7e:	4315                	li	t1,5
        plane += PLANES_PER_SIDE;
    2c80:	4f31                	li	t5,12
          type == CHESS_KING && (board->flags & rights) != 0;
    2c82:	4e19                	li	t3,6
    for (unsigned file = 0; file < BOARD_SIZE; ++file) {
    2c84:	48a1                	li	a7,8
    const unsigned row = black_to_move ? BOARD_SIZE - 1u - rank : rank;
    2c86:	87f6                	mv	a5,t4
    2c88:	00028463          	beqz	t0,2c90 <MINA_get_score+0x3c>
    2c8c:	41d387b3          	sub	a5,t2,t4
    for (unsigned file = 0; file < BOARD_SIZE; ++file) {
    2c90:	00179513          	slli	a0,a5,0x1
    2c94:	953e                	add	a0,a0,a5
    2c96:	002e9813          	slli	a6,t4,0x2
    2c9a:	0516                	slli	a0,a0,0x5
    2c9c:	9822                	add	a6,a6,s0
    2c9e:	4681                	li	a3,0
  unsigned byte_index = rank * 4u + file / 2u;
    2ca0:	0016d793          	srli	a5,a3,0x1
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    2ca4:	97c2                	add	a5,a5,a6
    2ca6:	0007c783          	lbu	a5,0(a5)
  unsigned shift = (file & 1u) * 4u;
    2caa:	0016f713          	andi	a4,a3,1
    2cae:	070a                	slli	a4,a4,0x2
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    2cb0:	40e7d7b3          	sra	a5,a5,a4
      const unsigned type = piece & CHESS_TYPE_MASK;
    2cb4:	0077f593          	andi	a1,a5,7
      if (type < CHESS_PAWN || type > CHESS_KING)
    2cb8:	8ba1                	andi	a5,a5,8
      const unsigned rights = black ? black_rights : white_rights;
    2cba:	0017b713          	seqz	a4,a5
    2cbe:	40e00733          	neg	a4,a4
      if (type < CHESS_PAWN || type > CHESS_KING)
    2cc2:	fff58613          	addi	a2,a1,-1
    for (unsigned file = 0; file < BOARD_SIZE; ++file) {
    2cc6:	0685                	addi	a3,a3,1 # 8060001 <_data_load_start+0x805a6e9>
      const unsigned rights = black ? black_rights : white_rights;
    2cc8:	9b5d                	andi	a4,a4,-9
      if (black != black_to_move)
    2cca:	838d                	srli	a5,a5,0x3
      if (type < CHESS_PAWN || type > CHESS_KING)
    2ccc:	02c36163          	bltu	t1,a2,2cee <MINA_get_score+0x9a>
        plane += PLANES_PER_SIDE;
    2cd0:	40bf0633          	sub	a2,t5,a1
      if (black != black_to_move)
    2cd4:	00ff9463          	bne	t6,a5,2cdc <MINA_get_score+0x88>
      unsigned plane = CHESS_KING - type;
    2cd8:	40be0633          	sub	a2,t3,a1
      input[index + plane] = can_castle ? 8u : 4u;
    2cdc:	0e1c                	addi	a5,sp,784
    2cde:	963e                	add	a2,a2,a5
    2ce0:	962a                	add	a2,a2,a0
      const unsigned rights = black ? black_rights : white_rights;
    2ce2:	0731                	addi	a4,a4,12
      input[index + plane] = can_castle ? 8u : 4u;
    2ce4:	4791                	li	a5,4
          type == CHESS_KING && (board->flags & rights) != 0;
    2ce6:	11c58163          	beq	a1,t3,2de8 <MINA_get_score+0x194>
      input[index + plane] = can_castle ? 8u : 4u;
    2cea:	cef60823          	sb	a5,-784(a2)
    for (unsigned file = 0; file < BOARD_SIZE; ++file) {
    2cee:	0531                	addi	a0,a0,12
    2cf0:	fb1698e3          	bne	a3,a7,2ca0 <MINA_get_score+0x4c>
  for (unsigned rank = 0; rank < BOARD_SIZE; ++rank) {
    2cf4:	0e85                	addi	t4,t4,1
    2cf6:	f8de98e3          	bne	t4,a3,2c86 <MINA_get_score+0x32>
  encode_board(board, input);

  NPU_HALT();
    2cfa:	400007b7          	lui	a5,0x40000
    2cfe:	0007a023          	sw	zero,0(a5) # 40000000 <_stack_top+0x2fff0000>
  while (!NPU_IS_HALTED()) {
    2d02:	00478713          	addi	a4,a5,4
    2d06:	431c                	lw	a5,0(a4)
    2d08:	8b85                	andi	a5,a5,1
    2d0a:	dff5                	beqz	a5,2d06 <MINA_get_score+0xb2>
    const uint32_t vector_addr = input_base + tile * TILE_VECTORS;
    2d0c:	8441a503          	lw	a0,-1980(gp) # 100005b8 <input_base>
    2d10:	403007b7          	lui	a5,0x40300
    2d14:	0791                	addi	a5,a5,4 # 40300004 <_stack_top+0x302f0004>
    2d16:	050e                	slli	a0,a0,0x3
    2d18:	953e                	add	a0,a0,a5
    2d1a:	00410813          	addi	a6,sp,4
    2d1e:	4891                	li	a7,4
      for (unsigned lane = 0; lane < LANES_PER_WORD; ++lane) {
    2d20:	02000593          	li	a1,32
  for (unsigned tile = 0; tile < INPUT_TILES; ++tile) {
    2d24:	31400313          	li	t1,788
      for (unsigned lane = 0; lane < LANES_PER_WORD; ++lane) {
    2d28:	ffc80693          	addi	a3,a6,-4
    const uint32_t vector_addr = input_base + tile * TILE_VECTORS;
    2d2c:	4781                	li	a5,0
      uint32_t packed = 0;
    2d2e:	4601                	li	a2,0
        packed |= (uint32_t)input[index] << (8u * lane);
    2d30:	0006c703          	lbu	a4,0(a3)
      for (unsigned lane = 0; lane < LANES_PER_WORD; ++lane) {
    2d34:	0685                	addi	a3,a3,1
        packed |= (uint32_t)input[index] << (8u * lane);
    2d36:	00f71733          	sll	a4,a4,a5
      for (unsigned lane = 0; lane < LANES_PER_WORD; ++lane) {
    2d3a:	07a1                	addi	a5,a5,8
        packed |= (uint32_t)input[index] << (8u * lane);
    2d3c:	8e59                	or	a2,a2,a4
      for (unsigned lane = 0; lane < LANES_PER_WORD; ++lane) {
    2d3e:	feb799e3          	bne	a5,a1,2d30 <MINA_get_score+0xdc>
      sp[vector_addr * WORDS_PER_VECTOR + word] = packed;
    2d42:	fec52e23          	sw	a2,-4(a0)
    2d46:	86c2                	mv	a3,a6
    2d48:	4781                	li	a5,0
      uint32_t packed = 0;
    2d4a:	4601                	li	a2,0
        packed |= (uint32_t)input[index] << (8u * lane);
    2d4c:	0006c703          	lbu	a4,0(a3)
      for (unsigned lane = 0; lane < LANES_PER_WORD; ++lane) {
    2d50:	0685                	addi	a3,a3,1
        packed |= (uint32_t)input[index] << (8u * lane);
    2d52:	00f71733          	sll	a4,a4,a5
      for (unsigned lane = 0; lane < LANES_PER_WORD; ++lane) {
    2d56:	07a1                	addi	a5,a5,8
        packed |= (uint32_t)input[index] << (8u * lane);
    2d58:	8e59                	or	a2,a2,a4
      for (unsigned lane = 0; lane < LANES_PER_WORD; ++lane) {
    2d5a:	feb799e3          	bne	a5,a1,2d4c <MINA_get_score+0xf8>
      sp[vector_addr * WORDS_PER_VECTOR + word] = packed;
    2d5e:	c110                	sw	a2,0(a0)
  for (unsigned tile = 0; tile < INPUT_TILES; ++tile) {
    2d60:	08a1                	addi	a7,a7,8
    2d62:	04050513          	addi	a0,a0,64
    2d66:	0821                	addi	a6,a6,8
    2d68:	fc6890e3          	bne	a7,t1,2d28 <MINA_get_score+0xd4>
  NPU_RESET();
    2d6c:	400007b7          	lui	a5,0x40000
  wait_halted();
  write_input(input);

  MINA_data_ready = false;
    2d70:	84018423          	sb	zero,-1976(gp) # 100005bc <MINA_data_ready>
  NPU_RESET();
    2d74:	4709                	li	a4,2
    2d76:	c398                	sw	a4,0(a5)
  NPU_HALT();
    2d78:	0007a023          	sw	zero,0(a5) # 40000000 <_stack_top+0x2fff0000>
  while (NPU_RESET_BUSY()) {
    2d7c:	00478713          	addi	a4,a5,4
    2d80:	431c                	lw	a5,0(a4)
    2d82:	8ba1                	andi	a5,a5,8
    2d84:	fff5                	bnez	a5,2d80 <MINA_get_score+0x12c>
  while (!NPU_IS_HALTED()) {
    2d86:	40000737          	lui	a4,0x40000
    2d8a:	0711                	addi	a4,a4,4 # 40000004 <_stack_top+0x2fff0004>
    2d8c:	40000637          	lui	a2,0x40000
    2d90:	431c                	lw	a5,0(a4)
    2d92:	8b85                	andi	a5,a5,1
    2d94:	dff5                	beqz	a5,2d90 <MINA_get_score+0x13c>
  NPU_CLEAR_IRQ();
    2d96:	421c                	lw	a5,0(a2)
  reset_halted();
  NPU_START();
    2d98:	4705                	li	a4,1
  NPU_CLEAR_IRQ();
    2d9a:	8ff9                	and	a5,a5,a4
    2d9c:	0087e793          	ori	a5,a5,8
    2da0:	c21c                	sw	a5,0(a2)
  NPU_START();
    2da2:	c218                	sw	a4,0(a2)
  while (!MINA_data_ready) {
    2da4:	8481c783          	lbu	a5,-1976(gp) # 100005bc <MINA_data_ready>
    2da8:	dff5                	beqz	a5,2da4 <MINA_get_score+0x150>
  while (!NPU_IS_HALTED()) {
    2daa:	40000737          	lui	a4,0x40000
    2dae:	0711                	addi	a4,a4,4 # 40000004 <_stack_top+0x2fff0004>
    2db0:	431c                	lw	a5,0(a4)
    2db2:	8b85                	andi	a5,a5,1
    2db4:	dff5                	beqz	a5,2db0 <MINA_get_score+0x15c>
  }

  wait_halted();
  const volatile uint32_t *sp = NPU_SCRATCHPAD_BASE;
  const unsigned raw = sp[output_vector_addr * WORDS_PER_VECTOR] & 0xffu;
    2db6:	8401a783          	lw	a5,-1984(gp) # 100005b4 <output_vector_addr>
    2dba:	40300737          	lui	a4,0x40300
    2dbe:	078e                	slli	a5,a5,0x3
    2dc0:	97ba                	add	a5,a5,a4
    2dc2:	439c                	lw	a5,0(a5)
  const int signed_score = raw < 128u ? (int)raw : (int)raw - 256;
    2dc4:	0807f713          	andi	a4,a5,128
  const unsigned raw = sp[output_vector_addr * WORDS_PER_VECTOR] & 0xffu;
    2dc8:	0ff7f793          	zext.b	a5,a5
  const int signed_score = raw < 128u ? (int)raw : (int)raw - 256;
    2dcc:	c319                	beqz	a4,2dd2 <MINA_get_score+0x17e>
    2dce:	f0078793          	addi	a5,a5,-256
  return signed_score * CP_PER_UNIT;
}
    2dd2:	31c12083          	lw	ra,796(sp)
    2dd6:	31812403          	lw	s0,792(sp)
  return signed_score * CP_PER_UNIT;
    2dda:	00279513          	slli	a0,a5,0x2
    2dde:	953e                	add	a0,a0,a5
}
    2de0:	0506                	slli	a0,a0,0x1
    2de2:	32010113          	addi	sp,sp,800
    2de6:	8082                	ret
          type == CHESS_KING && (board->flags & rights) != 0;
    2de8:	02044783          	lbu	a5,32(s0)
    2dec:	8ff9                	and	a5,a5,a4
      input[index + plane] = can_castle ? 8u : 4u;
    2dee:	00f037b3          	snez	a5,a5
    2df2:	078a                	slli	a5,a5,0x2
    2df4:	0791                	addi	a5,a5,4
    2df6:	bdd5                	j	2cea <MINA_get_score+0x96>

00002df8 <_sbrk>:
/* Newlib uses this to grow or trim the heap. The linker reserves the stack. */
void *_sbrk(ptrdiff_t increment) {
  static uintptr_t heap_end;
  const uintptr_t start = (uintptr_t)_heap_start;
  const uintptr_t limit = (uintptr_t)_heap_limit;
  const uintptr_t previous = heap_end == 0 ? start : heap_end;
    2df8:	84c1a783          	lw	a5,-1972(gp) # 100005c0 <heap_end.0>
    2dfc:	e789                	bnez	a5,2e06 <_sbrk+0xe>
    2dfe:	100077b7          	lui	a5,0x10007
    2e02:	ab078793          	addi	a5,a5,-1360 # 10006ab0 <_ebss>

  if (increment < 0) {
    2e06:	02054363          	bltz	a0,2e2c <_sbrk+0x34>
    const uintptr_t shrink = 0u - (uintptr_t)increment;
    if (shrink <= previous - start) {
      heap_end = previous - shrink;
      return (void *)previous;
    }
  } else if ((uintptr_t)increment <= limit - previous) {
    2e0a:	1000e737          	lui	a4,0x1000e
    2e0e:	00070713          	mv	a4,a4
    2e12:	8f1d                	sub	a4,a4,a5
    2e14:	02a77663          	bgeu	a4,a0,2e40 <_sbrk+0x48>
void *_sbrk(ptrdiff_t increment) {
    2e18:	1141                	addi	sp,sp,-16
    2e1a:	c606                	sw	ra,12(sp)
    heap_end = previous + (uintptr_t)increment;
    return (void *)previous;
  }

  errno = ENOMEM;
    2e1c:	0bf010ef          	jal	46da <__errno>
  return (void *)-1;
}
    2e20:	40b2                	lw	ra,12(sp)
  errno = ENOMEM;
    2e22:	47b1                	li	a5,12
    2e24:	c11c                	sw	a5,0(a0)
  return (void *)-1;
    2e26:	557d                	li	a0,-1
}
    2e28:	0141                	addi	sp,sp,16
    2e2a:	8082                	ret
    if (shrink <= previous - start) {
    2e2c:	10007737          	lui	a4,0x10007
    2e30:	ab070713          	addi	a4,a4,-1360 # 10006ab0 <_ebss>
    2e34:	40e78733          	sub	a4,a5,a4
    const uintptr_t shrink = 0u - (uintptr_t)increment;
    2e38:	40a00633          	neg	a2,a0
    if (shrink <= previous - start) {
    2e3c:	fcc76ee3          	bltu	a4,a2,2e18 <_sbrk+0x20>
    heap_end = previous + (uintptr_t)increment;
    2e40:	953e                	add	a0,a0,a5
    2e42:	84a1a623          	sw	a0,-1972(gp) # 100005c0 <heap_end.0>
    return (void *)previous;
    2e46:	853e                	mv	a0,a5
}
    2e48:	8082                	ret

00002e4a <set_input>:
#include "../include/gpio.h"

void set_input(int gpio_num) { *GPIO_T |= (1 << gpio_num); }
    2e4a:	20003737          	lui	a4,0x20003
    2e4e:	4354                	lw	a3,4(a4)
    2e50:	4785                	li	a5,1
    2e52:	00a797b3          	sll	a5,a5,a0
    2e56:	8fd5                	or	a5,a5,a3
    2e58:	c35c                	sw	a5,4(a4)
    2e5a:	8082                	ret

00002e5c <set_output>:
void set_output(int gpio_num) { *GPIO_T &= ~(1 << gpio_num); }
    2e5c:	20003737          	lui	a4,0x20003
    2e60:	4354                	lw	a3,4(a4)
    2e62:	4785                	li	a5,1
    2e64:	00a797b3          	sll	a5,a5,a0
    2e68:	fff7c793          	not	a5,a5
    2e6c:	8ff5                	and	a5,a5,a3
    2e6e:	c35c                	sw	a5,4(a4)
    2e70:	8082                	ret
	...

00002e74 <init_interrupts>:
int plic_idx_sort[8] = {0, 1, 2, 3, 4, 5, 6, 7};
void (*timer_irq_handler)(void) = NULL;

void init_interrupts(void) {
  // A. Point mtvec to our handler (Direct mode: lowest 2 bits are 00)
  write_csr(mtvec, (unsigned long)trap_handler);
    2e74:	678d                	lui	a5,0x3
    2e76:	f1078793          	addi	a5,a5,-240 # 2f10 <trap_handler>
    2e7a:	30579073          	csrw	mtvec,a5

  // B. Enable Machine External Interrupts in the 'mie' register
  set_csr(mie, MIE_MEIE);
    2e7e:	6785                	lui	a5,0x1
    2e80:	80078793          	addi	a5,a5,-2048 # 800 <start_alpha_beta+0x58>
    2e84:	3047a7f3          	csrrs	a5,mie,a5

  // C. Enable Global Machine Interrupts in the 'mstatus' register
  set_csr(mstatus, MSTATUS_MIE);
    2e88:	300467f3          	csrrsi	a5,mstatus,8
}
    2e8c:	8082                	ret

00002e8e <plic_irq_handler>:
      // Hang indefinitely for debugger attachment
    }
  }
}

void plic_irq_handler(void) {
    2e8e:	7179                	addi	sp,sp,-48

  uint32_t pending = *PLIC_IRQ_PEND;
    2e90:	200007b7          	lui	a5,0x20000
void plic_irq_handler(void) {
    2e94:	c85a                	sw	s6,16(sp)
    2e96:	c65e                	sw	s7,12(sp)
    2e98:	10000b37          	lui	s6,0x10000
  uint32_t pending = *PLIC_IRQ_PEND;
    2e9c:	0047ab83          	lw	s7,4(a5) # 20000004 <_stack_top+0xfff0004>

  for (int i = 0; i < 8; i++) {
    2ea0:	000b0b13          	mv	s6,s6
void plic_irq_handler(void) {
    2ea4:	d04a                	sw	s2,32(sp)
    2ea6:	ca56                	sw	s5,20(sp)
    int current_idx = plic_idx_sort[i];

    if ((pending & (1 << current_idx)) != 0) {
      if (plic_irq_handlers[current_idx] &&
    2ea8:	10006937          	lui	s2,0x10006
          plic_irq_priorities[current_idx] != -1) {
        plic_irq_handlers[current_idx]();

        // THIS ASSUMES THE HANDLER CLEARS THE STATE CAUSING THE INTERRUPT,
        // OTHERWISE THE IRQ WILL TRIGGER AGAIN
        *PLIC_CLAIM_REG = 1 << current_idx;
    2eac:	20000ab7          	lui	s5,0x20000
void plic_irq_handler(void) {
    2eb0:	d226                	sw	s1,36(sp)
    2eb2:	ce4e                	sw	s3,28(sp)
    2eb4:	cc52                	sw	s4,24(sp)
    2eb6:	c462                	sw	s8,8(sp)
    2eb8:	d606                	sw	ra,44(sp)
    2eba:	d422                	sw	s0,40(sp)
    2ebc:	84da                	mv	s1,s6
    2ebe:	020b0a13          	addi	s4,s6,32 # 10000020 <plic_irq_priorities>
      if (plic_irq_handlers[current_idx] &&
    2ec2:	02490913          	addi	s2,s2,36 # 10006024 <plic_irq_handlers>
        *PLIC_CLAIM_REG = 1 << current_idx;
    2ec6:	0aa1                	addi	s5,s5,8 # 20000008 <_stack_top+0xfff0008>
    if ((pending & (1 << current_idx)) != 0) {
    2ec8:	4985                	li	s3,1
      if (plic_irq_handlers[current_idx] &&
    2eca:	5c7d                	li	s8,-1
    int current_idx = plic_idx_sort[i];
    2ecc:	409c                	lw	a5,0(s1)
    if ((pending & (1 << current_idx)) != 0) {
    2ece:	00f99433          	sll	s0,s3,a5
      if (plic_irq_handlers[current_idx] &&
    2ed2:	00279713          	slli	a4,a5,0x2
    if ((pending & (1 << current_idx)) != 0) {
    2ed6:	017477b3          	and	a5,s0,s7
      if (plic_irq_handlers[current_idx] &&
    2eda:	00e906b3          	add	a3,s2,a4
    if ((pending & (1 << current_idx)) != 0) {
    2ede:	cb91                	beqz	a5,2ef2 <plic_irq_handler+0x64>
      if (plic_irq_handlers[current_idx] &&
    2ee0:	429c                	lw	a5,0(a3)
          plic_irq_priorities[current_idx] != -1) {
    2ee2:	975a                	add	a4,a4,s6
      if (plic_irq_handlers[current_idx] &&
    2ee4:	c799                	beqz	a5,2ef2 <plic_irq_handler+0x64>
    2ee6:	5318                	lw	a4,32(a4)
    2ee8:	01870563          	beq	a4,s8,2ef2 <plic_irq_handler+0x64>
        plic_irq_handlers[current_idx]();
    2eec:	9782                	jalr	a5
        *PLIC_CLAIM_REG = 1 << current_idx;
    2eee:	008aa023          	sw	s0,0(s5)
  for (int i = 0; i < 8; i++) {
    2ef2:	0491                	addi	s1,s1,4
    2ef4:	fd449ce3          	bne	s1,s4,2ecc <plic_irq_handler+0x3e>
      }
    }
  }
}
    2ef8:	50b2                	lw	ra,44(sp)
    2efa:	5422                	lw	s0,40(sp)
    2efc:	5492                	lw	s1,36(sp)
    2efe:	5902                	lw	s2,32(sp)
    2f00:	49f2                	lw	s3,28(sp)
    2f02:	4a62                	lw	s4,24(sp)
    2f04:	4ad2                	lw	s5,20(sp)
    2f06:	4b42                	lw	s6,16(sp)
    2f08:	4bb2                	lw	s7,12(sp)
    2f0a:	4c22                	lw	s8,8(sp)
    2f0c:	6145                	addi	sp,sp,48
    2f0e:	8082                	ret

00002f10 <trap_handler>:
void __attribute__((interrupt("machine"), aligned(4))) trap_handler(void) {
    2f10:	7171                	addi	sp,sp,-176
    2f12:	d706                	sw	ra,172(sp)
    2f14:	d516                	sw	t0,168(sp)
    2f16:	003022f3          	frcsr	t0
    2f1a:	d316                	sw	t0,164(sp)
    2f1c:	d11a                	sw	t1,160(sp)
    2f1e:	cf1e                	sw	t2,156(sp)
    2f20:	cd22                	sw	s0,152(sp)
    2f22:	cb26                	sw	s1,148(sp)
    2f24:	c92a                	sw	a0,144(sp)
    2f26:	c72e                	sw	a1,140(sp)
    2f28:	c532                	sw	a2,136(sp)
    2f2a:	c336                	sw	a3,132(sp)
    2f2c:	c13a                	sw	a4,128(sp)
    2f2e:	debe                	sw	a5,124(sp)
    2f30:	dcc2                	sw	a6,120(sp)
    2f32:	dac6                	sw	a7,116(sp)
    2f34:	d8ca                	sw	s2,112(sp)
    2f36:	d6ce                	sw	s3,108(sp)
    2f38:	d4f2                	sw	t3,104(sp)
    2f3a:	d2f6                	sw	t4,100(sp)
    2f3c:	d0fa                	sw	t5,96(sp)
    2f3e:	cefe                	sw	t6,92(sp)
    2f40:	e682                	fsw	ft0,76(sp)
    2f42:	e486                	fsw	ft1,72(sp)
    2f44:	e28a                	fsw	ft2,68(sp)
    2f46:	e08e                	fsw	ft3,64(sp)
    2f48:	fe12                	fsw	ft4,60(sp)
    2f4a:	fc16                	fsw	ft5,56(sp)
    2f4c:	fa1a                	fsw	ft6,52(sp)
    2f4e:	f81e                	fsw	ft7,48(sp)
    2f50:	f62a                	fsw	fa0,44(sp)
    2f52:	f42e                	fsw	fa1,40(sp)
    2f54:	f232                	fsw	fa2,36(sp)
    2f56:	f036                	fsw	fa3,32(sp)
    2f58:	ee3a                	fsw	fa4,28(sp)
    2f5a:	ec3e                	fsw	fa5,24(sp)
    2f5c:	ea42                	fsw	fa6,20(sp)
    2f5e:	e846                	fsw	fa7,16(sp)
    2f60:	e672                	fsw	ft8,12(sp)
    2f62:	e476                	fsw	ft9,8(sp)
    2f64:	e27a                	fsw	ft10,4(sp)
    2f66:	e07e                	fsw	ft11,0(sp)
  unsigned long cause = read_csr(mcause);
    2f68:	34202473          	csrr	s0,mcause
  if ((long)cause < 0) {
    2f6c:	06045963          	bgez	s0,2fde <trap_handler+0xce>
    unsigned long exception_code = cause & ~(1UL << (sizeof(long) * 8 - 1));
    2f70:	00141793          	slli	a5,s0,0x1
    2f74:	8385                	srli	a5,a5,0x1
    if (exception_code == IRQ_M_EXT) {
    2f76:	472d                	li	a4,11
    2f78:	0ce78f63          	beq	a5,a4,3056 <trap_handler+0x146>
    } else if (exception_code == IRQ_M_TIMER) {
    2f7c:	471d                	li	a4,7
    2f7e:	0ce78e63          	beq	a5,a4,305a <trap_handler+0x14a>
}
    2f82:	50ba                	lw	ra,172(sp)
    2f84:	529a                	lw	t0,164(sp)
    2f86:	00329073          	fscsr	t0
    2f8a:	446a                	lw	s0,152(sp)
    2f8c:	52aa                	lw	t0,168(sp)
    2f8e:	530a                	lw	t1,160(sp)
    2f90:	43fa                	lw	t2,156(sp)
    2f92:	44da                	lw	s1,148(sp)
    2f94:	454a                	lw	a0,144(sp)
    2f96:	45ba                	lw	a1,140(sp)
    2f98:	462a                	lw	a2,136(sp)
    2f9a:	469a                	lw	a3,132(sp)
    2f9c:	470a                	lw	a4,128(sp)
    2f9e:	57f6                	lw	a5,124(sp)
    2fa0:	5866                	lw	a6,120(sp)
    2fa2:	58d6                	lw	a7,116(sp)
    2fa4:	5946                	lw	s2,112(sp)
    2fa6:	59b6                	lw	s3,108(sp)
    2fa8:	5e26                	lw	t3,104(sp)
    2faa:	5e96                	lw	t4,100(sp)
    2fac:	5f06                	lw	t5,96(sp)
    2fae:	4ff6                	lw	t6,92(sp)
    2fb0:	6036                	flw	ft0,76(sp)
    2fb2:	60a6                	flw	ft1,72(sp)
    2fb4:	6116                	flw	ft2,68(sp)
    2fb6:	6186                	flw	ft3,64(sp)
    2fb8:	7272                	flw	ft4,60(sp)
    2fba:	72e2                	flw	ft5,56(sp)
    2fbc:	7352                	flw	ft6,52(sp)
    2fbe:	73c2                	flw	ft7,48(sp)
    2fc0:	7532                	flw	fa0,44(sp)
    2fc2:	75a2                	flw	fa1,40(sp)
    2fc4:	7612                	flw	fa2,36(sp)
    2fc6:	7682                	flw	fa3,32(sp)
    2fc8:	6772                	flw	fa4,28(sp)
    2fca:	67e2                	flw	fa5,24(sp)
    2fcc:	6852                	flw	fa6,20(sp)
    2fce:	68c2                	flw	fa7,16(sp)
    2fd0:	6e32                	flw	ft8,12(sp)
    2fd2:	6ea2                	flw	ft9,8(sp)
    2fd4:	6f12                	flw	ft10,4(sp)
    2fd6:	6f82                	flw	ft11,0(sp)
    2fd8:	614d                	addi	sp,sp,176
    2fda:	30200073          	mret
    uart_polled_puts("\r\n\r\n=== CPU EXCEPTION / CRASH DETECTED ===\r\n");
    2fde:	6515                	lui	a0,0x5
    2fe0:	70050513          	addi	a0,a0,1792 # 5700 <king.2+0x144>
    2fe4:	149000ef          	jal	392c <uart_polled_puts>
    uart_print_hex("mcause: 0x", (uint32_t)cause);
    2fe8:	6515                	lui	a0,0x5
    2fea:	85a2                	mv	a1,s0
    2fec:	73050513          	addi	a0,a0,1840 # 5730 <king.2+0x174>
    2ff0:	161000ef          	jal	3950 <uart_print_hex>
    uart_print_hex("mepc  : 0x", (uint32_t)read_csr(mepc));
    2ff4:	341025f3          	csrr	a1,mepc
    2ff8:	6515                	lui	a0,0x5
    2ffa:	73c50513          	addi	a0,a0,1852 # 573c <king.2+0x180>
    2ffe:	153000ef          	jal	3950 <uart_print_hex>
    uart_print_hex("mtval : 0x", (uint32_t)read_csr(mtval));
    3002:	343025f3          	csrr	a1,mtval
    3006:	6515                	lui	a0,0x5
    3008:	74850513          	addi	a0,a0,1864 # 5748 <king.2+0x18c>
    300c:	145000ef          	jal	3950 <uart_print_hex>
    uart_polled_puts("--- Stack Backtrace Search ---\r\n");
    3010:	6515                	lui	a0,0x5
    while (stack_ptr < stack_top_ptr) {
    3012:	100104b7          	lui	s1,0x10010
    uart_polled_puts("--- Stack Backtrace Search ---\r\n");
    3016:	75450513          	addi	a0,a0,1876 # 5754 <king.2+0x198>
    while (stack_ptr < stack_top_ptr) {
    301a:	00048493          	mv	s1,s1
    uart_polled_puts("--- Stack Backtrace Search ---\r\n");
    301e:	10f000ef          	jal	392c <uart_polled_puts>
    while (stack_ptr < stack_top_ptr) {
    3022:	02917463          	bgeu	sp,s1,304a <trap_handler+0x13a>
    3026:	6795                	lui	a5,0x5
        uart_print_hex("  from instruction addr: 0x", val);
    3028:	77878993          	addi	s3,a5,1912 # 5778 <king.2+0x1bc>
    302c:	840a                	mv	s0,sp
      if (val >= 0x00000000 && val < 0x00004000) {
    302e:	6911                	lui	s2,0x4
    3030:	a021                	j	3038 <trap_handler+0x128>
    while (stack_ptr < stack_top_ptr) {
    3032:	0411                	addi	s0,s0,4
    3034:	00947b63          	bgeu	s0,s1,304a <trap_handler+0x13a>
      uint32_t val = *stack_ptr;
    3038:	400c                	lw	a1,0(s0)
      if (val >= 0x00000000 && val < 0x00004000) {
    303a:	ff25fce3          	bgeu	a1,s2,3032 <trap_handler+0x122>
        uart_print_hex("  from instruction addr: 0x", val);
    303e:	854e                	mv	a0,s3
    while (stack_ptr < stack_top_ptr) {
    3040:	0411                	addi	s0,s0,4
        uart_print_hex("  from instruction addr: 0x", val);
    3042:	10f000ef          	jal	3950 <uart_print_hex>
    while (stack_ptr < stack_top_ptr) {
    3046:	fe9469e3          	bltu	s0,s1,3038 <trap_handler+0x128>
    uart_polled_puts("System halted.\r\n");
    304a:	6515                	lui	a0,0x5
    304c:	79450513          	addi	a0,a0,1940 # 5794 <king.2+0x1d8>
    3050:	0dd000ef          	jal	392c <uart_polled_puts>
    while (1) {
    3054:	a001                	j	3054 <trap_handler+0x144>
      plic_irq_handler();
    3056:	3d25                	jal	2e8e <plic_irq_handler>
    3058:	b72d                	j	2f82 <trap_handler+0x72>
      if (timer_irq_handler) {
    305a:	8501a783          	lw	a5,-1968(gp) # 100005c4 <timer_irq_handler>
    305e:	f20782e3          	beqz	a5,2f82 <trap_handler+0x72>
        timer_irq_handler();
    3062:	9782                	jalr	a5
    3064:	bf39                	j	2f82 <trap_handler+0x72>

00003066 <resort_by_prior>:
  *PLIC_IRQ_ACTV |= actv_mask;

  resort_by_prior();
}

void resort_by_prior() {
    3066:	1141                	addi	sp,sp,-16

  for (int i = 0; i < 8; i++) {
    plic_idx_sort[i] = i;
    3068:	100007b7          	lui	a5,0x10000
    306c:	00078793          	mv	a5,a5
void resort_by_prior() {
    3070:	c622                	sw	s0,12(sp)
    3072:	c426                	sw	s1,8(sp)
    3074:	c24a                	sw	s2,4(sp)
    3076:	c04e                	sw	s3,0(sp)
    plic_idx_sort[i] = i;
    3078:	4709                	li	a4,2
    307a:	c798                	sw	a4,8(a5)
    307c:	470d                	li	a4,3
    307e:	c7d8                	sw	a4,12(a5)
    3080:	4711                	li	a4,4
    3082:	cb98                	sw	a4,16(a5)
    3084:	4715                	li	a4,5
    3086:	cbd8                	sw	a4,20(a5)
    3088:	4719                	li	a4,6
    308a:	cf98                	sw	a4,24(a5)
  }

  // 19-Comparator Sorting Network for N=8
  // Layer 1
  CS(0, 1);
    308c:	0207a283          	lw	t0,32(a5) # 10000020 <plic_irq_priorities>
    plic_idx_sort[i] = i;
    3090:	471d                	li	a4,7
  CS(0, 1);
    3092:	53c4                	lw	s1,36(a5)
    plic_idx_sort[i] = i;
    3094:	cfd8                	sw	a4,28(a5)
    3096:	4705                	li	a4,1
    3098:	0007a023          	sw	zero,0(a5)
    309c:	c3d8                	sw	a4,4(a5)
  CS(0, 1);
    309e:	8eba                	mv	t4,a4
    30a0:	4401                	li	s0,0
    30a2:	0092da63          	bge	t0,s1,30b6 <resort_by_prior+0x50>
    30a6:	8696                	mv	a3,t0
    30a8:	c398                	sw	a4,0(a5)
    30aa:	82a6                	mv	t0,s1
    30ac:	0007a223          	sw	zero,4(a5)
    30b0:	84b6                	mv	s1,a3
    30b2:	843a                	mv	s0,a4
    30b4:	4e81                	li	t4,0
  CS(2, 3);
    30b6:	578c                	lw	a1,40(a5)
    30b8:	57d8                	lw	a4,44(a5)
    30ba:	4f0d                	li	t5,3
    30bc:	4809                	li	a6,2
    30be:	00e5db63          	bge	a1,a4,30d4 <resort_by_prior+0x6e>
    30c2:	86ae                	mv	a3,a1
    30c4:	01e7a423          	sw	t5,8(a5)
    30c8:	0107a623          	sw	a6,12(a5)
    30cc:	85ba                	mv	a1,a4
    30ce:	8f42                	mv	t5,a6
    30d0:	8736                	mv	a4,a3
    30d2:	480d                	li	a6,3
  CS(4, 5);
    30d4:	5b94                	lw	a3,48(a5)
    30d6:	5bd0                	lw	a2,52(a5)
    30d8:	4e15                	li	t3,5
    30da:	4311                	li	t1,4
    30dc:	00c6db63          	bge	a3,a2,30f2 <resort_by_prior+0x8c>
    30e0:	8536                	mv	a0,a3
    30e2:	01c7a823          	sw	t3,16(a5)
    30e6:	0067aa23          	sw	t1,20(a5)
    30ea:	86b2                	mv	a3,a2
    30ec:	8e1a                	mv	t3,t1
    30ee:	862a                	mv	a2,a0
    30f0:	4315                	li	t1,5
  CS(6, 7);
    30f2:	5f88                	lw	a0,56(a5)
    30f4:	03c7af83          	lw	t6,60(a5)
    30f8:	439d                	li	t2,7
    30fa:	4899                	li	a7,6
    30fc:	01f55b63          	bge	a0,t6,3112 <resort_by_prior+0xac>
    3100:	892a                	mv	s2,a0
    3102:	0077ac23          	sw	t2,24(a5)
    3106:	0117ae23          	sw	a7,28(a5)
    310a:	857e                	mv	a0,t6
    310c:	83c6                	mv	t2,a7
    310e:	8fca                	mv	t6,s2
    3110:	489d                	li	a7,7
  // Layer 2
  CS(0, 2);
    3112:	00b2db63          	bge	t0,a1,3128 <resort_by_prior+0xc2>
    3116:	89ae                	mv	s3,a1
    3118:	8942                	mv	s2,a6
    311a:	0107a023          	sw	a6,0(a5)
    311e:	c780                	sw	s0,8(a5)
    3120:	8596                	mv	a1,t0
    3122:	8822                	mv	a6,s0
    3124:	82ce                	mv	t0,s3
    3126:	844a                	mv	s0,s2
  CS(1, 3);
    3128:	00e4dc63          	bge	s1,a4,3140 <resort_by_prior+0xda>
    312c:	89a6                	mv	s3,s1
    312e:	8976                	mv	s2,t4
    3130:	01d7a623          	sw	t4,12(a5)
    3134:	01e7a223          	sw	t5,4(a5)
    3138:	84ba                	mv	s1,a4
    313a:	8efa                	mv	t4,t5
    313c:	874e                	mv	a4,s3
    313e:	8f4a                	mv	t5,s2
  CS(4, 6);
    3140:	00a6dc63          	bge	a3,a0,3158 <resort_by_prior+0xf2>
    3144:	89aa                	mv	s3,a0
    3146:	8946                	mv	s2,a7
    3148:	0117a823          	sw	a7,16(a5)
    314c:	0067ac23          	sw	t1,24(a5)
    3150:	8536                	mv	a0,a3
    3152:	889a                	mv	a7,t1
    3154:	86ce                	mv	a3,s3
    3156:	834a                	mv	t1,s2
  CS(5, 7);
    3158:	01f65c63          	bge	a2,t6,3170 <resort_by_prior+0x10a>
    315c:	89b2                	mv	s3,a2
    315e:	8972                	mv	s2,t3
    3160:	01c7ae23          	sw	t3,28(a5)
    3164:	0077aa23          	sw	t2,20(a5)
    3168:	867e                	mv	a2,t6
    316a:	8e1e                	mv	t3,t2
    316c:	8fce                	mv	t6,s3
    316e:	83ca                	mv	t2,s2
  // Layer 3
  CS(1, 2);
    3170:	00b4dc63          	bge	s1,a1,3188 <resort_by_prior+0x122>
    3174:	89a6                	mv	s3,s1
    3176:	8976                	mv	s2,t4
    3178:	01d7a423          	sw	t4,8(a5)
    317c:	0107a223          	sw	a6,4(a5)
    3180:	84ae                	mv	s1,a1
    3182:	8ec2                	mv	t4,a6
    3184:	85ce                	mv	a1,s3
    3186:	884a                	mv	a6,s2
  CS(5, 6);
    3188:	00a65c63          	bge	a2,a0,31a0 <resort_by_prior+0x13a>
    318c:	89b2                	mv	s3,a2
    318e:	8972                	mv	s2,t3
    3190:	01c7ac23          	sw	t3,24(a5)
    3194:	0117aa23          	sw	a7,20(a5)
    3198:	862a                	mv	a2,a0
    319a:	8e46                	mv	t3,a7
    319c:	854e                	mv	a0,s3
    319e:	88ca                	mv	a7,s2
  CS(0, 4);
    31a0:	00d2d763          	bge	t0,a3,31ae <resort_by_prior+0x148>
    31a4:	0067a023          	sw	t1,0(a5)
    31a8:	cb80                	sw	s0,16(a5)
    31aa:	8696                	mv	a3,t0
    31ac:	8322                	mv	t1,s0
  CS(3, 7);
    31ae:	01f75863          	bge	a4,t6,31be <resort_by_prior+0x158>
    31b2:	01e7ae23          	sw	t5,28(a5)
    31b6:	0077a623          	sw	t2,12(a5)
    31ba:	877e                	mv	a4,t6
    31bc:	8f1e                	mv	t5,t2
  // Layer 4
  CS(1, 5);
    31be:	00c4dc63          	bge	s1,a2,31d6 <resort_by_prior+0x170>
    31c2:	82a6                	mv	t0,s1
    31c4:	8ff6                	mv	t6,t4
    31c6:	01d7aa23          	sw	t4,20(a5)
    31ca:	01c7a223          	sw	t3,4(a5)
    31ce:	84b2                	mv	s1,a2
    31d0:	8ef2                	mv	t4,t3
    31d2:	8616                	mv	a2,t0
    31d4:	8e7e                	mv	t3,t6
  CS(2, 6);
    31d6:	00a5dc63          	bge	a1,a0,31ee <resort_by_prior+0x188>
    31da:	82aa                	mv	t0,a0
    31dc:	8fc6                	mv	t6,a7
    31de:	0117a423          	sw	a7,8(a5)
    31e2:	0107ac23          	sw	a6,24(a5)
    31e6:	852e                	mv	a0,a1
    31e8:	88c2                	mv	a7,a6
    31ea:	8596                	mv	a1,t0
    31ec:	887e                	mv	a6,t6
  // Layer 5
  CS(1, 4);
    31ee:	00d4d863          	bge	s1,a3,31fe <resort_by_prior+0x198>
    31f2:	0067a223          	sw	t1,4(a5)
    31f6:	01d7a823          	sw	t4,16(a5)
    31fa:	86a6                	mv	a3,s1
    31fc:	8376                	mv	t1,t4
  CS(3, 6);
    31fe:	00a75863          	bge	a4,a0,320e <resort_by_prior+0x1a8>
    3202:	01e7ac23          	sw	t5,24(a5)
    3206:	0117a623          	sw	a7,12(a5)
    320a:	872a                	mv	a4,a0
    320c:	8f46                	mv	t5,a7
  // Layer 6
  CS(2, 4);
    320e:	00d5d863          	bge	a1,a3,321e <resort_by_prior+0x1b8>
    3212:	0067a423          	sw	t1,8(a5)
    3216:	0107a823          	sw	a6,16(a5)
    321a:	86ae                	mv	a3,a1
    321c:	8342                	mv	t1,a6
  CS(3, 5);
    321e:	00c75863          	bge	a4,a2,322e <resort_by_prior+0x1c8>
    3222:	01e7aa23          	sw	t5,20(a5)
    3226:	01c7a623          	sw	t3,12(a5)
    322a:	8732                	mv	a4,a2
    322c:	8f72                	mv	t5,t3
  // Layer 7
  CS(3, 4);
    322e:	00d75663          	bge	a4,a3,323a <resort_by_prior+0x1d4>
    3232:	0067a623          	sw	t1,12(a5)
    3236:	01e7a823          	sw	t5,16(a5)
}
    323a:	4432                	lw	s0,12(sp)
    323c:	44a2                	lw	s1,8(sp)
    323e:	4912                	lw	s2,4(sp)
    3240:	4982                	lw	s3,0(sp)
    3242:	0141                	addi	sp,sp,16
    3244:	8082                	ret

00003246 <reg_irq_handler>:
  *PLIC_IRQ_ACTV |= actv_mask;
    3246:	200008b7          	lui	a7,0x20000
    324a:	0008a803          	lw	a6,0(a7) # 20000000 <_stack_top+0xfff0000>
  plic_irq_handlers[arr_idx] = _plic_irq_handler;
    324e:	10006737          	lui	a4,0x10006
  plic_irq_priorities[arr_idx] = priority;
    3252:	100007b7          	lui	a5,0x10000
  plic_irq_handlers[arr_idx] = _plic_irq_handler;
    3256:	068a                	slli	a3,a3,0x2
    3258:	02470713          	addi	a4,a4,36 # 10006024 <plic_irq_handlers>
  plic_irq_priorities[arr_idx] = priority;
    325c:	00078793          	mv	a5,a5
  plic_irq_handlers[arr_idx] = _plic_irq_handler;
    3260:	9736                	add	a4,a4,a3
  plic_irq_priorities[arr_idx] = priority;
    3262:	97b6                	add	a5,a5,a3
  plic_irq_handlers[arr_idx] = _plic_irq_handler;
    3264:	c308                	sw	a0,0(a4)
  plic_irq_priorities[arr_idx] = priority;
    3266:	d38c                	sw	a1,32(a5)
  *PLIC_IRQ_ACTV |= actv_mask;
    3268:	00c86833          	or	a6,a6,a2
    326c:	0108a023          	sw	a6,0(a7)
  resort_by_prior();
    3270:	bbdd                	j	3066 <resort_by_prior>

00003272 <reg_timer_irq>:

void reg_timer_irq(void (*_timer_irq_handler)(void)) {
  timer_irq_handler = _timer_irq_handler;
    3272:	84a1a823          	sw	a0,-1968(gp) # 100005c4 <timer_irq_handler>
}
    3276:	8082                	ret
    3278:	0001                	nop

0000327a <init_ring_buffer>:
#include "../include/ring_buff.h"

void init_ring_buffer(ring_buffer_t *rb) {
  // No malloc needed! The memory is already allocated as part of the struct.
  rb->head = 0;
    327a:	10050023          	sb	zero,256(a0)
  rb->tail = 0;
    327e:	100500a3          	sb	zero,257(a0)
}
    3282:	8082                	ret

00003284 <reset_ring_buffer>:

void reset_ring_buffer(ring_buffer_t *rb) {
    3284:	10050023          	sb	zero,256(a0)
    3288:	100500a3          	sb	zero,257(a0)
    328c:	8082                	ret

0000328e <insert_rb>:
}

bool insert_rb(ring_buffer_t *rb, char c) {
  // Calculate what the next head position will be.
  // uint8_t naturally wraps from 255 back to 0.
  uint8_t next_head = (uint8_t)(rb->head + 1);
    328e:	10054703          	lbu	a4,256(a0)

  // If the next head hits the tail, the buffer is full.
  // Note: This design sacrifices 1 byte of capacity, holding a max of 255
  // items.
  if (next_head == rb->tail) {
    3292:	10154683          	lbu	a3,257(a0)
  uint8_t next_head = (uint8_t)(rb->head + 1);
    3296:	00170793          	addi	a5,a4,1
    329a:	0ff7f793          	zext.b	a5,a5
  if (next_head == rb->tail) {
    329e:	00f68963          	beq	a3,a5,32b0 <insert_rb+0x22>
    return false;
  }

  rb->buffer[rb->head] = c;
    32a2:	972a                	add	a4,a4,a0
    32a4:	00b70023          	sb	a1,0(a4)
  rb->head = next_head;
    32a8:	10f50023          	sb	a5,256(a0)

  return true;
    32ac:	4505                	li	a0,1
    32ae:	8082                	ret
    return false;
    32b0:	4501                	li	a0,0
}
    32b2:	8082                	ret

000032b4 <pop_rb>:

bool pop_rb(ring_buffer_t *rb, char *c) {
  // If head and tail are at the same position, the buffer is empty.
  if (rb->head == rb->tail) {
    32b4:	10154703          	lbu	a4,257(a0)
    32b8:	10054683          	lbu	a3,256(a0)
bool pop_rb(ring_buffer_t *rb, char *c) {
    32bc:	87aa                	mv	a5,a0
  if (rb->head == rb->tail) {
    32be:	00e68e63          	beq	a3,a4,32da <pop_rb+0x26>
    return false;
  }

  *c = rb->buffer[rb->tail];
    32c2:	972a                	add	a4,a4,a0
    32c4:	00074703          	lbu	a4,0(a4)
  rb->tail = (uint8_t)(rb->tail + 1); // Naturally wraps back to 0

  return true;
    32c8:	4505                	li	a0,1
  *c = rb->buffer[rb->tail];
    32ca:	00e58023          	sb	a4,0(a1)
  rb->tail = (uint8_t)(rb->tail + 1); // Naturally wraps back to 0
    32ce:	1017c703          	lbu	a4,257(a5) # 10000101 <__malloc_av_+0xc1>
    32d2:	972a                	add	a4,a4,a0
    32d4:	10e780a3          	sb	a4,257(a5)
  return true;
    32d8:	8082                	ret
    return false;
    32da:	4501                	li	a0,0
}
    32dc:	8082                	ret

000032de <init_timers>:
#include "../include/timer.h"
#include <stdint.h>

void init_timers() {
    32de:	1141                	addi	sp,sp,-16
    32e0:	c606                	sw	ra,12(sp)

  *TIMER_COMP_PART1 = 0xFFFFFFFF;
    32e2:	20001737          	lui	a4,0x20001
    32e6:	56fd                	li	a3,-1
    32e8:	c714                	sw	a3,8(a4)
  *TIMER_COMP_PART2 = 0xFFFFFFFF;

  reg_timer_irq(master_timer_isr);
    32ea:	650d                	lui	a0,0x3
  *TIMER_COMP_PART2 = 0xFFFFFFFF;
    32ec:	c754                	sw	a3,12(a4)
  reg_timer_irq(master_timer_isr);
    32ee:	52a50513          	addi	a0,a0,1322 # 352a <master_timer_isr>
    32f2:	3741                	jal	3272 <reg_timer_irq>

  set_csr(mie, MIE_MTIE);
    32f4:	08000793          	li	a5,128
    32f8:	3047a7f3          	csrrs	a5,mie,a5
}
    32fc:	40b2                	lw	ra,12(sp)
    32fe:	0141                	addi	sp,sp,16
    3300:	8082                	ret

00003302 <read_time>:

uint64_t read_time() {
  uint32_t lo = *TIMER_CLK_PART1;
    3302:	200017b7          	lui	a5,0x20001
    3306:	4388                	lw	a0,0(a5)

  uint32_t hi = *TIMER_CLK_PART2;

  return (((uint64_t)hi) << 32) | lo;
}
    3308:	43cc                	lw	a1,4(a5)
    330a:	8082                	ret

0000330c <set_compare>:

void set_compare(uint64_t comp) {
  *TIMER_COMP_PART1 = 0xFFFFFFFF;
    330c:	200017b7          	lui	a5,0x20001
    3310:	56fd                	li	a3,-1
    3312:	c794                	sw	a3,8(a5)

  *TIMER_COMP_PART2 = (uint32_t)(comp >> 32);
    3314:	c7cc                	sw	a1,12(a5)

  *TIMER_COMP_PART1 = (uint32_t)comp;
    3316:	c788                	sw	a0,8(a5)
}
    3318:	8082                	ret

0000331a <swap_in_heap>:

void swap_in_heap(int a_i, int b_i) {
  irq_timer_t *temp = timer_heap[a_i];
    331a:	100067b7          	lui	a5,0x10006
    331e:	04878793          	addi	a5,a5,72 # 10006048 <timer_heap>
  timer_heap[a_i] = timer_heap[b_i];
    3322:	058a                	slli	a1,a1,0x2
    3324:	95be                	add	a1,a1,a5
  irq_timer_t *temp = timer_heap[a_i];
    3326:	050a                	slli	a0,a0,0x2
  timer_heap[a_i] = timer_heap[b_i];
    3328:	4194                	lw	a3,0(a1)
  irq_timer_t *temp = timer_heap[a_i];
    332a:	97aa                	add	a5,a5,a0
    332c:	4398                	lw	a4,0(a5)
  timer_heap[a_i] = timer_heap[b_i];
    332e:	c394                	sw	a3,0(a5)
  timer_heap[b_i] = temp;
    3330:	c198                	sw	a4,0(a1)
}
    3332:	8082                	ret

00003334 <min_heapify>:

// first call should be, num_timers, 0
void min_heapify(int sz, int i) {
  int smallest = i;
  int left = 2 * i + 1;
    3334:	00159793          	slli	a5,a1,0x1
  int right = 2 * i + 2;

  if (left < sz &&
      timer_heap[left]->expires_at < timer_heap[smallest]->expires_at) {
    3338:	10006837          	lui	a6,0x10006
  int left = 2 * i + 1;
    333c:	00178693          	addi	a3,a5,1
      timer_heap[left]->expires_at < timer_heap[smallest]->expires_at) {
    3340:	04880813          	addi	a6,a6,72 # 10006048 <timer_heap>
  int right = 2 * i + 2;
    3344:	0789                	addi	a5,a5,2
  if (left < sz &&
    3346:	06a6de63          	bge	a3,a0,33c2 <min_heapify+0x8e>
      timer_heap[left]->expires_at < timer_heap[smallest]->expires_at) {
    334a:	00269713          	slli	a4,a3,0x2
    334e:	00259613          	slli	a2,a1,0x2
    3352:	9742                	add	a4,a4,a6
    3354:	00c80333          	add	t1,a6,a2
    3358:	00072883          	lw	a7,0(a4) # 20001000 <_stack_top+0xfff1000>
    335c:	00032e03          	lw	t3,0(t1)
    3360:	0048a703          	lw	a4,4(a7)
  if (left < sz &&
    3364:	004e2303          	lw	t1,4(t3)
      timer_heap[left]->expires_at < timer_heap[smallest]->expires_at) {
    3368:	0008a883          	lw	a7,0(a7)
  if (left < sz &&
    336c:	00676863          	bltu	a4,t1,337c <min_heapify+0x48>
    3370:	04e31963          	bne	t1,a4,33c2 <min_heapify+0x8e>
    3374:	000e2303          	lw	t1,0(t3)
    3378:	0468f563          	bgeu	a7,t1,33c2 <min_heapify+0x8e>
    smallest = left;
  }

  if (right < sz &&
    337c:	00a7dd63          	bge	a5,a0,3396 <min_heapify+0x62>
      timer_heap[right]->expires_at < timer_heap[smallest]->expires_at) {
    3380:	00279313          	slli	t1,a5,0x2
    3384:	9342                	add	t1,t1,a6
    3386:	00032e03          	lw	t3,0(t1)
  if (right < sz &&
    338a:	004e2303          	lw	t1,4(t3)
    338e:	00e36563          	bltu	t1,a4,3398 <min_heapify+0x64>
    3392:	06e30563          	beq	t1,a4,33fc <min_heapify+0xc8>
    3396:	87b6                	mv	a5,a3
    smallest = right;
  }

  if (smallest != i) {
    3398:	06b78163          	beq	a5,a1,33fa <min_heapify+0xc6>
  timer_heap[a_i] = timer_heap[b_i];
    339c:	00279713          	slli	a4,a5,0x2
    33a0:	9742                	add	a4,a4,a6
  irq_timer_t *temp = timer_heap[a_i];
    33a2:	00c806b3          	add	a3,a6,a2
  timer_heap[a_i] = timer_heap[b_i];
    33a6:	00072883          	lw	a7,0(a4)
  irq_timer_t *temp = timer_heap[a_i];
    33aa:	4290                	lw	a2,0(a3)
    swap_in_heap(i, smallest);
    min_heapify(sz, smallest);
    33ac:	85be                	mv	a1,a5
  timer_heap[a_i] = timer_heap[b_i];
    33ae:	0116a023          	sw	a7,0(a3)
  int left = 2 * i + 1;
    33b2:	00159793          	slli	a5,a1,0x1
    33b6:	00178693          	addi	a3,a5,1
  timer_heap[b_i] = temp;
    33ba:	c310                	sw	a2,0(a4)
  int right = 2 * i + 2;
    33bc:	0789                	addi	a5,a5,2
  if (left < sz &&
    33be:	f8a6c6e3          	blt	a3,a0,334a <min_heapify+0x16>
  if (right < sz &&
    33c2:	00a7c363          	blt	a5,a0,33c8 <min_heapify+0x94>
    33c6:	8082                	ret
      timer_heap[right]->expires_at < timer_heap[smallest]->expires_at) {
    33c8:	00259613          	slli	a2,a1,0x2
    33cc:	00279713          	slli	a4,a5,0x2
    33d0:	00c806b3          	add	a3,a6,a2
    33d4:	9742                	add	a4,a4,a6
    33d6:	0006a303          	lw	t1,0(a3)
    33da:	00072883          	lw	a7,0(a4)
  if (right < sz &&
    33de:	00432683          	lw	a3,4(t1)
    33e2:	0048a703          	lw	a4,4(a7)
    33e6:	fad769e3          	bltu	a4,a3,3398 <min_heapify+0x64>
    33ea:	00e69863          	bne	a3,a4,33fa <min_heapify+0xc6>
    33ee:	00032683          	lw	a3,0(t1)
    33f2:	0008a703          	lw	a4,0(a7)
    33f6:	fad761e3          	bltu	a4,a3,3398 <min_heapify+0x64>
  }
}
    33fa:	8082                	ret
  if (right < sz &&
    33fc:	000e2703          	lw	a4,0(t3)
    3400:	f9176ce3          	bltu	a4,a7,3398 <min_heapify+0x64>
    3404:	87b6                	mv	a5,a3
    3406:	bf49                	j	3398 <min_heapify+0x64>

00003408 <sift_up>:

void sift_up(int i) {
  int parent = (i - 1) / 2;
  while (i > 0 && timer_heap[i]->expires_at < timer_heap[parent]->expires_at) {
    3408:	06a05163          	blez	a0,346a <sift_up+0x62>
    340c:	10006637          	lui	a2,0x10006
    3410:	04860613          	addi	a2,a2,72 # 10006048 <timer_heap>
    3414:	00251793          	slli	a5,a0,0x2
    3418:	97b2                	add	a5,a5,a2
    341a:	0007a303          	lw	t1,0(a5)
  int parent = (i - 1) / 2;
    341e:	fff50713          	addi	a4,a0,-1
    3422:	8705                	srai	a4,a4,0x1
  while (i > 0 && timer_heap[i]->expires_at < timer_heap[parent]->expires_at) {
    3424:	00032e83          	lw	t4,0(t1)
    3428:	00432e03          	lw	t3,4(t1)
    342c:	a809                	j	343e <sift_up+0x36>
  timer_heap[a_i] = timer_heap[b_i];
    342e:	c10c                	sw	a1,0(a0)
  timer_heap[b_i] = temp;
    3430:	0067a023          	sw	t1,0(a5)
    swap_in_heap(i, parent);

    // Move up the tree
    i = parent;
    parent = (i - 1) / 2;
    3434:	96c2                	add	a3,a3,a6
  while (i > 0 && timer_heap[i]->expires_at < timer_heap[parent]->expires_at) {
    3436:	853a                	mv	a0,a4
    3438:	cb0d                	beqz	a4,346a <sift_up+0x62>
    343a:	4016d713          	srai	a4,a3,0x1
    343e:	00271793          	slli	a5,a4,0x2
    3442:	00f606b3          	add	a3,a2,a5
    3446:	428c                	lw	a1,0(a3)
  timer_heap[a_i] = timer_heap[b_i];
    3448:	050a                	slli	a0,a0,0x2
    parent = (i - 1) / 2;
    344a:	fff70813          	addi	a6,a4,-1
  while (i > 0 && timer_heap[i]->expires_at < timer_heap[parent]->expires_at) {
    344e:	0045a883          	lw	a7,4(a1)
  timer_heap[b_i] = temp;
    3452:	87b6                	mv	a5,a3
  timer_heap[a_i] = timer_heap[b_i];
    3454:	9532                	add	a0,a0,a2
    parent = (i - 1) / 2;
    3456:	01f85693          	srli	a3,a6,0x1f
  while (i > 0 && timer_heap[i]->expires_at < timer_heap[parent]->expires_at) {
    345a:	fd1e6ae3          	bltu	t3,a7,342e <sift_up+0x26>
    345e:	01c89663          	bne	a7,t3,346a <sift_up+0x62>
    3462:	0005a883          	lw	a7,0(a1)
    3466:	fd1ee4e3          	bltu	t4,a7,342e <sift_up+0x26>
  }
}
    346a:	8082                	ret

0000346c <_deactivate_timer.part.0>:
  // 1. Mark as inactive so the pool slot can be reused
  timer->active = false;

  // 2. Find the timer in the heap (O(N) search, but MAX_TIMERS is small)
  int heap_idx = -1;
  for (int i = 0; i < num_timers; i++) {
    346c:	8541a683          	lw	a3,-1964(gp) # 100005c8 <num_timers>
  timer->active = false;
    3470:	00050a23          	sb	zero,20(a0)
  for (int i = 0; i < num_timers; i++) {
    3474:	06d05263          	blez	a3,34d8 <_deactivate_timer.part.0+0x6c>
    3478:	10006637          	lui	a2,0x10006
    347c:	04860613          	addi	a2,a2,72 # 10006048 <timer_heap>
    3480:	87b2                	mv	a5,a2
    3482:	4581                	li	a1,0
    3484:	a021                	j	348c <_deactivate_timer.part.0+0x20>
    3486:	0585                	addi	a1,a1,1
    3488:	04d58863          	beq	a1,a3,34d8 <_deactivate_timer.part.0+0x6c>
    if (timer_heap[i] == timer) {
    348c:	4398                	lw	a4,0(a5)
  for (int i = 0; i < num_timers; i++) {
    348e:	0791                	addi	a5,a5,4
    if (timer_heap[i] == timer) {
    3490:	fee51be3          	bne	a0,a4,3486 <_deactivate_timer.part.0+0x1a>
  if (heap_idx == -1) {
    return false; // Timer was active but not in heap (state error)
  }

  // 3. Replace the removed timer with the last timer in the heap
  timer_heap[heap_idx] = timer_heap[num_timers - 1];
    3494:	fff68513          	addi	a0,a3,-1
    3498:	00251793          	slli	a5,a0,0x2
    349c:	97b2                	add	a5,a5,a2
    349e:	4398                	lw	a4,0(a5)
bool _deactivate_timer(irq_timer_t *timer) {
    34a0:	1141                	addi	sp,sp,-16
  timer_heap[heap_idx] = timer_heap[num_timers - 1];
    34a2:	00259793          	slli	a5,a1,0x2
bool _deactivate_timer(irq_timer_t *timer) {
    34a6:	c606                	sw	ra,12(sp)
  timer_heap[heap_idx] = timer_heap[num_timers - 1];
    34a8:	97b2                	add	a5,a5,a2
  num_timers--;
    34aa:	84a1aa23          	sw	a0,-1964(gp) # 100005c8 <num_timers>
  timer_heap[heap_idx] = timer_heap[num_timers - 1];
    34ae:	c398                	sw	a4,0(a5)

  // 4. Restore the heap property
  if (heap_idx < num_timers) {
    34b0:	02a5d663          	bge	a1,a0,34dc <_deactivate_timer.part.0+0x70>
    int parent = (heap_idx - 1) / 2;

    // If the new node is smaller than its parent, it needs to bubble up
    if (heap_idx > 0 &&
    34b4:	c5ad                	beqz	a1,351e <_deactivate_timer.part.0+0xb2>
    int parent = (heap_idx - 1) / 2;
    34b6:	fff58793          	addi	a5,a1,-1
    34ba:	8785                	srai	a5,a5,0x1
        timer_heap[heap_idx]->expires_at < timer_heap[parent]->expires_at) {
    34bc:	078a                	slli	a5,a5,0x2
    34be:	963e                	add	a2,a2,a5
    34c0:	4210                	lw	a2,0(a2)
    if (heap_idx > 0 &&
    34c2:	435c                	lw	a5,4(a4)
    34c4:	4254                	lw	a3,4(a2)
    34c6:	04d7e963          	bltu	a5,a3,3518 <_deactivate_timer.part.0+0xac>
    34ca:	04f68363          	beq	a3,a5,3510 <_deactivate_timer.part.0+0xa4>
      sift_up(heap_idx);
    }
    // Otherwise, it might need to bubble down
    else {
      min_heapify(num_timers, heap_idx);
    34ce:	359d                	jal	3334 <min_heapify>
      set_compare(0xFFFFFFFFFFFFFFFFULL);
    }
  }

  return true;
}
    34d0:	40b2                	lw	ra,12(sp)
  return true;
    34d2:	4505                	li	a0,1
}
    34d4:	0141                	addi	sp,sp,16
    34d6:	8082                	ret
    return false;
    34d8:	4501                	li	a0,0
}
    34da:	8082                	ret
  if (heap_idx == 0 || num_timers == 0) {
    34dc:	ed99                	bnez	a1,34fa <_deactivate_timer.part.0+0x8e>
    if (num_timers > 0) {
    34de:	cd19                	beqz	a0,34fc <_deactivate_timer.part.0+0x90>
      set_compare(timer_heap[0]->expires_at);
    34e0:	4218                	lw	a4,0(a2)
  *TIMER_COMP_PART1 = 0xFFFFFFFF;
    34e2:	200017b7          	lui	a5,0x20001
    34e6:	55fd                	li	a1,-1
      set_compare(timer_heap[0]->expires_at);
    34e8:	4350                	lw	a2,4(a4)
    34ea:	4314                	lw	a3,0(a4)
  *TIMER_COMP_PART1 = 0xFFFFFFFF;
    34ec:	c78c                	sw	a1,8(a5)
  *TIMER_COMP_PART2 = (uint32_t)(comp >> 32);
    34ee:	c7d0                	sw	a2,12(a5)
  *TIMER_COMP_PART1 = (uint32_t)comp;
    34f0:	c794                	sw	a3,8(a5)
}
    34f2:	40b2                	lw	ra,12(sp)
  return true;
    34f4:	4505                	li	a0,1
}
    34f6:	0141                	addi	sp,sp,16
    34f8:	8082                	ret
  if (heap_idx == 0 || num_timers == 0) {
    34fa:	fd65                	bnez	a0,34f2 <_deactivate_timer.part.0+0x86>
  *TIMER_COMP_PART1 = 0xFFFFFFFF;
    34fc:	200017b7          	lui	a5,0x20001
    3500:	577d                	li	a4,-1
    3502:	c798                	sw	a4,8(a5)
}
    3504:	40b2                	lw	ra,12(sp)
  *TIMER_COMP_PART2 = (uint32_t)(comp >> 32);
    3506:	c7d8                	sw	a4,12(a5)
  *TIMER_COMP_PART1 = (uint32_t)comp;
    3508:	c798                	sw	a4,8(a5)
  return true;
    350a:	4505                	li	a0,1
}
    350c:	0141                	addi	sp,sp,16
    350e:	8082                	ret
    if (heap_idx > 0 &&
    3510:	4214                	lw	a3,0(a2)
    3512:	431c                	lw	a5,0(a4)
    3514:	fad7fde3          	bgeu	a5,a3,34ce <_deactivate_timer.part.0+0x62>
      sift_up(heap_idx);
    3518:	852e                	mv	a0,a1
    351a:	35fd                	jal	3408 <sift_up>
  if (heap_idx == 0 || num_timers == 0) {
    351c:	bfd9                	j	34f2 <_deactivate_timer.part.0+0x86>
      min_heapify(num_timers, heap_idx);
    351e:	3d19                	jal	3334 <min_heapify>
  if (heap_idx == 0 || num_timers == 0) {
    3520:	100067b7          	lui	a5,0x10006
    3524:	04878613          	addi	a2,a5,72 # 10006048 <timer_heap>
    3528:	bf65                	j	34e0 <_deactivate_timer.part.0+0x74>

0000352a <master_timer_isr>:

void master_timer_isr() {
    352a:	1101                	addi	sp,sp,-32
    352c:	c452                	sw	s4,8(sp)
  // Loop to handle cases where multiple timers expire at the same time,
  // or if a callback execution delays us past the next timer's expiration.
  while (num_timers > 0 && timer_heap[0]->expires_at <= read_time()) {
    352e:	8541a783          	lw	a5,-1964(gp) # 100005c8 <num_timers>
void master_timer_isr() {
    3532:	ce06                	sw	ra,28(sp)
  while (num_timers > 0 && timer_heap[0]->expires_at <= read_time()) {
    3534:	06f05063          	blez	a5,3594 <master_timer_isr+0x6a>
    3538:	ca26                	sw	s1,20(sp)
    353a:	c84a                	sw	s2,16(sp)
    353c:	100064b7          	lui	s1,0x10006
    3540:	20001937          	lui	s2,0x20001
    3544:	c64e                	sw	s3,12(sp)
    3546:	cc22                	sw	s0,24(sp)
    3548:	c256                	sw	s5,4(sp)
    354a:	04848493          	addi	s1,s1,72 # 10006048 <timer_heap>
    354e:	0911                	addi	s2,s2,4 # 20001004 <_stack_top+0xfff1004>
    3550:	200019b7          	lui	s3,0x20001
    3554:	4080                	lw	s0,0(s1)
  uint32_t lo = *TIMER_CLK_PART1;
    3556:	0009a683          	lw	a3,0(s3) # 20001000 <_stack_top+0xfff1000>
  uint32_t hi = *TIMER_CLK_PART2;
    355a:	00092783          	lw	a5,0(s2)
  while (num_timers > 0 && timer_heap[0]->expires_at <= read_time()) {
    355e:	4058                	lw	a4,4(s0)
    3560:	06e7e263          	bltu	a5,a4,35c4 <master_timer_isr+0x9a>
    3564:	04f70d63          	beq	a4,a5,35be <master_timer_isr+0x94>

    // 1. Get the timer at the top of the heap
    irq_timer_t *top_timer = timer_heap[0];

    // 2. Run the callback function
    if (top_timer->callback_function != NULL) {
    3568:	481c                	lw	a5,16(s0)
    356a:	c391                	beqz	a5,356e <master_timer_isr+0x44>
      // Cast the void* to a function pointer and execute it
      void (*callback)(void) = (void (*)(void))top_timer->callback_function;
      callback();
    356c:	9782                	jalr	a5
    }

    // 3. Handle periodic vs absolute
    if (top_timer->period > 0) {
    356e:	441c                	lw	a5,8(s0)
    3570:	4454                	lw	a3,12(s0)
    3572:	00d7e733          	or	a4,a5,a3
    3576:	e31d                	bnez	a4,359c <master_timer_isr+0x72>
  if (timer == NULL || !timer->active) {
    3578:	01444783          	lbu	a5,20(s0)
    357c:	c399                	beqz	a5,3582 <master_timer_isr+0x58>
  timer->active = false;
    357e:	8522                	mv	a0,s0
    3580:	35f5                	jal	346c <_deactivate_timer.part.0>
  while (num_timers > 0 && timer_heap[0]->expires_at <= read_time()) {
    3582:	8541aa83          	lw	s5,-1964(gp) # 100005c8 <num_timers>
    3586:	fd5047e3          	bgtz	s5,3554 <master_timer_isr+0x2a>
    358a:	4462                	lw	s0,24(sp)
    358c:	44d2                	lw	s1,20(sp)
    358e:	4942                	lw	s2,16(sp)
    3590:	49b2                	lw	s3,12(sp)
    3592:	4a92                	lw	s5,4(sp)
  }

  if (num_timers > 0) {
    set_compare(timer_heap[0]->expires_at);
  }
}
    3594:	40f2                	lw	ra,28(sp)
    3596:	4a22                	lw	s4,8(sp)
    3598:	6105                	addi	sp,sp,32
    359a:	8082                	ret
      top_timer->expires_at += top_timer->period;
    359c:	4018                	lw	a4,0(s0)
    359e:	4050                	lw	a2,4(s0)
      min_heapify(num_timers, 0);
    35a0:	8541aa83          	lw	s5,-1964(gp) # 100005c8 <num_timers>
      top_timer->expires_at += top_timer->period;
    35a4:	97ba                	add	a5,a5,a4
    35a6:	00e7b733          	sltu	a4,a5,a4
    35aa:	96b2                	add	a3,a3,a2
    35ac:	9736                	add	a4,a4,a3
    35ae:	c01c                	sw	a5,0(s0)
    35b0:	c058                	sw	a4,4(s0)
      min_heapify(num_timers, 0);
    35b2:	8556                	mv	a0,s5
    35b4:	4581                	li	a1,0
    35b6:	3bbd                	jal	3334 <min_heapify>
  while (num_timers > 0 && timer_heap[0]->expires_at <= read_time()) {
    35b8:	f9504ee3          	bgtz	s5,3554 <master_timer_isr+0x2a>
    35bc:	b7f9                	j	358a <master_timer_isr+0x60>
    35be:	401c                	lw	a5,0(s0)
    35c0:	faf6f4e3          	bgeu	a3,a5,3568 <master_timer_isr+0x3e>
    set_compare(timer_heap[0]->expires_at);
    35c4:	4098                	lw	a4,0(s1)
  *TIMER_COMP_PART1 = 0xFFFFFFFF;
    35c6:	200017b7          	lui	a5,0x20001
    35ca:	55fd                	li	a1,-1
    set_compare(timer_heap[0]->expires_at);
    35cc:	4350                	lw	a2,4(a4)
    35ce:	4314                	lw	a3,0(a4)
  *TIMER_COMP_PART1 = 0xFFFFFFFF;
    35d0:	c78c                	sw	a1,8(a5)
  *TIMER_COMP_PART2 = (uint32_t)(comp >> 32);
    35d2:	c7d0                	sw	a2,12(a5)
  *TIMER_COMP_PART1 = (uint32_t)comp;
    35d4:	c794                	sw	a3,8(a5)
    35d6:	bf55                	j	358a <master_timer_isr+0x60>

000035d8 <register_isr_periodic>:
  if (num_timers == MAX_TIMERS) {
    35d8:	8541a883          	lw	a7,-1964(gp) # 100005c8 <num_timers>
    35dc:	04000793          	li	a5,64
    35e0:	0af88b63          	beq	a7,a5,3696 <register_isr_periodic+0xbe>
    if (timer_pool[i].active == false) {
    35e4:	10006837          	lui	a6,0x10006
    35e8:	04880813          	addi	a6,a6,72 # 10006048 <timer_heap>
    35ec:	11484783          	lbu	a5,276(a6)
irq_timer_handler register_isr_periodic(uint64_t period, void *cb) {
    35f0:	1101                	addi	sp,sp,-32
    35f2:	ce06                	sw	ra,28(sp)
    if (timer_pool[i].active == false) {
    35f4:	c3dd                	beqz	a5,369a <register_isr_periodic+0xc2>
    35f6:	12c80793          	addi	a5,a6,300
  int i = 0;
    35fa:	4701                	li	a4,0
    if (timer_pool[i].active == false) {
    35fc:	0007c683          	lbu	a3,0(a5) # 20001000 <_stack_top+0xfff1000>
    3600:	07e1                	addi	a5,a5,24
      i++;
    3602:	0705                	addi	a4,a4,1
    if (timer_pool[i].active == false) {
    3604:	fee5                	bnez	a3,35fc <register_isr_periodic+0x24>
  timer_heap[num_timers - 1] = &timer_pool[i];
    3606:	00171793          	slli	a5,a4,0x1
    360a:	00e78333          	add	t1,a5,a4
    360e:	030e                	slli	t1,t1,0x3
    3610:	10080693          	addi	a3,a6,256
    3614:	969a                	add	a3,a3,t1
  timer_pool[i].expires_at = read_time() + period;
    3616:	97ba                	add	a5,a5,a4
  uint32_t lo = *TIMER_CLK_PART1;
    3618:	20001737          	lui	a4,0x20001
    361c:	832a                	mv	t1,a0
  uint32_t hi = *TIMER_CLK_PART2;
    361e:	00470513          	addi	a0,a4,4 # 20001004 <_stack_top+0xfff1004>
  uint32_t lo = *TIMER_CLK_PART1;
    3622:	4318                	lw	a4,0(a4)
  uint32_t hi = *TIMER_CLK_PART2;
    3624:	4108                	lw	a0,0(a0)
  timer_pool[i].active = true;
    3626:	4285                	li	t0,1
  timer_pool[i].expires_at = read_time() + period;
    3628:	00670f33          	add	t5,a4,t1
    362c:	952e                	add	a0,a0,a1
    362e:	00ef3733          	sltu	a4,t5,a4
  timer_heap[num_timers - 1] = &timer_pool[i];
    3632:	00289e13          	slli	t3,a7,0x2
  timer_pool[i].expires_at = read_time() + period;
    3636:	078e                	slli	a5,a5,0x3
    3638:	97c2                	add	a5,a5,a6
    363a:	972a                	add	a4,a4,a0
  timer_heap[num_timers - 1] = &timer_pool[i];
    363c:	9e42                	add	t3,t3,a6
  num_timers++;
    363e:	00588fb3          	add	t6,a7,t0
  sift_up(num_timers - 1);
    3642:	8546                	mv	a0,a7
  timer_pool[i].expires_at = read_time() + period;
    3644:	10e7a223          	sw	a4,260(a5)
    3648:	11e7a023          	sw	t5,256(a5)
  timer_pool[i].period = period;
    364c:	1067a423          	sw	t1,264(a5)
    3650:	10b7a623          	sw	a1,268(a5)
  timer_pool[i].callback_function = cb;
    3654:	10c7a823          	sw	a2,272(a5)
  timer_pool[i].active = true;
    3658:	10578a23          	sb	t0,276(a5)
  timer_heap[num_timers - 1] = &timer_pool[i];
    365c:	00de2023          	sw	a3,0(t3)
    3660:	c636                	sw	a3,12(sp)
  num_timers++;
    3662:	85f1aa23          	sw	t6,-1964(gp) # 100005c8 <num_timers>
  sift_up(num_timers - 1);
    3666:	334d                	jal	3408 <sift_up>
  if (timer_heap[0] == &timer_pool[i]) {
    3668:	100067b7          	lui	a5,0x10006
    366c:	0487a783          	lw	a5,72(a5) # 10006048 <timer_heap>
    3670:	46b2                	lw	a3,12(sp)
    3672:	00d78663          	beq	a5,a3,367e <register_isr_periodic+0xa6>
}
    3676:	40f2                	lw	ra,28(sp)
  return new_handler;
    3678:	8536                	mv	a0,a3
}
    367a:	6105                	addi	sp,sp,32
    367c:	8082                	ret
    set_compare(timer_heap[0]->expires_at);
    367e:	42cc                	lw	a1,4(a3)
    3680:	4290                	lw	a2,0(a3)
  *TIMER_COMP_PART1 = 0xFFFFFFFF;
    3682:	200017b7          	lui	a5,0x20001
    3686:	557d                	li	a0,-1
    3688:	c788                	sw	a0,8(a5)
}
    368a:	40f2                	lw	ra,28(sp)
  *TIMER_COMP_PART2 = (uint32_t)(comp >> 32);
    368c:	c7cc                	sw	a1,12(a5)
  *TIMER_COMP_PART1 = (uint32_t)comp;
    368e:	c790                	sw	a2,8(a5)
  return new_handler;
    3690:	8536                	mv	a0,a3
}
    3692:	6105                	addi	sp,sp,32
    3694:	8082                	ret
    return (irq_timer_handler){};
    3696:	4501                	li	a0,0
}
    3698:	8082                	ret
    if (timer_pool[i].active == false) {
    369a:	10080693          	addi	a3,a6,256
  int i = 0;
    369e:	4701                	li	a4,0
    36a0:	bf9d                	j	3616 <register_isr_periodic+0x3e>

000036a2 <register_isr_abs>:
  if (num_timers == MAX_TIMERS) {
    36a2:	8541a883          	lw	a7,-1964(gp) # 100005c8 <num_timers>
    36a6:	04000793          	li	a5,64
    36aa:	0af88d63          	beq	a7,a5,3764 <register_isr_abs+0xc2>
    if (timer_pool[i].active == false) {
    36ae:	10006837          	lui	a6,0x10006
    36b2:	04880813          	addi	a6,a6,72 # 10006048 <timer_heap>
    36b6:	11484783          	lbu	a5,276(a6)
bool register_isr_abs(uint64_t offset, void *cb) {
    36ba:	1101                	addi	sp,sp,-32
    36bc:	ce06                	sw	ra,28(sp)
    if (timer_pool[i].active == false) {
    36be:	c7cd                	beqz	a5,3768 <register_isr_abs+0xc6>
    36c0:	12c80793          	addi	a5,a6,300
  int i = 0;
    36c4:	4701                	li	a4,0
    if (timer_pool[i].active == false) {
    36c6:	0007c683          	lbu	a3,0(a5) # 20001000 <_stack_top+0xfff1000>
    36ca:	07e1                	addi	a5,a5,24
      i++;
    36cc:	0705                	addi	a4,a4,1
    if (timer_pool[i].active == false) {
    36ce:	fee5                	bnez	a3,36c6 <register_isr_abs+0x24>
  timer_heap[num_timers - 1] = &timer_pool[i];
    36d0:	00171793          	slli	a5,a4,0x1
    36d4:	00e786b3          	add	a3,a5,a4
    36d8:	068e                	slli	a3,a3,0x3
    36da:	10080313          	addi	t1,a6,256
    36de:	9336                	add	t1,t1,a3
  uint32_t lo = *TIMER_CLK_PART1;
    36e0:	200016b7          	lui	a3,0x20001
  timer_pool[i].expires_at = read_time() + offset;
    36e4:	97ba                	add	a5,a5,a4
  uint32_t hi = *TIMER_CLK_PART2;
    36e6:	8736                	mv	a4,a3
  uint32_t lo = *TIMER_CLK_PART1;
    36e8:	4294                	lw	a3,0(a3)
  uint32_t hi = *TIMER_CLK_PART2;
    36ea:	00472e03          	lw	t3,4(a4)
  timer_pool[i].active = true;
    36ee:	4f05                	li	t5,1
  timer_pool[i].expires_at = read_time() + offset;
    36f0:	00a68733          	add	a4,a3,a0
    36f4:	00d736b3          	sltu	a3,a4,a3
    36f8:	00be0533          	add	a0,t3,a1
    36fc:	078e                	slli	a5,a5,0x3
  timer_heap[num_timers - 1] = &timer_pool[i];
    36fe:	00289593          	slli	a1,a7,0x2
  timer_pool[i].expires_at = read_time() + offset;
    3702:	97c2                	add	a5,a5,a6
    3704:	96aa                	add	a3,a3,a0
  timer_heap[num_timers - 1] = &timer_pool[i];
    3706:	95c2                	add	a1,a1,a6
  num_timers++;
    3708:	01e88e33          	add	t3,a7,t5
  sift_up(num_timers - 1);
    370c:	8546                	mv	a0,a7
  timer_pool[i].expires_at = read_time() + offset;
    370e:	10d7a223          	sw	a3,260(a5)
    3712:	10e7a023          	sw	a4,256(a5)
  timer_pool[i].period = 0;
    3716:	1007a423          	sw	zero,264(a5)
    371a:	1007a623          	sw	zero,268(a5)
  timer_pool[i].callback_function = cb;
    371e:	10c7a823          	sw	a2,272(a5)
  timer_pool[i].active = true;
    3722:	11e78a23          	sb	t5,276(a5)
  timer_heap[num_timers - 1] = &timer_pool[i];
    3726:	0065a023          	sw	t1,0(a1)
    372a:	c61a                	sw	t1,12(sp)
  num_timers++;
    372c:	85c1aa23          	sw	t3,-1964(gp) # 100005c8 <num_timers>
  sift_up(num_timers - 1);
    3730:	39e1                	jal	3408 <sift_up>
  if (timer_heap[0] == &timer_pool[i]) {
    3732:	100067b7          	lui	a5,0x10006
    3736:	0487a783          	lw	a5,72(a5) # 10006048 <timer_heap>
    373a:	4332                	lw	t1,12(sp)
    373c:	00678663          	beq	a5,t1,3748 <register_isr_abs+0xa6>
}
    3740:	40f2                	lw	ra,28(sp)
  return true;
    3742:	4505                	li	a0,1
}
    3744:	6105                	addi	sp,sp,32
    3746:	8082                	ret
    set_compare(timer_heap[0]->expires_at);
    3748:	00432603          	lw	a2,4(t1)
    374c:	00032683          	lw	a3,0(t1)
  *TIMER_COMP_PART1 = 0xFFFFFFFF;
    3750:	200017b7          	lui	a5,0x20001
    3754:	55fd                	li	a1,-1
    3756:	c78c                	sw	a1,8(a5)
}
    3758:	40f2                	lw	ra,28(sp)
  *TIMER_COMP_PART2 = (uint32_t)(comp >> 32);
    375a:	c7d0                	sw	a2,12(a5)
  *TIMER_COMP_PART1 = (uint32_t)comp;
    375c:	c794                	sw	a3,8(a5)
  return true;
    375e:	4505                	li	a0,1
}
    3760:	6105                	addi	sp,sp,32
    3762:	8082                	ret
    return false;
    3764:	4501                	li	a0,0
}
    3766:	8082                	ret
    if (timer_pool[i].active == false) {
    3768:	10080313          	addi	t1,a6,256
  int i = 0;
    376c:	4701                	li	a4,0
    376e:	bf8d                	j	36e0 <register_isr_abs+0x3e>

00003770 <deactivate_timer>:
  if (timer == NULL || !timer->active) {
    3770:	c509                	beqz	a0,377a <deactivate_timer+0xa>
    3772:	01454783          	lbu	a5,20(a0)
    3776:	c391                	beqz	a5,377a <deactivate_timer+0xa>
  timer->active = false;
    3778:	b9d5                	j	346c <_deactivate_timer.part.0>
}
    377a:	4501                	li	a0,0
    377c:	8082                	ret

0000377e <_deactivate_timer>:
  if (timer == NULL || !timer->active) {
    377e:	c509                	beqz	a0,3788 <_deactivate_timer+0xa>
    3780:	01454783          	lbu	a5,20(a0)
    3784:	c391                	beqz	a5,3788 <_deactivate_timer+0xa>
  timer->active = false;
    3786:	b1dd                	j	346c <_deactivate_timer.part.0>
}
    3788:	4501                	li	a0,0
    378a:	8082                	ret

0000378c <uart_isr>:
ring_buffer_t rx_buffer;
ring_buffer_t tx_buffer;

// Define the Interrupt Service Routine
void uart_isr(void) {
  uint32_t irq_status = *UART_IRQ_STATUS;
    378c:	200027b7          	lui	a5,0x20002
    3790:	07d1                	addi	a5,a5,20 # 20002014 <_stack_top+0xfff2014>
    3792:	439c                	lw	a5,0(a5)
void uart_isr(void) {
    3794:	7179                	addi	sp,sp,-48
    3796:	d606                	sw	ra,44(sp)

  // Handle Incoming Data
  if (irq_status & IRQ_RX_AVAIL) {
    3798:	0017f713          	andi	a4,a5,1
    379c:	e705                	bnez	a4,37c4 <uart_isr+0x38>
    char c = (char)(*UART_RX_FIFO);
    insert_rb(&rx_buffer, c); // Push to RX buffer
  }

  // Handle Outgoing Data
  if ((irq_status & IRQ_TX_EMPTY) && (*UART_IRQ_EN & IRQ_TX_EMPTY)) {
    379e:	0027f713          	andi	a4,a5,2
    37a2:	c711                	beqz	a4,37ae <uart_isr+0x22>
    37a4:	20002737          	lui	a4,0x20002
    37a8:	4b14                	lw	a3,16(a4)
    37aa:	8a89                	andi	a3,a3,2
    37ac:	ea8d                	bnez	a3,37de <uart_isr+0x52>
      *UART_IRQ_EN &= ~IRQ_TX_EMPTY;
    }
  }

  // Handle Hardware Errors
  if (irq_status & (IRQ_RX_OVERRUN | IRQ_FRAME_ERROR)) {
    37ae:	8bb1                	andi	a5,a5,12
    37b0:	c799                	beqz	a5,37be <uart_isr+0x32>
    *UART_CTRL |= CTRL_CLR_ERRORS; // Clear the hardware error states
    37b2:	200027b7          	lui	a5,0x20002
    37b6:	47d8                	lw	a4,12(a5)
    37b8:	00476713          	ori	a4,a4,4
    37bc:	c7d8                	sw	a4,12(a5)
  }
}
    37be:	50b2                	lw	ra,44(sp)
    37c0:	6145                	addi	sp,sp,48
    37c2:	8082                	ret
    char c = (char)(*UART_RX_FIFO);
    37c4:	200026b7          	lui	a3,0x20002
    37c8:	428c                	lw	a1,0(a3)
    insert_rb(&rx_buffer, c); // Push to RX buffer
    37ca:	10006537          	lui	a0,0x10006
    37ce:	74850513          	addi	a0,a0,1864 # 10006748 <rx_buffer>
    37d2:	0ff5f593          	zext.b	a1,a1
    37d6:	c63e                	sw	a5,12(sp)
    37d8:	3c5d                	jal	328e <insert_rb>
    37da:	47b2                	lw	a5,12(sp)
    37dc:	b7c9                	j	379e <uart_isr+0x12>
    if (pop_rb(&tx_buffer, &c)) {
    37de:	10007537          	lui	a0,0x10007
    37e2:	84c50513          	addi	a0,a0,-1972 # 1000684c <tx_buffer>
    37e6:	01f10593          	addi	a1,sp,31
    37ea:	c63e                	sw	a5,12(sp)
    37ec:	34e1                	jal	32b4 <pop_rb>
    37ee:	20002737          	lui	a4,0x20002
    37f2:	47b2                	lw	a5,12(sp)
    37f4:	0741                	addi	a4,a4,16 # 20002010 <_stack_top+0xfff2010>
    37f6:	c519                	beqz	a0,3804 <uart_isr+0x78>
      *UART_TX_FIFO = (uint8_t)c;
    37f8:	01f14683          	lbu	a3,31(sp)
    37fc:	20002737          	lui	a4,0x20002
    3800:	c354                	sw	a3,4(a4)
    3802:	b775                	j	37ae <uart_isr+0x22>
      *UART_IRQ_EN &= ~IRQ_TX_EMPTY;
    3804:	4314                	lw	a3,0(a4)
    3806:	9af5                	andi	a3,a3,-3
    3808:	c314                	sw	a3,0(a4)
    380a:	b755                	j	37ae <uart_isr+0x22>

0000380c <uart_init>:

// Initialization function (Call this in main!)
void uart_init(void) {
  init_ring_buffer(&rx_buffer);
    380c:	10006537          	lui	a0,0x10006
void uart_init(void) {
    3810:	1141                	addi	sp,sp,-16
  init_ring_buffer(&rx_buffer);
    3812:	74850513          	addi	a0,a0,1864 # 10006748 <rx_buffer>
void uart_init(void) {
    3816:	c606                	sw	ra,12(sp)
  init_ring_buffer(&rx_buffer);
    3818:	348d                	jal	327a <init_ring_buffer>
  init_ring_buffer(&tx_buffer);
    381a:	100067b7          	lui	a5,0x10006
    381e:	74878513          	addi	a0,a5,1864 # 10006748 <rx_buffer>
    3822:	10450513          	addi	a0,a0,260
    3826:	3c91                	jal	327a <init_ring_buffer>

  // Register ISR with the MINA PLIC at priority 1
  reg_UART_irq(uart_isr, 1);
    3828:	4605                	li	a2,1
    382a:	650d                	lui	a0,0x3
    382c:	85b2                	mv	a1,a2
    382e:	78c50513          	addi	a0,a0,1932 # 378c <uart_isr>
    3832:	4681                	li	a3,0
    3834:	3c09                	jal	3246 <reg_irq_handler>

  // Enable the RX interrupt permanently so we never miss incoming data
  *UART_IRQ_EN |= IRQ_RX_AVAIL;
    3836:	200027b7          	lui	a5,0x20002
    383a:	4b98                	lw	a4,16(a5)
}
    383c:	40b2                	lw	ra,12(sp)
  *UART_IRQ_EN |= IRQ_RX_AVAIL;
    383e:	00176713          	ori	a4,a4,1
    3842:	cb98                	sw	a4,16(a5)
}
    3844:	0141                	addi	sp,sp,16
    3846:	8082                	ret

00003848 <uart_putc>:

void uart_putc(char c) {
  // 1. Temporarily disable TX interrupts to check state safely
  *UART_IRQ_EN &= ~IRQ_TX_EMPTY;
    3848:	200027b7          	lui	a5,0x20002
    384c:	4b94                	lw	a3,16(a5)

  // 2. If the software buffer is empty AND the hardware TX FIFO is empty,
  // bypass the software buffer to kickstart the hardware transmission.
  if (tx_buffer.head == tx_buffer.tail && (*UART_STATUS & STATUS_TX_EMPTY)) {
    384e:	10006737          	lui	a4,0x10006
    3852:	74870713          	addi	a4,a4,1864 # 10006748 <rx_buffer>
    3856:	20474583          	lbu	a1,516(a4)
    385a:	20574603          	lbu	a2,517(a4)
  *UART_IRQ_EN &= ~IRQ_TX_EMPTY;
    385e:	ffd6f713          	andi	a4,a3,-3
    3862:	cb98                	sw	a4,16(a5)
  if (tx_buffer.head == tx_buffer.tail && (*UART_STATUS & STATUS_TX_EMPTY)) {
    3864:	04c58463          	beq	a1,a2,38ac <uart_putc+0x64>
void uart_putc(char c) {
    3868:	1141                	addi	sp,sp,-16
    386a:	c422                	sw	s0,8(sp)
    386c:	c04a                	sw	s2,0(sp)
    *UART_IRQ_EN |= IRQ_TX_EMPTY;
  } else {
    // Try to insert while TX IRQ is masked; if the 256-byte buffer is full,
    // re-enable IRQ_TX_EMPTY while waiting so uart_isr() can drain it!
    while (!insert_rb(&tx_buffer, c)) {
      *UART_IRQ_EN |= IRQ_TX_EMPTY;
    386e:	20002437          	lui	s0,0x20002
    3872:	10007937          	lui	s2,0x10007
void uart_putc(char c) {
    3876:	c226                	sw	s1,4(sp)
    3878:	c606                	sw	ra,12(sp)
    387a:	84aa                	mv	s1,a0
    387c:	84c90913          	addi	s2,s2,-1972 # 1000684c <tx_buffer>
      *UART_IRQ_EN |= IRQ_TX_EMPTY;
    3880:	0441                	addi	s0,s0,16 # 20002010 <_stack_top+0xfff2010>
    3882:	a029                	j	388c <uart_putc+0x44>
    3884:	401c                	lw	a5,0(s0)
    3886:	0027e793          	ori	a5,a5,2
    388a:	c01c                	sw	a5,0(s0)
    while (!insert_rb(&tx_buffer, c)) {
    388c:	85a6                	mv	a1,s1
    388e:	854a                	mv	a0,s2
    3890:	3afd                	jal	328e <insert_rb>
    3892:	d96d                	beqz	a0,3884 <uart_putc+0x3c>
    }
    *UART_IRQ_EN |= IRQ_TX_EMPTY;
    3894:	200027b7          	lui	a5,0x20002
    3898:	4b98                	lw	a4,16(a5)
  }
}
    389a:	40b2                	lw	ra,12(sp)
    389c:	4422                	lw	s0,8(sp)
    *UART_IRQ_EN |= IRQ_TX_EMPTY;
    389e:	00276713          	ori	a4,a4,2
    38a2:	cb98                	sw	a4,16(a5)
}
    38a4:	4492                	lw	s1,4(sp)
    38a6:	4902                	lw	s2,0(sp)
    38a8:	0141                	addi	sp,sp,16
    38aa:	8082                	ret
  if (tx_buffer.head == tx_buffer.tail && (*UART_STATUS & STATUS_TX_EMPTY)) {
    38ac:	20002737          	lui	a4,0x20002
    38b0:	0721                	addi	a4,a4,8 # 20002008 <_stack_top+0xfff2008>
    38b2:	4318                	lw	a4,0(a4)
    38b4:	8b11                	andi	a4,a4,4
    38b6:	db4d                	beqz	a4,3868 <uart_putc+0x20>
    *UART_TX_FIFO = (uint8_t)c;
    38b8:	20002737          	lui	a4,0x20002
    38bc:	c348                	sw	a0,4(a4)
    *UART_IRQ_EN |= IRQ_TX_EMPTY;
    38be:	4b98                	lw	a4,16(a5)
    38c0:	00276713          	ori	a4,a4,2
    38c4:	cb98                	sw	a4,16(a5)
    38c6:	8082                	ret

000038c8 <uart_try_getc>:

bool uart_try_getc(char *c) { return pop_rb(&rx_buffer, c); }
    38c8:	85aa                	mv	a1,a0
    38ca:	10006537          	lui	a0,0x10006
    38ce:	74850513          	addi	a0,a0,1864 # 10006748 <rx_buffer>
    38d2:	b2cd                	j	32b4 <pop_rb>

000038d4 <uart_getc>:

char uart_getc(void) {
    38d4:	1101                	addi	sp,sp,-32
    38d6:	cc22                	sw	s0,24(sp)
    38d8:	10006437          	lui	s0,0x10006
    38dc:	ce06                	sw	ra,28(sp)
    38de:	74840413          	addi	s0,s0,1864 # 10006748 <rx_buffer>
bool uart_try_getc(char *c) { return pop_rb(&rx_buffer, c); }
    38e2:	00f10593          	addi	a1,sp,15
    38e6:	8522                	mv	a0,s0
    38e8:	32f1                	jal	32b4 <pop_rb>
  char c;
  // Block only when the software buffer is completely empty
  while (!uart_try_getc(&c)) {
    38ea:	dd65                	beqz	a0,38e2 <uart_getc+0xe>
    // Busy wait until the ISR receives new data
  }
  return c;
}
    38ec:	40f2                	lw	ra,28(sp)
    38ee:	4462                	lw	s0,24(sp)
    38f0:	00f14503          	lbu	a0,15(sp)
    38f4:	6105                	addi	sp,sp,32
    38f6:	8082                	ret

000038f8 <uart_puts>:

void uart_puts(const char *str) {
    38f8:	1141                	addi	sp,sp,-16
    38fa:	c422                	sw	s0,8(sp)
    38fc:	c606                	sw	ra,12(sp)
    38fe:	842a                	mv	s0,a0
  while (*str != '\0') {
    3900:	00054503          	lbu	a0,0(a0)
    3904:	c511                	beqz	a0,3910 <uart_puts+0x18>
    uart_putc(*str);
    3906:	3789                	jal	3848 <uart_putc>
  while (*str != '\0') {
    3908:	00144503          	lbu	a0,1(s0)
    str++;
    390c:	0405                	addi	s0,s0,1
  while (*str != '\0') {
    390e:	fd65                	bnez	a0,3906 <uart_puts+0xe>
  }
}
    3910:	40b2                	lw	ra,12(sp)
    3912:	4422                	lw	s0,8(sp)
    3914:	0141                	addi	sp,sp,16
    3916:	8082                	ret

00003918 <uart_polled_putc>:

void uart_polled_putc(char c) {
  // Wait directly on the hardware status register until TX FIFO is empty
  while (!(*UART_STATUS & STATUS_TX_EMPTY))
    3918:	20002737          	lui	a4,0x20002
    391c:	0721                	addi	a4,a4,8 # 20002008 <_stack_top+0xfff2008>
    391e:	431c                	lw	a5,0(a4)
    3920:	8b91                	andi	a5,a5,4
    3922:	dff5                	beqz	a5,391e <uart_polled_putc+0x6>
    ;
  *UART_TX_FIFO = (uint32_t)c;
    3924:	200027b7          	lui	a5,0x20002
    3928:	c3c8                	sw	a0,4(a5)
}
    392a:	8082                	ret

0000392c <uart_polled_puts>:

void uart_polled_puts(const char *str) {
  while (*str != '\0') {
    392c:	00054683          	lbu	a3,0(a0)
    3930:	ce99                	beqz	a3,394e <uart_polled_puts+0x22>
  while (!(*UART_STATUS & STATUS_TX_EMPTY))
    3932:	20002737          	lui	a4,0x20002
  *UART_TX_FIFO = (uint32_t)c;
    3936:	20002637          	lui	a2,0x20002
  while (!(*UART_STATUS & STATUS_TX_EMPTY))
    393a:	0721                	addi	a4,a4,8 # 20002008 <_stack_top+0xfff2008>
  *UART_TX_FIFO = (uint32_t)c;
    393c:	0611                	addi	a2,a2,4 # 20002004 <_stack_top+0xfff2004>
  while (!(*UART_STATUS & STATUS_TX_EMPTY))
    393e:	431c                	lw	a5,0(a4)
    3940:	8b91                	andi	a5,a5,4
    3942:	dff5                	beqz	a5,393e <uart_polled_puts+0x12>
  *UART_TX_FIFO = (uint32_t)c;
    3944:	c214                	sw	a3,0(a2)
  while (*str != '\0') {
    3946:	00154683          	lbu	a3,1(a0)
    uart_polled_putc(*str);
    str++;
    394a:	0505                	addi	a0,a0,1
  while (*str != '\0') {
    394c:	faed                	bnez	a3,393e <uart_polled_puts+0x12>
  }
}
    394e:	8082                	ret

00003950 <uart_print_hex>:
  while (*str != '\0') {
    3950:	00054683          	lbu	a3,0(a0)

void uart_print_hex(const char *prefix, uint32_t val) {
    3954:	1141                	addi	sp,sp,-16
  while (*str != '\0') {
    3956:	ce99                	beqz	a3,3974 <uart_print_hex+0x24>
  while (!(*UART_STATUS & STATUS_TX_EMPTY))
    3958:	20002737          	lui	a4,0x20002
  *UART_TX_FIFO = (uint32_t)c;
    395c:	20002637          	lui	a2,0x20002
  while (!(*UART_STATUS & STATUS_TX_EMPTY))
    3960:	0721                	addi	a4,a4,8 # 20002008 <_stack_top+0xfff2008>
  *UART_TX_FIFO = (uint32_t)c;
    3962:	0611                	addi	a2,a2,4 # 20002004 <_stack_top+0xfff2004>
  while (!(*UART_STATUS & STATUS_TX_EMPTY))
    3964:	431c                	lw	a5,0(a4)
    3966:	8b91                	andi	a5,a5,4
    3968:	dff5                	beqz	a5,3964 <uart_print_hex+0x14>
  *UART_TX_FIFO = (uint32_t)c;
    396a:	c214                	sw	a3,0(a2)
  while (*str != '\0') {
    396c:	00154683          	lbu	a3,1(a0)
    str++;
    3970:	0505                	addi	a0,a0,1
  while (*str != '\0') {
    3972:	faed                	bnez	a3,3964 <uart_print_hex+0x14>
  uart_polled_puts(prefix);
  char buf[9];
  buf[8] = '\0';
    3974:	00010623          	sb	zero,12(sp)
  for (int i = 7; i >= 0; i--) {
    3978:	005c                	addi	a5,sp,4
    397a:	ffc10513          	addi	a0,sp,-4
    uint32_t nibble = val & 0xF;
    buf[i] = (nibble < 10) ? ('0' + nibble) : ('a' + nibble - 10);
    397e:	4625                	li	a2,9
    uint32_t nibble = val & 0xF;
    3980:	00f5f713          	andi	a4,a1,15
    buf[i] = (nibble < 10) ? ('0' + nibble) : ('a' + nibble - 10);
    3984:	05770693          	addi	a3,a4,87
    3988:	00e66463          	bltu	a2,a4,3990 <uart_print_hex+0x40>
    398c:	03070693          	addi	a3,a4,48
    3990:	00d783a3          	sb	a3,7(a5) # 20002007 <_stack_top+0xfff2007>
  for (int i = 7; i >= 0; i--) {
    3994:	17fd                	addi	a5,a5,-1
    val >>= 4;
    3996:	8191                	srli	a1,a1,0x4
  for (int i = 7; i >= 0; i--) {
    3998:	fef514e3          	bne	a0,a5,3980 <uart_print_hex+0x30>
  while (*str != '\0') {
    399c:	00414683          	lbu	a3,4(sp)
    39a0:	c285                	beqz	a3,39c0 <uart_print_hex+0x70>
  while (!(*UART_STATUS & STATUS_TX_EMPTY))
    39a2:	20002737          	lui	a4,0x20002
  *UART_TX_FIFO = (uint32_t)c;
    39a6:	200025b7          	lui	a1,0x20002
  while (!(*UART_STATUS & STATUS_TX_EMPTY))
    39aa:	0721                	addi	a4,a4,8 # 20002008 <_stack_top+0xfff2008>
  *UART_TX_FIFO = (uint32_t)c;
    39ac:	0591                	addi	a1,a1,4 # 20002004 <_stack_top+0xfff2004>
  while (*str != '\0') {
    39ae:	0050                	addi	a2,sp,4
  while (!(*UART_STATUS & STATUS_TX_EMPTY))
    39b0:	431c                	lw	a5,0(a4)
    39b2:	8b91                	andi	a5,a5,4
    39b4:	dff5                	beqz	a5,39b0 <uart_print_hex+0x60>
  *UART_TX_FIFO = (uint32_t)c;
    39b6:	c194                	sw	a3,0(a1)
  while (*str != '\0') {
    39b8:	00164683          	lbu	a3,1(a2)
    str++;
    39bc:	0605                	addi	a2,a2,1
  while (*str != '\0') {
    39be:	faed                	bnez	a3,39b0 <uart_print_hex+0x60>
  while (!(*UART_STATUS & STATUS_TX_EMPTY))
    39c0:	20002737          	lui	a4,0x20002
    39c4:	0721                	addi	a4,a4,8 # 20002008 <_stack_top+0xfff2008>
    39c6:	431c                	lw	a5,0(a4)
    39c8:	8b91                	andi	a5,a5,4
    39ca:	dff5                	beqz	a5,39c6 <uart_print_hex+0x76>
  *UART_TX_FIFO = (uint32_t)c;
    39cc:	200027b7          	lui	a5,0x20002
    39d0:	46b5                	li	a3,13
    39d2:	c3d4                	sw	a3,4(a5)
  while (!(*UART_STATUS & STATUS_TX_EMPTY))
    39d4:	00878713          	addi	a4,a5,8 # 20002008 <_stack_top+0xfff2008>
    39d8:	431c                	lw	a5,0(a4)
    39da:	8b91                	andi	a5,a5,4
    39dc:	dff5                	beqz	a5,39d8 <uart_print_hex+0x88>
  *UART_TX_FIFO = (uint32_t)c;
    39de:	200027b7          	lui	a5,0x20002
    39e2:	4729                	li	a4,10
    39e4:	c3d8                	sw	a4,4(a5)
  }
  uart_polled_puts(buf);
  uart_polled_puts("\r\n");
}
    39e6:	0141                	addi	sp,sp,16
    39e8:	8082                	ret

000039ea <__udivdi3>:
  DWunion rr;
  UWtype d0, d1, n0, n1, n2;
  UWtype q0, q1;
  UWtype b, bm;

  d0 = dd.s.low;
    39ea:	8732                	mv	a4,a2
  d1 = dd.s.high;
    39ec:	88b6                	mv	a7,a3
  n0 = nn.s.low;
    39ee:	882a                	mv	a6,a0
  n1 = nn.s.high;
    39f0:	832e                	mv	t1,a1
	}
    }

#else /* UDIV_NEEDS_NORMALIZATION */

  if (d1 == 0)
    39f2:	1c069263          	bnez	a3,3bb6 <__udivdi3+0x1cc>
    {
      if (d0 > n1)
    39f6:	6795                	lui	a5,0x5
    39f8:	7c078793          	addi	a5,a5,1984 # 57c0 <__clz_tab>
    39fc:	0ac5fb63          	bgeu	a1,a2,3ab2 <__udivdi3+0xc8>
	{
	  /* 0q = nn / 0D */

	  count_leading_zeros (bm, d0);
    3a00:	66c1                	lui	a3,0x10
    3a02:	08d67e63          	bgeu	a2,a3,3a9e <__udivdi3+0xb4>
    3a06:	10063693          	sltiu	a3,a2,256
    3a0a:	0016b693          	seqz	a3,a3
    3a0e:	068e                	slli	a3,a3,0x3
    3a10:	00d65e33          	srl	t3,a2,a3
    3a14:	97f2                	add	a5,a5,t3
    3a16:	0007c783          	lbu	a5,0(a5)
    3a1a:	97b6                	add	a5,a5,a3

	  if (bm != 0)
    3a1c:	02000693          	li	a3,32
    3a20:	00d78d63          	beq	a5,a3,3a3a <__udivdi3+0x50>
	  count_leading_zeros (bm, d0);
    3a24:	8e9d                	sub	a3,a3,a5
	    {
	      /* Normalize, i.e. make the most significant bit of the
		 denominator set.  */

	      d0 = d0 << bm;
	      n1 = (n1 << bm) | (n0 >> (W_TYPE_SIZE - bm));
    3a26:	00d59333          	sll	t1,a1,a3
    3a2a:	00f557b3          	srl	a5,a0,a5
	      d0 = d0 << bm;
    3a2e:	00d61733          	sll	a4,a2,a3
	      n1 = (n1 << bm) | (n0 >> (W_TYPE_SIZE - bm));
    3a32:	0067e333          	or	t1,a5,t1
	      n0 = n0 << bm;
    3a36:	00d51833          	sll	a6,a0,a3
	    }

	  udiv_qrnnd (q0, n0, n1, n0, d0);
    3a3a:	01075513          	srli	a0,a4,0x10
    3a3e:	02a357b3          	divu	a5,t1,a0
    3a42:	01071593          	slli	a1,a4,0x10
    3a46:	81c1                	srli	a1,a1,0x10
    3a48:	01085693          	srli	a3,a6,0x10
    3a4c:	02a37333          	remu	t1,t1,a0
    3a50:	02f58633          	mul	a2,a1,a5
    3a54:	0342                	slli	t1,t1,0x10
    3a56:	0066e6b3          	or	a3,a3,t1
    3a5a:	00c6f863          	bgeu	a3,a2,3a6a <__udivdi3+0x80>
    3a5e:	96ba                	add	a3,a3,a4
    3a60:	00c6f463          	bgeu	a3,a2,3a68 <__udivdi3+0x7e>
    3a64:	04e6f463          	bgeu	a3,a4,3aac <__udivdi3+0xc2>
    3a68:	17fd                	addi	a5,a5,-1
    3a6a:	8e91                	sub	a3,a3,a2
	      udiv_qrnnd (q1, n1, n2, n1, d0);
	    }

	  /* n1 != d0...  */

	  udiv_qrnnd (q0, n0, n1, n0, d0);
    3a6c:	02a6d633          	divu	a2,a3,a0
    3a70:	0842                	slli	a6,a6,0x10
    3a72:	01085813          	srli	a6,a6,0x10
    3a76:	02a6f6b3          	remu	a3,a3,a0
    3a7a:	02c585b3          	mul	a1,a1,a2
    3a7e:	06c2                	slli	a3,a3,0x10
    3a80:	00d86833          	or	a6,a6,a3
    3a84:	00b87863          	bgeu	a6,a1,3a94 <__udivdi3+0xaa>
    3a88:	983a                	add	a6,a6,a4
    3a8a:	00b87463          	bgeu	a6,a1,3a92 <__udivdi3+0xa8>
    3a8e:	12e87263          	bgeu	a6,a4,3bb2 <__udivdi3+0x1c8>
    3a92:	167d                	addi	a2,a2,-1
    3a94:	07c2                	slli	a5,a5,0x10
    3a96:	8fd1                	or	a5,a5,a2
#ifdef L_udivdi3
UDWtype
__udivdi3 (UDWtype n, UDWtype d)
{
  return __udivmoddi4 (n, d, (UDWtype *) 0);
}
    3a98:	853e                	mv	a0,a5
    3a9a:	85c6                	mv	a1,a7
    3a9c:	8082                	ret
	  count_leading_zeros (bm, d0);
    3a9e:	01000e37          	lui	t3,0x1000
    3aa2:	46e1                	li	a3,24
    3aa4:	f7c676e3          	bgeu	a2,t3,3a10 <__udivdi3+0x26>
    3aa8:	46c1                	li	a3,16
    3aaa:	b79d                	j	3a10 <__udivdi3+0x26>
	  udiv_qrnnd (q0, n0, n1, n0, d0);
    3aac:	17f9                	addi	a5,a5,-2
    3aae:	96ba                	add	a3,a3,a4
    3ab0:	bf6d                	j	3a6a <__udivdi3+0x80>
	  count_leading_zeros (bm, d0);
    3ab2:	4681                	li	a3,0
	  if (d0 == 0)
    3ab4:	ca09                	beqz	a2,3ac6 <__udivdi3+0xdc>
	  count_leading_zeros (bm, d0);
    3ab6:	66c1                	lui	a3,0x10
    3ab8:	04d67e63          	bgeu	a2,a3,3b14 <__udivdi3+0x12a>
    3abc:	10063693          	sltiu	a3,a2,256
    3ac0:	0016b693          	seqz	a3,a3
    3ac4:	068e                	slli	a3,a3,0x3
    3ac6:	00d658b3          	srl	a7,a2,a3
    3aca:	97c6                	add	a5,a5,a7
    3acc:	0007c783          	lbu	a5,0(a5)
    3ad0:	97b6                	add	a5,a5,a3
	  if (bm == 0)
    3ad2:	02000693          	li	a3,32
    3ad6:	04d79663          	bne	a5,a3,3b22 <__udivdi3+0x138>
	      n1 -= d0;
    3ada:	40c58633          	sub	a2,a1,a2
	      q1 = 1;
    3ade:	4885                	li	a7,1
	  udiv_qrnnd (q0, n0, n1, n0, d0);
    3ae0:	01075513          	srli	a0,a4,0x10
    3ae4:	02a657b3          	divu	a5,a2,a0
    3ae8:	01071593          	slli	a1,a4,0x10
    3aec:	81c1                	srli	a1,a1,0x10
    3aee:	01085693          	srli	a3,a6,0x10
    3af2:	02a67633          	remu	a2,a2,a0
    3af6:	02f58333          	mul	t1,a1,a5
    3afa:	0642                	slli	a2,a2,0x10
    3afc:	8ed1                	or	a3,a3,a2
    3afe:	0066f863          	bgeu	a3,t1,3b0e <__udivdi3+0x124>
    3b02:	96ba                	add	a3,a3,a4
    3b04:	0066f463          	bgeu	a3,t1,3b0c <__udivdi3+0x122>
    3b08:	0ae6f263          	bgeu	a3,a4,3bac <__udivdi3+0x1c2>
    3b0c:	17fd                	addi	a5,a5,-1
    3b0e:	406686b3          	sub	a3,a3,t1
    3b12:	bfa9                	j	3a6c <__udivdi3+0x82>
	  count_leading_zeros (bm, d0);
    3b14:	010008b7          	lui	a7,0x1000
    3b18:	46e1                	li	a3,24
    3b1a:	fb1676e3          	bgeu	a2,a7,3ac6 <__udivdi3+0xdc>
    3b1e:	46c1                	li	a3,16
    3b20:	b75d                	j	3ac6 <__udivdi3+0xdc>
    3b22:	40f68833          	sub	a6,a3,a5
	      d0 = d0 << bm;
    3b26:	01061733          	sll	a4,a2,a6
	      n2 = n1 >> b;
    3b2a:	00f5d6b3          	srl	a3,a1,a5
	      n1 = (n1 << bm) | (n0 >> b);
    3b2e:	010595b3          	sll	a1,a1,a6
    3b32:	00f557b3          	srl	a5,a0,a5
	      n0 = n0 << bm;
    3b36:	01051833          	sll	a6,a0,a6
	      udiv_qrnnd (q1, n1, n2, n1, d0);
    3b3a:	01075513          	srli	a0,a4,0x10
    3b3e:	02a6d8b3          	divu	a7,a3,a0
    3b42:	01071613          	slli	a2,a4,0x10
    3b46:	8241                	srli	a2,a2,0x10
	      n1 = (n1 << bm) | (n0 >> b);
    3b48:	8fcd                	or	a5,a5,a1
	      udiv_qrnnd (q1, n1, n2, n1, d0);
    3b4a:	02a6f6b3          	remu	a3,a3,a0
    3b4e:	03160333          	mul	t1,a2,a7
    3b52:	01069593          	slli	a1,a3,0x10
    3b56:	0107d693          	srli	a3,a5,0x10
    3b5a:	8ecd                	or	a3,a3,a1
    3b5c:	0066f863          	bgeu	a3,t1,3b6c <__udivdi3+0x182>
    3b60:	96ba                	add	a3,a3,a4
    3b62:	0066f463          	bgeu	a3,t1,3b6a <__udivdi3+0x180>
    3b66:	02e6fd63          	bgeu	a3,a4,3ba0 <__udivdi3+0x1b6>
    3b6a:	18fd                	addi	a7,a7,-1 # ffffff <_data_load_start+0xffa6e7>
    3b6c:	406686b3          	sub	a3,a3,t1
    3b70:	02a6d5b3          	divu	a1,a3,a0
    3b74:	07c2                	slli	a5,a5,0x10
    3b76:	83c1                	srli	a5,a5,0x10
    3b78:	02a6f6b3          	remu	a3,a3,a0
    3b7c:	02b60633          	mul	a2,a2,a1
    3b80:	06c2                	slli	a3,a3,0x10
    3b82:	8fd5                	or	a5,a5,a3
    3b84:	00c7f863          	bgeu	a5,a2,3b94 <__udivdi3+0x1aa>
    3b88:	97ba                	add	a5,a5,a4
    3b8a:	00c7f463          	bgeu	a5,a2,3b92 <__udivdi3+0x1a8>
    3b8e:	00e7fc63          	bgeu	a5,a4,3ba6 <__udivdi3+0x1bc>
    3b92:	15fd                	addi	a1,a1,-1
    3b94:	08c2                	slli	a7,a7,0x10
    3b96:	40c78633          	sub	a2,a5,a2
    3b9a:	00b8e8b3          	or	a7,a7,a1
    3b9e:	b789                	j	3ae0 <__udivdi3+0xf6>
    3ba0:	18f9                	addi	a7,a7,-2
    3ba2:	96ba                	add	a3,a3,a4
    3ba4:	b7e1                	j	3b6c <__udivdi3+0x182>
    3ba6:	15f9                	addi	a1,a1,-2
    3ba8:	97ba                	add	a5,a5,a4
    3baa:	b7ed                	j	3b94 <__udivdi3+0x1aa>
	  udiv_qrnnd (q0, n0, n1, n0, d0);
    3bac:	17f9                	addi	a5,a5,-2
    3bae:	96ba                	add	a3,a3,a4
    3bb0:	bfb9                	j	3b0e <__udivdi3+0x124>
    3bb2:	1679                	addi	a2,a2,-2
    3bb4:	b5c5                	j	3a94 <__udivdi3+0xaa>
      if (d1 > n1)
    3bb6:	12d5ea63          	bltu	a1,a3,3cea <__udivdi3+0x300>
	  count_leading_zeros (bm, d1);
    3bba:	67c1                	lui	a5,0x10
    3bbc:	02f6fd63          	bgeu	a3,a5,3bf6 <__udivdi3+0x20c>
    3bc0:	1006b793          	sltiu	a5,a3,256
    3bc4:	0017b793          	seqz	a5,a5
    3bc8:	078e                	slli	a5,a5,0x3
    3bca:	6715                	lui	a4,0x5
    3bcc:	00f6d833          	srl	a6,a3,a5
    3bd0:	7c070713          	addi	a4,a4,1984 # 57c0 <__clz_tab>
    3bd4:	9742                	add	a4,a4,a6
    3bd6:	00074703          	lbu	a4,0(a4)
	  if (bm == 0)
    3bda:	02000813          	li	a6,32
	  count_leading_zeros (bm, d1);
    3bde:	973e                	add	a4,a4,a5
	  if (bm == 0)
    3be0:	03071263          	bne	a4,a6,3c04 <__udivdi3+0x21a>
	      if (n1 > d1 || n0 >= d0)
    3be4:	00c537b3          	sltu	a5,a0,a2
    3be8:	0017b793          	seqz	a5,a5
    3bec:	00b6b6b3          	sltu	a3,a3,a1
    3bf0:	8fd5                	or	a5,a5,a3
	      q1 = 0;
    3bf2:	4881                	li	a7,0
    3bf4:	b555                	j	3a98 <__udivdi3+0xae>
	  count_leading_zeros (bm, d1);
    3bf6:	01000737          	lui	a4,0x1000
    3bfa:	47e1                	li	a5,24
    3bfc:	fce6f7e3          	bgeu	a3,a4,3bca <__udivdi3+0x1e0>
    3c00:	47c1                	li	a5,16
    3c02:	b7e1                	j	3bca <__udivdi3+0x1e0>
    3c04:	40e80833          	sub	a6,a6,a4
	      d1 = (d1 << bm) | (d0 >> b);
    3c08:	00e658b3          	srl	a7,a2,a4
    3c0c:	010696b3          	sll	a3,a3,a6
    3c10:	00d8e8b3          	or	a7,a7,a3
	      udiv_qrnnd (q0, n1, n2, n1, d1);
    3c14:	0108de13          	srli	t3,a7,0x10
	      n2 = n1 >> b;
    3c18:	00e5d6b3          	srl	a3,a1,a4
	      udiv_qrnnd (q0, n1, n2, n1, d1);
    3c1c:	03c6d7b3          	divu	a5,a3,t3
    3c20:	01089313          	slli	t1,a7,0x10
    3c24:	01035313          	srli	t1,t1,0x10
	      n1 = (n1 << bm) | (n0 >> b);
    3c28:	010595b3          	sll	a1,a1,a6
    3c2c:	00e55733          	srl	a4,a0,a4
    3c30:	8f4d                	or	a4,a4,a1
	      d0 = d0 << bm;
    3c32:	01061633          	sll	a2,a2,a6
	      udiv_qrnnd (q0, n1, n2, n1, d1);
    3c36:	03c6f6b3          	remu	a3,a3,t3
    3c3a:	02f30eb3          	mul	t4,t1,a5
    3c3e:	01069593          	slli	a1,a3,0x10
    3c42:	01075693          	srli	a3,a4,0x10
    3c46:	8ecd                	or	a3,a3,a1
    3c48:	01d6f863          	bgeu	a3,t4,3c58 <__udivdi3+0x26e>
    3c4c:	96c6                	add	a3,a3,a7
    3c4e:	01d6f463          	bgeu	a3,t4,3c56 <__udivdi3+0x26c>
    3c52:	0916f663          	bgeu	a3,a7,3cde <__udivdi3+0x2f4>
    3c56:	17fd                	addi	a5,a5,-1 # ffff <_data_load_start+0xa6e7>
    3c58:	41d686b3          	sub	a3,a3,t4
    3c5c:	03c6d5b3          	divu	a1,a3,t3
    3c60:	0742                	slli	a4,a4,0x10
    3c62:	8341                	srli	a4,a4,0x10
    3c64:	03c6f6b3          	remu	a3,a3,t3
    3c68:	02b30333          	mul	t1,t1,a1
    3c6c:	06c2                	slli	a3,a3,0x10
    3c6e:	8f55                	or	a4,a4,a3
    3c70:	00677863          	bgeu	a4,t1,3c80 <__udivdi3+0x296>
    3c74:	9746                	add	a4,a4,a7
    3c76:	00677463          	bgeu	a4,t1,3c7e <__udivdi3+0x294>
    3c7a:	07177563          	bgeu	a4,a7,3ce4 <__udivdi3+0x2fa>
    3c7e:	15fd                	addi	a1,a1,-1
    3c80:	07c2                	slli	a5,a5,0x10
    3c82:	8fcd                	or	a5,a5,a1
    3c84:	40670733          	sub	a4,a4,t1
	      umul_ppmm (m1, m0, q0, d0);
    3c88:	05c2                	slli	a1,a1,0x10
    3c8a:	01061313          	slli	t1,a2,0x10
    3c8e:	81c1                	srli	a1,a1,0x10
    3c90:	0107d893          	srli	a7,a5,0x10
    3c94:	01035313          	srli	t1,t1,0x10
    3c98:	8241                	srli	a2,a2,0x10
    3c9a:	02658e33          	mul	t3,a1,t1
    3c9e:	02688333          	mul	t1,a7,t1
    3ca2:	010e5693          	srli	a3,t3,0x10
    3ca6:	02c585b3          	mul	a1,a1,a2
    3caa:	02c888b3          	mul	a7,a7,a2
    3cae:	959a                	add	a1,a1,t1
    3cb0:	96ae                	add	a3,a3,a1
    3cb2:	0066f463          	bgeu	a3,t1,3cba <__udivdi3+0x2d0>
    3cb6:	6641                	lui	a2,0x10
    3cb8:	98b2                	add	a7,a7,a2
    3cba:	0106d613          	srli	a2,a3,0x10
    3cbe:	9646                	add	a2,a2,a7
	      if (m1 > n1 || (m1 == n1 && m0 > n0))
    3cc0:	00c76d63          	bltu	a4,a2,3cda <__udivdi3+0x2f0>
	      umul_ppmm (m1, m0, q0, d0);
    3cc4:	0e42                	slli	t3,t3,0x10
    3cc6:	06c2                	slli	a3,a3,0x10
    3cc8:	010e5e13          	srli	t3,t3,0x10
	      n0 = n0 << bm;
    3ccc:	01051533          	sll	a0,a0,a6
	      umul_ppmm (m1, m0, q0, d0);
    3cd0:	96f2                	add	a3,a3,t3
	      if (m1 > n1 || (m1 == n1 && m0 > n0))
    3cd2:	f2d570e3          	bgeu	a0,a3,3bf2 <__udivdi3+0x208>
    3cd6:	f0c71ee3          	bne	a4,a2,3bf2 <__udivdi3+0x208>
		  q0--;
    3cda:	17fd                	addi	a5,a5,-1
		  sub_ddmmss (m1, m0, m1, m0, d1, d0);
    3cdc:	bf19                	j	3bf2 <__udivdi3+0x208>
	      udiv_qrnnd (q0, n1, n2, n1, d1);
    3cde:	17f9                	addi	a5,a5,-2
    3ce0:	96c6                	add	a3,a3,a7
    3ce2:	bf9d                	j	3c58 <__udivdi3+0x26e>
    3ce4:	15f9                	addi	a1,a1,-2
    3ce6:	9746                	add	a4,a4,a7
    3ce8:	bf61                	j	3c80 <__udivdi3+0x296>
	  q1 = 0;
    3cea:	4881                	li	a7,0
	  q0 = 0;
    3cec:	4781                	li	a5,0
    3cee:	b36d                	j	3a98 <__udivdi3+0xae>

00003cf0 <__umoddi3>:
  d0 = dd.s.low;
    3cf0:	8832                	mv	a6,a2
  n0 = nn.s.low;
    3cf2:	87aa                	mv	a5,a0
  n1 = nn.s.high;
    3cf4:	872e                	mv	a4,a1
  if (d1 == 0)
    3cf6:	1c069f63          	bnez	a3,3ed4 <__umoddi3+0x1e4>
      if (d0 > n1)
    3cfa:	6695                	lui	a3,0x5
    3cfc:	7c068693          	addi	a3,a3,1984 # 57c0 <__clz_tab>
    3d00:	0cc5f263          	bgeu	a1,a2,3dc4 <__umoddi3+0xd4>
	  count_leading_zeros (bm, d0);
    3d04:	68c1                	lui	a7,0x10
    3d06:	0b167863          	bgeu	a2,a7,3db6 <__umoddi3+0xc6>
    3d0a:	10063893          	sltiu	a7,a2,256
    3d0e:	0018b893          	seqz	a7,a7
    3d12:	088e                	slli	a7,a7,0x3
    3d14:	01165333          	srl	t1,a2,a7
    3d18:	969a                	add	a3,a3,t1
    3d1a:	0006c683          	lbu	a3,0(a3)
    3d1e:	02000313          	li	t1,32
    3d22:	96c6                	add	a3,a3,a7
    3d24:	40d308b3          	sub	a7,t1,a3
	  if (bm != 0)
    3d28:	00668b63          	beq	a3,t1,3d3e <__umoddi3+0x4e>
	      n1 = (n1 << bm) | (n0 >> (W_TYPE_SIZE - bm));
    3d2c:	01159733          	sll	a4,a1,a7
    3d30:	00d556b3          	srl	a3,a0,a3
	      d0 = d0 << bm;
    3d34:	01161833          	sll	a6,a2,a7
	      n1 = (n1 << bm) | (n0 >> (W_TYPE_SIZE - bm));
    3d38:	8f55                	or	a4,a4,a3
	      n0 = n0 << bm;
    3d3a:	011517b3          	sll	a5,a0,a7
	  udiv_qrnnd (q0, n0, n1, n0, d0);
    3d3e:	01085513          	srli	a0,a6,0x10
    3d42:	02a756b3          	divu	a3,a4,a0
    3d46:	01081313          	slli	t1,a6,0x10
    3d4a:	01035313          	srli	t1,t1,0x10
    3d4e:	02a77733          	remu	a4,a4,a0
    3d52:	026686b3          	mul	a3,a3,t1
    3d56:	01071593          	slli	a1,a4,0x10
    3d5a:	0107d713          	srli	a4,a5,0x10
    3d5e:	8f4d                	or	a4,a4,a1
    3d60:	00d77d63          	bgeu	a4,a3,3d7a <__umoddi3+0x8a>
    3d64:	9742                	add	a4,a4,a6
    3d66:	010735b3          	sltu	a1,a4,a6
    3d6a:	00d73633          	sltu	a2,a4,a3
    3d6e:	0015b593          	seqz	a1,a1
    3d72:	8e6d                	and	a2,a2,a1
    3d74:	03060633          	mul	a2,a2,a6
    3d78:	9732                	add	a4,a4,a2
    3d7a:	8f15                	sub	a4,a4,a3
    3d7c:	02a756b3          	divu	a3,a4,a0
    3d80:	02a77733          	remu	a4,a4,a0
    3d84:	026686b3          	mul	a3,a3,t1
	  udiv_qrnnd (q0, n0, n1, n0, d0);
    3d88:	01079513          	slli	a0,a5,0x10
    3d8c:	0742                	slli	a4,a4,0x10
    3d8e:	8141                	srli	a0,a0,0x10
    3d90:	8d59                	or	a0,a0,a4
    3d92:	00d57d63          	bgeu	a0,a3,3dac <__umoddi3+0xbc>
    3d96:	9542                	add	a0,a0,a6
    3d98:	01053733          	sltu	a4,a0,a6
    3d9c:	00d537b3          	sltu	a5,a0,a3
    3da0:	00173713          	seqz	a4,a4
    3da4:	8ff9                	and	a5,a5,a4
    3da6:	030787b3          	mul	a5,a5,a6
    3daa:	953e                	add	a0,a0,a5
    3dac:	8d15                	sub	a0,a0,a3
	  rr.s.low = n0 >> bm;
    3dae:	01155533          	srl	a0,a0,a7
	  *rp = rr.ll;
    3db2:	4581                	li	a1,0
    3db4:	8082                	ret
	  count_leading_zeros (bm, d0);
    3db6:	01000337          	lui	t1,0x1000
    3dba:	48e1                	li	a7,24
    3dbc:	f4667ce3          	bgeu	a2,t1,3d14 <__umoddi3+0x24>
    3dc0:	48c1                	li	a7,16
    3dc2:	bf89                	j	3d14 <__umoddi3+0x24>
	  count_leading_zeros (bm, d0);
    3dc4:	4701                	li	a4,0
	  if (d0 == 0)
    3dc6:	ca09                	beqz	a2,3dd8 <__umoddi3+0xe8>
	  count_leading_zeros (bm, d0);
    3dc8:	6741                	lui	a4,0x10
    3dca:	06e67a63          	bgeu	a2,a4,3e3e <__umoddi3+0x14e>
    3dce:	10063713          	sltiu	a4,a2,256
    3dd2:	00173713          	seqz	a4,a4
    3dd6:	070e                	slli	a4,a4,0x3
    3dd8:	00e658b3          	srl	a7,a2,a4
    3ddc:	96c6                	add	a3,a3,a7
    3dde:	0006c683          	lbu	a3,0(a3)
    3de2:	96ba                	add	a3,a3,a4
    3de4:	02000713          	li	a4,32
    3de8:	40d708b3          	sub	a7,a4,a3
	  if (bm == 0)
    3dec:	06e69063          	bne	a3,a4,3e4c <__umoddi3+0x15c>
	      n1 -= d0;
    3df0:	40c586b3          	sub	a3,a1,a2
	  udiv_qrnnd (q0, n0, n1, n0, d0);
    3df4:	01085593          	srli	a1,a6,0x10
    3df8:	02b6d633          	divu	a2,a3,a1
    3dfc:	01081313          	slli	t1,a6,0x10
    3e00:	01035313          	srli	t1,t1,0x10
    3e04:	0107d713          	srli	a4,a5,0x10
    3e08:	02b6f6b3          	remu	a3,a3,a1
    3e0c:	02660633          	mul	a2,a2,t1
    3e10:	06c2                	slli	a3,a3,0x10
    3e12:	8f55                	or	a4,a4,a3
    3e14:	00c77d63          	bgeu	a4,a2,3e2e <__umoddi3+0x13e>
    3e18:	9742                	add	a4,a4,a6
    3e1a:	01073533          	sltu	a0,a4,a6
    3e1e:	00c736b3          	sltu	a3,a4,a2
    3e22:	00153513          	seqz	a0,a0
    3e26:	8ee9                	and	a3,a3,a0
    3e28:	030686b3          	mul	a3,a3,a6
    3e2c:	9736                	add	a4,a4,a3
    3e2e:	8f11                	sub	a4,a4,a2
    3e30:	02b756b3          	divu	a3,a4,a1
    3e34:	02b77733          	remu	a4,a4,a1
    3e38:	026686b3          	mul	a3,a3,t1
    3e3c:	b7b1                	j	3d88 <__umoddi3+0x98>
	  count_leading_zeros (bm, d0);
    3e3e:	010008b7          	lui	a7,0x1000
    3e42:	4761                	li	a4,24
    3e44:	f9167ae3          	bgeu	a2,a7,3dd8 <__umoddi3+0xe8>
    3e48:	4741                	li	a4,16
    3e4a:	b779                	j	3dd8 <__umoddi3+0xe8>
	      d0 = d0 << bm;
    3e4c:	01161833          	sll	a6,a2,a7
	      n2 = n1 >> b;
    3e50:	00d5d733          	srl	a4,a1,a3
	      n0 = n0 << bm;
    3e54:	011517b3          	sll	a5,a0,a7
	      n1 = (n1 << bm) | (n0 >> b);
    3e58:	011595b3          	sll	a1,a1,a7
    3e5c:	00d556b3          	srl	a3,a0,a3
	      udiv_qrnnd (q1, n1, n2, n1, d0);
    3e60:	01085513          	srli	a0,a6,0x10
	      n1 = (n1 << bm) | (n0 >> b);
    3e64:	8ecd                	or	a3,a3,a1
	      udiv_qrnnd (q1, n1, n2, n1, d0);
    3e66:	02a755b3          	divu	a1,a4,a0
    3e6a:	01081e13          	slli	t3,a6,0x10
    3e6e:	010e5e13          	srli	t3,t3,0x10
    3e72:	02a77733          	remu	a4,a4,a0
    3e76:	03c585b3          	mul	a1,a1,t3
    3e7a:	01071613          	slli	a2,a4,0x10
    3e7e:	0106d713          	srli	a4,a3,0x10
    3e82:	8f51                	or	a4,a4,a2
    3e84:	00b77e63          	bgeu	a4,a1,3ea0 <__umoddi3+0x1b0>
    3e88:	9742                	add	a4,a4,a6
    3e8a:	01073333          	sltu	t1,a4,a6
    3e8e:	00b73633          	sltu	a2,a4,a1
    3e92:	00133313          	seqz	t1,t1
    3e96:	00667633          	and	a2,a2,t1
    3e9a:	03060633          	mul	a2,a2,a6
    3e9e:	9732                	add	a4,a4,a2
    3ea0:	8f0d                	sub	a4,a4,a1
    3ea2:	02a75633          	divu	a2,a4,a0
    3ea6:	06c2                	slli	a3,a3,0x10
    3ea8:	82c1                	srli	a3,a3,0x10
    3eaa:	02a77733          	remu	a4,a4,a0
    3eae:	03c60633          	mul	a2,a2,t3
    3eb2:	0742                	slli	a4,a4,0x10
    3eb4:	8ed9                	or	a3,a3,a4
    3eb6:	00c6fd63          	bgeu	a3,a2,3ed0 <__umoddi3+0x1e0>
    3eba:	96c2                	add	a3,a3,a6
    3ebc:	0106b5b3          	sltu	a1,a3,a6
    3ec0:	00c6b733          	sltu	a4,a3,a2
    3ec4:	0015b593          	seqz	a1,a1
    3ec8:	8f6d                	and	a4,a4,a1
    3eca:	03070733          	mul	a4,a4,a6
    3ece:	96ba                	add	a3,a3,a4
    3ed0:	8e91                	sub	a3,a3,a2
    3ed2:	b70d                	j	3df4 <__umoddi3+0x104>
      if (d1 > n1)
    3ed4:	14d5ee63          	bltu	a1,a3,4030 <__umoddi3+0x340>
	  count_leading_zeros (bm, d1);
    3ed8:	6841                	lui	a6,0x10
    3eda:	0506f463          	bgeu	a3,a6,3f22 <__umoddi3+0x232>
    3ede:	1006b893          	sltiu	a7,a3,256
    3ee2:	0018b893          	seqz	a7,a7
    3ee6:	088e                	slli	a7,a7,0x3
    3ee8:	6815                	lui	a6,0x5
    3eea:	0116d333          	srl	t1,a3,a7
    3eee:	7c080813          	addi	a6,a6,1984 # 57c0 <__clz_tab>
    3ef2:	981a                	add	a6,a6,t1
    3ef4:	00084803          	lbu	a6,0(a6)
    3ef8:	9846                	add	a6,a6,a7
	  if (bm == 0)
    3efa:	02000893          	li	a7,32
    3efe:	03181963          	bne	a6,a7,3f30 <__umoddi3+0x240>
	      if (n1 > d1 || n0 >= d0)
    3f02:	00c57463          	bgeu	a0,a2,3f0a <__umoddi3+0x21a>
    3f06:	00b6fb63          	bgeu	a3,a1,3f1c <__umoddi3+0x22c>
		  sub_ddmmss (n1, n0, n1, n0, d1, d0);
    3f0a:	40c50733          	sub	a4,a0,a2
    3f0e:	87ba                	mv	a5,a4
    3f10:	40d586b3          	sub	a3,a1,a3
    3f14:	00e53733          	sltu	a4,a0,a4
    3f18:	40e68733          	sub	a4,a3,a4
		  *rp = rr.ll;
    3f1c:	853e                	mv	a0,a5
    3f1e:	85ba                	mv	a1,a4
    3f20:	8082                	ret
	  count_leading_zeros (bm, d1);
    3f22:	01000837          	lui	a6,0x1000
    3f26:	48e1                	li	a7,24
    3f28:	fd06f0e3          	bgeu	a3,a6,3ee8 <__umoddi3+0x1f8>
    3f2c:	48c1                	li	a7,16
    3f2e:	bf6d                	j	3ee8 <__umoddi3+0x1f8>
    3f30:	410888b3          	sub	a7,a7,a6
	      d1 = (d1 << bm) | (d0 >> b);
    3f34:	011696b3          	sll	a3,a3,a7
    3f38:	01065333          	srl	t1,a2,a6
    3f3c:	00d36333          	or	t1,t1,a3
	      n2 = n1 >> b;
    3f40:	0105d733          	srl	a4,a1,a6
	      udiv_qrnnd (q0, n1, n2, n1, d1);
    3f44:	01035e93          	srli	t4,t1,0x10
    3f48:	03d756b3          	divu	a3,a4,t4
    3f4c:	01031e13          	slli	t3,t1,0x10
    3f50:	010e5e13          	srli	t3,t3,0x10
	      n1 = (n1 << bm) | (n0 >> b);
    3f54:	011597b3          	sll	a5,a1,a7
    3f58:	010555b3          	srl	a1,a0,a6
    3f5c:	8ddd                	or	a1,a1,a5
	      udiv_qrnnd (q0, n1, n2, n1, d1);
    3f5e:	0105d793          	srli	a5,a1,0x10
    3f62:	03d77733          	remu	a4,a4,t4
	      d0 = d0 << bm;
    3f66:	01161633          	sll	a2,a2,a7
	      n0 = n0 << bm;
    3f6a:	01151533          	sll	a0,a0,a7
	      udiv_qrnnd (q0, n1, n2, n1, d1);
    3f6e:	02de0f33          	mul	t5,t3,a3
    3f72:	0742                	slli	a4,a4,0x10
    3f74:	8fd9                	or	a5,a5,a4
    3f76:	01e7f863          	bgeu	a5,t5,3f86 <__umoddi3+0x296>
    3f7a:	979a                	add	a5,a5,t1
    3f7c:	01e7f463          	bgeu	a5,t5,3f84 <__umoddi3+0x294>
    3f80:	0a67f963          	bgeu	a5,t1,4032 <__umoddi3+0x342>
    3f84:	16fd                	addi	a3,a3,-1
    3f86:	41e787b3          	sub	a5,a5,t5
    3f8a:	03d7d733          	divu	a4,a5,t4
    3f8e:	05c2                	slli	a1,a1,0x10
    3f90:	81c1                	srli	a1,a1,0x10
    3f92:	03d7f7b3          	remu	a5,a5,t4
    3f96:	02ee0e33          	mul	t3,t3,a4
    3f9a:	07c2                	slli	a5,a5,0x10
    3f9c:	8ddd                	or	a1,a1,a5
    3f9e:	01c5f863          	bgeu	a1,t3,3fae <__umoddi3+0x2be>
    3fa2:	959a                	add	a1,a1,t1
    3fa4:	01c5f463          	bgeu	a1,t3,3fac <__umoddi3+0x2bc>
    3fa8:	0865f863          	bgeu	a1,t1,4038 <__umoddi3+0x348>
    3fac:	177d                	addi	a4,a4,-1 # ffff <_data_load_start+0xa6e7>
    3fae:	06c2                	slli	a3,a3,0x10
    3fb0:	8ed9                	or	a3,a3,a4
    3fb2:	41c585b3          	sub	a1,a1,t3
	      umul_ppmm (m1, m0, q0, d0);
    3fb6:	0742                	slli	a4,a4,0x10
    3fb8:	01061e13          	slli	t3,a2,0x10
    3fbc:	01065793          	srli	a5,a2,0x10
    3fc0:	8341                	srli	a4,a4,0x10
    3fc2:	82c1                	srli	a3,a3,0x10
    3fc4:	010e5e13          	srli	t3,t3,0x10
    3fc8:	03c70eb3          	mul	t4,a4,t3
    3fcc:	03c68e33          	mul	t3,a3,t3
    3fd0:	02f70733          	mul	a4,a4,a5
    3fd4:	02f686b3          	mul	a3,a3,a5
    3fd8:	01c707b3          	add	a5,a4,t3
    3fdc:	010ed713          	srli	a4,t4,0x10
    3fe0:	973e                	add	a4,a4,a5
    3fe2:	01c77463          	bgeu	a4,t3,3fea <__umoddi3+0x2fa>
    3fe6:	67c1                	lui	a5,0x10
    3fe8:	96be                	add	a3,a3,a5
    3fea:	01075793          	srli	a5,a4,0x10
    3fee:	0ec2                	slli	t4,t4,0x10
    3ff0:	0742                	slli	a4,a4,0x10
    3ff2:	010ede93          	srli	t4,t4,0x10
    3ff6:	97b6                	add	a5,a5,a3
    3ff8:	9776                	add	a4,a4,t4
	      if (m1 > n1 || (m1 == n1 && m0 > n0))
    3ffa:	00f5e663          	bltu	a1,a5,4006 <__umoddi3+0x316>
    3ffe:	00e57b63          	bgeu	a0,a4,4014 <__umoddi3+0x324>
    4002:	00f59963          	bne	a1,a5,4014 <__umoddi3+0x324>
		  sub_ddmmss (m1, m0, m1, m0, d1, d0);
    4006:	40c70633          	sub	a2,a4,a2
    400a:	00c736b3          	sltu	a3,a4,a2
    400e:	969a                	add	a3,a3,t1
    4010:	8732                	mv	a4,a2
    4012:	8f95                	sub	a5,a5,a3
		  sub_ddmmss (n1, n0, n1, n0, m1, m0);
    4014:	40e50733          	sub	a4,a0,a4
    4018:	00e53533          	sltu	a0,a0,a4
    401c:	8d9d                	sub	a1,a1,a5
    401e:	8d89                	sub	a1,a1,a0
		  rr.s.low = (n1 << b) | (n0 >> bm);
    4020:	01059833          	sll	a6,a1,a6
    4024:	01175733          	srl	a4,a4,a7
		  *rp = rr.ll;
    4028:	00e86533          	or	a0,a6,a4
    402c:	0115d5b3          	srl	a1,a1,a7
}
    4030:	8082                	ret
	      udiv_qrnnd (q0, n1, n2, n1, d1);
    4032:	16f9                	addi	a3,a3,-2
    4034:	979a                	add	a5,a5,t1
    4036:	bf81                	j	3f86 <__umoddi3+0x296>
    4038:	1779                	addi	a4,a4,-2
    403a:	959a                	add	a1,a1,t1
    403c:	bf8d                	j	3fae <__umoddi3+0x2be>

0000403e <malloc>:
    403e:	100007b7          	lui	a5,0x10000
    4042:	85aa                	mv	a1,a0
    4044:	57c7a503          	lw	a0,1404(a5) # 1000057c <_impure_ptr>
    4048:	a801                	j	4058 <_malloc_r>

0000404a <free>:
    404a:	100007b7          	lui	a5,0x10000
    404e:	85aa                	mv	a1,a0
    4050:	57c7a503          	lw	a0,1404(a5) # 1000057c <_impure_ptr>
    4054:	24d0006f          	j	4aa0 <_free_r>

00004058 <_malloc_r>:
    4058:	7139                	addi	sp,sp,-64
    405a:	dc22                	sw	s0,56(sp)
    405c:	de06                	sw	ra,60(sp)
    405e:	00b58793          	addi	a5,a1,11
    4062:	4759                	li	a4,22
    4064:	842a                	mv	s0,a0
    4066:	04f76f63          	bltu	a4,a5,40c4 <_malloc_r+0x6c>
    406a:	46c1                	li	a3,16
    406c:	04b6e563          	bltu	a3,a1,40b6 <_malloc_r+0x5e>
    4070:	2bd5                	jal	4664 <__malloc_lock>
    4072:	46c1                	li	a3,16
    4074:	4761                	li	a4,24
    4076:	4889                	li	a7,2
    4078:	10000837          	lui	a6,0x10000
    407c:	04080813          	addi	a6,a6,64 # 10000040 <__malloc_av_>
    4080:	9742                	add	a4,a4,a6
    4082:	435c                	lw	a5,4(a4)
    4084:	ff870613          	addi	a2,a4,-8
    4088:	32c78363          	beq	a5,a2,43ae <_malloc_r+0x356>
    408c:	43d8                	lw	a4,4(a5)
    408e:	47d0                	lw	a2,12(a5)
    4090:	478c                	lw	a1,8(a5)
    4092:	9b71                	andi	a4,a4,-4
    4094:	973e                	add	a4,a4,a5
    4096:	4354                	lw	a3,4(a4)
    4098:	c5d0                	sw	a2,12(a1)
    409a:	c63e                	sw	a5,12(sp)
    409c:	c60c                	sw	a1,8(a2)
    409e:	0016e693          	ori	a3,a3,1
    40a2:	8522                	mv	a0,s0
    40a4:	c354                	sw	a3,4(a4)
    40a6:	23c1                	jal	4666 <__malloc_unlock>
    40a8:	47b2                	lw	a5,12(sp)
    40aa:	50f2                	lw	ra,60(sp)
    40ac:	5462                	lw	s0,56(sp)
    40ae:	00878513          	addi	a0,a5,8
    40b2:	6121                	addi	sp,sp,64
    40b4:	8082                	ret
    40b6:	47b1                	li	a5,12
    40b8:	c01c                	sw	a5,0(s0)
    40ba:	4501                	li	a0,0
    40bc:	50f2                	lw	ra,60(sp)
    40be:	5462                	lw	s0,56(sp)
    40c0:	6121                	addi	sp,sp,64
    40c2:	8082                	ret
    40c4:	ff87f693          	andi	a3,a5,-8
    40c8:	00b6b5b3          	sltu	a1,a3,a1
    40cc:	83fd                	srli	a5,a5,0x1f
    40ce:	8ddd                	or	a1,a1,a5
    40d0:	f1fd                	bnez	a1,40b6 <_malloc_r+0x5e>
    40d2:	c636                	sw	a3,12(sp)
    40d4:	2b41                	jal	4664 <__malloc_lock>
    40d6:	46b2                	lw	a3,12(sp)
    40d8:	1f700793          	li	a5,503
    40dc:	38d7f263          	bgeu	a5,a3,4460 <_malloc_r+0x408>
    40e0:	0096d893          	srli	a7,a3,0x9
    40e4:	10088b63          	beqz	a7,41fa <_malloc_r+0x1a2>
    40e8:	4791                	li	a5,4
    40ea:	3117e763          	bltu	a5,a7,43f8 <_malloc_r+0x3a0>
    40ee:	0066d893          	srli	a7,a3,0x6
    40f2:	03988e13          	addi	t3,a7,57 # 1000039 <_data_load_start+0xffa721>
    40f6:	003e1513          	slli	a0,t3,0x3
    40fa:	03888893          	addi	a7,a7,56
    40fe:	10000837          	lui	a6,0x10000
    4102:	04080813          	addi	a6,a6,64 # 10000040 <__malloc_av_>
    4106:	9542                	add	a0,a0,a6
    4108:	415c                	lw	a5,4(a0)
    410a:	1561                	addi	a0,a0,-8
    410c:	26f50d63          	beq	a0,a5,4386 <_malloc_r+0x32e>
    4110:	433d                	li	t1,15
    4112:	a039                	j	4120 <_malloc_r+0xc8>
    4114:	47cc                	lw	a1,12(a5)
    4116:	26065a63          	bgez	a2,438a <_malloc_r+0x332>
    411a:	26b50663          	beq	a0,a1,4386 <_malloc_r+0x32e>
    411e:	87ae                	mv	a5,a1
    4120:	43d8                	lw	a4,4(a5)
    4122:	9b71                	andi	a4,a4,-4
    4124:	40d70633          	sub	a2,a4,a3
    4128:	fec356e3          	bge	t1,a2,4114 <_malloc_r+0xbc>
    412c:	01082783          	lw	a5,16(a6)
    4130:	10000e37          	lui	t3,0x10000
    4134:	048e0e13          	addi	t3,t3,72 # 10000048 <__malloc_av_+0x8>
    4138:	25c78463          	beq	a5,t3,4380 <_malloc_r+0x328>
    413c:	43c8                	lw	a0,4(a5)
    413e:	463d                	li	a2,15
    4140:	9971                	andi	a0,a0,-4
    4142:	40d50733          	sub	a4,a0,a3
    4146:	32e64f63          	blt	a2,a4,4484 <_malloc_r+0x42c>
    414a:	01c82a23          	sw	t3,20(a6)
    414e:	01c82823          	sw	t3,16(a6)
    4152:	30075c63          	bgez	a4,446a <_malloc_r+0x412>
    4156:	1ff00713          	li	a4,511
    415a:	00482303          	lw	t1,4(a6)
    415e:	24a76d63          	bltu	a4,a0,43b8 <_malloc_r+0x360>
    4162:	ff857713          	andi	a4,a0,-8
    4166:	0721                	addi	a4,a4,8
    4168:	9742                	add	a4,a4,a6
    416a:	430c                	lw	a1,0(a4)
    416c:	8115                	srli	a0,a0,0x5
    416e:	4605                	li	a2,1
    4170:	00a61633          	sll	a2,a2,a0
    4174:	00c36333          	or	t1,t1,a2
    4178:	ff870613          	addi	a2,a4,-8
    417c:	c78c                	sw	a1,8(a5)
    417e:	c7d0                	sw	a2,12(a5)
    4180:	00682223          	sw	t1,4(a6)
    4184:	c31c                	sw	a5,0(a4)
    4186:	c5dc                	sw	a5,12(a1)
    4188:	4028d793          	srai	a5,a7,0x2
    418c:	4505                	li	a0,1
    418e:	00f51533          	sll	a0,a0,a5
    4192:	06a36b63          	bltu	t1,a0,4208 <_malloc_r+0x1b0>
    4196:	006577b3          	and	a5,a0,t1
    419a:	ef89                	bnez	a5,41b4 <_malloc_r+0x15c>
    419c:	0506                	slli	a0,a0,0x1
    419e:	ffc8f893          	andi	a7,a7,-4
    41a2:	006577b3          	and	a5,a0,t1
    41a6:	0891                	addi	a7,a7,4
    41a8:	e791                	bnez	a5,41b4 <_malloc_r+0x15c>
    41aa:	0506                	slli	a0,a0,0x1
    41ac:	006577b3          	and	a5,a0,t1
    41b0:	0891                	addi	a7,a7,4
    41b2:	dfe5                	beqz	a5,41aa <_malloc_r+0x152>
    41b4:	4ebd                	li	t4,15
    41b6:	00389f13          	slli	t5,a7,0x3
    41ba:	9f42                	add	t5,t5,a6
    41bc:	837a                	mv	t1,t5
    41be:	00c32703          	lw	a4,12(t1) # 100000c <_data_load_start+0xffa6f4>
    41c2:	8fc6                	mv	t6,a7
    41c4:	24e30a63          	beq	t1,a4,4418 <_malloc_r+0x3c0>
    41c8:	4350                	lw	a2,4(a4)
    41ca:	87ba                	mv	a5,a4
    41cc:	4758                	lw	a4,12(a4)
    41ce:	9a71                	andi	a2,a2,-4
    41d0:	40d605b3          	sub	a1,a2,a3
    41d4:	24beca63          	blt	t4,a1,4428 <_malloc_r+0x3d0>
    41d8:	fe05c6e3          	bltz	a1,41c4 <_malloc_r+0x16c>
    41dc:	963e                	add	a2,a2,a5
    41de:	4254                	lw	a3,4(a2)
    41e0:	478c                	lw	a1,8(a5)
    41e2:	8522                	mv	a0,s0
    41e4:	0016e693          	ori	a3,a3,1
    41e8:	c254                	sw	a3,4(a2)
    41ea:	c5d8                	sw	a4,12(a1)
    41ec:	c70c                	sw	a1,8(a4)
    41ee:	c63e                	sw	a5,12(sp)
    41f0:	299d                	jal	4666 <__malloc_unlock>
    41f2:	47b2                	lw	a5,12(sp)
    41f4:	00878513          	addi	a0,a5,8
    41f8:	b5d1                	j	40bc <_malloc_r+0x64>
    41fa:	20000513          	li	a0,512
    41fe:	04000e13          	li	t3,64
    4202:	03f00893          	li	a7,63
    4206:	bde5                	j	40fe <_malloc_r+0xa6>
    4208:	00882783          	lw	a5,8(a6)
    420c:	43d8                	lw	a4,4(a5)
    420e:	ffc77893          	andi	a7,a4,-4
    4212:	40d88733          	sub	a4,a7,a3
    4216:	01072593          	slti	a1,a4,16
    421a:	00d8b633          	sltu	a2,a7,a3
    421e:	8e4d                	or	a2,a2,a1
    4220:	12060d63          	beqz	a2,435a <_malloc_r+0x302>
    4224:	10000337          	lui	t1,0x10000
    4228:	8601a603          	lw	a2,-1952(gp) # 100005d4 <__malloc_top_pad>
    422c:	57432583          	lw	a1,1396(t1) # 10000574 <__malloc_sbrk_base>
    4230:	577d                	li	a4,-1
    4232:	9636                	add	a2,a2,a3
    4234:	30e58063          	beq	a1,a4,4534 <_malloc_r+0x4dc>
    4238:	6705                	lui	a4,0x1
    423a:	073d                	addi	a4,a4,15 # 100f <get_new_move+0x3ad>
    423c:	963a                	add	a2,a2,a4
    423e:	777d                	lui	a4,0xfffff
    4240:	8e79                	and	a2,a2,a4
    4242:	85b2                	mv	a1,a2
    4244:	8522                	mv	a0,s0
    4246:	c842                	sw	a6,16(sp)
    4248:	c636                	sw	a3,12(sp)
    424a:	ce3e                	sw	a5,28(sp)
    424c:	cc46                	sw	a7,24(sp)
    424e:	ca32                	sw	a2,20(sp)
    4250:	2991                	jal	46a4 <_sbrk_r>
    4252:	55fd                	li	a1,-1
    4254:	46b2                	lw	a3,12(sp)
    4256:	4842                	lw	a6,16(sp)
    4258:	872a                	mv	a4,a0
    425a:	0eb50363          	beq	a0,a1,4340 <_malloc_r+0x2e8>
    425e:	48e2                	lw	a7,24(sp)
    4260:	47f2                	lw	a5,28(sp)
    4262:	4652                	lw	a2,20(sp)
    4264:	10000337          	lui	t1,0x10000
    4268:	01178533          	add	a0,a5,a7
    426c:	24a76d63          	bltu	a4,a0,44c6 <_malloc_r+0x46e>
    4270:	10007e37          	lui	t3,0x10007
    4274:	950e0e13          	addi	t3,t3,-1712 # 10006950 <__malloc_current_mallinfo>
    4278:	000e2583          	lw	a1,0(t3)
    427c:	95b2                	add	a1,a1,a2
    427e:	00be2023          	sw	a1,0(t3)
    4282:	32e50d63          	beq	a0,a4,45bc <_malloc_r+0x564>
    4286:	57432f03          	lw	t5,1396(t1) # 10000574 <__malloc_sbrk_base>
    428a:	5efd                	li	t4,-1
    428c:	35df0463          	beq	t5,t4,45d4 <_malloc_r+0x57c>
    4290:	40a70533          	sub	a0,a4,a0
    4294:	95aa                	add	a1,a1,a0
    4296:	00be2023          	sw	a1,0(t3)
    429a:	00777313          	andi	t1,a4,7
    429e:	2a030663          	beqz	t1,454a <_malloc_r+0x4f2>
    42a2:	9b61                	andi	a4,a4,-8
    42a4:	6585                	lui	a1,0x1
    42a6:	0721                	addi	a4,a4,8 # fffff008 <_stack_top+0xeffef008>
    42a8:	05a1                	addi	a1,a1,8 # 1008 <get_new_move+0x3a6>
    42aa:	963a                	add	a2,a2,a4
    42ac:	406585b3          	sub	a1,a1,t1
    42b0:	8d91                	sub	a1,a1,a2
    42b2:	05d2                	slli	a1,a1,0x14
    42b4:	81d1                	srli	a1,a1,0x14
    42b6:	8522                	mv	a0,s0
    42b8:	d442                	sw	a6,40(sp)
    42ba:	d272                	sw	t3,36(sp)
    42bc:	d036                	sw	a3,32(sp)
    42be:	ce3e                	sw	a5,28(sp)
    42c0:	cc46                	sw	a7,24(sp)
    42c2:	ca3a                	sw	a4,20(sp)
    42c4:	c81a                	sw	t1,16(sp)
    42c6:	c632                	sw	a2,12(sp)
    42c8:	d62e                	sw	a1,44(sp)
    42ca:	2ee9                	jal	46a4 <_sbrk_r>
    42cc:	5efd                	li	t4,-1
    42ce:	4632                	lw	a2,12(sp)
    42d0:	4342                	lw	t1,16(sp)
    42d2:	4752                	lw	a4,20(sp)
    42d4:	48e2                	lw	a7,24(sp)
    42d6:	47f2                	lw	a5,28(sp)
    42d8:	5682                	lw	a3,32(sp)
    42da:	5e12                	lw	t3,36(sp)
    42dc:	5822                	lw	a6,40(sp)
    42de:	35d50463          	beq	a0,t4,4626 <_malloc_r+0x5ce>
    42e2:	55b2                	lw	a1,44(sp)
    42e4:	8d19                	sub	a0,a0,a4
    42e6:	00b50633          	add	a2,a0,a1
    42ea:	000e2503          	lw	a0,0(t3)
    42ee:	00e82423          	sw	a4,8(a6)
    42f2:	00166613          	ori	a2,a2,1
    42f6:	95aa                	add	a1,a1,a0
    42f8:	c350                	sw	a2,4(a4)
    42fa:	00be2023          	sw	a1,0(t3)
    42fe:	03078563          	beq	a5,a6,4328 <_malloc_r+0x2d0>
    4302:	453d                	li	a0,15
    4304:	23157363          	bgeu	a0,a7,452a <_malloc_r+0x4d2>
    4308:	43d0                	lw	a2,4(a5)
    430a:	ff488713          	addi	a4,a7,-12
    430e:	9b61                	andi	a4,a4,-8
    4310:	8a05                	andi	a2,a2,1
    4312:	8e59                	or	a2,a2,a4
    4314:	c3d0                	sw	a2,4(a5)
    4316:	4895                	li	a7,5
    4318:	00e78633          	add	a2,a5,a4
    431c:	01162223          	sw	a7,4(a2) # 10004 <_data_load_start+0xa6ec>
    4320:	01162423          	sw	a7,8(a2)
    4324:	2ee56463          	bltu	a0,a4,460c <_malloc_r+0x5b4>
    4328:	85c1a703          	lw	a4,-1956(gp) # 100005d0 <__malloc_max_sbrked_mem>
    432c:	00b77463          	bgeu	a4,a1,4334 <_malloc_r+0x2dc>
    4330:	84b1ae23          	sw	a1,-1956(gp) # 100005d0 <__malloc_max_sbrked_mem>
    4334:	8581a703          	lw	a4,-1960(gp) # 100005cc <__malloc_max_total_mem>
    4338:	00b77463          	bgeu	a4,a1,4340 <_malloc_r+0x2e8>
    433c:	84b1ac23          	sw	a1,-1960(gp) # 100005cc <__malloc_max_total_mem>
    4340:	00882783          	lw	a5,8(a6)
    4344:	43d0                	lw	a2,4(a5)
    4346:	9a71                	andi	a2,a2,-4
    4348:	40d60733          	sub	a4,a2,a3
    434c:	01072593          	slti	a1,a4,16
    4350:	00d63633          	sltu	a2,a2,a3
    4354:	8e4d                	or	a2,a2,a1
    4356:	1c061c63          	bnez	a2,452e <_malloc_r+0x4d6>
    435a:	0016e613          	ori	a2,a3,1
    435e:	c3d0                	sw	a2,4(a5)
    4360:	96be                	add	a3,a3,a5
    4362:	c63e                	sw	a5,12(sp)
    4364:	00176713          	ori	a4,a4,1
    4368:	00d82423          	sw	a3,8(a6)
    436c:	8522                	mv	a0,s0
    436e:	c2d8                	sw	a4,4(a3)
    4370:	2cdd                	jal	4666 <__malloc_unlock>
    4372:	47b2                	lw	a5,12(sp)
    4374:	50f2                	lw	ra,60(sp)
    4376:	5462                	lw	s0,56(sp)
    4378:	00878513          	addi	a0,a5,8
    437c:	6121                	addi	sp,sp,64
    437e:	8082                	ret
    4380:	00482303          	lw	t1,4(a6)
    4384:	b511                	j	4188 <_malloc_r+0x130>
    4386:	88f2                	mv	a7,t3
    4388:	b355                	j	412c <_malloc_r+0xd4>
    438a:	4790                	lw	a2,8(a5)
    438c:	973e                	add	a4,a4,a5
    438e:	4354                	lw	a3,4(a4)
    4390:	c64c                	sw	a1,12(a2)
    4392:	c63e                	sw	a5,12(sp)
    4394:	0016e693          	ori	a3,a3,1
    4398:	c590                	sw	a2,8(a1)
    439a:	8522                	mv	a0,s0
    439c:	c354                	sw	a3,4(a4)
    439e:	24e1                	jal	4666 <__malloc_unlock>
    43a0:	47b2                	lw	a5,12(sp)
    43a2:	50f2                	lw	ra,60(sp)
    43a4:	5462                	lw	s0,56(sp)
    43a6:	00878513          	addi	a0,a5,8
    43aa:	6121                	addi	sp,sp,64
    43ac:	8082                	ret
    43ae:	475c                	lw	a5,12(a4)
    43b0:	0889                	addi	a7,a7,2
    43b2:	d6f70de3          	beq	a4,a5,412c <_malloc_r+0xd4>
    43b6:	b9d9                	j	408c <_malloc_r+0x34>
    43b8:	00955713          	srli	a4,a0,0x9
    43bc:	4611                	li	a2,4
    43be:	0ee67c63          	bgeu	a2,a4,44b6 <_malloc_r+0x45e>
    43c2:	4651                	li	a2,20
    43c4:	1ce66363          	bltu	a2,a4,458a <_malloc_r+0x532>
    43c8:	05c70593          	addi	a1,a4,92
    43cc:	058e                	slli	a1,a1,0x3
    43ce:	05b70613          	addi	a2,a4,91
    43d2:	95c2                	add	a1,a1,a6
    43d4:	4198                	lw	a4,0(a1)
    43d6:	15e1                	addi	a1,a1,-8
    43d8:	00e59663          	bne	a1,a4,43e4 <_malloc_r+0x38c>
    43dc:	aab1                	j	4538 <_malloc_r+0x4e0>
    43de:	4718                	lw	a4,8(a4)
    43e0:	00e58663          	beq	a1,a4,43ec <_malloc_r+0x394>
    43e4:	4350                	lw	a2,4(a4)
    43e6:	9a71                	andi	a2,a2,-4
    43e8:	fec56be3          	bltu	a0,a2,43de <_malloc_r+0x386>
    43ec:	474c                	lw	a1,12(a4)
    43ee:	c7cc                	sw	a1,12(a5)
    43f0:	c798                	sw	a4,8(a5)
    43f2:	c59c                	sw	a5,8(a1)
    43f4:	c75c                	sw	a5,12(a4)
    43f6:	bb49                	j	4188 <_malloc_r+0x130>
    43f8:	47d1                	li	a5,20
    43fa:	0f17f263          	bgeu	a5,a7,44de <_malloc_r+0x486>
    43fe:	05400793          	li	a5,84
    4402:	1b17e063          	bltu	a5,a7,45a2 <_malloc_r+0x54a>
    4406:	00c6d893          	srli	a7,a3,0xc
    440a:	06f88e13          	addi	t3,a7,111
    440e:	003e1513          	slli	a0,t3,0x3
    4412:	06e88893          	addi	a7,a7,110
    4416:	b1e5                	j	40fe <_malloc_r+0xa6>
    4418:	0f85                	addi	t6,t6,1
    441a:	003ff793          	andi	a5,t6,3
    441e:	0321                	addi	t1,t1,8
    4420:	cbf9                	beqz	a5,44f6 <_malloc_r+0x49e>
    4422:	00c32703          	lw	a4,12(t1)
    4426:	bb79                	j	41c4 <_malloc_r+0x16c>
    4428:	4788                	lw	a0,8(a5)
    442a:	0016e893          	ori	a7,a3,1
    442e:	0117a223          	sw	a7,4(a5)
    4432:	c558                	sw	a4,12(a0)
    4434:	c708                	sw	a0,8(a4)
    4436:	96be                	add	a3,a3,a5
    4438:	00d82a23          	sw	a3,20(a6)
    443c:	00d82823          	sw	a3,16(a6)
    4440:	0015e713          	ori	a4,a1,1
    4444:	963e                	add	a2,a2,a5
    4446:	01c6a623          	sw	t3,12(a3)
    444a:	01c6a423          	sw	t3,8(a3)
    444e:	c2d8                	sw	a4,4(a3)
    4450:	8522                	mv	a0,s0
    4452:	c20c                	sw	a1,0(a2)
    4454:	c63e                	sw	a5,12(sp)
    4456:	2c01                	jal	4666 <__malloc_unlock>
    4458:	47b2                	lw	a5,12(sp)
    445a:	00878513          	addi	a0,a5,8
    445e:	b9b9                	j	40bc <_malloc_r+0x64>
    4460:	0036d893          	srli	a7,a3,0x3
    4464:	00868713          	addi	a4,a3,8
    4468:	b901                	j	4078 <_malloc_r+0x20>
    446a:	00a786b3          	add	a3,a5,a0
    446e:	42d8                	lw	a4,4(a3)
    4470:	c63e                	sw	a5,12(sp)
    4472:	8522                	mv	a0,s0
    4474:	00176713          	ori	a4,a4,1
    4478:	c2d8                	sw	a4,4(a3)
    447a:	22f5                	jal	4666 <__malloc_unlock>
    447c:	47b2                	lw	a5,12(sp)
    447e:	00878513          	addi	a0,a5,8
    4482:	b92d                	j	40bc <_malloc_r+0x64>
    4484:	0016e613          	ori	a2,a3,1
    4488:	c3d0                	sw	a2,4(a5)
    448a:	96be                	add	a3,a3,a5
    448c:	00d82a23          	sw	a3,20(a6)
    4490:	00d82823          	sw	a3,16(a6)
    4494:	00176593          	ori	a1,a4,1
    4498:	00a78633          	add	a2,a5,a0
    449c:	01c6a623          	sw	t3,12(a3)
    44a0:	01c6a423          	sw	t3,8(a3)
    44a4:	c2cc                	sw	a1,4(a3)
    44a6:	8522                	mv	a0,s0
    44a8:	c218                	sw	a4,0(a2)
    44aa:	c63e                	sw	a5,12(sp)
    44ac:	2a6d                	jal	4666 <__malloc_unlock>
    44ae:	47b2                	lw	a5,12(sp)
    44b0:	00878513          	addi	a0,a5,8
    44b4:	b121                	j	40bc <_malloc_r+0x64>
    44b6:	00655713          	srli	a4,a0,0x6
    44ba:	03970593          	addi	a1,a4,57
    44be:	058e                	slli	a1,a1,0x3
    44c0:	03870613          	addi	a2,a4,56
    44c4:	b739                	j	43d2 <_malloc_r+0x37a>
    44c6:	e7079de3          	bne	a5,a6,4340 <_malloc_r+0x2e8>
    44ca:	10007e37          	lui	t3,0x10007
    44ce:	950e0e13          	addi	t3,t3,-1712 # 10006950 <__malloc_current_mallinfo>
    44d2:	000e2583          	lw	a1,0(t3)
    44d6:	95b2                	add	a1,a1,a2
    44d8:	00be2023          	sw	a1,0(t3)
    44dc:	b36d                	j	4286 <_malloc_r+0x22e>
    44de:	05c88e13          	addi	t3,a7,92
    44e2:	003e1513          	slli	a0,t3,0x3
    44e6:	05b88893          	addi	a7,a7,91
    44ea:	b911                	j	40fe <_malloc_r+0xa6>
    44ec:	008f2783          	lw	a5,8(t5)
    44f0:	18fd                	addi	a7,a7,-1
    44f2:	17e79663          	bne	a5,t5,465e <_malloc_r+0x606>
    44f6:	0038f793          	andi	a5,a7,3
    44fa:	1f61                	addi	t5,t5,-8
    44fc:	fbe5                	bnez	a5,44ec <_malloc_r+0x494>
    44fe:	00482703          	lw	a4,4(a6)
    4502:	fff54793          	not	a5,a0
    4506:	8ff9                	and	a5,a5,a4
    4508:	00f82223          	sw	a5,4(a6)
    450c:	0506                	slli	a0,a0,0x1
    450e:	cea7ede3          	bltu	a5,a0,4208 <_malloc_r+0x1b0>
    4512:	ce050be3          	beqz	a0,4208 <_malloc_r+0x1b0>
    4516:	00f57733          	and	a4,a0,a5
    451a:	e711                	bnez	a4,4526 <_malloc_r+0x4ce>
    451c:	0506                	slli	a0,a0,0x1
    451e:	00f57733          	and	a4,a0,a5
    4522:	0f91                	addi	t6,t6,4
    4524:	df65                	beqz	a4,451c <_malloc_r+0x4c4>
    4526:	88fe                	mv	a7,t6
    4528:	b179                	j	41b6 <_malloc_r+0x15e>
    452a:	4785                	li	a5,1
    452c:	c35c                	sw	a5,4(a4)
    452e:	8522                	mv	a0,s0
    4530:	2a1d                	jal	4666 <__malloc_unlock>
    4532:	b661                	j	40ba <_malloc_r+0x62>
    4534:	0641                	addi	a2,a2,16
    4536:	b331                	j	4242 <_malloc_r+0x1ea>
    4538:	8609                	srai	a2,a2,0x2
    453a:	4505                	li	a0,1
    453c:	00c51633          	sll	a2,a0,a2
    4540:	00c36333          	or	t1,t1,a2
    4544:	00682223          	sw	t1,4(a6)
    4548:	b55d                	j	43ee <_malloc_r+0x396>
    454a:	00c705b3          	add	a1,a4,a2
    454e:	40b005b3          	neg	a1,a1
    4552:	05d2                	slli	a1,a1,0x14
    4554:	81d1                	srli	a1,a1,0x14
    4556:	8522                	mv	a0,s0
    4558:	d242                	sw	a6,36(sp)
    455a:	d072                	sw	t3,32(sp)
    455c:	ce36                	sw	a3,28(sp)
    455e:	cc3e                	sw	a5,24(sp)
    4560:	ca46                	sw	a7,20(sp)
    4562:	c832                	sw	a2,16(sp)
    4564:	c63a                	sw	a4,12(sp)
    4566:	d42e                	sw	a1,40(sp)
    4568:	2a35                	jal	46a4 <_sbrk_r>
    456a:	537d                	li	t1,-1
    456c:	4732                	lw	a4,12(sp)
    456e:	4642                	lw	a2,16(sp)
    4570:	48d2                	lw	a7,20(sp)
    4572:	47e2                	lw	a5,24(sp)
    4574:	46f2                	lw	a3,28(sp)
    4576:	5e02                	lw	t3,32(sp)
    4578:	5812                	lw	a6,36(sp)
    457a:	4581                	li	a1,0
    457c:	d66507e3          	beq	a0,t1,42ea <_malloc_r+0x292>
    4580:	55a2                	lw	a1,40(sp)
    4582:	8d19                	sub	a0,a0,a4
    4584:	00b50633          	add	a2,a0,a1
    4588:	b38d                	j	42ea <_malloc_r+0x292>
    458a:	05400613          	li	a2,84
    458e:	04e66663          	bltu	a2,a4,45da <_malloc_r+0x582>
    4592:	00c55713          	srli	a4,a0,0xc
    4596:	06f70593          	addi	a1,a4,111
    459a:	058e                	slli	a1,a1,0x3
    459c:	06e70613          	addi	a2,a4,110
    45a0:	bd0d                	j	43d2 <_malloc_r+0x37a>
    45a2:	15400793          	li	a5,340
    45a6:	0517e663          	bltu	a5,a7,45f2 <_malloc_r+0x59a>
    45aa:	00f6d893          	srli	a7,a3,0xf
    45ae:	07888e13          	addi	t3,a7,120
    45b2:	003e1513          	slli	a0,t3,0x3
    45b6:	07788893          	addi	a7,a7,119
    45ba:	b691                	j	40fe <_malloc_r+0xa6>
    45bc:	01451e93          	slli	t4,a0,0x14
    45c0:	cc0e93e3          	bnez	t4,4286 <_malloc_r+0x22e>
    45c4:	00882703          	lw	a4,8(a6)
    45c8:	00c887b3          	add	a5,a7,a2
    45cc:	0017e793          	ori	a5,a5,1
    45d0:	c35c                	sw	a5,4(a4)
    45d2:	bb99                	j	4328 <_malloc_r+0x2d0>
    45d4:	56e32a23          	sw	a4,1396(t1)
    45d8:	b1c9                	j	429a <_malloc_r+0x242>
    45da:	15400613          	li	a2,340
    45de:	04e66963          	bltu	a2,a4,4630 <_malloc_r+0x5d8>
    45e2:	00f55713          	srli	a4,a0,0xf
    45e6:	07870593          	addi	a1,a4,120
    45ea:	058e                	slli	a1,a1,0x3
    45ec:	07770613          	addi	a2,a4,119
    45f0:	b3cd                	j	43d2 <_malloc_r+0x37a>
    45f2:	55400793          	li	a5,1364
    45f6:	0517ed63          	bltu	a5,a7,4650 <_malloc_r+0x5f8>
    45fa:	0126d893          	srli	a7,a3,0x12
    45fe:	07d88e13          	addi	t3,a7,125
    4602:	003e1513          	slli	a0,t3,0x3
    4606:	07c88893          	addi	a7,a7,124
    460a:	bcd5                	j	40fe <_malloc_r+0xa6>
    460c:	00878593          	addi	a1,a5,8
    4610:	8522                	mv	a0,s0
    4612:	ca42                	sw	a6,20(sp)
    4614:	c872                	sw	t3,16(sp)
    4616:	c636                	sw	a3,12(sp)
    4618:	2161                	jal	4aa0 <_free_r>
    461a:	4e42                	lw	t3,16(sp)
    461c:	4852                	lw	a6,20(sp)
    461e:	46b2                	lw	a3,12(sp)
    4620:	000e2583          	lw	a1,0(t3)
    4624:	b311                	j	4328 <_malloc_r+0x2d0>
    4626:	1361                	addi	t1,t1,-8
    4628:	961a                	add	a2,a2,t1
    462a:	8e19                	sub	a2,a2,a4
    462c:	4581                	li	a1,0
    462e:	b975                	j	42ea <_malloc_r+0x292>
    4630:	55400e93          	li	t4,1364
    4634:	3f800593          	li	a1,1016
    4638:	07e00613          	li	a2,126
    463c:	d8eeebe3          	bltu	t4,a4,43d2 <_malloc_r+0x37a>
    4640:	01255713          	srli	a4,a0,0x12
    4644:	07d70593          	addi	a1,a4,125
    4648:	058e                	slli	a1,a1,0x3
    464a:	07c70613          	addi	a2,a4,124
    464e:	b351                	j	43d2 <_malloc_r+0x37a>
    4650:	3f800513          	li	a0,1016
    4654:	07f00e13          	li	t3,127
    4658:	07e00893          	li	a7,126
    465c:	b44d                	j	40fe <_malloc_r+0xa6>
    465e:	00482783          	lw	a5,4(a6)
    4662:	b56d                	j	450c <_malloc_r+0x4b4>

00004664 <__malloc_lock>:
    4664:	8082                	ret

00004666 <__malloc_unlock>:
    4666:	8082                	ret

00004668 <memcmp>:
    4668:	468d                	li	a3,3
    466a:	00c6fb63          	bgeu	a3,a2,4680 <memcmp+0x18>
    466e:	4118                	lw	a4,0(a0)
    4670:	419c                	lw	a5,0(a1)
    4672:	00f71863          	bne	a4,a5,4682 <memcmp+0x1a>
    4676:	1671                	addi	a2,a2,-4
    4678:	0511                	addi	a0,a0,4
    467a:	0591                	addi	a1,a1,4
    467c:	fec6e9e3          	bltu	a3,a2,466e <memcmp+0x6>
    4680:	c205                	beqz	a2,46a0 <memcmp+0x38>
    4682:	962a                	add	a2,a2,a0
    4684:	a019                	j	468a <memcmp+0x22>
    4686:	00c50d63          	beq	a0,a2,46a0 <memcmp+0x38>
    468a:	00054783          	lbu	a5,0(a0)
    468e:	0005c703          	lbu	a4,0(a1)
    4692:	0505                	addi	a0,a0,1
    4694:	0585                	addi	a1,a1,1
    4696:	fee788e3          	beq	a5,a4,4686 <memcmp+0x1e>
    469a:	40e78533          	sub	a0,a5,a4
    469e:	8082                	ret
    46a0:	4501                	li	a0,0
    46a2:	8082                	ret

000046a4 <_sbrk_r>:
    46a4:	1141                	addi	sp,sp,-16
    46a6:	c422                	sw	s0,8(sp)
    46a8:	c226                	sw	s1,4(sp)
    46aa:	84aa                	mv	s1,a0
    46ac:	852e                	mv	a0,a1
    46ae:	c606                	sw	ra,12(sp)
    46b0:	8601a423          	sw	zero,-1944(gp) # 100005dc <errno>
    46b4:	f44fe0ef          	jal	2df8 <_sbrk>
    46b8:	57fd                	li	a5,-1
    46ba:	00f50763          	beq	a0,a5,46c8 <_sbrk_r+0x24>
    46be:	40b2                	lw	ra,12(sp)
    46c0:	4422                	lw	s0,8(sp)
    46c2:	4492                	lw	s1,4(sp)
    46c4:	0141                	addi	sp,sp,16
    46c6:	8082                	ret
    46c8:	8681a783          	lw	a5,-1944(gp) # 100005dc <errno>
    46cc:	dbed                	beqz	a5,46be <_sbrk_r+0x1a>
    46ce:	40b2                	lw	ra,12(sp)
    46d0:	4422                	lw	s0,8(sp)
    46d2:	c09c                	sw	a5,0(s1)
    46d4:	4492                	lw	s1,4(sp)
    46d6:	0141                	addi	sp,sp,16
    46d8:	8082                	ret

000046da <__errno>:
    46da:	100007b7          	lui	a5,0x10000
    46de:	57c7a503          	lw	a0,1404(a5) # 1000057c <_impure_ptr>
    46e2:	8082                	ret

000046e4 <memset>:
    46e4:	47fd                	li	a5,31
    46e6:	86aa                	mv	a3,a0
    46e8:	0ec7fa63          	bgeu	a5,a2,47dc <memset+0xf8>
    46ec:	0036f713          	andi	a4,a3,3
    46f0:	cf19                	beqz	a4,470e <memset+0x2a>
    46f2:	00000297          	auipc	t0,0x0
    46f6:	00271313          	slli	t1,a4,0x2
    46fa:	929a                	add	t0,t0,t1
    46fc:	8306                	mv	t1,ra
    46fe:	166280e7          	jalr	358(t0) # 4858 <memset+0x174>
    4702:	809a                	mv	ra,t1
    4704:	1771                	addi	a4,a4,-4
    4706:	963a                	add	a2,a2,a4
    4708:	8e99                	sub	a3,a3,a4
    470a:	0cc7f963          	bgeu	a5,a2,47dc <memset+0xf8>
    470e:	e199                	bnez	a1,4714 <memset+0x30>
    4710:	a821                	j	4728 <memset+0x44>
    4712:	0001                	nop
    4714:	0ff5f593          	zext.b	a1,a1
    4718:	00859293          	slli	t0,a1,0x8
    471c:	0055e5b3          	or	a1,a1,t0
    4720:	01059293          	slli	t0,a1,0x10
    4724:	0055e5b3          	or	a1,a1,t0
    4728:	ffc67293          	andi	t0,a2,-4
    472c:	00568333          	add	t1,a3,t0
    4730:	07c2f293          	andi	t0,t0,124
    4734:	00028e63          	beqz	t0,4750 <memset+0x6c>
    4738:	405002b3          	neg	t0,t0
    473c:	08028293          	addi	t0,t0,128
    4740:	405686b3          	sub	a3,a3,t0
    4744:	00000397          	auipc	t2,0x0
    4748:	9396                	add	t2,t2,t0
    474a:	00c38067          	jr	12(t2) # 4750 <memset+0x6c>
    474e:	0001                	nop
    4750:	00b6a023          	sw	a1,0(a3)
    4754:	00b6a223          	sw	a1,4(a3)
    4758:	00b6a423          	sw	a1,8(a3)
    475c:	00b6a623          	sw	a1,12(a3)
    4760:	00b6a823          	sw	a1,16(a3)
    4764:	00b6aa23          	sw	a1,20(a3)
    4768:	00b6ac23          	sw	a1,24(a3)
    476c:	00b6ae23          	sw	a1,28(a3)
    4770:	02b6a023          	sw	a1,32(a3)
    4774:	02b6a223          	sw	a1,36(a3)
    4778:	02b6a423          	sw	a1,40(a3)
    477c:	02b6a623          	sw	a1,44(a3)
    4780:	02b6a823          	sw	a1,48(a3)
    4784:	02b6aa23          	sw	a1,52(a3)
    4788:	02b6ac23          	sw	a1,56(a3)
    478c:	02b6ae23          	sw	a1,60(a3)
    4790:	04b6a023          	sw	a1,64(a3)
    4794:	04b6a223          	sw	a1,68(a3)
    4798:	04b6a423          	sw	a1,72(a3)
    479c:	04b6a623          	sw	a1,76(a3)
    47a0:	04b6a823          	sw	a1,80(a3)
    47a4:	04b6aa23          	sw	a1,84(a3)
    47a8:	04b6ac23          	sw	a1,88(a3)
    47ac:	04b6ae23          	sw	a1,92(a3)
    47b0:	06b6a023          	sw	a1,96(a3)
    47b4:	06b6a223          	sw	a1,100(a3)
    47b8:	06b6a423          	sw	a1,104(a3)
    47bc:	06b6a623          	sw	a1,108(a3)
    47c0:	06b6a823          	sw	a1,112(a3)
    47c4:	06b6aa23          	sw	a1,116(a3)
    47c8:	06b6ac23          	sw	a1,120(a3)
    47cc:	06b6ae23          	sw	a1,124(a3)
    47d0:	08068693          	addi	a3,a3,128
    47d4:	f666eee3          	bltu	a3,t1,4750 <memset+0x6c>
    47d8:	8a0d                	andi	a2,a2,3
    47da:	c659                	beqz	a2,4868 <memset+0x184>
    47dc:	00000297          	auipc	t0,0x0
    47e0:	40c78633          	sub	a2,a5,a2
    47e4:	060a                	slli	a2,a2,0x2
    47e6:	92b2                	add	t0,t0,a2
    47e8:	01028067          	jr	16(t0) # 47ec <memset+0x108>
    47ec:	00b68f23          	sb	a1,30(a3)
    47f0:	00b68ea3          	sb	a1,29(a3)
    47f4:	00b68e23          	sb	a1,28(a3)
    47f8:	00b68da3          	sb	a1,27(a3)
    47fc:	00b68d23          	sb	a1,26(a3)
    4800:	00b68ca3          	sb	a1,25(a3)
    4804:	00b68c23          	sb	a1,24(a3)
    4808:	00b68ba3          	sb	a1,23(a3)
    480c:	00b68b23          	sb	a1,22(a3)
    4810:	00b68aa3          	sb	a1,21(a3)
    4814:	00b68a23          	sb	a1,20(a3)
    4818:	00b689a3          	sb	a1,19(a3)
    481c:	00b68923          	sb	a1,18(a3)
    4820:	00b688a3          	sb	a1,17(a3)
    4824:	00b68823          	sb	a1,16(a3)
    4828:	00b687a3          	sb	a1,15(a3)
    482c:	00b68723          	sb	a1,14(a3)
    4830:	00b686a3          	sb	a1,13(a3)
    4834:	00b68623          	sb	a1,12(a3)
    4838:	00b685a3          	sb	a1,11(a3)
    483c:	00b68523          	sb	a1,10(a3)
    4840:	00b684a3          	sb	a1,9(a3)
    4844:	00b68423          	sb	a1,8(a3)
    4848:	00b683a3          	sb	a1,7(a3)
    484c:	00b68323          	sb	a1,6(a3)
    4850:	00b682a3          	sb	a1,5(a3)
    4854:	00b68223          	sb	a1,4(a3)
    4858:	00b681a3          	sb	a1,3(a3)
    485c:	00b68123          	sb	a1,2(a3)
    4860:	00b680a3          	sb	a1,1(a3)
    4864:	00b68023          	sb	a1,0(a3)
    4868:	8082                	ret

0000486a <memcpy>:
    486a:	478d                	li	a5,3
    486c:	00c50733          	add	a4,a0,a2
    4870:	08c7f363          	bgeu	a5,a2,48f6 <memcpy+0x8c>
    4874:	00a5c7b3          	xor	a5,a1,a0
    4878:	8b8d                	andi	a5,a5,3
    487a:	e7d5                	bnez	a5,4926 <memcpy+0xbc>
    487c:	00357693          	andi	a3,a0,3
    4880:	87aa                	mv	a5,a0
    4882:	12069863          	bnez	a3,49b2 <memcpy+0x148>
    4886:	ffc77613          	andi	a2,a4,-4
    488a:	40f60833          	sub	a6,a2,a5
    488e:	02000693          	li	a3,32
    4892:	0106c563          	blt	a3,a6,489c <memcpy+0x32>
    4896:	06e7ed63          	bltu	a5,a4,4910 <memcpy+0xa6>
    489a:	8082                	ret
    489c:	0005a803          	lw	a6,0(a1)
    48a0:	0045a283          	lw	t0,4(a1)
    48a4:	0085af83          	lw	t6,8(a1)
    48a8:	00c5af03          	lw	t5,12(a1)
    48ac:	0105ae83          	lw	t4,16(a1)
    48b0:	0145ae03          	lw	t3,20(a1)
    48b4:	0185a303          	lw	t1,24(a1)
    48b8:	01c5a883          	lw	a7,28(a1)
    48bc:	02458593          	addi	a1,a1,36
    48c0:	0107a023          	sw	a6,0(a5)
    48c4:	ffc5a803          	lw	a6,-4(a1)
    48c8:	0057a223          	sw	t0,4(a5)
    48cc:	01f7a423          	sw	t6,8(a5)
    48d0:	01e7a623          	sw	t5,12(a5)
    48d4:	01d7a823          	sw	t4,16(a5)
    48d8:	01c7aa23          	sw	t3,20(a5)
    48dc:	0067ac23          	sw	t1,24(a5)
    48e0:	0117ae23          	sw	a7,28(a5)
    48e4:	02478793          	addi	a5,a5,36
    48e8:	ff07ae23          	sw	a6,-4(a5)
    48ec:	40f60833          	sub	a6,a2,a5
    48f0:	fb06c6e3          	blt	a3,a6,489c <memcpy+0x32>
    48f4:	b74d                	j	4896 <memcpy+0x2c>
    48f6:	fae572e3          	bgeu	a0,a4,489a <memcpy+0x30>
    48fa:	962e                	add	a2,a2,a1
    48fc:	87aa                	mv	a5,a0
    48fe:	0005c703          	lbu	a4,0(a1)
    4902:	0585                	addi	a1,a1,1
    4904:	0785                	addi	a5,a5,1
    4906:	fee78fa3          	sb	a4,-1(a5)
    490a:	fec59ae3          	bne	a1,a2,48fe <memcpy+0x94>
    490e:	8082                	ret
    4910:	8f1d                	sub	a4,a4,a5
    4912:	972e                	add	a4,a4,a1
    4914:	0005c683          	lbu	a3,0(a1)
    4918:	0585                	addi	a1,a1,1
    491a:	0785                	addi	a5,a5,1
    491c:	fed78fa3          	sb	a3,-1(a5)
    4920:	feb71ae3          	bne	a4,a1,4914 <memcpy+0xaa>
    4924:	8082                	ret
    4926:	40a008b3          	neg	a7,a0
    492a:	0038f893          	andi	a7,a7,3
    492e:	01150eb3          	add	t4,a0,a7
    4932:	87aa                	mv	a5,a0
    4934:	98ae                	add	a7,a7,a1
    4936:	01d57a63          	bgeu	a0,t4,494a <memcpy+0xe0>
    493a:	0005c683          	lbu	a3,0(a1)
    493e:	0585                	addi	a1,a1,1
    4940:	0785                	addi	a5,a5,1
    4942:	fed78fa3          	sb	a3,-1(a5)
    4946:	feb89ae3          	bne	a7,a1,493a <memcpy+0xd0>
    494a:	ffc77313          	andi	t1,a4,-4
    494e:	86c6                	mv	a3,a7
    4950:	046ef363          	bgeu	t4,t1,4996 <memcpy+0x12c>
    4954:	87c6                	mv	a5,a7
    4956:	8876                	mv	a6,t4
    4958:	0017c583          	lbu	a1,1(a5)
    495c:	0007ce03          	lbu	t3,0(a5)
    4960:	0027c603          	lbu	a2,2(a5)
    4964:	0037c683          	lbu	a3,3(a5)
    4968:	05a2                	slli	a1,a1,0x8
    496a:	01c5e5b3          	or	a1,a1,t3
    496e:	0642                	slli	a2,a2,0x10
    4970:	8e4d                	or	a2,a2,a1
    4972:	06e2                	slli	a3,a3,0x18
    4974:	0811                	addi	a6,a6,4
    4976:	8ed1                	or	a3,a3,a2
    4978:	fed82e23          	sw	a3,-4(a6)
    497c:	0791                	addi	a5,a5,4
    497e:	fc686de3          	bltu	a6,t1,4958 <memcpy+0xee>
    4982:	fff30793          	addi	a5,t1,-1
    4986:	41d787b3          	sub	a5,a5,t4
    498a:	9bf1                	andi	a5,a5,-4
    498c:	0891                	addi	a7,a7,4
    498e:	0e91                	addi	t4,t4,4
    4990:	00f886b3          	add	a3,a7,a5
    4994:	9ebe                	add	t4,t4,a5
    4996:	f0eef2e3          	bgeu	t4,a4,489a <memcpy+0x30>
    499a:	41d70733          	sub	a4,a4,t4
    499e:	9736                	add	a4,a4,a3
    49a0:	0006c783          	lbu	a5,0(a3)
    49a4:	0685                	addi	a3,a3,1
    49a6:	0e85                	addi	t4,t4,1
    49a8:	fefe8fa3          	sb	a5,-1(t4)
    49ac:	fee69ae3          	bne	a3,a4,49a0 <memcpy+0x136>
    49b0:	8082                	ret
    49b2:	4811                	li	a6,4
    49b4:	40d80833          	sub	a6,a6,a3
    49b8:	010507b3          	add	a5,a0,a6
    49bc:	86aa                	mv	a3,a0
    49be:	982e                	add	a6,a6,a1
    49c0:	00f57a63          	bgeu	a0,a5,49d4 <memcpy+0x16a>
    49c4:	0005c603          	lbu	a2,0(a1)
    49c8:	0585                	addi	a1,a1,1
    49ca:	0685                	addi	a3,a3,1
    49cc:	fec68fa3          	sb	a2,-1(a3)
    49d0:	feb81ae3          	bne	a6,a1,49c4 <memcpy+0x15a>
    49d4:	85c2                	mv	a1,a6
    49d6:	bd45                	j	4886 <memcpy+0x1c>

000049d8 <_malloc_trim_r>:
    49d8:	1101                	addi	sp,sp,-32
    49da:	c84a                	sw	s2,16(sp)
    49dc:	10000937          	lui	s2,0x10000
    49e0:	cc22                	sw	s0,24(sp)
    49e2:	ca26                	sw	s1,20(sp)
    49e4:	c64e                	sw	s3,12(sp)
    49e6:	842e                	mv	s0,a1
    49e8:	ce06                	sw	ra,28(sp)
    49ea:	89aa                	mv	s3,a0
    49ec:	04090913          	addi	s2,s2,64 # 10000040 <__malloc_av_>
    49f0:	3995                	jal	4664 <__malloc_lock>
    49f2:	00892783          	lw	a5,8(s2)
    49f6:	6705                	lui	a4,0x1
    49f8:	43c4                	lw	s1,4(a5)
    49fa:	98f1                	andi	s1,s1,-4
    49fc:	7f048793          	addi	a5,s1,2032
    4a00:	7ff78793          	addi	a5,a5,2047
    4a04:	40878433          	sub	s0,a5,s0
    4a08:	8031                	srli	s0,s0,0xc
    4a0a:	147d                	addi	s0,s0,-1
    4a0c:	0432                	slli	s0,s0,0xc
    4a0e:	00e44a63          	blt	s0,a4,4a22 <_malloc_trim_r+0x4a>
    4a12:	4581                	li	a1,0
    4a14:	854e                	mv	a0,s3
    4a16:	3179                	jal	46a4 <_sbrk_r>
    4a18:	00892783          	lw	a5,8(s2)
    4a1c:	97a6                	add	a5,a5,s1
    4a1e:	00f50c63          	beq	a0,a5,4a36 <_malloc_trim_r+0x5e>
    4a22:	854e                	mv	a0,s3
    4a24:	3189                	jal	4666 <__malloc_unlock>
    4a26:	40f2                	lw	ra,28(sp)
    4a28:	4462                	lw	s0,24(sp)
    4a2a:	44d2                	lw	s1,20(sp)
    4a2c:	4942                	lw	s2,16(sp)
    4a2e:	49b2                	lw	s3,12(sp)
    4a30:	4501                	li	a0,0
    4a32:	6105                	addi	sp,sp,32
    4a34:	8082                	ret
    4a36:	408005b3          	neg	a1,s0
    4a3a:	854e                	mv	a0,s3
    4a3c:	31a5                	jal	46a4 <_sbrk_r>
    4a3e:	57fd                	li	a5,-1
    4a40:	02f50963          	beq	a0,a5,4a72 <_malloc_trim_r+0x9a>
    4a44:	10007737          	lui	a4,0x10007
    4a48:	00892683          	lw	a3,8(s2)
    4a4c:	95072783          	lw	a5,-1712(a4) # 10006950 <__malloc_current_mallinfo>
    4a50:	8c81                	sub	s1,s1,s0
    4a52:	0014e493          	ori	s1,s1,1
    4a56:	854e                	mv	a0,s3
    4a58:	8f81                	sub	a5,a5,s0
    4a5a:	c2c4                	sw	s1,4(a3)
    4a5c:	94f72823          	sw	a5,-1712(a4)
    4a60:	3119                	jal	4666 <__malloc_unlock>
    4a62:	40f2                	lw	ra,28(sp)
    4a64:	4462                	lw	s0,24(sp)
    4a66:	44d2                	lw	s1,20(sp)
    4a68:	4942                	lw	s2,16(sp)
    4a6a:	49b2                	lw	s3,12(sp)
    4a6c:	4505                	li	a0,1
    4a6e:	6105                	addi	sp,sp,32
    4a70:	8082                	ret
    4a72:	4581                	li	a1,0
    4a74:	854e                	mv	a0,s3
    4a76:	313d                	jal	46a4 <_sbrk_r>
    4a78:	00892703          	lw	a4,8(s2)
    4a7c:	46bd                	li	a3,15
    4a7e:	40e507b3          	sub	a5,a0,a4
    4a82:	faf6d0e3          	bge	a3,a5,4a22 <_malloc_trim_r+0x4a>
    4a86:	100006b7          	lui	a3,0x10000
    4a8a:	5746a603          	lw	a2,1396(a3) # 10000574 <__malloc_sbrk_base>
    4a8e:	0017e793          	ori	a5,a5,1
    4a92:	100076b7          	lui	a3,0x10007
    4a96:	8d11                	sub	a0,a0,a2
    4a98:	c35c                	sw	a5,4(a4)
    4a9a:	94a6a823          	sw	a0,-1712(a3) # 10006950 <__malloc_current_mallinfo>
    4a9e:	b751                	j	4a22 <_malloc_trim_r+0x4a>

00004aa0 <_free_r>:
    4aa0:	c1e5                	beqz	a1,4b80 <_free_r+0xe0>
    4aa2:	1101                	addi	sp,sp,-32
    4aa4:	cc22                	sw	s0,24(sp)
    4aa6:	c62e                	sw	a1,12(sp)
    4aa8:	842a                	mv	s0,a0
    4aaa:	ce06                	sw	ra,28(sp)
    4aac:	3e65                	jal	4664 <__malloc_lock>
    4aae:	45b2                	lw	a1,12(sp)
    4ab0:	10000837          	lui	a6,0x10000
    4ab4:	04080813          	addi	a6,a6,64 # 10000040 <__malloc_av_>
    4ab8:	ffc5a503          	lw	a0,-4(a1)
    4abc:	ff858713          	addi	a4,a1,-8
    4ac0:	00882883          	lw	a7,8(a6)
    4ac4:	ffe57793          	andi	a5,a0,-2
    4ac8:	00f70633          	add	a2,a4,a5
    4acc:	4254                	lw	a3,4(a2)
    4ace:	00157313          	andi	t1,a0,1
    4ad2:	9af1                	andi	a3,a3,-4
    4ad4:	12c88063          	beq	a7,a2,4bf4 <_free_r+0x154>
    4ad8:	c254                	sw	a3,4(a2)
    4ada:	00d608b3          	add	a7,a2,a3
    4ade:	0048a883          	lw	a7,4(a7)
    4ae2:	0018f893          	andi	a7,a7,1
    4ae6:	06031863          	bnez	t1,4b56 <_free_r+0xb6>
    4aea:	ff85a303          	lw	t1,-8(a1)
    4aee:	100005b7          	lui	a1,0x10000
    4af2:	04858593          	addi	a1,a1,72 # 10000048 <__malloc_av_+0x8>
    4af6:	40670733          	sub	a4,a4,t1
    4afa:	4708                	lw	a0,8(a4)
    4afc:	979a                	add	a5,a5,t1
    4afe:	0cb50e63          	beq	a0,a1,4bda <_free_r+0x13a>
    4b02:	00c72303          	lw	t1,12(a4)
    4b06:	00652623          	sw	t1,12(a0)
    4b0a:	00a32423          	sw	a0,8(t1)
    4b0e:	10088e63          	beqz	a7,4c2a <_free_r+0x18a>
    4b12:	0017e693          	ori	a3,a5,1
    4b16:	c354                	sw	a3,4(a4)
    4b18:	c21c                	sw	a5,0(a2)
    4b1a:	1ff00693          	li	a3,511
    4b1e:	06f6eb63          	bltu	a3,a5,4b94 <_free_r+0xf4>
    4b22:	ff87f693          	andi	a3,a5,-8
    4b26:	06a1                	addi	a3,a3,8
    4b28:	00482583          	lw	a1,4(a6)
    4b2c:	96c2                	add	a3,a3,a6
    4b2e:	4290                	lw	a2,0(a3)
    4b30:	0057d513          	srli	a0,a5,0x5
    4b34:	4785                	li	a5,1
    4b36:	00a797b3          	sll	a5,a5,a0
    4b3a:	8fcd                	or	a5,a5,a1
    4b3c:	ff868593          	addi	a1,a3,-8
    4b40:	c710                	sw	a2,8(a4)
    4b42:	c74c                	sw	a1,12(a4)
    4b44:	00f82223          	sw	a5,4(a6)
    4b48:	c298                	sw	a4,0(a3)
    4b4a:	c658                	sw	a4,12(a2)
    4b4c:	8522                	mv	a0,s0
    4b4e:	4462                	lw	s0,24(sp)
    4b50:	40f2                	lw	ra,28(sp)
    4b52:	6105                	addi	sp,sp,32
    4b54:	be09                	j	4666 <__malloc_unlock>
    4b56:	02089663          	bnez	a7,4b82 <_free_r+0xe2>
    4b5a:	100005b7          	lui	a1,0x10000
    4b5e:	97b6                	add	a5,a5,a3
    4b60:	04858593          	addi	a1,a1,72 # 10000048 <__malloc_av_+0x8>
    4b64:	4614                	lw	a3,8(a2)
    4b66:	0017e893          	ori	a7,a5,1
    4b6a:	00f70533          	add	a0,a4,a5
    4b6e:	0eb68a63          	beq	a3,a1,4c62 <_free_r+0x1c2>
    4b72:	4650                	lw	a2,12(a2)
    4b74:	c6d0                	sw	a2,12(a3)
    4b76:	c614                	sw	a3,8(a2)
    4b78:	01172223          	sw	a7,4(a4)
    4b7c:	c11c                	sw	a5,0(a0)
    4b7e:	bf71                	j	4b1a <_free_r+0x7a>
    4b80:	8082                	ret
    4b82:	00156513          	ori	a0,a0,1
    4b86:	fea5ae23          	sw	a0,-4(a1)
    4b8a:	c21c                	sw	a5,0(a2)
    4b8c:	1ff00693          	li	a3,511
    4b90:	f8f6f9e3          	bgeu	a3,a5,4b22 <_free_r+0x82>
    4b94:	0097d693          	srli	a3,a5,0x9
    4b98:	4611                	li	a2,4
    4b9a:	08d66a63          	bltu	a2,a3,4c2e <_free_r+0x18e>
    4b9e:	0067d693          	srli	a3,a5,0x6
    4ba2:	03968593          	addi	a1,a3,57
    4ba6:	058e                	slli	a1,a1,0x3
    4ba8:	03868613          	addi	a2,a3,56
    4bac:	95c2                	add	a1,a1,a6
    4bae:	4194                	lw	a3,0(a1)
    4bb0:	15e1                	addi	a1,a1,-8
    4bb2:	00d59663          	bne	a1,a3,4bbe <_free_r+0x11e>
    4bb6:	a0c1                	j	4c76 <_free_r+0x1d6>
    4bb8:	4694                	lw	a3,8(a3)
    4bba:	00d58663          	beq	a1,a3,4bc6 <_free_r+0x126>
    4bbe:	42d0                	lw	a2,4(a3)
    4bc0:	9a71                	andi	a2,a2,-4
    4bc2:	fec7ebe3          	bltu	a5,a2,4bb8 <_free_r+0x118>
    4bc6:	46cc                	lw	a1,12(a3)
    4bc8:	c74c                	sw	a1,12(a4)
    4bca:	c714                	sw	a3,8(a4)
    4bcc:	8522                	mv	a0,s0
    4bce:	4462                	lw	s0,24(sp)
    4bd0:	40f2                	lw	ra,28(sp)
    4bd2:	c598                	sw	a4,8(a1)
    4bd4:	c6d8                	sw	a4,12(a3)
    4bd6:	6105                	addi	sp,sp,32
    4bd8:	b479                	j	4666 <__malloc_unlock>
    4bda:	06089963          	bnez	a7,4c4c <_free_r+0x1ac>
    4bde:	464c                	lw	a1,12(a2)
    4be0:	4610                	lw	a2,8(a2)
    4be2:	96be                	add	a3,a3,a5
    4be4:	0016e793          	ori	a5,a3,1
    4be8:	c64c                	sw	a1,12(a2)
    4bea:	c590                	sw	a2,8(a1)
    4bec:	c35c                	sw	a5,4(a4)
    4bee:	9736                	add	a4,a4,a3
    4bf0:	c314                	sw	a3,0(a4)
    4bf2:	bfa9                	j	4b4c <_free_r+0xac>
    4bf4:	96be                	add	a3,a3,a5
    4bf6:	00031a63          	bnez	t1,4c0a <_free_r+0x16a>
    4bfa:	ff85a783          	lw	a5,-8(a1)
    4bfe:	8f1d                	sub	a4,a4,a5
    4c00:	4710                	lw	a2,8(a4)
    4c02:	96be                	add	a3,a3,a5
    4c04:	475c                	lw	a5,12(a4)
    4c06:	c65c                	sw	a5,12(a2)
    4c08:	c790                	sw	a2,8(a5)
    4c0a:	100007b7          	lui	a5,0x10000
    4c0e:	0016e613          	ori	a2,a3,1
    4c12:	5787a783          	lw	a5,1400(a5) # 10000578 <__malloc_trim_threshold>
    4c16:	c350                	sw	a2,4(a4)
    4c18:	00e82423          	sw	a4,8(a6)
    4c1c:	f2f6e8e3          	bltu	a3,a5,4b4c <_free_r+0xac>
    4c20:	8601a583          	lw	a1,-1952(gp) # 100005d4 <__malloc_top_pad>
    4c24:	8522                	mv	a0,s0
    4c26:	3b4d                	jal	49d8 <_malloc_trim_r>
    4c28:	b715                	j	4b4c <_free_r+0xac>
    4c2a:	97b6                	add	a5,a5,a3
    4c2c:	bf25                	j	4b64 <_free_r+0xc4>
    4c2e:	4651                	li	a2,20
    4c30:	02d67363          	bgeu	a2,a3,4c56 <_free_r+0x1b6>
    4c34:	05400613          	li	a2,84
    4c38:	04d66963          	bltu	a2,a3,4c8a <_free_r+0x1ea>
    4c3c:	00c7d693          	srli	a3,a5,0xc
    4c40:	06f68593          	addi	a1,a3,111
    4c44:	058e                	slli	a1,a1,0x3
    4c46:	06e68613          	addi	a2,a3,110
    4c4a:	b78d                	j	4bac <_free_r+0x10c>
    4c4c:	0017e693          	ori	a3,a5,1
    4c50:	c354                	sw	a3,4(a4)
    4c52:	c21c                	sw	a5,0(a2)
    4c54:	bde5                	j	4b4c <_free_r+0xac>
    4c56:	05c68593          	addi	a1,a3,92
    4c5a:	058e                	slli	a1,a1,0x3
    4c5c:	05b68613          	addi	a2,a3,91
    4c60:	b7b1                	j	4bac <_free_r+0x10c>
    4c62:	00e82a23          	sw	a4,20(a6)
    4c66:	00e82823          	sw	a4,16(a6)
    4c6a:	c74c                	sw	a1,12(a4)
    4c6c:	c70c                	sw	a1,8(a4)
    4c6e:	01172223          	sw	a7,4(a4)
    4c72:	c11c                	sw	a5,0(a0)
    4c74:	bde1                	j	4b4c <_free_r+0xac>
    4c76:	00482503          	lw	a0,4(a6)
    4c7a:	8609                	srai	a2,a2,0x2
    4c7c:	4785                	li	a5,1
    4c7e:	00c797b3          	sll	a5,a5,a2
    4c82:	8fc9                	or	a5,a5,a0
    4c84:	00f82223          	sw	a5,4(a6)
    4c88:	b781                	j	4bc8 <_free_r+0x128>
    4c8a:	15400613          	li	a2,340
    4c8e:	00d66a63          	bltu	a2,a3,4ca2 <_free_r+0x202>
    4c92:	00f7d693          	srli	a3,a5,0xf
    4c96:	07868593          	addi	a1,a3,120
    4c9a:	058e                	slli	a1,a1,0x3
    4c9c:	07768613          	addi	a2,a3,119
    4ca0:	b731                	j	4bac <_free_r+0x10c>
    4ca2:	55400513          	li	a0,1364
    4ca6:	3f800593          	li	a1,1016
    4caa:	07e00613          	li	a2,126
    4cae:	eed56fe3          	bltu	a0,a3,4bac <_free_r+0x10c>
    4cb2:	0127d693          	srli	a3,a5,0x12
    4cb6:	07d68593          	addi	a1,a3,125
    4cba:	058e                	slli	a1,a1,0x3
    4cbc:	07c68613          	addi	a2,a3,124
    4cc0:	b5f5                	j	4bac <_free_r+0x10c>

00004cc2 <__fp_lock>:
    4cc2:	4501                	li	a0,0
    4cc4:	8082                	ret

00004cc6 <stdio_exit_handler>:
    4cc6:	10000637          	lui	a2,0x10000
    4cca:	6595                	lui	a1,0x5
    4ccc:	10000537          	lui	a0,0x10000
    4cd0:	56860613          	addi	a2,a2,1384 # 10000568 <__sglue>
    4cd4:	1fc58593          	addi	a1,a1,508 # 51fc <_fclose_r>
    4cd8:	44850513          	addi	a0,a0,1096 # 10000448 <_impure_data>
    4cdc:	a441                	j	4f5c <_fwalk_sglue>

00004cde <cleanup_stdio>:
    4cde:	414c                	lw	a1,4(a0)
    4ce0:	1141                	addi	sp,sp,-16
    4ce2:	100077b7          	lui	a5,0x10007
    4ce6:	c422                	sw	s0,8(sp)
    4ce8:	c606                	sw	ra,12(sp)
    4cea:	97878793          	addi	a5,a5,-1672 # 10006978 <__sf>
    4cee:	842a                	mv	s0,a0
    4cf0:	00f58363          	beq	a1,a5,4cf6 <cleanup_stdio+0x18>
    4cf4:	2321                	jal	51fc <_fclose_r>
    4cf6:	440c                	lw	a1,8(s0)
    4cf8:	100077b7          	lui	a5,0x10007
    4cfc:	9e078793          	addi	a5,a5,-1568 # 100069e0 <__sf+0x68>
    4d00:	00f58463          	beq	a1,a5,4d08 <cleanup_stdio+0x2a>
    4d04:	8522                	mv	a0,s0
    4d06:	29dd                	jal	51fc <_fclose_r>
    4d08:	444c                	lw	a1,12(s0)
    4d0a:	100077b7          	lui	a5,0x10007
    4d0e:	a4878793          	addi	a5,a5,-1464 # 10006a48 <__sf+0xd0>
    4d12:	00f58763          	beq	a1,a5,4d20 <cleanup_stdio+0x42>
    4d16:	8522                	mv	a0,s0
    4d18:	4422                	lw	s0,8(sp)
    4d1a:	40b2                	lw	ra,12(sp)
    4d1c:	0141                	addi	sp,sp,16
    4d1e:	a9f9                	j	51fc <_fclose_r>
    4d20:	40b2                	lw	ra,12(sp)
    4d22:	4422                	lw	s0,8(sp)
    4d24:	0141                	addi	sp,sp,16
    4d26:	8082                	ret

00004d28 <__fp_unlock>:
    4d28:	4501                	li	a0,0
    4d2a:	8082                	ret

00004d2c <global_stdio_init.part.0>:
    4d2c:	1101                	addi	sp,sp,-32
    4d2e:	6795                	lui	a5,0x5
    4d30:	cc22                	sw	s0,24(sp)
    4d32:	cc678793          	addi	a5,a5,-826 # 4cc6 <stdio_exit_handler>
    4d36:	10007437          	lui	s0,0x10007
    4d3a:	10007537          	lui	a0,0x10007
    4d3e:	97840413          	addi	s0,s0,-1672 # 10006978 <__sf>
    4d42:	ce06                	sw	ra,28(sp)
    4d44:	ca26                	sw	s1,20(sp)
    4d46:	c84a                	sw	s2,16(sp)
    4d48:	c64e                	sw	s3,12(sp)
    4d4a:	c452                	sw	s4,8(sp)
    4d4c:	86f1a223          	sw	a5,-1948(gp) # 100005d8 <__stdio_exit_handler>
    4d50:	4621                	li	a2,8
    4d52:	4791                	li	a5,4
    4d54:	4581                	li	a1,0
    4d56:	9d450513          	addi	a0,a0,-1580 # 100069d4 <__sf+0x5c>
    4d5a:	c45c                	sw	a5,12(s0)
    4d5c:	00042023          	sw	zero,0(s0)
    4d60:	00042223          	sw	zero,4(s0)
    4d64:	00042423          	sw	zero,8(s0)
    4d68:	06042223          	sw	zero,100(s0)
    4d6c:	00042823          	sw	zero,16(s0)
    4d70:	00042a23          	sw	zero,20(s0)
    4d74:	00042c23          	sw	zero,24(s0)
    4d78:	32b5                	jal	46e4 <memset>
    4d7a:	6a15                	lui	s4,0x5
    4d7c:	6995                	lui	s3,0x5
    4d7e:	6915                	lui	s2,0x5
    4d80:	6495                	lui	s1,0x5
    4d82:	10007537          	lui	a0,0x10007
    4d86:	67c1                	lui	a5,0x10
    4d88:	fcea0a13          	addi	s4,s4,-50 # 4fce <__sread>
    4d8c:	00898993          	addi	s3,s3,8 # 5008 <__swrite>
    4d90:	05890913          	addi	s2,s2,88 # 5058 <__sseek>
    4d94:	09448493          	addi	s1,s1,148 # 5094 <__sclose>
    4d98:	07a5                	addi	a5,a5,9 # 10009 <_data_load_start+0xa6f1>
    4d9a:	4621                	li	a2,8
    4d9c:	4581                	li	a1,0
    4d9e:	a3c50513          	addi	a0,a0,-1476 # 10006a3c <__sf+0xc4>
    4da2:	d87c                	sw	a5,116(s0)
    4da4:	03442023          	sw	s4,32(s0)
    4da8:	03342223          	sw	s3,36(s0)
    4dac:	03242423          	sw	s2,40(s0)
    4db0:	d444                	sw	s1,44(s0)
    4db2:	cc40                	sw	s0,28(s0)
    4db4:	06042423          	sw	zero,104(s0)
    4db8:	06042623          	sw	zero,108(s0)
    4dbc:	06042823          	sw	zero,112(s0)
    4dc0:	0c042623          	sw	zero,204(s0)
    4dc4:	06042c23          	sw	zero,120(s0)
    4dc8:	06042e23          	sw	zero,124(s0)
    4dcc:	08042023          	sw	zero,128(s0)
    4dd0:	3a11                	jal	46e4 <memset>
    4dd2:	10007737          	lui	a4,0x10007
    4dd6:	10007537          	lui	a0,0x10007
    4dda:	000207b7          	lui	a5,0x20
    4dde:	07c9                	addi	a5,a5,18 # 20012 <_data_load_start+0x1a6fa>
    4de0:	9e070713          	addi	a4,a4,-1568 # 100069e0 <__sf+0x68>
    4de4:	aa450513          	addi	a0,a0,-1372 # 10006aa4 <__sf+0x12c>
    4de8:	4621                	li	a2,8
    4dea:	4581                	li	a1,0
    4dec:	09442423          	sw	s4,136(s0)
    4df0:	09342623          	sw	s3,140(s0)
    4df4:	09242823          	sw	s2,144(s0)
    4df8:	08942a23          	sw	s1,148(s0)
    4dfc:	0cf42e23          	sw	a5,220(s0)
    4e00:	0c042823          	sw	zero,208(s0)
    4e04:	0c042a23          	sw	zero,212(s0)
    4e08:	0c042c23          	sw	zero,216(s0)
    4e0c:	12042a23          	sw	zero,308(s0)
    4e10:	0e042023          	sw	zero,224(s0)
    4e14:	0e042223          	sw	zero,228(s0)
    4e18:	0e042423          	sw	zero,232(s0)
    4e1c:	08e42223          	sw	a4,132(s0)
    4e20:	30d1                	jal	46e4 <memset>
    4e22:	100077b7          	lui	a5,0x10007
    4e26:	a4878793          	addi	a5,a5,-1464 # 10006a48 <__sf+0xd0>
    4e2a:	0f442823          	sw	s4,240(s0)
    4e2e:	0f342a23          	sw	s3,244(s0)
    4e32:	0f242c23          	sw	s2,248(s0)
    4e36:	0e942e23          	sw	s1,252(s0)
    4e3a:	40f2                	lw	ra,28(sp)
    4e3c:	0ef42623          	sw	a5,236(s0)
    4e40:	4462                	lw	s0,24(sp)
    4e42:	44d2                	lw	s1,20(sp)
    4e44:	4942                	lw	s2,16(sp)
    4e46:	49b2                	lw	s3,12(sp)
    4e48:	4a22                	lw	s4,8(sp)
    4e4a:	6105                	addi	sp,sp,32
    4e4c:	8082                	ret

00004e4e <__sfp>:
    4e4e:	8641a783          	lw	a5,-1948(gp) # 100005d8 <__stdio_exit_handler>
    4e52:	1101                	addi	sp,sp,-32
    4e54:	ca26                	sw	s1,20(sp)
    4e56:	ce06                	sw	ra,28(sp)
    4e58:	cc22                	sw	s0,24(sp)
    4e5a:	84aa                	mv	s1,a0
    4e5c:	cbd5                	beqz	a5,4f10 <__sfp+0xc2>
    4e5e:	10000837          	lui	a6,0x10000
    4e62:	56880813          	addi	a6,a6,1384 # 10000568 <__sglue>
    4e66:	56fd                	li	a3,-1
    4e68:	00482783          	lw	a5,4(a6)
    4e6c:	17fd                	addi	a5,a5,-1
    4e6e:	0607c163          	bltz	a5,4ed0 <__sfp+0x82>
    4e72:	00882403          	lw	s0,8(a6)
    4e76:	a029                	j	4e80 <__sfp+0x32>
    4e78:	06840413          	addi	s0,s0,104
    4e7c:	04d78a63          	beq	a5,a3,4ed0 <__sfp+0x82>
    4e80:	00c41703          	lh	a4,12(s0)
    4e84:	17fd                	addi	a5,a5,-1
    4e86:	fb6d                	bnez	a4,4e78 <__sfp+0x2a>
    4e88:	77c1                	lui	a5,0xffff0
    4e8a:	0785                	addi	a5,a5,1 # ffff0001 <_stack_top+0xeffe0001>
    4e8c:	c45c                	sw	a5,12(s0)
    4e8e:	06042223          	sw	zero,100(s0)
    4e92:	00042023          	sw	zero,0(s0)
    4e96:	00042423          	sw	zero,8(s0)
    4e9a:	00042223          	sw	zero,4(s0)
    4e9e:	00042823          	sw	zero,16(s0)
    4ea2:	00042a23          	sw	zero,20(s0)
    4ea6:	00042c23          	sw	zero,24(s0)
    4eaa:	4621                	li	a2,8
    4eac:	4581                	li	a1,0
    4eae:	05c40513          	addi	a0,s0,92
    4eb2:	380d                	jal	46e4 <memset>
    4eb4:	02042823          	sw	zero,48(s0)
    4eb8:	02042a23          	sw	zero,52(s0)
    4ebc:	04042223          	sw	zero,68(s0)
    4ec0:	04042423          	sw	zero,72(s0)
    4ec4:	40f2                	lw	ra,28(sp)
    4ec6:	8522                	mv	a0,s0
    4ec8:	4462                	lw	s0,24(sp)
    4eca:	44d2                	lw	s1,20(sp)
    4ecc:	6105                	addi	sp,sp,32
    4ece:	8082                	ret
    4ed0:	00082403          	lw	s0,0(a6)
    4ed4:	c019                	beqz	s0,4eda <__sfp+0x8c>
    4ed6:	8822                	mv	a6,s0
    4ed8:	bf41                	j	4e68 <__sfp+0x1a>
    4eda:	1ac00593          	li	a1,428
    4ede:	8526                	mv	a0,s1
    4ee0:	c642                	sw	a6,12(sp)
    4ee2:	976ff0ef          	jal	4058 <_malloc_r>
    4ee6:	4832                	lw	a6,12(sp)
    4ee8:	842a                	mv	s0,a0
    4eea:	c50d                	beqz	a0,4f14 <__sfp+0xc6>
    4eec:	4791                	li	a5,4
    4eee:	c15c                	sw	a5,4(a0)
    4ef0:	0531                	addi	a0,a0,12
    4ef2:	00042023          	sw	zero,0(s0)
    4ef6:	c408                	sw	a0,8(s0)
    4ef8:	1a000613          	li	a2,416
    4efc:	4581                	li	a1,0
    4efe:	c642                	sw	a6,12(sp)
    4f00:	fe4ff0ef          	jal	46e4 <memset>
    4f04:	4832                	lw	a6,12(sp)
    4f06:	56fd                	li	a3,-1
    4f08:	00882023          	sw	s0,0(a6)
    4f0c:	8822                	mv	a6,s0
    4f0e:	bfa9                	j	4e68 <__sfp+0x1a>
    4f10:	3d31                	jal	4d2c <global_stdio_init.part.0>
    4f12:	b7b1                	j	4e5e <__sfp+0x10>
    4f14:	00082023          	sw	zero,0(a6)
    4f18:	47b1                	li	a5,12
    4f1a:	c09c                	sw	a5,0(s1)
    4f1c:	b765                	j	4ec4 <__sfp+0x76>

00004f1e <__sinit>:
    4f1e:	595c                	lw	a5,52(a0)
    4f20:	c391                	beqz	a5,4f24 <__sinit+0x6>
    4f22:	8082                	ret
    4f24:	6795                	lui	a5,0x5
    4f26:	8641a703          	lw	a4,-1948(gp) # 100005d8 <__stdio_exit_handler>
    4f2a:	cde78793          	addi	a5,a5,-802 # 4cde <cleanup_stdio>
    4f2e:	d95c                	sw	a5,52(a0)
    4f30:	fb6d                	bnez	a4,4f22 <__sinit+0x4>
    4f32:	bbed                	j	4d2c <global_stdio_init.part.0>

00004f34 <__sfp_lock_acquire>:
    4f34:	8082                	ret

00004f36 <__sfp_lock_release>:
    4f36:	8082                	ret

00004f38 <__fp_lock_all>:
    4f38:	10000637          	lui	a2,0x10000
    4f3c:	6595                	lui	a1,0x5
    4f3e:	56860613          	addi	a2,a2,1384 # 10000568 <__sglue>
    4f42:	cc258593          	addi	a1,a1,-830 # 4cc2 <__fp_lock>
    4f46:	4501                	li	a0,0
    4f48:	a811                	j	4f5c <_fwalk_sglue>

00004f4a <__fp_unlock_all>:
    4f4a:	10000637          	lui	a2,0x10000
    4f4e:	6595                	lui	a1,0x5
    4f50:	56860613          	addi	a2,a2,1384 # 10000568 <__sglue>
    4f54:	d2858593          	addi	a1,a1,-728 # 4d28 <__fp_unlock>
    4f58:	4501                	li	a0,0
    4f5a:	a009                	j	4f5c <_fwalk_sglue>

00004f5c <_fwalk_sglue>:
    4f5c:	7179                	addi	sp,sp,-48
    4f5e:	d04a                	sw	s2,32(sp)
    4f60:	ce4e                	sw	s3,28(sp)
    4f62:	cc52                	sw	s4,24(sp)
    4f64:	ca56                	sw	s5,20(sp)
    4f66:	c85a                	sw	s6,16(sp)
    4f68:	c65e                	sw	s7,12(sp)
    4f6a:	d606                	sw	ra,44(sp)
    4f6c:	d422                	sw	s0,40(sp)
    4f6e:	d226                	sw	s1,36(sp)
    4f70:	8ab2                	mv	s5,a2
    4f72:	8b2a                	mv	s6,a0
    4f74:	8bae                	mv	s7,a1
    4f76:	4a01                	li	s4,0
    4f78:	4985                	li	s3,1
    4f7a:	597d                	li	s2,-1
    4f7c:	004aa483          	lw	s1,4(s5)
    4f80:	14fd                	addi	s1,s1,-1
    4f82:	0204c663          	bltz	s1,4fae <_fwalk_sglue+0x52>
    4f86:	008aa403          	lw	s0,8(s5)
    4f8a:	00c45783          	lhu	a5,12(s0)
    4f8e:	00f9fb63          	bgeu	s3,a5,4fa4 <_fwalk_sglue+0x48>
    4f92:	00e41783          	lh	a5,14(s0)
    4f96:	85a2                	mv	a1,s0
    4f98:	855a                	mv	a0,s6
    4f9a:	01278563          	beq	a5,s2,4fa4 <_fwalk_sglue+0x48>
    4f9e:	9b82                	jalr	s7
    4fa0:	00aa6a33          	or	s4,s4,a0
    4fa4:	14fd                	addi	s1,s1,-1
    4fa6:	06840413          	addi	s0,s0,104
    4faa:	ff2490e3          	bne	s1,s2,4f8a <_fwalk_sglue+0x2e>
    4fae:	000aaa83          	lw	s5,0(s5)
    4fb2:	fc0a95e3          	bnez	s5,4f7c <_fwalk_sglue+0x20>
    4fb6:	50b2                	lw	ra,44(sp)
    4fb8:	5422                	lw	s0,40(sp)
    4fba:	5492                	lw	s1,36(sp)
    4fbc:	5902                	lw	s2,32(sp)
    4fbe:	49f2                	lw	s3,28(sp)
    4fc0:	4ad2                	lw	s5,20(sp)
    4fc2:	4b42                	lw	s6,16(sp)
    4fc4:	4bb2                	lw	s7,12(sp)
    4fc6:	8552                	mv	a0,s4
    4fc8:	4a62                	lw	s4,24(sp)
    4fca:	6145                	addi	sp,sp,48
    4fcc:	8082                	ret

00004fce <__sread>:
    4fce:	1141                	addi	sp,sp,-16
    4fd0:	c422                	sw	s0,8(sp)
    4fd2:	842e                	mv	s0,a1
    4fd4:	00e59583          	lh	a1,14(a1)
    4fd8:	c606                	sw	ra,12(sp)
    4fda:	227d                	jal	5188 <_read_r>
    4fdc:	00054963          	bltz	a0,4fee <__sread+0x20>
    4fe0:	483c                	lw	a5,80(s0)
    4fe2:	40b2                	lw	ra,12(sp)
    4fe4:	97aa                	add	a5,a5,a0
    4fe6:	c83c                	sw	a5,80(s0)
    4fe8:	4422                	lw	s0,8(sp)
    4fea:	0141                	addi	sp,sp,16
    4fec:	8082                	ret
    4fee:	00c45783          	lhu	a5,12(s0)
    4ff2:	777d                	lui	a4,0xfffff
    4ff4:	177d                	addi	a4,a4,-1 # ffffefff <_stack_top+0xeffeefff>
    4ff6:	8ff9                	and	a5,a5,a4
    4ff8:	40b2                	lw	ra,12(sp)
    4ffa:	00f41623          	sh	a5,12(s0)
    4ffe:	4422                	lw	s0,8(sp)
    5000:	0141                	addi	sp,sp,16
    5002:	8082                	ret

00005004 <__seofread>:
    5004:	4501                	li	a0,0
    5006:	8082                	ret

00005008 <__swrite>:
    5008:	00c59783          	lh	a5,12(a1)
    500c:	1101                	addi	sp,sp,-32
    500e:	8336                	mv	t1,a3
    5010:	ce06                	sw	ra,28(sp)
    5012:	1007f693          	andi	a3,a5,256
    5016:	872e                	mv	a4,a1
    5018:	88b2                	mv	a7,a2
    501a:	882a                	mv	a6,a0
    501c:	ee91                	bnez	a3,5038 <__swrite+0x30>
    501e:	76fd                	lui	a3,0xfffff
    5020:	16fd                	addi	a3,a3,-1 # ffffefff <_stack_top+0xeffeefff>
    5022:	40f2                	lw	ra,28(sp)
    5024:	8ff5                	and	a5,a5,a3
    5026:	00e71583          	lh	a1,14(a4)
    502a:	00f71623          	sh	a5,12(a4)
    502e:	869a                	mv	a3,t1
    5030:	8646                	mv	a2,a7
    5032:	8542                	mv	a0,a6
    5034:	6105                	addi	sp,sp,32
    5036:	a271                	j	51c2 <_write_r>
    5038:	00e59583          	lh	a1,14(a1)
    503c:	c432                	sw	a2,8(sp)
    503e:	4689                	li	a3,2
    5040:	4601                	li	a2,0
    5042:	c61a                	sw	t1,12(sp)
    5044:	c03a                	sw	a4,0(sp)
    5046:	c22a                	sw	a0,4(sp)
    5048:	2219                	jal	514e <_lseek_r>
    504a:	4702                	lw	a4,0(sp)
    504c:	4332                	lw	t1,12(sp)
    504e:	48a2                	lw	a7,8(sp)
    5050:	00c71783          	lh	a5,12(a4)
    5054:	4812                	lw	a6,4(sp)
    5056:	b7e1                	j	501e <__swrite+0x16>

00005058 <__sseek>:
    5058:	1141                	addi	sp,sp,-16
    505a:	c422                	sw	s0,8(sp)
    505c:	842e                	mv	s0,a1
    505e:	00e59583          	lh	a1,14(a1)
    5062:	c606                	sw	ra,12(sp)
    5064:	20ed                	jal	514e <_lseek_r>
    5066:	577d                	li	a4,-1
    5068:	00c41783          	lh	a5,12(s0)
    506c:	00e50b63          	beq	a0,a4,5082 <__sseek+0x2a>
    5070:	6705                	lui	a4,0x1
    5072:	8fd9                	or	a5,a5,a4
    5074:	40b2                	lw	ra,12(sp)
    5076:	c828                	sw	a0,80(s0)
    5078:	00f41623          	sh	a5,12(s0)
    507c:	4422                	lw	s0,8(sp)
    507e:	0141                	addi	sp,sp,16
    5080:	8082                	ret
    5082:	777d                	lui	a4,0xfffff
    5084:	972a                	add	a4,a4,a0
    5086:	8ff9                	and	a5,a5,a4
    5088:	40b2                	lw	ra,12(sp)
    508a:	00f41623          	sh	a5,12(s0)
    508e:	4422                	lw	s0,8(sp)
    5090:	0141                	addi	sp,sp,16
    5092:	8082                	ret

00005094 <__sclose>:
    5094:	00e59583          	lh	a1,14(a1)
    5098:	a009                	j	509a <_close_r>

0000509a <_close_r>:
    509a:	1141                	addi	sp,sp,-16
    509c:	c422                	sw	s0,8(sp)
    509e:	c226                	sw	s1,4(sp)
    50a0:	84aa                	mv	s1,a0
    50a2:	852e                	mv	a0,a1
    50a4:	c606                	sw	ra,12(sp)
    50a6:	8601a423          	sw	zero,-1944(gp) # 100005dc <errno>
    50aa:	21a1                	jal	54f2 <_close>
    50ac:	57fd                	li	a5,-1
    50ae:	00f50763          	beq	a0,a5,50bc <_close_r+0x22>
    50b2:	40b2                	lw	ra,12(sp)
    50b4:	4422                	lw	s0,8(sp)
    50b6:	4492                	lw	s1,4(sp)
    50b8:	0141                	addi	sp,sp,16
    50ba:	8082                	ret
    50bc:	8681a783          	lw	a5,-1944(gp) # 100005dc <errno>
    50c0:	dbed                	beqz	a5,50b2 <_close_r+0x18>
    50c2:	40b2                	lw	ra,12(sp)
    50c4:	4422                	lw	s0,8(sp)
    50c6:	c09c                	sw	a5,0(s1)
    50c8:	4492                	lw	s1,4(sp)
    50ca:	0141                	addi	sp,sp,16
    50cc:	8082                	ret

000050ce <_reclaim_reent>:
    50ce:	100007b7          	lui	a5,0x10000
    50d2:	57c7a783          	lw	a5,1404(a5) # 1000057c <_impure_ptr>
    50d6:	06a78b63          	beq	a5,a0,514c <_reclaim_reent+0x7e>
    50da:	416c                	lw	a1,68(a0)
    50dc:	1101                	addi	sp,sp,-32
    50de:	ca26                	sw	s1,20(sp)
    50e0:	ce06                	sw	ra,28(sp)
    50e2:	cc22                	sw	s0,24(sp)
    50e4:	84aa                	mv	s1,a0
    50e6:	c59d                	beqz	a1,5114 <_reclaim_reent+0x46>
    50e8:	c84a                	sw	s2,16(sp)
    50ea:	c64e                	sw	s3,12(sp)
    50ec:	4901                	li	s2,0
    50ee:	08000993          	li	s3,128
    50f2:	012587b3          	add	a5,a1,s2
    50f6:	4380                	lw	s0,0(a5)
    50f8:	c419                	beqz	s0,5106 <_reclaim_reent+0x38>
    50fa:	85a2                	mv	a1,s0
    50fc:	4000                	lw	s0,0(s0)
    50fe:	8526                	mv	a0,s1
    5100:	3245                	jal	4aa0 <_free_r>
    5102:	fc65                	bnez	s0,50fa <_reclaim_reent+0x2c>
    5104:	40ec                	lw	a1,68(s1)
    5106:	0911                	addi	s2,s2,4
    5108:	ff3915e3          	bne	s2,s3,50f2 <_reclaim_reent+0x24>
    510c:	8526                	mv	a0,s1
    510e:	3a49                	jal	4aa0 <_free_r>
    5110:	4942                	lw	s2,16(sp)
    5112:	49b2                	lw	s3,12(sp)
    5114:	5c8c                	lw	a1,56(s1)
    5116:	c199                	beqz	a1,511c <_reclaim_reent+0x4e>
    5118:	8526                	mv	a0,s1
    511a:	3259                	jal	4aa0 <_free_r>
    511c:	40a0                	lw	s0,64(s1)
    511e:	c411                	beqz	s0,512a <_reclaim_reent+0x5c>
    5120:	85a2                	mv	a1,s0
    5122:	4000                	lw	s0,0(s0)
    5124:	8526                	mv	a0,s1
    5126:	3aad                	jal	4aa0 <_free_r>
    5128:	fc65                	bnez	s0,5120 <_reclaim_reent+0x52>
    512a:	44ec                	lw	a1,76(s1)
    512c:	c199                	beqz	a1,5132 <_reclaim_reent+0x64>
    512e:	8526                	mv	a0,s1
    5130:	3a85                	jal	4aa0 <_free_r>
    5132:	58dc                	lw	a5,52(s1)
    5134:	c799                	beqz	a5,5142 <_reclaim_reent+0x74>
    5136:	4462                	lw	s0,24(sp)
    5138:	40f2                	lw	ra,28(sp)
    513a:	8526                	mv	a0,s1
    513c:	44d2                	lw	s1,20(sp)
    513e:	6105                	addi	sp,sp,32
    5140:	8782                	jr	a5
    5142:	40f2                	lw	ra,28(sp)
    5144:	4462                	lw	s0,24(sp)
    5146:	44d2                	lw	s1,20(sp)
    5148:	6105                	addi	sp,sp,32
    514a:	8082                	ret
    514c:	8082                	ret

0000514e <_lseek_r>:
    514e:	1141                	addi	sp,sp,-16
    5150:	87ae                	mv	a5,a1
    5152:	c422                	sw	s0,8(sp)
    5154:	c226                	sw	s1,4(sp)
    5156:	85b2                	mv	a1,a2
    5158:	84aa                	mv	s1,a0
    515a:	8636                	mv	a2,a3
    515c:	853e                	mv	a0,a5
    515e:	c606                	sw	ra,12(sp)
    5160:	8601a423          	sw	zero,-1944(gp) # 100005dc <errno>
    5164:	2e65                	jal	551c <_lseek>
    5166:	57fd                	li	a5,-1
    5168:	00f50763          	beq	a0,a5,5176 <_lseek_r+0x28>
    516c:	40b2                	lw	ra,12(sp)
    516e:	4422                	lw	s0,8(sp)
    5170:	4492                	lw	s1,4(sp)
    5172:	0141                	addi	sp,sp,16
    5174:	8082                	ret
    5176:	8681a783          	lw	a5,-1944(gp) # 100005dc <errno>
    517a:	dbed                	beqz	a5,516c <_lseek_r+0x1e>
    517c:	40b2                	lw	ra,12(sp)
    517e:	4422                	lw	s0,8(sp)
    5180:	c09c                	sw	a5,0(s1)
    5182:	4492                	lw	s1,4(sp)
    5184:	0141                	addi	sp,sp,16
    5186:	8082                	ret

00005188 <_read_r>:
    5188:	1141                	addi	sp,sp,-16
    518a:	87ae                	mv	a5,a1
    518c:	c422                	sw	s0,8(sp)
    518e:	c226                	sw	s1,4(sp)
    5190:	85b2                	mv	a1,a2
    5192:	84aa                	mv	s1,a0
    5194:	8636                	mv	a2,a3
    5196:	853e                	mv	a0,a5
    5198:	c606                	sw	ra,12(sp)
    519a:	8601a423          	sw	zero,-1944(gp) # 100005dc <errno>
    519e:	2665                	jal	5546 <_read>
    51a0:	57fd                	li	a5,-1
    51a2:	00f50763          	beq	a0,a5,51b0 <_read_r+0x28>
    51a6:	40b2                	lw	ra,12(sp)
    51a8:	4422                	lw	s0,8(sp)
    51aa:	4492                	lw	s1,4(sp)
    51ac:	0141                	addi	sp,sp,16
    51ae:	8082                	ret
    51b0:	8681a783          	lw	a5,-1944(gp) # 100005dc <errno>
    51b4:	dbed                	beqz	a5,51a6 <_read_r+0x1e>
    51b6:	40b2                	lw	ra,12(sp)
    51b8:	4422                	lw	s0,8(sp)
    51ba:	c09c                	sw	a5,0(s1)
    51bc:	4492                	lw	s1,4(sp)
    51be:	0141                	addi	sp,sp,16
    51c0:	8082                	ret

000051c2 <_write_r>:
    51c2:	1141                	addi	sp,sp,-16
    51c4:	87ae                	mv	a5,a1
    51c6:	c422                	sw	s0,8(sp)
    51c8:	c226                	sw	s1,4(sp)
    51ca:	85b2                	mv	a1,a2
    51cc:	84aa                	mv	s1,a0
    51ce:	8636                	mv	a2,a3
    51d0:	853e                	mv	a0,a5
    51d2:	c606                	sw	ra,12(sp)
    51d4:	8601a423          	sw	zero,-1944(gp) # 100005dc <errno>
    51d8:	2e61                	jal	5570 <_write>
    51da:	57fd                	li	a5,-1
    51dc:	00f50763          	beq	a0,a5,51ea <_write_r+0x28>
    51e0:	40b2                	lw	ra,12(sp)
    51e2:	4422                	lw	s0,8(sp)
    51e4:	4492                	lw	s1,4(sp)
    51e6:	0141                	addi	sp,sp,16
    51e8:	8082                	ret
    51ea:	8681a783          	lw	a5,-1944(gp) # 100005dc <errno>
    51ee:	dbed                	beqz	a5,51e0 <_write_r+0x1e>
    51f0:	40b2                	lw	ra,12(sp)
    51f2:	4422                	lw	s0,8(sp)
    51f4:	c09c                	sw	a5,0(s1)
    51f6:	4492                	lw	s1,4(sp)
    51f8:	0141                	addi	sp,sp,16
    51fa:	8082                	ret

000051fc <_fclose_r>:
    51fc:	1141                	addi	sp,sp,-16
    51fe:	c606                	sw	ra,12(sp)
    5200:	c04a                	sw	s2,0(sp)
    5202:	c9ad                	beqz	a1,5274 <_fclose_r+0x78>
    5204:	c422                	sw	s0,8(sp)
    5206:	c226                	sw	s1,4(sp)
    5208:	842e                	mv	s0,a1
    520a:	84aa                	mv	s1,a0
    520c:	c119                	beqz	a0,5212 <_fclose_r+0x16>
    520e:	595c                	lw	a5,52(a0)
    5210:	c7c9                	beqz	a5,529a <_fclose_r+0x9e>
    5212:	330d                	jal	4f34 <__sfp_lock_acquire>
    5214:	00c41783          	lh	a5,12(s0)
    5218:	cbb9                	beqz	a5,526e <_fclose_r+0x72>
    521a:	85a2                	mv	a1,s0
    521c:	8526                	mv	a0,s1
    521e:	2071                	jal	52aa <__sflush_r>
    5220:	545c                	lw	a5,44(s0)
    5222:	892a                	mv	s2,a0
    5224:	c791                	beqz	a5,5230 <_fclose_r+0x34>
    5226:	4c4c                	lw	a1,28(s0)
    5228:	8526                	mv	a0,s1
    522a:	9782                	jalr	a5
    522c:	06054063          	bltz	a0,528c <_fclose_r+0x90>
    5230:	00c45783          	lhu	a5,12(s0)
    5234:	0807f793          	andi	a5,a5,128
    5238:	e7a1                	bnez	a5,5280 <_fclose_r+0x84>
    523a:	580c                	lw	a1,48(s0)
    523c:	c989                	beqz	a1,524e <_fclose_r+0x52>
    523e:	04040793          	addi	a5,s0,64
    5242:	00f58463          	beq	a1,a5,524a <_fclose_r+0x4e>
    5246:	8526                	mv	a0,s1
    5248:	38a1                	jal	4aa0 <_free_r>
    524a:	02042823          	sw	zero,48(s0)
    524e:	406c                	lw	a1,68(s0)
    5250:	c589                	beqz	a1,525a <_fclose_r+0x5e>
    5252:	8526                	mv	a0,s1
    5254:	30b1                	jal	4aa0 <_free_r>
    5256:	04042223          	sw	zero,68(s0)
    525a:	00041623          	sh	zero,12(s0)
    525e:	39e1                	jal	4f36 <__sfp_lock_release>
    5260:	40b2                	lw	ra,12(sp)
    5262:	4422                	lw	s0,8(sp)
    5264:	4492                	lw	s1,4(sp)
    5266:	854a                	mv	a0,s2
    5268:	4902                	lw	s2,0(sp)
    526a:	0141                	addi	sp,sp,16
    526c:	8082                	ret
    526e:	31e1                	jal	4f36 <__sfp_lock_release>
    5270:	4422                	lw	s0,8(sp)
    5272:	4492                	lw	s1,4(sp)
    5274:	40b2                	lw	ra,12(sp)
    5276:	4901                	li	s2,0
    5278:	854a                	mv	a0,s2
    527a:	4902                	lw	s2,0(sp)
    527c:	0141                	addi	sp,sp,16
    527e:	8082                	ret
    5280:	480c                	lw	a1,16(s0)
    5282:	8526                	mv	a0,s1
    5284:	3831                	jal	4aa0 <_free_r>
    5286:	580c                	lw	a1,48(s0)
    5288:	f9dd                	bnez	a1,523e <_fclose_r+0x42>
    528a:	b7d1                	j	524e <_fclose_r+0x52>
    528c:	00c45783          	lhu	a5,12(s0)
    5290:	597d                	li	s2,-1
    5292:	0807f793          	andi	a5,a5,128
    5296:	d3d5                	beqz	a5,523a <_fclose_r+0x3e>
    5298:	b7e5                	j	5280 <_fclose_r+0x84>
    529a:	3151                	jal	4f1e <__sinit>
    529c:	bf9d                	j	5212 <_fclose_r+0x16>

0000529e <fclose>:
    529e:	100007b7          	lui	a5,0x10000
    52a2:	85aa                	mv	a1,a0
    52a4:	57c7a503          	lw	a0,1404(a5) # 1000057c <_impure_ptr>
    52a8:	bf91                	j	51fc <_fclose_r>

000052aa <__sflush_r>:
    52aa:	00c59703          	lh	a4,12(a1)
    52ae:	1101                	addi	sp,sp,-32
    52b0:	cc22                	sw	s0,24(sp)
    52b2:	c64e                	sw	s3,12(sp)
    52b4:	ce06                	sw	ra,28(sp)
    52b6:	00877793          	andi	a5,a4,8
    52ba:	842e                	mv	s0,a1
    52bc:	89aa                	mv	s3,a0
    52be:	e7f9                	bnez	a5,538c <__sflush_r+0xe2>
    52c0:	6785                	lui	a5,0x1
    52c2:	80078793          	addi	a5,a5,-2048 # 800 <start_alpha_beta+0x58>
    52c6:	41d4                	lw	a3,4(a1)
    52c8:	8fd9                	or	a5,a5,a4
    52ca:	00f59623          	sh	a5,12(a1)
    52ce:	10d05c63          	blez	a3,53e6 <__sflush_r+0x13c>
    52d2:	02842803          	lw	a6,40(s0)
    52d6:	0a080563          	beqz	a6,5380 <__sflush_r+0xd6>
    52da:	ca26                	sw	s1,20(sp)
    52dc:	01371693          	slli	a3,a4,0x13
    52e0:	0009a483          	lw	s1,0(s3)
    52e4:	0009a023          	sw	zero,0(s3)
    52e8:	1006c663          	bltz	a3,53f4 <__sflush_r+0x14a>
    52ec:	4c4c                	lw	a1,28(s0)
    52ee:	4685                	li	a3,1
    52f0:	4601                	li	a2,0
    52f2:	854e                	mv	a0,s3
    52f4:	9802                	jalr	a6
    52f6:	57fd                	li	a5,-1
    52f8:	12f50563          	beq	a0,a5,5422 <__sflush_r+0x178>
    52fc:	00c41783          	lh	a5,12(s0)
    5300:	02842803          	lw	a6,40(s0)
    5304:	8b91                	andi	a5,a5,4
    5306:	c799                	beqz	a5,5314 <__sflush_r+0x6a>
    5308:	4058                	lw	a4,4(s0)
    530a:	581c                	lw	a5,48(s0)
    530c:	8d19                	sub	a0,a0,a4
    530e:	c399                	beqz	a5,5314 <__sflush_r+0x6a>
    5310:	5c5c                	lw	a5,60(s0)
    5312:	8d1d                	sub	a0,a0,a5
    5314:	4c4c                	lw	a1,28(s0)
    5316:	862a                	mv	a2,a0
    5318:	4681                	li	a3,0
    531a:	854e                	mv	a0,s3
    531c:	9802                	jalr	a6
    531e:	57fd                	li	a5,-1
    5320:	00c41703          	lh	a4,12(s0)
    5324:	0cf51a63          	bne	a0,a5,53f8 <__sflush_r+0x14e>
    5328:	0009a683          	lw	a3,0(s3)
    532c:	47f5                	li	a5,29
    532e:	12d7e363          	bltu	a5,a3,5454 <__sflush_r+0x1aa>
    5332:	204007b7          	lui	a5,0x20400
    5336:	0785                	addi	a5,a5,1 # 20400001 <_stack_top+0x103f0001>
    5338:	00d7d7b3          	srl	a5,a5,a3
    533c:	8b85                	andi	a5,a5,1
    533e:	10078b63          	beqz	a5,5454 <__sflush_r+0x1aa>
    5342:	4814                	lw	a3,16(s0)
    5344:	77fd                	lui	a5,0xfffff
    5346:	7ff78793          	addi	a5,a5,2047 # fffff7ff <_stack_top+0xeffef7ff>
    534a:	8ff9                	and	a5,a5,a4
    534c:	00f41623          	sh	a5,12(s0)
    5350:	00042223          	sw	zero,4(s0)
    5354:	c014                	sw	a3,0(s0)
    5356:	01371793          	slli	a5,a4,0x13
    535a:	0007d563          	bgez	a5,5364 <__sflush_r+0xba>
    535e:	0009a783          	lw	a5,0(s3)
    5362:	cbcd                	beqz	a5,5414 <__sflush_r+0x16a>
    5364:	580c                	lw	a1,48(s0)
    5366:	0099a023          	sw	s1,0(s3)
    536a:	c9d5                	beqz	a1,541e <__sflush_r+0x174>
    536c:	04040793          	addi	a5,s0,64
    5370:	00f58563          	beq	a1,a5,537a <__sflush_r+0xd0>
    5374:	854e                	mv	a0,s3
    5376:	f2aff0ef          	jal	4aa0 <_free_r>
    537a:	44d2                	lw	s1,20(sp)
    537c:	02042823          	sw	zero,48(s0)
    5380:	4501                	li	a0,0
    5382:	40f2                	lw	ra,28(sp)
    5384:	4462                	lw	s0,24(sp)
    5386:	49b2                	lw	s3,12(sp)
    5388:	6105                	addi	sp,sp,32
    538a:	8082                	ret
    538c:	c84a                	sw	s2,16(sp)
    538e:	0105a903          	lw	s2,16(a1)
    5392:	04090f63          	beqz	s2,53f0 <__sflush_r+0x146>
    5396:	ca26                	sw	s1,20(sp)
    5398:	4184                	lw	s1,0(a1)
    539a:	8b0d                	andi	a4,a4,3
    539c:	0125a023          	sw	s2,0(a1)
    53a0:	412484b3          	sub	s1,s1,s2
    53a4:	4781                	li	a5,0
    53a6:	e311                	bnez	a4,53aa <__sflush_r+0x100>
    53a8:	49dc                	lw	a5,20(a1)
    53aa:	c41c                	sw	a5,8(s0)
    53ac:	00904663          	bgtz	s1,53b8 <__sflush_r+0x10e>
    53b0:	a83d                	j	53ee <__sflush_r+0x144>
    53b2:	992a                	add	s2,s2,a0
    53b4:	02905d63          	blez	s1,53ee <__sflush_r+0x144>
    53b8:	505c                	lw	a5,36(s0)
    53ba:	4c4c                	lw	a1,28(s0)
    53bc:	86a6                	mv	a3,s1
    53be:	864a                	mv	a2,s2
    53c0:	854e                	mv	a0,s3
    53c2:	9782                	jalr	a5
    53c4:	8c89                	sub	s1,s1,a0
    53c6:	fea046e3          	bgtz	a0,53b2 <__sflush_r+0x108>
    53ca:	00c45783          	lhu	a5,12(s0)
    53ce:	40f2                	lw	ra,28(sp)
    53d0:	44d2                	lw	s1,20(sp)
    53d2:	0407e793          	ori	a5,a5,64
    53d6:	00f41623          	sh	a5,12(s0)
    53da:	4462                	lw	s0,24(sp)
    53dc:	4942                	lw	s2,16(sp)
    53de:	49b2                	lw	s3,12(sp)
    53e0:	557d                	li	a0,-1
    53e2:	6105                	addi	sp,sp,32
    53e4:	8082                	ret
    53e6:	5dd4                	lw	a3,60(a1)
    53e8:	eed045e3          	bgtz	a3,52d2 <__sflush_r+0x28>
    53ec:	bf51                	j	5380 <__sflush_r+0xd6>
    53ee:	44d2                	lw	s1,20(sp)
    53f0:	4942                	lw	s2,16(sp)
    53f2:	b779                	j	5380 <__sflush_r+0xd6>
    53f4:	4828                	lw	a0,80(s0)
    53f6:	b739                	j	5304 <__sflush_r+0x5a>
    53f8:	4814                	lw	a3,16(s0)
    53fa:	77fd                	lui	a5,0xfffff
    53fc:	7ff78793          	addi	a5,a5,2047 # fffff7ff <_stack_top+0xeffef7ff>
    5400:	8ff9                	and	a5,a5,a4
    5402:	00f41623          	sh	a5,12(s0)
    5406:	00042223          	sw	zero,4(s0)
    540a:	c014                	sw	a3,0(s0)
    540c:	01371793          	slli	a5,a4,0x13
    5410:	f407dae3          	bgez	a5,5364 <__sflush_r+0xba>
    5414:	580c                	lw	a1,48(s0)
    5416:	c828                	sw	a0,80(s0)
    5418:	0099a023          	sw	s1,0(s3)
    541c:	f9a1                	bnez	a1,536c <__sflush_r+0xc2>
    541e:	44d2                	lw	s1,20(sp)
    5420:	b785                	j	5380 <__sflush_r+0xd6>
    5422:	0009a783          	lw	a5,0(s3)
    5426:	ec078be3          	beqz	a5,52fc <__sflush_r+0x52>
    542a:	fe378713          	addi	a4,a5,-29
    542e:	17a9                	addi	a5,a5,-22
    5430:	00173713          	seqz	a4,a4
    5434:	0017b793          	seqz	a5,a5
    5438:	8fd9                	or	a5,a5,a4
    543a:	c789                	beqz	a5,5444 <__sflush_r+0x19a>
    543c:	0099a023          	sw	s1,0(s3)
    5440:	44d2                	lw	s1,20(sp)
    5442:	bf3d                	j	5380 <__sflush_r+0xd6>
    5444:	00c45783          	lhu	a5,12(s0)
    5448:	44d2                	lw	s1,20(sp)
    544a:	0407e793          	ori	a5,a5,64
    544e:	00f41623          	sh	a5,12(s0)
    5452:	bf05                	j	5382 <__sflush_r+0xd8>
    5454:	04076713          	ori	a4,a4,64
    5458:	44d2                	lw	s1,20(sp)
    545a:	00e41623          	sh	a4,12(s0)
    545e:	b715                	j	5382 <__sflush_r+0xd8>

00005460 <_fflush_r>:
    5460:	87aa                	mv	a5,a0
    5462:	c119                	beqz	a0,5468 <_fflush_r+0x8>
    5464:	5958                	lw	a4,52(a0)
    5466:	cb01                	beqz	a4,5476 <_fflush_r+0x16>
    5468:	00c59703          	lh	a4,12(a1)
    546c:	e319                	bnez	a4,5472 <_fflush_r+0x12>
    546e:	4501                	li	a0,0
    5470:	8082                	ret
    5472:	853e                	mv	a0,a5
    5474:	bd1d                	j	52aa <__sflush_r>
    5476:	1101                	addi	sp,sp,-32
    5478:	c62e                	sw	a1,12(sp)
    547a:	ce06                	sw	ra,28(sp)
    547c:	c42a                	sw	a0,8(sp)
    547e:	3445                	jal	4f1e <__sinit>
    5480:	45b2                	lw	a1,12(sp)
    5482:	47a2                	lw	a5,8(sp)
    5484:	00c59703          	lh	a4,12(a1)
    5488:	c709                	beqz	a4,5492 <_fflush_r+0x32>
    548a:	40f2                	lw	ra,28(sp)
    548c:	853e                	mv	a0,a5
    548e:	6105                	addi	sp,sp,32
    5490:	bd29                	j	52aa <__sflush_r>
    5492:	40f2                	lw	ra,28(sp)
    5494:	4501                	li	a0,0
    5496:	6105                	addi	sp,sp,32
    5498:	8082                	ret

0000549a <fflush>:
    549a:	cd05                	beqz	a0,54d2 <fflush+0x38>
    549c:	100007b7          	lui	a5,0x10000
    54a0:	85aa                	mv	a1,a0
    54a2:	57c7a503          	lw	a0,1404(a5) # 1000057c <_impure_ptr>
    54a6:	c119                	beqz	a0,54ac <fflush+0x12>
    54a8:	595c                	lw	a5,52(a0)
    54aa:	c799                	beqz	a5,54b8 <fflush+0x1e>
    54ac:	00c59783          	lh	a5,12(a1)
    54b0:	e399                	bnez	a5,54b6 <fflush+0x1c>
    54b2:	4501                	li	a0,0
    54b4:	8082                	ret
    54b6:	bbd5                	j	52aa <__sflush_r>
    54b8:	1101                	addi	sp,sp,-32
    54ba:	c62e                	sw	a1,12(sp)
    54bc:	c42a                	sw	a0,8(sp)
    54be:	ce06                	sw	ra,28(sp)
    54c0:	3cb9                	jal	4f1e <__sinit>
    54c2:	45b2                	lw	a1,12(sp)
    54c4:	4522                	lw	a0,8(sp)
    54c6:	00c59783          	lh	a5,12(a1)
    54ca:	c385                	beqz	a5,54ea <fflush+0x50>
    54cc:	40f2                	lw	ra,28(sp)
    54ce:	6105                	addi	sp,sp,32
    54d0:	bbe9                	j	52aa <__sflush_r>
    54d2:	10000637          	lui	a2,0x10000
    54d6:	6595                	lui	a1,0x5
    54d8:	10000537          	lui	a0,0x10000
    54dc:	56860613          	addi	a2,a2,1384 # 10000568 <__sglue>
    54e0:	46058593          	addi	a1,a1,1120 # 5460 <_fflush_r>
    54e4:	44850513          	addi	a0,a0,1096 # 10000448 <_impure_data>
    54e8:	bc95                	j	4f5c <_fwalk_sglue>
    54ea:	40f2                	lw	ra,28(sp)
    54ec:	4501                	li	a0,0
    54ee:	6105                	addi	sp,sp,32
    54f0:	8082                	ret

000054f2 <_close>:
    54f2:	03900893          	li	a7,57
    54f6:	00000073          	ecall
    54fa:	00054363          	bltz	a0,5500 <_close+0xe>
    54fe:	8082                	ret
    5500:	1101                	addi	sp,sp,-32
    5502:	ce06                	sw	ra,28(sp)
    5504:	c62a                	sw	a0,12(sp)
    5506:	9d4ff0ef          	jal	46da <__errno>
    550a:	47b2                	lw	a5,12(sp)
    550c:	40f2                	lw	ra,28(sp)
    550e:	40f007b3          	neg	a5,a5
    5512:	c11c                	sw	a5,0(a0)
    5514:	57fd                	li	a5,-1
    5516:	853e                	mv	a0,a5
    5518:	6105                	addi	sp,sp,32
    551a:	8082                	ret

0000551c <_lseek>:
    551c:	03e00893          	li	a7,62
    5520:	00000073          	ecall
    5524:	00054363          	bltz	a0,552a <_lseek+0xe>
    5528:	8082                	ret
    552a:	1101                	addi	sp,sp,-32
    552c:	ce06                	sw	ra,28(sp)
    552e:	c62a                	sw	a0,12(sp)
    5530:	9aaff0ef          	jal	46da <__errno>
    5534:	47b2                	lw	a5,12(sp)
    5536:	40f2                	lw	ra,28(sp)
    5538:	40f007b3          	neg	a5,a5
    553c:	c11c                	sw	a5,0(a0)
    553e:	57fd                	li	a5,-1
    5540:	853e                	mv	a0,a5
    5542:	6105                	addi	sp,sp,32
    5544:	8082                	ret

00005546 <_read>:
    5546:	03f00893          	li	a7,63
    554a:	00000073          	ecall
    554e:	00054363          	bltz	a0,5554 <_read+0xe>
    5552:	8082                	ret
    5554:	1101                	addi	sp,sp,-32
    5556:	ce06                	sw	ra,28(sp)
    5558:	c62a                	sw	a0,12(sp)
    555a:	980ff0ef          	jal	46da <__errno>
    555e:	47b2                	lw	a5,12(sp)
    5560:	40f2                	lw	ra,28(sp)
    5562:	40f007b3          	neg	a5,a5
    5566:	c11c                	sw	a5,0(a0)
    5568:	57fd                	li	a5,-1
    556a:	853e                	mv	a0,a5
    556c:	6105                	addi	sp,sp,32
    556e:	8082                	ret

00005570 <_write>:
    5570:	04000893          	li	a7,64
    5574:	00000073          	ecall
    5578:	00054363          	bltz	a0,557e <_write+0xe>
    557c:	8082                	ret
    557e:	1101                	addi	sp,sp,-32
    5580:	ce06                	sw	ra,28(sp)
    5582:	c62a                	sw	a0,12(sp)
    5584:	956ff0ef          	jal	46da <__errno>
    5588:	47b2                	lw	a5,12(sp)
    558a:	40f2                	lw	ra,28(sp)
    558c:	40f007b3          	neg	a5,a5
    5590:	c11c                	sw	a5,0(a0)
    5592:	57fd                	li	a5,-1
    5594:	853e                	mv	a0,a5
    5596:	6105                	addi	sp,sp,32
    5598:	8082                	ret
