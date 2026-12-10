
/tmp/mina_build_mDv66i/firmware.elf:     file format elf32-littleriscv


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
      14:	00005517          	auipc	a0,0x5
      18:	1b050513          	addi	a0,a0,432 # 51c4 <_data_load_start>
    la a1, _sdata           /* Destination address */
      1c:	10000597          	auipc	a1,0x10000
      20:	fe458593          	addi	a1,a1,-28 # 10000000 <plic_idx_sort>
    la a2, _edata           /* End of destination */
      24:	10000617          	auipc	a2,0x10000
      28:	55c60613          	addi	a2,a2,1372 # 10000580 <traced_start>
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
      4a:	80c18513          	addi	a0,gp,-2036 # 10000580 <traced_start>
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
      64:	20b1                	jal	b0 <main>

00000066 <inf_loop>:

    /* 7. Catch return from main (should not happen in bare-metal) */
inf_loop:
    j inf_loop
      66:	a001                	j	66 <inf_loop>

00000068 <trace_startup>:

static bool traced_start;

/* Report startup checkpoints even if the interrupt-driven UART is stuck.
 * These checkpoints run before the controller can queue any UART output. */
static void trace_startup(const char *message) {
      68:	1141                	addi	sp,sp,-16
      6a:	c606                	sw	ra,12(sp)
  while (*message) {
      6c:	00054783          	lbu	a5,0(a0)
      70:	c385                	beqz	a5,90 <trace_startup+0x28>
      72:	c422                	sw	s0,8(sp)
      74:	842a                	mv	s0,a0
    uart_polled_putc((char)0xAA);
      76:	0aa00513          	li	a0,170
      7a:	4c0030ef          	jal	353a <uart_polled_putc>
    uart_polled_putc(*message++);
      7e:	00044503          	lbu	a0,0(s0)
      82:	0405                	addi	s0,s0,1
      84:	4b6030ef          	jal	353a <uart_polled_putc>
  while (*message) {
      88:	00044783          	lbu	a5,0(s0)
      8c:	f7ed                	bnez	a5,76 <trace_startup+0xe>
      8e:	4422                	lw	s0,8(sp)
  }
  uart_polled_putc((char)0xAA);
      90:	0aa00513          	li	a0,170
      94:	4a6030ef          	jal	353a <uart_polled_putc>
  uart_polled_putc('\n');
      98:	4529                	li	a0,10
      9a:	4a0030ef          	jal	353a <uart_polled_putc>
  while (!(*UART_STATUS & STATUS_TX_EMPTY)) {
      9e:	20002737          	lui	a4,0x20002
      a2:	0721                	addi	a4,a4,8 # 20002008 <_stack_top+0xfff2008>
      a4:	431c                	lw	a5,0(a4)
      a6:	8b91                	andi	a5,a5,4
      a8:	dff5                	beqz	a5,a4 <trace_startup+0x3c>
  }
}
      aa:	40b2                	lw	ra,12(sp)
      ac:	0141                	addi	sp,sp,16
      ae:	8082                	ret

000000b0 <main>:
  uart_putc((char)move.to.file);
  uart_putc((char)move.to.promotion);
}

int main(void) {
  trace_startup("uart-trace main entered");
      b0:	6515                	lui	a0,0x5
int main(void) {
      b2:	7175                	addi	sp,sp,-144
  trace_startup("uart-trace main entered");
      b4:	ebc50513          	addi	a0,a0,-324 # 4ebc <__errno+0xc>
int main(void) {
      b8:	c706                	sw	ra,140(sp)
      ba:	c522                	sw	s0,136(sp)
      bc:	c326                	sw	s1,132(sp)
      be:	dece                	sw	s3,124(sp)
      c0:	dcd2                	sw	s4,120(sp)
      c2:	dad6                	sw	s5,116(sp)
      c4:	d8da                	sw	s6,112(sp)
      c6:	d6de                	sw	s7,108(sp)
      c8:	c14a                	sw	s2,128(sp)
      ca:	d4e2                	sw	s8,104(sp)
      cc:	d2e6                	sw	s9,100(sp)
      ce:	d0ea                	sw	s10,96(sp)
      d0:	ceee                	sw	s11,92(sp)
  trace_startup("uart-trace main entered");
      d2:	3f59                	jal	68 <trace_startup>
  init_interrupts();
      d4:	1a1020ef          	jal	2a74 <init_interrupts>
  trace_startup("uart-trace CPU interrupts initialized");
      d8:	6515                	lui	a0,0x5
      da:	ed450513          	addi	a0,a0,-300 # 4ed4 <__errno+0x24>
      de:	3769                	jal	68 <trace_startup>
  uart_init();
      e0:	34e030ef          	jal	342e <uart_init>
  trace_startup("uart-trace entering MINA_score_init");
      e4:	6515                	lui	a0,0x5
      e6:	efc50513          	addi	a0,a0,-260 # 4efc <__errno+0x4c>
      ea:	3fbd                	jal	68 <trace_startup>
  MINA_score_init(CHESS_INPUT_VECTOR, CHESS_OUTPUT_VECTOR);
      ec:	38800593          	li	a1,904
      f0:	4501                	li	a0,0
      f2:	72e020ef          	jal	2820 <MINA_score_init>

  uart_command rx = {0};
  trace_startup("uart-trace waiting for start packet");
      f6:	6515                	lui	a0,0x5
      f8:	f2050513          	addi	a0,a0,-224 # 4f20 <__errno+0x70>
  uart_command rx = {0};
      fc:	dc02                	sw	zero,56(sp)
      fe:	de02                	sw	zero,60(sp)
  trace_startup("uart-trace waiting for start packet");
     100:	37a5                	jal	68 <trace_startup>
     102:	6795                	lui	a5,0x5
     104:	10006ab7          	lui	s5,0x10006
        trace_startup("uart-trace start_game returned");
     108:	f8878793          	addi	a5,a5,-120 # 4f88 <__errno+0xd8>
     10c:	c43e                	sw	a5,8(sp)
     10e:	fd8a8413          	addi	s0,s5,-40 # 10005fd8 <move_to_play>
  uart_command rx = {0};
     112:	4981                	li	s3,0
     114:	4a01                	li	s4,0
      rx->command == CMD_START_GAME ? START_PAYLOAD_SIZE : UPDATE_PAYLOAD_SIZE;
     116:	04400b13          	li	s6,68
  if (rx->received < payload_size)
     11a:	4b99                	li	s7,6
  for (;;) {
    char byte;
    if (uart_try_getc(&byte))
     11c:	02f10513          	addi	a0,sp,47
     120:	3ca030ef          	jal	34ea <uart_try_getc>
     124:	ed31                	bnez	a0,180 <main+0xd0>
      receive_command_byte(&rx, (uint8_t)byte);
    control_loop();
     126:	674020ef          	jal	279a <control_loop>
    if (move_ready) {
     12a:	8201c783          	lbu	a5,-2016(gp) # 10000594 <move_ready>
     12e:	d7fd                	beqz	a5,11c <main+0x6c>
      send_bot_move(move_to_play.move);
     130:	fd8aac03          	lw	s8,-40(s5)
  uart_putc((char)CMD_BOT_MOVE);
     134:	05500513          	li	a0,85
     138:	00442c83          	lw	s9,4(s0)
     13c:	00840d03          	lb	s10,8(s0)
     140:	00940d83          	lb	s11,9(s0)
     144:	00a44903          	lbu	s2,10(s0)
     148:	322030ef          	jal	346a <uart_putc>
  uart_putc((char)move.from_rank);
     14c:	0ffc7513          	zext.b	a0,s8
     150:	31a030ef          	jal	346a <uart_putc>
  uart_putc((char)move.from_file);
     154:	0ffcf513          	zext.b	a0,s9
     158:	312030ef          	jal	346a <uart_putc>
  uart_putc((char)move.to.rank);
     15c:	0ffd7513          	zext.b	a0,s10
     160:	30a030ef          	jal	346a <uart_putc>
  uart_putc((char)move.to.file);
     164:	0ffdf513          	zext.b	a0,s11
     168:	302030ef          	jal	346a <uart_putc>
  uart_putc((char)move.to.promotion);
     16c:	854a                	mv	a0,s2
     16e:	2fc030ef          	jal	346a <uart_putc>
    if (uart_try_getc(&byte))
     172:	02f10513          	addi	a0,sp,47
      move_ready = false;
     176:	82018023          	sb	zero,-2016(gp) # 10000594 <move_ready>
    if (uart_try_getc(&byte))
     17a:	370030ef          	jal	34ea <uart_try_getc>
     17e:	d545                	beqz	a0,126 <main+0x76>
      receive_command_byte(&rx, (uint8_t)byte);
     180:	02f14903          	lbu	s2,47(sp)
  if (rx->command == 0) {
     184:	040a0263          	beqz	s4,1c8 <main+0x118>
  rx->payload[rx->received++] = byte;
     188:	013107b3          	add	a5,sp,s3
     18c:	03278c23          	sb	s2,56(a5)
     190:	00198913          	addi	s2,s3,1
      rx->command == CMD_START_GAME ? START_PAYLOAD_SIZE : UPDATE_PAYLOAD_SIZE;
     194:	056a0f63          	beq	s4,s6,1f2 <main+0x142>
  if (rx->received < payload_size)
     198:	092bf763          	bgeu	s7,s2,226 <main+0x176>
        .piece_rank_from = payload[2],
     19c:	03a14803          	lbu	a6,58(sp)
        .piece_file_from = payload[3],
     1a0:	03b14683          	lbu	a3,59(sp)
        .piece_rank_to = payload[4],
     1a4:	03c14703          	lbu	a4,60(sp)
        .piece_file_to = payload[5],
     1a8:	03d14783          	lbu	a5,61(sp)
    update_game_state(move, seconds, payload[6]);
     1ac:	03e14603          	lbu	a2,62(sp)
     1b0:	03815583          	lhu	a1,56(sp)
     1b4:	0808                	addi	a0,sp,16
     1b6:	c842                	sw	a6,16(sp)
     1b8:	ca36                	sw	a3,20(sp)
     1ba:	cc3a                	sw	a4,24(sp)
     1bc:	ce3e                	sw	a5,28(sp)
     1be:	753010ef          	jal	2110 <update_game_state>
  rx->payload[rx->received++] = byte;
     1c2:	89ca                	mv	s3,s2
  rx->command = 0;
     1c4:	4a01                	li	s4,0
     1c6:	b785                	j	126 <main+0x76>
    if (byte == CMD_START_GAME || byte == CMD_UPDATE_BOARD) {
     1c8:	fbc90793          	addi	a5,s2,-68
     1cc:	fcd90713          	addi	a4,s2,-51
     1d0:	0017b793          	seqz	a5,a5
     1d4:	00173713          	seqz	a4,a4
     1d8:	8fd9                	or	a5,a5,a4
     1da:	d7b1                	beqz	a5,126 <main+0x76>
      rx->received = 0;
     1dc:	4981                	li	s3,0
      rx->command = byte;
     1de:	03300a13          	li	s4,51
      if (byte == CMD_START_GAME && !traced_start)
     1e2:	f56912e3          	bne	s2,s6,126 <main+0x76>
     1e6:	80c1c783          	lbu	a5,-2036(gp) # 10000580 <traced_start>
     1ea:	cfb9                	beqz	a5,248 <main+0x198>
      rx->command = byte;
     1ec:	8a4a                	mv	s4,s2
      rx->received = 0;
     1ee:	4981                	li	s3,0
     1f0:	bf1d                	j	126 <main+0x76>
  if (rx->received < payload_size)
     1f2:	4789                	li	a5,2
  rx->payload[rx->received++] = byte;
     1f4:	89ca                	mv	s3,s2
  if (rx->received < payload_size)
     1f6:	f327f8e3          	bgeu	a5,s2,126 <main+0x76>
    const uint8_t engine_is_white = payload[2];
     1fa:	03a14983          	lbu	s3,58(sp)
    if (engine_is_white <= 1u) {
     1fe:	4785                	li	a5,1
     200:	fd37e1e3          	bltu	a5,s3,1c2 <main+0x112>
      if (!traced_start)
     204:	80c1c783          	lbu	a5,-2036(gp) # 10000580 <traced_start>
  const int seconds = (int)payload[0] | ((int)payload[1] << 8);
     208:	03815583          	lhu	a1,56(sp)
      if (!traced_start)
     20c:	c79d                	beqz	a5,23a <main+0x18a>
      start_game(engine_is_white == 1u, seconds);
     20e:	0019f513          	andi	a0,s3,1
     212:	1d8020ef          	jal	23ea <start_game>
      if (!traced_start) {
     216:	80c1c783          	lbu	a5,-2036(gp) # 10000580 <traced_start>
     21a:	cb91                	beqz	a5,22e <main+0x17e>
      uart_putc((char)CMD_GAME_STARTED);
     21c:	04500513          	li	a0,69
     220:	24a030ef          	jal	346a <uart_putc>
     224:	bf79                	j	1c2 <main+0x112>
  rx->payload[rx->received++] = byte;
     226:	89ca                	mv	s3,s2
  if (rx->received < payload_size)
     228:	03300a13          	li	s4,51
     22c:	bded                	j	126 <main+0x76>
        trace_startup("uart-trace start_game returned");
     22e:	4522                	lw	a0,8(sp)
     230:	3d25                	jal	68 <trace_startup>
        traced_start = true;
     232:	4705                	li	a4,1
     234:	80e18623          	sb	a4,-2036(gp) # 10000580 <traced_start>
     238:	b7d5                	j	21c <main+0x16c>
        trace_startup("uart-trace entering start_game");
     23a:	6795                	lui	a5,0x5
     23c:	f6878513          	addi	a0,a5,-152 # 4f68 <__errno+0xb8>
     240:	c62e                	sw	a1,12(sp)
     242:	351d                	jal	68 <trace_startup>
     244:	45b2                	lw	a1,12(sp)
     246:	b7e1                	j	20e <main+0x15e>
        trace_startup("uart-trace received 44 via UART IRQ");
     248:	6795                	lui	a5,0x5
     24a:	f4478513          	addi	a0,a5,-188 # 4f44 <__errno+0x94>
     24e:	3d29                	jal	68 <trace_startup>
     250:	bf71                	j	1ec <main+0x13c>

00000252 <push_frame>:
      .repetition_key = key,
  };
}

static bool push_frame(struct chessboard cb, int depth, int alpha, int beta,
                       bool irreversible) {
     252:	7131                	addi	sp,sp,-192
     254:	d74e                	sw	s3,172(sp)
     256:	89aa                	mv	s3,a0
  move_node *node = malloc(sizeof *node);
     258:	06000513          	li	a0,96
                       bool irreversible) {
     25c:	d552                	sw	s4,168(sp)
     25e:	d356                	sw	s5,164(sp)
     260:	d15a                	sw	s6,160(sp)
     262:	cf5e                	sw	s7,156(sp)
     264:	df06                	sw	ra,188(sp)
     266:	8a2e                	mv	s4,a1
     268:	8ab2                	mv	s5,a2
     26a:	8b36                	mv	s6,a3
     26c:	8bba                	mv	s7,a4
  move_node *node = malloc(sizeof *node);
     26e:	6a4030ef          	jal	3912 <malloc>
  if (node == NULL)
     272:	0e050f63          	beqz	a0,370 <push_frame+0x11e>
    return false;

  const uint64_t key = chessboard_repetition_key(&cb);
     276:	db26                	sw	s1,180(sp)
     278:	84aa                	mv	s1,a0
     27a:	854e                	mv	a0,s3
     27c:	dd22                	sw	s0,184(sp)
     27e:	d94a                	sw	s2,176(sp)
     280:	4e0010ef          	jal	1760 <chessboard_repetition_key>
     284:	842a                	mv	s0,a0
     286:	892e                	mv	s2,a1
  *node = initial_node(cb, depth, alpha, beta, key);
     288:	02200613          	li	a2,34
     28c:	85ce                	mv	a1,s3
     28e:	0068                	addi	a0,sp,12
     290:	6a7030ef          	jal	4136 <memcpy>
  return (move_node){
     294:	04000613          	li	a2,64
     298:	4581                	li	a1,0
     29a:	0888                	addi	a0,sp,80
     29c:	515030ef          	jal	3fb0 <memset>
     2a0:	02c15703          	lhu	a4,44(sp)
     2a4:	4e32                	lw	t3,12(sp)
     2a6:	4342                	lw	t1,16(sp)
     2a8:	48d2                	lw	a7,20(sp)
     2aa:	4862                	lw	a6,24(sp)
     2ac:	4572                	lw	a0,28(sp)
     2ae:	5582                	lw	a1,32(sp)
     2b0:	5612                	lw	a2,36(sp)
     2b2:	56a2                	lw	a3,40(sp)
     2b4:	77e1                	lui	a5,0xffff8
     2b6:	0785                	addi	a5,a5,1 # ffff8001 <_stack_top+0xeffe8001>
     2b8:	04e11823          	sh	a4,80(sp)
     2bc:	d4be                	sw	a5,104(sp)
     2be:	ced2                	sw	s4,92(sp)
     2c0:	d0d6                	sw	s5,96(sp)
     2c2:	d2da                	sw	s6,100(sp)
     2c4:	c122                	sw	s0,128(sp)
     2c6:	c34a                	sw	s2,132(sp)
     2c8:	d872                	sw	t3,48(sp)
     2ca:	da1a                	sw	t1,52(sp)
     2cc:	dc46                	sw	a7,56(sp)
     2ce:	de42                	sw	a6,60(sp)
     2d0:	c0aa                	sw	a0,64(sp)
     2d2:	c2ae                	sw	a1,68(sp)
     2d4:	c4b2                	sw	a2,72(sp)
     2d6:	c6b6                	sw	a3,76(sp)
  *node = initial_node(cb, depth, alpha, beta, key);
     2d8:	181c                	addi	a5,sp,48
     2da:	8726                	mv	a4,s1
     2dc:	4794                	lw	a3,8(a5)
     2de:	438c                	lw	a1,0(a5)
     2e0:	43d0                	lw	a2,4(a5)
     2e2:	c714                	sw	a3,8(a4)
     2e4:	c30c                	sw	a1,0(a4)
     2e6:	c350                	sw	a2,4(a4)
     2e8:	47d4                	lw	a3,12(a5)
     2ea:	07c1                	addi	a5,a5,16
     2ec:	0741                	addi	a4,a4,16
     2ee:	fed72e23          	sw	a3,-4(a4)
     2f2:	0914                	addi	a3,sp,144
     2f4:	fed794e3          	bne	a5,a3,2dc <push_frame+0x8a>
  node->irreversible = irreversible;
     2f8:	05748c23          	sb	s7,88(s1)
  node->repeated_threefold =
      !irreversible && !stack_empty() && is_threefold(key);
     2fc:	020b9a63          	bnez	s7,330 <push_frame+0xde>
bool stack_empty(void) { return movestack.top == NULL; }
     300:	8141a783          	lw	a5,-2028(gp) # 10000588 <movestack+0x4>
      !irreversible && !stack_empty() && is_threefold(key);
     304:	c795                	beqz	a5,330 <push_frame+0xde>
  unsigned matches = 0;
     306:	4601                	li	a2,0
    if (node->repetition_key == key && ++matches == 2)
     308:	4589                	li	a1,2
     30a:	a031                	j	316 <push_frame+0xc4>
    if (node->irreversible)
     30c:	05874703          	lbu	a4,88(a4)
     310:	e305                	bnez	a4,330 <push_frame+0xde>
       frame = frame->next) {
     312:	43dc                	lw	a5,4(a5)
  for (move_node_stack_wrapper *frame = movestack.top; frame;
     314:	c7bd                	beqz	a5,382 <push_frame+0x130>
    const move_node *node = frame->mn;
     316:	4398                	lw	a4,0(a5)
    if (node->repetition_key == key && ++matches == 2)
     318:	4b34                	lw	a3,80(a4)
     31a:	fe8699e3          	bne	a3,s0,30c <push_frame+0xba>
     31e:	4b74                	lw	a3,84(a4)
     320:	ff2696e3          	bne	a3,s2,30c <push_frame+0xba>
     324:	0605                	addi	a2,a2,1
     326:	feb613e3          	bne	a2,a1,30c <push_frame+0xba>
  node->repeated_threefold =
     32a:	4785                	li	a5,1
     32c:	04f48ca3          	sb	a5,89(s1)
  move_node_stack_wrapper *wrapper = malloc(sizeof *wrapper);
     330:	4521                	li	a0,8
     332:	5e0030ef          	jal	3912 <malloc>
     336:	872a                	mv	a4,a0
  if (wrapper == NULL) {
     338:	c515                	beqz	a0,364 <push_frame+0x112>
  wrapper->next = movestack.top;
     33a:	81018793          	addi	a5,gp,-2032 # 10000584 <movestack>
  ++movestack.stack_size;
     33e:	4394                	lw	a3,0(a5)
  wrapper->next = movestack.top;
     340:	43d0                	lw	a2,4(a5)
  wrapper->mn = new_move;
     342:	c104                	sw	s1,0(a0)
  movestack.top = wrapper;
     344:	546a                	lw	s0,184(sp)
  if (push_move(node))
    return true;

  free(node);
  return false;
}
     346:	50fa                	lw	ra,188(sp)
    return true;
     348:	4505                	li	a0,1
  ++movestack.stack_size;
     34a:	96aa                	add	a3,a3,a0
     34c:	c394                	sw	a3,0(a5)
  wrapper->next = movestack.top;
     34e:	c350                	sw	a2,4(a4)
  movestack.top = wrapper;
     350:	c3d8                	sw	a4,4(a5)
     352:	54da                	lw	s1,180(sp)
     354:	594a                	lw	s2,176(sp)
}
     356:	59ba                	lw	s3,172(sp)
     358:	5a2a                	lw	s4,168(sp)
     35a:	5a9a                	lw	s5,164(sp)
     35c:	5b0a                	lw	s6,160(sp)
     35e:	4bfa                	lw	s7,156(sp)
     360:	6129                	addi	sp,sp,192
     362:	8082                	ret
  free(node);
     364:	8526                	mv	a0,s1
     366:	5b8030ef          	jal	391e <free>
     36a:	546a                	lw	s0,184(sp)
     36c:	54da                	lw	s1,180(sp)
     36e:	594a                	lw	s2,176(sp)
}
     370:	50fa                	lw	ra,188(sp)
     372:	59ba                	lw	s3,172(sp)
     374:	5a2a                	lw	s4,168(sp)
     376:	5a9a                	lw	s5,164(sp)
     378:	5b0a                	lw	s6,160(sp)
     37a:	4bfa                	lw	s7,156(sp)
    return false;
     37c:	4501                	li	a0,0
}
     37e:	6129                	addi	sp,sp,192
     380:	8082                	ret
  for (unsigned i = 0; i < history->count; ++i)
     382:	86c18793          	addi	a5,gp,-1940 # 100005e0 <search>
     386:	4d87a683          	lw	a3,1240(a5)
     38a:	c29d                	beqz	a3,3b0 <push_frame+0x15e>
     38c:	02878793          	addi	a5,a5,40
     390:	068e                	slli	a3,a3,0x3
     392:	96be                	add	a3,a3,a5
  unsigned matches = 0;
     394:	4581                	li	a1,0
    if (history->keys[i] == key)
     396:	4398                	lw	a4,0(a5)
     398:	00871863          	bne	a4,s0,3a8 <push_frame+0x156>
     39c:	43d8                	lw	a4,4(a5)
      ++matches;
     39e:	41270733          	sub	a4,a4,s2
     3a2:	00173713          	seqz	a4,a4
     3a6:	95ba                	add	a1,a1,a4
  for (unsigned i = 0; i < history->count; ++i)
     3a8:	07a1                	addi	a5,a5,8
     3aa:	fef696e3          	bne	a3,a5,396 <push_frame+0x144>
  return matches + chess_history_occurrences(&search.history, key) >= 2;
     3ae:	962e                	add	a2,a2,a1
      !irreversible && !stack_empty() && is_threefold(key);
     3b0:	4785                	li	a5,1
     3b2:	f6c7ffe3          	bgeu	a5,a2,330 <push_frame+0xde>
     3b6:	bf95                	j	32a <push_frame+0xd8>

000003b8 <finish_frame>:

  return 0;
}

static alpha_beta_status finish_frame(int score) {
  move_node *node = movestack.top->mn;
     3b8:	81018793          	addi	a5,gp,-2032 # 10000584 <movestack>
     3bc:	43d0                	lw	a2,4(a5)
static alpha_beta_status finish_frame(int score) {
     3be:	7155                	addi	sp,sp,-208
     3c0:	c5a2                	sw	s0,200(sp)
  if (movestack.top->next == NULL) {
     3c2:	424c                	lw	a1,4(a2)
static alpha_beta_status finish_frame(int score) {
     3c4:	c786                	sw	ra,204(sp)
  move_node *node = movestack.top->mn;
     3c6:	4200                	lw	s0,0(a2)
  if (movestack.top->next == NULL) {
     3c8:	c9a5                	beqz	a1,438 <finish_frame+0x80>
  --movestack.stack_size;
     3ca:	4394                	lw	a3,0(a5)
     3cc:	c42a                	sw	a0,8(sp)
  free(wrapper);
     3ce:	8532                	mv	a0,a2
  --movestack.stack_size;
     3d0:	16fd                	addi	a3,a3,-1
  movestack.top = wrapper->next;
     3d2:	c3cc                	sw	a1,4(a5)
  --movestack.stack_size;
     3d4:	c394                	sw	a3,0(a5)
  free(wrapper);
     3d6:	548030ef          	jal	391e <free>
                           SEARCH_INFINITY, node->repetition_key);
    }
    return search.status;
  }

  free(pop_move());
     3da:	8522                	mv	a0,s0
     3dc:	542030ef          	jal	391e <free>
  move_node *parent = movestack.top->mn;
     3e0:	81018793          	addi	a5,gp,-2032 # 10000584 <movestack>
     3e4:	43dc                	lw	a5,4(a5)
  const int parent_score = -score;
     3e6:	4722                	lw	a4,8(sp)
  move_node *parent = movestack.top->mn;
     3e8:	439c                	lw	a5,0(a5)
  const int parent_score = -score;
     3ea:	40e00533          	neg	a0,a4
  /* The parent's cursor still identifies the move that led to this child. */
  if (!parent->has_move || parent_score > parent->best_score) {
     3ee:	0487c703          	lbu	a4,72(a5)
     3f2:	ef1d                	bnez	a4,430 <finish_frame+0x78>
    parent->has_move = true;
    parent->best_score = parent_score;
    parent->best_move = (alpha_beta_move){
        .from_rank = (int)(parent->source_square / 8),
     3f4:	5798                	lw	a4,40(a5)
        .from_file = (int)(parent->source_square % 8),
        .to = parent->cm,
     3f6:	0227d583          	lhu	a1,34(a5)
     3fa:	0247c603          	lbu	a2,36(a5)
        .from_rank = (int)(parent->source_square / 8),
     3fe:	00375813          	srli	a6,a4,0x3
    parent->has_move = true;
     402:	4685                	li	a3,1
        .from_file = (int)(parent->source_square % 8),
     404:	8b1d                	andi	a4,a4,7
    parent->best_score = parent_score;
     406:	df88                	sw	a0,56(a5)
    parent->best_move = (alpha_beta_move){
     408:	0307ae23          	sw	a6,60(a5)
     40c:	c3b8                	sw	a4,64(a5)
     40e:	04b79223          	sh	a1,68(a5)
     412:	04c78323          	sb	a2,70(a5)
    parent->has_move = true;
     416:	04d78423          	sb	a3,72(a5)
    };
  }
  if (parent_score > parent->alpha)
     41a:	5b98                	lw	a4,48(a5)
     41c:	00a74863          	blt	a4,a0,42c <finish_frame+0x74>
    parent->alpha = parent_score;
  return search.status;
     420:	86c1a503          	lw	a0,-1940(gp) # 100005e0 <search>
}
     424:	40be                	lw	ra,204(sp)
     426:	442e                	lw	s0,200(sp)
     428:	6169                	addi	sp,sp,208
     42a:	8082                	ret
    parent->alpha = parent_score;
     42c:	db88                	sw	a0,48(a5)
     42e:	bfcd                	j	420 <finish_frame+0x68>
  if (!parent->has_move || parent_score > parent->best_score) {
     430:	5f98                	lw	a4,56(a5)
     432:	fea754e3          	bge	a4,a0,41a <finish_frame+0x62>
     436:	bf7d                	j	3f4 <finish_frame+0x3c>
        .depth = search.iteration_depth,
     438:	86c18693          	addi	a3,gp,-1940 # 100005e0 <search>
     43c:	468c                	lw	a1,8(a3)
    if (search.iteration_depth == search.max_depth || !node->has_move) {
     43e:	42d8                	lw	a4,4(a3)
    search.result = (alpha_beta_result){
     440:	03c42e03          	lw	t3,60(s0)
     444:	04042303          	lw	t1,64(s0)
     448:	04442883          	lw	a7,68(s0)
     44c:	ce88                	sw	a0,24(a3)
        .has_move = node->has_move,
     44e:	04844503          	lbu	a0,72(s0)
    if (search.iteration_depth == search.max_depth || !node->has_move) {
     452:	8f0d                	sub	a4,a4,a1
    search.has_result = true;
     454:	4805                	li	a6,1
    if (search.iteration_depth == search.max_depth || !node->has_move) {
     456:	00e03733          	snez	a4,a4
    search.result = (alpha_beta_result){
     45a:	01c6a623          	sw	t3,12(a3)
     45e:	0066a823          	sw	t1,16(a3)
     462:	0116aa23          	sw	a7,20(a3)
    search.has_result = true;
     466:	03068223          	sb	a6,36(a3)
    search.result = (alpha_beta_result){
     46a:	cecc                	sw	a1,28(a3)
    if (search.iteration_depth == search.max_depth || !node->has_move) {
     46c:	8f69                	and	a4,a4,a0
    search.result = (alpha_beta_result){
     46e:	02a68023          	sb	a0,32(a3)
    if (search.iteration_depth == search.max_depth || !node->has_move) {
     472:	e31d                	bnez	a4,498 <finish_frame+0xe0>
  --movestack.stack_size;
     474:	4398                	lw	a4,0(a5)
  free(wrapper);
     476:	8532                	mv	a0,a2
  movestack.top = wrapper->next;
     478:	0007a223          	sw	zero,4(a5)
  --movestack.stack_size;
     47c:	177d                	addi	a4,a4,-1
     47e:	c398                	sw	a4,0(a5)
  free(wrapper);
     480:	49e030ef          	jal	391e <free>
      free(pop_move());
     484:	8522                	mv	a0,s0
     486:	498030ef          	jal	391e <free>
}
     48a:	40be                	lw	ra,204(sp)
     48c:	442e                	lw	s0,200(sp)
      search.status = ALPHA_BETA_DONE;
     48e:	4509                	li	a0,2
     490:	86a1a623          	sw	a0,-1940(gp) # 100005e0 <search>
}
     494:	6169                	addi	sp,sp,208
     496:	8082                	ret
      *node = initial_node(node->cb, search.iteration_depth, -SEARCH_INFINITY,
     498:	00042883          	lw	a7,0(s0)
     49c:	00442803          	lw	a6,4(s0)
     4a0:	00842383          	lw	t2,8(s0)
     4a4:	00c42283          	lw	t0,12(s0)
     4a8:	01042f83          	lw	t6,16(s0)
     4ac:	01442f03          	lw	t5,20(s0)
     4b0:	01842e83          	lw	t4,24(s0)
     4b4:	01c42e03          	lw	t3,28(s0)
     4b8:	02045303          	lhu	t1,32(s0)
      ++search.iteration_depth;
     4bc:	00158793          	addi	a5,a1,1
     4c0:	c3ca                	sw	s2,196(sp)
     4c2:	c1ce                	sw	s3,192(sp)
  return (move_node){
     4c4:	04000613          	li	a2,64
     4c8:	4581                	li	a1,0
     4ca:	0108                	addi	a0,sp,128
      ++search.iteration_depth;
     4cc:	c69c                	sw	a5,8(a3)
     4ce:	d63e                	sw	a5,44(sp)
     4d0:	de46                	sw	a7,60(sp)
     4d2:	d446                	sw	a7,40(sp)
     4d4:	c0c2                	sw	a6,64(sp)
     4d6:	d242                	sw	a6,36(sp)
     4d8:	c29e                	sw	t2,68(sp)
     4da:	d01e                	sw	t2,32(sp)
     4dc:	c496                	sw	t0,72(sp)
     4de:	ce16                	sw	t0,28(sp)
     4e0:	c6fe                	sw	t6,76(sp)
     4e2:	cc7e                	sw	t6,24(sp)
     4e4:	c8fa                	sw	t5,80(sp)
     4e6:	ca7a                	sw	t5,20(sp)
     4e8:	caf6                	sw	t4,84(sp)
     4ea:	c876                	sw	t4,16(sp)
     4ec:	ccf2                	sw	t3,88(sp)
     4ee:	c672                	sw	t3,12(sp)
     4f0:	04611e23          	sh	t1,92(sp)
     4f4:	c41a                	sw	t1,8(sp)
      *node = initial_node(node->cb, search.iteration_depth, -SEARCH_INFINITY,
     4f6:	05042903          	lw	s2,80(s0)
     4fa:	05442983          	lw	s3,84(s0)
  return (move_node){
     4fe:	2b3030ef          	jal	3fb0 <memset>
     502:	57b2                	lw	a5,44(sp)
     504:	58a2                	lw	a7,40(sp)
     506:	5812                	lw	a6,36(sp)
     508:	5382                	lw	t2,32(sp)
     50a:	42f2                	lw	t0,28(sp)
     50c:	4fe2                	lw	t6,24(sp)
     50e:	4f52                	lw	t5,20(sp)
     510:	4ec2                	lw	t4,16(sp)
     512:	4e32                	lw	t3,12(sp)
     514:	4322                	lw	t1,8(sp)
     516:	7761                	lui	a4,0xffff8
     518:	0705                	addi	a4,a4,1 # ffff8001 <_stack_top+0xeffe8001>
     51a:	6621                	lui	a2,0x8
     51c:	167d                	addi	a2,a2,-1 # 7fff <_data_load_start+0x2e3b>
     51e:	c93a                	sw	a4,144(sp)
     520:	cd3a                	sw	a4,152(sp)
     522:	c73e                	sw	a5,140(sp)
     524:	d0c6                	sw	a7,96(sp)
     526:	d2c2                	sw	a6,100(sp)
     528:	d49e                	sw	t2,104(sp)
     52a:	d696                	sw	t0,108(sp)
     52c:	d8fe                	sw	t6,112(sp)
     52e:	dafa                	sw	t5,116(sp)
     530:	dcf6                	sw	t4,120(sp)
     532:	def2                	sw	t3,124(sp)
     534:	08611023          	sh	t1,128(sp)
     538:	d94a                	sw	s2,176(sp)
     53a:	db4e                	sw	s3,180(sp)
     53c:	cb32                	sw	a2,148(sp)
      *node = initial_node(node->cb, search.iteration_depth, -SEARCH_INFINITY,
     53e:	109c                	addi	a5,sp,96
     540:	86c18693          	addi	a3,gp,-1940 # 100005e0 <search>
     544:	4798                	lw	a4,8(a5)
     546:	438c                	lw	a1,0(a5)
     548:	43d0                	lw	a2,4(a5)
     54a:	c418                	sw	a4,8(s0)
     54c:	c00c                	sw	a1,0(s0)
     54e:	c050                	sw	a2,4(s0)
     550:	47d8                	lw	a4,12(a5)
     552:	07c1                	addi	a5,a5,16
     554:	0441                	addi	s0,s0,16
     556:	fee42e23          	sw	a4,-4(s0)
     55a:	0198                	addi	a4,sp,192
     55c:	fee794e3          	bne	a5,a4,544 <finish_frame+0x18c>
    return search.status;
     560:	4288                	lw	a0,0(a3)
     562:	491e                	lw	s2,196(sp)
     564:	498e                	lw	s3,192(sp)
     566:	bd7d                	j	424 <finish_frame+0x6c>

00000568 <hash_map_clear>:
void hash_map_clear(hash_map *map) {
     568:	1141                	addi	sp,sp,-16
     56a:	c422                	sw	s0,8(sp)
  memset(map->bucket_heads, 0, sizeof map->bucket_heads);
     56c:	6605                	lui	a2,0x1
void hash_map_clear(hash_map *map) {
     56e:	842a                	mv	s0,a0
  memset(map->bucket_heads, 0, sizeof map->bucket_heads);
     570:	6511                	lui	a0,0x4
     572:	9522                	add	a0,a0,s0
     574:	80060613          	addi	a2,a2,-2048 # 800 <cancel_alpha_beta+0x14>
     578:	4581                	li	a1,0
void hash_map_clear(hash_map *map) {
     57a:	c606                	sw	ra,12(sp)
  memset(map->bucket_heads, 0, sizeof map->bucket_heads);
     57c:	235030ef          	jal	3fb0 <memset>
  map->next_slot = 0u;
     580:	6795                	lui	a5,0x5
     582:	943e                	add	s0,s0,a5
}
     584:	40b2                	lw	ra,12(sp)
  map->next_slot = 0u;
     586:	00041023          	sh	zero,0(s0)
  map->full = false;
     58a:	00040123          	sb	zero,2(s0)
}
     58e:	4422                	lw	s0,8(sp)
     590:	0141                	addi	sp,sp,16
     592:	8082                	ret

00000594 <hash_map_get>:
  for (hash_map_slot slot = map->bucket_heads[hash_map_bucket(hash)];
     594:	6709                	lui	a4,0x2
  return (size_t)(hash & (ALPHA_BETA_HASH_MAP_CAPACITY - 1u));
     596:	3ff5f793          	andi	a5,a1,1023
  for (hash_map_slot slot = map->bucket_heads[hash_map_bucket(hash)];
     59a:	97ba                	add	a5,a5,a4
     59c:	0786                	slli	a5,a5,0x1
     59e:	97aa                	add	a5,a5,a0
     5a0:	0007d783          	lhu	a5,0(a5) # 5000 <__errno+0x150>
       slot != 0u; slot = map->next[slot - 1u]) {
     5a4:	40070893          	addi	a7,a4,1024 # 2400 <start_game+0x16>
     5a8:	e789                	bnez	a5,5b2 <hash_map_get+0x1e>
     5aa:	a805                	j	5da <hash_map_get+0x46>
     5ac:	00075783          	lhu	a5,0(a4)
     5b0:	c78d                	beqz	a5,5da <hash_map_get+0x46>
    if (map->entries[slot - 1u].hash == hash)
     5b2:	17fd                	addi	a5,a5,-1
       slot != 0u; slot = map->next[slot - 1u]) {
     5b4:	01178733          	add	a4,a5,a7
    if (map->entries[slot - 1u].hash == hash)
     5b8:	0792                	slli	a5,a5,0x4
     5ba:	97aa                	add	a5,a5,a0
     5bc:	0007a803          	lw	a6,0(a5)
       slot != 0u; slot = map->next[slot - 1u]) {
     5c0:	0706                	slli	a4,a4,0x1
     5c2:	972a                	add	a4,a4,a0
    if (map->entries[slot - 1u].hash == hash)
     5c4:	feb814e3          	bne	a6,a1,5ac <hash_map_get+0x18>
     5c8:	0047a803          	lw	a6,4(a5)
     5cc:	fec810e3          	bne	a6,a2,5ac <hash_map_get+0x18>
  if (score != NULL)
     5d0:	c299                	beqz	a3,5d6 <hash_map_get+0x42>
    *score = map->entries[slot - 1u].score;
     5d2:	479c                	lw	a5,8(a5)
     5d4:	c29c                	sw	a5,0(a3)
  return true;
     5d6:	4505                	li	a0,1
}
     5d8:	8082                	ret
    return false;
     5da:	4501                	li	a0,0
     5dc:	8082                	ret

000005de <hash_map_put>:
  return (size_t)(hash & (ALPHA_BETA_HASH_MAP_CAPACITY - 1u));
     5de:	3ff5f313          	andi	t1,a1,1023
     5e2:	0306                	slli	t1,t1,0x1
     5e4:	932a                	add	t1,t1,a0
  for (hash_map_slot slot = map->bucket_heads[hash_map_bucket(hash)];
     5e6:	6791                	lui	a5,0x4
     5e8:	979a                	add	a5,a5,t1
     5ea:	0007df83          	lhu	t6,0(a5) # 4000 <memset+0x50>
       slot != 0u; slot = map->next[slot - 1u]) {
     5ee:	020f8b63          	beqz	t6,624 <hash_map_put+0x46>
     5f2:	6889                	lui	a7,0x2
     5f4:	40088893          	addi	a7,a7,1024 # 2400 <start_game+0x16>
  for (hash_map_slot slot = map->bucket_heads[hash_map_bucket(hash)];
     5f8:	87fe                	mv	a5,t6
     5fa:	a021                	j	602 <hash_map_put+0x24>
       slot != 0u; slot = map->next[slot - 1u]) {
     5fc:	00075783          	lhu	a5,0(a4)
     600:	c395                	beqz	a5,624 <hash_map_put+0x46>
    if (map->entries[slot - 1u].hash == hash)
     602:	17fd                	addi	a5,a5,-1
       slot != 0u; slot = map->next[slot - 1u]) {
     604:	01178733          	add	a4,a5,a7
    if (map->entries[slot - 1u].hash == hash)
     608:	0792                	slli	a5,a5,0x4
     60a:	97aa                	add	a5,a5,a0
     60c:	0007a803          	lw	a6,0(a5)
       slot != 0u; slot = map->next[slot - 1u]) {
     610:	0706                	slli	a4,a4,0x1
     612:	972a                	add	a4,a4,a0
    if (map->entries[slot - 1u].hash == hash)
     614:	feb814e3          	bne	a6,a1,5fc <hash_map_put+0x1e>
     618:	0047a803          	lw	a6,4(a5)
     61c:	fec810e3          	bne	a6,a2,5fc <hash_map_put+0x1e>
    map->entries[existing - 1u].score = score;
     620:	c794                	sw	a3,8(a5)
}
     622:	8082                	ret
  const size_t index = map->next_slot;
     624:	6795                	lui	a5,0x5
     626:	97aa                	add	a5,a5,a0
     628:	0007d883          	lhu	a7,0(a5) # 5000 <__errno+0x150>
  if (map->full) {
     62c:	0027cf03          	lbu	t5,2(a5)
  const hash_map_slot slot = (hash_map_slot)(index + 1u);
     630:	00188e13          	addi	t3,a7,1
     634:	0e42                	slli	t3,t3,0x10
     636:	010e5e13          	srli	t3,t3,0x10
  if (map->full) {
     63a:	00489e93          	slli	t4,a7,0x4
     63e:	040f0d63          	beqz	t5,698 <hash_map_put+0xba>
    const size_t old_bucket = hash_map_bucket(map->entries[index].hash);
     642:	01d507b3          	add	a5,a0,t4
  return (size_t)(hash & (ALPHA_BETA_HASH_MAP_CAPACITY - 1u));
     646:	439c                	lw	a5,0(a5)
    hash_map_slot *link = &map->bucket_heads[old_bucket];
     648:	6709                	lui	a4,0x2
  return (size_t)(hash & (ALPHA_BETA_HASH_MAP_CAPACITY - 1u));
     64a:	3ff7f793          	andi	a5,a5,1023
    hash_map_slot *link = &map->bucket_heads[old_bucket];
     64e:	97ba                	add	a5,a5,a4
     650:	0786                	slli	a5,a5,0x1
     652:	97aa                	add	a5,a5,a0
     654:	0007d703          	lhu	a4,0(a5)
    while (*link != slot)
     658:	02ee0263          	beq	t3,a4,67c <hash_map_put+0x9e>
      link = &map->next[*link - 1u];
     65c:	6f89                	lui	t6,0x2
     65e:	3fff8f93          	addi	t6,t6,1023 # 23ff <start_game+0x15>
     662:	01f707b3          	add	a5,a4,t6
     666:	0786                	slli	a5,a5,0x1
     668:	97aa                	add	a5,a5,a0
     66a:	883a                	mv	a6,a4
     66c:	0007d703          	lhu	a4,0(a5)
    while (*link != slot)
     670:	feee19e3          	bne	t3,a4,662 <hash_map_put+0x84>
      link = &map->next[*link - 1u];
     674:	01f807b3          	add	a5,a6,t6
     678:	0786                	slli	a5,a5,0x1
     67a:	97aa                	add	a5,a5,a0
    *link = map->next[index];
     67c:	6709                	lui	a4,0x2
     67e:	40070713          	addi	a4,a4,1024 # 2400 <start_game+0x16>
     682:	9746                	add	a4,a4,a7
     684:	0706                	slli	a4,a4,0x1
     686:	972a                	add	a4,a4,a0
     688:	00075803          	lhu	a6,0(a4)
  map->next[index] = *head;
     68c:	6711                	lui	a4,0x4
     68e:	971a                	add	a4,a4,t1
    *link = map->next[index];
     690:	01079023          	sh	a6,0(a5)
  map->next[index] = *head;
     694:	00075f83          	lhu	t6,0(a4) # 4000 <memset+0x50>
     698:	6789                	lui	a5,0x2
     69a:	40078793          	addi	a5,a5,1024 # 2400 <start_game+0x16>
     69e:	98be                	add	a7,a7,a5
     6a0:	0886                	slli	a7,a7,0x1
     6a2:	01d507b3          	add	a5,a0,t4
  map->entries[index] = (hash_map_entry){.hash = hash, .score = score};
     6a6:	c794                	sw	a3,8(a5)
     6a8:	c38c                	sw	a1,0(a5)
     6aa:	c3d0                	sw	a2,4(a5)
  map->next[index] = *head;
     6ac:	98aa                	add	a7,a7,a0
  *head = slot;
     6ae:	6711                	lui	a4,0x4
  map->next_slot = (hash_map_slot)(slot & (ALPHA_BETA_HASH_MAP_CAPACITY - 1u));
     6b0:	3ffe7793          	andi	a5,t3,1023
  map->next[index] = *head;
     6b4:	01f89023          	sh	t6,0(a7)
  *head = slot;
     6b8:	933a                	add	t1,t1,a4
  map->full = map->full || map->next_slot == 0u;
     6ba:	0017b693          	seqz	a3,a5
  map->next_slot = (hash_map_slot)(slot & (ALPHA_BETA_HASH_MAP_CAPACITY - 1u));
     6be:	6715                	lui	a4,0x5
  *head = slot;
     6c0:	01c31023          	sh	t3,0(t1)
  map->next_slot = (hash_map_slot)(slot & (ALPHA_BETA_HASH_MAP_CAPACITY - 1u));
     6c4:	953a                	add	a0,a0,a4
  map->full = map->full || map->next_slot == 0u;
     6c6:	00df6f33          	or	t5,t5,a3
     6ca:	01e50123          	sb	t5,2(a0) # 4002 <memset+0x52>
  map->next_slot = (hash_map_slot)(slot & (ALPHA_BETA_HASH_MAP_CAPACITY - 1u));
     6ce:	00f51023          	sh	a5,0(a0)
  map->full = map->full || map->next_slot == 0u;
     6d2:	8082                	ret

000006d4 <push_move>:
  if (new_move == NULL) {
     6d4:	c51d                	beqz	a0,702 <push_move+0x2e>
bool push_move(move_node *new_move) {
     6d6:	1101                	addi	sp,sp,-32
     6d8:	c62a                	sw	a0,12(sp)
  move_node_stack_wrapper *wrapper = malloc(sizeof *wrapper);
     6da:	4521                	li	a0,8
bool push_move(move_node *new_move) {
     6dc:	ce06                	sw	ra,28(sp)
  move_node_stack_wrapper *wrapper = malloc(sizeof *wrapper);
     6de:	234030ef          	jal	3912 <malloc>
     6e2:	872a                	mv	a4,a0
  if (wrapper == NULL) {
     6e4:	c10d                	beqz	a0,706 <push_move+0x32>
  wrapper->mn = new_move;
     6e6:	47b2                	lw	a5,12(sp)
}
     6e8:	40f2                	lw	ra,28(sp)
  wrapper->mn = new_move;
     6ea:	c11c                	sw	a5,0(a0)
  wrapper->next = movestack.top;
     6ec:	81018793          	addi	a5,gp,-2032 # 10000584 <movestack>
  ++movestack.stack_size;
     6f0:	4394                	lw	a3,0(a5)
  wrapper->next = movestack.top;
     6f2:	43d0                	lw	a2,4(a5)
  return true;
     6f4:	4505                	li	a0,1
  ++movestack.stack_size;
     6f6:	96aa                	add	a3,a3,a0
     6f8:	c394                	sw	a3,0(a5)
  wrapper->next = movestack.top;
     6fa:	c350                	sw	a2,4(a4)
  movestack.top = wrapper;
     6fc:	c3d8                	sw	a4,4(a5)
}
     6fe:	6105                	addi	sp,sp,32
     700:	8082                	ret
    return false;
     702:	4501                	li	a0,0
}
     704:	8082                	ret
     706:	40f2                	lw	ra,28(sp)
    return false;
     708:	4501                	li	a0,0
}
     70a:	6105                	addi	sp,sp,32
     70c:	8082                	ret

0000070e <pop_move>:
  move_node_stack_wrapper *wrapper = movestack.top;
     70e:	81018793          	addi	a5,gp,-2032 # 10000584 <movestack>
     712:	43c8                	lw	a0,4(a5)
  if (wrapper == NULL) {
     714:	c10d                	beqz	a0,736 <pop_move+0x28>
  --movestack.stack_size;
     716:	4398                	lw	a4,0(a5)
  move_node *node = wrapper->mn;
     718:	4114                	lw	a3,0(a0)
  movestack.top = wrapper->next;
     71a:	4150                	lw	a2,4(a0)
move_node *pop_move(void) {
     71c:	1101                	addi	sp,sp,-32
     71e:	ce06                	sw	ra,28(sp)
  --movestack.stack_size;
     720:	177d                	addi	a4,a4,-1 # 4fff <__errno+0x14f>
  move_node *node = wrapper->mn;
     722:	c636                	sw	a3,12(sp)
  --movestack.stack_size;
     724:	c398                	sw	a4,0(a5)
  movestack.top = wrapper->next;
     726:	c3d0                	sw	a2,4(a5)
  free(wrapper);
     728:	1f6030ef          	jal	391e <free>
     72c:	46b2                	lw	a3,12(sp)
}
     72e:	40f2                	lw	ra,28(sp)
     730:	8536                	mv	a0,a3
     732:	6105                	addi	sp,sp,32
     734:	8082                	ret
     736:	4681                	li	a3,0
     738:	8536                	mv	a0,a3
     73a:	8082                	ret

0000073c <stack_empty>:
bool stack_empty(void) { return movestack.top == NULL; }
     73c:	8141a503          	lw	a0,-2028(gp) # 10000588 <movestack+0x4>
     740:	00153513          	seqz	a0,a0
     744:	8082                	ret

00000746 <chess_history_record>:
                          const struct chessboard *after) {
     746:	1101                	addi	sp,sp,-32
     748:	87b2                	mv	a5,a2
     74a:	ca26                	sw	s1,20(sp)
     74c:	882e                	mv	a6,a1
     74e:	84ae                	mv	s1,a1
     750:	8736                	mv	a4,a3
  if (chessboard_move_is_irreversible(before, move.from_rank, move.from_file,
     752:	4250                	lw	a2,4(a2)
     754:	4794                	lw	a3,8(a5)
     756:	438c                	lw	a1,0(a5)
                          const struct chessboard *after) {
     758:	cc22                	sw	s0,24(sp)
     75a:	842a                	mv	s0,a0
  if (chessboard_move_is_irreversible(before, move.from_rank, move.from_file,
     75c:	8542                	mv	a0,a6
                          const struct chessboard *after) {
     75e:	ce06                	sw	ra,28(sp)
  if (chessboard_move_is_irreversible(before, move.from_rank, move.from_file,
     760:	6bd000ef          	jal	161c <chessboard_move_is_irreversible>
     764:	c911                	beqz	a0,778 <chess_history_record+0x32>
    history->count = 0;
     766:	4a042823          	sw	zero,1200(s0)
    history->next = 0;
     76a:	4a042a23          	sw	zero,1204(s0)
}
     76e:	40f2                	lw	ra,28(sp)
     770:	4462                	lw	s0,24(sp)
     772:	44d2                	lw	s1,20(sp)
     774:	6105                	addi	sp,sp,32
     776:	8082                	ret
  history->keys[history->next] = chessboard_repetition_key(before);
     778:	4b442703          	lw	a4,1204(s0)
     77c:	8526                	mv	a0,s1
     77e:	c63a                	sw	a4,12(sp)
     780:	7e1000ef          	jal	1760 <chessboard_repetition_key>
     784:	4732                	lw	a4,12(sp)
  if (++history->next == CHESS_HISTORY_CAPACITY)
     786:	4b442783          	lw	a5,1204(s0)
  if (history->count < CHESS_HISTORY_CAPACITY)
     78a:	4b042603          	lw	a2,1200(s0)
  history->keys[history->next] = chessboard_repetition_key(before);
     78e:	070e                	slli	a4,a4,0x3
     790:	00e406b3          	add	a3,s0,a4
    history->next = 0;
     794:	f6b78713          	addi	a4,a5,-149
     798:	00e03733          	snez	a4,a4
     79c:	40e00733          	neg	a4,a4
  if (++history->next == CHESS_HISTORY_CAPACITY)
     7a0:	0785                	addi	a5,a5,1
    history->next = 0;
     7a2:	8ff9                	and	a5,a5,a4
  history->keys[history->next] = chessboard_repetition_key(before);
     7a4:	c288                	sw	a0,0(a3)
     7a6:	c2cc                	sw	a1,4(a3)
  if (++history->next == CHESS_HISTORY_CAPACITY)
     7a8:	4af42a23          	sw	a5,1204(s0)
  if (history->count < CHESS_HISTORY_CAPACITY)
     7ac:	09500793          	li	a5,149
     7b0:	fac7efe3          	bltu	a5,a2,76e <chess_history_record+0x28>
    ++history->count;
     7b4:	0605                	addi	a2,a2,1
}
     7b6:	40f2                	lw	ra,28(sp)
    ++history->count;
     7b8:	4ac42823          	sw	a2,1200(s0)
}
     7bc:	4462                	lw	s0,24(sp)
     7be:	44d2                	lw	s1,20(sp)
     7c0:	6105                	addi	sp,sp,32
     7c2:	8082                	ret

000007c4 <chess_history_occurrences>:
unsigned chess_history_occurrences(const chess_history *history, uint64_t key) {
     7c4:	87aa                	mv	a5,a0
  for (unsigned i = 0; i < history->count; ++i)
     7c6:	4b052503          	lw	a0,1200(a0)
     7ca:	c105                	beqz	a0,7ea <chess_history_occurrences+0x26>
     7cc:	050e                	slli	a0,a0,0x3
     7ce:	00a786b3          	add	a3,a5,a0
  unsigned matches = 0;
     7d2:	4501                	li	a0,0
    if (history->keys[i] == key)
     7d4:	4398                	lw	a4,0(a5)
     7d6:	00b71763          	bne	a4,a1,7e4 <chess_history_occurrences+0x20>
     7da:	43d8                	lw	a4,4(a5)
      ++matches;
     7dc:	8f11                	sub	a4,a4,a2
     7de:	00173713          	seqz	a4,a4
     7e2:	953a                	add	a0,a0,a4
  for (unsigned i = 0; i < history->count; ++i)
     7e4:	07a1                	addi	a5,a5,8
     7e6:	fed797e3          	bne	a5,a3,7d4 <chess_history_occurrences+0x10>
}
     7ea:	8082                	ret

000007ec <cancel_alpha_beta>:
void cancel_alpha_beta(void) {
     7ec:	1141                	addi	sp,sp,-16
     7ee:	c04a                	sw	s2,0(sp)
  if (search.status == ALPHA_BETA_RUNNING) {
     7f0:	86c1a703          	lw	a4,-1940(gp) # 100005e0 <search>
void cancel_alpha_beta(void) {
     7f4:	c606                	sw	ra,12(sp)
  if (search.status == ALPHA_BETA_RUNNING) {
     7f6:	4785                	li	a5,1
     7f8:	00f70863          	beq	a4,a5,808 <cancel_alpha_beta+0x1c>
}
     7fc:	40b2                	lw	ra,12(sp)
  search.status = ALPHA_BETA_IDLE;
     7fe:	8601a623          	sw	zero,-1940(gp) # 100005e0 <search>
}
     802:	4902                	lw	s2,0(sp)
     804:	0141                	addi	sp,sp,16
     806:	8082                	ret
     808:	c422                	sw	s0,8(sp)
bool stack_empty(void) { return movestack.top == NULL; }
     80a:	81018413          	addi	s0,gp,-2032 # 10000584 <movestack>
     80e:	4048                	lw	a0,4(s0)
    while (!stack_empty())
     810:	c51d                	beqz	a0,83e <cancel_alpha_beta+0x52>
     812:	c226                	sw	s1,4(sp)
  --movestack.stack_size;
     814:	401c                	lw	a5,0(s0)
  movestack.top = wrapper->next;
     816:	4158                	lw	a4,4(a0)
  move_node *node = wrapper->mn;
     818:	4104                	lw	s1,0(a0)
  --movestack.stack_size;
     81a:	17fd                	addi	a5,a5,-1
     81c:	c01c                	sw	a5,0(s0)
  movestack.top = wrapper->next;
     81e:	c058                	sw	a4,4(s0)
  free(wrapper);
     820:	0fe030ef          	jal	391e <free>
      free(pop_move());
     824:	8526                	mv	a0,s1
     826:	0f8030ef          	jal	391e <free>
bool stack_empty(void) { return movestack.top == NULL; }
     82a:	4048                	lw	a0,4(s0)
    while (!stack_empty())
     82c:	f565                	bnez	a0,814 <cancel_alpha_beta+0x28>
     82e:	4422                	lw	s0,8(sp)
}
     830:	40b2                	lw	ra,12(sp)
  search.status = ALPHA_BETA_IDLE;
     832:	8601a623          	sw	zero,-1940(gp) # 100005e0 <search>
     836:	4492                	lw	s1,4(sp)
}
     838:	4902                	lw	s2,0(sp)
     83a:	0141                	addi	sp,sp,16
     83c:	8082                	ret
     83e:	4422                	lw	s0,8(sp)
     840:	bf75                	j	7fc <cancel_alpha_beta+0x10>

00000842 <start_alpha_beta>:
bool start_alpha_beta(struct chessboard cb, int max_depth) {
     842:	7159                	addi	sp,sp,-112
     844:	d4a2                	sw	s0,104(sp)
     846:	02200613          	li	a2,34
     84a:	842e                	mv	s0,a1
     84c:	85aa                	mv	a1,a0
     84e:	1868                	addi	a0,sp,60
     850:	d686                	sw	ra,108(sp)
     852:	0e5030ef          	jal	4136 <memcpy>
  if (max_depth < 0)
     856:	00044663          	bltz	s0,862 <start_alpha_beta+0x20>
  cancel_alpha_beta();
     85a:	3f49                	jal	7ec <cancel_alpha_beta>
  if (!stack_empty())
     85c:	8141a783          	lw	a5,-2028(gp) # 10000588 <movestack+0x4>
     860:	c791                	beqz	a5,86c <start_alpha_beta+0x2a>
    return false;
     862:	4501                	li	a0,0
}
     864:	50b6                	lw	ra,108(sp)
     866:	5426                	lw	s0,104(sp)
     868:	6165                	addi	sp,sp,112
     86a:	8082                	ret
  if (!push_frame(cb, search.iteration_depth, -SEARCH_INFINITY, SEARCH_INFINITY,
     86c:	56f2                	lw	a3,60(sp)
     86e:	4796                	lw	a5,68(sp)
     870:	4706                	lw	a4,64(sp)
     872:	c036                	sw	a3,0(sp)
     874:	c43e                	sw	a5,8(sp)
     876:	46a6                	lw	a3,72(sp)
     878:	47c6                	lw	a5,80(sp)
     87a:	c23a                	sw	a4,4(sp)
     87c:	4736                	lw	a4,76(sp)
     87e:	c636                	sw	a3,12(sp)
     880:	ca3e                	sw	a5,20(sp)
     882:	46d6                	lw	a3,84(sp)
     884:	05c15783          	lhu	a5,92(sp)
     888:	c83a                	sw	a4,16(sp)
     88a:	4766                	lw	a4,88(sp)
     88c:	cc36                	sw	a3,24(sp)
     88e:	02f11023          	sh	a5,32(sp)
     892:	66a1                	lui	a3,0x8
     894:	7661                	lui	a2,0xffff8
     896:	ce3a                	sw	a4,28(sp)
  search.has_result = false;
     898:	86c18793          	addi	a5,gp,-1940 # 100005e0 <search>
  search.iteration_depth = max_depth == 0 ? 0 : 1;
     89c:	008035b3          	snez	a1,s0
  if (!push_frame(cb, search.iteration_depth, -SEARCH_INFINITY, SEARCH_INFINITY,
     8a0:	16fd                	addi	a3,a3,-1 # 7fff <_data_load_start+0x2e3b>
     8a2:	0605                	addi	a2,a2,1 # ffff8001 <_stack_top+0xeffe8001>
     8a4:	4701                	li	a4,0
     8a6:	850a                	mv	a0,sp
  search.max_depth = max_depth;
     8a8:	c3c0                	sw	s0,4(a5)
  search.iteration_depth = max_depth == 0 ? 0 : 1;
     8aa:	c78c                	sw	a1,8(a5)
  search.has_result = false;
     8ac:	02078223          	sb	zero,36(a5)
    search.history.count = 0;
     8b0:	4c07ac23          	sw	zero,1240(a5)
  if (!push_frame(cb, search.iteration_depth, -SEARCH_INFINITY, SEARCH_INFINITY,
     8b4:	3a79                	jal	252 <push_frame>
     8b6:	86c18793          	addi	a5,gp,-1940 # 100005e0 <search>
     8ba:	c519                	beqz	a0,8c8 <start_alpha_beta+0x86>
}
     8bc:	50b6                	lw	ra,108(sp)
     8be:	5426                	lw	s0,104(sp)
  search.status = ALPHA_BETA_RUNNING;
     8c0:	4705                	li	a4,1
     8c2:	c398                	sw	a4,0(a5)
}
     8c4:	6165                	addi	sp,sp,112
     8c6:	8082                	ret
    search.status = ALPHA_BETA_ERROR;
     8c8:	470d                	li	a4,3
     8ca:	c398                	sw	a4,0(a5)
    return false;
     8cc:	bf61                	j	864 <start_alpha_beta+0x22>

000008ce <start_alpha_beta_with_history>:
  if (max_depth < 0)
     8ce:	0605c463          	bltz	a1,936 <start_alpha_beta_with_history+0x68>
                                   const chess_history *history) {
     8d2:	715d                	addi	sp,sp,-80
     8d4:	c4a2                	sw	s0,72(sp)
     8d6:	c2a6                	sw	s1,68(sp)
     8d8:	c0ca                	sw	s2,64(sp)
     8da:	84aa                	mv	s1,a0
     8dc:	c686                	sw	ra,76(sp)
     8de:	8932                	mv	s2,a2
     8e0:	842e                	mv	s0,a1
  cancel_alpha_beta();
     8e2:	3729                	jal	7ec <cancel_alpha_beta>
  if (!stack_empty())
     8e4:	8141a783          	lw	a5,-2028(gp) # 10000588 <movestack+0x4>
    return false;
     8e8:	4501                	li	a0,0
  if (!stack_empty())
     8ea:	c799                	beqz	a5,8f8 <start_alpha_beta_with_history+0x2a>
}
     8ec:	40b6                	lw	ra,76(sp)
     8ee:	4426                	lw	s0,72(sp)
     8f0:	4496                	lw	s1,68(sp)
     8f2:	4906                	lw	s2,64(sp)
     8f4:	6161                	addi	sp,sp,80
     8f6:	8082                	ret
  search.has_result = false;
     8f8:	86c18793          	addi	a5,gp,-1940 # 100005e0 <search>
     8fc:	02078223          	sb	zero,36(a5)
  if (history)
     900:	864a                	mv	a2,s2
     902:	02090c63          	beqz	s2,93a <start_alpha_beta_with_history+0x6c>
    search.history = *history;
     906:	4b090693          	addi	a3,s2,1200
     90a:	02878713          	addi	a4,a5,40
     90e:	460c                	lw	a1,8(a2)
     910:	00062803          	lw	a6,0(a2)
     914:	4248                	lw	a0,4(a2)
     916:	c70c                	sw	a1,8(a4)
     918:	01072023          	sw	a6,0(a4)
     91c:	c348                	sw	a0,4(a4)
     91e:	464c                	lw	a1,12(a2)
     920:	0641                	addi	a2,a2,16
     922:	0741                	addi	a4,a4,16
     924:	feb72e23          	sw	a1,-4(a4)
     928:	fed613e3          	bne	a2,a3,90e <start_alpha_beta_with_history+0x40>
     92c:	4214                	lw	a3,0(a2)
     92e:	c314                	sw	a3,0(a4)
     930:	4254                	lw	a3,4(a2)
     932:	c354                	sw	a3,4(a4)
     934:	a029                	j	93e <start_alpha_beta_with_history+0x70>
    return false;
     936:	4501                	li	a0,0
}
     938:	8082                	ret
    search.history.count = 0;
     93a:	4c07ac23          	sw	zero,1240(a5)
  search.iteration_depth = max_depth == 0 ? 0 : 1;
     93e:	00803733          	snez	a4,s0
  if (!push_frame(cb, search.iteration_depth, -SEARCH_INFINITY, SEARCH_INFINITY,
     942:	85a6                	mv	a1,s1
     944:	02200613          	li	a2,34
     948:	0808                	addi	a0,sp,16
  search.iteration_depth = max_depth == 0 ? 0 : 1;
     94a:	c798                	sw	a4,8(a5)
  search.max_depth = max_depth;
     94c:	c3c0                	sw	s0,4(a5)
  search.iteration_depth = max_depth == 0 ? 0 : 1;
     94e:	c63a                	sw	a4,12(sp)
  if (!push_frame(cb, search.iteration_depth, -SEARCH_INFINITY, SEARCH_INFINITY,
     950:	7e6030ef          	jal	4136 <memcpy>
     954:	45b2                	lw	a1,12(sp)
     956:	66a1                	lui	a3,0x8
     958:	7661                	lui	a2,0xffff8
     95a:	0808                	addi	a0,sp,16
     95c:	16fd                	addi	a3,a3,-1 # 7fff <_data_load_start+0x2e3b>
     95e:	0605                	addi	a2,a2,1 # ffff8001 <_stack_top+0xeffe8001>
     960:	4701                	li	a4,0
     962:	38c5                	jal	252 <push_frame>
     964:	86c18793          	addi	a5,gp,-1940 # 100005e0 <search>
     968:	c909                	beqz	a0,97a <start_alpha_beta_with_history+0xac>
}
     96a:	40b6                	lw	ra,76(sp)
     96c:	4426                	lw	s0,72(sp)
  search.status = ALPHA_BETA_RUNNING;
     96e:	4705                	li	a4,1
     970:	c398                	sw	a4,0(a5)
}
     972:	4496                	lw	s1,68(sp)
     974:	4906                	lw	s2,64(sp)
     976:	6161                	addi	sp,sp,80
     978:	8082                	ret
    search.status = ALPHA_BETA_ERROR;
     97a:	470d                	li	a4,3
     97c:	c398                	sw	a4,0(a5)
    return false;
     97e:	b7bd                	j	8ec <start_alpha_beta_with_history+0x1e>

00000980 <get_alpha_beta_result>:
  if (!search.has_result || result == NULL)
     980:	86c18793          	addi	a5,gp,-1940 # 100005e0 <search>
     984:	0247c603          	lbu	a2,36(a5)
     988:	00153693          	seqz	a3,a0
bool get_alpha_beta_result(alpha_beta_result *result) {
     98c:	872a                	mv	a4,a0
  if (!search.has_result || result == NULL)
     98e:	00164613          	xori	a2,a2,1
     992:	8ed1                	or	a3,a3,a2
     994:	e28d                	bnez	a3,9b6 <get_alpha_beta_result+0x36>
  *result = search.result;
     996:	4b88                	lw	a0,16(a5)
     998:	00c7a803          	lw	a6,12(a5)
     99c:	4bcc                	lw	a1,20(a5)
     99e:	4f90                	lw	a2,24(a5)
     9a0:	4fd4                	lw	a3,28(a5)
     9a2:	c348                	sw	a0,4(a4)
     9a4:	01072023          	sw	a6,0(a4)
     9a8:	c70c                	sw	a1,8(a4)
     9aa:	c750                	sw	a2,12(a4)
     9ac:	cb14                	sw	a3,16(a4)
     9ae:	539c                	lw	a5,32(a5)
  return true;
     9b0:	4505                	li	a0,1
  *result = search.result;
     9b2:	cb5c                	sw	a5,20(a4)
  return true;
     9b4:	8082                	ret
    return false;
     9b6:	4501                	li	a0,0
}
     9b8:	8082                	ret

000009ba <run_next_step>:

alpha_beta_status run_next_step(void) {
     9ba:	7119                	addi	sp,sp,-128
     9bc:	daa6                	sw	s1,116(sp)
  if (search.status != ALPHA_BETA_RUNNING)
     9be:	86c18493          	addi	s1,gp,-1940 # 100005e0 <search>
     9c2:	4088                	lw	a0,0(s1)
alpha_beta_status run_next_step(void) {
     9c4:	de86                	sw	ra,124(sp)
  if (search.status != ALPHA_BETA_RUNNING)
     9c6:	4785                	li	a5,1
     9c8:	10f51963          	bne	a0,a5,ada <run_next_step+0x120>
    return search.status;

  move_node *node = movestack.top->mn;
     9cc:	8141a783          	lw	a5,-2028(gp) # 10000588 <movestack+0x4>
     9d0:	dca2                	sw	s0,120(sp)
     9d2:	4380                	lw	s0,0(a5)
  if (node->repeated_threefold) {
     9d4:	05944783          	lbu	a5,89(s0)
     9d8:	10079563          	bnez	a5,ae2 <run_next_step+0x128>
    /* Score the draw one centipawn below equality from the root side's view. */
    const int ply = search.iteration_depth - node->depth;
    return finish_frame((ply & 1) ? -REPETITION_SCORE : REPETITION_SCORE);
  }
  if (node->alpha >= node->beta)
     9dc:	5818                	lw	a4,48(s0)
     9de:	585c                	lw	a5,52(s0)
     9e0:	14f75863          	bge	a4,a5,b30 <run_next_step+0x176>
  while (node->source_square < 64) {
     9e4:	5408                	lw	a0,40(s0)
     9e6:	d8ca                	sw	s2,112(sp)
     9e8:	03f00913          	li	s2,63
     9ec:	10a96663          	bltu	s2,a0,af8 <run_next_step+0x13e>
    node->cm = get_new_move(&node->cb, rank, file, node->cm.rank, node->cm.file,
     9f0:	02240683          	lb	a3,34(s0)
     9f4:	02340703          	lb	a4,35(s0)
     9f8:	02444783          	lbu	a5,36(s0)
     9fc:	00757613          	andi	a2,a0,7
     a00:	00355593          	srli	a1,a0,0x3
     a04:	a02d                	j	a2e <run_next_step+0x74>
    ++node->source_square;
     a06:	5408                	lw	a0,40(s0)
    node->cm =
     a08:	02040223          	sb	zero,36(s0)
     a0c:	4781                	li	a5,0
    ++node->source_square;
     a0e:	0505                	addi	a0,a0,1
        (struct chess_move){(int8_t)(node->source_square / 8),
     a10:	00355593          	srli	a1,a0,0x3
     a14:	01859693          	slli	a3,a1,0x18
                            (int8_t)(node->source_square % 8), CHESS_EMPTY};
     a18:	00757613          	andi	a2,a0,7
        (struct chess_move){(int8_t)(node->source_square / 8),
     a1c:	86e1                	srai	a3,a3,0x18
    ++node->source_square;
     a1e:	d408                	sw	a0,40(s0)
    node->cm =
     a20:	02d40123          	sb	a3,34(s0)
     a24:	02c401a3          	sb	a2,35(s0)
                            (int8_t)(node->source_square % 8), CHESS_EMPTY};
     a28:	8732                	mv	a4,a2
  while (node->source_square < 64) {
     a2a:	0ca96763          	bltu	s2,a0,af8 <run_next_step+0x13e>
    node->cm = get_new_move(&node->cb, rank, file, node->cm.rank, node->cm.file,
     a2e:	8522                	mv	a0,s0
     a30:	2c65                	jal	ce8 <get_new_move>
    if (node->cm.rank >= 0)
     a32:	01851793          	slli	a5,a0,0x18
    node->cm = get_new_move(&node->cb, rank, file, node->cm.rank, node->cm.file,
     a36:	00855693          	srli	a3,a0,0x8
     a3a:	01055713          	srli	a4,a0,0x10
    if (node->cm.rank >= 0)
     a3e:	87e1                	srai	a5,a5,0x18
    node->cm = get_new_move(&node->cb, rank, file, node->cm.rank, node->cm.file,
     a40:	02a40123          	sb	a0,34(s0)
     a44:	02d401a3          	sb	a3,35(s0)
     a48:	02e40223          	sb	a4,36(s0)
    if (node->cm.rank >= 0)
     a4c:	fa07cde3          	bltz	a5,a06 <run_next_step+0x4c>
    const int ply = search.iteration_depth - node->depth;
    return finish_frame(-MATE_SCORE +
                        (ply < MAX_MATE_PLY ? ply : MAX_MATE_PLY));
  }

  const int from_rank = (int)(node->source_square / 8);
     a50:	5410                	lw	a2,40(s0)
  const int from_file = (int)(node->source_square % 8);
  struct chessboard child;
  if (!chessboard_try_generated_move(&node->cb, from_rank, from_file, node->cm,
     a52:	02444783          	lbu	a5,36(s0)
     a56:	02245683          	lhu	a3,34(s0)
  const int from_file = (int)(node->source_square % 8);
     a5a:	00767913          	andi	s2,a2,7
  if (!chessboard_try_generated_move(&node->cb, from_rank, from_file, node->cm,
     a5e:	07c2                	slli	a5,a5,0x10
  const int from_rank = (int)(node->source_square / 8);
     a60:	00365593          	srli	a1,a2,0x3
  if (!chessboard_try_generated_move(&node->cb, from_rank, from_file, node->cm,
     a64:	8edd                	or	a3,a3,a5
     a66:	864a                	mv	a2,s2
     a68:	00f8                	addi	a4,sp,76
     a6a:	8522                	mv	a0,s0
     a6c:	c62e                	sw	a1,12(sp)
     a6e:	27f1                	jal	123a <chessboard_try_generated_move>
     a70:	45b2                	lw	a1,12(sp)
     a72:	c12d                	beqz	a0,ad4 <run_next_step+0x11a>
                                     &child))
    return search.status;

  if (node->depth == 0)
     a74:	02c42883          	lw	a7,44(s0)
     a78:	0c088063          	beqz	a7,b38 <run_next_step+0x17e>
    return finish_frame(get_score(node));

  const bool irreversible = chessboard_move_is_irreversible(
     a7c:	02444783          	lbu	a5,36(s0)
     a80:	02245683          	lhu	a3,34(s0)
     a84:	00f8                	addi	a4,sp,76
     a86:	07c2                	slli	a5,a5,0x10
     a88:	8edd                	or	a3,a3,a5
     a8a:	864a                	mv	a2,s2
     a8c:	8522                	mv	a0,s0
     a8e:	38f000ef          	jal	161c <chessboard_move_is_irreversible>
      &node->cb, from_rank, from_file, node->cm, &child);
  if (!push_frame(child, node->depth - 1, -node->beta, -node->alpha,
     a92:	5814                	lw	a3,48(s0)
     a94:	5850                	lw	a2,52(s0)
     a96:	544c                	lw	a1,44(s0)
     a98:	42b6                	lw	t0,76(sp)
     a9a:	4fc6                	lw	t6,80(sp)
     a9c:	4f56                	lw	t5,84(sp)
     a9e:	4ee6                	lw	t4,88(sp)
     aa0:	4e76                	lw	t3,92(sp)
     aa2:	5306                	lw	t1,96(sp)
     aa4:	5896                	lw	a7,100(sp)
     aa6:	5826                	lw	a6,104(sp)
     aa8:	06c15783          	lhu	a5,108(sp)
  const bool irreversible = chessboard_move_is_irreversible(
     aac:	872a                	mv	a4,a0
  if (!push_frame(child, node->depth - 1, -node->beta, -node->alpha,
     aae:	40d006b3          	neg	a3,a3
     ab2:	40c00633          	neg	a2,a2
     ab6:	15fd                	addi	a1,a1,-1
     ab8:	0808                	addi	a0,sp,16
     aba:	c816                	sw	t0,16(sp)
     abc:	ca7e                	sw	t6,20(sp)
     abe:	cc7a                	sw	t5,24(sp)
     ac0:	ce76                	sw	t4,28(sp)
     ac2:	d072                	sw	t3,32(sp)
     ac4:	d21a                	sw	t1,36(sp)
     ac6:	d446                	sw	a7,40(sp)
     ac8:	d642                	sw	a6,44(sp)
     aca:	02f11823          	sh	a5,48(sp)
     ace:	f84ff0ef          	jal	252 <push_frame>
     ad2:	cd5d                	beqz	a0,b90 <run_next_step+0x1d6>
                  irreversible)) {
    cancel_alpha_beta();
    search.status = ALPHA_BETA_ERROR;
  }
  return search.status;
     ad4:	4088                	lw	a0,0(s1)
     ad6:	5466                	lw	s0,120(sp)
     ad8:	5946                	lw	s2,112(sp)
}
     ada:	50f6                	lw	ra,124(sp)
     adc:	54d6                	lw	s1,116(sp)
     ade:	6109                	addi	sp,sp,128
     ae0:	8082                	ret
    const int ply = search.iteration_depth - node->depth;
     ae2:	4488                	lw	a0,8(s1)
     ae4:	545c                	lw	a5,44(s0)
     ae6:	8d1d                	sub	a0,a0,a5
    return finish_frame((ply & 1) ? -REPETITION_SCORE : REPETITION_SCORE);
     ae8:	8905                	andi	a0,a0,1
     aea:	e111                	bnez	a0,aee <run_next_step+0x134>
     aec:	557d                	li	a0,-1
    return finish_frame(node->best_score);
     aee:	5466                	lw	s0,120(sp)
}
     af0:	50f6                	lw	ra,124(sp)
     af2:	54d6                	lw	s1,116(sp)
     af4:	6109                	addi	sp,sp,128
    return finish_frame(-MATE_SCORE +
     af6:	b0c9                	j	3b8 <finish_frame>
    if (node->has_move)
     af8:	04844783          	lbu	a5,72(s0)
     afc:	ef85                	bnez	a5,b34 <run_next_step+0x17a>
        (node->cb.flags & CHESS_BLACK_TO_MOVE) ? CHESS_BLACK : CHESS_WHITE;
     afe:	02044583          	lbu	a1,32(s0)
    if (!chessboard_in_check(&node->cb, color))
     b02:	8522                	mv	a0,s0
        (node->cb.flags & CHESS_BLACK_TO_MOVE) ? CHESS_BLACK : CHESS_WHITE;
     b04:	8185                	srli	a1,a1,0x1
    if (!chessboard_in_check(&node->cb, color))
     b06:	89a1                	andi	a1,a1,8
     b08:	2dc5                	jal	11f8 <chessboard_in_check>
     b0a:	cd09                	beqz	a0,b24 <run_next_step+0x16a>
    const int ply = search.iteration_depth - node->depth;
     b0c:	449c                	lw	a5,8(s1)
     b0e:	5454                	lw	a3,44(s0)
                        (ply < MAX_MATE_PLY ? ply : MAX_MATE_PLY));
     b10:	3e800713          	li	a4,1000
    const int ply = search.iteration_depth - node->depth;
     b14:	8f95                	sub	a5,a5,a3
                        (ply < MAX_MATE_PLY ? ply : MAX_MATE_PLY));
     b16:	00f75363          	bge	a4,a5,b1c <run_next_step+0x162>
     b1a:	87ba                	mv	a5,a4
    return finish_frame(-MATE_SCORE +
     b1c:	7565                	lui	a0,0xffff9
     b1e:	ad050513          	addi	a0,a0,-1328 # ffff8ad0 <_stack_top+0xeffe8ad0>
     b22:	953e                	add	a0,a0,a5
     b24:	5466                	lw	s0,120(sp)
     b26:	5946                	lw	s2,112(sp)
}
     b28:	50f6                	lw	ra,124(sp)
     b2a:	54d6                	lw	s1,116(sp)
     b2c:	6109                	addi	sp,sp,128
    return finish_frame(-MATE_SCORE +
     b2e:	b069                	j	3b8 <finish_frame>
    return finish_frame(node->best_score);
     b30:	5c08                	lw	a0,56(s0)
     b32:	bf75                	j	aee <run_next_step+0x134>
      return finish_frame(node->best_score);
     b34:	5c08                	lw	a0,56(s0)
     b36:	b7fd                	j	b24 <run_next_step+0x16a>
      cb->ep == 0 ? node->repetition_key : chessboard_hash(cb);
     b38:	02144783          	lbu	a5,33(s0)
     b3c:	e3a5                	bnez	a5,b9c <run_next_step+0x1e2>
  const uint64_t hash =
     b3e:	4828                	lw	a0,80(s0)
     b40:	486c                	lw	a1,84(s0)
  return (size_t)(hash & (ALPHA_BETA_HASH_MAP_CAPACITY - 1u));
     b42:	3ff57793          	andi	a5,a0,1023
  for (hash_map_slot slot = map->bucket_heads[hash_map_bucket(hash)];
     b46:	6709                	lui	a4,0x2
     b48:	97ba                	add	a5,a5,a4
     b4a:	100016b7          	lui	a3,0x10001
     b4e:	0786                	slli	a5,a5,0x1
     b50:	ac068693          	addi	a3,a3,-1344 # 10000ac0 <hm>
     b54:	97b6                	add	a5,a5,a3
     b56:	0007d783          	lhu	a5,0(a5)
       slot != 0u; slot = map->next[slot - 1u]) {
     b5a:	c795                	beqz	a5,b86 <run_next_step+0x1cc>
     b5c:	40070813          	addi	a6,a4,1024 # 2400 <start_game+0x16>
     b60:	a021                	j	b68 <run_next_step+0x1ae>
     b62:	00075783          	lhu	a5,0(a4)
     b66:	c385                	beqz	a5,b86 <run_next_step+0x1cc>
    if (map->entries[slot - 1u].hash == hash)
     b68:	17fd                	addi	a5,a5,-1
       slot != 0u; slot = map->next[slot - 1u]) {
     b6a:	01078733          	add	a4,a5,a6
    if (map->entries[slot - 1u].hash == hash)
     b6e:	0792                	slli	a5,a5,0x4
     b70:	97b6                	add	a5,a5,a3
     b72:	4390                	lw	a2,0(a5)
       slot != 0u; slot = map->next[slot - 1u]) {
     b74:	0706                	slli	a4,a4,0x1
     b76:	9736                	add	a4,a4,a3
    if (map->entries[slot - 1u].hash == hash)
     b78:	fea615e3          	bne	a2,a0,b62 <run_next_step+0x1a8>
     b7c:	43d0                	lw	a2,4(a5)
     b7e:	feb612e3          	bne	a2,a1,b62 <run_next_step+0x1a8>
    memcpy(&score, &cached_score, sizeof score);
     b82:	0087a883          	lw	a7,8(a5)
    return finish_frame(get_score(node));
     b86:	8546                	mv	a0,a7
     b88:	3805                	jal	3b8 <finish_frame>
     b8a:	5466                	lw	s0,120(sp)
     b8c:	5946                	lw	s2,112(sp)
     b8e:	b7b1                	j	ada <run_next_step+0x120>
    cancel_alpha_beta();
     b90:	39b1                	jal	7ec <cancel_alpha_beta>
    search.status = ALPHA_BETA_ERROR;
     b92:	450d                	li	a0,3
     b94:	5466                	lw	s0,120(sp)
     b96:	5946                	lw	s2,112(sp)
     b98:	c088                	sw	a0,0(s1)
     b9a:	b781                	j	ada <run_next_step+0x120>
      cb->ep == 0 ? node->repetition_key : chessboard_hash(cb);
     b9c:	8522                	mv	a0,s0
     b9e:	c646                	sw	a7,12(sp)
     ba0:	2db000ef          	jal	167a <chessboard_hash>
     ba4:	48b2                	lw	a7,12(sp)
     ba6:	bf71                	j	b42 <run_next_step+0x188>

00000ba8 <square_attacked>:
  }
}

static bool square_attacked(const struct chessboard *cb, int rank, int file,
                            unsigned attacker) {
  const int pawn_rank = rank + (attacker == CHESS_WHITE ? -1 : 1);
     ba8:	00d037b3          	snez	a5,a3
     bac:	0786                	slli	a5,a5,0x1
     bae:	17fd                	addi	a5,a5,-1
                            unsigned attacker) {
     bb0:	8e2a                	mv	t3,a0
     bb2:	fff60713          	addi	a4,a2,-1
  const int pawn_rank = rank + (attacker == CHESS_WHITE ? -1 : 1);
     bb6:	00b78533          	add	a0,a5,a1
  for (int file_offset = -1; file_offset <= 1; file_offset += 2) {
     bba:	00360e93          	addi	t4,a2,3
    const int pawn_file = file + file_offset;
    if (on_board(pawn_rank, pawn_file) &&
     bbe:	431d                	li	t1,7

static inline uint8_t chessboard_get_piece(const struct chessboard *board,
                                           unsigned rank, unsigned file) {
  unsigned byte_index = rank * 4u + file / 2u;
  unsigned shift = (file & 1u) * 4u;
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
     bc0:	00251793          	slli	a5,a0,0x2
  unsigned byte_index = rank * 4u + file / 2u;
     bc4:	00175813          	srli	a6,a4,0x1
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
     bc8:	97f2                	add	a5,a5,t3
     bca:	97c2                	add	a5,a5,a6
  return (unsigned)rank < 8u && (unsigned)file < 8u;
     bcc:	00a768b3          	or	a7,a4,a0
  unsigned shift = (file & 1u) * 4u;
     bd0:	00177813          	andi	a6,a4,1
     bd4:	080a                	slli	a6,a6,0x2
  for (int file_offset = -1; file_offset <= 1; file_offset += 2) {
     bd6:	0709                	addi	a4,a4,2
        piece_at(cb, pawn_rank, pawn_file) == (CHESS_PAWN | attacker))
     bd8:	0016ef13          	ori	t5,a3,1
    if (on_board(pawn_rank, pawn_file) &&
     bdc:	01136963          	bltu	t1,a7,bee <square_attacked+0x46>
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
     be0:	0007c783          	lbu	a5,0(a5)
     be4:	4107d7b3          	sra	a5,a5,a6
        piece_at(cb, pawn_rank, pawn_file) == (CHESS_PAWN | attacker))
     be8:	8bbd                	andi	a5,a5,15
    if (on_board(pawn_rank, pawn_file) &&
     bea:	0de78563          	beq	a5,t5,cb4 <square_attacked+0x10c>
  for (int file_offset = -1; file_offset <= 1; file_offset += 2) {
     bee:	fdd719e3          	bne	a4,t4,bc0 <square_attacked+0x18>
     bf2:	6815                	lui	a6,0x5
     bf4:	05080813          	addi	a6,a6,80 # 5050 <knight_steps>
     bf8:	01080e93          	addi	t4,a6,16
  }

  for (unsigned i = 0; i < 8; ++i) {
    const int knight_rank = rank + knight_steps[i].rank;
    const int knight_file = file + knight_steps[i].file;
    if (on_board(knight_rank, knight_file) &&
     bfc:	431d                	li	t1,7
        piece_at(cb, knight_rank, knight_file) == (CHESS_KNIGHT | attacker))
     bfe:	0026ef13          	ori	t5,a3,2
    const int knight_rank = rank + knight_steps[i].rank;
     c02:	00080783          	lb	a5,0(a6)
    const int knight_file = file + knight_steps[i].file;
     c06:	00180703          	lb	a4,1(a6)
  for (unsigned i = 0; i < 8; ++i) {
     c0a:	0809                	addi	a6,a6,2
    const int knight_rank = rank + knight_steps[i].rank;
     c0c:	97ae                	add	a5,a5,a1
    const int knight_file = file + knight_steps[i].file;
     c0e:	9732                	add	a4,a4,a2
     c10:	00279893          	slli	a7,a5,0x2
  unsigned byte_index = rank * 4u + file / 2u;
     c14:	00175513          	srli	a0,a4,0x1
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
     c18:	98f2                	add	a7,a7,t3
     c1a:	98aa                	add	a7,a7,a0
  return (unsigned)rank < 8u && (unsigned)file < 8u;
     c1c:	8fd9                	or	a5,a5,a4
  unsigned shift = (file & 1u) * 4u;
     c1e:	00177513          	andi	a0,a4,1
     c22:	050a                	slli	a0,a0,0x2
    if (on_board(knight_rank, knight_file) &&
     c24:	00f36963          	bltu	t1,a5,c36 <square_attacked+0x8e>
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
     c28:	0008c783          	lbu	a5,0(a7)
     c2c:	40a7d7b3          	sra	a5,a5,a0
        piece_at(cb, knight_rank, knight_file) == (CHESS_KNIGHT | attacker))
     c30:	8bbd                	andi	a5,a5,15
    if (on_board(knight_rank, knight_file) &&
     c32:	09e78163          	beq	a5,t5,cb4 <square_attacked+0x10c>
  for (unsigned i = 0; i < 8; ++i) {
     c36:	fdd816e3          	bne	a6,t4,c02 <square_attacked+0x5a>
                            unsigned attacker) {
     c3a:	1141                	addi	sp,sp,-16
     c3c:	c622                	sw	s0,12(sp)
     c3e:	c426                	sw	s1,8(sp)
      return true;
  }

  for (unsigned ray = 0; ray < 8; ++ray) {
     c40:	4e81                	li	t4,0
    const struct offset direction = ray_directions[ray];
    const unsigned slider = (ray & 1u) ? CHESS_BISHOP : CHESS_ROOK;
    int r = rank + direction.rank;
    int f = file + direction.file;
    unsigned distance = 1;
    for (; on_board(r, f);
     c42:	4f9d                	li	t6,7
    const unsigned slider = (ray & 1u) ? CHESS_BISHOP : CHESS_ROOK;
     c44:	4391                	li	t2,4
  for (unsigned ray = 0; ray < 8; ++ray) {
     c46:	42a1                	li	t0,8
     c48:	a809                	j	c5a <square_attacked+0xb2>
         r += direction.rank, f += direction.file, ++distance) {
      const uint8_t piece = piece_at(cb, r, f);
      if (piece == CHESS_EMPTY)
        continue;
      if ((piece & CHESS_BLACK) == attacker) {
     c4a:	0087f713          	andi	a4,a5,8
     c4e:	06d70563          	beq	a4,a3,cb8 <square_attacked+0x110>
  for (unsigned ray = 0; ray < 8; ++ray) {
     c52:	0e85                	addi	t4,t4,1
     c54:	0809                	addi	a6,a6,2
     c56:	045e8a63          	beq	t4,t0,caa <square_attacked+0x102>
    int r = rank + direction.rank;
     c5a:	00080403          	lb	s0,0(a6)
    int f = file + direction.file;
     c5e:	00180483          	lb	s1,1(a6)
    int r = rank + direction.rank;
     c62:	00b40333          	add	t1,s0,a1
    int f = file + direction.file;
     c66:	00c48733          	add	a4,s1,a2
  return (unsigned)rank < 8u && (unsigned)file < 8u;
     c6a:	00e367b3          	or	a5,t1,a4
    for (; on_board(r, f);
     c6e:	feffe2e3          	bltu	t6,a5,c52 <square_attacked+0xaa>
    unsigned distance = 1;
     c72:	4f05                	li	t5,1
     c74:	00231793          	slli	a5,t1,0x2
  unsigned byte_index = rank * 4u + file / 2u;
     c78:	00175513          	srli	a0,a4,0x1
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
     c7c:	97f2                	add	a5,a5,t3
     c7e:	97aa                	add	a5,a5,a0
     c80:	0007c783          	lbu	a5,0(a5)
  unsigned shift = (file & 1u) * 4u;
     c84:	00177893          	andi	a7,a4,1
     c88:	088a                	slli	a7,a7,0x2
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
     c8a:	4117d7b3          	sra	a5,a5,a7
      if (piece == CHESS_EMPTY)
     c8e:	00f7f513          	andi	a0,a5,15
     c92:	fd45                	bnez	a0,c4a <square_attacked+0xa2>
         r += direction.rank, f += direction.file, ++distance) {
     c94:	9322                	add	t1,t1,s0
     c96:	9726                	add	a4,a4,s1
  return (unsigned)rank < 8u && (unsigned)file < 8u;
     c98:	00e367b3          	or	a5,t1,a4
         r += direction.rank, f += direction.file, ++distance) {
     c9c:	0f05                	addi	t5,t5,1
    for (; on_board(r, f);
     c9e:	fcfffbe3          	bgeu	t6,a5,c74 <square_attacked+0xcc>
  for (unsigned ray = 0; ray < 8; ++ray) {
     ca2:	0e85                	addi	t4,t4,1
     ca4:	0809                	addi	a6,a6,2
     ca6:	fa5e9ae3          	bne	t4,t0,c5a <square_attacked+0xb2>
          return true;
      }
      break;
    }
  }
  return false;
     caa:	4501                	li	a0,0
}
     cac:	4432                	lw	s0,12(sp)
     cae:	44a2                	lw	s1,8(sp)
     cb0:	0141                	addi	sp,sp,16
     cb2:	8082                	ret
      return true;
     cb4:	4505                	li	a0,1
}
     cb6:	8082                	ret
    const unsigned slider = (ray & 1u) ? CHESS_BISHOP : CHESS_ROOK;
     cb8:	001ef513          	andi	a0,t4,1
     cbc:	8b9d                	andi	a5,a5,7
     cbe:	40a38533          	sub	a0,t2,a0
        if (type == slider || type == CHESS_QUEEN ||
     cc2:	8d1d                	sub	a0,a0,a5
     cc4:	ffb78713          	addi	a4,a5,-5
     cc8:	00153513          	seqz	a0,a0
     ccc:	00173713          	seqz	a4,a4
     cd0:	8d59                	or	a0,a0,a4
     cd2:	fd69                	bnez	a0,cac <square_attacked+0x104>
            (type == CHESS_KING && distance == 1))
     cd4:	17e9                	addi	a5,a5,-6
     cd6:	1f7d                	addi	t5,t5,-1
     cd8:	0017b793          	seqz	a5,a5
     cdc:	001f3f13          	seqz	t5,t5
     ce0:	01e7f533          	and	a0,a5,t5
        if (type == slider || type == CHESS_QUEEN ||
     ce4:	d53d                	beqz	a0,c52 <square_attacked+0xaa>
     ce6:	b7d9                	j	cac <square_attacked+0x104>

00000ce8 <get_new_move>:
  if (!on_board(rank, file) || !on_board(last_pos_r, last_pos_f))
     ce8:	00e6e833          	or	a6,a3,a4
     cec:	00c5e8b3          	or	a7,a1,a2
     cf0:	01186833          	or	a6,a6,a7
     cf4:	4e9d                	li	t4,7
     cf6:	110ee063          	bltu	t4,a6,df6 <get_new_move+0x10e>
  unsigned byte_index = rank * 4u + file / 2u;
     cfa:	00259813          	slli	a6,a1,0x2
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
     cfe:	010502b3          	add	t0,a0,a6
  unsigned byte_index = rank * 4u + file / 2u;
     d02:	00165393          	srli	t2,a2,0x1
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
     d06:	00728833          	add	a6,t0,t2
     d0a:	00084803          	lbu	a6,0(a6)
  unsigned shift = (file & 1u) * 4u;
     d0e:	00167893          	andi	a7,a2,1
     d12:	00289f93          	slli	t6,a7,0x2
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
     d16:	41f85833          	sra	a6,a6,t6
     d1a:	00f87893          	andi	a7,a6,15
  if (piece == CHESS_EMPTY || (piece & CHESS_BLACK) != color)
     d1e:	0e088963          	beqz	a7,e10 <get_new_move+0x128>
      (cb->flags & CHESS_BLACK_TO_MOVE) != 0u ? CHESS_BLACK : CHESS_WHITE;
     d22:	02054f03          	lbu	t5,32(a0)
  if (piece == CHESS_EMPTY || (piece & CHESS_BLACK) != color)
     d26:	00887893          	andi	a7,a6,8
      (cb->flags & CHESS_BLACK_TO_MOVE) != 0u ? CHESS_BLACK : CHESS_WHITE;
     d2a:	001f5e13          	srli	t3,t5,0x1
  const unsigned color =
     d2e:	008e7e13          	andi	t3,t3,8
  if (piece == CHESS_EMPTY || (piece & CHESS_BLACK) != color)
     d32:	0dc89263          	bne	a7,t3,df6 <get_new_move+0x10e>
  const unsigned type = piece & CHESS_TYPE_MASK;
     d36:	00787813          	andi	a6,a6,7
  switch (type) {
     d3a:	4895                	li	a7,5
                               uint8_t last_promotion) {
     d3c:	7139                	addi	sp,sp,-64
  switch (type) {
     d3e:	3d08ea63          	bltu	a7,a6,1112 <get_new_move+0x42a>
     d42:	4889                	li	a7,2
     d44:	2b08ee63          	bltu	a7,a6,1000 <get_new_move+0x318>
     d48:	4305                	li	t1,1
     d4a:	0c680f63          	beq	a6,t1,e28 <get_new_move+0x140>
     d4e:	19181563          	bne	a6,a7,ed8 <get_new_move+0x1f0>
  const struct offset *steps = type == CHESS_KING ? king : knight_steps;
     d52:	6e95                	lui	t4,0x5
     d54:	da4a                	sw	s2,52(sp)
     d56:	de22                	sw	s0,60(sp)
     d58:	dc26                	sw	s1,56(sp)
     d5a:	d652                	sw	s4,44(sp)
     d5c:	050e8e93          	addi	t4,t4,80 # 5050 <knight_steps>
  const unsigned count = type == CHESS_KING ? 10u : 8u;
     d60:	4921                	li	s2,8
  bool past_last = last_rank == rank && last_file == file;
     d62:	40d582b3          	sub	t0,a1,a3
     d66:	40e607b3          	sub	a5,a2,a4
     d6a:	0017b793          	seqz	a5,a5
     d6e:	0012b293          	seqz	t0,t0
     d72:	00f2f2b3          	and	t0,t0,a5
  if (rank != home_rank || file != 4)
     d76:	ffc60793          	addi	a5,a2,-4
     d7a:	00f03a33          	snez	s4,a5
  for (unsigned i = 0; i < count; ++i) {
     d7e:	4f81                	li	t6,0
    const int to_rank = rank + steps[i].rank;
     d80:	000e8783          	lb	a5,0(t4)
    const int to_file = file + steps[i].file;
     d84:	001e8803          	lb	a6,1(t4)
    const int to_rank = rank + steps[i].rank;
     d88:	97ae                	add	a5,a5,a1
    const int to_file = file + steps[i].file;
     d8a:	9832                	add	a6,a6,a2
    if (!past_last) {
     d8c:	12028463          	beqz	t0,eb4 <get_new_move+0x1cc>
  return (unsigned)rank < 8u && (unsigned)file < 8u;
     d90:	0107e8b3          	or	a7,a5,a6
    if (!on_board(to_rank, to_file))
     d94:	431d                	li	t1,7
     d96:	13136963          	bltu	t1,a7,ec8 <get_new_move+0x1e0>
               : castle_path_clear(cb, rank, file, color, to_file > file);
     d9a:	1df36f63          	bltu	t1,t6,f78 <get_new_move+0x290>
     d9e:	00279893          	slli	a7,a5,0x2
  unsigned byte_index = rank * 4u + file / 2u;
     da2:	00185313          	srli	t1,a6,0x1
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
     da6:	98aa                	add	a7,a7,a0
     da8:	989a                	add	a7,a7,t1
     daa:	0008c883          	lbu	a7,0(a7)
  unsigned shift = (file & 1u) * 4u;
     dae:	00187313          	andi	t1,a6,1
     db2:	030a                	slli	t1,t1,0x2
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
     db4:	4068d8b3          	sra	a7,a7,t1
  return target == CHESS_EMPTY || can_capture(target, color);
     db8:	00f8f313          	andi	t1,a7,15
     dbc:	00030b63          	beqz	t1,dd2 <get_new_move+0xea>
  return target != CHESS_EMPTY && (target & CHESS_BLACK) != color &&
     dc0:	0088f313          	andi	t1,a7,8
     dc4:	106e0263          	beq	t3,t1,ec8 <get_new_move+0x1e0>
     dc8:	0078f893          	andi	a7,a7,7
     dcc:	4319                	li	t1,6
     dce:	0e688d63          	beq	a7,t1,ec8 <get_new_move+0x1e0>
      return destination(to_rank, to_file, CHESS_EMPTY);
     dd2:	5472                	lw	s0,60(sp)
     dd4:	54e2                	lw	s1,56(sp)
     dd6:	5952                	lw	s2,52(sp)
     dd8:	5a32                	lw	s4,44(sp)
  return (struct chess_move){(int8_t)rank, (int8_t)file, promotion};
     dda:	86be                	mv	a3,a5
     ddc:	8742                	mv	a4,a6
      return destination(to_rank, to_file, CHESS_EMPTY);
     dde:	4881                	li	a7,0
}
     de0:	0ff77713          	zext.b	a4,a4
     de4:	0722                	slli	a4,a4,0x8
     de6:	0ff6f513          	zext.b	a0,a3
     dea:	8d59                	or	a0,a0,a4
     dec:	08c2                	slli	a7,a7,0x10
     dee:	01156533          	or	a0,a0,a7
     df2:	6121                	addi	sp,sp,64
     df4:	8082                	ret
      return destination(to_rank, to_file, CHESS_EMPTY);
     df6:	56fd                	li	a3,-1
     df8:	8736                	mv	a4,a3
}
     dfa:	0ff77713          	zext.b	a4,a4
     dfe:	0722                	slli	a4,a4,0x8
     e00:	0ff6f513          	zext.b	a0,a3
      return destination(to_rank, to_file, CHESS_EMPTY);
     e04:	4881                	li	a7,0
}
     e06:	8d59                	or	a0,a0,a4
     e08:	08c2                	slli	a7,a7,0x10
     e0a:	01156533          	or	a0,a0,a7
     e0e:	8082                	ret
  if (piece == CHESS_EMPTY || (piece & CHESS_BLACK) != color)
     e10:	56fd                	li	a3,-1
     e12:	8736                	mv	a4,a3
}
     e14:	0ff77713          	zext.b	a4,a4
     e18:	0722                	slli	a4,a4,0x8
     e1a:	0ff6f513          	zext.b	a0,a3
     e1e:	8d59                	or	a0,a0,a4
     e20:	08c2                	slli	a7,a7,0x10
     e22:	01156533          	or	a0,a0,a7
     e26:	8082                	ret
     e28:	de22                	sw	s0,60(sp)
     e2a:	dc26                	sw	s1,56(sp)
     e2c:	da4a                	sw	s2,52(sp)
     e2e:	d84e                	sw	s3,48(sp)
     e30:	d652                	sw	s4,44(sp)
     e32:	d456                	sw	s5,40(sp)
     e34:	d25a                	sw	s6,36(sp)
  const int forward = black ? -1 : 1;
     e36:	340e1163          	bnez	t3,1178 <get_new_move+0x490>
  const int en_passant_rank = black ? 3 : 4;
     e3a:	4411                	li	s0,4
  const int forward = black ? -1 : 1;
     e3c:	8ac2                	mv	s5,a6
  const int promotion_rank = black ? 0 : 7;
     e3e:	8a76                	mv	s4,t4
  const int forward = black ? -1 : 1;
     e40:	8942                	mv	s2,a6
  const int en_passant_rank = black ? 3 : 4;
     e42:	8b22                	mv	s6,s0
  bool past_last = last_rank == rank && last_file == file;
     e44:	40d58eb3          	sub	t4,a1,a3
     e48:	40e60833          	sub	a6,a2,a4
     e4c:	6f15                	lui	t5,0x5
     e4e:	001ebe93          	seqz	t4,t4
     e52:	00183813          	seqz	a6,a6
     e56:	010efeb3          	and	t4,t4,a6
  for (unsigned i = 0; i < sizeof steps / sizeof steps[0]; ++i) {
     e5a:	18cf0313          	addi	t1,t5,396 # 518c <steps.1>
    const struct offset step = steps[i];
     e5e:	00030803          	lb	a6,0(t1)
     e62:	00130883          	lb	a7,1(t1)
     e66:	89c2                	mv	s3,a6
    const int to_rank = rank + forward * step.rank;
     e68:	03280833          	mul	a6,a6,s2
    const int to_file = file + step.file;
     e6c:	00c88f33          	add	t5,a7,a2
    const int to_rank = rank + forward * step.rank;
     e70:	982e                	add	a6,a6,a1
    if (!past_last) {
     e72:	080e9163          	bnez	t4,ef4 <get_new_move+0x20c>
      if (to_rank == last_rank && to_file == last_file) {
     e76:	410688b3          	sub	a7,a3,a6
     e7a:	41e70eb3          	sub	t4,a4,t5
     e7e:	0018b893          	seqz	a7,a7
     e82:	001ebe93          	seqz	t4,t4
     e86:	01d8feb3          	and	t4,a7,t4
     e8a:	000e8463          	beqz	t4,e92 <get_new_move+0x1aa>
        if (to_rank == promotion_rank) {
     e8e:	2f480f63          	beq	a6,s4,118c <get_new_move+0x4a4>
  for (unsigned i = 0; i < sizeof steps / sizeof steps[0]; ++i) {
     e92:	6815                	lui	a6,0x5
     e94:	0309                	addi	t1,t1,2
     e96:	19480813          	addi	a6,a6,404 # 5194 <back_rank.0>
     e9a:	fd0312e3          	bne	t1,a6,e5e <get_new_move+0x176>
     e9e:	56fd                	li	a3,-1
     ea0:	8736                	mv	a4,a3
     ea2:	4881                	li	a7,0
     ea4:	5472                	lw	s0,60(sp)
     ea6:	54e2                	lw	s1,56(sp)
     ea8:	5952                	lw	s2,52(sp)
     eaa:	59c2                	lw	s3,48(sp)
     eac:	5a32                	lw	s4,44(sp)
     eae:	5aa2                	lw	s5,40(sp)
     eb0:	5b12                	lw	s6,36(sp)
     eb2:	b73d                	j	de0 <get_new_move+0xf8>
      past_last = to_rank == last_rank && to_file == last_file;
     eb4:	40f687b3          	sub	a5,a3,a5
     eb8:	41070833          	sub	a6,a4,a6
     ebc:	0017b793          	seqz	a5,a5
     ec0:	00183813          	seqz	a6,a6
     ec4:	0107f2b3          	and	t0,a5,a6
  for (unsigned i = 0; i < count; ++i) {
     ec8:	0f85                	addi	t6,t6,1
     eca:	0e89                	addi	t4,t4,2
     ecc:	eb2f9ae3          	bne	t6,s2,d80 <get_new_move+0x98>
     ed0:	5472                	lw	s0,60(sp)
     ed2:	54e2                	lw	s1,56(sp)
     ed4:	5952                	lw	s2,52(sp)
     ed6:	5a32                	lw	s4,44(sp)
      return destination(to_rank, to_file, CHESS_EMPTY);
     ed8:	56fd                	li	a3,-1
     eda:	8736                	mv	a4,a3
}
     edc:	0ff77713          	zext.b	a4,a4
      return destination(to_rank, to_file, CHESS_EMPTY);
     ee0:	4881                	li	a7,0
}
     ee2:	0722                	slli	a4,a4,0x8
     ee4:	0ff6f513          	zext.b	a0,a3
     ee8:	8d59                	or	a0,a0,a4
     eea:	08c2                	slli	a7,a7,0x10
     eec:	01156533          	or	a0,a0,a7
     ef0:	6121                	addi	sp,sp,64
     ef2:	8082                	ret
  return (unsigned)rank < 8u && (unsigned)file < 8u;
     ef4:	01e86433          	or	s0,a6,t5
    if (!on_board(to_rank, to_file))
     ef8:	449d                	li	s1,7
     efa:	f884ece3          	bltu	s1,s0,e92 <get_new_move+0x1aa>
     efe:	00281413          	slli	s0,a6,0x2
     f02:	008504b3          	add	s1,a0,s0
  unsigned byte_index = rank * 4u + file / 2u;
     f06:	001f5413          	srli	s0,t5,0x1
     f0a:	d05e                	sw	s7,32(sp)
     f0c:	ce62                	sw	s8,28(sp)
     f0e:	8ba2                	mv	s7,s0
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
     f10:	9426                	add	s0,s0,s1
     f12:	00044483          	lbu	s1,0(s0)
  unsigned shift = (file & 1u) * 4u;
     f16:	001f7413          	andi	s0,t5,1
     f1a:	040a                	slli	s0,s0,0x2
     f1c:	8c22                	mv	s8,s0
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
     f1e:	4084d433          	sra	s0,s1,s0
     f22:	84a2                	mv	s1,s0
     f24:	883d                	andi	s0,s0,15
    if (step.file == 0) {
     f26:	20089263          	bnez	a7,112a <get_new_move+0x442>
      if (target != CHESS_EMPTY)
     f2a:	20041963          	bnez	s0,113c <get_new_move+0x454>
      if (step.rank == 2 && (rank != home_rank ||
     f2e:	4489                	li	s1,2
     f30:	02999063          	bne	s3,s1,f50 <get_new_move+0x268>
     f34:	21559463          	bne	a1,s5,113c <get_new_move+0x454>
  unsigned byte_index = rank * 4u + file / 2u;
     f38:	01258433          	add	s0,a1,s2
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
     f3c:	040a                	slli	s0,s0,0x2
     f3e:	942a                	add	s0,s0,a0
     f40:	941e                	add	s0,s0,t2
     f42:	00044403          	lbu	s0,0(s0)
     f46:	41f45433          	sra	s0,s0,t6
     f4a:	883d                	andi	s0,s0,15
     f4c:	1e041863          	bnez	s0,113c <get_new_move+0x454>
    const uint8_t promotion =
     f50:	414808b3          	sub	a7,a6,s4
     f54:	0018b893          	seqz	a7,a7
     f58:	411008b3          	neg	a7,a7
     f5c:	0058f893          	andi	a7,a7,5
    return destination(to_rank, to_file, promotion);
     f60:	5472                	lw	s0,60(sp)
     f62:	54e2                	lw	s1,56(sp)
     f64:	5952                	lw	s2,52(sp)
     f66:	59c2                	lw	s3,48(sp)
     f68:	5a32                	lw	s4,44(sp)
     f6a:	5aa2                	lw	s5,40(sp)
     f6c:	5b12                	lw	s6,36(sp)
     f6e:	5b82                	lw	s7,32(sp)
     f70:	4c72                	lw	s8,28(sp)
  return (struct chess_move){(int8_t)rank, (int8_t)file, promotion};
     f72:	86c2                	mv	a3,a6
     f74:	877a                	mv	a4,t5
    return destination(to_rank, to_file, promotion);
     f76:	b5ad                	j	de0 <get_new_move+0xf8>
  const int home_rank = black ? 7 : 0;
     f78:	1c0e1f63          	bnez	t3,1156 <get_new_move+0x46e>
  if (rank != home_rank || file != 4)
     f7c:	00b038b3          	snez	a7,a1
     f80:	011a68b3          	or	a7,s4,a7
     f84:	1c089763          	bnez	a7,1152 <get_new_move+0x46a>
                                  : (black ? CHESS_CASTLE_BLACK_QUEENSIDE
     f88:	4891                	li	a7,4
     f8a:	2508dc63          	bge	a7,a6,11e2 <get_new_move+0x4fa>
  const int rook_file = kingside ? 7 : 0;
     f8e:	441d                	li	s0,7
  const unsigned right = kingside ? (black ? CHESS_CASTLE_BLACK_KINGSIDE
     f90:	4885                	li	a7,1
  const int home_rank = black ? 7 : 0;
     f92:	4301                	li	t1,0
  const int rook_file = kingside ? 7 : 0;
     f94:	84a2                	mv	s1,s0
  if ((cb->flags & right) == 0u ||
     f96:	011f78b3          	and	a7,t5,a7
     f9a:	f20887e3          	beqz	a7,ec8 <get_new_move+0x1e0>
  unsigned byte_index = rank * 4u + file / 2u;
     f9e:	030a                	slli	t1,t1,0x2
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
     fa0:	00650433          	add	s0,a0,t1
  unsigned byte_index = rank * 4u + file / 2u;
     fa4:	0014d893          	srli	a7,s1,0x1
     fa8:	d84e                	sw	s3,48(sp)
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
     faa:	98a2                	add	a7,a7,s0
     fac:	0008c303          	lbu	t1,0(a7)
  unsigned shift = (file & 1u) * 4u;
     fb0:	0014f893          	andi	a7,s1,1
     fb4:	088a                	slli	a7,a7,0x2
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
     fb6:	41135333          	sra	t1,t1,a7
      piece_at(cb, home_rank, rook_file) != (CHESS_ROOK | color))
     fba:	01c038b3          	snez	a7,t3
     fbe:	088e                	slli	a7,a7,0x3
     fc0:	00f37313          	andi	t1,t1,15
     fc4:	0891                	addi	a7,a7,4
     fc6:	89a2                	mv	s3,s0
  if ((cb->flags & right) == 0u ||
     fc8:	1d131063          	bne	t1,a7,1188 <get_new_move+0x4a0>
  const int step = kingside ? 1 : -1;
     fcc:	4891                	li	a7,4
     fce:	430d                	li	t1,3
     fd0:	547d                	li	s0,-1
     fd2:	0108d463          	bge	a7,a6,fda <get_new_move+0x2f2>
     fd6:	4315                	li	t1,5
     fd8:	4405                	li	s0,1
  unsigned byte_index = rank * 4u + file / 2u;
     fda:	00135893          	srli	a7,t1,0x1
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
     fde:	98ce                	add	a7,a7,s3
     fe0:	0008c883          	lbu	a7,0(a7)
  unsigned shift = (file & 1u) * 4u;
     fe4:	00137393          	andi	t2,t1,1
     fe8:	038a                	slli	t2,t2,0x2
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
     fea:	4078d8b3          	sra	a7,a7,t2
    if (piece_at(cb, home_rank, f) != CHESS_EMPTY)
     fee:	00f8f893          	andi	a7,a7,15
  for (int f = file + step; f != rook_file; f += step) {
     ff2:	9322                	add	t1,t1,s0
    if (piece_at(cb, home_rank, f) != CHESS_EMPTY)
     ff4:	18089a63          	bnez	a7,1188 <get_new_move+0x4a0>
  for (int f = file + step; f != rook_file; f += step) {
     ff8:	fe6491e3          	bne	s1,t1,fda <get_new_move+0x2f2>
     ffc:	59c2                	lw	s3,48(sp)
     ffe:	bbd1                	j	dd2 <get_new_move+0xea>
  const int stride = type == CHESS_QUEEN ? 1 : 2;
    1000:	ffb80e93          	addi	t4,a6,-5
  if (last_rank != rank || last_file != file) {
    1004:	40d587b3          	sub	a5,a1,a3
    1008:	40e60333          	sub	t1,a2,a4
  const int stride = type == CHESS_QUEEN ? 1 : 2;
    100c:	01d03eb3          	snez	t4,t4
  int ray = type == CHESS_BISHOP ? 1 : 0;
    1010:	1875                	addi	a6,a6,-3
  if (last_rank != rank || last_file != file) {
    1012:	0067e7b3          	or	a5,a5,t1
  const int stride = type == CHESS_QUEEN ? 1 : 2;
    1016:	0e85                	addi	t4,t4,1
  int ray = type == CHESS_BISHOP ? 1 : 0;
    1018:	00183893          	seqz	a7,a6
  if (last_rank != rank || last_file != file) {
    101c:	12078363          	beqz	a5,1142 <get_new_move+0x45a>
    const int dr = last_rank - rank;
    1020:	40b68833          	sub	a6,a3,a1
    const int df = last_file - file;
    1024:	40c70f33          	sub	t5,a4,a2
    if (dr != 0 && df != 0 && dr != df && dr != -df)
    1028:	01003fb3          	snez	t6,a6
    102c:	01e032b3          	snez	t0,t5
    1030:	41e807b3          	sub	a5,a6,t5
    1034:	005fffb3          	and	t6,t6,t0
    1038:	00f037b3          	snez	a5,a5
    103c:	01f7f7b3          	and	a5,a5,t6
    1040:	1a079563          	bnez	a5,11ea <get_new_move+0x502>
    const int ray_rank = (dr > 0) - (dr < 0);
    1044:	6295                	lui	t0,0x5
    1046:	01002333          	sgtz	t1,a6
    const int ray_file = (df > 0) - (df < 0);
    104a:	01e023b3          	sgtz	t2,t5
    104e:	06028293          	addi	t0,t0,96 # 5060 <ray_directions>
    1052:	01ff5f13          	srli	t5,t5,0x1f
    1056:	00189793          	slli	a5,a7,0x1
    const int ray_rank = (dr > 0) - (dr < 0);
    105a:	01f85813          	srli	a6,a6,0x1f
    const int ray_file = (df > 0) - (df < 0);
    105e:	41e383b3          	sub	t2,t2,t5
    const int ray_rank = (dr > 0) - (dr < 0);
    1062:	41030333          	sub	t1,t1,a6
    for (; ray < 8; ray += stride) {
    1066:	9796                	add	a5,a5,t0
    1068:	001e9f13          	slli	t5,t4,0x1
    106c:	4f9d                	li	t6,7
    106e:	a029                	j	1078 <get_new_move+0x390>
    1070:	98f6                	add	a7,a7,t4
    1072:	97fa                	add	a5,a5,t5
    1074:	e71fc2e3          	blt	t6,a7,ed8 <get_new_move+0x1f0>
      if (ray_directions[ray].rank == ray_rank &&
    1078:	00078803          	lb	a6,0(a5)
    107c:	ff031ae3          	bne	t1,a6,1070 <get_new_move+0x388>
          ray_directions[ray].file == ray_file)
    1080:	00178803          	lb	a6,1(a5)
      if (ray_directions[ray].rank == ray_rank &&
    1084:	ff0396e3          	bne	t2,a6,1070 <get_new_move+0x388>
    1088:	00269793          	slli	a5,a3,0x2
  unsigned byte_index = rank * 4u + file / 2u;
    108c:	00175813          	srli	a6,a4,0x1
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    1090:	97aa                	add	a5,a5,a0
    1092:	97c2                	add	a5,a5,a6
    1094:	0007c783          	lbu	a5,0(a5)
  unsigned shift = (file & 1u) * 4u;
    1098:	00177813          	andi	a6,a4,1
    109c:	080a                	slli	a6,a6,0x2
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    109e:	4107d7b3          	sra	a5,a5,a6
    if (piece_at(cb, last_rank, last_file) == CHESS_EMPTY) {
    10a2:	8bbd                	andi	a5,a5,15
    10a4:	c799                	beqz	a5,10b2 <get_new_move+0x3ca>
      ray += stride; /* A capture ended this ray. */
    10a6:	98f6                	add	a7,a7,t4
  for (; ray < 8; ray += stride) {
    10a8:	479d                	li	a5,7
    10aa:	e317c7e3          	blt	a5,a7,ed8 <get_new_move+0x1f0>
    10ae:	8732                	mv	a4,a2
    10b0:	86ae                	mv	a3,a1
    10b2:	00189313          	slli	t1,a7,0x1
    10b6:	9316                	add	t1,t1,t0
    if (on_board(to_rank, to_file) &&
    10b8:	4f9d                	li	t6,7
    const int to_rank = base_rank + ray_directions[ray].rank;
    10ba:	00030783          	lb	a5,0(t1)
    const int to_file = base_file + ray_directions[ray].file;
    10be:	00130803          	lb	a6,1(t1)
  for (; ray < 8; ray += stride) {
    10c2:	98f6                	add	a7,a7,t4
    const int to_rank = base_rank + ray_directions[ray].rank;
    10c4:	96be                	add	a3,a3,a5
    const int to_file = base_file + ray_directions[ray].file;
    10c6:	9742                	add	a4,a4,a6
    10c8:	00269793          	slli	a5,a3,0x2
  unsigned byte_index = rank * 4u + file / 2u;
    10cc:	00175813          	srli	a6,a4,0x1
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    10d0:	97aa                	add	a5,a5,a0
    10d2:	97c2                	add	a5,a5,a6
  return (unsigned)rank < 8u && (unsigned)file < 8u;
    10d4:	00e6e2b3          	or	t0,a3,a4
  unsigned shift = (file & 1u) * 4u;
    10d8:	00177813          	andi	a6,a4,1
    10dc:	080a                	slli	a6,a6,0x2
    if (on_board(to_rank, to_file) &&
    10de:	025fe463          	bltu	t6,t0,1106 <get_new_move+0x41e>
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    10e2:	0007c783          	lbu	a5,0(a5)
    10e6:	4107d7b3          	sra	a5,a5,a6
  return target == CHESS_EMPTY || can_capture(target, color);
    10ea:	00f7f813          	andi	a6,a5,15
  return target != CHESS_EMPTY && (target & CHESS_BLACK) != color &&
    10ee:	0087f293          	andi	t0,a5,8
  return target == CHESS_EMPTY || can_capture(target, color);
    10f2:	00080863          	beqz	a6,1102 <get_new_move+0x41a>
  return target != CHESS_EMPTY && (target & CHESS_BLACK) != color &&
    10f6:	8b9d                	andi	a5,a5,7
    10f8:	4819                	li	a6,6
    10fa:	005e0663          	beq	t3,t0,1106 <get_new_move+0x41e>
    10fe:	01078463          	beq	a5,a6,1106 <get_new_move+0x41e>
      return destination(to_rank, to_file, CHESS_EMPTY);
    1102:	4881                	li	a7,0
    1104:	b9f1                	j	de0 <get_new_move+0xf8>
  for (; ray < 8; ray += stride) {
    1106:	937a                	add	t1,t1,t5
    1108:	dd1fc8e3          	blt	t6,a7,ed8 <get_new_move+0x1f0>
    110c:	8732                	mv	a4,a2
    110e:	86ae                	mv	a3,a1
    1110:	b76d                	j	10ba <get_new_move+0x3d2>
  switch (type) {
    1112:	4799                	li	a5,6
    1114:	dcf812e3          	bne	a6,a5,ed8 <get_new_move+0x1f0>
  const struct offset *steps = type == CHESS_KING ? king : knight_steps;
    1118:	6e95                	lui	t4,0x5
    111a:	da4a                	sw	s2,52(sp)
    111c:	de22                	sw	s0,60(sp)
    111e:	dc26                	sw	s1,56(sp)
    1120:	d652                	sw	s4,44(sp)
    1122:	070e8e93          	addi	t4,t4,112 # 5070 <king.2>
  const unsigned count = type == CHESS_KING ? 10u : 8u;
    1126:	4929                	li	s2,10
    1128:	b92d                	j	d62 <get_new_move+0x7a>
  return target != CHESS_EMPTY && (target & CHESS_BLACK) != color &&
    112a:	c059                	beqz	s0,11b0 <get_new_move+0x4c8>
    112c:	8426                	mv	s0,s1
    112e:	88a1                	andi	s1,s1,8
    1130:	009e0663          	beq	t3,s1,113c <get_new_move+0x454>
    1134:	881d                	andi	s0,s0,7
    1136:	4499                	li	s1,6
    1138:	e0941ce3          	bne	s0,s1,f50 <get_new_move+0x268>
    113c:	5b82                	lw	s7,32(sp)
    113e:	4c72                	lw	s8,28(sp)
    1140:	bb89                	j	e92 <get_new_move+0x1aa>
    1142:	6295                	lui	t0,0x5
    1144:	06028293          	addi	t0,t0,96 # 5060 <ray_directions>
  int base_file = file;
    1148:	8732                	mv	a4,a2
  int base_rank = rank;
    114a:	86ae                	mv	a3,a1
    114c:	001e9f13          	slli	t5,t4,0x1
    1150:	b78d                	j	10b2 <get_new_move+0x3ca>
  if (rank != home_rank || file != 4)
    1152:	82c6                	mv	t0,a7
    1154:	bb95                	j	ec8 <get_new_move+0x1e0>
    1156:	ff958893          	addi	a7,a1,-7
    115a:	011038b3          	snez	a7,a7
    115e:	011a68b3          	or	a7,s4,a7
    1162:	fe0898e3          	bnez	a7,1152 <get_new_move+0x46a>
  const int home_rank = black ? 7 : 0;
    1166:	431d                	li	t1,7
                                  : (black ? CHESS_CASTLE_BLACK_QUEENSIDE
    1168:	4891                	li	a7,4
  const int rook_file = kingside ? 7 : 0;
    116a:	849a                	mv	s1,t1
                                  : (black ? CHESS_CASTLE_BLACK_QUEENSIDE
    116c:	e308c5e3          	blt	a7,a6,f96 <get_new_move+0x2ae>
  const unsigned right = kingside ? (black ? CHESS_CASTLE_BLACK_KINGSIDE
    1170:	48a1                	li	a7,8
  const int home_rank = black ? 7 : 0;
    1172:	431d                	li	t1,7
  const int rook_file = kingside ? 7 : 0;
    1174:	4481                	li	s1,0
    1176:	b505                	j	f96 <get_new_move+0x2ae>
  const int forward = black ? -1 : 1;
    1178:	4419                	li	s0,6
    117a:	8aa2                	mv	s5,s0
    117c:	547d                	li	s0,-1
    117e:	8922                	mv	s2,s0
  const int en_passant_rank = black ? 3 : 4;
    1180:	440d                	li	s0,3
  const int promotion_rank = black ? 0 : 7;
    1182:	4a01                	li	s4,0
  const int en_passant_rank = black ? 3 : 4;
    1184:	8b22                	mv	s6,s0
    1186:	b97d                	j	e44 <get_new_move+0x15c>
    1188:	59c2                	lw	s3,48(sp)
    118a:	bb3d                	j	ec8 <get_new_move+0x1e0>
            if (promotions[p - 1u] == last_promotion)
    118c:	4815                	li	a6,5
    118e:	07078363          	beq	a5,a6,11f4 <get_new_move+0x50c>
    1192:	4811                	li	a6,4
    1194:	05078e63          	beq	a5,a6,11f0 <get_new_move+0x508>
    1198:	480d                	li	a6,3
    119a:	cf079ce3          	bne	a5,a6,e92 <get_new_move+0x1aa>
              return destination(to_rank, to_file, promotions[p]);
    119e:	6715                	lui	a4,0x5
    11a0:	18870713          	addi	a4,a4,392 # 5188 <promotions.0>
    11a4:	97ba                	add	a5,a5,a4
    11a6:	0007c883          	lbu	a7,0(a5)
  return (struct chess_move){(int8_t)rank, (int8_t)file, promotion};
    11aa:	86d2                	mv	a3,s4
    11ac:	877a                	mv	a4,t5
    11ae:	b9dd                	j	ea4 <get_new_move+0x1bc>
          cb->ep == CHESS_EN_PASSANT_BASE + (unsigned)to_file &&
    11b0:	f96596e3          	bne	a1,s6,113c <get_new_move+0x454>
    11b4:	02154403          	lbu	s0,33(a0)
    11b8:	0f8f0493          	addi	s1,t5,248
          target == CHESS_EMPTY && rank == en_passant_rank &&
    11bc:	f89410e3          	bne	s0,s1,113c <get_new_move+0x454>
    11c0:	01728433          	add	s0,t0,s7
    11c4:	00044403          	lbu	s0,0(s0)
          piece_at(cb, rank, to_file) == (CHESS_PAWN | opponent);
    11c8:	01c034b3          	snez	s1,t3
    11cc:	409004b3          	neg	s1,s1
    11d0:	41845433          	sra	s0,s0,s8
    11d4:	98e1                	andi	s1,s1,-8
    11d6:	883d                	andi	s0,s0,15
    11d8:	04a5                	addi	s1,s1,9
          cb->ep == CHESS_EN_PASSANT_BASE + (unsigned)to_file &&
    11da:	f69411e3          	bne	s0,s1,113c <get_new_move+0x454>
    const uint8_t promotion =
    11de:	4881                	li	a7,0
    11e0:	b341                	j	f60 <get_new_move+0x278>
  const unsigned right = kingside ? (black ? CHESS_CASTLE_BLACK_KINGSIDE
    11e2:	4889                	li	a7,2
  const int home_rank = black ? 7 : 0;
    11e4:	4301                	li	t1,0
  const int rook_file = kingside ? 7 : 0;
    11e6:	4481                	li	s1,0
    11e8:	b37d                	j	f96 <get_new_move+0x2ae>
    if (dr != 0 && df != 0 && dr != df && dr != -df)
    11ea:	ce6817e3          	bne	a6,t1,ed8 <get_new_move+0x1f0>
    11ee:	bd99                	j	1044 <get_new_move+0x35c>
               ++p) {
    11f0:	4789                	li	a5,2
    11f2:	b775                	j	119e <get_new_move+0x4b6>
          for (unsigned p = 1; p < sizeof promotions / sizeof promotions[0];
    11f4:	4785                	li	a5,1
    11f6:	b765                	j	119e <get_new_move+0x4b6>

000011f8 <chessboard_in_check>:

bool chessboard_in_check(const struct chessboard *cb, unsigned color) {
  const unsigned king = CHESS_KING | color;
    11f8:	0065e893          	ori	a7,a1,6
  for (int rank = 0; rank < 8; ++rank) {
    11fc:	4e01                	li	t3,0
    for (int file = 0; file < 8; ++file) {
    11fe:	4321                	li	t1,8
    1200:	002e1813          	slli	a6,t3,0x2
    1204:	982a                	add	a6,a6,a0
    1206:	4601                	li	a2,0
  unsigned byte_index = rank * 4u + file / 2u;
    1208:	00165793          	srli	a5,a2,0x1
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    120c:	97c2                	add	a5,a5,a6
    120e:	0007c783          	lbu	a5,0(a5)
  unsigned shift = (file & 1u) * 4u;
    1212:	00167713          	andi	a4,a2,1
    1216:	070a                	slli	a4,a4,0x2
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    1218:	40e7d7b3          	sra	a5,a5,a4
      if (piece_at(cb, rank, file) == king)
    121c:	8bbd                	andi	a5,a5,15
    121e:	01178a63          	beq	a5,a7,1232 <chessboard_in_check+0x3a>
    for (int file = 0; file < 8; ++file) {
    1222:	0605                	addi	a2,a2,1
    1224:	fe6612e3          	bne	a2,t1,1208 <chessboard_in_check+0x10>
  for (int rank = 0; rank < 8; ++rank) {
    1228:	0e05                	addi	t3,t3,1
    122a:	fcce1be3          	bne	t3,a2,1200 <chessboard_in_check+0x8>
        return square_attacked(cb, rank, file, color ^ CHESS_BLACK);
    }
  }
  return true; /* A board without the moving side's king is invalid. */
}
    122e:	4505                	li	a0,1
    1230:	8082                	ret
        return square_attacked(cb, rank, file, color ^ CHESS_BLACK);
    1232:	0085c693          	xori	a3,a1,8
    1236:	85f2                	mv	a1,t3
    1238:	ba85                	j	ba8 <square_attacked>

0000123a <chessboard_try_generated_move>:
  chessboard_set_piece(cb, (unsigned)rank, (unsigned)file, piece);
}

bool chessboard_try_generated_move(const struct chessboard *cb, int from_rank,
                                   int from_file, struct chess_move move,
                                   struct chessboard *next) {
    123a:	7175                	addi	sp,sp,-144
    123c:	c706                	sw	ra,140(sp)
    123e:	d636                	sw	a3,44(sp)
  return (unsigned)rank < 8u && (unsigned)file < 8u;
    1240:	00c5e7b3          	or	a5,a1,a2
  if (!on_board(from_rank, from_file) || !on_board(move.rank, move.file))
    1244:	4e9d                	li	t4,7
    1246:	00feec63          	bltu	t4,a5,125e <chessboard_try_generated_move+0x24>
    124a:	02c10f83          	lb	t6,44(sp)
    124e:	02d10f03          	lb	t5,45(sp)
  return (unsigned)rank < 8u && (unsigned)file < 8u;
    1252:	01efe7b3          	or	a5,t6,t5
  if (!on_board(from_rank, from_file) || !on_board(move.rank, move.file))
    1256:	0ff7f793          	zext.b	a5,a5
    125a:	00fef763          	bgeu	t4,a5,1268 <chessboard_try_generated_move+0x2e>

  child.flags ^= CHESS_BLACK_TO_MOVE;
  if (next != NULL)
    *next = child;
  return true;
}
    125e:	40ba                	lw	ra,140(sp)
    return false;
    1260:	4701                	li	a4,0
}
    1262:	853a                	mv	a0,a4
    1264:	6149                	addi	sp,sp,144
    1266:	8082                	ret
    1268:	dcd2                	sw	s4,120(sp)
  unsigned byte_index = rank * 4u + file / 2u;
    126a:	00259793          	slli	a5,a1,0x2
    126e:	8a3a                	mv	s4,a4
    1270:	00165713          	srli	a4,a2,0x1
    1274:	973e                	add	a4,a4,a5
    1276:	c522                	sw	s0,136(sp)
    1278:	c326                	sw	s1,132(sp)
    127a:	c14a                	sw	s2,128(sp)
    127c:	dece                	sw	s3,124(sp)
    127e:	dad6                	sw	s5,116(sp)
    1280:	d8da                	sw	s6,112(sp)
    1282:	d6de                	sw	s7,108(sp)
    1284:	d4e2                	sw	s8,104(sp)
    1286:	d2e6                	sw	s9,100(sp)
    1288:	8e32                	mv	t3,a2
    128a:	842e                	mv	s0,a1
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    128c:	00e50633          	add	a2,a0,a4
  unsigned byte_index = rank * 4u + file / 2u;
    1290:	001f5593          	srli	a1,t5,0x1
    1294:	8c3e                	mv	s8,a5
    1296:	002f9793          	slli	a5,t6,0x2
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    129a:	00064303          	lbu	t1,0(a2)
    129e:	d23a                	sw	a4,36(sp)
  unsigned byte_index = rank * 4u + file / 2u;
    12a0:	00b78733          	add	a4,a5,a1
      (cb->flags & CHESS_BLACK_TO_MOVE) != 0u ? CHESS_BLACK : CHESS_WHITE;
    12a4:	02054783          	lbu	a5,32(a0)
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    12a8:	00e50633          	add	a2,a0,a4
  unsigned shift = (file & 1u) * 4u;
    12ac:	001e7893          	andi	a7,t3,1
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    12b0:	00064383          	lbu	t2,0(a2)
  unsigned shift = (file & 1u) * 4u;
    12b4:	088a                	slli	a7,a7,0x2
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    12b6:	411352b3          	sra	t0,t1,a7
  unsigned shift = (file & 1u) * 4u;
    12ba:	001f7813          	andi	a6,t5,1
    12be:	0017d613          	srli	a2,a5,0x1
    12c2:	080a                	slli	a6,a6,0x2
    12c4:	cc3e                	sw	a5,24(sp)
  struct chessboard child = *cb;
    12c6:	c62a                	sw	a0,12(sp)
  const unsigned color =
    12c8:	00867793          	andi	a5,a2,8
  unsigned byte_index = rank * 4u + file / 2u;
    12cc:	8cae                	mv	s9,a1
  struct chessboard child = *cb;
    12ce:	02200613          	li	a2,34
    12d2:	85aa                	mv	a1,a0
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    12d4:	00f2fb93          	andi	s7,t0,15
    12d8:	1868                	addi	a0,sp,60
    12da:	0072f293          	andi	t0,t0,7
    12de:	4103d9b3          	sra	s3,t2,a6
  unsigned byte_index = rank * 4u + file / 2u;
    12e2:	d47e                	sw	t6,40(sp)
    12e4:	8aba                	mv	s5,a4
  unsigned shift = (file & 1u) * 4u;
    12e6:	d072                	sw	t3,32(sp)
    12e8:	ce7a                	sw	t5,28(sp)
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    12ea:	ca46                	sw	a7,20(sp)
    12ec:	c81a                	sw	t1,16(sp)
  const unsigned color =
    12ee:	893e                	mv	s2,a5
    12f0:	c416                	sw	t0,8(sp)
    12f2:	c242                	sw	a6,4(sp)
  const unsigned opponent = color ^ CHESS_BLACK;
    12f4:	0087c493          	xori	s1,a5,8
    12f8:	02e14b03          	lbu	s6,46(sp)
  struct chessboard child = *cb;
    12fc:	63b020ef          	jal	4136 <memcpy>

static inline void chessboard_set_piece(struct chessboard *board, unsigned rank,
                                        unsigned file, uint8_t piece) {
  unsigned byte_index = rank * 4u + file / 2u;
  unsigned shift = (file & 1u) * 4u;
  unsigned mask = CHESS_PIECE_MASK << shift;
    1300:	48d2                	lw	a7,20(sp)
  unsigned shifted_piece = (piece & CHESS_PIECE_MASK) << shift;
  uint8_t *packed = &board->squares[byte_index];
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    1302:	5712                	lw	a4,36(sp)
    1304:	4342                	lw	t1,16(sp)
  unsigned mask = CHESS_PIECE_MASK << shift;
    1306:	43bd                	li	t2,15
    1308:	011398b3          	sll	a7,t2,a7
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    130c:	fff8c893          	not	a7,a7
  if (type == CHESS_KING) {
    1310:	42a2                	lw	t0,8(sp)
    1312:	970a                	add	a4,a4,sp
    1314:	01137633          	and	a2,t1,a7
    1318:	02c70e23          	sb	a2,60(a4)
  child.ep = 0;
    131c:	04010ea3          	sb	zero,93(sp)
  if (type == CHESS_KING) {
    1320:	4719                	li	a4,6
    1322:	4812                	lw	a6,4(sp)
    1324:	46b2                	lw	a3,12(sp)
    1326:	47e2                	lw	a5,24(sp)
    1328:	4f72                	lw	t5,28(sp)
    132a:	5e02                	lw	t3,32(sp)
    132c:	5fa2                	lw	t6,40(sp)
    132e:	4e9d                	li	t4,7
    1330:	10e28263          	beq	t0,a4,1434 <chessboard_try_generated_move+0x1fa>
  unsigned mask = CHESS_PIECE_MASK << shift;
    1334:	010393b3          	sll	t2,t2,a6
  } else if (type == CHESS_ROOK) {
    1338:	4711                	li	a4,4
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    133a:	fff3c393          	not	t2,t2
    133e:	06e28c63          	beq	t0,a4,13b6 <chessboard_try_generated_move+0x17c>
  } else if (type == CHESS_PAWN) {
    1342:	4705                	li	a4,1
    1344:	24e28463          	beq	t0,a4,158c <chessboard_try_generated_move+0x352>
  if ((captured & CHESS_TYPE_MASK) == CHESS_ROOK)
    1348:	0079f713          	andi	a4,s3,7
    134c:	4691                	li	a3,4
    134e:	26d70d63          	beq	a4,a3,15c8 <chessboard_try_generated_move+0x38e>
    1352:	109c                	addi	a5,sp,96
    1354:	97d6                	add	a5,a5,s5
  const uint8_t placed =
    1356:	120b0563          	beqz	s6,1480 <chessboard_try_generated_move+0x246>
    135a:	fdc7c683          	lbu	a3,-36(a5)
    135e:	012b6733          	or	a4,s6,s2
  unsigned shifted_piece = (piece & CHESS_PIECE_MASK) << shift;
    1362:	8b3d                	andi	a4,a4,15
    1364:	01071733          	sll	a4,a4,a6
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    1368:	00d3f3b3          	and	t2,t2,a3
    136c:	00776733          	or	a4,a4,t2
    1370:	fce78e23          	sb	a4,-36(a5)
          : chessboard_in_check(&child, color))
    1374:	85ca                	mv	a1,s2
    1376:	1868                	addi	a0,sp,60
    1378:	3541                	jal	11f8 <chessboard_in_check>
  if (type == CHESS_KING
    137a:	e965                	bnez	a0,146a <chessboard_try_generated_move+0x230>
  child.flags ^= CHESS_BLACK_TO_MOVE;
    137c:	05c14783          	lbu	a5,92(sp)
    1380:	0107c793          	xori	a5,a5,16
    1384:	04f10e23          	sb	a5,92(sp)
  if (next != NULL)
    1388:	000a0863          	beqz	s4,1398 <chessboard_try_generated_move+0x15e>
    *next = child;
    138c:	186c                	addi	a1,sp,60
    138e:	8552                	mv	a0,s4
    1390:	02200613          	li	a2,34
    1394:	5a3020ef          	jal	4136 <memcpy>
  return true;
    1398:	4705                	li	a4,1
    139a:	442a                	lw	s0,136(sp)
}
    139c:	40ba                	lw	ra,140(sp)
    139e:	449a                	lw	s1,132(sp)
    13a0:	490a                	lw	s2,128(sp)
    13a2:	59f6                	lw	s3,124(sp)
    13a4:	5a66                	lw	s4,120(sp)
    13a6:	5ad6                	lw	s5,116(sp)
    13a8:	5b46                	lw	s6,112(sp)
    13aa:	5bb6                	lw	s7,108(sp)
    13ac:	5c26                	lw	s8,104(sp)
    13ae:	5c96                	lw	s9,100(sp)
    13b0:	853a                	mv	a0,a4
    13b2:	6149                	addi	sp,sp,144
    13b4:	8082                	ret
  if (rank != (black ? 7 : 0))
    13b6:	0079f713          	andi	a4,s3,7
    13ba:	1a091163          	bnez	s2,155c <chessboard_try_generated_move+0x322>
    13be:	20041b63          	bnez	s0,15d4 <chessboard_try_generated_move+0x39a>
  if (file == 0)
    13c2:	200e0863          	beqz	t3,15d2 <chessboard_try_generated_move+0x398>
  if (file == 7)
    13c6:	25de0963          	beq	t3,t4,1618 <chessboard_try_generated_move+0x3de>
    child.flags &= (uint8_t)~rook_castling_right(from_rank, from_file, color);
    13ca:	04f10e23          	sb	a5,92(sp)
    child.flags &=
    13ce:	0ff7f793          	zext.b	a5,a5
  if ((captured & CHESS_TYPE_MASK) == CHESS_ROOK)
    13d2:	f85710e3          	bne	a4,t0,1352 <chessboard_try_generated_move+0x118>
  if (rank != (black ? 7 : 0))
    13d6:	471d                	li	a4,7
    13d8:	00ef9c63          	bne	t6,a4,13f0 <chessboard_try_generated_move+0x1b6>
  if (file == 0)
    13dc:	220f0363          	beqz	t5,1602 <chessboard_try_generated_move+0x3c8>
  if (file == 7)
    13e0:	ff9f0713          	addi	a4,t5,-7
    13e4:	00173713          	seqz	a4,a4
    13e8:	070a                	slli	a4,a4,0x2
        (uint8_t)~rook_castling_right(move.rank, move.file, opponent);
    13ea:	fff74713          	not	a4,a4
    child.flags &=
    13ee:	8ff9                	and	a5,a5,a4
  unsigned mask = CHESS_PIECE_MASK << shift;
    13f0:	473d                	li	a4,15
    13f2:	01071733          	sll	a4,a4,a6
    13f6:	04f10e23          	sb	a5,92(sp)
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    13fa:	fff74713          	not	a4,a4
  const uint8_t placed =
    13fe:	000b0663          	beqz	s6,140a <chessboard_try_generated_move+0x1d0>
    1402:	012b66b3          	or	a3,s6,s2
    1406:	00f6fb93          	andi	s7,a3,15
    140a:	015107b3          	add	a5,sp,s5
    140e:	03c7c603          	lbu	a2,60(a5)
  unsigned shifted_piece = (piece & CHESS_PIECE_MASK) << shift;
    1412:	010b9833          	sll	a6,s7,a6
  if (type == CHESS_KING
    1416:	4699                	li	a3,6
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    1418:	8f71                	and	a4,a4,a2
    141a:	01076733          	or	a4,a4,a6
    141e:	02e78e23          	sb	a4,60(a5)
    1422:	f4d299e3          	bne	t0,a3,1374 <chessboard_try_generated_move+0x13a>
          ? square_attacked(&child, move.rank, move.file, opponent)
    1426:	86a6                	mv	a3,s1
    1428:	867a                	mv	a2,t5
    142a:	85fe                	mv	a1,t6
    142c:	1868                	addi	a0,sp,60
    142e:	f7aff0ef          	jal	ba8 <square_attacked>
    1432:	b7a1                	j	137a <chessboard_try_generated_move+0x140>
    const int file_change = move.file - from_file;
    1434:	41cf0733          	sub	a4,t5,t3
    if (file_change == 2 || file_change == -2) {
    1438:	00270613          	addi	a2,a4,2
    143c:	9a6d                	andi	a2,a2,-5
    143e:	ea69                	bnez	a2,1510 <chessboard_try_generated_move+0x2d6>
      const int rook_file = file_change > 0 ? 7 : 0;
    1440:	00172893          	slti	a7,a4,1
    1444:	411008b3          	neg	a7,a7
    1448:	ff98f893          	andi	a7,a7,-7
      if (square_attacked(cb, from_rank, from_file, opponent) ||
    144c:	8536                	mv	a0,a3
      const int rook_file = file_change > 0 ? 7 : 0;
    144e:	98f6                	add	a7,a7,t4
      if (square_attacked(cb, from_rank, from_file, opponent) ||
    1450:	86a6                	mv	a3,s1
    1452:	8672                	mv	a2,t3
    1454:	85a2                	mv	a1,s0
    1456:	ce3e                	sw	a5,28(sp)
    1458:	cc16                	sw	t0,24(sp)
    145a:	c47a                	sw	t5,8(sp)
    145c:	ca42                	sw	a6,20(sp)
    145e:	c87e                	sw	t6,16(sp)
    1460:	c272                	sw	t3,4(sp)
      const int rook_file = file_change > 0 ? 7 : 0;
    1462:	c646                	sw	a7,12(sp)
      if (square_attacked(cb, from_rank, from_file, opponent) ||
    1464:	f44ff0ef          	jal	ba8 <square_attacked>
    1468:	c51d                	beqz	a0,1496 <chessboard_try_generated_move+0x25c>
    146a:	442a                	lw	s0,136(sp)
    146c:	449a                	lw	s1,132(sp)
    146e:	490a                	lw	s2,128(sp)
    1470:	59f6                	lw	s3,124(sp)
    1472:	5a66                	lw	s4,120(sp)
    1474:	5ad6                	lw	s5,116(sp)
    1476:	5b46                	lw	s6,112(sp)
    1478:	5bb6                	lw	s7,108(sp)
    147a:	5c26                	lw	s8,104(sp)
    147c:	5c96                	lw	s9,100(sp)
    147e:	b3c5                	j	125e <chessboard_try_generated_move+0x24>
    1480:	fdc7c703          	lbu	a4,-36(a5)
  unsigned shifted_piece = (piece & CHESS_PIECE_MASK) << shift;
    1484:	010b9833          	sll	a6,s7,a6
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    1488:	00e3f733          	and	a4,t2,a4
    148c:	01076733          	or	a4,a4,a6
    1490:	fce78e23          	sb	a4,-36(a5)
  if (type == CHESS_KING
    1494:	b5c5                	j	1374 <chessboard_try_generated_move+0x13a>
      const int transit_file = (from_file + move.file) / 2;
    1496:	4f22                	lw	t5,8(sp)
    1498:	4e12                	lw	t3,4(sp)
          square_attacked(&child, from_rank, transit_file, opponent))
    149a:	85a2                	mv	a1,s0
    149c:	c22a                	sw	a0,4(sp)
      const int transit_file = (from_file + move.file) / 2;
    149e:	01cf0633          	add	a2,t5,t3
    14a2:	8605                	srai	a2,a2,0x1
          square_attacked(&child, from_rank, transit_file, opponent))
    14a4:	86a6                	mv	a3,s1
    14a6:	1868                	addi	a0,sp,60
      const int transit_file = (from_file + move.file) / 2;
    14a8:	d07a                	sw	t5,32(sp)
          square_attacked(&child, from_rank, transit_file, opponent))
    14aa:	c432                	sw	a2,8(sp)
    14ac:	efcff0ef          	jal	ba8 <square_attacked>
      if (square_attacked(cb, from_rank, from_file, opponent) ||
    14b0:	4712                	lw	a4,4(sp)
    14b2:	ee0514e3          	bnez	a0,139a <chessboard_try_generated_move+0x160>
  unsigned byte_index = rank * 4u + file / 2u;
    14b6:	48b2                	lw	a7,12(sp)
    14b8:	4622                	lw	a2,8(sp)
  unsigned mask = CHESS_PIECE_MASK << shift;
    14ba:	43bd                	li	t2,15
  unsigned byte_index = rank * 4u + file / 2u;
    14bc:	0018d693          	srli	a3,a7,0x1
    14c0:	96e2                	add	a3,a3,s8
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    14c2:	968a                	add	a3,a3,sp
  unsigned shift = (file & 1u) * 4u;
    14c4:	0018f713          	andi	a4,a7,1
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    14c8:	03c6c583          	lbu	a1,60(a3)
  unsigned shift = (file & 1u) * 4u;
    14cc:	070a                	slli	a4,a4,0x2
  unsigned mask = CHESS_PIECE_MASK << shift;
    14ce:	00e39733          	sll	a4,t2,a4
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    14d2:	fff74713          	not	a4,a4
    14d6:	8f6d                	and	a4,a4,a1
  unsigned byte_index = rank * 4u + file / 2u;
    14d8:	00165593          	srli	a1,a2,0x1
    14dc:	95e2                	add	a1,a1,s8
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    14de:	02e68e23          	sb	a4,60(a3)
    14e2:	958a                	add	a1,a1,sp
  unsigned shift = (file & 1u) * 4u;
    14e4:	00167713          	andi	a4,a2,1
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    14e8:	03c5c503          	lbu	a0,60(a1)
  unsigned shift = (file & 1u) * 4u;
    14ec:	070a                	slli	a4,a4,0x2
  unsigned mask = CHESS_PIECE_MASK << shift;
    14ee:	00e396b3          	sll	a3,t2,a4
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    14f2:	fff6c693          	not	a3,a3
  unsigned shifted_piece = (piece & CHESS_PIECE_MASK) << shift;
    14f6:	00496613          	ori	a2,s2,4
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    14fa:	8ee9                	and	a3,a3,a0
  unsigned shifted_piece = (piece & CHESS_PIECE_MASK) << shift;
    14fc:	00e61733          	sll	a4,a2,a4
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    1500:	47f2                	lw	a5,28(sp)
    1502:	42e2                	lw	t0,24(sp)
    1504:	4852                	lw	a6,20(sp)
    1506:	4fc2                	lw	t6,16(sp)
    1508:	5f02                	lw	t5,32(sp)
    150a:	8f55                	or	a4,a4,a3
    150c:	02e58e23          	sb	a4,60(a1)
    const unsigned rights =
    1510:	0079f713          	andi	a4,s3,7
            : CHESS_CASTLE_BLACK_KINGSIDE | CHESS_CASTLE_BLACK_QUEENSIDE;
    1514:	02090d63          	beqz	s2,154e <chessboard_try_generated_move+0x314>
    child.flags &= (uint8_t)~rights;
    1518:	9bcd                	andi	a5,a5,-13
    151a:	04f10e23          	sb	a5,92(sp)
  if ((captured & CHESS_TYPE_MASK) == CHESS_ROOK)
    151e:	4691                	li	a3,4
    1520:	04d70a63          	beq	a4,a3,1574 <chessboard_try_generated_move+0x33a>
  unsigned mask = CHESS_PIECE_MASK << shift;
    1524:	46bd                	li	a3,15
    1526:	010696b3          	sll	a3,a3,a6
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    152a:	109c                	addi	a5,sp,96
    152c:	fff6c693          	not	a3,a3
    1530:	97d6                	add	a5,a5,s5
  const uint8_t placed =
    1532:	0a0b0663          	beqz	s6,15de <chessboard_try_generated_move+0x3a4>
    1536:	fdc7c603          	lbu	a2,-36(a5)
    153a:	012b6733          	or	a4,s6,s2
  unsigned shifted_piece = (piece & CHESS_PIECE_MASK) << shift;
    153e:	8b3d                	andi	a4,a4,15
    1540:	01071733          	sll	a4,a4,a6
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    1544:	8ef1                	and	a3,a3,a2
    1546:	8f55                	or	a4,a4,a3
    1548:	fce78e23          	sb	a4,-36(a5)
  if (type == CHESS_KING
    154c:	bde9                	j	1426 <chessboard_try_generated_move+0x1ec>
    child.flags &= (uint8_t)~rights;
    154e:	9bf1                	andi	a5,a5,-4
    1550:	04f10e23          	sb	a5,92(sp)
  if ((captured & CHESS_TYPE_MASK) == CHESS_ROOK)
    1554:	4691                	li	a3,4
    1556:	fcd717e3          	bne	a4,a3,1524 <chessboard_try_generated_move+0x2ea>
    155a:	bdb5                	j	13d6 <chessboard_try_generated_move+0x19c>
  if (rank != (black ? 7 : 0))
    155c:	09d41c63          	bne	s0,t4,15f4 <chessboard_try_generated_move+0x3ba>
  if (file == 0)
    1560:	0a0e0363          	beqz	t3,1606 <chessboard_try_generated_move+0x3cc>
  if (file == 7)
    1564:	088e0763          	beq	t3,s0,15f2 <chessboard_try_generated_move+0x3b8>
    child.flags &= (uint8_t)~rook_castling_right(from_rank, from_file, color);
    1568:	04f10e23          	sb	a5,92(sp)
    child.flags &=
    156c:	0ff7f793          	zext.b	a5,a5
  if ((captured & CHESS_TYPE_MASK) == CHESS_ROOK)
    1570:	de5711e3          	bne	a4,t0,1352 <chessboard_try_generated_move+0x118>
  if (rank != (black ? 7 : 0))
    1574:	e60f9ee3          	bnez	t6,13f0 <chessboard_try_generated_move+0x1b6>
  if (file == 0)
    1578:	080f0363          	beqz	t5,15fe <chessboard_try_generated_move+0x3c4>
  if (file == 7)
    157c:	ff9f0713          	addi	a4,t5,-7
    1580:	00173713          	seqz	a4,a4
        (uint8_t)~rook_castling_right(move.rank, move.file, opponent);
    1584:	fff74713          	not	a4,a4
    child.flags &=
    1588:	8ff9                	and	a5,a5,a4
    158a:	b59d                	j	13f0 <chessboard_try_generated_move+0x1b6>
    const int rank_change = move.rank - from_rank;
    158c:	408f8733          	sub	a4,t6,s0
    if (rank_change == 2 || rank_change == -2)
    1590:	0709                	addi	a4,a4,2
    1592:	9b6d                	andi	a4,a4,-5
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    1594:	00f9f693          	andi	a3,s3,15
    1598:	e709                	bnez	a4,15a2 <chessboard_try_generated_move+0x368>
      child.ep = (uint8_t)(CHESS_EN_PASSANT_BASE + (unsigned)from_file);
    159a:	ff8e0713          	addi	a4,t3,-8
    159e:	04e10ea3          	sb	a4,93(sp)
    if (move.file != from_file && captured == CHESS_EMPTY)
    15a2:	41cf0733          	sub	a4,t5,t3
    15a6:	00e03733          	snez	a4,a4
    15aa:	0016b693          	seqz	a3,a3
    15ae:	8f75                	and	a4,a4,a3
    15b0:	d8070ce3          	beqz	a4,1348 <chessboard_try_generated_move+0x10e>
  unsigned byte_index = rank * 4u + file / 2u;
    15b4:	018c8733          	add	a4,s9,s8
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    15b8:	970a                	add	a4,a4,sp
    15ba:	03c74683          	lbu	a3,60(a4)
    15be:	00d3f6b3          	and	a3,t2,a3
    15c2:	02d70e23          	sb	a3,60(a4)
  if ((captured & CHESS_TYPE_MASK) == CHESS_ROOK)
    15c6:	b371                	j	1352 <chessboard_try_generated_move+0x118>
    child.flags &=
    15c8:	05c14783          	lbu	a5,92(sp)
  if (rank != (black ? 7 : 0))
    15cc:	fa0914e3          	bnez	s2,1574 <chessboard_try_generated_move+0x33a>
    15d0:	b519                	j	13d6 <chessboard_try_generated_move+0x19c>
    child.flags &= (uint8_t)~rook_castling_right(from_rank, from_file, color);
    15d2:	9bf5                	andi	a5,a5,-3
    15d4:	04f10e23          	sb	a5,92(sp)
  if ((captured & CHESS_TYPE_MASK) == CHESS_ROOK)
    15d8:	d6571de3          	bne	a4,t0,1352 <chessboard_try_generated_move+0x118>
    15dc:	bbed                	j	13d6 <chessboard_try_generated_move+0x19c>
    15de:	fdc7c703          	lbu	a4,-36(a5)
  unsigned shifted_piece = (piece & CHESS_PIECE_MASK) << shift;
    15e2:	010b9833          	sll	a6,s7,a6
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    15e6:	8ef9                	and	a3,a3,a4
    15e8:	0106e6b3          	or	a3,a3,a6
    15ec:	fcd78e23          	sb	a3,-36(a5)
  if (type == CHESS_KING
    15f0:	bd1d                	j	1426 <chessboard_try_generated_move+0x1ec>
    child.flags &= (uint8_t)~rook_castling_right(from_rank, from_file, color);
    15f2:	9bed                	andi	a5,a5,-5
    15f4:	04f10e23          	sb	a5,92(sp)
  if ((captured & CHESS_TYPE_MASK) == CHESS_ROOK)
    15f8:	d4571de3          	bne	a4,t0,1352 <chessboard_try_generated_move+0x118>
    15fc:	bfa5                	j	1574 <chessboard_try_generated_move+0x33a>
    child.flags &=
    15fe:	9bf5                	andi	a5,a5,-3
    1600:	bbc5                	j	13f0 <chessboard_try_generated_move+0x1b6>
    1602:	9bdd                	andi	a5,a5,-9
    1604:	b3f5                	j	13f0 <chessboard_try_generated_move+0x1b6>
    child.flags &= (uint8_t)~rook_castling_right(from_rank, from_file, color);
    1606:	ff77f693          	andi	a3,a5,-9
    160a:	04d10e23          	sb	a3,92(sp)
  if ((captured & CHESS_TYPE_MASK) == CHESS_ROOK)
    160e:	d45712e3          	bne	a4,t0,1352 <chessboard_try_generated_move+0x118>
    child.flags &=
    1612:	05c14783          	lbu	a5,92(sp)
    1616:	bfb9                	j	1574 <chessboard_try_generated_move+0x33a>
    child.flags &= (uint8_t)~rook_castling_right(from_rank, from_file, color);
    1618:	9bf9                	andi	a5,a5,-2
    161a:	bf6d                	j	15d4 <chessboard_try_generated_move+0x39a>

0000161c <chessboard_move_is_irreversible>:
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    161c:	058a                	slli	a1,a1,0x2
  unsigned byte_index = rank * 4u + file / 2u;
    161e:	00165793          	srli	a5,a2,0x1

bool chessboard_move_is_irreversible(const struct chessboard *before,
                                     int from_rank, int from_file,
                                     struct chess_move move,
                                     const struct chessboard *after) {
    1622:	1141                	addi	sp,sp,-16
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    1624:	95aa                	add	a1,a1,a0
    1626:	c636                	sw	a3,12(sp)
    1628:	95be                	add	a1,a1,a5
    162a:	0005c783          	lbu	a5,0(a1)
  unsigned shift = (file & 1u) * 4u;
    162e:	8a05                	andi	a2,a2,1
    1630:	060a                	slli	a2,a2,0x2
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    1632:	40c7d7b3          	sra	a5,a5,a2
                           CHESS_CASTLE_WHITE_QUEENSIDE |
                           CHESS_CASTLE_BLACK_KINGSIDE |
                           CHESS_CASTLE_BLACK_QUEENSIDE;
  return (piece_at(before, from_rank, from_file) & CHESS_TYPE_MASK) ==
             CHESS_PAWN ||
         piece_at(before, move.rank, move.file) != CHESS_EMPTY ||
    1636:	8b9d                	andi	a5,a5,7
    1638:	4685                	li	a3,1
    163a:	02d78363          	beq	a5,a3,1660 <chessboard_move_is_irreversible+0x44>
  return chessboard_get_piece(cb, (unsigned)rank, (unsigned)file);
    163e:	00c10783          	lb	a5,12(sp)
         piece_at(before, move.rank, move.file) != CHESS_EMPTY ||
    1642:	00d10683          	lb	a3,13(sp)
    1646:	078a                	slli	a5,a5,0x2
  unsigned byte_index = rank * 4u + file / 2u;
    1648:	0016d613          	srli	a2,a3,0x1
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    164c:	97aa                	add	a5,a5,a0
    164e:	97b2                	add	a5,a5,a2
    1650:	0007c783          	lbu	a5,0(a5)
  unsigned shift = (file & 1u) * 4u;
    1654:	8a85                	andi	a3,a3,1
    1656:	068a                	slli	a3,a3,0x2
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    1658:	40d7d7b3          	sra	a5,a5,a3
             CHESS_PAWN ||
    165c:	8bbd                	andi	a5,a5,15
    165e:	c781                	beqz	a5,1666 <chessboard_move_is_irreversible+0x4a>
                                     const struct chessboard *after) {
    1660:	4505                	li	a0,1
         ((before->flags ^ after->flags) & castling) != 0;
}
    1662:	0141                	addi	sp,sp,16
    1664:	8082                	ret
         ((before->flags ^ after->flags) & castling) != 0;
    1666:	02054503          	lbu	a0,32(a0)
    166a:	02074783          	lbu	a5,32(a4)
}
    166e:	0141                	addi	sp,sp,16
         ((before->flags ^ after->flags) & castling) != 0;
    1670:	8d3d                	xor	a0,a0,a5
         piece_at(before, move.rank, move.file) != CHESS_EMPTY ||
    1672:	893d                	andi	a0,a0,15
    1674:	00a03533          	snez	a0,a0
}
    1678:	8082                	ret

0000167a <chessboard_hash>:
  return chessboard_hash(&canonical);
}

uint64_t chessboard_hash(const struct chessboard *cb) {
  const uint64_t prime = UINT64_C(0x100000001b3);
  uint64_t key = UINT64_C(0xcbf29ce484222325);
    167a:	842227b7          	lui	a5,0x84222
    167e:	cbf2a737          	lui	a4,0xcbf2a
    1682:	86aa                	mv	a3,a0
    1684:	02050893          	addi	a7,a0,32
    1688:	32578793          	addi	a5,a5,805 # 84222325 <_stack_top+0x74212325>
    168c:	ce470713          	addi	a4,a4,-796 # cbf29ce4 <_stack_top+0xbbf19ce4>

  /* FNV-1a over the 32 packed piece bytes and two position-state bytes. */
  for (size_t i = 0; i < sizeof cb->squares; ++i)
    key = (key ^ cb->squares[i]) * prime;
    1690:	1b300593          	li	a1,435
    1694:	0006c803          	lbu	a6,0(a3)
    1698:	02b70633          	mul	a2,a4,a1
  for (size_t i = 0; i < sizeof cb->squares; ++i)
    169c:	0685                	addi	a3,a3,1
    key = (key ^ cb->squares[i]) * prime;
    169e:	00f847b3          	xor	a5,a6,a5
    16a2:	00879813          	slli	a6,a5,0x8
    16a6:	02b7b733          	mulhu	a4,a5,a1
    16aa:	9642                	add	a2,a2,a6
    16ac:	02b787b3          	mul	a5,a5,a1
    16b0:	9732                	add	a4,a4,a2
  for (size_t i = 0; i < sizeof cb->squares; ++i)
    16b2:	fed891e3          	bne	a7,a3,1694 <chessboard_hash+0x1a>
  const unsigned position_flags =
      CHESS_CASTLE_WHITE_KINGSIDE | CHESS_CASTLE_WHITE_QUEENSIDE |
      CHESS_CASTLE_BLACK_KINGSIDE | CHESS_CASTLE_BLACK_QUEENSIDE |
      CHESS_BLACK_TO_MOVE;
  const unsigned ep = cb->ep >= CHESS_EN_PASSANT_BASE ? cb->ep : 0u;
  key = (key ^ (cb->flags & position_flags)) * prime;
    16b6:	02054683          	lbu	a3,32(a0)
    16ba:	1b300613          	li	a2,435
    16be:	02c70733          	mul	a4,a4,a2
    16c2:	8afd                	andi	a3,a3,31
    16c4:	8ebd                	xor	a3,a3,a5
    16c6:	00869593          	slli	a1,a3,0x8
  const unsigned ep = cb->ep >= CHESS_EN_PASSANT_BASE ? cb->ep : 0u;
    16ca:	02154303          	lbu	t1,33(a0)
    16ce:	0f700793          	li	a5,247
  key = (key ^ ep) * prime;

  /* MurmurHash3's finalizer mixes bits before power-of-two table indexing. */
  key ^= key >> 33;
  key *= UINT64_C(0xff51afd7ed558ccd);
    16d2:	ff51b537          	lui	a0,0xff51b
  key = (key ^ (cb->flags & position_flags)) * prime;
    16d6:	02c6b833          	mulhu	a6,a3,a2
  const unsigned ep = cb->ep >= CHESS_EN_PASSANT_BASE ? cb->ep : 0u;
    16da:	0067b7b3          	sltu	a5,a5,t1
    16de:	40f007b3          	neg	a5,a5
    16e2:	00f37333          	and	t1,t1,a5
  key = (key ^ (cb->flags & position_flags)) * prime;
    16e6:	00b707b3          	add	a5,a4,a1
  key *= UINT64_C(0xff51afd7ed558ccd);
    16ea:	ed5595b7          	lui	a1,0xed559
    16ee:	ccd58593          	addi	a1,a1,-819 # ed558ccd <_stack_top+0xdd548ccd>
  key = (key ^ (cb->flags & position_flags)) * prime;
    16f2:	02c686b3          	mul	a3,a3,a2
  key *= UINT64_C(0xff51afd7ed558ccd);
    16f6:	fd750513          	addi	a0,a0,-41 # ff51afd7 <_stack_top+0xef50afd7>
  key ^= key >> 33;
  key *= UINT64_C(0xc4ceb9fe1a85ec53);
    16fa:	c4cec8b7          	lui	a7,0xc4cec
  key = (key ^ (cb->flags & position_flags)) * prime;
    16fe:	97c2                	add	a5,a5,a6
  key *= UINT64_C(0xc4ceb9fe1a85ec53);
    1700:	1a85f837          	lui	a6,0x1a85f
    1704:	c5380813          	addi	a6,a6,-941 # 1a85ec53 <_stack_top+0xa84ec53>
    1708:	9fe88893          	addi	a7,a7,-1538 # c4ceb9fe <_stack_top+0xb4cdb9fe>
  key = (key ^ ep) * prime;
    170c:	02c787b3          	mul	a5,a5,a2
    1710:	0066c6b3          	xor	a3,a3,t1
    1714:	00869313          	slli	t1,a3,0x8
    1718:	02c6b733          	mulhu	a4,a3,a2
    171c:	979a                	add	a5,a5,t1
    171e:	02c686b3          	mul	a3,a3,a2
    1722:	97ba                	add	a5,a5,a4
  key ^= key >> 33;
    1724:	0017d713          	srli	a4,a5,0x1
  key *= UINT64_C(0xff51afd7ed558ccd);
    1728:	02b787b3          	mul	a5,a5,a1
  key ^= key >> 33;
    172c:	8f35                	xor	a4,a4,a3
  key *= UINT64_C(0xff51afd7ed558ccd);
    172e:	02a706b3          	mul	a3,a4,a0
    1732:	02b73633          	mulhu	a2,a4,a1
    1736:	97b6                	add	a5,a5,a3
    1738:	02b70733          	mul	a4,a4,a1
    173c:	97b2                	add	a5,a5,a2
  key ^= key >> 33;
    173e:	0017d513          	srli	a0,a5,0x1
  key *= UINT64_C(0xc4ceb9fe1a85ec53);
    1742:	030785b3          	mul	a1,a5,a6
  key ^= key >> 33;
    1746:	8d39                	xor	a0,a0,a4
  key *= UINT64_C(0xc4ceb9fe1a85ec53);
    1748:	031507b3          	mul	a5,a0,a7
    174c:	03053733          	mulhu	a4,a0,a6
    1750:	95be                	add	a1,a1,a5
    1752:	03050533          	mul	a0,a0,a6
    1756:	95ba                	add	a1,a1,a4
  return key ^ (key >> 33);
    1758:	0015d793          	srli	a5,a1,0x1
}
    175c:	8d3d                	xor	a0,a0,a5
    175e:	8082                	ret

00001760 <chessboard_repetition_key>:
uint64_t chessboard_repetition_key(const struct chessboard *cb) {
    1760:	7159                	addi	sp,sp,-112
    1762:	d686                	sw	ra,108(sp)
    1764:	d2a6                	sw	s1,100(sp)
  if (cb->ep == 0)
    1766:	02154483          	lbu	s1,33(a0)
    176a:	12048063          	beqz	s1,188a <chessboard_repetition_key+0x12a>
  const int rank = black ? 3 : 4;
    176e:	ccd2                	sw	s4,88(sp)
    1770:	d4a2                	sw	s0,104(sp)
    1772:	d0ca                	sw	s2,96(sp)
    1774:	cece                	sw	s3,92(sp)
    1776:	cad6                	sw	s5,84(sp)
    1778:	c8da                	sw	s6,80(sp)
    177a:	c6de                	sw	s7,76(sp)
    177c:	c4e2                	sw	s8,72(sp)
    177e:	02054783          	lbu	a5,32(a0)
  const int to_file = (int)cb->ep - (int)CHESS_EN_PASSANT_BASE;
    1782:	f0848a13          	addi	s4,s1,-248
  const int rank = black ? 3 : 4;
    1786:	8bc1                	andi	a5,a5,16
    1788:	e7ad                	bnez	a5,17f2 <chessboard_repetition_key+0x92>
    178a:	47c1                	li	a5,16
    178c:	4911                	li	s2,4
  const int to_rank = black ? 2 : 5;
    178e:	4995                	li	s3,5
  const uint8_t pawn = CHESS_PAWN | (black ? CHESS_BLACK : CHESS_WHITE);
    1790:	4b85                	li	s7,1
    1792:	f0748b13          	addi	s6,s1,-249
    1796:	842a                	mv	s0,a0
    1798:	00f50c33          	add	s8,a0,a5
    179c:	f0b48493          	addi	s1,s1,-245
    if (!on_board(rank, file) || piece_at(cb, rank, file) != pawn)
    17a0:	4a9d                	li	s5,7
    17a2:	016aef63          	bltu	s5,s6,17c0 <chessboard_repetition_key+0x60>
  unsigned byte_index = rank * 4u + file / 2u;
    17a6:	001b5793          	srli	a5,s6,0x1
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    17aa:	97e2                	add	a5,a5,s8
    17ac:	0007c783          	lbu	a5,0(a5)
  unsigned shift = (file & 1u) * 4u;
    17b0:	001b7713          	andi	a4,s6,1
    17b4:	070a                	slli	a4,a4,0x2
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    17b6:	40e7d7b3          	sra	a5,a5,a4
    17ba:	8bbd                	andi	a5,a5,15
    17bc:	04fb8063          	beq	s7,a5,17fc <chessboard_repetition_key+0x9c>
  for (int offset = -1; offset <= 1; offset += 2) {
    17c0:	0b09                	addi	s6,s6,2
    17c2:	fe9b10e3          	bne	s6,s1,17a2 <chessboard_repetition_key+0x42>
  struct chessboard canonical = *cb;
    17c6:	85a2                	mv	a1,s0
    17c8:	0868                	addi	a0,sp,28
    17ca:	02200613          	li	a2,34
    17ce:	169020ef          	jal	4136 <memcpy>
  return chessboard_hash(&canonical);
    17d2:	0868                	addi	a0,sp,28
  canonical.ep = 0;
    17d4:	02010ea3          	sb	zero,61(sp)
  return chessboard_hash(&canonical);
    17d8:	354d                	jal	167a <chessboard_hash>
}
    17da:	50b6                	lw	ra,108(sp)
    17dc:	5426                	lw	s0,104(sp)
    17de:	5906                	lw	s2,96(sp)
    17e0:	49f6                	lw	s3,92(sp)
    17e2:	4a66                	lw	s4,88(sp)
    17e4:	4ad6                	lw	s5,84(sp)
    17e6:	4b46                	lw	s6,80(sp)
    17e8:	4bb6                	lw	s7,76(sp)
    17ea:	4c26                	lw	s8,72(sp)
    17ec:	5496                	lw	s1,100(sp)
    17ee:	6165                	addi	sp,sp,112
    17f0:	8082                	ret
  const int rank = black ? 3 : 4;
    17f2:	47b1                	li	a5,12
    17f4:	490d                	li	s2,3
  const int to_rank = black ? 2 : 5;
    17f6:	4989                	li	s3,2
  const uint8_t pawn = CHESS_PAWN | (black ? CHESS_BLACK : CHESS_WHITE);
    17f8:	4ba5                	li	s7,9
    17fa:	bf61                	j	1792 <chessboard_repetition_key+0x32>
  return (struct chess_move){(int8_t)rank, (int8_t)file, promotion};
    17fc:	01891813          	slli	a6,s2,0x18
    1800:	018b1893          	slli	a7,s6,0x18
    1804:	41885813          	srai	a6,a6,0x18
    1808:	4188d893          	srai	a7,a7,0x18
    180c:	4781                	li	a5,0
    180e:	a019                	j	1814 <chessboard_repetition_key+0xb4>
    } while (candidate.rank >= 0);
    1810:	fa0848e3          	bltz	a6,17c0 <chessboard_repetition_key+0x60>
      candidate = get_new_move(cb, rank, file, candidate.rank, candidate.file,
    1814:	8746                	mv	a4,a7
    1816:	86c2                	mv	a3,a6
    1818:	865a                	mv	a2,s6
    181a:	85ca                	mv	a1,s2
    181c:	8522                	mv	a0,s0
    181e:	ccaff0ef          	jal	ce8 <get_new_move>
    1822:	00855793          	srli	a5,a0,0x8
    1826:	01879893          	slli	a7,a5,0x18
    182a:	01851813          	slli	a6,a0,0x18
    182e:	4188d893          	srai	a7,a7,0x18
    1832:	41885813          	srai	a6,a6,0x18
      if (candidate.rank == to_rank && candidate.file == to_file &&
    1836:	414886b3          	sub	a3,a7,s4
    183a:	41380733          	sub	a4,a6,s3
      candidate = get_new_move(cb, rank, file, candidate.rank, candidate.file,
    183e:	00f10ca3          	sb	a5,25(sp)
      if (candidate.rank == to_rank && candidate.file == to_file &&
    1842:	0016b693          	seqz	a3,a3
      candidate = get_new_move(cb, rank, file, candidate.rank, candidate.file,
    1846:	01055793          	srli	a5,a0,0x10
      if (candidate.rank == to_rank && candidate.file == to_file &&
    184a:	00173713          	seqz	a4,a4
      candidate = get_new_move(cb, rank, file, candidate.rank, candidate.file,
    184e:	00f10d23          	sb	a5,26(sp)
    1852:	00a10c23          	sb	a0,24(sp)
      if (candidate.rank == to_rank && candidate.file == to_file &&
    1856:	8f75                	and	a4,a4,a3
      candidate = get_new_move(cb, rank, file, candidate.rank, candidate.file,
    1858:	0ff7f793          	zext.b	a5,a5
      if (candidate.rank == to_rank && candidate.file == to_file &&
    185c:	db55                	beqz	a4,1810 <chessboard_repetition_key+0xb0>
          chessboard_try_generated_move(cb, rank, file, candidate, NULL))
    185e:	46e2                	lw	a3,24(sp)
    1860:	4701                	li	a4,0
    1862:	865a                	mv	a2,s6
    1864:	85ca                	mv	a1,s2
    1866:	8522                	mv	a0,s0
    1868:	c642                	sw	a6,12(sp)
    186a:	c446                	sw	a7,8(sp)
    186c:	c23e                	sw	a5,4(sp)
    186e:	32f1                	jal	123a <chessboard_try_generated_move>
      if (candidate.rank == to_rank && candidate.file == to_file &&
    1870:	4792                	lw	a5,4(sp)
    1872:	48a2                	lw	a7,8(sp)
    1874:	4832                	lw	a6,12(sp)
    1876:	dd59                	beqz	a0,1814 <chessboard_repetition_key+0xb4>
        return chessboard_hash(cb);
    1878:	8522                	mv	a0,s0
    187a:	5906                	lw	s2,96(sp)
    187c:	5426                	lw	s0,104(sp)
    187e:	49f6                	lw	s3,92(sp)
    1880:	4a66                	lw	s4,88(sp)
    1882:	4ad6                	lw	s5,84(sp)
    1884:	4b46                	lw	s6,80(sp)
    1886:	4bb6                	lw	s7,76(sp)
    1888:	4c26                	lw	s8,72(sp)
}
    188a:	50b6                	lw	ra,108(sp)
    188c:	5496                	lw	s1,100(sp)
    188e:	6165                	addi	sp,sp,112
        return chessboard_hash(cb);
    1890:	b3ed                	j	167a <chessboard_hash>

00001892 <turn_stop_reason>:
  return (uint64_t)previous * growth <=
         (uint64_t)remaining_ms * older * 4u / 5u;
}

static search_stop_reason turn_stop_reason(void) {
  if (time_moving >= turn_budget_ms)
    1892:	8241a683          	lw	a3,-2012(gp) # 10000598 <time_moving>
    1896:	81c1a783          	lw	a5,-2020(gp) # 10000590 <turn_budget_ms>
    return STOP_DEADLINE;
    189a:	4505                	li	a0,1
  if (time_moving >= turn_budget_ms)
    189c:	0cf6f463          	bgeu	a3,a5,1964 <turn_stop_reason+0xd2>
  if (turn.stable_depths >= STABLE_DEPTHS &&
    18a0:	10006737          	lui	a4,0x10006
    18a4:	ac870713          	addi	a4,a4,-1336 # 10005ac8 <turn>
    18a8:	574c                	lw	a1,44(a4)
    18aa:	460d                	li	a2,3
    18ac:	00b67e63          	bgeu	a2,a1,18c8 <turn_stop_reason+0x36>
      time_moving >= turn_budget_ms * 4u / 5u)
    18b0:	ccccd5b7          	lui	a1,0xccccd
    18b4:	ccd58593          	addi	a1,a1,-819 # cccccccd <_stack_top+0xbccbcccd>
    18b8:	00279613          	slli	a2,a5,0x2
    18bc:	02b63633          	mulhu	a2,a2,a1
    return STOP_STABLE_MOVE;
    18c0:	4509                	li	a0,2
      time_moving >= turn_budget_ms * 4u / 5u)
    18c2:	8209                	srli	a2,a2,0x2
  if (turn.stable_depths >= STABLE_DEPTHS &&
    18c4:	0ac6f063          	bgeu	a3,a2,1964 <turn_stop_reason+0xd2>
  if (turn.iteration_pending &&
    18c8:	03074603          	lbu	a2,48(a4)
    18cc:	ce11                	beqz	a2,18e8 <turn_stop_reason+0x56>
  const uint32_t previous = turn.iteration_ms[1];
    18ce:	02472803          	lw	a6,36(a4)
  const uint32_t older = turn.iteration_ms[2];
    18d2:	5708                	lw	a0,40(a4)
  const uint32_t recent = turn.iteration_ms[0];
    18d4:	5318                	lw	a4,32(a4)
  if (older == 0 || previous == 0 || recent == 0)
    18d6:	00183613          	seqz	a2,a6
    18da:	00153593          	seqz	a1,a0
    18de:	8dd1                	or	a1,a1,a2
    18e0:	00173613          	seqz	a2,a4
    18e4:	8e4d                	or	a2,a2,a1
    18e6:	c219                	beqz	a2,18ec <turn_stop_reason+0x5a>
      !next_iteration_fits(turn_budget_ms - time_moving))
    return STOP_DEPTH_FORECAST;
  return SEARCH_CONTINUE;
    18e8:	4501                	li	a0,0
    18ea:	8082                	ret
  const uint32_t growth = recent > older ? recent : older;
    18ec:	863a                	mv	a2,a4
    18ee:	00a77363          	bgeu	a4,a0,18f4 <turn_stop_reason+0x62>
    18f2:	862a                	mv	a2,a0
      !next_iteration_fits(turn_budget_ms - time_moving))
    18f4:	8f95                	sub	a5,a5,a3
         (uint64_t)remaining_ms * older * 4u / 5u;
    18f6:	02a786b3          	mul	a3,a5,a0
    18fa:	ccccd5b7          	lui	a1,0xccccd
    18fe:	ccd58593          	addi	a1,a1,-819 # cccccccd <_stack_top+0xbccbcccd>
    1902:	ccccd8b7          	lui	a7,0xccccd
    1906:	ccc88893          	addi	a7,a7,-820 # cccccccc <_stack_top+0xbccbcccc>
    190a:	02a7b7b3          	mulhu	a5,a5,a0
    190e:	01e6d713          	srli	a4,a3,0x1e
    1912:	068a                	slli	a3,a3,0x2
  return (uint64_t)previous * growth <=
    1914:	03063333          	mulhu	t1,a2,a6
         (uint64_t)remaining_ms * older * 4u / 5u;
    1918:	078a                	slli	a5,a5,0x2
    191a:	97ba                	add	a5,a5,a4
    191c:	00f68733          	add	a4,a3,a5
    1920:	00d73533          	sltu	a0,a4,a3
    1924:	972a                	add	a4,a4,a0
    1926:	02b73533          	mulhu	a0,a4,a1
  return (uint64_t)previous * growth <=
    192a:	03060633          	mul	a2,a2,a6
         (uint64_t)remaining_ms * older * 4u / 5u;
    192e:	00255813          	srli	a6,a0,0x2
    1932:	9971                	andi	a0,a0,-4
    1934:	9542                	add	a0,a0,a6
    1936:	8f09                	sub	a4,a4,a0
    1938:	40e68733          	sub	a4,a3,a4
    193c:	00e6b6b3          	sltu	a3,a3,a4
    1940:	8f95                	sub	a5,a5,a3
    1942:	02b787b3          	mul	a5,a5,a1
    1946:	031706b3          	mul	a3,a4,a7
    194a:	02b73533          	mulhu	a0,a4,a1
    194e:	97b6                	add	a5,a5,a3
    1950:	02b70733          	mul	a4,a4,a1
    1954:	97aa                	add	a5,a5,a0
  if (turn.iteration_pending &&
    1956:	0067e663          	bltu	a5,t1,1962 <turn_stop_reason+0xd0>
    195a:	f8f317e3          	bne	t1,a5,18e8 <turn_stop_reason+0x56>
    195e:	f8c775e3          	bgeu	a4,a2,18e8 <turn_stop_reason+0x56>
    return STOP_DEPTH_FORECAST;
    1962:	450d                	li	a0,3
}
    1964:	8082                	ret

00001966 <finish_turn.isra.0>:
static void finish_turn(search_stop_reason reason) {
    1966:	7131                	addi	sp,sp,-192
    1968:	d552                	sw	s4,168(sp)
  alpha_beta_result result = turn.best;
    196a:	10006a37          	lui	s4,0x10006
    196e:	ac8a0a13          	addi	s4,s4,-1336 # 10005ac8 <turn>
    1972:	010a2783          	lw	a5,16(s4)
static void finish_turn(search_stop_reason reason) {
    1976:	dd22                	sw	s0,184(sp)
  alpha_beta_result result = turn.best;
    1978:	00ca2703          	lw	a4,12(s4)
    197c:	cabe                	sw	a5,84(sp)
    197e:	ce3e                	sw	a5,28(sp)
    1980:	843e                	mv	s0,a5
    1982:	000a2783          	lw	a5,0(s4)
    1986:	008a2683          	lw	a3,8(s4)
    198a:	c8ba                	sw	a4,80(sp)
    198c:	c63e                	sw	a5,12(sp)
    198e:	008a0783          	lb	a5,8(s4)
    1992:	014a2703          	lw	a4,20(s4)
static void finish_turn(search_stop_reason reason) {
    1996:	d94a                	sw	s2,176(sp)
  alpha_beta_result result = turn.best;
    1998:	c83e                	sw	a5,16(sp)
    199a:	009a0783          	lb	a5,9(s4)
    199e:	014a4903          	lbu	s2,20(s4)
static void finish_turn(search_stop_reason reason) {
    19a2:	cf5e                	sw	s7,156(sp)
  alpha_beta_result result = turn.best;
    19a4:	ca3e                	sw	a5,20(sp)
    19a6:	00aa4783          	lbu	a5,10(s4)
static void finish_turn(search_stop_reason reason) {
    19aa:	c76e                	sw	s11,140(sp)
    19ac:	df06                	sw	ra,188(sp)
  alpha_beta_result result = turn.best;
    19ae:	004a2d83          	lw	s11,4(s4)
    19b2:	c6b6                	sw	a3,76(sp)
    19b4:	ccba                	sw	a4,88(sp)
    19b6:	cc3e                	sw	a5,24(sp)
  cancel_alpha_beta();
    19b8:	e35fe0ef          	jal	7ec <cancel_alpha_beta>
  turn = (turn_search){0};
    19bc:	000a2023          	sw	zero,0(s4)
    19c0:	000a2223          	sw	zero,4(s4)
    19c4:	000a2423          	sw	zero,8(s4)
    19c8:	000a2623          	sw	zero,12(s4)
    19cc:	000a2823          	sw	zero,16(s4)
    19d0:	000a2a23          	sw	zero,20(s4)
    19d4:	000a2c23          	sw	zero,24(s4)
    19d8:	000a2e23          	sw	zero,28(s4)
    19dc:	020a2023          	sw	zero,32(s4)
    19e0:	020a2223          	sw	zero,36(s4)
    19e4:	020a2423          	sw	zero,40(s4)
    19e8:	020a2623          	sw	zero,44(s4)
    19ec:	020a2823          	sw	zero,48(s4)
  if (result.has_move &&
    19f0:	8bca                	mv	s7,s2
  if (result.depth == 0)
    19f2:	cc1d                	beqz	s0,1a30 <finish_turn.isra.0+0xca>
  const alpha_beta_move move = result.move;
    19f4:	47c2                	lw	a5,16(sp)
    19f6:	46b2                	lw	a3,12(sp)
    19f8:	c4ee                	sw	s11,72(sp)
    19fa:	04f10623          	sb	a5,76(sp)
    19fe:	47d2                	lw	a5,20(sp)
    1a00:	c2b6                	sw	a3,68(sp)
    1a02:	dc36                	sw	a3,56(sp)
    1a04:	04f106a3          	sb	a5,77(sp)
    1a08:	47e2                	lw	a5,24(sp)
    1a0a:	de6e                	sw	s11,60(sp)
    1a0c:	04f10723          	sb	a5,78(sp)
    1a10:	4736                	lw	a4,76(sp)
  my_move = false;
    1a12:	82018c23          	sb	zero,-1992(gp) # 100005ac <my_move>
  const alpha_beta_move move = result.move;
    1a16:	c0ba                	sw	a4,64(sp)
  if (result.has_move &&
    1a18:	1c0b9463          	bnez	s7,1be0 <finish_turn.isra.0+0x27a>
}
    1a1c:	50fa                	lw	ra,188(sp)
    1a1e:	546a                	lw	s0,184(sp)
    game_started = false;
    1a20:	82018623          	sb	zero,-2004(gp) # 100005a0 <game_started>
}
    1a24:	594a                	lw	s2,176(sp)
    1a26:	5a2a                	lw	s4,168(sp)
    1a28:	4bfa                	lw	s7,156(sp)
    1a2a:	4dba                	lw	s11,140(sp)
    1a2c:	6129                	addi	sp,sp,192
    1a2e:	8082                	ret
    1a30:	d74e                	sw	s3,172(sp)
    1a32:	100069b7          	lui	s3,0x10006
    1a36:	cb66                	sw	s9,148(sp)
    1a38:	db26                	sw	s1,180(sp)
    1a3a:	d356                	sw	s5,164(sp)
    1a3c:	d15a                	sw	s6,160(sp)
    1a3e:	cd62                	sw	s8,152(sp)
    1a40:	c96a                	sw	s10,144(sp)
    1a42:	afc98993          	addi	s3,s3,-1284 # 10005afc <current_board>
  bool has_fallback = false;
    1a46:	4b81                	li	s7,0
                                            candidate, &next) ||
    1a48:	4c85                	li	s9,1
    const int rank = square / 8;
    1a4a:	47f2                	lw	a5,28(sp)
    struct chess_move candidate = {(int8_t)rank, (int8_t)file, CHESS_EMPTY};
    1a4c:	4a81                	li	s5,0
    const int rank = square / 8;
    1a4e:	4037d413          	srai	s0,a5,0x3
    struct chess_move candidate = {(int8_t)rank, (int8_t)file, CHESS_EMPTY};
    1a52:	01841913          	slli	s2,s0,0x18
    const int file = square % 8;
    1a56:	0077f493          	andi	s1,a5,7
    struct chess_move candidate = {(int8_t)rank, (int8_t)file, CHESS_EMPTY};
    1a5a:	41895913          	srai	s2,s2,0x18
    1a5e:	8b26                	mv	s6,s1
      candidate = get_new_move(&current_board, rank, file, candidate.rank,
    1a60:	86ca                	mv	a3,s2
    1a62:	875a                	mv	a4,s6
    1a64:	8626                	mv	a2,s1
    1a66:	85a2                	mv	a1,s0
    1a68:	87d6                	mv	a5,s5
    1a6a:	854e                	mv	a0,s3
    1a6c:	a7cff0ef          	jal	ce8 <get_new_move>
    1a70:	01851913          	slli	s2,a0,0x18
    1a74:	00855813          	srli	a6,a0,0x8
    1a78:	01055693          	srli	a3,a0,0x10
      if (chessboard_try_generated_move(&current_board, rank, file, candidate,
    1a7c:	08f8                	addi	a4,sp,92
      candidate = get_new_move(&current_board, rank, file, candidate.rank,
    1a7e:	02a10a23          	sb	a0,52(sp)
    1a82:	41895913          	srai	s2,s2,0x18
    1a86:	03010aa3          	sb	a6,53(sp)
    1a8a:	02d10b23          	sb	a3,54(sp)
      if (chessboard_try_generated_move(&current_board, rank, file, candidate,
    1a8e:	8626                	mv	a2,s1
    1a90:	85a2                	mv	a1,s0
    1a92:	854e                	mv	a0,s3
    1a94:	8c3a                	mv	s8,a4
      if (candidate.rank < 0)
    1a96:	04094b63          	bltz	s2,1aec <finish_turn.isra.0+0x186>
      if (chessboard_try_generated_move(&current_board, rank, file, candidate,
    1a9a:	56d2                	lw	a3,52(sp)
      candidate = get_new_move(&current_board, rank, file, candidate.rank,
    1a9c:	01881b13          	slli	s6,a6,0x18
    1aa0:	03614a83          	lbu	s5,54(sp)
      if (chessboard_try_generated_move(&current_board, rank, file, candidate,
    1aa4:	f96ff0ef          	jal	123a <chessboard_try_generated_move>
    1aa8:	8d2a                	mv	s10,a0
      candidate = get_new_move(&current_board, rank, file, candidate.rank,
    1aaa:	418b5b13          	srai	s6,s6,0x18
        if (chessboard_move_is_irreversible(&current_board, rank, file,
    1aae:	8762                	mv	a4,s8
    1ab0:	8626                	mv	a2,s1
    1ab2:	85a2                	mv	a1,s0
    1ab4:	854e                	mv	a0,s3
      if (chessboard_try_generated_move(&current_board, rank, file, candidate,
    1ab6:	fa0d05e3          	beqz	s10,1a60 <finish_turn.isra.0+0xfa>
        if (!has_fallback) {
    1aba:	000b9763          	bnez	s7,1ac8 <finish_turn.isra.0+0x162>
          *move = legal;
    1abe:	cc56                	sw	s5,24(sp)
    1ac0:	ca5a                	sw	s6,20(sp)
    1ac2:	c84a                	sw	s2,16(sp)
    1ac4:	8da6                	mv	s11,s1
    1ac6:	c622                	sw	s0,12(sp)
        if (chessboard_move_is_irreversible(&current_board, rank, file,
    1ac8:	56d2                	lw	a3,52(sp)
    1aca:	3e89                	jal	161c <chessboard_move_is_irreversible>
    1acc:	872a                	mv	a4,a0
            chess_history_occurrences(&played_positions,
    1ace:	08e8                	addi	a0,sp,92
        if (chessboard_move_is_irreversible(&current_board, rank, file,
    1ad0:	ef15                	bnez	a4,1b0c <finish_turn.isra.0+0x1a6>
            chess_history_occurrences(&played_positions,
    1ad2:	3179                	jal	1760 <chessboard_repetition_key>
    1ad4:	100067b7          	lui	a5,0x10006
    1ad8:	862e                	mv	a2,a1
    1ada:	85aa                	mv	a1,a0
    1adc:	b2078513          	addi	a0,a5,-1248 # 10005b20 <played_positions>
    1ae0:	ce5fe0ef          	jal	7c4 <chess_history_occurrences>
                                            candidate, &next) ||
    1ae4:	02acf463          	bgeu	s9,a0,1b0c <finish_turn.isra.0+0x1a6>
    1ae8:	8bea                	mv	s7,s10
    do {
    1aea:	bf9d                	j	1a60 <finish_turn.isra.0+0xfa>
  for (int square = 0; square < 64; ++square) {
    1aec:	47f2                	lw	a5,28(sp)
    1aee:	04000713          	li	a4,64
    1af2:	0785                	addi	a5,a5,1
    1af4:	ce3e                	sw	a5,28(sp)
    1af6:	f4e79ae3          	bne	a5,a4,1a4a <finish_turn.isra.0+0xe4>
    result.has_move = find_fallback_move(&result.move);
    1afa:	54da                	lw	s1,180(sp)
    1afc:	59ba                	lw	s3,172(sp)
    1afe:	5a9a                	lw	s5,164(sp)
    1b00:	5b0a                	lw	s6,160(sp)
    1b02:	4c6a                	lw	s8,152(sp)
    1b04:	4cda                	lw	s9,148(sp)
    1b06:	4d4a                	lw	s10,144(sp)
    1b08:	895e                	mv	s2,s7
    1b0a:	b5ed                	j	19f4 <finish_turn.isra.0+0x8e>
  const alpha_beta_move move = result.move;
    1b0c:	05210623          	sb	s2,76(sp)
    1b10:	056106a3          	sb	s6,77(sp)
    1b14:	05510723          	sb	s5,78(sp)
    1b18:	4736                	lw	a4,76(sp)
    1b1a:	5a9a                	lw	s5,164(sp)
    1b1c:	5b0a                	lw	s6,160(sp)
    1b1e:	4cda                	lw	s9,148(sp)
    1b20:	4d4a                	lw	s10,144(sp)
    1b22:	c2a2                	sw	s0,68(sp)
    1b24:	c4a6                	sw	s1,72(sp)
    1b26:	dc22                	sw	s0,56(sp)
    1b28:	de26                	sw	s1,60(sp)
    1b2a:	c0ba                	sw	a4,64(sp)
  my_move = false;
    1b2c:	82018c23          	sb	zero,-1992(gp) # 100005ac <my_move>
    result.has_move = find_fallback_move(&result.move);
    1b30:	4905                	li	s2,1
      chessboard_try_generated_move(&current_board, move.from_rank,
    1b32:	4686                	lw	a3,64(sp)
    1b34:	8626                	mv	a2,s1
    1b36:	85a2                	mv	a1,s0
    1b38:	8762                	mv	a4,s8
    1b3a:	854e                	mv	a0,s3
    1b3c:	efeff0ef          	jal	123a <chessboard_try_generated_move>
  if (result.has_move &&
    1b40:	e509                	bnez	a0,1b4a <finish_turn.isra.0+0x1e4>
    1b42:	54da                	lw	s1,180(sp)
    1b44:	59ba                	lw	s3,172(sp)
    1b46:	4c6a                	lw	s8,152(sp)
    1b48:	bdd1                	j	1a1c <finish_turn.isra.0+0xb6>
    chess_history_record(&played_positions, &current_board, move, &next);
    1b4a:	5862                	lw	a6,56(sp)
    1b4c:	5772                	lw	a4,60(sp)
    1b4e:	4786                	lw	a5,64(sp)
    1b50:	86e2                	mv	a3,s8
    1b52:	85ce                	mv	a1,s3
    1b54:	1010                	addi	a2,sp,32
    1b56:	058a0513          	addi	a0,s4,88
    1b5a:	d042                	sw	a6,32(sp)
    1b5c:	d23a                	sw	a4,36(sp)
    1b5e:	d43e                	sw	a5,40(sp)
    1b60:	be7fe0ef          	jal	746 <chess_history_record>
    current_board = next;
    1b64:	4676                	lw	a2,92(sp)
    1b66:	5686                	lw	a3,96(sp)
    1b68:	5796                	lw	a5,100(sp)
    1b6a:	5726                	lw	a4,104(sp)
    move_to_play = result;
    1b6c:	05210c23          	sb	s2,88(sp)
    current_board = next;
    1b70:	5fb6                	lw	t6,108(sp)
    1b72:	5f46                	lw	t5,112(sp)
    1b74:	5ed6                	lw	t4,116(sp)
    1b76:	5e66                	lw	t3,120(sp)
    1b78:	07c15303          	lhu	t1,124(sp)
    move_to_play = result;
    1b7c:	4896                	lw	a7,68(sp)
    1b7e:	4826                	lw	a6,72(sp)
    1b80:	4536                	lw	a0,76(sp)
    1b82:	45c6                	lw	a1,80(sp)
    current_board = next;
    1b84:	02ca2a23          	sw	a2,52(s4)
    1b88:	02da2c23          	sw	a3,56(s4)
    move_to_play = result;
    1b8c:	4656                	lw	a2,84(sp)
    1b8e:	46e6                	lw	a3,88(sp)
    current_board = next;
    1b90:	02fa2e23          	sw	a5,60(s4)
    1b94:	04ea2023          	sw	a4,64(s4)
    move_ready = true;
    1b98:	4705                	li	a4,1
    current_board = next;
    1b9a:	05fa2223          	sw	t6,68(s4)
    1b9e:	05ea2423          	sw	t5,72(s4)
    1ba2:	05da2623          	sw	t4,76(s4)
    1ba6:	05ca2823          	sw	t3,80(s4)
    1baa:	046a1a23          	sh	t1,84(s4)
    move_to_play = result;
    1bae:	511a2823          	sw	a7,1296(s4)
    1bb2:	510a2a23          	sw	a6,1300(s4)
    1bb6:	50aa2c23          	sw	a0,1304(s4)
    1bba:	50ba2e23          	sw	a1,1308(s4)
    1bbe:	52ca2023          	sw	a2,1312(s4)
    1bc2:	52da2223          	sw	a3,1316(s4)
    move_ready = true;
    1bc6:	82e18023          	sb	a4,-2016(gp) # 10000594 <move_ready>
    1bca:	54da                	lw	s1,180(sp)
}
    1bcc:	50fa                	lw	ra,188(sp)
    1bce:	546a                	lw	s0,184(sp)
    move_ready = true;
    1bd0:	59ba                	lw	s3,172(sp)
    1bd2:	4c6a                	lw	s8,152(sp)
}
    1bd4:	594a                	lw	s2,176(sp)
    1bd6:	5a2a                	lw	s4,168(sp)
    1bd8:	4bfa                	lw	s7,156(sp)
    1bda:	4dba                	lw	s11,140(sp)
    1bdc:	6129                	addi	sp,sp,192
    1bde:	8082                	ret
    1be0:	d74e                	sw	s3,172(sp)
    1be2:	100069b7          	lui	s3,0x10006
    1be6:	db26                	sw	s1,180(sp)
    1be8:	cd62                	sw	s8,152(sp)
  if (result.has_move &&
    1bea:	84ee                	mv	s1,s11
    1bec:	8436                	mv	s0,a3
    1bee:	afc98993          	addi	s3,s3,-1284 # 10005afc <current_board>
    1bf2:	05c10c13          	addi	s8,sp,92
    1bf6:	bf35                	j	1b32 <finish_turn.isra.0+0x1cc>

00001bf8 <start_turn_clock>:
  if (time_seconds <= 0)
    1bf8:	0ca05163          	blez	a0,1cba <start_turn_clock+0xc2>
    gametime = time_seconds > INT_MAX / 1000 ? INT_MAX : time_seconds * 1000;
    1bfc:	0020c7b7          	lui	a5,0x20c
    1c00:	49b78793          	addi	a5,a5,1179 # 20c49b <_data_load_start+0x2072d7>
    1c04:	06a7cf63          	blt	a5,a0,1c82 <start_turn_clock+0x8a>
    1c08:	3e800793          	li	a5,1000
    1c0c:	02f50533          	mul	a0,a0,a5
  move_to_play = (alpha_beta_result){0};
    1c10:	100067b7          	lui	a5,0x10006
    1c14:	ac878793          	addi	a5,a5,-1336 # 10005ac8 <turn>
}

uint32_t estimate_max_think_time(void) {
  const uint32_t clock_remaining = gametime > 0 ? (uint32_t)gametime : 0u;
  const uint32_t reserved = RESERVE_TIME + SUBMISSION_MARGIN;
  if (clock_remaining <= reserved)
    1c18:	6705                	lui	a4,0x1
  move_to_play = (alpha_beta_result){0};
    1c1a:	5007a823          	sw	zero,1296(a5)
    1c1e:	5007aa23          	sw	zero,1300(a5)
    gametime = 0;
    1c22:	82a1aa23          	sw	a0,-1996(gp) # 100005a8 <gametime>
  move_to_play = (alpha_beta_result){0};
    1c26:	5007ac23          	sw	zero,1304(a5)
    1c2a:	5007ae23          	sw	zero,1308(a5)
    1c2e:	5207a023          	sw	zero,1312(a5)
    1c32:	5207a223          	sw	zero,1316(a5)
  last_update_gametime = now_ms;
    1c36:	82b1a823          	sw	a1,-2000(gp) # 100005a4 <last_update_gametime>
  time_moving = 0;
    1c3a:	8201a223          	sw	zero,-2012(gp) # 10000598 <time_moving>
  move_ready = false;
    1c3e:	82018023          	sb	zero,-2016(gp) # 10000594 <move_ready>
  if (clock_remaining <= reserved)
    1c42:	8ca70713          	addi	a4,a4,-1846 # 8ca <start_alpha_beta+0x88>
    1c46:	0aa75263          	bge	a4,a0,1cea <start_turn_clock+0xf2>
    return 0;

  const uint32_t usable_time = clock_remaining - reserved;
  const uint32_t moves_left = num_moves < 41 ? (uint32_t)(61 - num_moves) : 20u;
    1c4a:	8281a703          	lw	a4,-2008(gp) # 1000059c <num_moves>
  const uint32_t usable_time = clock_remaining - reserved;
    1c4e:	f3650513          	addi	a0,a0,-202
  const uint32_t moves_left = num_moves < 41 ? (uint32_t)(61 - num_moves) : 20u;
    1c52:	02800693          	li	a3,40
  const uint32_t usable_time = clock_remaining - reserved;
    1c56:	80050513          	addi	a0,a0,-2048
  const uint32_t moves_left = num_moves < 41 ? (uint32_t)(61 - num_moves) : 20u;
    1c5a:	47d1                	li	a5,20
    1c5c:	00e6c563          	blt	a3,a4,1c66 <start_turn_clock+0x6e>
    1c60:	03d00793          	li	a5,61
    1c64:	8f99                	sub	a5,a5,a4
  const uint32_t hard_ms = 3u * (usable_time / moves_left);
    1c66:	02f55533          	divu	a0,a0,a5
  return hard_ms < MAX_THINK_TIME ? hard_ms : MAX_THINK_TIME;
    1c6a:	673d                	lui	a4,0xf
    1c6c:	a6070713          	addi	a4,a4,-1440 # ea60 <_data_load_start+0x989c>
  const uint32_t hard_ms = 3u * (usable_time / moves_left);
    1c70:	00151793          	slli	a5,a0,0x1
    1c74:	97aa                	add	a5,a5,a0
  return hard_ms < MAX_THINK_TIME ? hard_ms : MAX_THINK_TIME;
    1c76:	00f77363          	bgeu	a4,a5,1c7c <start_turn_clock+0x84>
    1c7a:	87ba                	mv	a5,a4
  turn_budget_ms = estimate_max_think_time();
    1c7c:	80f1ae23          	sw	a5,-2020(gp) # 10000590 <turn_budget_ms>
}
    1c80:	8082                	ret
    gametime = 0;
    1c82:	80000537          	lui	a0,0x80000
  move_to_play = (alpha_beta_result){0};
    1c86:	100067b7          	lui	a5,0x10006
    1c8a:	ac878793          	addi	a5,a5,-1336 # 10005ac8 <turn>
    gametime = 0;
    1c8e:	157d                	addi	a0,a0,-1 # 7fffffff <_stack_top+0x6ffeffff>
    1c90:	82a1aa23          	sw	a0,-1996(gp) # 100005a8 <gametime>
  move_to_play = (alpha_beta_result){0};
    1c94:	5007a823          	sw	zero,1296(a5)
    1c98:	5007aa23          	sw	zero,1300(a5)
    1c9c:	5007ac23          	sw	zero,1304(a5)
    1ca0:	5007ae23          	sw	zero,1308(a5)
    1ca4:	5207a023          	sw	zero,1312(a5)
    1ca8:	5207a223          	sw	zero,1316(a5)
  last_update_gametime = now_ms;
    1cac:	82b1a823          	sw	a1,-2000(gp) # 100005a4 <last_update_gametime>
  time_moving = 0;
    1cb0:	8201a223          	sw	zero,-2012(gp) # 10000598 <time_moving>
  move_ready = false;
    1cb4:	82018023          	sb	zero,-2016(gp) # 10000594 <move_ready>
  if (clock_remaining <= reserved)
    1cb8:	bf49                	j	1c4a <start_turn_clock+0x52>
  move_to_play = (alpha_beta_result){0};
    1cba:	100067b7          	lui	a5,0x10006
    1cbe:	ac878793          	addi	a5,a5,-1336 # 10005ac8 <turn>
    1cc2:	5007a823          	sw	zero,1296(a5)
    1cc6:	5007aa23          	sw	zero,1300(a5)
    1cca:	5007ac23          	sw	zero,1304(a5)
    1cce:	5007ae23          	sw	zero,1308(a5)
    1cd2:	5207a023          	sw	zero,1312(a5)
    1cd6:	5207a223          	sw	zero,1316(a5)
    gametime = 0;
    1cda:	8201aa23          	sw	zero,-1996(gp) # 100005a8 <gametime>
  last_update_gametime = now_ms;
    1cde:	82b1a823          	sw	a1,-2000(gp) # 100005a4 <last_update_gametime>
  time_moving = 0;
    1ce2:	8201a223          	sw	zero,-2012(gp) # 10000598 <time_moving>
  move_ready = false;
    1ce6:	82018023          	sb	zero,-2016(gp) # 10000594 <move_ready>
    return 0;
    1cea:	4781                	li	a5,0
  turn_budget_ms = estimate_max_think_time();
    1cec:	80f1ae23          	sw	a5,-2020(gp) # 10000590 <turn_budget_ms>
}
    1cf0:	8082                	ret

00001cf2 <advance_reply_search>:
static uint32_t advance_reply_search(uint32_t now_ms) {
    1cf2:	715d                	addi	sp,sp,-80
    1cf4:	c4a2                	sw	s0,72(sp)
  if (turn.iteration_pending) {
    1cf6:	10006437          	lui	s0,0x10006
    1cfa:	ac840413          	addi	s0,s0,-1336 # 10005ac8 <turn>
    1cfe:	03044783          	lbu	a5,48(s0)
static uint32_t advance_reply_search(uint32_t now_ms) {
    1d02:	c686                	sw	ra,76(sp)
  if (turn.iteration_pending) {
    1d04:	c781                	beqz	a5,1d0c <advance_reply_search+0x1a>
    turn.iteration_started_ms = now_ms;
    1d06:	cc48                	sw	a0,28(s0)
    turn.iteration_pending = false;
    1d08:	02040823          	sb	zero,48(s0)
  turn.status = run_next_step();
    1d0c:	caffe0ef          	jal	9ba <run_next_step>
    1d10:	cc08                	sw	a0,24(s0)
static uint32_t clock_ms(void) { return (uint32_t)TIMER_TO_MS(read_time()); }
    1d12:	1f0010ef          	jal	2f02 <read_time>
    1d16:	00c59713          	slli	a4,a1,0xc
    1d1a:	01455793          	srli	a5,a0,0x14
    1d1e:	97ba                	add	a5,a5,a4
    1d20:	00c79713          	slli	a4,a5,0xc
    1d24:	00c51793          	slli	a5,a0,0xc
    1d28:	00459693          	slli	a3,a1,0x4
    1d2c:	8331                	srli	a4,a4,0xc
    1d2e:	83b1                	srli	a5,a5,0xc
    1d30:	97ba                	add	a5,a5,a4
    1d32:	00c6d713          	srli	a4,a3,0xc
    1d36:	97ba                	add	a5,a5,a4
    1d38:	01c5d713          	srli	a4,a1,0x1c
    1d3c:	97ba                	add	a5,a5,a4
    1d3e:	51eb8737          	lui	a4,0x51eb8
    1d42:	51f70713          	addi	a4,a4,1311 # 51eb851f <_stack_top+0x41ea851f>
    1d46:	02e7b733          	mulhu	a4,a5,a4
    1d4a:	c28f68b7          	lui	a7,0xc28f6
    1d4e:	8f5c3337          	lui	t1,0x8f5c3
    1d52:	c2988893          	addi	a7,a7,-983 # c28f5c29 <_stack_top+0xb28e5c29>
    1d56:	8f530313          	addi	t1,t1,-1803 # 8f5c28f5 <_stack_top+0x7f5b28f5>
    1d5a:	3e800613          	li	a2,1000
    1d5e:	4681                	li	a3,0
    1d60:	830d                	srli	a4,a4,0x3
    1d62:	00171813          	slli	a6,a4,0x1
    1d66:	983a                	add	a6,a6,a4
    1d68:	080e                	slli	a6,a6,0x3
    1d6a:	9742                	add	a4,a4,a6
    1d6c:	8f99                	sub	a5,a5,a4
    1d6e:	40f507b3          	sub	a5,a0,a5
    1d72:	00f53533          	sltu	a0,a0,a5
    1d76:	8d89                	sub	a1,a1,a0
    1d78:	02678333          	mul	t1,a5,t1
    1d7c:	031585b3          	mul	a1,a1,a7
    1d80:	0317b733          	mulhu	a4,a5,a7
    1d84:	959a                	add	a1,a1,t1
    1d86:	03178533          	mul	a0,a5,a7
    1d8a:	00e587b3          	add	a5,a1,a4
    1d8e:	01e79593          	slli	a1,a5,0x1e
    1d92:	8389                	srli	a5,a5,0x2
    1d94:	00179713          	slli	a4,a5,0x1
    1d98:	8109                	srli	a0,a0,0x2
    1d9a:	952e                	add	a0,a0,a1
    1d9c:	01f55813          	srli	a6,a0,0x1f
    1da0:	00151593          	slli	a1,a0,0x1
    1da4:	952e                	add	a0,a0,a1
    1da6:	9742                	add	a4,a4,a6
    1da8:	973e                	add	a4,a4,a5
    1daa:	00b535b3          	sltu	a1,a0,a1
    1dae:	95ba                	add	a1,a1,a4
    1db0:	01e55793          	srli	a5,a0,0x1e
    1db4:	058a                	slli	a1,a1,0x2
    1db6:	95be                	add	a1,a1,a5
    1db8:	050a                	slli	a0,a0,0x2
    1dba:	053010ef          	jal	360c <__udivdi3>
  if ((!my_move || now_ms - last_update_gametime <= turn_budget_ms) &&
    1dbe:	8381c703          	lbu	a4,-1992(gp) # 100005ac <my_move>
static uint32_t clock_ms(void) { return (uint32_t)TIMER_TO_MS(read_time()); }
    1dc2:	87aa                	mv	a5,a0
  if ((!my_move || now_ms - last_update_gametime <= turn_budget_ms) &&
    1dc4:	cb09                	beqz	a4,1dd6 <advance_reply_search+0xe4>
    1dc6:	8301a703          	lw	a4,-2000(gp) # 100005a4 <last_update_gametime>
    1dca:	81c1a683          	lw	a3,-2020(gp) # 10000590 <turn_budget_ms>
    1dce:	40e50733          	sub	a4,a0,a4
    1dd2:	00e6ec63          	bltu	a3,a4,1dea <advance_reply_search+0xf8>
      get_alpha_beta_result(&result) && result.depth > turn.best.depth) {
    1dd6:	0808                	addi	a0,sp,16
    1dd8:	c63e                	sw	a5,12(sp)
    1dda:	ba7fe0ef          	jal	980 <get_alpha_beta_result>
  if ((!my_move || now_ms - last_update_gametime <= turn_budget_ms) &&
    1dde:	47b2                	lw	a5,12(sp)
    1de0:	c509                	beqz	a0,1dea <advance_reply_search+0xf8>
      get_alpha_beta_result(&result) && result.depth > turn.best.depth) {
    1de2:	5702                	lw	a4,32(sp)
    1de4:	4814                	lw	a3,16(s0)
    1de6:	00e6c763          	blt	a3,a4,1df4 <advance_reply_search+0x102>
}
    1dea:	40b6                	lw	ra,76(sp)
    1dec:	4426                	lw	s0,72(sp)
    1dee:	853e                	mv	a0,a5
    1df0:	6161                	addi	sp,sp,80
    1df2:	8082                	ret
    record_iteration(result, now_ms);
    1df4:	46c2                	lw	a3,16(sp)
    1df6:	4862                	lw	a6,24(sp)
    1df8:	4572                	lw	a0,28(sp)
    1dfa:	5592                	lw	a1,36(sp)
    1dfc:	dc3a                	sw	a4,56(sp)
    1dfe:	4752                	lw	a4,20(sp)
  const bool stable = turn.best.has_move && result.has_move &&
    1e00:	01444603          	lbu	a2,20(s0)
    1e04:	d436                	sw	a3,40(sp)
    1e06:	d63a                	sw	a4,44(sp)
    1e08:	d842                	sw	a6,48(sp)
    1e0a:	da2a                	sw	a0,52(sp)
    1e0c:	de2e                	sw	a1,60(sp)
    1e0e:	ce39                	beqz	a2,1e6c <advance_reply_search+0x17a>
    1e10:	02414603          	lbu	a2,36(sp)
    1e14:	ce21                	beqz	a2,1e6c <advance_reply_search+0x17a>
  return a.from_rank == b.from_rank && a.from_file == b.from_file &&
    1e16:	00442803          	lw	a6,4(s0)
    1e1a:	4008                	lw	a0,0(s0)
  return a.rank == b.rank && a.file == b.file && a.promotion == b.promotion;
    1e1c:	00840583          	lb	a1,8(s0)
    1e20:	01810303          	lb	t1,24(sp)
    1e24:	00940603          	lb	a2,9(s0)
    1e28:	01910883          	lb	a7,25(sp)
  return a.from_rank == b.from_rank && a.from_file == b.from_file &&
    1e2c:	8d15                	sub	a0,a0,a3
    1e2e:	40e806b3          	sub	a3,a6,a4
  return a.rank == b.rank && a.file == b.file && a.promotion == b.promotion;
    1e32:	00a44703          	lbu	a4,10(s0)
    1e36:	01a14803          	lbu	a6,26(sp)
  return a.from_rank == b.from_rank && a.from_file == b.from_file &&
    1e3a:	0016b693          	seqz	a3,a3
    1e3e:	00153513          	seqz	a0,a0
  return a.rank == b.rank && a.file == b.file && a.promotion == b.promotion;
    1e42:	406585b3          	sub	a1,a1,t1
  return a.from_rank == b.from_rank && a.from_file == b.from_file &&
    1e46:	8d75                	and	a0,a0,a3
  return a.rank == b.rank && a.file == b.file && a.promotion == b.promotion;
    1e48:	0015b593          	seqz	a1,a1
    1e4c:	411606b3          	sub	a3,a2,a7
    1e50:	0016b693          	seqz	a3,a3
    1e54:	00a5f633          	and	a2,a1,a0
    1e58:	41070733          	sub	a4,a4,a6
    1e5c:	8ef1                	and	a3,a3,a2
    1e5e:	00173713          	seqz	a4,a4
    1e62:	8f75                	and	a4,a4,a3
    1e64:	c701                	beqz	a4,1e6c <advance_reply_search+0x17a>
  turn.stable_depths = stable ? turn.stable_depths + 1u : 1u;
    1e66:	5458                	lw	a4,44(s0)
    1e68:	0705                	addi	a4,a4,1
    1e6a:	a011                	j	1e6e <advance_reply_search+0x17c>
    1e6c:	4705                	li	a4,1
    1e6e:	d458                	sw	a4,44(s0)
  turn.iteration_ms[0] = now_ms - turn.iteration_started_ms;
    1e70:	4c58                	lw	a4,28(s0)
  turn.iteration_ms[1] = turn.iteration_ms[0];
    1e72:	02042e83          	lw	t4,32(s0)
  turn.iteration_ms[2] = turn.iteration_ms[1];
    1e76:	02442e03          	lw	t3,36(s0)
  turn.best = result;
    1e7a:	5552                	lw	a0,52(sp)
    1e7c:	5322                	lw	t1,40(sp)
    1e7e:	58b2                	lw	a7,44(sp)
    1e80:	5842                	lw	a6,48(sp)
    1e82:	55e2                	lw	a1,56(sp)
    1e84:	5672                	lw	a2,60(sp)
  turn.iteration_ms[0] = now_ms - turn.iteration_started_ms;
    1e86:	40e78733          	sub	a4,a5,a4
  turn.iteration_pending = true;
    1e8a:	4685                	li	a3,1
  turn.best = result;
    1e8c:	c448                	sw	a0,12(s0)
}
    1e8e:	40b6                	lw	ra,76(sp)
  turn.iteration_ms[0] = now_ms - turn.iteration_started_ms;
    1e90:	d018                	sw	a4,32(s0)
  turn.iteration_ms[1] = turn.iteration_ms[0];
    1e92:	03d42223          	sw	t4,36(s0)
  turn.iteration_ms[2] = turn.iteration_ms[1];
    1e96:	03c42423          	sw	t3,40(s0)
  turn.best = result;
    1e9a:	00642023          	sw	t1,0(s0)
    1e9e:	01142223          	sw	a7,4(s0)
    1ea2:	01042423          	sw	a6,8(s0)
    1ea6:	c80c                	sw	a1,16(s0)
    1ea8:	c850                	sw	a2,20(s0)
  turn.iteration_pending = true;
    1eaa:	02d40823          	sb	a3,48(s0)
}
    1eae:	4426                	lw	s0,72(sp)
    1eb0:	853e                	mv	a0,a5
    1eb2:	6161                	addi	sp,sp,80
    1eb4:	8082                	ret

00001eb6 <ponder.part.0>:
  switch (pondering) {
    1eb6:	8181a783          	lw	a5,-2024(gp) # 1000058c <pondering>
void ponder(void) {
    1eba:	ad010113          	addi	sp,sp,-1328
    1ebe:	52112623          	sw	ra,1324(sp)
  switch (pondering) {
    1ec2:	4705                	li	a4,1
    1ec4:	12e78763          	beq	a5,a4,1ff2 <ponder.part.0+0x13c>
    1ec8:	4689                	li	a3,2
    1eca:	06d78263          	beq	a5,a3,1f2e <ponder.part.0+0x78>
    1ece:	ebb9                	bnez	a5,1f24 <ponder.part.0+0x6e>
    pondering = start_alpha_beta_with_history(current_board,
    1ed0:	10006637          	lui	a2,0x10006
    1ed4:	ac860613          	addi	a2,a2,-1336 # 10005ac8 <turn>
    1ed8:	03462f83          	lw	t6,52(a2)
    1edc:	03862f03          	lw	t5,56(a2)
    1ee0:	03c62e83          	lw	t4,60(a2)
    1ee4:	04062e03          	lw	t3,64(a2)
    1ee8:	04462303          	lw	t1,68(a2)
    1eec:	04862883          	lw	a7,72(a2)
    1ef0:	4674                	lw	a3,76(a2)
    1ef2:	4a38                	lw	a4,80(a2)
    1ef4:	05465783          	lhu	a5,84(a2)
    1ef8:	4591                	li	a1,4
    1efa:	05860613          	addi	a2,a2,88
    1efe:	1008                	addi	a0,sp,32
    1f00:	d07e                	sw	t6,32(sp)
    1f02:	d27a                	sw	t5,36(sp)
    1f04:	d476                	sw	t4,40(sp)
    1f06:	d672                	sw	t3,44(sp)
    1f08:	d81a                	sw	t1,48(sp)
    1f0a:	da46                	sw	a7,52(sp)
    1f0c:	dc36                	sw	a3,56(sp)
    1f0e:	de3a                	sw	a4,60(sp)
    1f10:	04f11023          	sh	a5,64(sp)
    1f14:	9bbfe0ef          	jal	8ce <start_alpha_beta_with_history>
                    : PONDER_STOPPED;
    1f18:	00153513          	seqz	a0,a0
    1f1c:	0506                	slli	a0,a0,0x1
    1f1e:	0505                	addi	a0,a0,1
    pondering = start_alpha_beta_with_history(current_board,
    1f20:	80a1ac23          	sw	a0,-2024(gp) # 1000058c <pondering>
}
    1f24:	52c12083          	lw	ra,1324(sp)
    1f28:	53010113          	addi	sp,sp,1328
    1f2c:	8082                	ret
    if (turn.status == ALPHA_BETA_RUNNING)
    1f2e:	100067b7          	lui	a5,0x10006
    1f32:	ae07a783          	lw	a5,-1312(a5) # 10005ae0 <turn+0x18>
    1f36:	fee797e3          	bne	a5,a4,1f24 <ponder.part.0+0x6e>
static uint32_t clock_ms(void) { return (uint32_t)TIMER_TO_MS(read_time()); }
    1f3a:	7c9000ef          	jal	2f02 <read_time>
    1f3e:	00c59713          	slli	a4,a1,0xc
    1f42:	01455793          	srli	a5,a0,0x14
    1f46:	97ba                	add	a5,a5,a4
    1f48:	00c79713          	slli	a4,a5,0xc
    1f4c:	00c51793          	slli	a5,a0,0xc
    1f50:	00459693          	slli	a3,a1,0x4
    1f54:	8331                	srli	a4,a4,0xc
    1f56:	83b1                	srli	a5,a5,0xc
    1f58:	97ba                	add	a5,a5,a4
    1f5a:	00c6d713          	srli	a4,a3,0xc
    1f5e:	97ba                	add	a5,a5,a4
    1f60:	01c5d713          	srli	a4,a1,0x1c
    1f64:	97ba                	add	a5,a5,a4
    1f66:	51eb8737          	lui	a4,0x51eb8
    1f6a:	51f70713          	addi	a4,a4,1311 # 51eb851f <_stack_top+0x41ea851f>
    1f6e:	02e7b733          	mulhu	a4,a5,a4
    1f72:	c28f68b7          	lui	a7,0xc28f6
    1f76:	8f5c3337          	lui	t1,0x8f5c3
    1f7a:	c2988893          	addi	a7,a7,-983 # c28f5c29 <_stack_top+0xb28e5c29>
    1f7e:	8f530313          	addi	t1,t1,-1803 # 8f5c28f5 <_stack_top+0x7f5b28f5>
    1f82:	3e800613          	li	a2,1000
    1f86:	4681                	li	a3,0
    1f88:	830d                	srli	a4,a4,0x3
    1f8a:	00171813          	slli	a6,a4,0x1
    1f8e:	983a                	add	a6,a6,a4
    1f90:	080e                	slli	a6,a6,0x3
    1f92:	9742                	add	a4,a4,a6
    1f94:	8f99                	sub	a5,a5,a4
    1f96:	40f507b3          	sub	a5,a0,a5
    1f9a:	00f53533          	sltu	a0,a0,a5
    1f9e:	40a58733          	sub	a4,a1,a0
    1fa2:	02678333          	mul	t1,a5,t1
    1fa6:	03170733          	mul	a4,a4,a7
    1faa:	0317b5b3          	mulhu	a1,a5,a7
    1fae:	971a                	add	a4,a4,t1
    1fb0:	03178533          	mul	a0,a5,a7
    1fb4:	00b707b3          	add	a5,a4,a1
    1fb8:	01e79713          	slli	a4,a5,0x1e
    1fbc:	8389                	srli	a5,a5,0x2
    1fbe:	00179593          	slli	a1,a5,0x1
    1fc2:	8109                	srli	a0,a0,0x2
    1fc4:	953a                	add	a0,a0,a4
    1fc6:	01f55813          	srli	a6,a0,0x1f
    1fca:	00151713          	slli	a4,a0,0x1
    1fce:	953a                	add	a0,a0,a4
    1fd0:	95c2                	add	a1,a1,a6
    1fd2:	95be                	add	a1,a1,a5
    1fd4:	00e537b3          	sltu	a5,a0,a4
    1fd8:	97ae                	add	a5,a5,a1
    1fda:	078a                	slli	a5,a5,0x2
    1fdc:	01e55593          	srli	a1,a0,0x1e
    1fe0:	95be                	add	a1,a1,a5
    1fe2:	050a                	slli	a0,a0,0x2
    1fe4:	628010ef          	jal	360c <__udivdi3>
}
    1fe8:	52c12083          	lw	ra,1324(sp)
    1fec:	53010113          	addi	sp,sp,1328
      advance_reply_search(clock_ms());
    1ff0:	b309                	j	1cf2 <advance_reply_search>
    const alpha_beta_status status = run_next_step();
    1ff2:	c63e                	sw	a5,12(sp)
    1ff4:	9c7fe0ef          	jal	9ba <run_next_step>
    if (status == ALPHA_BETA_RUNNING)
    1ff8:	47b2                	lw	a5,12(sp)
    1ffa:	f2f505e3          	beq	a0,a5,1f24 <ponder.part.0+0x6e>
    pondering = PONDER_STOPPED;
    1ffe:	470d                	li	a4,3
    if (get_alpha_beta_result(&prediction) && prediction.has_move &&
    2000:	0888                	addi	a0,sp,80
    pondering = PONDER_STOPPED;
    2002:	80e1ac23          	sw	a4,-2024(gp) # 1000058c <pondering>
    if (get_alpha_beta_result(&prediction) && prediction.has_move &&
    2006:	97bfe0ef          	jal	980 <get_alpha_beta_result>
    200a:	dd09                	beqz	a0,1f24 <ponder.part.0+0x6e>
    200c:	06414703          	lbu	a4,100(sp)
    2010:	f0070ae3          	beqz	a4,1f24 <ponder.part.0+0x6e>
        chessboard_try_generated_move(&current_board, prediction.move.from_rank,
    2014:	46e6                	lw	a3,88(sp)
    2016:	4656                	lw	a2,84(sp)
    2018:	45c6                	lw	a1,80(sp)
    201a:	100068b7          	lui	a7,0x10006
    201e:	ac888893          	addi	a7,a7,-1336 # 10005ac8 <turn>
    2022:	100067b7          	lui	a5,0x10006
    2026:	52888713          	addi	a4,a7,1320
    202a:	afc78513          	addi	a0,a5,-1284 # 10005afc <current_board>
    202e:	a0cff0ef          	jal	123a <chessboard_try_generated_move>
    if (get_alpha_beta_result(&prediction) && prediction.has_move &&
    2032:	100067b7          	lui	a5,0x10006
    2036:	ff078713          	addi	a4,a5,-16 # 10005ff0 <ponder_board>
    203a:	100067b7          	lui	a5,0x10006
    203e:	ac878893          	addi	a7,a5,-1336 # 10005ac8 <turn>
    2042:	47b2                	lw	a5,12(sp)
    2044:	ee0500e3          	beqz	a0,1f24 <ponder.part.0+0x6e>
    2048:	52812423          	sw	s0,1320(sp)
      chess_history predicted_positions = played_positions;
    204c:	10b0                	addi	a2,sp,104
    204e:	05888693          	addi	a3,a7,88
    2052:	50888593          	addi	a1,a7,1288
    2056:	0006ae83          	lw	t4,0(a3)
    205a:	0046ae03          	lw	t3,4(a3)
    205e:	0086a303          	lw	t1,8(a3)
    2062:	46c8                	lw	a0,12(a3)
    2064:	01d62023          	sw	t4,0(a2)
    2068:	01c62223          	sw	t3,4(a2)
    206c:	00662423          	sw	t1,8(a2)
    2070:	c648                	sw	a0,12(a2)
    2072:	06c1                	addi	a3,a3,16
    2074:	0641                	addi	a2,a2,16
    2076:	feb690e3          	bne	a3,a1,2056 <ponder.part.0+0x1a0>
    207a:	0006af03          	lw	t5,0(a3)
    207e:	42c8                	lw	a0,4(a3)
      chess_history_record(&predicted_positions, &current_board,
    2080:	4ec6                	lw	t4,80(sp)
    2082:	4e56                	lw	t3,84(sp)
    2084:	4366                	lw	t1,88(sp)
    2086:	c63e                	sw	a5,12(sp)
    2088:	100067b7          	lui	a5,0x10006
      chess_history predicted_positions = played_positions;
    208c:	01e62023          	sw	t5,0(a2)
    2090:	c248                	sw	a0,4(a2)
      chess_history_record(&predicted_positions, &current_board,
    2092:	afc78593          	addi	a1,a5,-1284 # 10005afc <current_board>
    2096:	86ba                	mv	a3,a4
    2098:	0810                	addi	a2,sp,16
    209a:	10a8                	addi	a0,sp,104
    209c:	c876                	sw	t4,16(sp)
    209e:	ca72                	sw	t3,20(sp)
    20a0:	cc1a                	sw	t1,24(sp)
      start_alpha_beta_with_history(board, GAME_MAX_SEARCH_DEPTH, history);
    20a2:	10006437          	lui	s0,0x10006
      chess_history_record(&predicted_positions, &current_board,
    20a6:	ea0fe0ef          	jal	746 <chess_history_record>
      start_alpha_beta_with_history(board, GAME_MAX_SEARCH_DEPTH, history);
    20aa:	ac840893          	addi	a7,s0,-1336 # 10005ac8 <turn>
    20ae:	5288a583          	lw	a1,1320(a7)
    20b2:	52c8a283          	lw	t0,1324(a7)
    20b6:	5308af83          	lw	t6,1328(a7)
    20ba:	5348af03          	lw	t5,1332(a7)
    20be:	5388ae83          	lw	t4,1336(a7)
    20c2:	53c8ae03          	lw	t3,1340(a7)
    20c6:	5408a303          	lw	t1,1344(a7)
    20ca:	5448a683          	lw	a3,1348(a7)
    20ce:	5488d703          	lhu	a4,1352(a7)
    20d2:	10b0                	addi	a2,sp,104
    20d4:	d02e                	sw	a1,32(sp)
    20d6:	1008                	addi	a0,sp,32
    20d8:	02000593          	li	a1,32
    20dc:	d216                	sw	t0,36(sp)
    20de:	d47e                	sw	t6,40(sp)
    20e0:	d67a                	sw	t5,44(sp)
    20e2:	d876                	sw	t4,48(sp)
    20e4:	da72                	sw	t3,52(sp)
    20e6:	dc1a                	sw	t1,56(sp)
    20e8:	de36                	sw	a3,60(sp)
    20ea:	04e11023          	sh	a4,64(sp)
    20ee:	fe0fe0ef          	jal	8ce <start_alpha_beta_with_history>
  turn.status = started ? ALPHA_BETA_RUNNING : ALPHA_BETA_ERROR;
    20f2:	ac840893          	addi	a7,s0,-1336
    20f6:	478d                	li	a5,3
    20f8:	c509                	beqz	a0,2102 <ponder.part.0+0x24c>
        pondering = PONDER_REPLY;
    20fa:	47b2                	lw	a5,12(sp)
    20fc:	4709                	li	a4,2
    20fe:	80e1ac23          	sw	a4,-2024(gp) # 1000058c <pondering>
    2102:	52812403          	lw	s0,1320(sp)
    2106:	00f8ac23          	sw	a5,24(a7)
    210a:	02a88823          	sb	a0,48(a7)
    210e:	bd19                	j	1f24 <ponder.part.0+0x6e>

00002110 <update_game_state>:
  if (!game_started || my_move || (unsigned)om.piece_rank_to >= 8u ||
    2110:	82c1c783          	lbu	a5,-2004(gp) # 100005a0 <game_started>
    2114:	c3a1                	beqz	a5,2154 <update_game_state+0x44>
void update_game_state(opponent_move om, int time, uint8_t promotion) {
    2116:	7135                	addi	sp,sp,-160
    2118:	cd22                	sw	s0,152(sp)
    211a:	cb26                	sw	s1,148(sp)
    211c:	4140                	lw	s0,4(a0)
    211e:	4104                	lw	s1,0(a0)
    2120:	4518                	lw	a4,8(a0)
    2122:	4554                	lw	a3,12(a0)
  if (!game_started || my_move || (unsigned)om.piece_rank_to >= 8u ||
    2124:	0084e7b3          	or	a5,s1,s0
    2128:	8fd9                	or	a5,a5,a4
void update_game_state(opponent_move om, int time, uint8_t promotion) {
    212a:	c15a                	sw	s6,128(sp)
    212c:	8b3a                	mv	s6,a4
      (unsigned)om.piece_file_to >= 8u || (unsigned)om.piece_rank_from >= 8u ||
    212e:	8381c703          	lbu	a4,-1992(gp) # 100005ac <my_move>
  if (!game_started || my_move || (unsigned)om.piece_rank_to >= 8u ||
    2132:	8fd5                	or	a5,a5,a3
    2134:	0087b793          	sltiu	a5,a5,8
    2138:	0017b793          	seqz	a5,a5
void update_game_state(opponent_move om, int time, uint8_t promotion) {
    213c:	dede                	sw	s7,124(sp)
    213e:	cf06                	sw	ra,156(sp)
      (unsigned)om.piece_file_to >= 8u || (unsigned)om.piece_rank_from >= 8u ||
    2140:	8fd9                	or	a5,a5,a4
    2142:	8bb6                	mv	s7,a3
    2144:	cb89                	beqz	a5,2156 <update_game_state+0x46>
}
    2146:	40fa                	lw	ra,156(sp)
    2148:	446a                	lw	s0,152(sp)
    214a:	44da                	lw	s1,148(sp)
    214c:	4b0a                	lw	s6,128(sp)
    214e:	5bf6                	lw	s7,124(sp)
    2150:	610d                	addi	sp,sp,160
    2152:	8082                	ret
    2154:	8082                	ret
static uint32_t clock_ms(void) { return (uint32_t)TIMER_TO_MS(read_time()); }
    2156:	c94a                	sw	s2,144(sp)
    2158:	c74e                	sw	s3,140(sp)
    215a:	c552                	sw	s4,136(sp)
    215c:	c356                	sw	s5,132(sp)
    215e:	dce2                	sw	s8,120(sp)
    2160:	dae6                	sw	s9,116(sp)
    2162:	d8ea                	sw	s10,112(sp)
    2164:	d6ee                	sw	s11,108(sp)
    2166:	c232                	sw	a2,4(sp)
    2168:	8dae                	mv	s11,a1
    216a:	599000ef          	jal	2f02 <read_time>
      .promotion = promotion & CHESS_TYPE_MASK,
    216e:	4612                	lw	a2,4(sp)
    2170:	100067b7          	lui	a5,0x10006
      .rank = (int8_t)om.piece_rank_to,
    2174:	018b1913          	slli	s2,s6,0x18
      .file = (int8_t)om.piece_file_to,
    2178:	018b9a13          	slli	s4,s7,0x18
  struct chess_move candidate = {(int8_t)rank, (int8_t)file, CHESS_EMPTY};
    217c:	01849813          	slli	a6,s1,0x18
    2180:	01841893          	slli	a7,s0,0x18
    2184:	10006737          	lui	a4,0x10006
    2188:	afc78993          	addi	s3,a5,-1284 # 10005afc <current_board>
static uint32_t clock_ms(void) { return (uint32_t)TIMER_TO_MS(read_time()); }
    218c:	8caa                	mv	s9,a0
    218e:	8d2e                	mv	s10,a1
      .rank = (int8_t)om.piece_rank_to,
    2190:	41895913          	srai	s2,s2,0x18
      .file = (int8_t)om.piece_file_to,
    2194:	418a5a13          	srai	s4,s4,0x18
  struct chess_move candidate = {(int8_t)rank, (int8_t)file, CHESS_EMPTY};
    2198:	41885813          	srai	a6,a6,0x18
    219c:	4188d893          	srai	a7,a7,0x18
      .promotion = promotion & CHESS_TYPE_MASK,
    21a0:	00767a93          	andi	s5,a2,7
  struct chess_move candidate = {(int8_t)rank, (int8_t)file, CHESS_EMPTY};
    21a4:	ac870c13          	addi	s8,a4,-1336 # 10005ac8 <turn>
    21a8:	4781                	li	a5,0
    candidate = get_new_move(&current_board, rank, file, candidate.rank,
    21aa:	8746                	mv	a4,a7
    21ac:	86c2                	mv	a3,a6
    21ae:	8622                	mv	a2,s0
    21b0:	85a6                	mv	a1,s1
    21b2:	854e                	mv	a0,s3
    21b4:	b35fe0ef          	jal	ce8 <get_new_move>
    21b8:	00855793          	srli	a5,a0,0x8
    21bc:	01879893          	slli	a7,a5,0x18
    21c0:	01851813          	slli	a6,a0,0x18
    21c4:	4188d893          	srai	a7,a7,0x18
    21c8:	41885813          	srai	a6,a6,0x18
    21cc:	01055613          	srli	a2,a0,0x10
  return a.rank == b.rank && a.file == b.file && a.promotion == b.promotion;
    21d0:	411a06b3          	sub	a3,s4,a7
    21d4:	41090733          	sub	a4,s2,a6
    21d8:	00173713          	seqz	a4,a4
    candidate = get_new_move(&current_board, rank, file, candidate.rank,
    21dc:	02f106a3          	sb	a5,45(sp)
  return a.rank == b.rank && a.file == b.file && a.promotion == b.promotion;
    21e0:	0016b693          	seqz	a3,a3
    candidate = get_new_move(&current_board, rank, file, candidate.rank,
    21e4:	0ff67793          	zext.b	a5,a2
  return a.rank == b.rank && a.file == b.file && a.promotion == b.promotion;
    21e8:	8ef9                	and	a3,a3,a4
    21ea:	40fa8733          	sub	a4,s5,a5
    21ee:	00173713          	seqz	a4,a4
    candidate = get_new_move(&current_board, rank, file, candidate.rank,
    21f2:	02a10623          	sb	a0,44(sp)
    21f6:	02c10723          	sb	a2,46(sp)
  return a.rank == b.rank && a.file == b.file && a.promotion == b.promotion;
    21fa:	8f75                	and	a4,a4,a3
    21fc:	ef01                	bnez	a4,2214 <update_game_state+0x104>
  } while (candidate.rank >= 0);
    21fe:	fa0856e3          	bgez	a6,21aa <update_game_state+0x9a>
    2202:	494a                	lw	s2,144(sp)
    2204:	49ba                	lw	s3,140(sp)
    2206:	4a2a                	lw	s4,136(sp)
    2208:	4a9a                	lw	s5,132(sp)
    220a:	5c66                	lw	s8,120(sp)
    220c:	5cd6                	lw	s9,116(sp)
    220e:	5d46                	lw	s10,112(sp)
    2210:	5db6                	lw	s11,108(sp)
    2212:	bf15                	j	2146 <update_game_state+0x36>
        chessboard_try_generated_move(&current_board, rank, file, candidate,
    2214:	56b2                	lw	a3,44(sp)
    2216:	1878                	addi	a4,sp,60
    2218:	8622                	mv	a2,s0
    221a:	85a6                	mv	a1,s1
    221c:	854e                	mv	a0,s3
    221e:	c642                	sw	a6,12(sp)
    2220:	c446                	sw	a7,8(sp)
    2222:	c23e                	sw	a5,4(sp)
    2224:	816ff0ef          	jal	123a <chessboard_try_generated_move>
    if (same_destination(candidate, wanted) &&
    2228:	4792                	lw	a5,4(sp)
    222a:	48a2                	lw	a7,8(sp)
    222c:	4832                	lw	a6,12(sp)
    222e:	dd35                	beqz	a0,21aa <update_game_state+0x9a>
static uint32_t clock_ms(void) { return (uint32_t)TIMER_TO_MS(read_time()); }
    2230:	00cd1693          	slli	a3,s10,0xc
    2234:	014cd713          	srli	a4,s9,0x14
    2238:	9736                	add	a4,a4,a3
    223a:	00c71693          	slli	a3,a4,0xc
    223e:	00cc9713          	slli	a4,s9,0xc
    2242:	82b1                	srli	a3,a3,0xc
    2244:	004d1613          	slli	a2,s10,0x4
    2248:	8331                	srli	a4,a4,0xc
    224a:	9736                	add	a4,a4,a3
    224c:	00c65693          	srli	a3,a2,0xc
    2250:	9736                	add	a4,a4,a3
    2252:	51eb85b7          	lui	a1,0x51eb8
    2256:	01cd5693          	srli	a3,s10,0x1c
    225a:	9736                	add	a4,a4,a3
    225c:	51f58593          	addi	a1,a1,1311 # 51eb851f <_stack_top+0x41ea851f>
    2260:	02b735b3          	mulhu	a1,a4,a1
    2264:	c28f6337          	lui	t1,0xc28f6
    2268:	8f5c3e37          	lui	t3,0x8f5c3
    226c:	c2930313          	addi	t1,t1,-983 # c28f5c29 <_stack_top+0xb28e5c29>
    2270:	8f5e0e13          	addi	t3,t3,-1803 # 8f5c28f5 <_stack_top+0x7f5b28f5>
    2274:	3e800613          	li	a2,1000
    2278:	4681                	li	a3,0
    227a:	818d                	srli	a1,a1,0x3
    227c:	00159513          	slli	a0,a1,0x1
    2280:	952e                	add	a0,a0,a1
    2282:	050e                	slli	a0,a0,0x3
    2284:	95aa                	add	a1,a1,a0
    2286:	8f0d                	sub	a4,a4,a1
    2288:	40ec85b3          	sub	a1,s9,a4
    228c:	00bcb733          	sltu	a4,s9,a1
    2290:	40ed0733          	sub	a4,s10,a4
    2294:	03c58e33          	mul	t3,a1,t3
    2298:	02670733          	mul	a4,a4,t1
    229c:	0265b533          	mulhu	a0,a1,t1
    22a0:	9772                	add	a4,a4,t3
    22a2:	026585b3          	mul	a1,a1,t1
    22a6:	972a                	add	a4,a4,a0
    22a8:	01e71313          	slli	t1,a4,0x1e
    22ac:	8309                	srli	a4,a4,0x2
    22ae:	00171513          	slli	a0,a4,0x1
    22b2:	8189                	srli	a1,a1,0x2
    22b4:	959a                	add	a1,a1,t1
    22b6:	01f5d313          	srli	t1,a1,0x1f
    22ba:	951a                	add	a0,a0,t1
    22bc:	00e50333          	add	t1,a0,a4
    22c0:	00159713          	slli	a4,a1,0x1
    22c4:	00b70533          	add	a0,a4,a1
    22c8:	00e53733          	sltu	a4,a0,a4
    22cc:	971a                	add	a4,a4,t1
    22ce:	070a                	slli	a4,a4,0x2
    22d0:	01e55593          	srli	a1,a0,0x1e
    22d4:	95ba                	add	a1,a1,a4
    22d6:	050a                	slli	a0,a0,0x2
    22d8:	334010ef          	jal	360c <__udivdi3>
      const alpha_beta_move accepted = {
    22dc:	4832                	lw	a6,12(sp)
    22de:	48a2                	lw	a7,8(sp)
    22e0:	4792                	lw	a5,4(sp)
    22e2:	03010c23          	sb	a6,56(sp)
    22e6:	03110ca3          	sb	a7,57(sp)
    22ea:	02f10d23          	sb	a5,58(sp)
      chess_history_record(&played_positions, &current_board, accepted, &next);
    22ee:	57e2                	lw	a5,56(sp)
    22f0:	1874                	addi	a3,sp,60
    22f2:	0810                	addi	a2,sp,16
    22f4:	85ce                	mv	a1,s3
static uint32_t clock_ms(void) { return (uint32_t)TIMER_TO_MS(read_time()); }
    22f6:	8a2a                	mv	s4,a0
      chess_history_record(&played_positions, &current_board, accepted, &next);
    22f8:	058c0513          	addi	a0,s8,88
    22fc:	ca22                	sw	s0,20(sp)
    22fe:	cc3e                	sw	a5,24(sp)
    2300:	c826                	sw	s1,16(sp)
    2302:	c44fe0ef          	jal	746 <chess_history_record>
      current_board = next;
    2306:	56f2                	lw	a3,60(sp)
      ++num_moves;
    2308:	8281a783          	lw	a5,-2008(gp) # 1000059c <num_moves>
      current_board = next;
    230c:	4e86                	lw	t4,64(sp)
    230e:	4e16                	lw	t3,68(sp)
    2310:	4326                	lw	t1,72(sp)
    2312:	48b6                	lw	a7,76(sp)
    2314:	4846                	lw	a6,80(sp)
    2316:	4556                	lw	a0,84(sp)
    2318:	45e6                	lw	a1,88(sp)
    231a:	05c15603          	lhu	a2,92(sp)
      last_move = om;
    231e:	548c2823          	sw	s0,1360(s8)
      current_board = next;
    2322:	02dc2a23          	sw	a3,52(s8)
         current_board.ep == ponder_board.ep &&
    2326:	8181a683          	lw	a3,-2024(gp) # 1000058c <pondering>
      ++num_moves;
    232a:	0785                	addi	a5,a5,1
    232c:	82f1a423          	sw	a5,-2008(gp) # 1000059c <num_moves>
      last_move = om;
    2330:	549c2623          	sw	s1,1356(s8)
    2334:	556c2a23          	sw	s6,1364(s8)
    2338:	557c2c23          	sw	s7,1368(s8)
      current_board = next;
    233c:	03dc2c23          	sw	t4,56(s8)
    2340:	03cc2e23          	sw	t3,60(s8)
    2344:	046c2023          	sw	t1,64(s8)
    2348:	051c2223          	sw	a7,68(s8)
    234c:	050c2423          	sw	a6,72(s8)
    2350:	04ac2623          	sw	a0,76(s8)
    2354:	04bc2823          	sw	a1,80(s8)
    2358:	04cc1a23          	sh	a2,84(s8)
         current_board.ep == ponder_board.ep &&
    235c:	4789                	li	a5,2
    235e:	04f68763          	beq	a3,a5,23ac <update_game_state+0x29c>
  cancel_alpha_beta();
    2362:	c8afe0ef          	jal	7ec <cancel_alpha_beta>
  turn = (turn_search){0};
    2366:	000c2023          	sw	zero,0(s8)
    236a:	000c2223          	sw	zero,4(s8)
    236e:	000c2423          	sw	zero,8(s8)
    2372:	000c2623          	sw	zero,12(s8)
    2376:	000c2823          	sw	zero,16(s8)
    237a:	000c2a23          	sw	zero,20(s8)
    237e:	000c2c23          	sw	zero,24(s8)
    2382:	000c2e23          	sw	zero,28(s8)
    2386:	020c2023          	sw	zero,32(s8)
    238a:	020c2223          	sw	zero,36(s8)
    238e:	020c2423          	sw	zero,40(s8)
    2392:	020c2623          	sw	zero,44(s8)
    2396:	020c2823          	sw	zero,48(s8)
      start_turn_clock(time, received_ms);
    239a:	85d2                	mv	a1,s4
    239c:	856e                	mv	a0,s11
      pondering = PONDER_IDLE;
    239e:	8001ac23          	sw	zero,-2024(gp) # 1000058c <pondering>
      start_turn_clock(time, received_ms);
    23a2:	3899                	jal	1bf8 <start_turn_clock>
      my_move = true;
    23a4:	4785                	li	a5,1
    23a6:	82f18c23          	sb	a5,-1992(gp) # 100005ac <my_move>
      return;
    23aa:	bda1                	j	2202 <update_game_state+0xf2>
  return pondering == PONDER_REPLY &&
    23ac:	018c2703          	lw	a4,24(s8)
    23b0:	478d                	li	a5,3
    23b2:	02f70763          	beq	a4,a5,23e0 <update_game_state+0x2d0>
         (turn.status != ALPHA_BETA_ERROR || turn.best.depth > 0) &&
    23b6:	054c4703          	lbu	a4,84(s8)
    23ba:	548c4783          	lbu	a5,1352(s8)
    23be:	faf712e3          	bne	a4,a5,2362 <update_game_state+0x252>
         current_board.flags == ponder_board.flags &&
    23c2:	055c4703          	lbu	a4,85(s8)
    23c6:	549c4783          	lbu	a5,1353(s8)
    23ca:	f8f71ce3          	bne	a4,a5,2362 <update_game_state+0x252>
         memcmp(current_board.squares, ponder_board.squares,
    23ce:	854e                	mv	a0,s3
    23d0:	02000613          	li	a2,32
    23d4:	528c0593          	addi	a1,s8,1320
    23d8:	365010ef          	jal	3f3c <memcmp>
         current_board.ep == ponder_board.ep &&
    23dc:	dd5d                	beqz	a0,239a <update_game_state+0x28a>
    23de:	b751                	j	2362 <update_game_state+0x252>
         (turn.status != ALPHA_BETA_ERROR || turn.best.depth > 0) &&
    23e0:	010c2783          	lw	a5,16(s8)
    23e4:	fcf049e3          	bgtz	a5,23b6 <update_game_state+0x2a6>
    23e8:	bfad                	j	2362 <update_game_state+0x252>

000023ea <start_game>:
void start_game(bool white, int time_seconds) {
    23ea:	711d                	addi	sp,sp,-96
    23ec:	ce86                	sw	ra,92(sp)
    23ee:	cca2                	sw	s0,88(sp)
    23f0:	c2d6                	sw	s5,68(sp)
    23f2:	c0da                	sw	s6,64(sp)
    23f4:	caa6                	sw	s1,84(sp)
    23f6:	c8ca                	sw	s2,80(sp)
    23f8:	c6ce                	sw	s3,76(sp)
    23fa:	c4d2                	sw	s4,72(sp)
    23fc:	8aaa                	mv	s5,a0
    23fe:	8b2e                	mv	s6,a1
static uint32_t clock_ms(void) { return (uint32_t)TIMER_TO_MS(read_time()); }
    2400:	303000ef          	jal	2f02 <read_time>
    2404:	00c59713          	slli	a4,a1,0xc
    2408:	01455793          	srli	a5,a0,0x14
    240c:	97ba                	add	a5,a5,a4
    240e:	00c79713          	slli	a4,a5,0xc
    2412:	00c51793          	slli	a5,a0,0xc
    2416:	00459693          	slli	a3,a1,0x4
    241a:	8331                	srli	a4,a4,0xc
    241c:	83b1                	srli	a5,a5,0xc
    241e:	97ba                	add	a5,a5,a4
    2420:	00c6d713          	srli	a4,a3,0xc
    2424:	97ba                	add	a5,a5,a4
    2426:	01c5d713          	srli	a4,a1,0x1c
    242a:	97ba                	add	a5,a5,a4
    242c:	51eb8737          	lui	a4,0x51eb8
    2430:	51f70713          	addi	a4,a4,1311 # 51eb851f <_stack_top+0x41ea851f>
    2434:	02e7b733          	mulhu	a4,a5,a4
    2438:	c28f68b7          	lui	a7,0xc28f6
    243c:	8f5c3337          	lui	t1,0x8f5c3
    2440:	c2988893          	addi	a7,a7,-983 # c28f5c29 <_stack_top+0xb28e5c29>
    2444:	8f530313          	addi	t1,t1,-1803 # 8f5c28f5 <_stack_top+0x7f5b28f5>
    2448:	3e800613          	li	a2,1000
    244c:	4681                	li	a3,0
    244e:	830d                	srli	a4,a4,0x3
    2450:	00171813          	slli	a6,a4,0x1
    2454:	983a                	add	a6,a6,a4
    2456:	080e                	slli	a6,a6,0x3
    2458:	9742                	add	a4,a4,a6
    245a:	8f99                	sub	a5,a5,a4
    245c:	40f507b3          	sub	a5,a0,a5
    2460:	00f53533          	sltu	a0,a0,a5
    2464:	8d89                	sub	a1,a1,a0
    2466:	031585b3          	mul	a1,a1,a7
    246a:	02678333          	mul	t1,a5,t1
    246e:	0317b733          	mulhu	a4,a5,a7
    2472:	959a                	add	a1,a1,t1
    2474:	03178533          	mul	a0,a5,a7
    2478:	00e587b3          	add	a5,a1,a4
    247c:	01e79593          	slli	a1,a5,0x1e
    2480:	8389                	srli	a5,a5,0x2
    2482:	00179713          	slli	a4,a5,0x1
    2486:	8109                	srli	a0,a0,0x2
    2488:	952e                	add	a0,a0,a1
    248a:	01f55593          	srli	a1,a0,0x1f
    248e:	972e                	add	a4,a4,a1
    2490:	973e                	add	a4,a4,a5
    2492:	00151793          	slli	a5,a0,0x1
    2496:	953e                	add	a0,a0,a5
    2498:	00f537b3          	sltu	a5,a0,a5
    249c:	97ba                	add	a5,a5,a4
    249e:	078a                	slli	a5,a5,0x2
    24a0:	01e55593          	srli	a1,a0,0x1e
    24a4:	95be                	add	a1,a1,a5
    24a6:	050a                	slli	a0,a0,0x2
    24a8:	164010ef          	jal	360c <__udivdi3>
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    24ac:	4711                	li	a4,4
  struct chessboard board = {
    24ae:	ce02                	sw	zero,28(sp)
    24b0:	4785                	li	a5,1
    24b2:	d002                	sw	zero,32(sp)
    24b4:	da02                	sw	zero,52(sp)
    24b6:	dc02                	sw	zero,56(sp)
    24b8:	00e10e23          	sb	a4,28(sp)
    24bc:	42a5                	li	t0,9
    24be:	4731                	li	a4,12
    24c0:	6f15                	lui	t5,0x5
static uint32_t clock_ms(void) { return (uint32_t)TIMER_TO_MS(read_time()); }
    24c2:	85aa                	mv	a1,a0
    24c4:	02e10c23          	sb	a4,56(sp)
  for (unsigned file = 0; file < 8; ++file) {
    24c8:	88be                	mv	a7,a5
    24ca:	02f10023          	sb	a5,32(sp)
  struct chessboard board = {
    24ce:	d202                	sw	zero,36(sp)
    24d0:	d402                	sw	zero,40(sp)
    24d2:	d602                	sw	zero,44(sp)
    24d4:	d802                	sw	zero,48(sp)
    24d6:	02011e23          	sh	zero,60(sp)
    24da:	02510a23          	sb	t0,52(sp)
  unsigned shifted_piece = (piece & CHESS_PIECE_MASK) << shift;
    24de:	843e                	mv	s0,a5
    24e0:	194f0f13          	addi	t5,t5,404 # 5194 <back_rank.0>
  unsigned mask = CHESS_PIECE_MASK << shift;
    24e4:	4fbd                	li	t6,15
  for (unsigned file = 0; file < 8; ++file) {
    24e6:	43a1                	li	t2,8
  unsigned byte_index = rank * 4u + file / 2u;
    24e8:	0018d693          	srli	a3,a7,0x1
    24ec:	001f4603          	lbu	a2,1(t5)
    24f0:	8e36                	mv	t3,a3
    24f2:	8336                	mv	t1,a3
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    24f4:	00d10eb3          	add	t4,sp,a3
  unsigned shift = (file & 1u) * 4u;
    24f8:	0018f713          	andi	a4,a7,1
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    24fc:	968a                	add	a3,a3,sp
    24fe:	9e0a                	add	t3,t3,sp
    2500:	930a                	add	t1,t1,sp
  unsigned shift = (file & 1u) * 4u;
    2502:	070a                	slli	a4,a4,0x2
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    2504:	038ec903          	lbu	s2,56(t4)
    2508:	01c6c503          	lbu	a0,28(a3)
    250c:	020e4803          	lbu	a6,32(t3)
    2510:	03434983          	lbu	s3,52(t1)
  unsigned mask = CHESS_PIECE_MASK << shift;
    2514:	00ef97b3          	sll	a5,t6,a4
    2518:	8a3d                	andi	a2,a2,15
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    251a:	fff7c793          	not	a5,a5
  unsigned shifted_piece = (piece & CHESS_PIECE_MASK) << shift;
    251e:	00866493          	ori	s1,a2,8
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    2522:	00f97933          	and	s2,s2,a5
  unsigned shifted_piece = (piece & CHESS_PIECE_MASK) << shift;
    2526:	00e61633          	sll	a2,a2,a4
    252a:	00e494b3          	sll	s1,s1,a4
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    252e:	8d7d                	and	a0,a0,a5
    2530:	0107f833          	and	a6,a5,a6
  unsigned shifted_piece = (piece & CHESS_PIECE_MASK) << shift;
    2534:	00e41a33          	sll	s4,s0,a4
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    2538:	0137f7b3          	and	a5,a5,s3
  unsigned shifted_piece = (piece & CHESS_PIECE_MASK) << shift;
    253c:	00e29733          	sll	a4,t0,a4
  *packed = (uint8_t)((*packed & ~mask) | shifted_piece);
    2540:	8d51                	or	a0,a0,a2
    2542:	0124e4b3          	or	s1,s1,s2
    2546:	01486633          	or	a2,a6,s4
    254a:	8fd9                	or	a5,a5,a4
    254c:	0885                	addi	a7,a7,1
    254e:	029e8c23          	sb	s1,56(t4)
    2552:	00a68e23          	sb	a0,28(a3)
    2556:	02ce0023          	sb	a2,32(t3)
    255a:	02f30a23          	sb	a5,52(t1)
    255e:	0f05                	addi	t5,t5,1
    2560:	f87894e3          	bne	a7,t2,24e8 <start_game+0xfe>
  current_board = board;
    2564:	03f10e23          	sb	t6,60(sp)
    2568:	03c15783          	lhu	a5,60(sp)
    256c:	5762                	lw	a4,56(sp)
    256e:	4e72                	lw	t3,28(sp)
    2570:	5302                	lw	t1,32(sp)
    2572:	5892                	lw	a7,36(sp)
    2574:	5822                	lw	a6,40(sp)
    2576:	5532                	lw	a0,44(sp)
    2578:	5642                	lw	a2,48(sp)
    257a:	56d2                	lw	a3,52(sp)
    257c:	100064b7          	lui	s1,0x10006
    2580:	ac848493          	addi	s1,s1,-1336 # 10005ac8 <turn>
    2584:	04f49a23          	sh	a5,84(s1)
    2588:	c8b8                	sw	a4,80(s1)
    258a:	c62e                	sw	a1,12(sp)
    258c:	03c4aa23          	sw	t3,52(s1)
    2590:	0264ac23          	sw	t1,56(s1)
    2594:	0314ae23          	sw	a7,60(s1)
    2598:	0504a023          	sw	a6,64(s1)
    259c:	c0e8                	sw	a0,68(s1)
    259e:	c4b0                	sw	a2,72(s1)
    25a0:	c4f4                	sw	a3,76(s1)
  last_move = (opponent_move){0};
    25a2:	5404a623          	sw	zero,1356(s1)
    25a6:	5404a823          	sw	zero,1360(s1)
    25aa:	5404aa23          	sw	zero,1364(s1)
    25ae:	5404ac23          	sw	zero,1368(s1)
  played_positions.count = 0;
    25b2:	5004a423          	sw	zero,1288(s1)
  played_positions.next = 0;
    25b6:	5004a623          	sw	zero,1292(s1)
  num_moves = 0;
    25ba:	8201a423          	sw	zero,-2008(gp) # 1000059c <num_moves>
  cancel_alpha_beta();
    25be:	a2efe0ef          	jal	7ec <cancel_alpha_beta>
  start_turn_clock(time_seconds, started_ms);
    25c2:	45b2                	lw	a1,12(sp)
    25c4:	855a                	mv	a0,s6
  turn = (turn_search){0};
    25c6:	0004a023          	sw	zero,0(s1)
    25ca:	0004a223          	sw	zero,4(s1)
    25ce:	0004a423          	sw	zero,8(s1)
    25d2:	0004a623          	sw	zero,12(s1)
    25d6:	0004a823          	sw	zero,16(s1)
    25da:	0004aa23          	sw	zero,20(s1)
    25de:	0004ac23          	sw	zero,24(s1)
    25e2:	0004ae23          	sw	zero,28(s1)
    25e6:	0204a023          	sw	zero,32(s1)
    25ea:	0204a223          	sw	zero,36(s1)
    25ee:	0204a423          	sw	zero,40(s1)
    25f2:	0204a623          	sw	zero,44(s1)
    25f6:	0204a823          	sw	zero,48(s1)
  pondering = PONDER_IDLE;
    25fa:	8001ac23          	sw	zero,-2024(gp) # 1000058c <pondering>
  start_turn_clock(time_seconds, started_ms);
    25fe:	dfaff0ef          	jal	1bf8 <start_turn_clock>
}
    2602:	40f6                	lw	ra,92(sp)
  game_started = true;
    2604:	82818623          	sb	s0,-2004(gp) # 100005a0 <game_started>
}
    2608:	4466                	lw	s0,88(sp)
  my_move = white;
    260a:	83518c23          	sb	s5,-1992(gp) # 100005ac <my_move>
}
    260e:	44d6                	lw	s1,84(sp)
    2610:	4946                	lw	s2,80(sp)
    2612:	49b6                	lw	s3,76(sp)
    2614:	4a26                	lw	s4,72(sp)
    2616:	4a96                	lw	s5,68(sp)
    2618:	4b06                	lw	s6,64(sp)
    261a:	6125                	addi	sp,sp,96
    261c:	8082                	ret

0000261e <act_on_my_time>:
  if (!game_started || !my_move)
    261e:	82c1c783          	lbu	a5,-2004(gp) # 100005a0 <game_started>
    2622:	c781                	beqz	a5,262a <act_on_my_time+0xc>
    2624:	8381c783          	lbu	a5,-1992(gp) # 100005ac <my_move>
    2628:	e391                	bnez	a5,262c <act_on_my_time+0xe>
    262a:	8082                	ret
void act_on_my_time(void) {
    262c:	7139                	addi	sp,sp,-64
    262e:	de06                	sw	ra,60(sp)
    2630:	dc22                	sw	s0,56(sp)
static uint32_t clock_ms(void) { return (uint32_t)TIMER_TO_MS(read_time()); }
    2632:	0d1000ef          	jal	2f02 <read_time>
    2636:	00c59713          	slli	a4,a1,0xc
    263a:	01455793          	srli	a5,a0,0x14
    263e:	97ba                	add	a5,a5,a4
    2640:	00c79713          	slli	a4,a5,0xc
    2644:	00c51793          	slli	a5,a0,0xc
    2648:	00459693          	slli	a3,a1,0x4
    264c:	8331                	srli	a4,a4,0xc
    264e:	83b1                	srli	a5,a5,0xc
    2650:	97ba                	add	a5,a5,a4
    2652:	00c6d713          	srli	a4,a3,0xc
    2656:	97ba                	add	a5,a5,a4
    2658:	01c5d713          	srli	a4,a1,0x1c
    265c:	97ba                	add	a5,a5,a4
    265e:	51eb8737          	lui	a4,0x51eb8
    2662:	51f70713          	addi	a4,a4,1311 # 51eb851f <_stack_top+0x41ea851f>
    2666:	02e7b733          	mulhu	a4,a5,a4
    266a:	c28f68b7          	lui	a7,0xc28f6
    266e:	8f5c3337          	lui	t1,0x8f5c3
    2672:	c2988893          	addi	a7,a7,-983 # c28f5c29 <_stack_top+0xb28e5c29>
    2676:	8f530313          	addi	t1,t1,-1803 # 8f5c28f5 <_stack_top+0x7f5b28f5>
    267a:	3e800613          	li	a2,1000
    267e:	4681                	li	a3,0
    2680:	830d                	srli	a4,a4,0x3
    2682:	00171813          	slli	a6,a4,0x1
    2686:	983a                	add	a6,a6,a4
    2688:	080e                	slli	a6,a6,0x3
    268a:	9742                	add	a4,a4,a6
    268c:	8f99                	sub	a5,a5,a4
    268e:	40f507b3          	sub	a5,a0,a5
    2692:	00f53533          	sltu	a0,a0,a5
    2696:	8d89                	sub	a1,a1,a0
    2698:	02678333          	mul	t1,a5,t1
    269c:	031585b3          	mul	a1,a1,a7
    26a0:	0317b733          	mulhu	a4,a5,a7
    26a4:	959a                	add	a1,a1,t1
    26a6:	03178533          	mul	a0,a5,a7
    26aa:	00e587b3          	add	a5,a1,a4
    26ae:	01e79593          	slli	a1,a5,0x1e
    26b2:	8389                	srli	a5,a5,0x2
    26b4:	00179713          	slli	a4,a5,0x1
    26b8:	8109                	srli	a0,a0,0x2
    26ba:	952e                	add	a0,a0,a1
    26bc:	01f55813          	srli	a6,a0,0x1f
    26c0:	00151593          	slli	a1,a0,0x1
    26c4:	952e                	add	a0,a0,a1
    26c6:	9742                	add	a4,a4,a6
    26c8:	973e                	add	a4,a4,a5
    26ca:	00b535b3          	sltu	a1,a0,a1
    26ce:	95ba                	add	a1,a1,a4
    26d0:	01e55793          	srli	a5,a0,0x1e
    26d4:	058a                	slli	a1,a1,0x2
    26d6:	95be                	add	a1,a1,a5
    26d8:	050a                	slli	a0,a0,0x2
    26da:	733000ef          	jal	360c <__udivdi3>
  time_moving = now_ms - last_update_gametime;
    26de:	8301a783          	lw	a5,-2000(gp) # 100005a4 <last_update_gametime>
static uint32_t clock_ms(void) { return (uint32_t)TIMER_TO_MS(read_time()); }
    26e2:	842a                	mv	s0,a0
  time_moving = now_ms - last_update_gametime;
    26e4:	40f507b3          	sub	a5,a0,a5
    26e8:	82f1a223          	sw	a5,-2012(gp) # 10000598 <time_moving>
  search_stop_reason reason = turn_stop_reason();
    26ec:	9a6ff0ef          	jal	1892 <turn_stop_reason>
  if (reason != SEARCH_CONTINUE) {
    26f0:	e911                	bnez	a0,2704 <act_on_my_time+0xe6>
  if (turn.status == ALPHA_BETA_IDLE)
    26f2:	100067b7          	lui	a5,0x10006
    26f6:	ac878793          	addi	a5,a5,-1336 # 10005ac8 <turn>
    26fa:	4f94                	lw	a3,24(a5)
    26fc:	ca89                	beqz	a3,270e <act_on_my_time+0xf0>
  if (turn.status == ALPHA_BETA_RUNNING)
    26fe:	4605                	li	a2,1
    2700:	06c68163          	beq	a3,a2,2762 <act_on_my_time+0x144>
}
    2704:	5462                	lw	s0,56(sp)
    2706:	50f2                	lw	ra,60(sp)
    2708:	6121                	addi	sp,sp,64
    finish_turn(reason);
    270a:	a5cff06f          	j	1966 <finish_turn.isra.0>
      start_alpha_beta_with_history(board, GAME_MAX_SEARCH_DEPTH, history);
    270e:	5bcc                	lw	a1,52(a5)
    2710:	5f88                	lw	a0,56(a5)
    2712:	03c7af03          	lw	t5,60(a5)
    2716:	0407ae83          	lw	t4,64(a5)
    271a:	0447ae03          	lw	t3,68(a5)
    271e:	0487a303          	lw	t1,72(a5)
    2722:	04c7a883          	lw	a7,76(a5)
    2726:	0507a803          	lw	a6,80(a5)
    272a:	0547d683          	lhu	a3,84(a5)
    272e:	05878613          	addi	a2,a5,88
    2732:	c02e                	sw	a1,0(sp)
    2734:	c22a                	sw	a0,4(sp)
    2736:	02000593          	li	a1,32
    273a:	850a                	mv	a0,sp
    273c:	c47a                	sw	t5,8(sp)
    273e:	c676                	sw	t4,12(sp)
    2740:	c872                	sw	t3,16(sp)
    2742:	ca1a                	sw	t1,20(sp)
    2744:	cc46                	sw	a7,24(sp)
    2746:	ce42                	sw	a6,28(sp)
    2748:	02d11023          	sh	a3,32(sp)
    274c:	982fe0ef          	jal	8ce <start_alpha_beta_with_history>
  turn.status = started ? ALPHA_BETA_RUNNING : ALPHA_BETA_ERROR;
    2750:	100067b7          	lui	a5,0x10006
    2754:	ac878793          	addi	a5,a5,-1336 # 10005ac8 <turn>
    2758:	cd05                	beqz	a0,2790 <act_on_my_time+0x172>
    275a:	4685                	li	a3,1
    275c:	cf94                	sw	a3,24(a5)
  turn.iteration_pending = started;
    275e:	02d78823          	sb	a3,48(a5)
    time_moving = advance_reply_search(now_ms) - last_update_gametime;
    2762:	8522                	mv	a0,s0
    2764:	d8eff0ef          	jal	1cf2 <advance_reply_search>
    2768:	8301a683          	lw	a3,-2000(gp) # 100005a4 <last_update_gametime>
  else if (turn.status != ALPHA_BETA_RUNNING)
    276c:	100067b7          	lui	a5,0x10006
    2770:	ac878793          	addi	a5,a5,-1336 # 10005ac8 <turn>
    2774:	4f98                	lw	a4,24(a5)
    time_moving = advance_reply_search(now_ms) - last_update_gametime;
    2776:	8d15                	sub	a0,a0,a3
  else if (turn.status != ALPHA_BETA_RUNNING)
    2778:	4785                	li	a5,1
    time_moving = advance_reply_search(now_ms) - last_update_gametime;
    277a:	82a1a223          	sw	a0,-2012(gp) # 10000598 <time_moving>
  else if (turn.status != ALPHA_BETA_RUNNING)
    277e:	f8f713e3          	bne	a4,a5,2704 <act_on_my_time+0xe6>
    reason = turn_stop_reason();
    2782:	910ff0ef          	jal	1892 <turn_stop_reason>
  if (reason != SEARCH_CONTINUE)
    2786:	fd3d                	bnez	a0,2704 <act_on_my_time+0xe6>
}
    2788:	50f2                	lw	ra,60(sp)
    278a:	5462                	lw	s0,56(sp)
    278c:	6121                	addi	sp,sp,64
    278e:	8082                	ret
  turn.status = started ? ALPHA_BETA_RUNNING : ALPHA_BETA_ERROR;
    2790:	470d                	li	a4,3
  turn.iteration_pending = started;
    2792:	02078823          	sb	zero,48(a5)
  turn.status = started ? ALPHA_BETA_RUNNING : ALPHA_BETA_ERROR;
    2796:	cf98                	sw	a4,24(a5)
  if (turn.status == ALPHA_BETA_RUNNING)
    2798:	b7b5                	j	2704 <act_on_my_time+0xe6>

0000279a <control_loop>:
  if (!game_started)
    279a:	82c1c783          	lbu	a5,-2004(gp) # 100005a0 <game_started>
    279e:	c789                	beqz	a5,27a8 <control_loop+0xe>
  if (my_move)
    27a0:	8381c783          	lbu	a5,-1992(gp) # 100005ac <my_move>
    27a4:	c399                	beqz	a5,27aa <control_loop+0x10>
    act_on_my_time();
    27a6:	bda5                	j	261e <act_on_my_time>
}
    27a8:	8082                	ret
  switch (pondering) {
    27aa:	f0cff06f          	j	1eb6 <ponder.part.0>

000027ae <ponder>:
  if (!game_started || my_move || GAME_PONDER_PREDICTION_DEPTH == 0)
    27ae:	82c1c783          	lbu	a5,-2004(gp) # 100005a0 <game_started>
    27b2:	c791                	beqz	a5,27be <ponder+0x10>
    27b4:	8381c783          	lbu	a5,-1992(gp) # 100005ac <my_move>
    27b8:	e399                	bnez	a5,27be <ponder+0x10>
  switch (pondering) {
    27ba:	efcff06f          	j	1eb6 <ponder.part.0>
}
    27be:	8082                	ret

000027c0 <estimate_max_think_time>:
  const uint32_t clock_remaining = gametime > 0 ? (uint32_t)gametime : 0u;
    27c0:	8341a783          	lw	a5,-1996(gp) # 100005a8 <gametime>
  if (clock_remaining <= reserved)
    27c4:	6705                	lui	a4,0x1
    27c6:	8ca70713          	addi	a4,a4,-1846 # 8ca <start_alpha_beta+0x88>
    return 0;
    27ca:	4501                	li	a0,0
  if (clock_remaining <= reserved)
    27cc:	02f75a63          	bge	a4,a5,2800 <estimate_max_think_time+0x40>
  const uint32_t moves_left = num_moves < 41 ? (uint32_t)(61 - num_moves) : 20u;
    27d0:	8281a683          	lw	a3,-2008(gp) # 1000059c <num_moves>
  const uint32_t usable_time = clock_remaining - reserved;
    27d4:	f3678793          	addi	a5,a5,-202
  const uint32_t moves_left = num_moves < 41 ? (uint32_t)(61 - num_moves) : 20u;
    27d8:	02800613          	li	a2,40
  const uint32_t usable_time = clock_remaining - reserved;
    27dc:	80078793          	addi	a5,a5,-2048
  const uint32_t moves_left = num_moves < 41 ? (uint32_t)(61 - num_moves) : 20u;
    27e0:	4751                	li	a4,20
    27e2:	00d64563          	blt	a2,a3,27ec <estimate_max_think_time+0x2c>
    27e6:	03d00713          	li	a4,61
    27ea:	8f15                	sub	a4,a4,a3
  const uint32_t hard_ms = 3u * (usable_time / moves_left);
    27ec:	02e7d7b3          	divu	a5,a5,a4
  return hard_ms < MAX_THINK_TIME ? hard_ms : MAX_THINK_TIME;
    27f0:	673d                	lui	a4,0xf
    27f2:	a6070713          	addi	a4,a4,-1440 # ea60 <_data_load_start+0x989c>
  const uint32_t hard_ms = 3u * (usable_time / moves_left);
    27f6:	00179513          	slli	a0,a5,0x1
    27fa:	953e                	add	a0,a0,a5
  return hard_ms < MAX_THINK_TIME ? hard_ms : MAX_THINK_TIME;
    27fc:	00a76363          	bltu	a4,a0,2802 <estimate_max_think_time+0x42>
}
    2800:	8082                	ret
  return hard_ms < MAX_THINK_TIME ? hard_ms : MAX_THINK_TIME;
    2802:	853a                	mv	a0,a4
}
    2804:	8082                	ret

00002806 <MINA_interrupt_handler>:
  wait_halted();
  NPU_CLEAR_IRQ();
}

void MINA_interrupt_handler(void) {
  NPU_HALT();
    2806:	40000737          	lui	a4,0x40000
    280a:	00072023          	sw	zero,0(a4) # 40000000 <_stack_top+0x2fff0000>
  NPU_CLEAR_IRQ();
    280e:	431c                	lw	a5,0(a4)
  MINA_data_ready = true;
    2810:	4605                	li	a2,1
  NPU_CLEAR_IRQ();
    2812:	8ff1                	and	a5,a5,a2
    2814:	0087e793          	ori	a5,a5,8
    2818:	c31c                	sw	a5,0(a4)
  MINA_data_ready = true;
    281a:	84c18223          	sb	a2,-1980(gp) # 100005b8 <MINA_data_ready>
}
    281e:	8082                	ret

00002820 <MINA_score_init>:

void MINA_score_init(uint32_t input_vector_base, uint32_t output_vector) {
    2820:	1141                	addi	sp,sp,-16
    2822:	c422                	sw	s0,8(sp)
  input_base = input_vector_base;
  output_vector_addr = output_vector;
  NPU_HALT();
    2824:	400006b7          	lui	a3,0x40000
void MINA_score_init(uint32_t input_vector_base, uint32_t output_vector) {
    2828:	c606                	sw	ra,12(sp)
  input_base = input_vector_base;
    282a:	84a1a023          	sw	a0,-1984(gp) # 100005b4 <input_base>
  output_vector_addr = output_vector;
    282e:	82b1ae23          	sw	a1,-1988(gp) # 100005b0 <output_vector_addr>
  NPU_HALT();
    2832:	0006a023          	sw	zero,0(a3) # 40000000 <_stack_top+0x2fff0000>
  while (!NPU_IS_HALTED()) {
    2836:	00468713          	addi	a4,a3,4
    283a:	431c                	lw	a5,0(a4)
    283c:	8b85                	andi	a5,a5,1
    283e:	dff5                	beqz	a5,283a <MINA_score_init+0x1a>
  NPU_RESET();
    2840:	4789                	li	a5,2
    2842:	c29c                	sw	a5,0(a3)
  while (NPU_RESET_BUSY()) {
    2844:	40000737          	lui	a4,0x40000
  NPU_HALT();
    2848:	0006a023          	sw	zero,0(a3)
  while (NPU_RESET_BUSY()) {
    284c:	0711                	addi	a4,a4,4 # 40000004 <_stack_top+0x2fff0004>
    284e:	431c                	lw	a5,0(a4)
    2850:	8ba1                	andi	a5,a5,8
    2852:	fff5                	bnez	a5,284e <MINA_score_init+0x2e>
  while (!NPU_IS_HALTED()) {
    2854:	40000737          	lui	a4,0x40000
    2858:	0711                	addi	a4,a4,4 # 40000004 <_stack_top+0x2fff0004>
    285a:	400006b7          	lui	a3,0x40000
    285e:	431c                	lw	a5,0(a4)
    2860:	8b85                	andi	a5,a5,1
    2862:	dff5                	beqz	a5,285e <MINA_score_init+0x3e>
  NPU_CLEAR_IRQ();
    2864:	429c                	lw	a5,0(a3)
  wait_halted();
  reset_halted();
  MINA_data_ready = false;
  reg_NPU_irq(MINA_interrupt_handler, 1);
    2866:	650d                	lui	a0,0x3
    2868:	80650513          	addi	a0,a0,-2042 # 2806 <MINA_interrupt_handler>
  NPU_CLEAR_IRQ();
    286c:	8b85                	andi	a5,a5,1
    286e:	0087e793          	ori	a5,a5,8
    2872:	c29c                	sw	a5,0(a3)
  reg_NPU_irq(MINA_interrupt_handler, 1);
    2874:	4641                	li	a2,16
    2876:	4691                	li	a3,4
    2878:	4585                	li	a1,1
  MINA_data_ready = false;
    287a:	84018223          	sb	zero,-1980(gp) # 100005b8 <MINA_data_ready>
  reg_NPU_irq(MINA_interrupt_handler, 1);
    287e:	23e1                	jal	2e46 <reg_irq_handler>

  /* Clear unused batch rows once, as in the MNIST scratchpad layout. */
  volatile uint32_t *sp = NPU_SCRATCHPAD_BASE;
  const uint32_t first_word = input_base * WORDS_PER_VECTOR;
  for (unsigned i = 0; i < INPUT_TILES * TILE_VECTORS * WORDS_PER_VECTOR; ++i)
    2880:	8401a783          	lw	a5,-1984(gp) # 100005b4 <input_base>
    2884:	080606b7          	lui	a3,0x8060
    2888:	6709                	lui	a4,0x2
    288a:	97b6                	add	a5,a5,a3
    288c:	078e                	slli	a5,a5,0x3
    288e:	88070713          	addi	a4,a4,-1920 # 1880 <chessboard_repetition_key+0x120>
    2892:	973e                	add	a4,a4,a5
    sp[first_word + i] = 0;
    2894:	0007a023          	sw	zero,0(a5)
  for (unsigned i = 0; i < INPUT_TILES * TILE_VECTORS * WORDS_PER_VECTOR; ++i)
    2898:	0791                	addi	a5,a5,4
    289a:	fee79de3          	bne	a5,a4,2894 <MINA_score_init+0x74>
}
    289e:	40b2                	lw	ra,12(sp)
    28a0:	4422                	lw	s0,8(sp)
    28a2:	0141                	addi	sp,sp,16
    28a4:	8082                	ret

000028a6 <MINA_get_score>:
      sp[vector_addr * WORDS_PER_VECTOR + word] = packed;
    }
  }
}

int MINA_get_score(const struct chessboard *board) {
    28a6:	ce010113          	addi	sp,sp,-800
    28aa:	30812c23          	sw	s0,792(sp)
  uint8_t input[INPUT_VALUES] = {0};
    28ae:	31000613          	li	a2,784
int MINA_get_score(const struct chessboard *board) {
    28b2:	842a                	mv	s0,a0
  uint8_t input[INPUT_VALUES] = {0};
    28b4:	4581                	li	a1,0
    28b6:	850a                	mv	a0,sp
int MINA_get_score(const struct chessboard *board) {
    28b8:	30112e23          	sw	ra,796(sp)
  uint8_t input[INPUT_VALUES] = {0};
    28bc:	6f4010ef          	jal	3fb0 <memset>
  const bool black_to_move = (board->flags & CHESS_BLACK_TO_MOVE) != 0;
    28c0:	02044283          	lbu	t0,32(s0)
  for (unsigned rank = 0; rank < BOARD_SIZE; ++rank) {
    28c4:	4e81                	li	t4,0
    const unsigned row = black_to_move ? BOARD_SIZE - 1u - rank : rank;
    28c6:	439d                	li	t2,7
    28c8:	0102f293          	andi	t0,t0,16
  const bool black_to_move = (board->flags & CHESS_BLACK_TO_MOVE) != 0;
    28cc:	0042df93          	srli	t6,t0,0x4
      if (type < CHESS_PAWN || type > CHESS_KING)
    28d0:	4315                	li	t1,5
        plane += PLANES_PER_SIDE;
    28d2:	4f31                	li	t5,12
          type == CHESS_KING && (board->flags & rights) != 0;
    28d4:	4e19                	li	t3,6
    for (unsigned file = 0; file < BOARD_SIZE; ++file) {
    28d6:	48a1                	li	a7,8
    const unsigned row = black_to_move ? BOARD_SIZE - 1u - rank : rank;
    28d8:	87f6                	mv	a5,t4
    28da:	00028463          	beqz	t0,28e2 <MINA_get_score+0x3c>
    28de:	41d387b3          	sub	a5,t2,t4
    for (unsigned file = 0; file < BOARD_SIZE; ++file) {
    28e2:	00179513          	slli	a0,a5,0x1
    28e6:	953e                	add	a0,a0,a5
    28e8:	002e9813          	slli	a6,t4,0x2
    28ec:	0516                	slli	a0,a0,0x5
    28ee:	9822                	add	a6,a6,s0
    28f0:	4681                	li	a3,0
  unsigned byte_index = rank * 4u + file / 2u;
    28f2:	0016d793          	srli	a5,a3,0x1
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    28f6:	97c2                	add	a5,a5,a6
    28f8:	0007c783          	lbu	a5,0(a5)
  unsigned shift = (file & 1u) * 4u;
    28fc:	0016f713          	andi	a4,a3,1
    2900:	070a                	slli	a4,a4,0x2
  return (uint8_t)((board->squares[byte_index] >> shift) & CHESS_PIECE_MASK);
    2902:	40e7d7b3          	sra	a5,a5,a4
      const unsigned type = piece & CHESS_TYPE_MASK;
    2906:	0077f593          	andi	a1,a5,7
      if (type < CHESS_PAWN || type > CHESS_KING)
    290a:	8ba1                	andi	a5,a5,8
      const unsigned rights = black ? black_rights : white_rights;
    290c:	0017b713          	seqz	a4,a5
    2910:	40e00733          	neg	a4,a4
      if (type < CHESS_PAWN || type > CHESS_KING)
    2914:	fff58613          	addi	a2,a1,-1
    for (unsigned file = 0; file < BOARD_SIZE; ++file) {
    2918:	0685                	addi	a3,a3,1 # 8060001 <_data_load_start+0x805ae3d>
      const unsigned rights = black ? black_rights : white_rights;
    291a:	9b5d                	andi	a4,a4,-9
      if (black != black_to_move)
    291c:	838d                	srli	a5,a5,0x3
      if (type < CHESS_PAWN || type > CHESS_KING)
    291e:	02c36163          	bltu	t1,a2,2940 <MINA_get_score+0x9a>
        plane += PLANES_PER_SIDE;
    2922:	40bf0633          	sub	a2,t5,a1
      if (black != black_to_move)
    2926:	00ff9463          	bne	t6,a5,292e <MINA_get_score+0x88>
      unsigned plane = CHESS_KING - type;
    292a:	40be0633          	sub	a2,t3,a1
      input[index + plane] = can_castle ? 8u : 4u;
    292e:	0e1c                	addi	a5,sp,784
    2930:	963e                	add	a2,a2,a5
    2932:	962a                	add	a2,a2,a0
      const unsigned rights = black ? black_rights : white_rights;
    2934:	0731                	addi	a4,a4,12
      input[index + plane] = can_castle ? 8u : 4u;
    2936:	4791                	li	a5,4
          type == CHESS_KING && (board->flags & rights) != 0;
    2938:	11c58163          	beq	a1,t3,2a3a <MINA_get_score+0x194>
      input[index + plane] = can_castle ? 8u : 4u;
    293c:	cef60823          	sb	a5,-784(a2)
    for (unsigned file = 0; file < BOARD_SIZE; ++file) {
    2940:	0531                	addi	a0,a0,12
    2942:	fb1698e3          	bne	a3,a7,28f2 <MINA_get_score+0x4c>
  for (unsigned rank = 0; rank < BOARD_SIZE; ++rank) {
    2946:	0e85                	addi	t4,t4,1
    2948:	f8de98e3          	bne	t4,a3,28d8 <MINA_get_score+0x32>
  encode_board(board, input);

  NPU_HALT();
    294c:	400007b7          	lui	a5,0x40000
    2950:	0007a023          	sw	zero,0(a5) # 40000000 <_stack_top+0x2fff0000>
  while (!NPU_IS_HALTED()) {
    2954:	00478713          	addi	a4,a5,4
    2958:	431c                	lw	a5,0(a4)
    295a:	8b85                	andi	a5,a5,1
    295c:	dff5                	beqz	a5,2958 <MINA_get_score+0xb2>
    const uint32_t vector_addr = input_base + tile * TILE_VECTORS;
    295e:	8401a503          	lw	a0,-1984(gp) # 100005b4 <input_base>
    2962:	403007b7          	lui	a5,0x40300
    2966:	0791                	addi	a5,a5,4 # 40300004 <_stack_top+0x302f0004>
    2968:	050e                	slli	a0,a0,0x3
    296a:	953e                	add	a0,a0,a5
    296c:	00410813          	addi	a6,sp,4
    2970:	4891                	li	a7,4
      for (unsigned lane = 0; lane < LANES_PER_WORD; ++lane) {
    2972:	02000593          	li	a1,32
  for (unsigned tile = 0; tile < INPUT_TILES; ++tile) {
    2976:	31400313          	li	t1,788
      for (unsigned lane = 0; lane < LANES_PER_WORD; ++lane) {
    297a:	ffc80693          	addi	a3,a6,-4
    const uint32_t vector_addr = input_base + tile * TILE_VECTORS;
    297e:	4781                	li	a5,0
      uint32_t packed = 0;
    2980:	4601                	li	a2,0
        packed |= (uint32_t)input[index] << (8u * lane);
    2982:	0006c703          	lbu	a4,0(a3)
      for (unsigned lane = 0; lane < LANES_PER_WORD; ++lane) {
    2986:	0685                	addi	a3,a3,1
        packed |= (uint32_t)input[index] << (8u * lane);
    2988:	00f71733          	sll	a4,a4,a5
      for (unsigned lane = 0; lane < LANES_PER_WORD; ++lane) {
    298c:	07a1                	addi	a5,a5,8
        packed |= (uint32_t)input[index] << (8u * lane);
    298e:	8e59                	or	a2,a2,a4
      for (unsigned lane = 0; lane < LANES_PER_WORD; ++lane) {
    2990:	feb799e3          	bne	a5,a1,2982 <MINA_get_score+0xdc>
      sp[vector_addr * WORDS_PER_VECTOR + word] = packed;
    2994:	fec52e23          	sw	a2,-4(a0)
    2998:	86c2                	mv	a3,a6
    299a:	4781                	li	a5,0
      uint32_t packed = 0;
    299c:	4601                	li	a2,0
        packed |= (uint32_t)input[index] << (8u * lane);
    299e:	0006c703          	lbu	a4,0(a3)
      for (unsigned lane = 0; lane < LANES_PER_WORD; ++lane) {
    29a2:	0685                	addi	a3,a3,1
        packed |= (uint32_t)input[index] << (8u * lane);
    29a4:	00f71733          	sll	a4,a4,a5
      for (unsigned lane = 0; lane < LANES_PER_WORD; ++lane) {
    29a8:	07a1                	addi	a5,a5,8
        packed |= (uint32_t)input[index] << (8u * lane);
    29aa:	8e59                	or	a2,a2,a4
      for (unsigned lane = 0; lane < LANES_PER_WORD; ++lane) {
    29ac:	feb799e3          	bne	a5,a1,299e <MINA_get_score+0xf8>
      sp[vector_addr * WORDS_PER_VECTOR + word] = packed;
    29b0:	c110                	sw	a2,0(a0)
  for (unsigned tile = 0; tile < INPUT_TILES; ++tile) {
    29b2:	08a1                	addi	a7,a7,8
    29b4:	04050513          	addi	a0,a0,64
    29b8:	0821                	addi	a6,a6,8
    29ba:	fc6890e3          	bne	a7,t1,297a <MINA_get_score+0xd4>
  NPU_RESET();
    29be:	400007b7          	lui	a5,0x40000
  wait_halted();
  write_input(input);

  MINA_data_ready = false;
    29c2:	84018223          	sb	zero,-1980(gp) # 100005b8 <MINA_data_ready>
  NPU_RESET();
    29c6:	4709                	li	a4,2
    29c8:	c398                	sw	a4,0(a5)
  NPU_HALT();
    29ca:	0007a023          	sw	zero,0(a5) # 40000000 <_stack_top+0x2fff0000>
  while (NPU_RESET_BUSY()) {
    29ce:	00478713          	addi	a4,a5,4
    29d2:	431c                	lw	a5,0(a4)
    29d4:	8ba1                	andi	a5,a5,8
    29d6:	fff5                	bnez	a5,29d2 <MINA_get_score+0x12c>
  while (!NPU_IS_HALTED()) {
    29d8:	40000737          	lui	a4,0x40000
    29dc:	0711                	addi	a4,a4,4 # 40000004 <_stack_top+0x2fff0004>
    29de:	40000637          	lui	a2,0x40000
    29e2:	431c                	lw	a5,0(a4)
    29e4:	8b85                	andi	a5,a5,1
    29e6:	dff5                	beqz	a5,29e2 <MINA_get_score+0x13c>
  NPU_CLEAR_IRQ();
    29e8:	421c                	lw	a5,0(a2)
  reset_halted();
  NPU_START();
    29ea:	4705                	li	a4,1
  NPU_CLEAR_IRQ();
    29ec:	8ff9                	and	a5,a5,a4
    29ee:	0087e793          	ori	a5,a5,8
    29f2:	c21c                	sw	a5,0(a2)
  NPU_START();
    29f4:	c218                	sw	a4,0(a2)
  while (!MINA_data_ready) {
    29f6:	8441c783          	lbu	a5,-1980(gp) # 100005b8 <MINA_data_ready>
    29fa:	dff5                	beqz	a5,29f6 <MINA_get_score+0x150>
  while (!NPU_IS_HALTED()) {
    29fc:	40000737          	lui	a4,0x40000
    2a00:	0711                	addi	a4,a4,4 # 40000004 <_stack_top+0x2fff0004>
    2a02:	431c                	lw	a5,0(a4)
    2a04:	8b85                	andi	a5,a5,1
    2a06:	dff5                	beqz	a5,2a02 <MINA_get_score+0x15c>
  }

  wait_halted();
  const volatile uint32_t *sp = NPU_SCRATCHPAD_BASE;
  const unsigned raw = sp[output_vector_addr * WORDS_PER_VECTOR] & 0xffu;
    2a08:	83c1a783          	lw	a5,-1988(gp) # 100005b0 <output_vector_addr>
    2a0c:	40300737          	lui	a4,0x40300
    2a10:	078e                	slli	a5,a5,0x3
    2a12:	97ba                	add	a5,a5,a4
    2a14:	439c                	lw	a5,0(a5)
  const int signed_score = raw < 128u ? (int)raw : (int)raw - 256;
    2a16:	0807f713          	andi	a4,a5,128
  const unsigned raw = sp[output_vector_addr * WORDS_PER_VECTOR] & 0xffu;
    2a1a:	0ff7f793          	zext.b	a5,a5
  const int signed_score = raw < 128u ? (int)raw : (int)raw - 256;
    2a1e:	c319                	beqz	a4,2a24 <MINA_get_score+0x17e>
    2a20:	f0078793          	addi	a5,a5,-256
  return signed_score * CP_PER_UNIT;
}
    2a24:	31c12083          	lw	ra,796(sp)
    2a28:	31812403          	lw	s0,792(sp)
  return signed_score * CP_PER_UNIT;
    2a2c:	00279513          	slli	a0,a5,0x2
    2a30:	953e                	add	a0,a0,a5
}
    2a32:	0506                	slli	a0,a0,0x1
    2a34:	32010113          	addi	sp,sp,800
    2a38:	8082                	ret
          type == CHESS_KING && (board->flags & rights) != 0;
    2a3a:	02044783          	lbu	a5,32(s0)
    2a3e:	8ff9                	and	a5,a5,a4
      input[index + plane] = can_castle ? 8u : 4u;
    2a40:	00f037b3          	snez	a5,a5
    2a44:	078a                	slli	a5,a5,0x2
    2a46:	0791                	addi	a5,a5,4
    2a48:	bdd5                	j	293c <MINA_get_score+0x96>

00002a4a <set_input>:
#include "../include/gpio.h"

void set_input(int gpio_num) { *GPIO_T |= (1 << gpio_num); }
    2a4a:	20003737          	lui	a4,0x20003
    2a4e:	4354                	lw	a3,4(a4)
    2a50:	4785                	li	a5,1
    2a52:	00a797b3          	sll	a5,a5,a0
    2a56:	8fd5                	or	a5,a5,a3
    2a58:	c35c                	sw	a5,4(a4)
    2a5a:	8082                	ret

00002a5c <set_output>:
void set_output(int gpio_num) { *GPIO_T &= ~(1 << gpio_num); }
    2a5c:	20003737          	lui	a4,0x20003
    2a60:	4354                	lw	a3,4(a4)
    2a62:	4785                	li	a5,1
    2a64:	00a797b3          	sll	a5,a5,a0
    2a68:	fff7c793          	not	a5,a5
    2a6c:	8ff5                	and	a5,a5,a3
    2a6e:	c35c                	sw	a5,4(a4)
    2a70:	8082                	ret
	...

00002a74 <init_interrupts>:
int plic_idx_sort[8] = {0, 1, 2, 3, 4, 5, 6, 7};
void (*timer_irq_handler)(void) = NULL;

void init_interrupts(void) {
  // A. Point mtvec to our handler (Direct mode: lowest 2 bits are 00)
  write_csr(mtvec, (unsigned long)trap_handler);
    2a74:	678d                	lui	a5,0x3
    2a76:	b1078793          	addi	a5,a5,-1264 # 2b10 <trap_handler>
    2a7a:	30579073          	csrw	mtvec,a5

  // B. Enable Machine External Interrupts in the 'mie' register
  set_csr(mie, MIE_MEIE);
    2a7e:	6785                	lui	a5,0x1
    2a80:	80078793          	addi	a5,a5,-2048 # 800 <cancel_alpha_beta+0x14>
    2a84:	3047a7f3          	csrrs	a5,mie,a5

  // C. Enable Global Machine Interrupts in the 'mstatus' register
  set_csr(mstatus, MSTATUS_MIE);
    2a88:	300467f3          	csrrsi	a5,mstatus,8
}
    2a8c:	8082                	ret

00002a8e <plic_irq_handler>:
      // Hang indefinitely for debugger attachment
    }
  }
}

void plic_irq_handler(void) {
    2a8e:	7179                	addi	sp,sp,-48

  uint32_t pending = *PLIC_IRQ_PEND;
    2a90:	200007b7          	lui	a5,0x20000
void plic_irq_handler(void) {
    2a94:	c85a                	sw	s6,16(sp)
    2a96:	c65e                	sw	s7,12(sp)
    2a98:	10000b37          	lui	s6,0x10000
  uint32_t pending = *PLIC_IRQ_PEND;
    2a9c:	0047ab83          	lw	s7,4(a5) # 20000004 <_stack_top+0xfff0004>

  for (int i = 0; i < 8; i++) {
    2aa0:	000b0b13          	mv	s6,s6
void plic_irq_handler(void) {
    2aa4:	d04a                	sw	s2,32(sp)
    2aa6:	ca56                	sw	s5,20(sp)
    int current_idx = plic_idx_sort[i];

    if ((pending & (1 << current_idx)) != 0) {
      if (plic_irq_handlers[current_idx] &&
    2aa8:	10006937          	lui	s2,0x10006
          plic_irq_priorities[current_idx] != -1) {
        plic_irq_handlers[current_idx]();

        // THIS ASSUMES THE HANDLER CLEARS THE STATE CAUSING THE INTERRUPT,
        // OTHERWISE THE IRQ WILL TRIGGER AGAIN
        *PLIC_CLAIM_REG = 1 << current_idx;
    2aac:	20000ab7          	lui	s5,0x20000
void plic_irq_handler(void) {
    2ab0:	d226                	sw	s1,36(sp)
    2ab2:	ce4e                	sw	s3,28(sp)
    2ab4:	cc52                	sw	s4,24(sp)
    2ab6:	c462                	sw	s8,8(sp)
    2ab8:	d606                	sw	ra,44(sp)
    2aba:	d422                	sw	s0,40(sp)
    2abc:	84da                	mv	s1,s6
    2abe:	020b0a13          	addi	s4,s6,32 # 10000020 <plic_irq_priorities>
      if (plic_irq_handlers[current_idx] &&
    2ac2:	02490913          	addi	s2,s2,36 # 10006024 <plic_irq_handlers>
        *PLIC_CLAIM_REG = 1 << current_idx;
    2ac6:	0aa1                	addi	s5,s5,8 # 20000008 <_stack_top+0xfff0008>
    if ((pending & (1 << current_idx)) != 0) {
    2ac8:	4985                	li	s3,1
      if (plic_irq_handlers[current_idx] &&
    2aca:	5c7d                	li	s8,-1
    int current_idx = plic_idx_sort[i];
    2acc:	409c                	lw	a5,0(s1)
    if ((pending & (1 << current_idx)) != 0) {
    2ace:	00f99433          	sll	s0,s3,a5
      if (plic_irq_handlers[current_idx] &&
    2ad2:	00279713          	slli	a4,a5,0x2
    if ((pending & (1 << current_idx)) != 0) {
    2ad6:	017477b3          	and	a5,s0,s7
      if (plic_irq_handlers[current_idx] &&
    2ada:	00e906b3          	add	a3,s2,a4
    if ((pending & (1 << current_idx)) != 0) {
    2ade:	cb91                	beqz	a5,2af2 <plic_irq_handler+0x64>
      if (plic_irq_handlers[current_idx] &&
    2ae0:	429c                	lw	a5,0(a3)
          plic_irq_priorities[current_idx] != -1) {
    2ae2:	975a                	add	a4,a4,s6
      if (plic_irq_handlers[current_idx] &&
    2ae4:	c799                	beqz	a5,2af2 <plic_irq_handler+0x64>
    2ae6:	5318                	lw	a4,32(a4)
    2ae8:	01870563          	beq	a4,s8,2af2 <plic_irq_handler+0x64>
        plic_irq_handlers[current_idx]();
    2aec:	9782                	jalr	a5
        *PLIC_CLAIM_REG = 1 << current_idx;
    2aee:	008aa023          	sw	s0,0(s5)
  for (int i = 0; i < 8; i++) {
    2af2:	0491                	addi	s1,s1,4
    2af4:	fd449ce3          	bne	s1,s4,2acc <plic_irq_handler+0x3e>
      }
    }
  }
}
    2af8:	50b2                	lw	ra,44(sp)
    2afa:	5422                	lw	s0,40(sp)
    2afc:	5492                	lw	s1,36(sp)
    2afe:	5902                	lw	s2,32(sp)
    2b00:	49f2                	lw	s3,28(sp)
    2b02:	4a62                	lw	s4,24(sp)
    2b04:	4ad2                	lw	s5,20(sp)
    2b06:	4b42                	lw	s6,16(sp)
    2b08:	4bb2                	lw	s7,12(sp)
    2b0a:	4c22                	lw	s8,8(sp)
    2b0c:	6145                	addi	sp,sp,48
    2b0e:	8082                	ret

00002b10 <trap_handler>:
void __attribute__((interrupt("machine"), aligned(4))) trap_handler(void) {
    2b10:	7171                	addi	sp,sp,-176
    2b12:	d706                	sw	ra,172(sp)
    2b14:	d516                	sw	t0,168(sp)
    2b16:	003022f3          	frcsr	t0
    2b1a:	d316                	sw	t0,164(sp)
    2b1c:	d11a                	sw	t1,160(sp)
    2b1e:	cf1e                	sw	t2,156(sp)
    2b20:	cd22                	sw	s0,152(sp)
    2b22:	cb26                	sw	s1,148(sp)
    2b24:	c92a                	sw	a0,144(sp)
    2b26:	c72e                	sw	a1,140(sp)
    2b28:	c532                	sw	a2,136(sp)
    2b2a:	c336                	sw	a3,132(sp)
    2b2c:	c13a                	sw	a4,128(sp)
    2b2e:	debe                	sw	a5,124(sp)
    2b30:	dcc2                	sw	a6,120(sp)
    2b32:	dac6                	sw	a7,116(sp)
    2b34:	d8ca                	sw	s2,112(sp)
    2b36:	d6ce                	sw	s3,108(sp)
    2b38:	d4f2                	sw	t3,104(sp)
    2b3a:	d2f6                	sw	t4,100(sp)
    2b3c:	d0fa                	sw	t5,96(sp)
    2b3e:	cefe                	sw	t6,92(sp)
    2b40:	e682                	fsw	ft0,76(sp)
    2b42:	e486                	fsw	ft1,72(sp)
    2b44:	e28a                	fsw	ft2,68(sp)
    2b46:	e08e                	fsw	ft3,64(sp)
    2b48:	fe12                	fsw	ft4,60(sp)
    2b4a:	fc16                	fsw	ft5,56(sp)
    2b4c:	fa1a                	fsw	ft6,52(sp)
    2b4e:	f81e                	fsw	ft7,48(sp)
    2b50:	f62a                	fsw	fa0,44(sp)
    2b52:	f42e                	fsw	fa1,40(sp)
    2b54:	f232                	fsw	fa2,36(sp)
    2b56:	f036                	fsw	fa3,32(sp)
    2b58:	ee3a                	fsw	fa4,28(sp)
    2b5a:	ec3e                	fsw	fa5,24(sp)
    2b5c:	ea42                	fsw	fa6,20(sp)
    2b5e:	e846                	fsw	fa7,16(sp)
    2b60:	e672                	fsw	ft8,12(sp)
    2b62:	e476                	fsw	ft9,8(sp)
    2b64:	e27a                	fsw	ft10,4(sp)
    2b66:	e07e                	fsw	ft11,0(sp)
  unsigned long cause = read_csr(mcause);
    2b68:	34202473          	csrr	s0,mcause
  if ((long)cause < 0) {
    2b6c:	06045963          	bgez	s0,2bde <trap_handler+0xce>
    unsigned long exception_code = cause & ~(1UL << (sizeof(long) * 8 - 1));
    2b70:	00141793          	slli	a5,s0,0x1
    2b74:	8385                	srli	a5,a5,0x1
    if (exception_code == IRQ_M_EXT) {
    2b76:	472d                	li	a4,11
    2b78:	0ce78f63          	beq	a5,a4,2c56 <trap_handler+0x146>
    } else if (exception_code == IRQ_M_TIMER) {
    2b7c:	471d                	li	a4,7
    2b7e:	0ce78e63          	beq	a5,a4,2c5a <trap_handler+0x14a>
}
    2b82:	50ba                	lw	ra,172(sp)
    2b84:	529a                	lw	t0,164(sp)
    2b86:	00329073          	fscsr	t0
    2b8a:	446a                	lw	s0,152(sp)
    2b8c:	52aa                	lw	t0,168(sp)
    2b8e:	530a                	lw	t1,160(sp)
    2b90:	43fa                	lw	t2,156(sp)
    2b92:	44da                	lw	s1,148(sp)
    2b94:	454a                	lw	a0,144(sp)
    2b96:	45ba                	lw	a1,140(sp)
    2b98:	462a                	lw	a2,136(sp)
    2b9a:	469a                	lw	a3,132(sp)
    2b9c:	470a                	lw	a4,128(sp)
    2b9e:	57f6                	lw	a5,124(sp)
    2ba0:	5866                	lw	a6,120(sp)
    2ba2:	58d6                	lw	a7,116(sp)
    2ba4:	5946                	lw	s2,112(sp)
    2ba6:	59b6                	lw	s3,108(sp)
    2ba8:	5e26                	lw	t3,104(sp)
    2baa:	5e96                	lw	t4,100(sp)
    2bac:	5f06                	lw	t5,96(sp)
    2bae:	4ff6                	lw	t6,92(sp)
    2bb0:	6036                	flw	ft0,76(sp)
    2bb2:	60a6                	flw	ft1,72(sp)
    2bb4:	6116                	flw	ft2,68(sp)
    2bb6:	6186                	flw	ft3,64(sp)
    2bb8:	7272                	flw	ft4,60(sp)
    2bba:	72e2                	flw	ft5,56(sp)
    2bbc:	7352                	flw	ft6,52(sp)
    2bbe:	73c2                	flw	ft7,48(sp)
    2bc0:	7532                	flw	fa0,44(sp)
    2bc2:	75a2                	flw	fa1,40(sp)
    2bc4:	7612                	flw	fa2,36(sp)
    2bc6:	7682                	flw	fa3,32(sp)
    2bc8:	6772                	flw	fa4,28(sp)
    2bca:	67e2                	flw	fa5,24(sp)
    2bcc:	6852                	flw	fa6,20(sp)
    2bce:	68c2                	flw	fa7,16(sp)
    2bd0:	6e32                	flw	ft8,12(sp)
    2bd2:	6ea2                	flw	ft9,8(sp)
    2bd4:	6f12                	flw	ft10,4(sp)
    2bd6:	6f82                	flw	ft11,0(sp)
    2bd8:	614d                	addi	sp,sp,176
    2bda:	30200073          	mret
    uart_polled_puts("\r\n\r\n=== CPU EXCEPTION / CRASH DETECTED ===\r\n");
    2bde:	6515                	lui	a0,0x5
    2be0:	fa850513          	addi	a0,a0,-88 # 4fa8 <__errno+0xf8>
    2be4:	16b000ef          	jal	354e <uart_polled_puts>
    uart_print_hex("mcause: 0x", (uint32_t)cause);
    2be8:	6515                	lui	a0,0x5
    2bea:	85a2                	mv	a1,s0
    2bec:	fd850513          	addi	a0,a0,-40 # 4fd8 <__errno+0x128>
    2bf0:	183000ef          	jal	3572 <uart_print_hex>
    uart_print_hex("mepc  : 0x", (uint32_t)read_csr(mepc));
    2bf4:	341025f3          	csrr	a1,mepc
    2bf8:	6515                	lui	a0,0x5
    2bfa:	fe450513          	addi	a0,a0,-28 # 4fe4 <__errno+0x134>
    2bfe:	175000ef          	jal	3572 <uart_print_hex>
    uart_print_hex("mtval : 0x", (uint32_t)read_csr(mtval));
    2c02:	343025f3          	csrr	a1,mtval
    2c06:	6515                	lui	a0,0x5
    2c08:	ff050513          	addi	a0,a0,-16 # 4ff0 <__errno+0x140>
    2c0c:	167000ef          	jal	3572 <uart_print_hex>
    uart_polled_puts("--- Stack Backtrace Search ---\r\n");
    2c10:	6515                	lui	a0,0x5
    while (stack_ptr < stack_top_ptr) {
    2c12:	100104b7          	lui	s1,0x10010
    uart_polled_puts("--- Stack Backtrace Search ---\r\n");
    2c16:	ffc50513          	addi	a0,a0,-4 # 4ffc <__errno+0x14c>
    while (stack_ptr < stack_top_ptr) {
    2c1a:	00048493          	mv	s1,s1
    uart_polled_puts("--- Stack Backtrace Search ---\r\n");
    2c1e:	131000ef          	jal	354e <uart_polled_puts>
    while (stack_ptr < stack_top_ptr) {
    2c22:	02917463          	bgeu	sp,s1,2c4a <trap_handler+0x13a>
    2c26:	6795                	lui	a5,0x5
        uart_print_hex("  from instruction addr: 0x", val);
    2c28:	02078993          	addi	s3,a5,32 # 5020 <__errno+0x170>
    2c2c:	840a                	mv	s0,sp
      if (val >= 0x00000000 && val < 0x00004000) {
    2c2e:	6911                	lui	s2,0x4
    2c30:	a021                	j	2c38 <trap_handler+0x128>
    while (stack_ptr < stack_top_ptr) {
    2c32:	0411                	addi	s0,s0,4
    2c34:	00947b63          	bgeu	s0,s1,2c4a <trap_handler+0x13a>
      uint32_t val = *stack_ptr;
    2c38:	400c                	lw	a1,0(s0)
      if (val >= 0x00000000 && val < 0x00004000) {
    2c3a:	ff25fce3          	bgeu	a1,s2,2c32 <trap_handler+0x122>
        uart_print_hex("  from instruction addr: 0x", val);
    2c3e:	854e                	mv	a0,s3
    while (stack_ptr < stack_top_ptr) {
    2c40:	0411                	addi	s0,s0,4
        uart_print_hex("  from instruction addr: 0x", val);
    2c42:	131000ef          	jal	3572 <uart_print_hex>
    while (stack_ptr < stack_top_ptr) {
    2c46:	fe9469e3          	bltu	s0,s1,2c38 <trap_handler+0x128>
    uart_polled_puts("System halted.\r\n");
    2c4a:	6515                	lui	a0,0x5
    2c4c:	03c50513          	addi	a0,a0,60 # 503c <__errno+0x18c>
    2c50:	0ff000ef          	jal	354e <uart_polled_puts>
    while (1) {
    2c54:	a001                	j	2c54 <trap_handler+0x144>
      plic_irq_handler();
    2c56:	3d25                	jal	2a8e <plic_irq_handler>
    2c58:	b72d                	j	2b82 <trap_handler+0x72>
      if (timer_irq_handler) {
    2c5a:	8481a783          	lw	a5,-1976(gp) # 100005bc <timer_irq_handler>
    2c5e:	f20782e3          	beqz	a5,2b82 <trap_handler+0x72>
        timer_irq_handler();
    2c62:	9782                	jalr	a5
    2c64:	bf39                	j	2b82 <trap_handler+0x72>

00002c66 <resort_by_prior>:
  *PLIC_IRQ_ACTV |= actv_mask;

  resort_by_prior();
}

void resort_by_prior() {
    2c66:	1141                	addi	sp,sp,-16

  for (int i = 0; i < 8; i++) {
    plic_idx_sort[i] = i;
    2c68:	100007b7          	lui	a5,0x10000
    2c6c:	00078793          	mv	a5,a5
void resort_by_prior() {
    2c70:	c622                	sw	s0,12(sp)
    2c72:	c426                	sw	s1,8(sp)
    2c74:	c24a                	sw	s2,4(sp)
    2c76:	c04e                	sw	s3,0(sp)
    plic_idx_sort[i] = i;
    2c78:	4709                	li	a4,2
    2c7a:	c798                	sw	a4,8(a5)
    2c7c:	470d                	li	a4,3
    2c7e:	c7d8                	sw	a4,12(a5)
    2c80:	4711                	li	a4,4
    2c82:	cb98                	sw	a4,16(a5)
    2c84:	4715                	li	a4,5
    2c86:	cbd8                	sw	a4,20(a5)
    2c88:	4719                	li	a4,6
    2c8a:	cf98                	sw	a4,24(a5)
  }

  // 19-Comparator Sorting Network for N=8
  // Layer 1
  CS(0, 1);
    2c8c:	0207a283          	lw	t0,32(a5) # 10000020 <plic_irq_priorities>
    plic_idx_sort[i] = i;
    2c90:	471d                	li	a4,7
  CS(0, 1);
    2c92:	53c4                	lw	s1,36(a5)
    plic_idx_sort[i] = i;
    2c94:	cfd8                	sw	a4,28(a5)
    2c96:	4705                	li	a4,1
    2c98:	0007a023          	sw	zero,0(a5)
    2c9c:	c3d8                	sw	a4,4(a5)
  CS(0, 1);
    2c9e:	8eba                	mv	t4,a4
    2ca0:	4401                	li	s0,0
    2ca2:	0092da63          	bge	t0,s1,2cb6 <resort_by_prior+0x50>
    2ca6:	8696                	mv	a3,t0
    2ca8:	c398                	sw	a4,0(a5)
    2caa:	82a6                	mv	t0,s1
    2cac:	0007a223          	sw	zero,4(a5)
    2cb0:	84b6                	mv	s1,a3
    2cb2:	843a                	mv	s0,a4
    2cb4:	4e81                	li	t4,0
  CS(2, 3);
    2cb6:	578c                	lw	a1,40(a5)
    2cb8:	57d8                	lw	a4,44(a5)
    2cba:	4f0d                	li	t5,3
    2cbc:	4809                	li	a6,2
    2cbe:	00e5db63          	bge	a1,a4,2cd4 <resort_by_prior+0x6e>
    2cc2:	86ae                	mv	a3,a1
    2cc4:	01e7a423          	sw	t5,8(a5)
    2cc8:	0107a623          	sw	a6,12(a5)
    2ccc:	85ba                	mv	a1,a4
    2cce:	8f42                	mv	t5,a6
    2cd0:	8736                	mv	a4,a3
    2cd2:	480d                	li	a6,3
  CS(4, 5);
    2cd4:	5b94                	lw	a3,48(a5)
    2cd6:	5bd0                	lw	a2,52(a5)
    2cd8:	4e15                	li	t3,5
    2cda:	4311                	li	t1,4
    2cdc:	00c6db63          	bge	a3,a2,2cf2 <resort_by_prior+0x8c>
    2ce0:	8536                	mv	a0,a3
    2ce2:	01c7a823          	sw	t3,16(a5)
    2ce6:	0067aa23          	sw	t1,20(a5)
    2cea:	86b2                	mv	a3,a2
    2cec:	8e1a                	mv	t3,t1
    2cee:	862a                	mv	a2,a0
    2cf0:	4315                	li	t1,5
  CS(6, 7);
    2cf2:	5f88                	lw	a0,56(a5)
    2cf4:	03c7af83          	lw	t6,60(a5)
    2cf8:	439d                	li	t2,7
    2cfa:	4899                	li	a7,6
    2cfc:	01f55b63          	bge	a0,t6,2d12 <resort_by_prior+0xac>
    2d00:	892a                	mv	s2,a0
    2d02:	0077ac23          	sw	t2,24(a5)
    2d06:	0117ae23          	sw	a7,28(a5)
    2d0a:	857e                	mv	a0,t6
    2d0c:	83c6                	mv	t2,a7
    2d0e:	8fca                	mv	t6,s2
    2d10:	489d                	li	a7,7
  // Layer 2
  CS(0, 2);
    2d12:	00b2db63          	bge	t0,a1,2d28 <resort_by_prior+0xc2>
    2d16:	89ae                	mv	s3,a1
    2d18:	8942                	mv	s2,a6
    2d1a:	0107a023          	sw	a6,0(a5)
    2d1e:	c780                	sw	s0,8(a5)
    2d20:	8596                	mv	a1,t0
    2d22:	8822                	mv	a6,s0
    2d24:	82ce                	mv	t0,s3
    2d26:	844a                	mv	s0,s2
  CS(1, 3);
    2d28:	00e4dc63          	bge	s1,a4,2d40 <resort_by_prior+0xda>
    2d2c:	89a6                	mv	s3,s1
    2d2e:	8976                	mv	s2,t4
    2d30:	01d7a623          	sw	t4,12(a5)
    2d34:	01e7a223          	sw	t5,4(a5)
    2d38:	84ba                	mv	s1,a4
    2d3a:	8efa                	mv	t4,t5
    2d3c:	874e                	mv	a4,s3
    2d3e:	8f4a                	mv	t5,s2
  CS(4, 6);
    2d40:	00a6dc63          	bge	a3,a0,2d58 <resort_by_prior+0xf2>
    2d44:	89aa                	mv	s3,a0
    2d46:	8946                	mv	s2,a7
    2d48:	0117a823          	sw	a7,16(a5)
    2d4c:	0067ac23          	sw	t1,24(a5)
    2d50:	8536                	mv	a0,a3
    2d52:	889a                	mv	a7,t1
    2d54:	86ce                	mv	a3,s3
    2d56:	834a                	mv	t1,s2
  CS(5, 7);
    2d58:	01f65c63          	bge	a2,t6,2d70 <resort_by_prior+0x10a>
    2d5c:	89b2                	mv	s3,a2
    2d5e:	8972                	mv	s2,t3
    2d60:	01c7ae23          	sw	t3,28(a5)
    2d64:	0077aa23          	sw	t2,20(a5)
    2d68:	867e                	mv	a2,t6
    2d6a:	8e1e                	mv	t3,t2
    2d6c:	8fce                	mv	t6,s3
    2d6e:	83ca                	mv	t2,s2
  // Layer 3
  CS(1, 2);
    2d70:	00b4dc63          	bge	s1,a1,2d88 <resort_by_prior+0x122>
    2d74:	89a6                	mv	s3,s1
    2d76:	8976                	mv	s2,t4
    2d78:	01d7a423          	sw	t4,8(a5)
    2d7c:	0107a223          	sw	a6,4(a5)
    2d80:	84ae                	mv	s1,a1
    2d82:	8ec2                	mv	t4,a6
    2d84:	85ce                	mv	a1,s3
    2d86:	884a                	mv	a6,s2
  CS(5, 6);
    2d88:	00a65c63          	bge	a2,a0,2da0 <resort_by_prior+0x13a>
    2d8c:	89b2                	mv	s3,a2
    2d8e:	8972                	mv	s2,t3
    2d90:	01c7ac23          	sw	t3,24(a5)
    2d94:	0117aa23          	sw	a7,20(a5)
    2d98:	862a                	mv	a2,a0
    2d9a:	8e46                	mv	t3,a7
    2d9c:	854e                	mv	a0,s3
    2d9e:	88ca                	mv	a7,s2
  CS(0, 4);
    2da0:	00d2d763          	bge	t0,a3,2dae <resort_by_prior+0x148>
    2da4:	0067a023          	sw	t1,0(a5)
    2da8:	cb80                	sw	s0,16(a5)
    2daa:	8696                	mv	a3,t0
    2dac:	8322                	mv	t1,s0
  CS(3, 7);
    2dae:	01f75863          	bge	a4,t6,2dbe <resort_by_prior+0x158>
    2db2:	01e7ae23          	sw	t5,28(a5)
    2db6:	0077a623          	sw	t2,12(a5)
    2dba:	877e                	mv	a4,t6
    2dbc:	8f1e                	mv	t5,t2
  // Layer 4
  CS(1, 5);
    2dbe:	00c4dc63          	bge	s1,a2,2dd6 <resort_by_prior+0x170>
    2dc2:	82a6                	mv	t0,s1
    2dc4:	8ff6                	mv	t6,t4
    2dc6:	01d7aa23          	sw	t4,20(a5)
    2dca:	01c7a223          	sw	t3,4(a5)
    2dce:	84b2                	mv	s1,a2
    2dd0:	8ef2                	mv	t4,t3
    2dd2:	8616                	mv	a2,t0
    2dd4:	8e7e                	mv	t3,t6
  CS(2, 6);
    2dd6:	00a5dc63          	bge	a1,a0,2dee <resort_by_prior+0x188>
    2dda:	82aa                	mv	t0,a0
    2ddc:	8fc6                	mv	t6,a7
    2dde:	0117a423          	sw	a7,8(a5)
    2de2:	0107ac23          	sw	a6,24(a5)
    2de6:	852e                	mv	a0,a1
    2de8:	88c2                	mv	a7,a6
    2dea:	8596                	mv	a1,t0
    2dec:	887e                	mv	a6,t6
  // Layer 5
  CS(1, 4);
    2dee:	00d4d863          	bge	s1,a3,2dfe <resort_by_prior+0x198>
    2df2:	0067a223          	sw	t1,4(a5)
    2df6:	01d7a823          	sw	t4,16(a5)
    2dfa:	86a6                	mv	a3,s1
    2dfc:	8376                	mv	t1,t4
  CS(3, 6);
    2dfe:	00a75863          	bge	a4,a0,2e0e <resort_by_prior+0x1a8>
    2e02:	01e7ac23          	sw	t5,24(a5)
    2e06:	0117a623          	sw	a7,12(a5)
    2e0a:	872a                	mv	a4,a0
    2e0c:	8f46                	mv	t5,a7
  // Layer 6
  CS(2, 4);
    2e0e:	00d5d863          	bge	a1,a3,2e1e <resort_by_prior+0x1b8>
    2e12:	0067a423          	sw	t1,8(a5)
    2e16:	0107a823          	sw	a6,16(a5)
    2e1a:	86ae                	mv	a3,a1
    2e1c:	8342                	mv	t1,a6
  CS(3, 5);
    2e1e:	00c75863          	bge	a4,a2,2e2e <resort_by_prior+0x1c8>
    2e22:	01e7aa23          	sw	t5,20(a5)
    2e26:	01c7a623          	sw	t3,12(a5)
    2e2a:	8732                	mv	a4,a2
    2e2c:	8f72                	mv	t5,t3
  // Layer 7
  CS(3, 4);
    2e2e:	00d75663          	bge	a4,a3,2e3a <resort_by_prior+0x1d4>
    2e32:	0067a623          	sw	t1,12(a5)
    2e36:	01e7a823          	sw	t5,16(a5)
}
    2e3a:	4432                	lw	s0,12(sp)
    2e3c:	44a2                	lw	s1,8(sp)
    2e3e:	4912                	lw	s2,4(sp)
    2e40:	4982                	lw	s3,0(sp)
    2e42:	0141                	addi	sp,sp,16
    2e44:	8082                	ret

00002e46 <reg_irq_handler>:
  *PLIC_IRQ_ACTV |= actv_mask;
    2e46:	200008b7          	lui	a7,0x20000
    2e4a:	0008a803          	lw	a6,0(a7) # 20000000 <_stack_top+0xfff0000>
  plic_irq_handlers[arr_idx] = _plic_irq_handler;
    2e4e:	10006737          	lui	a4,0x10006
  plic_irq_priorities[arr_idx] = priority;
    2e52:	100007b7          	lui	a5,0x10000
  plic_irq_handlers[arr_idx] = _plic_irq_handler;
    2e56:	068a                	slli	a3,a3,0x2
    2e58:	02470713          	addi	a4,a4,36 # 10006024 <plic_irq_handlers>
  plic_irq_priorities[arr_idx] = priority;
    2e5c:	00078793          	mv	a5,a5
  plic_irq_handlers[arr_idx] = _plic_irq_handler;
    2e60:	9736                	add	a4,a4,a3
  plic_irq_priorities[arr_idx] = priority;
    2e62:	97b6                	add	a5,a5,a3
  plic_irq_handlers[arr_idx] = _plic_irq_handler;
    2e64:	c308                	sw	a0,0(a4)
  plic_irq_priorities[arr_idx] = priority;
    2e66:	d38c                	sw	a1,32(a5)
  *PLIC_IRQ_ACTV |= actv_mask;
    2e68:	00c86833          	or	a6,a6,a2
    2e6c:	0108a023          	sw	a6,0(a7)
  resort_by_prior();
    2e70:	bbdd                	j	2c66 <resort_by_prior>

00002e72 <reg_timer_irq>:

void reg_timer_irq(void (*_timer_irq_handler)(void)) {
  timer_irq_handler = _timer_irq_handler;
    2e72:	84a1a423          	sw	a0,-1976(gp) # 100005bc <timer_irq_handler>
}
    2e76:	8082                	ret
    2e78:	0001                	nop

00002e7a <init_ring_buffer>:
#include "../include/ring_buff.h"

void init_ring_buffer(ring_buffer_t *rb) {
  // No malloc needed! The memory is already allocated as part of the struct.
  rb->head = 0;
    2e7a:	10050023          	sb	zero,256(a0)
  rb->tail = 0;
    2e7e:	100500a3          	sb	zero,257(a0)
}
    2e82:	8082                	ret

00002e84 <reset_ring_buffer>:

void reset_ring_buffer(ring_buffer_t *rb) {
    2e84:	10050023          	sb	zero,256(a0)
    2e88:	100500a3          	sb	zero,257(a0)
    2e8c:	8082                	ret

00002e8e <insert_rb>:
}

bool insert_rb(ring_buffer_t *rb, char c) {
  // Calculate what the next head position will be.
  // uint8_t naturally wraps from 255 back to 0.
  uint8_t next_head = (uint8_t)(rb->head + 1);
    2e8e:	10054703          	lbu	a4,256(a0)

  // If the next head hits the tail, the buffer is full.
  // Note: This design sacrifices 1 byte of capacity, holding a max of 255
  // items.
  if (next_head == rb->tail) {
    2e92:	10154683          	lbu	a3,257(a0)
  uint8_t next_head = (uint8_t)(rb->head + 1);
    2e96:	00170793          	addi	a5,a4,1
    2e9a:	0ff7f793          	zext.b	a5,a5
  if (next_head == rb->tail) {
    2e9e:	00f68963          	beq	a3,a5,2eb0 <insert_rb+0x22>
    return false;
  }

  rb->buffer[rb->head] = c;
    2ea2:	972a                	add	a4,a4,a0
    2ea4:	00b70023          	sb	a1,0(a4)
  rb->head = next_head;
    2ea8:	10f50023          	sb	a5,256(a0)

  return true;
    2eac:	4505                	li	a0,1
    2eae:	8082                	ret
    return false;
    2eb0:	4501                	li	a0,0
}
    2eb2:	8082                	ret

00002eb4 <pop_rb>:

bool pop_rb(ring_buffer_t *rb, char *c) {
  // If head and tail are at the same position, the buffer is empty.
  if (rb->head == rb->tail) {
    2eb4:	10154703          	lbu	a4,257(a0)
    2eb8:	10054683          	lbu	a3,256(a0)
bool pop_rb(ring_buffer_t *rb, char *c) {
    2ebc:	87aa                	mv	a5,a0
  if (rb->head == rb->tail) {
    2ebe:	00e68e63          	beq	a3,a4,2eda <pop_rb+0x26>
    return false;
  }

  *c = rb->buffer[rb->tail];
    2ec2:	972a                	add	a4,a4,a0
    2ec4:	00074703          	lbu	a4,0(a4)
  rb->tail = (uint8_t)(rb->tail + 1); // Naturally wraps back to 0

  return true;
    2ec8:	4505                	li	a0,1
  *c = rb->buffer[rb->tail];
    2eca:	00e58023          	sb	a4,0(a1)
  rb->tail = (uint8_t)(rb->tail + 1); // Naturally wraps back to 0
    2ece:	1017c703          	lbu	a4,257(a5) # 10000101 <__malloc_av_+0xc1>
    2ed2:	972a                	add	a4,a4,a0
    2ed4:	10e780a3          	sb	a4,257(a5)
  return true;
    2ed8:	8082                	ret
    return false;
    2eda:	4501                	li	a0,0
}
    2edc:	8082                	ret

00002ede <init_timers>:
#include "../include/timer.h"
#include <stdint.h>

void init_timers() {
    2ede:	1141                	addi	sp,sp,-16
    2ee0:	c606                	sw	ra,12(sp)

  *TIMER_COMP_PART1 = 0xFFFFFFFF;
    2ee2:	20000737          	lui	a4,0x20000
    2ee6:	56fd                	li	a3,-1
    2ee8:	c714                	sw	a3,8(a4)
  *TIMER_COMP_PART2 = 0xFFFFFFFF;

  reg_timer_irq(master_timer_isr);
    2eea:	650d                	lui	a0,0x3
  *TIMER_COMP_PART2 = 0xFFFFFFFF;
    2eec:	c754                	sw	a3,12(a4)
  reg_timer_irq(master_timer_isr);
    2eee:	12e50513          	addi	a0,a0,302 # 312e <master_timer_isr>
    2ef2:	3741                	jal	2e72 <reg_timer_irq>

  set_csr(mie, MIE_MTIE);
    2ef4:	08000793          	li	a5,128
    2ef8:	3047a7f3          	csrrs	a5,mie,a5
}
    2efc:	40b2                	lw	ra,12(sp)
    2efe:	0141                	addi	sp,sp,16
    2f00:	8082                	ret

00002f02 <read_time>:

uint64_t read_time() {
  uint32_t lo = *TIMER_COMP_PART1;
    2f02:	200007b7          	lui	a5,0x20000
    2f06:	4788                	lw	a0,8(a5)

  uint32_t hi = *TIMER_COMP_PART2;
    2f08:	200007b7          	lui	a5,0x20000

  return (((uint64_t)hi) << 32) | lo;
}
    2f0c:	47cc                	lw	a1,12(a5)
    2f0e:	8082                	ret

00002f10 <set_compare>:

void set_compare(uint64_t comp) {
  *TIMER_COMP_PART1 = 0xFFFFFFFF;
    2f10:	200007b7          	lui	a5,0x20000
    2f14:	56fd                	li	a3,-1
    2f16:	c794                	sw	a3,8(a5)

  *TIMER_COMP_PART2 = (uint32_t)(comp >> 32);
    2f18:	c7cc                	sw	a1,12(a5)

  *TIMER_COMP_PART1 = (uint32_t)comp;
    2f1a:	c788                	sw	a0,8(a5)
}
    2f1c:	8082                	ret

00002f1e <swap_in_heap>:

void swap_in_heap(int a_i, int b_i) {
  irq_timer_t *temp = timer_heap[a_i];
    2f1e:	100067b7          	lui	a5,0x10006
    2f22:	04878793          	addi	a5,a5,72 # 10006048 <timer_heap>
  timer_heap[a_i] = timer_heap[b_i];
    2f26:	058a                	slli	a1,a1,0x2
    2f28:	95be                	add	a1,a1,a5
  irq_timer_t *temp = timer_heap[a_i];
    2f2a:	050a                	slli	a0,a0,0x2
  timer_heap[a_i] = timer_heap[b_i];
    2f2c:	4194                	lw	a3,0(a1)
  irq_timer_t *temp = timer_heap[a_i];
    2f2e:	97aa                	add	a5,a5,a0
    2f30:	4398                	lw	a4,0(a5)
  timer_heap[a_i] = timer_heap[b_i];
    2f32:	c394                	sw	a3,0(a5)
  timer_heap[b_i] = temp;
    2f34:	c198                	sw	a4,0(a1)
}
    2f36:	8082                	ret

00002f38 <min_heapify>:

// first call should be, num_timers, 0
void min_heapify(int sz, int i) {
  int smallest = i;
  int left = 2 * i + 1;
    2f38:	00159793          	slli	a5,a1,0x1
  int right = 2 * i + 2;

  if (left < sz &&
      timer_heap[left]->expires_at < timer_heap[smallest]->expires_at) {
    2f3c:	10006837          	lui	a6,0x10006
  int left = 2 * i + 1;
    2f40:	00178693          	addi	a3,a5,1
      timer_heap[left]->expires_at < timer_heap[smallest]->expires_at) {
    2f44:	04880813          	addi	a6,a6,72 # 10006048 <timer_heap>
  int right = 2 * i + 2;
    2f48:	0789                	addi	a5,a5,2
  if (left < sz &&
    2f4a:	06a6de63          	bge	a3,a0,2fc6 <min_heapify+0x8e>
      timer_heap[left]->expires_at < timer_heap[smallest]->expires_at) {
    2f4e:	00269713          	slli	a4,a3,0x2
    2f52:	00259613          	slli	a2,a1,0x2
    2f56:	9742                	add	a4,a4,a6
    2f58:	00c80333          	add	t1,a6,a2
    2f5c:	00072883          	lw	a7,0(a4) # 20000000 <_stack_top+0xfff0000>
    2f60:	00032e03          	lw	t3,0(t1)
    2f64:	0048a703          	lw	a4,4(a7)
  if (left < sz &&
    2f68:	004e2303          	lw	t1,4(t3)
      timer_heap[left]->expires_at < timer_heap[smallest]->expires_at) {
    2f6c:	0008a883          	lw	a7,0(a7)
  if (left < sz &&
    2f70:	00676863          	bltu	a4,t1,2f80 <min_heapify+0x48>
    2f74:	04e31963          	bne	t1,a4,2fc6 <min_heapify+0x8e>
    2f78:	000e2303          	lw	t1,0(t3)
    2f7c:	0468f563          	bgeu	a7,t1,2fc6 <min_heapify+0x8e>
    smallest = left;
  }

  if (right < sz &&
    2f80:	00a7dd63          	bge	a5,a0,2f9a <min_heapify+0x62>
      timer_heap[right]->expires_at < timer_heap[smallest]->expires_at) {
    2f84:	00279313          	slli	t1,a5,0x2
    2f88:	9342                	add	t1,t1,a6
    2f8a:	00032e03          	lw	t3,0(t1)
  if (right < sz &&
    2f8e:	004e2303          	lw	t1,4(t3)
    2f92:	00e36563          	bltu	t1,a4,2f9c <min_heapify+0x64>
    2f96:	06e30563          	beq	t1,a4,3000 <min_heapify+0xc8>
    2f9a:	87b6                	mv	a5,a3
    smallest = right;
  }

  if (smallest != i) {
    2f9c:	06b78163          	beq	a5,a1,2ffe <min_heapify+0xc6>
  timer_heap[a_i] = timer_heap[b_i];
    2fa0:	00279713          	slli	a4,a5,0x2
    2fa4:	9742                	add	a4,a4,a6
  irq_timer_t *temp = timer_heap[a_i];
    2fa6:	00c806b3          	add	a3,a6,a2
  timer_heap[a_i] = timer_heap[b_i];
    2faa:	00072883          	lw	a7,0(a4)
  irq_timer_t *temp = timer_heap[a_i];
    2fae:	4290                	lw	a2,0(a3)
    swap_in_heap(i, smallest);
    min_heapify(sz, smallest);
    2fb0:	85be                	mv	a1,a5
  timer_heap[a_i] = timer_heap[b_i];
    2fb2:	0116a023          	sw	a7,0(a3)
  int left = 2 * i + 1;
    2fb6:	00159793          	slli	a5,a1,0x1
    2fba:	00178693          	addi	a3,a5,1
  timer_heap[b_i] = temp;
    2fbe:	c310                	sw	a2,0(a4)
  int right = 2 * i + 2;
    2fc0:	0789                	addi	a5,a5,2
  if (left < sz &&
    2fc2:	f8a6c6e3          	blt	a3,a0,2f4e <min_heapify+0x16>
  if (right < sz &&
    2fc6:	00a7c363          	blt	a5,a0,2fcc <min_heapify+0x94>
    2fca:	8082                	ret
      timer_heap[right]->expires_at < timer_heap[smallest]->expires_at) {
    2fcc:	00259613          	slli	a2,a1,0x2
    2fd0:	00279713          	slli	a4,a5,0x2
    2fd4:	00c806b3          	add	a3,a6,a2
    2fd8:	9742                	add	a4,a4,a6
    2fda:	0006a303          	lw	t1,0(a3)
    2fde:	00072883          	lw	a7,0(a4)
  if (right < sz &&
    2fe2:	00432683          	lw	a3,4(t1)
    2fe6:	0048a703          	lw	a4,4(a7)
    2fea:	fad769e3          	bltu	a4,a3,2f9c <min_heapify+0x64>
    2fee:	00e69863          	bne	a3,a4,2ffe <min_heapify+0xc6>
    2ff2:	00032683          	lw	a3,0(t1)
    2ff6:	0008a703          	lw	a4,0(a7)
    2ffa:	fad761e3          	bltu	a4,a3,2f9c <min_heapify+0x64>
  }
}
    2ffe:	8082                	ret
  if (right < sz &&
    3000:	000e2703          	lw	a4,0(t3)
    3004:	f9176ce3          	bltu	a4,a7,2f9c <min_heapify+0x64>
    3008:	87b6                	mv	a5,a3
    300a:	bf49                	j	2f9c <min_heapify+0x64>

0000300c <sift_up>:

void sift_up(int i) {
  int parent = (i - 1) / 2;
  while (i > 0 && timer_heap[i]->expires_at < timer_heap[parent]->expires_at) {
    300c:	06a05163          	blez	a0,306e <sift_up+0x62>
    3010:	10006637          	lui	a2,0x10006
    3014:	04860613          	addi	a2,a2,72 # 10006048 <timer_heap>
    3018:	00251793          	slli	a5,a0,0x2
    301c:	97b2                	add	a5,a5,a2
    301e:	0007a303          	lw	t1,0(a5)
  int parent = (i - 1) / 2;
    3022:	fff50713          	addi	a4,a0,-1
    3026:	8705                	srai	a4,a4,0x1
  while (i > 0 && timer_heap[i]->expires_at < timer_heap[parent]->expires_at) {
    3028:	00032e83          	lw	t4,0(t1)
    302c:	00432e03          	lw	t3,4(t1)
    3030:	a809                	j	3042 <sift_up+0x36>
  timer_heap[a_i] = timer_heap[b_i];
    3032:	c10c                	sw	a1,0(a0)
  timer_heap[b_i] = temp;
    3034:	0067a023          	sw	t1,0(a5)
    swap_in_heap(i, parent);

    // Move up the tree
    i = parent;
    parent = (i - 1) / 2;
    3038:	96c2                	add	a3,a3,a6
  while (i > 0 && timer_heap[i]->expires_at < timer_heap[parent]->expires_at) {
    303a:	853a                	mv	a0,a4
    303c:	cb0d                	beqz	a4,306e <sift_up+0x62>
    303e:	4016d713          	srai	a4,a3,0x1
    3042:	00271793          	slli	a5,a4,0x2
    3046:	00f606b3          	add	a3,a2,a5
    304a:	428c                	lw	a1,0(a3)
  timer_heap[a_i] = timer_heap[b_i];
    304c:	050a                	slli	a0,a0,0x2
    parent = (i - 1) / 2;
    304e:	fff70813          	addi	a6,a4,-1
  while (i > 0 && timer_heap[i]->expires_at < timer_heap[parent]->expires_at) {
    3052:	0045a883          	lw	a7,4(a1)
  timer_heap[b_i] = temp;
    3056:	87b6                	mv	a5,a3
  timer_heap[a_i] = timer_heap[b_i];
    3058:	9532                	add	a0,a0,a2
    parent = (i - 1) / 2;
    305a:	01f85693          	srli	a3,a6,0x1f
  while (i > 0 && timer_heap[i]->expires_at < timer_heap[parent]->expires_at) {
    305e:	fd1e6ae3          	bltu	t3,a7,3032 <sift_up+0x26>
    3062:	01c89663          	bne	a7,t3,306e <sift_up+0x62>
    3066:	0005a883          	lw	a7,0(a1)
    306a:	fd1ee4e3          	bltu	t4,a7,3032 <sift_up+0x26>
  }
}
    306e:	8082                	ret

00003070 <_deactivate_timer.part.0>:
  // 1. Mark as inactive so the pool slot can be reused
  timer->active = false;

  // 2. Find the timer in the heap (O(N) search, but MAX_TIMERS is small)
  int heap_idx = -1;
  for (int i = 0; i < num_timers; i++) {
    3070:	84c1a683          	lw	a3,-1972(gp) # 100005c0 <num_timers>
  timer->active = false;
    3074:	00050a23          	sb	zero,20(a0)
  for (int i = 0; i < num_timers; i++) {
    3078:	06d05263          	blez	a3,30dc <_deactivate_timer.part.0+0x6c>
    307c:	10006637          	lui	a2,0x10006
    3080:	04860613          	addi	a2,a2,72 # 10006048 <timer_heap>
    3084:	87b2                	mv	a5,a2
    3086:	4581                	li	a1,0
    3088:	a021                	j	3090 <_deactivate_timer.part.0+0x20>
    308a:	0585                	addi	a1,a1,1
    308c:	04d58863          	beq	a1,a3,30dc <_deactivate_timer.part.0+0x6c>
    if (timer_heap[i] == timer) {
    3090:	4398                	lw	a4,0(a5)
  for (int i = 0; i < num_timers; i++) {
    3092:	0791                	addi	a5,a5,4
    if (timer_heap[i] == timer) {
    3094:	fee51be3          	bne	a0,a4,308a <_deactivate_timer.part.0+0x1a>
  if (heap_idx == -1) {
    return false; // Timer was active but not in heap (state error)
  }

  // 3. Replace the removed timer with the last timer in the heap
  timer_heap[heap_idx] = timer_heap[num_timers - 1];
    3098:	fff68513          	addi	a0,a3,-1
    309c:	00251793          	slli	a5,a0,0x2
    30a0:	97b2                	add	a5,a5,a2
    30a2:	4398                	lw	a4,0(a5)
bool _deactivate_timer(irq_timer_t *timer) {
    30a4:	1141                	addi	sp,sp,-16
  timer_heap[heap_idx] = timer_heap[num_timers - 1];
    30a6:	00259793          	slli	a5,a1,0x2
bool _deactivate_timer(irq_timer_t *timer) {
    30aa:	c606                	sw	ra,12(sp)
  timer_heap[heap_idx] = timer_heap[num_timers - 1];
    30ac:	97b2                	add	a5,a5,a2
  num_timers--;
    30ae:	84a1a623          	sw	a0,-1972(gp) # 100005c0 <num_timers>
  timer_heap[heap_idx] = timer_heap[num_timers - 1];
    30b2:	c398                	sw	a4,0(a5)

  // 4. Restore the heap property
  if (heap_idx < num_timers) {
    30b4:	02a5d663          	bge	a1,a0,30e0 <_deactivate_timer.part.0+0x70>
    int parent = (heap_idx - 1) / 2;

    // If the new node is smaller than its parent, it needs to bubble up
    if (heap_idx > 0 &&
    30b8:	c5ad                	beqz	a1,3122 <_deactivate_timer.part.0+0xb2>
    int parent = (heap_idx - 1) / 2;
    30ba:	fff58793          	addi	a5,a1,-1
    30be:	8785                	srai	a5,a5,0x1
        timer_heap[heap_idx]->expires_at < timer_heap[parent]->expires_at) {
    30c0:	078a                	slli	a5,a5,0x2
    30c2:	963e                	add	a2,a2,a5
    30c4:	4210                	lw	a2,0(a2)
    if (heap_idx > 0 &&
    30c6:	435c                	lw	a5,4(a4)
    30c8:	4254                	lw	a3,4(a2)
    30ca:	04d7e963          	bltu	a5,a3,311c <_deactivate_timer.part.0+0xac>
    30ce:	04f68363          	beq	a3,a5,3114 <_deactivate_timer.part.0+0xa4>
      sift_up(heap_idx);
    }
    // Otherwise, it might need to bubble down
    else {
      min_heapify(num_timers, heap_idx);
    30d2:	359d                	jal	2f38 <min_heapify>
      set_compare(0xFFFFFFFFFFFFFFFFULL);
    }
  }

  return true;
}
    30d4:	40b2                	lw	ra,12(sp)
  return true;
    30d6:	4505                	li	a0,1
}
    30d8:	0141                	addi	sp,sp,16
    30da:	8082                	ret
    return false;
    30dc:	4501                	li	a0,0
}
    30de:	8082                	ret
  if (heap_idx == 0 || num_timers == 0) {
    30e0:	ed99                	bnez	a1,30fe <_deactivate_timer.part.0+0x8e>
    if (num_timers > 0) {
    30e2:	cd19                	beqz	a0,3100 <_deactivate_timer.part.0+0x90>
      set_compare(timer_heap[0]->expires_at);
    30e4:	4218                	lw	a4,0(a2)
  *TIMER_COMP_PART1 = 0xFFFFFFFF;
    30e6:	200007b7          	lui	a5,0x20000
    30ea:	55fd                	li	a1,-1
      set_compare(timer_heap[0]->expires_at);
    30ec:	4350                	lw	a2,4(a4)
    30ee:	4314                	lw	a3,0(a4)
  *TIMER_COMP_PART1 = 0xFFFFFFFF;
    30f0:	c78c                	sw	a1,8(a5)
  *TIMER_COMP_PART2 = (uint32_t)(comp >> 32);
    30f2:	c7d0                	sw	a2,12(a5)
  *TIMER_COMP_PART1 = (uint32_t)comp;
    30f4:	c794                	sw	a3,8(a5)
}
    30f6:	40b2                	lw	ra,12(sp)
  return true;
    30f8:	4505                	li	a0,1
}
    30fa:	0141                	addi	sp,sp,16
    30fc:	8082                	ret
  if (heap_idx == 0 || num_timers == 0) {
    30fe:	fd65                	bnez	a0,30f6 <_deactivate_timer.part.0+0x86>
  *TIMER_COMP_PART1 = 0xFFFFFFFF;
    3100:	200007b7          	lui	a5,0x20000
    3104:	577d                	li	a4,-1
    3106:	c798                	sw	a4,8(a5)
}
    3108:	40b2                	lw	ra,12(sp)
  *TIMER_COMP_PART2 = (uint32_t)(comp >> 32);
    310a:	c7d8                	sw	a4,12(a5)
  *TIMER_COMP_PART1 = (uint32_t)comp;
    310c:	c798                	sw	a4,8(a5)
  return true;
    310e:	4505                	li	a0,1
}
    3110:	0141                	addi	sp,sp,16
    3112:	8082                	ret
    if (heap_idx > 0 &&
    3114:	4214                	lw	a3,0(a2)
    3116:	431c                	lw	a5,0(a4)
    3118:	fad7fde3          	bgeu	a5,a3,30d2 <_deactivate_timer.part.0+0x62>
      sift_up(heap_idx);
    311c:	852e                	mv	a0,a1
    311e:	35fd                	jal	300c <sift_up>
  if (heap_idx == 0 || num_timers == 0) {
    3120:	bfd9                	j	30f6 <_deactivate_timer.part.0+0x86>
      min_heapify(num_timers, heap_idx);
    3122:	3d19                	jal	2f38 <min_heapify>
  if (heap_idx == 0 || num_timers == 0) {
    3124:	100067b7          	lui	a5,0x10006
    3128:	04878613          	addi	a2,a5,72 # 10006048 <timer_heap>
    312c:	bf65                	j	30e4 <_deactivate_timer.part.0+0x74>

0000312e <master_timer_isr>:

void master_timer_isr() {
    312e:	1101                	addi	sp,sp,-32
    3130:	c452                	sw	s4,8(sp)
  // Loop to handle cases where multiple timers expire at the same time,
  // or if a callback execution delays us past the next timer's expiration.
  while (num_timers > 0 && timer_heap[0]->expires_at <= read_time()) {
    3132:	84c1a783          	lw	a5,-1972(gp) # 100005c0 <num_timers>
void master_timer_isr() {
    3136:	ce06                	sw	ra,28(sp)
  while (num_timers > 0 && timer_heap[0]->expires_at <= read_time()) {
    3138:	06f05163          	blez	a5,319a <master_timer_isr+0x6c>
    313c:	ca26                	sw	s1,20(sp)
    313e:	c84a                	sw	s2,16(sp)
    3140:	c64e                	sw	s3,12(sp)
    3142:	100064b7          	lui	s1,0x10006
    3146:	200009b7          	lui	s3,0x20000
    314a:	20000937          	lui	s2,0x20000
    314e:	cc22                	sw	s0,24(sp)
    3150:	c256                	sw	s5,4(sp)
    3152:	04848493          	addi	s1,s1,72 # 10006048 <timer_heap>
    3156:	09a1                	addi	s3,s3,8 # 20000008 <_stack_top+0xfff0008>
    3158:	0931                	addi	s2,s2,12 # 2000000c <_stack_top+0xfff000c>
    315a:	4080                	lw	s0,0(s1)
  uint32_t lo = *TIMER_COMP_PART1;
    315c:	0009a683          	lw	a3,0(s3)
  uint32_t hi = *TIMER_COMP_PART2;
    3160:	00092783          	lw	a5,0(s2)
  while (num_timers > 0 && timer_heap[0]->expires_at <= read_time()) {
    3164:	4058                	lw	a4,4(s0)
    3166:	06e7e263          	bltu	a5,a4,31ca <master_timer_isr+0x9c>
    316a:	04f70d63          	beq	a4,a5,31c4 <master_timer_isr+0x96>

    // 1. Get the timer at the top of the heap
    irq_timer_t *top_timer = timer_heap[0];

    // 2. Run the callback function
    if (top_timer->callback_function != NULL) {
    316e:	481c                	lw	a5,16(s0)
    3170:	c391                	beqz	a5,3174 <master_timer_isr+0x46>
      // Cast the void* to a function pointer and execute it
      void (*callback)(void) = (void (*)(void))top_timer->callback_function;
      callback();
    3172:	9782                	jalr	a5
    }

    // 3. Handle periodic vs absolute
    if (top_timer->period > 0) {
    3174:	441c                	lw	a5,8(s0)
    3176:	4454                	lw	a3,12(s0)
    3178:	00d7e733          	or	a4,a5,a3
    317c:	e31d                	bnez	a4,31a2 <master_timer_isr+0x74>
  if (timer == NULL || !timer->active) {
    317e:	01444783          	lbu	a5,20(s0)
    3182:	c399                	beqz	a5,3188 <master_timer_isr+0x5a>
  timer->active = false;
    3184:	8522                	mv	a0,s0
    3186:	35ed                	jal	3070 <_deactivate_timer.part.0>
  while (num_timers > 0 && timer_heap[0]->expires_at <= read_time()) {
    3188:	84c1aa83          	lw	s5,-1972(gp) # 100005c0 <num_timers>
    318c:	fd5047e3          	bgtz	s5,315a <master_timer_isr+0x2c>
    3190:	4462                	lw	s0,24(sp)
    3192:	44d2                	lw	s1,20(sp)
    3194:	4942                	lw	s2,16(sp)
    3196:	49b2                	lw	s3,12(sp)
    3198:	4a92                	lw	s5,4(sp)
  }

  if (num_timers > 0) {
    set_compare(timer_heap[0]->expires_at);
  }
}
    319a:	40f2                	lw	ra,28(sp)
    319c:	4a22                	lw	s4,8(sp)
    319e:	6105                	addi	sp,sp,32
    31a0:	8082                	ret
      top_timer->expires_at += top_timer->period;
    31a2:	4018                	lw	a4,0(s0)
    31a4:	4050                	lw	a2,4(s0)
      min_heapify(num_timers, 0);
    31a6:	84c1aa83          	lw	s5,-1972(gp) # 100005c0 <num_timers>
      top_timer->expires_at += top_timer->period;
    31aa:	97ba                	add	a5,a5,a4
    31ac:	00e7b733          	sltu	a4,a5,a4
    31b0:	96b2                	add	a3,a3,a2
    31b2:	9736                	add	a4,a4,a3
    31b4:	c01c                	sw	a5,0(s0)
    31b6:	c058                	sw	a4,4(s0)
      min_heapify(num_timers, 0);
    31b8:	8556                	mv	a0,s5
    31ba:	4581                	li	a1,0
    31bc:	3bb5                	jal	2f38 <min_heapify>
  while (num_timers > 0 && timer_heap[0]->expires_at <= read_time()) {
    31be:	f9504ee3          	bgtz	s5,315a <master_timer_isr+0x2c>
    31c2:	b7f9                	j	3190 <master_timer_isr+0x62>
    31c4:	401c                	lw	a5,0(s0)
    31c6:	faf6f4e3          	bgeu	a3,a5,316e <master_timer_isr+0x40>
    set_compare(timer_heap[0]->expires_at);
    31ca:	4098                	lw	a4,0(s1)
  *TIMER_COMP_PART1 = 0xFFFFFFFF;
    31cc:	200007b7          	lui	a5,0x20000
    31d0:	55fd                	li	a1,-1
    set_compare(timer_heap[0]->expires_at);
    31d2:	4350                	lw	a2,4(a4)
    31d4:	4314                	lw	a3,0(a4)
  *TIMER_COMP_PART1 = 0xFFFFFFFF;
    31d6:	c78c                	sw	a1,8(a5)
  *TIMER_COMP_PART2 = (uint32_t)(comp >> 32);
    31d8:	c7d0                	sw	a2,12(a5)
  *TIMER_COMP_PART1 = (uint32_t)comp;
    31da:	c794                	sw	a3,8(a5)
    31dc:	bf55                	j	3190 <master_timer_isr+0x62>

000031de <register_isr_periodic>:
  if (num_timers == MAX_TIMERS) {
    31de:	84c1a883          	lw	a7,-1972(gp) # 100005c0 <num_timers>
    31e2:	04000793          	li	a5,64
    31e6:	0cf88263          	beq	a7,a5,32aa <register_isr_periodic+0xcc>
    if (timer_pool[i].active == false) {
    31ea:	10006837          	lui	a6,0x10006
    31ee:	04880813          	addi	a6,a6,72 # 10006048 <timer_heap>
    31f2:	11484783          	lbu	a5,276(a6)
irq_timer_handler register_isr_periodic(uint64_t period, void *cb) {
    31f6:	1101                	addi	sp,sp,-32
    31f8:	ce06                	sw	ra,28(sp)
    if (timer_pool[i].active == false) {
    31fa:	cbd5                	beqz	a5,32ae <register_isr_periodic+0xd0>
    31fc:	12c80793          	addi	a5,a6,300
  int i = 0;
    3200:	4701                	li	a4,0
    if (timer_pool[i].active == false) {
    3202:	0007c683          	lbu	a3,0(a5) # 20000000 <_stack_top+0xfff0000>
    3206:	07e1                	addi	a5,a5,24
      i++;
    3208:	0705                	addi	a4,a4,1
    if (timer_pool[i].active == false) {
    320a:	fee5                	bnez	a3,3202 <register_isr_periodic+0x24>
  timer_heap[num_timers - 1] = &timer_pool[i];
    320c:	00171793          	slli	a5,a4,0x1
    3210:	00e78333          	add	t1,a5,a4
    3214:	030e                	slli	t1,t1,0x3
    3216:	10080693          	addi	a3,a6,256
    321a:	969a                	add	a3,a3,t1
  uint32_t lo = *TIMER_COMP_PART1;
    321c:	20000e37          	lui	t3,0x20000
  timer_pool[i].expires_at = read_time() + period;
    3220:	97ba                	add	a5,a5,a4
  uint32_t lo = *TIMER_COMP_PART1;
    3222:	008e2703          	lw	a4,8(t3) # 20000008 <_stack_top+0xfff0008>
    3226:	832a                	mv	t1,a0
  uint32_t hi = *TIMER_COMP_PART2;
    3228:	00ce2503          	lw	a0,12(t3)
  timer_pool[i].expires_at = read_time() + period;
    322c:	006702b3          	add	t0,a4,t1
    3230:	00e2b733          	sltu	a4,t0,a4
    3234:	952e                	add	a0,a0,a1
    3236:	078e                	slli	a5,a5,0x3
    3238:	97c2                	add	a5,a5,a6
    323a:	972a                	add	a4,a4,a0
  timer_pool[i].active = true;
    323c:	4385                	li	t2,1
  timer_heap[num_timers - 1] = &timer_pool[i];
    323e:	00289f13          	slli	t5,a7,0x2
  timer_pool[i].expires_at = read_time() + period;
    3242:	10e7a223          	sw	a4,260(a5)
  timer_heap[num_timers - 1] = &timer_pool[i];
    3246:	9f42                	add	t5,t5,a6
  num_timers++;
    3248:	00788733          	add	a4,a7,t2
  sift_up(num_timers - 1);
    324c:	8546                	mv	a0,a7
  timer_pool[i].expires_at = read_time() + period;
    324e:	1057a023          	sw	t0,256(a5)
  timer_pool[i].period = period;
    3252:	1067a423          	sw	t1,264(a5)
    3256:	10b7a623          	sw	a1,268(a5)
  timer_pool[i].callback_function = cb;
    325a:	10c7a823          	sw	a2,272(a5)
  timer_pool[i].active = true;
    325e:	10778a23          	sb	t2,276(a5)
  timer_heap[num_timers - 1] = &timer_pool[i];
    3262:	00df2023          	sw	a3,0(t5)
    3266:	c636                	sw	a3,12(sp)
  num_timers++;
    3268:	84e1a623          	sw	a4,-1972(gp) # 100005c0 <num_timers>
  sift_up(num_timers - 1);
    326c:	3345                	jal	300c <sift_up>
  if (timer_heap[0] == &timer_pool[i]) {
    326e:	100067b7          	lui	a5,0x10006
    3272:	0487a783          	lw	a5,72(a5) # 10006048 <timer_heap>
    3276:	46b2                	lw	a3,12(sp)
    3278:	20000eb7          	lui	t4,0x20000
    327c:	20000e37          	lui	t3,0x20000
    3280:	0eb1                	addi	t4,t4,12 # 2000000c <_stack_top+0xfff000c>
    3282:	0e21                	addi	t3,t3,8 # 20000008 <_stack_top+0xfff0008>
    3284:	00d78663          	beq	a5,a3,3290 <register_isr_periodic+0xb2>
}
    3288:	40f2                	lw	ra,28(sp)
  return new_handler;
    328a:	8536                	mv	a0,a3
}
    328c:	6105                	addi	sp,sp,32
    328e:	8082                	ret
    set_compare(timer_heap[0]->expires_at);
    3290:	42d8                	lw	a4,4(a3)
    3292:	429c                	lw	a5,0(a3)
  *TIMER_COMP_PART1 = 0xFFFFFFFF;
    3294:	567d                	li	a2,-1
    3296:	00ce2023          	sw	a2,0(t3)
}
    329a:	40f2                	lw	ra,28(sp)
  *TIMER_COMP_PART2 = (uint32_t)(comp >> 32);
    329c:	00eea023          	sw	a4,0(t4)
  *TIMER_COMP_PART1 = (uint32_t)comp;
    32a0:	00fe2023          	sw	a5,0(t3)
  return new_handler;
    32a4:	8536                	mv	a0,a3
}
    32a6:	6105                	addi	sp,sp,32
    32a8:	8082                	ret
    return (irq_timer_handler){};
    32aa:	4501                	li	a0,0
}
    32ac:	8082                	ret
    if (timer_pool[i].active == false) {
    32ae:	10080693          	addi	a3,a6,256
  int i = 0;
    32b2:	4701                	li	a4,0
    32b4:	b7a5                	j	321c <register_isr_periodic+0x3e>

000032b6 <register_isr_abs>:
  if (num_timers == MAX_TIMERS) {
    32b6:	84c1a883          	lw	a7,-1972(gp) # 100005c0 <num_timers>
    32ba:	04000793          	li	a5,64
    32be:	0cf88463          	beq	a7,a5,3386 <register_isr_abs+0xd0>
    if (timer_pool[i].active == false) {
    32c2:	10006837          	lui	a6,0x10006
    32c6:	04880813          	addi	a6,a6,72 # 10006048 <timer_heap>
    32ca:	11484783          	lbu	a5,276(a6)
bool register_isr_abs(uint64_t offset, void *cb) {
    32ce:	1101                	addi	sp,sp,-32
    32d0:	ce06                	sw	ra,28(sp)
    if (timer_pool[i].active == false) {
    32d2:	cfc5                	beqz	a5,338a <register_isr_abs+0xd4>
    32d4:	12c80793          	addi	a5,a6,300
  int i = 0;
    32d8:	4701                	li	a4,0
    if (timer_pool[i].active == false) {
    32da:	0007c683          	lbu	a3,0(a5)
    32de:	07e1                	addi	a5,a5,24
      i++;
    32e0:	0705                	addi	a4,a4,1
    if (timer_pool[i].active == false) {
    32e2:	fee5                	bnez	a3,32da <register_isr_abs+0x24>
  timer_heap[num_timers - 1] = &timer_pool[i];
    32e4:	00171793          	slli	a5,a4,0x1
    32e8:	00e786b3          	add	a3,a5,a4
    32ec:	068e                	slli	a3,a3,0x3
    32ee:	10080313          	addi	t1,a6,256
    32f2:	9336                	add	t1,t1,a3
  uint32_t lo = *TIMER_COMP_PART1;
    32f4:	20000e37          	lui	t3,0x20000
    32f8:	008e2683          	lw	a3,8(t3) # 20000008 <_stack_top+0xfff0008>
  uint32_t hi = *TIMER_COMP_PART2;
    32fc:	00ce2f83          	lw	t6,12(t3)
  timer_pool[i].expires_at = read_time() + offset;
    3300:	97ba                	add	a5,a5,a4
    3302:	00a68733          	add	a4,a3,a0
  timer_pool[i].active = true;
    3306:	4285                	li	t0,1
  timer_pool[i].expires_at = read_time() + offset;
    3308:	00bf8533          	add	a0,t6,a1
    330c:	00d736b3          	sltu	a3,a4,a3
  timer_heap[num_timers - 1] = &timer_pool[i];
    3310:	00289593          	slli	a1,a7,0x2
  timer_pool[i].expires_at = read_time() + offset;
    3314:	078e                	slli	a5,a5,0x3
    3316:	97c2                	add	a5,a5,a6
    3318:	96aa                	add	a3,a3,a0
  timer_heap[num_timers - 1] = &timer_pool[i];
    331a:	95c2                	add	a1,a1,a6
  num_timers++;
    331c:	00588fb3          	add	t6,a7,t0
  sift_up(num_timers - 1);
    3320:	8546                	mv	a0,a7
  timer_pool[i].expires_at = read_time() + offset;
    3322:	10d7a223          	sw	a3,260(a5)
    3326:	10e7a023          	sw	a4,256(a5)
  timer_pool[i].period = 0;
    332a:	1007a423          	sw	zero,264(a5)
    332e:	1007a623          	sw	zero,268(a5)
  timer_pool[i].callback_function = cb;
    3332:	10c7a823          	sw	a2,272(a5)
  timer_pool[i].active = true;
    3336:	10578a23          	sb	t0,276(a5)
  timer_heap[num_timers - 1] = &timer_pool[i];
    333a:	0065a023          	sw	t1,0(a1)
    333e:	c61a                	sw	t1,12(sp)
  num_timers++;
    3340:	85f1a623          	sw	t6,-1972(gp) # 100005c0 <num_timers>
  sift_up(num_timers - 1);
    3344:	31e1                	jal	300c <sift_up>
  if (timer_heap[0] == &timer_pool[i]) {
    3346:	100067b7          	lui	a5,0x10006
    334a:	0487a783          	lw	a5,72(a5) # 10006048 <timer_heap>
    334e:	4332                	lw	t1,12(sp)
    3350:	20000eb7          	lui	t4,0x20000
    3354:	20000e37          	lui	t3,0x20000
    3358:	0eb1                	addi	t4,t4,12 # 2000000c <_stack_top+0xfff000c>
    335a:	0e21                	addi	t3,t3,8 # 20000008 <_stack_top+0xfff0008>
    335c:	00678663          	beq	a5,t1,3368 <register_isr_abs+0xb2>
}
    3360:	40f2                	lw	ra,28(sp)
  return true;
    3362:	4505                	li	a0,1
}
    3364:	6105                	addi	sp,sp,32
    3366:	8082                	ret
    set_compare(timer_heap[0]->expires_at);
    3368:	00432703          	lw	a4,4(t1)
    336c:	00032783          	lw	a5,0(t1)
  *TIMER_COMP_PART1 = 0xFFFFFFFF;
    3370:	56fd                	li	a3,-1
    3372:	00de2023          	sw	a3,0(t3)
}
    3376:	40f2                	lw	ra,28(sp)
  *TIMER_COMP_PART2 = (uint32_t)(comp >> 32);
    3378:	00eea023          	sw	a4,0(t4)
  *TIMER_COMP_PART1 = (uint32_t)comp;
    337c:	00fe2023          	sw	a5,0(t3)
  return true;
    3380:	4505                	li	a0,1
}
    3382:	6105                	addi	sp,sp,32
    3384:	8082                	ret
    return false;
    3386:	4501                	li	a0,0
}
    3388:	8082                	ret
    if (timer_pool[i].active == false) {
    338a:	10080313          	addi	t1,a6,256
  int i = 0;
    338e:	4701                	li	a4,0
    3390:	b795                	j	32f4 <register_isr_abs+0x3e>

00003392 <deactivate_timer>:
  if (timer == NULL || !timer->active) {
    3392:	c509                	beqz	a0,339c <deactivate_timer+0xa>
    3394:	01454783          	lbu	a5,20(a0)
    3398:	c391                	beqz	a5,339c <deactivate_timer+0xa>
  timer->active = false;
    339a:	b9d9                	j	3070 <_deactivate_timer.part.0>
}
    339c:	4501                	li	a0,0
    339e:	8082                	ret

000033a0 <_deactivate_timer>:
  if (timer == NULL || !timer->active) {
    33a0:	c509                	beqz	a0,33aa <_deactivate_timer+0xa>
    33a2:	01454783          	lbu	a5,20(a0)
    33a6:	c391                	beqz	a5,33aa <_deactivate_timer+0xa>
  timer->active = false;
    33a8:	b1e1                	j	3070 <_deactivate_timer.part.0>
}
    33aa:	4501                	li	a0,0
    33ac:	8082                	ret

000033ae <uart_isr>:
ring_buffer_t rx_buffer;
ring_buffer_t tx_buffer;

// Define the Interrupt Service Routine
void uart_isr(void) {
  uint32_t irq_status = *UART_IRQ_STATUS;
    33ae:	200027b7          	lui	a5,0x20002
    33b2:	07d1                	addi	a5,a5,20 # 20002014 <_stack_top+0xfff2014>
    33b4:	439c                	lw	a5,0(a5)
void uart_isr(void) {
    33b6:	7179                	addi	sp,sp,-48
    33b8:	d606                	sw	ra,44(sp)

  // Handle Incoming Data
  if (irq_status & IRQ_RX_AVAIL) {
    33ba:	0017f713          	andi	a4,a5,1
    33be:	e705                	bnez	a4,33e6 <uart_isr+0x38>
    char c = (char)(*UART_RX_FIFO);
    insert_rb(&rx_buffer, c); // Push to RX buffer
  }

  // Handle Outgoing Data
  if ((irq_status & IRQ_TX_EMPTY) && (*UART_IRQ_EN & IRQ_TX_EMPTY)) {
    33c0:	0027f713          	andi	a4,a5,2
    33c4:	c711                	beqz	a4,33d0 <uart_isr+0x22>
    33c6:	20002737          	lui	a4,0x20002
    33ca:	4b14                	lw	a3,16(a4)
    33cc:	8a89                	andi	a3,a3,2
    33ce:	ea8d                	bnez	a3,3400 <uart_isr+0x52>
      *UART_IRQ_EN &= ~IRQ_TX_EMPTY;
    }
  }

  // Handle Hardware Errors
  if (irq_status & (IRQ_RX_OVERRUN | IRQ_FRAME_ERROR)) {
    33d0:	8bb1                	andi	a5,a5,12
    33d2:	c799                	beqz	a5,33e0 <uart_isr+0x32>
    *UART_CTRL |= CTRL_CLR_ERRORS; // Clear the hardware error states
    33d4:	200027b7          	lui	a5,0x20002
    33d8:	47d8                	lw	a4,12(a5)
    33da:	00476713          	ori	a4,a4,4
    33de:	c7d8                	sw	a4,12(a5)
  }
}
    33e0:	50b2                	lw	ra,44(sp)
    33e2:	6145                	addi	sp,sp,48
    33e4:	8082                	ret
    char c = (char)(*UART_RX_FIFO);
    33e6:	200026b7          	lui	a3,0x20002
    33ea:	428c                	lw	a1,0(a3)
    insert_rb(&rx_buffer, c); // Push to RX buffer
    33ec:	10006537          	lui	a0,0x10006
    33f0:	74850513          	addi	a0,a0,1864 # 10006748 <rx_buffer>
    33f4:	0ff5f593          	zext.b	a1,a1
    33f8:	c63e                	sw	a5,12(sp)
    33fa:	3c51                	jal	2e8e <insert_rb>
    33fc:	47b2                	lw	a5,12(sp)
    33fe:	b7c9                	j	33c0 <uart_isr+0x12>
    if (pop_rb(&tx_buffer, &c)) {
    3400:	10007537          	lui	a0,0x10007
    3404:	84c50513          	addi	a0,a0,-1972 # 1000684c <tx_buffer>
    3408:	01f10593          	addi	a1,sp,31
    340c:	c63e                	sw	a5,12(sp)
    340e:	345d                	jal	2eb4 <pop_rb>
    3410:	20002737          	lui	a4,0x20002
    3414:	47b2                	lw	a5,12(sp)
    3416:	0741                	addi	a4,a4,16 # 20002010 <_stack_top+0xfff2010>
    3418:	c519                	beqz	a0,3426 <uart_isr+0x78>
      *UART_TX_FIFO = (uint8_t)c;
    341a:	01f14683          	lbu	a3,31(sp)
    341e:	20002737          	lui	a4,0x20002
    3422:	c354                	sw	a3,4(a4)
    3424:	b775                	j	33d0 <uart_isr+0x22>
      *UART_IRQ_EN &= ~IRQ_TX_EMPTY;
    3426:	4314                	lw	a3,0(a4)
    3428:	9af5                	andi	a3,a3,-3
    342a:	c314                	sw	a3,0(a4)
    342c:	b755                	j	33d0 <uart_isr+0x22>

0000342e <uart_init>:

// Initialization function (Call this in main!)
void uart_init(void) {
  init_ring_buffer(&rx_buffer);
    342e:	10006537          	lui	a0,0x10006
void uart_init(void) {
    3432:	1141                	addi	sp,sp,-16
  init_ring_buffer(&rx_buffer);
    3434:	74850513          	addi	a0,a0,1864 # 10006748 <rx_buffer>
void uart_init(void) {
    3438:	c606                	sw	ra,12(sp)
  init_ring_buffer(&rx_buffer);
    343a:	3481                	jal	2e7a <init_ring_buffer>
  init_ring_buffer(&tx_buffer);
    343c:	100067b7          	lui	a5,0x10006
    3440:	74878513          	addi	a0,a5,1864 # 10006748 <rx_buffer>
    3444:	10450513          	addi	a0,a0,260
    3448:	3c0d                	jal	2e7a <init_ring_buffer>

  // Register ISR with the MINA PLIC at priority 1
  reg_UART_irq(uart_isr, 1);
    344a:	4605                	li	a2,1
    344c:	650d                	lui	a0,0x3
    344e:	85b2                	mv	a1,a2
    3450:	3ae50513          	addi	a0,a0,942 # 33ae <uart_isr>
    3454:	4681                	li	a3,0
    3456:	3ac5                	jal	2e46 <reg_irq_handler>

  // Enable the RX interrupt permanently so we never miss incoming data
  *UART_IRQ_EN |= IRQ_RX_AVAIL;
    3458:	200027b7          	lui	a5,0x20002
    345c:	4b98                	lw	a4,16(a5)
}
    345e:	40b2                	lw	ra,12(sp)
  *UART_IRQ_EN |= IRQ_RX_AVAIL;
    3460:	00176713          	ori	a4,a4,1
    3464:	cb98                	sw	a4,16(a5)
}
    3466:	0141                	addi	sp,sp,16
    3468:	8082                	ret

0000346a <uart_putc>:

void uart_putc(char c) {
  // 1. Temporarily disable TX interrupts to check state safely
  *UART_IRQ_EN &= ~IRQ_TX_EMPTY;
    346a:	200027b7          	lui	a5,0x20002
    346e:	4b94                	lw	a3,16(a5)

  // 2. If the software buffer is empty AND the hardware TX FIFO is empty,
  // bypass the software buffer to kickstart the hardware transmission.
  if (tx_buffer.head == tx_buffer.tail && (*UART_STATUS & STATUS_TX_EMPTY)) {
    3470:	10006737          	lui	a4,0x10006
    3474:	74870713          	addi	a4,a4,1864 # 10006748 <rx_buffer>
    3478:	20474583          	lbu	a1,516(a4)
    347c:	20574603          	lbu	a2,517(a4)
  *UART_IRQ_EN &= ~IRQ_TX_EMPTY;
    3480:	ffd6f713          	andi	a4,a3,-3
    3484:	cb98                	sw	a4,16(a5)
  if (tx_buffer.head == tx_buffer.tail && (*UART_STATUS & STATUS_TX_EMPTY)) {
    3486:	04c58463          	beq	a1,a2,34ce <uart_putc+0x64>
void uart_putc(char c) {
    348a:	1141                	addi	sp,sp,-16
    348c:	c422                	sw	s0,8(sp)
    348e:	c04a                	sw	s2,0(sp)
    *UART_IRQ_EN |= IRQ_TX_EMPTY;
  } else {
    // Try to insert while TX IRQ is masked; if the 256-byte buffer is full,
    // re-enable IRQ_TX_EMPTY while waiting so uart_isr() can drain it!
    while (!insert_rb(&tx_buffer, c)) {
      *UART_IRQ_EN |= IRQ_TX_EMPTY;
    3490:	20002437          	lui	s0,0x20002
    3494:	10007937          	lui	s2,0x10007
void uart_putc(char c) {
    3498:	c226                	sw	s1,4(sp)
    349a:	c606                	sw	ra,12(sp)
    349c:	84aa                	mv	s1,a0
    349e:	84c90913          	addi	s2,s2,-1972 # 1000684c <tx_buffer>
      *UART_IRQ_EN |= IRQ_TX_EMPTY;
    34a2:	0441                	addi	s0,s0,16 # 20002010 <_stack_top+0xfff2010>
    34a4:	a029                	j	34ae <uart_putc+0x44>
    34a6:	401c                	lw	a5,0(s0)
    34a8:	0027e793          	ori	a5,a5,2
    34ac:	c01c                	sw	a5,0(s0)
    while (!insert_rb(&tx_buffer, c)) {
    34ae:	85a6                	mv	a1,s1
    34b0:	854a                	mv	a0,s2
    34b2:	3af1                	jal	2e8e <insert_rb>
    34b4:	d96d                	beqz	a0,34a6 <uart_putc+0x3c>
    }
    *UART_IRQ_EN |= IRQ_TX_EMPTY;
    34b6:	200027b7          	lui	a5,0x20002
    34ba:	4b98                	lw	a4,16(a5)
  }
}
    34bc:	40b2                	lw	ra,12(sp)
    34be:	4422                	lw	s0,8(sp)
    *UART_IRQ_EN |= IRQ_TX_EMPTY;
    34c0:	00276713          	ori	a4,a4,2
    34c4:	cb98                	sw	a4,16(a5)
}
    34c6:	4492                	lw	s1,4(sp)
    34c8:	4902                	lw	s2,0(sp)
    34ca:	0141                	addi	sp,sp,16
    34cc:	8082                	ret
  if (tx_buffer.head == tx_buffer.tail && (*UART_STATUS & STATUS_TX_EMPTY)) {
    34ce:	20002737          	lui	a4,0x20002
    34d2:	0721                	addi	a4,a4,8 # 20002008 <_stack_top+0xfff2008>
    34d4:	4318                	lw	a4,0(a4)
    34d6:	8b11                	andi	a4,a4,4
    34d8:	db4d                	beqz	a4,348a <uart_putc+0x20>
    *UART_TX_FIFO = (uint8_t)c;
    34da:	20002737          	lui	a4,0x20002
    34de:	c348                	sw	a0,4(a4)
    *UART_IRQ_EN |= IRQ_TX_EMPTY;
    34e0:	4b98                	lw	a4,16(a5)
    34e2:	00276713          	ori	a4,a4,2
    34e6:	cb98                	sw	a4,16(a5)
    34e8:	8082                	ret

000034ea <uart_try_getc>:

bool uart_try_getc(char *c) { return pop_rb(&rx_buffer, c); }
    34ea:	85aa                	mv	a1,a0
    34ec:	10006537          	lui	a0,0x10006
    34f0:	74850513          	addi	a0,a0,1864 # 10006748 <rx_buffer>
    34f4:	b2c1                	j	2eb4 <pop_rb>

000034f6 <uart_getc>:

char uart_getc(void) {
    34f6:	1101                	addi	sp,sp,-32
    34f8:	cc22                	sw	s0,24(sp)
    34fa:	10006437          	lui	s0,0x10006
    34fe:	ce06                	sw	ra,28(sp)
    3500:	74840413          	addi	s0,s0,1864 # 10006748 <rx_buffer>
bool uart_try_getc(char *c) { return pop_rb(&rx_buffer, c); }
    3504:	00f10593          	addi	a1,sp,15
    3508:	8522                	mv	a0,s0
    350a:	326d                	jal	2eb4 <pop_rb>
  char c;
  // Block only when the software buffer is completely empty
  while (!uart_try_getc(&c)) {
    350c:	dd65                	beqz	a0,3504 <uart_getc+0xe>
    // Busy wait until the ISR receives new data
  }
  return c;
}
    350e:	40f2                	lw	ra,28(sp)
    3510:	4462                	lw	s0,24(sp)
    3512:	00f14503          	lbu	a0,15(sp)
    3516:	6105                	addi	sp,sp,32
    3518:	8082                	ret

0000351a <uart_puts>:

void uart_puts(const char *str) {
    351a:	1141                	addi	sp,sp,-16
    351c:	c422                	sw	s0,8(sp)
    351e:	c606                	sw	ra,12(sp)
    3520:	842a                	mv	s0,a0
  while (*str != '\0') {
    3522:	00054503          	lbu	a0,0(a0)
    3526:	c511                	beqz	a0,3532 <uart_puts+0x18>
    uart_putc(*str);
    3528:	3789                	jal	346a <uart_putc>
  while (*str != '\0') {
    352a:	00144503          	lbu	a0,1(s0)
    str++;
    352e:	0405                	addi	s0,s0,1
  while (*str != '\0') {
    3530:	fd65                	bnez	a0,3528 <uart_puts+0xe>
  }
}
    3532:	40b2                	lw	ra,12(sp)
    3534:	4422                	lw	s0,8(sp)
    3536:	0141                	addi	sp,sp,16
    3538:	8082                	ret

0000353a <uart_polled_putc>:

void uart_polled_putc(char c) {
  // Wait directly on the hardware status register until TX FIFO is empty
  while (!(*UART_STATUS & STATUS_TX_EMPTY))
    353a:	20002737          	lui	a4,0x20002
    353e:	0721                	addi	a4,a4,8 # 20002008 <_stack_top+0xfff2008>
    3540:	431c                	lw	a5,0(a4)
    3542:	8b91                	andi	a5,a5,4
    3544:	dff5                	beqz	a5,3540 <uart_polled_putc+0x6>
    ;
  *UART_TX_FIFO = (uint32_t)c;
    3546:	200027b7          	lui	a5,0x20002
    354a:	c3c8                	sw	a0,4(a5)
}
    354c:	8082                	ret

0000354e <uart_polled_puts>:

void uart_polled_puts(const char *str) {
  while (*str != '\0') {
    354e:	00054683          	lbu	a3,0(a0)
    3552:	ce99                	beqz	a3,3570 <uart_polled_puts+0x22>
  while (!(*UART_STATUS & STATUS_TX_EMPTY))
    3554:	20002737          	lui	a4,0x20002
  *UART_TX_FIFO = (uint32_t)c;
    3558:	20002637          	lui	a2,0x20002
  while (!(*UART_STATUS & STATUS_TX_EMPTY))
    355c:	0721                	addi	a4,a4,8 # 20002008 <_stack_top+0xfff2008>
  *UART_TX_FIFO = (uint32_t)c;
    355e:	0611                	addi	a2,a2,4 # 20002004 <_stack_top+0xfff2004>
  while (!(*UART_STATUS & STATUS_TX_EMPTY))
    3560:	431c                	lw	a5,0(a4)
    3562:	8b91                	andi	a5,a5,4
    3564:	dff5                	beqz	a5,3560 <uart_polled_puts+0x12>
  *UART_TX_FIFO = (uint32_t)c;
    3566:	c214                	sw	a3,0(a2)
  while (*str != '\0') {
    3568:	00154683          	lbu	a3,1(a0)
    uart_polled_putc(*str);
    str++;
    356c:	0505                	addi	a0,a0,1
  while (*str != '\0') {
    356e:	faed                	bnez	a3,3560 <uart_polled_puts+0x12>
  }
}
    3570:	8082                	ret

00003572 <uart_print_hex>:
  while (*str != '\0') {
    3572:	00054683          	lbu	a3,0(a0)

void uart_print_hex(const char *prefix, uint32_t val) {
    3576:	1141                	addi	sp,sp,-16
  while (*str != '\0') {
    3578:	ce99                	beqz	a3,3596 <uart_print_hex+0x24>
  while (!(*UART_STATUS & STATUS_TX_EMPTY))
    357a:	20002737          	lui	a4,0x20002
  *UART_TX_FIFO = (uint32_t)c;
    357e:	20002637          	lui	a2,0x20002
  while (!(*UART_STATUS & STATUS_TX_EMPTY))
    3582:	0721                	addi	a4,a4,8 # 20002008 <_stack_top+0xfff2008>
  *UART_TX_FIFO = (uint32_t)c;
    3584:	0611                	addi	a2,a2,4 # 20002004 <_stack_top+0xfff2004>
  while (!(*UART_STATUS & STATUS_TX_EMPTY))
    3586:	431c                	lw	a5,0(a4)
    3588:	8b91                	andi	a5,a5,4
    358a:	dff5                	beqz	a5,3586 <uart_print_hex+0x14>
  *UART_TX_FIFO = (uint32_t)c;
    358c:	c214                	sw	a3,0(a2)
  while (*str != '\0') {
    358e:	00154683          	lbu	a3,1(a0)
    str++;
    3592:	0505                	addi	a0,a0,1
  while (*str != '\0') {
    3594:	faed                	bnez	a3,3586 <uart_print_hex+0x14>
  uart_polled_puts(prefix);
  char buf[9];
  buf[8] = '\0';
    3596:	00010623          	sb	zero,12(sp)
  for (int i = 7; i >= 0; i--) {
    359a:	005c                	addi	a5,sp,4
    359c:	ffc10513          	addi	a0,sp,-4
    uint32_t nibble = val & 0xF;
    buf[i] = (nibble < 10) ? ('0' + nibble) : ('a' + nibble - 10);
    35a0:	4625                	li	a2,9
    uint32_t nibble = val & 0xF;
    35a2:	00f5f713          	andi	a4,a1,15
    buf[i] = (nibble < 10) ? ('0' + nibble) : ('a' + nibble - 10);
    35a6:	05770693          	addi	a3,a4,87
    35aa:	00e66463          	bltu	a2,a4,35b2 <uart_print_hex+0x40>
    35ae:	03070693          	addi	a3,a4,48
    35b2:	00d783a3          	sb	a3,7(a5) # 20002007 <_stack_top+0xfff2007>
  for (int i = 7; i >= 0; i--) {
    35b6:	17fd                	addi	a5,a5,-1
    val >>= 4;
    35b8:	8191                	srli	a1,a1,0x4
  for (int i = 7; i >= 0; i--) {
    35ba:	fef514e3          	bne	a0,a5,35a2 <uart_print_hex+0x30>
  while (*str != '\0') {
    35be:	00414683          	lbu	a3,4(sp)
    35c2:	c285                	beqz	a3,35e2 <uart_print_hex+0x70>
  while (!(*UART_STATUS & STATUS_TX_EMPTY))
    35c4:	20002737          	lui	a4,0x20002
  *UART_TX_FIFO = (uint32_t)c;
    35c8:	200025b7          	lui	a1,0x20002
  while (!(*UART_STATUS & STATUS_TX_EMPTY))
    35cc:	0721                	addi	a4,a4,8 # 20002008 <_stack_top+0xfff2008>
  *UART_TX_FIFO = (uint32_t)c;
    35ce:	0591                	addi	a1,a1,4 # 20002004 <_stack_top+0xfff2004>
  while (*str != '\0') {
    35d0:	0050                	addi	a2,sp,4
  while (!(*UART_STATUS & STATUS_TX_EMPTY))
    35d2:	431c                	lw	a5,0(a4)
    35d4:	8b91                	andi	a5,a5,4
    35d6:	dff5                	beqz	a5,35d2 <uart_print_hex+0x60>
  *UART_TX_FIFO = (uint32_t)c;
    35d8:	c194                	sw	a3,0(a1)
  while (*str != '\0') {
    35da:	00164683          	lbu	a3,1(a2)
    str++;
    35de:	0605                	addi	a2,a2,1
  while (*str != '\0') {
    35e0:	faed                	bnez	a3,35d2 <uart_print_hex+0x60>
  while (!(*UART_STATUS & STATUS_TX_EMPTY))
    35e2:	20002737          	lui	a4,0x20002
    35e6:	0721                	addi	a4,a4,8 # 20002008 <_stack_top+0xfff2008>
    35e8:	431c                	lw	a5,0(a4)
    35ea:	8b91                	andi	a5,a5,4
    35ec:	dff5                	beqz	a5,35e8 <uart_print_hex+0x76>
  *UART_TX_FIFO = (uint32_t)c;
    35ee:	200027b7          	lui	a5,0x20002
    35f2:	46b5                	li	a3,13
    35f4:	c3d4                	sw	a3,4(a5)
  while (!(*UART_STATUS & STATUS_TX_EMPTY))
    35f6:	00878713          	addi	a4,a5,8 # 20002008 <_stack_top+0xfff2008>
    35fa:	431c                	lw	a5,0(a4)
    35fc:	8b91                	andi	a5,a5,4
    35fe:	dff5                	beqz	a5,35fa <uart_print_hex+0x88>
  *UART_TX_FIFO = (uint32_t)c;
    3600:	200027b7          	lui	a5,0x20002
    3604:	4729                	li	a4,10
    3606:	c3d8                	sw	a4,4(a5)
  }
  uart_polled_puts(buf);
  uart_polled_puts("\r\n");
}
    3608:	0141                	addi	sp,sp,16
    360a:	8082                	ret

0000360c <__udivdi3>:
  DWunion rr;
  UWtype d0, d1, n0, n1, n2;
  UWtype q0, q1;
  UWtype b, bm;

  d0 = dd.s.low;
    360c:	8732                	mv	a4,a2
  d1 = dd.s.high;
    360e:	88b6                	mv	a7,a3
  n0 = nn.s.low;
    3610:	882a                	mv	a6,a0
  n1 = nn.s.high;
    3612:	832e                	mv	t1,a1
	}
    }

#else /* UDIV_NEEDS_NORMALIZATION */

  if (d1 == 0)
    3614:	1c069263          	bnez	a3,37d8 <__udivdi3+0x1cc>
    {
      if (d0 > n1)
    3618:	6795                	lui	a5,0x5
    361a:	08478793          	addi	a5,a5,132 # 5084 <__clz_tab>
    361e:	0ac5fb63          	bgeu	a1,a2,36d4 <__udivdi3+0xc8>
	{
	  /* 0q = nn / 0D */

	  count_leading_zeros (bm, d0);
    3622:	66c1                	lui	a3,0x10
    3624:	08d67e63          	bgeu	a2,a3,36c0 <__udivdi3+0xb4>
    3628:	10063693          	sltiu	a3,a2,256
    362c:	0016b693          	seqz	a3,a3
    3630:	068e                	slli	a3,a3,0x3
    3632:	00d65e33          	srl	t3,a2,a3
    3636:	97f2                	add	a5,a5,t3
    3638:	0007c783          	lbu	a5,0(a5)
    363c:	97b6                	add	a5,a5,a3

	  if (bm != 0)
    363e:	02000693          	li	a3,32
    3642:	00d78d63          	beq	a5,a3,365c <__udivdi3+0x50>
	  count_leading_zeros (bm, d0);
    3646:	8e9d                	sub	a3,a3,a5
	    {
	      /* Normalize, i.e. make the most significant bit of the
		 denominator set.  */

	      d0 = d0 << bm;
	      n1 = (n1 << bm) | (n0 >> (W_TYPE_SIZE - bm));
    3648:	00d59333          	sll	t1,a1,a3
    364c:	00f557b3          	srl	a5,a0,a5
	      d0 = d0 << bm;
    3650:	00d61733          	sll	a4,a2,a3
	      n1 = (n1 << bm) | (n0 >> (W_TYPE_SIZE - bm));
    3654:	0067e333          	or	t1,a5,t1
	      n0 = n0 << bm;
    3658:	00d51833          	sll	a6,a0,a3
	    }

	  udiv_qrnnd (q0, n0, n1, n0, d0);
    365c:	01075513          	srli	a0,a4,0x10
    3660:	02a357b3          	divu	a5,t1,a0
    3664:	01071593          	slli	a1,a4,0x10
    3668:	81c1                	srli	a1,a1,0x10
    366a:	01085693          	srli	a3,a6,0x10
    366e:	02a37333          	remu	t1,t1,a0
    3672:	02f58633          	mul	a2,a1,a5
    3676:	0342                	slli	t1,t1,0x10
    3678:	0066e6b3          	or	a3,a3,t1
    367c:	00c6f863          	bgeu	a3,a2,368c <__udivdi3+0x80>
    3680:	96ba                	add	a3,a3,a4
    3682:	00c6f463          	bgeu	a3,a2,368a <__udivdi3+0x7e>
    3686:	04e6f463          	bgeu	a3,a4,36ce <__udivdi3+0xc2>
    368a:	17fd                	addi	a5,a5,-1
    368c:	8e91                	sub	a3,a3,a2
	      udiv_qrnnd (q1, n1, n2, n1, d0);
	    }

	  /* n1 != d0...  */

	  udiv_qrnnd (q0, n0, n1, n0, d0);
    368e:	02a6d633          	divu	a2,a3,a0
    3692:	0842                	slli	a6,a6,0x10
    3694:	01085813          	srli	a6,a6,0x10
    3698:	02a6f6b3          	remu	a3,a3,a0
    369c:	02c585b3          	mul	a1,a1,a2
    36a0:	06c2                	slli	a3,a3,0x10
    36a2:	00d86833          	or	a6,a6,a3
    36a6:	00b87863          	bgeu	a6,a1,36b6 <__udivdi3+0xaa>
    36aa:	983a                	add	a6,a6,a4
    36ac:	00b87463          	bgeu	a6,a1,36b4 <__udivdi3+0xa8>
    36b0:	12e87263          	bgeu	a6,a4,37d4 <__udivdi3+0x1c8>
    36b4:	167d                	addi	a2,a2,-1
    36b6:	07c2                	slli	a5,a5,0x10
    36b8:	8fd1                	or	a5,a5,a2
#ifdef L_udivdi3
UDWtype
__udivdi3 (UDWtype n, UDWtype d)
{
  return __udivmoddi4 (n, d, (UDWtype *) 0);
}
    36ba:	853e                	mv	a0,a5
    36bc:	85c6                	mv	a1,a7
    36be:	8082                	ret
	  count_leading_zeros (bm, d0);
    36c0:	01000e37          	lui	t3,0x1000
    36c4:	46e1                	li	a3,24
    36c6:	f7c676e3          	bgeu	a2,t3,3632 <__udivdi3+0x26>
    36ca:	46c1                	li	a3,16
    36cc:	b79d                	j	3632 <__udivdi3+0x26>
	  udiv_qrnnd (q0, n0, n1, n0, d0);
    36ce:	17f9                	addi	a5,a5,-2
    36d0:	96ba                	add	a3,a3,a4
    36d2:	bf6d                	j	368c <__udivdi3+0x80>
	  count_leading_zeros (bm, d0);
    36d4:	4681                	li	a3,0
	  if (d0 == 0)
    36d6:	ca09                	beqz	a2,36e8 <__udivdi3+0xdc>
	  count_leading_zeros (bm, d0);
    36d8:	66c1                	lui	a3,0x10
    36da:	04d67e63          	bgeu	a2,a3,3736 <__udivdi3+0x12a>
    36de:	10063693          	sltiu	a3,a2,256
    36e2:	0016b693          	seqz	a3,a3
    36e6:	068e                	slli	a3,a3,0x3
    36e8:	00d658b3          	srl	a7,a2,a3
    36ec:	97c6                	add	a5,a5,a7
    36ee:	0007c783          	lbu	a5,0(a5)
    36f2:	97b6                	add	a5,a5,a3
	  if (bm == 0)
    36f4:	02000693          	li	a3,32
    36f8:	04d79663          	bne	a5,a3,3744 <__udivdi3+0x138>
	      n1 -= d0;
    36fc:	40c58633          	sub	a2,a1,a2
	      q1 = 1;
    3700:	4885                	li	a7,1
	  udiv_qrnnd (q0, n0, n1, n0, d0);
    3702:	01075513          	srli	a0,a4,0x10
    3706:	02a657b3          	divu	a5,a2,a0
    370a:	01071593          	slli	a1,a4,0x10
    370e:	81c1                	srli	a1,a1,0x10
    3710:	01085693          	srli	a3,a6,0x10
    3714:	02a67633          	remu	a2,a2,a0
    3718:	02f58333          	mul	t1,a1,a5
    371c:	0642                	slli	a2,a2,0x10
    371e:	8ed1                	or	a3,a3,a2
    3720:	0066f863          	bgeu	a3,t1,3730 <__udivdi3+0x124>
    3724:	96ba                	add	a3,a3,a4
    3726:	0066f463          	bgeu	a3,t1,372e <__udivdi3+0x122>
    372a:	0ae6f263          	bgeu	a3,a4,37ce <__udivdi3+0x1c2>
    372e:	17fd                	addi	a5,a5,-1
    3730:	406686b3          	sub	a3,a3,t1
    3734:	bfa9                	j	368e <__udivdi3+0x82>
	  count_leading_zeros (bm, d0);
    3736:	010008b7          	lui	a7,0x1000
    373a:	46e1                	li	a3,24
    373c:	fb1676e3          	bgeu	a2,a7,36e8 <__udivdi3+0xdc>
    3740:	46c1                	li	a3,16
    3742:	b75d                	j	36e8 <__udivdi3+0xdc>
    3744:	40f68833          	sub	a6,a3,a5
	      d0 = d0 << bm;
    3748:	01061733          	sll	a4,a2,a6
	      n2 = n1 >> b;
    374c:	00f5d6b3          	srl	a3,a1,a5
	      n1 = (n1 << bm) | (n0 >> b);
    3750:	010595b3          	sll	a1,a1,a6
    3754:	00f557b3          	srl	a5,a0,a5
	      n0 = n0 << bm;
    3758:	01051833          	sll	a6,a0,a6
	      udiv_qrnnd (q1, n1, n2, n1, d0);
    375c:	01075513          	srli	a0,a4,0x10
    3760:	02a6d8b3          	divu	a7,a3,a0
    3764:	01071613          	slli	a2,a4,0x10
    3768:	8241                	srli	a2,a2,0x10
	      n1 = (n1 << bm) | (n0 >> b);
    376a:	8fcd                	or	a5,a5,a1
	      udiv_qrnnd (q1, n1, n2, n1, d0);
    376c:	02a6f6b3          	remu	a3,a3,a0
    3770:	03160333          	mul	t1,a2,a7
    3774:	01069593          	slli	a1,a3,0x10
    3778:	0107d693          	srli	a3,a5,0x10
    377c:	8ecd                	or	a3,a3,a1
    377e:	0066f863          	bgeu	a3,t1,378e <__udivdi3+0x182>
    3782:	96ba                	add	a3,a3,a4
    3784:	0066f463          	bgeu	a3,t1,378c <__udivdi3+0x180>
    3788:	02e6fd63          	bgeu	a3,a4,37c2 <__udivdi3+0x1b6>
    378c:	18fd                	addi	a7,a7,-1 # ffffff <_data_load_start+0xffae3b>
    378e:	406686b3          	sub	a3,a3,t1
    3792:	02a6d5b3          	divu	a1,a3,a0
    3796:	07c2                	slli	a5,a5,0x10
    3798:	83c1                	srli	a5,a5,0x10
    379a:	02a6f6b3          	remu	a3,a3,a0
    379e:	02b60633          	mul	a2,a2,a1
    37a2:	06c2                	slli	a3,a3,0x10
    37a4:	8fd5                	or	a5,a5,a3
    37a6:	00c7f863          	bgeu	a5,a2,37b6 <__udivdi3+0x1aa>
    37aa:	97ba                	add	a5,a5,a4
    37ac:	00c7f463          	bgeu	a5,a2,37b4 <__udivdi3+0x1a8>
    37b0:	00e7fc63          	bgeu	a5,a4,37c8 <__udivdi3+0x1bc>
    37b4:	15fd                	addi	a1,a1,-1
    37b6:	08c2                	slli	a7,a7,0x10
    37b8:	40c78633          	sub	a2,a5,a2
    37bc:	00b8e8b3          	or	a7,a7,a1
    37c0:	b789                	j	3702 <__udivdi3+0xf6>
    37c2:	18f9                	addi	a7,a7,-2
    37c4:	96ba                	add	a3,a3,a4
    37c6:	b7e1                	j	378e <__udivdi3+0x182>
    37c8:	15f9                	addi	a1,a1,-2
    37ca:	97ba                	add	a5,a5,a4
    37cc:	b7ed                	j	37b6 <__udivdi3+0x1aa>
	  udiv_qrnnd (q0, n0, n1, n0, d0);
    37ce:	17f9                	addi	a5,a5,-2
    37d0:	96ba                	add	a3,a3,a4
    37d2:	bfb9                	j	3730 <__udivdi3+0x124>
    37d4:	1679                	addi	a2,a2,-2
    37d6:	b5c5                	j	36b6 <__udivdi3+0xaa>
      if (d1 > n1)
    37d8:	12d5ea63          	bltu	a1,a3,390c <__udivdi3+0x300>
	  count_leading_zeros (bm, d1);
    37dc:	67c1                	lui	a5,0x10
    37de:	02f6fd63          	bgeu	a3,a5,3818 <__udivdi3+0x20c>
    37e2:	1006b793          	sltiu	a5,a3,256
    37e6:	0017b793          	seqz	a5,a5
    37ea:	078e                	slli	a5,a5,0x3
    37ec:	6715                	lui	a4,0x5
    37ee:	00f6d833          	srl	a6,a3,a5
    37f2:	08470713          	addi	a4,a4,132 # 5084 <__clz_tab>
    37f6:	9742                	add	a4,a4,a6
    37f8:	00074703          	lbu	a4,0(a4)
	  if (bm == 0)
    37fc:	02000813          	li	a6,32
	  count_leading_zeros (bm, d1);
    3800:	973e                	add	a4,a4,a5
	  if (bm == 0)
    3802:	03071263          	bne	a4,a6,3826 <__udivdi3+0x21a>
	      if (n1 > d1 || n0 >= d0)
    3806:	00c537b3          	sltu	a5,a0,a2
    380a:	0017b793          	seqz	a5,a5
    380e:	00b6b6b3          	sltu	a3,a3,a1
    3812:	8fd5                	or	a5,a5,a3
	      q1 = 0;
    3814:	4881                	li	a7,0
    3816:	b555                	j	36ba <__udivdi3+0xae>
	  count_leading_zeros (bm, d1);
    3818:	01000737          	lui	a4,0x1000
    381c:	47e1                	li	a5,24
    381e:	fce6f7e3          	bgeu	a3,a4,37ec <__udivdi3+0x1e0>
    3822:	47c1                	li	a5,16
    3824:	b7e1                	j	37ec <__udivdi3+0x1e0>
    3826:	40e80833          	sub	a6,a6,a4
	      d1 = (d1 << bm) | (d0 >> b);
    382a:	00e658b3          	srl	a7,a2,a4
    382e:	010696b3          	sll	a3,a3,a6
    3832:	00d8e8b3          	or	a7,a7,a3
	      udiv_qrnnd (q0, n1, n2, n1, d1);
    3836:	0108de13          	srli	t3,a7,0x10
	      n2 = n1 >> b;
    383a:	00e5d6b3          	srl	a3,a1,a4
	      udiv_qrnnd (q0, n1, n2, n1, d1);
    383e:	03c6d7b3          	divu	a5,a3,t3
    3842:	01089313          	slli	t1,a7,0x10
    3846:	01035313          	srli	t1,t1,0x10
	      n1 = (n1 << bm) | (n0 >> b);
    384a:	010595b3          	sll	a1,a1,a6
    384e:	00e55733          	srl	a4,a0,a4
    3852:	8f4d                	or	a4,a4,a1
	      d0 = d0 << bm;
    3854:	01061633          	sll	a2,a2,a6
	      udiv_qrnnd (q0, n1, n2, n1, d1);
    3858:	03c6f6b3          	remu	a3,a3,t3
    385c:	02f30eb3          	mul	t4,t1,a5
    3860:	01069593          	slli	a1,a3,0x10
    3864:	01075693          	srli	a3,a4,0x10
    3868:	8ecd                	or	a3,a3,a1
    386a:	01d6f863          	bgeu	a3,t4,387a <__udivdi3+0x26e>
    386e:	96c6                	add	a3,a3,a7
    3870:	01d6f463          	bgeu	a3,t4,3878 <__udivdi3+0x26c>
    3874:	0916f663          	bgeu	a3,a7,3900 <__udivdi3+0x2f4>
    3878:	17fd                	addi	a5,a5,-1 # ffff <_data_load_start+0xae3b>
    387a:	41d686b3          	sub	a3,a3,t4
    387e:	03c6d5b3          	divu	a1,a3,t3
    3882:	0742                	slli	a4,a4,0x10
    3884:	8341                	srli	a4,a4,0x10
    3886:	03c6f6b3          	remu	a3,a3,t3
    388a:	02b30333          	mul	t1,t1,a1
    388e:	06c2                	slli	a3,a3,0x10
    3890:	8f55                	or	a4,a4,a3
    3892:	00677863          	bgeu	a4,t1,38a2 <__udivdi3+0x296>
    3896:	9746                	add	a4,a4,a7
    3898:	00677463          	bgeu	a4,t1,38a0 <__udivdi3+0x294>
    389c:	07177563          	bgeu	a4,a7,3906 <__udivdi3+0x2fa>
    38a0:	15fd                	addi	a1,a1,-1
    38a2:	07c2                	slli	a5,a5,0x10
    38a4:	8fcd                	or	a5,a5,a1
    38a6:	40670733          	sub	a4,a4,t1
	      umul_ppmm (m1, m0, q0, d0);
    38aa:	05c2                	slli	a1,a1,0x10
    38ac:	01061313          	slli	t1,a2,0x10
    38b0:	81c1                	srli	a1,a1,0x10
    38b2:	0107d893          	srli	a7,a5,0x10
    38b6:	01035313          	srli	t1,t1,0x10
    38ba:	8241                	srli	a2,a2,0x10
    38bc:	02658e33          	mul	t3,a1,t1
    38c0:	02688333          	mul	t1,a7,t1
    38c4:	010e5693          	srli	a3,t3,0x10
    38c8:	02c585b3          	mul	a1,a1,a2
    38cc:	02c888b3          	mul	a7,a7,a2
    38d0:	959a                	add	a1,a1,t1
    38d2:	96ae                	add	a3,a3,a1
    38d4:	0066f463          	bgeu	a3,t1,38dc <__udivdi3+0x2d0>
    38d8:	6641                	lui	a2,0x10
    38da:	98b2                	add	a7,a7,a2
    38dc:	0106d613          	srli	a2,a3,0x10
    38e0:	9646                	add	a2,a2,a7
	      if (m1 > n1 || (m1 == n1 && m0 > n0))
    38e2:	00c76d63          	bltu	a4,a2,38fc <__udivdi3+0x2f0>
	      umul_ppmm (m1, m0, q0, d0);
    38e6:	0e42                	slli	t3,t3,0x10
    38e8:	06c2                	slli	a3,a3,0x10
    38ea:	010e5e13          	srli	t3,t3,0x10
	      n0 = n0 << bm;
    38ee:	01051533          	sll	a0,a0,a6
	      umul_ppmm (m1, m0, q0, d0);
    38f2:	96f2                	add	a3,a3,t3
	      if (m1 > n1 || (m1 == n1 && m0 > n0))
    38f4:	f2d570e3          	bgeu	a0,a3,3814 <__udivdi3+0x208>
    38f8:	f0c71ee3          	bne	a4,a2,3814 <__udivdi3+0x208>
		  q0--;
    38fc:	17fd                	addi	a5,a5,-1
		  sub_ddmmss (m1, m0, m1, m0, d1, d0);
    38fe:	bf19                	j	3814 <__udivdi3+0x208>
	      udiv_qrnnd (q0, n1, n2, n1, d1);
    3900:	17f9                	addi	a5,a5,-2
    3902:	96c6                	add	a3,a3,a7
    3904:	bf9d                	j	387a <__udivdi3+0x26e>
    3906:	15f9                	addi	a1,a1,-2
    3908:	9746                	add	a4,a4,a7
    390a:	bf61                	j	38a2 <__udivdi3+0x296>
	  q1 = 0;
    390c:	4881                	li	a7,0
	  q0 = 0;
    390e:	4781                	li	a5,0
    3910:	b36d                	j	36ba <__udivdi3+0xae>

00003912 <malloc>:
    3912:	100007b7          	lui	a5,0x10000
    3916:	85aa                	mv	a1,a0
    3918:	57c7a503          	lw	a0,1404(a5) # 1000057c <_impure_ptr>
    391c:	a801                	j	392c <_malloc_r>

0000391e <free>:
    391e:	100007b7          	lui	a5,0x10000
    3922:	85aa                	mv	a1,a0
    3924:	57c7a503          	lw	a0,1404(a5) # 1000057c <_impure_ptr>
    3928:	2450006f          	j	436c <_free_r>

0000392c <_malloc_r>:
    392c:	7139                	addi	sp,sp,-64
    392e:	dc22                	sw	s0,56(sp)
    3930:	de06                	sw	ra,60(sp)
    3932:	00b58793          	addi	a5,a1,11
    3936:	4759                	li	a4,22
    3938:	842a                	mv	s0,a0
    393a:	04f76f63          	bltu	a4,a5,3998 <_malloc_r+0x6c>
    393e:	46c1                	li	a3,16
    3940:	04b6e563          	bltu	a3,a1,398a <_malloc_r+0x5e>
    3944:	2bd5                	jal	3f38 <__malloc_lock>
    3946:	46c1                	li	a3,16
    3948:	4761                	li	a4,24
    394a:	4889                	li	a7,2
    394c:	10000837          	lui	a6,0x10000
    3950:	04080813          	addi	a6,a6,64 # 10000040 <__malloc_av_>
    3954:	9742                	add	a4,a4,a6
    3956:	435c                	lw	a5,4(a4)
    3958:	ff870613          	addi	a2,a4,-8 # fffff8 <_data_load_start+0xffae34>
    395c:	32c78363          	beq	a5,a2,3c82 <_malloc_r+0x356>
    3960:	43d8                	lw	a4,4(a5)
    3962:	47d0                	lw	a2,12(a5)
    3964:	478c                	lw	a1,8(a5)
    3966:	9b71                	andi	a4,a4,-4
    3968:	973e                	add	a4,a4,a5
    396a:	4354                	lw	a3,4(a4)
    396c:	c5d0                	sw	a2,12(a1)
    396e:	c63e                	sw	a5,12(sp)
    3970:	c60c                	sw	a1,8(a2)
    3972:	0016e693          	ori	a3,a3,1
    3976:	8522                	mv	a0,s0
    3978:	c354                	sw	a3,4(a4)
    397a:	23c1                	jal	3f3a <__malloc_unlock>
    397c:	47b2                	lw	a5,12(sp)
    397e:	50f2                	lw	ra,60(sp)
    3980:	5462                	lw	s0,56(sp)
    3982:	00878513          	addi	a0,a5,8
    3986:	6121                	addi	sp,sp,64
    3988:	8082                	ret
    398a:	47b1                	li	a5,12
    398c:	c01c                	sw	a5,0(s0)
    398e:	4501                	li	a0,0
    3990:	50f2                	lw	ra,60(sp)
    3992:	5462                	lw	s0,56(sp)
    3994:	6121                	addi	sp,sp,64
    3996:	8082                	ret
    3998:	ff87f693          	andi	a3,a5,-8
    399c:	00b6b5b3          	sltu	a1,a3,a1
    39a0:	83fd                	srli	a5,a5,0x1f
    39a2:	8ddd                	or	a1,a1,a5
    39a4:	f1fd                	bnez	a1,398a <_malloc_r+0x5e>
    39a6:	c636                	sw	a3,12(sp)
    39a8:	2b41                	jal	3f38 <__malloc_lock>
    39aa:	46b2                	lw	a3,12(sp)
    39ac:	1f700793          	li	a5,503
    39b0:	38d7f263          	bgeu	a5,a3,3d34 <_malloc_r+0x408>
    39b4:	0096d893          	srli	a7,a3,0x9
    39b8:	10088b63          	beqz	a7,3ace <_malloc_r+0x1a2>
    39bc:	4791                	li	a5,4
    39be:	3117e763          	bltu	a5,a7,3ccc <_malloc_r+0x3a0>
    39c2:	0066d893          	srli	a7,a3,0x6
    39c6:	03988e13          	addi	t3,a7,57
    39ca:	003e1513          	slli	a0,t3,0x3
    39ce:	03888893          	addi	a7,a7,56
    39d2:	10000837          	lui	a6,0x10000
    39d6:	04080813          	addi	a6,a6,64 # 10000040 <__malloc_av_>
    39da:	9542                	add	a0,a0,a6
    39dc:	415c                	lw	a5,4(a0)
    39de:	1561                	addi	a0,a0,-8
    39e0:	26f50d63          	beq	a0,a5,3c5a <_malloc_r+0x32e>
    39e4:	433d                	li	t1,15
    39e6:	a039                	j	39f4 <_malloc_r+0xc8>
    39e8:	47cc                	lw	a1,12(a5)
    39ea:	26065a63          	bgez	a2,3c5e <_malloc_r+0x332>
    39ee:	26b50663          	beq	a0,a1,3c5a <_malloc_r+0x32e>
    39f2:	87ae                	mv	a5,a1
    39f4:	43d8                	lw	a4,4(a5)
    39f6:	9b71                	andi	a4,a4,-4
    39f8:	40d70633          	sub	a2,a4,a3
    39fc:	fec356e3          	bge	t1,a2,39e8 <_malloc_r+0xbc>
    3a00:	01082783          	lw	a5,16(a6)
    3a04:	10000e37          	lui	t3,0x10000
    3a08:	048e0e13          	addi	t3,t3,72 # 10000048 <__malloc_av_+0x8>
    3a0c:	25c78463          	beq	a5,t3,3c54 <_malloc_r+0x328>
    3a10:	43c8                	lw	a0,4(a5)
    3a12:	463d                	li	a2,15
    3a14:	9971                	andi	a0,a0,-4
    3a16:	40d50733          	sub	a4,a0,a3
    3a1a:	32e64f63          	blt	a2,a4,3d58 <_malloc_r+0x42c>
    3a1e:	01c82a23          	sw	t3,20(a6)
    3a22:	01c82823          	sw	t3,16(a6)
    3a26:	30075c63          	bgez	a4,3d3e <_malloc_r+0x412>
    3a2a:	1ff00713          	li	a4,511
    3a2e:	00482303          	lw	t1,4(a6)
    3a32:	24a76d63          	bltu	a4,a0,3c8c <_malloc_r+0x360>
    3a36:	ff857713          	andi	a4,a0,-8
    3a3a:	0721                	addi	a4,a4,8
    3a3c:	9742                	add	a4,a4,a6
    3a3e:	430c                	lw	a1,0(a4)
    3a40:	8115                	srli	a0,a0,0x5
    3a42:	4605                	li	a2,1
    3a44:	00a61633          	sll	a2,a2,a0
    3a48:	00c36333          	or	t1,t1,a2
    3a4c:	ff870613          	addi	a2,a4,-8
    3a50:	c78c                	sw	a1,8(a5)
    3a52:	c7d0                	sw	a2,12(a5)
    3a54:	00682223          	sw	t1,4(a6)
    3a58:	c31c                	sw	a5,0(a4)
    3a5a:	c5dc                	sw	a5,12(a1)
    3a5c:	4028d793          	srai	a5,a7,0x2
    3a60:	4505                	li	a0,1
    3a62:	00f51533          	sll	a0,a0,a5
    3a66:	06a36b63          	bltu	t1,a0,3adc <_malloc_r+0x1b0>
    3a6a:	006577b3          	and	a5,a0,t1
    3a6e:	ef89                	bnez	a5,3a88 <_malloc_r+0x15c>
    3a70:	0506                	slli	a0,a0,0x1
    3a72:	ffc8f893          	andi	a7,a7,-4
    3a76:	006577b3          	and	a5,a0,t1
    3a7a:	0891                	addi	a7,a7,4
    3a7c:	e791                	bnez	a5,3a88 <_malloc_r+0x15c>
    3a7e:	0506                	slli	a0,a0,0x1
    3a80:	006577b3          	and	a5,a0,t1
    3a84:	0891                	addi	a7,a7,4
    3a86:	dfe5                	beqz	a5,3a7e <_malloc_r+0x152>
    3a88:	4ebd                	li	t4,15
    3a8a:	00389f13          	slli	t5,a7,0x3
    3a8e:	9f42                	add	t5,t5,a6
    3a90:	837a                	mv	t1,t5
    3a92:	00c32703          	lw	a4,12(t1)
    3a96:	8fc6                	mv	t6,a7
    3a98:	24e30a63          	beq	t1,a4,3cec <_malloc_r+0x3c0>
    3a9c:	4350                	lw	a2,4(a4)
    3a9e:	87ba                	mv	a5,a4
    3aa0:	4758                	lw	a4,12(a4)
    3aa2:	9a71                	andi	a2,a2,-4
    3aa4:	40d605b3          	sub	a1,a2,a3
    3aa8:	24beca63          	blt	t4,a1,3cfc <_malloc_r+0x3d0>
    3aac:	fe05c6e3          	bltz	a1,3a98 <_malloc_r+0x16c>
    3ab0:	963e                	add	a2,a2,a5
    3ab2:	4254                	lw	a3,4(a2)
    3ab4:	478c                	lw	a1,8(a5)
    3ab6:	8522                	mv	a0,s0
    3ab8:	0016e693          	ori	a3,a3,1
    3abc:	c254                	sw	a3,4(a2)
    3abe:	c5d8                	sw	a4,12(a1)
    3ac0:	c70c                	sw	a1,8(a4)
    3ac2:	c63e                	sw	a5,12(sp)
    3ac4:	299d                	jal	3f3a <__malloc_unlock>
    3ac6:	47b2                	lw	a5,12(sp)
    3ac8:	00878513          	addi	a0,a5,8
    3acc:	b5d1                	j	3990 <_malloc_r+0x64>
    3ace:	20000513          	li	a0,512
    3ad2:	04000e13          	li	t3,64
    3ad6:	03f00893          	li	a7,63
    3ada:	bde5                	j	39d2 <_malloc_r+0xa6>
    3adc:	00882783          	lw	a5,8(a6)
    3ae0:	43d8                	lw	a4,4(a5)
    3ae2:	ffc77893          	andi	a7,a4,-4
    3ae6:	40d88733          	sub	a4,a7,a3
    3aea:	01072593          	slti	a1,a4,16
    3aee:	00d8b633          	sltu	a2,a7,a3
    3af2:	8e4d                	or	a2,a2,a1
    3af4:	12060d63          	beqz	a2,3c2e <_malloc_r+0x302>
    3af8:	10000337          	lui	t1,0x10000
    3afc:	8581a603          	lw	a2,-1960(gp) # 100005cc <__malloc_top_pad>
    3b00:	57432583          	lw	a1,1396(t1) # 10000574 <__malloc_sbrk_base>
    3b04:	577d                	li	a4,-1
    3b06:	9636                	add	a2,a2,a3
    3b08:	30e58063          	beq	a1,a4,3e08 <_malloc_r+0x4dc>
    3b0c:	6705                	lui	a4,0x1
    3b0e:	073d                	addi	a4,a4,15 # 100f <get_new_move+0x327>
    3b10:	963a                	add	a2,a2,a4
    3b12:	777d                	lui	a4,0xfffff
    3b14:	8e79                	and	a2,a2,a4
    3b16:	85b2                	mv	a1,a2
    3b18:	8522                	mv	a0,s0
    3b1a:	c842                	sw	a6,16(sp)
    3b1c:	c636                	sw	a3,12(sp)
    3b1e:	ce3e                	sw	a5,28(sp)
    3b20:	cc46                	sw	a7,24(sp)
    3b22:	ca32                	sw	a2,20(sp)
    3b24:	2991                	jal	3f78 <_sbrk_r>
    3b26:	55fd                	li	a1,-1
    3b28:	46b2                	lw	a3,12(sp)
    3b2a:	4842                	lw	a6,16(sp)
    3b2c:	872a                	mv	a4,a0
    3b2e:	0eb50363          	beq	a0,a1,3c14 <_malloc_r+0x2e8>
    3b32:	48e2                	lw	a7,24(sp)
    3b34:	47f2                	lw	a5,28(sp)
    3b36:	4652                	lw	a2,20(sp)
    3b38:	10000337          	lui	t1,0x10000
    3b3c:	01178533          	add	a0,a5,a7
    3b40:	24a76d63          	bltu	a4,a0,3d9a <_malloc_r+0x46e>
    3b44:	10007e37          	lui	t3,0x10007
    3b48:	950e0e13          	addi	t3,t3,-1712 # 10006950 <__malloc_current_mallinfo>
    3b4c:	000e2583          	lw	a1,0(t3)
    3b50:	95b2                	add	a1,a1,a2
    3b52:	00be2023          	sw	a1,0(t3)
    3b56:	32e50d63          	beq	a0,a4,3e90 <_malloc_r+0x564>
    3b5a:	57432f03          	lw	t5,1396(t1) # 10000574 <__malloc_sbrk_base>
    3b5e:	5efd                	li	t4,-1
    3b60:	35df0463          	beq	t5,t4,3ea8 <_malloc_r+0x57c>
    3b64:	40a70533          	sub	a0,a4,a0
    3b68:	95aa                	add	a1,a1,a0
    3b6a:	00be2023          	sw	a1,0(t3)
    3b6e:	00777313          	andi	t1,a4,7
    3b72:	2a030663          	beqz	t1,3e1e <_malloc_r+0x4f2>
    3b76:	9b61                	andi	a4,a4,-8
    3b78:	6585                	lui	a1,0x1
    3b7a:	0721                	addi	a4,a4,8 # fffff008 <_stack_top+0xeffef008>
    3b7c:	05a1                	addi	a1,a1,8 # 1008 <get_new_move+0x320>
    3b7e:	963a                	add	a2,a2,a4
    3b80:	406585b3          	sub	a1,a1,t1
    3b84:	8d91                	sub	a1,a1,a2
    3b86:	05d2                	slli	a1,a1,0x14
    3b88:	81d1                	srli	a1,a1,0x14
    3b8a:	8522                	mv	a0,s0
    3b8c:	d442                	sw	a6,40(sp)
    3b8e:	d272                	sw	t3,36(sp)
    3b90:	d036                	sw	a3,32(sp)
    3b92:	ce3e                	sw	a5,28(sp)
    3b94:	cc46                	sw	a7,24(sp)
    3b96:	ca3a                	sw	a4,20(sp)
    3b98:	c81a                	sw	t1,16(sp)
    3b9a:	c632                	sw	a2,12(sp)
    3b9c:	d62e                	sw	a1,44(sp)
    3b9e:	2ee9                	jal	3f78 <_sbrk_r>
    3ba0:	5efd                	li	t4,-1
    3ba2:	4632                	lw	a2,12(sp)
    3ba4:	4342                	lw	t1,16(sp)
    3ba6:	4752                	lw	a4,20(sp)
    3ba8:	48e2                	lw	a7,24(sp)
    3baa:	47f2                	lw	a5,28(sp)
    3bac:	5682                	lw	a3,32(sp)
    3bae:	5e12                	lw	t3,36(sp)
    3bb0:	5822                	lw	a6,40(sp)
    3bb2:	35d50463          	beq	a0,t4,3efa <_malloc_r+0x5ce>
    3bb6:	55b2                	lw	a1,44(sp)
    3bb8:	8d19                	sub	a0,a0,a4
    3bba:	00b50633          	add	a2,a0,a1
    3bbe:	000e2503          	lw	a0,0(t3)
    3bc2:	00e82423          	sw	a4,8(a6)
    3bc6:	00166613          	ori	a2,a2,1
    3bca:	95aa                	add	a1,a1,a0
    3bcc:	c350                	sw	a2,4(a4)
    3bce:	00be2023          	sw	a1,0(t3)
    3bd2:	03078563          	beq	a5,a6,3bfc <_malloc_r+0x2d0>
    3bd6:	453d                	li	a0,15
    3bd8:	23157363          	bgeu	a0,a7,3dfe <_malloc_r+0x4d2>
    3bdc:	43d0                	lw	a2,4(a5)
    3bde:	ff488713          	addi	a4,a7,-12
    3be2:	9b61                	andi	a4,a4,-8
    3be4:	8a05                	andi	a2,a2,1
    3be6:	8e59                	or	a2,a2,a4
    3be8:	c3d0                	sw	a2,4(a5)
    3bea:	4895                	li	a7,5
    3bec:	00e78633          	add	a2,a5,a4
    3bf0:	01162223          	sw	a7,4(a2) # 10004 <_data_load_start+0xae40>
    3bf4:	01162423          	sw	a7,8(a2)
    3bf8:	2ee56463          	bltu	a0,a4,3ee0 <_malloc_r+0x5b4>
    3bfc:	8541a703          	lw	a4,-1964(gp) # 100005c8 <__malloc_max_sbrked_mem>
    3c00:	00b77463          	bgeu	a4,a1,3c08 <_malloc_r+0x2dc>
    3c04:	84b1aa23          	sw	a1,-1964(gp) # 100005c8 <__malloc_max_sbrked_mem>
    3c08:	8501a703          	lw	a4,-1968(gp) # 100005c4 <__malloc_max_total_mem>
    3c0c:	00b77463          	bgeu	a4,a1,3c14 <_malloc_r+0x2e8>
    3c10:	84b1a823          	sw	a1,-1968(gp) # 100005c4 <__malloc_max_total_mem>
    3c14:	00882783          	lw	a5,8(a6)
    3c18:	43d0                	lw	a2,4(a5)
    3c1a:	9a71                	andi	a2,a2,-4
    3c1c:	40d60733          	sub	a4,a2,a3
    3c20:	01072593          	slti	a1,a4,16
    3c24:	00d63633          	sltu	a2,a2,a3
    3c28:	8e4d                	or	a2,a2,a1
    3c2a:	1c061c63          	bnez	a2,3e02 <_malloc_r+0x4d6>
    3c2e:	0016e613          	ori	a2,a3,1
    3c32:	c3d0                	sw	a2,4(a5)
    3c34:	96be                	add	a3,a3,a5
    3c36:	c63e                	sw	a5,12(sp)
    3c38:	00176713          	ori	a4,a4,1
    3c3c:	00d82423          	sw	a3,8(a6)
    3c40:	8522                	mv	a0,s0
    3c42:	c2d8                	sw	a4,4(a3)
    3c44:	2cdd                	jal	3f3a <__malloc_unlock>
    3c46:	47b2                	lw	a5,12(sp)
    3c48:	50f2                	lw	ra,60(sp)
    3c4a:	5462                	lw	s0,56(sp)
    3c4c:	00878513          	addi	a0,a5,8
    3c50:	6121                	addi	sp,sp,64
    3c52:	8082                	ret
    3c54:	00482303          	lw	t1,4(a6)
    3c58:	b511                	j	3a5c <_malloc_r+0x130>
    3c5a:	88f2                	mv	a7,t3
    3c5c:	b355                	j	3a00 <_malloc_r+0xd4>
    3c5e:	4790                	lw	a2,8(a5)
    3c60:	973e                	add	a4,a4,a5
    3c62:	4354                	lw	a3,4(a4)
    3c64:	c64c                	sw	a1,12(a2)
    3c66:	c63e                	sw	a5,12(sp)
    3c68:	0016e693          	ori	a3,a3,1
    3c6c:	c590                	sw	a2,8(a1)
    3c6e:	8522                	mv	a0,s0
    3c70:	c354                	sw	a3,4(a4)
    3c72:	24e1                	jal	3f3a <__malloc_unlock>
    3c74:	47b2                	lw	a5,12(sp)
    3c76:	50f2                	lw	ra,60(sp)
    3c78:	5462                	lw	s0,56(sp)
    3c7a:	00878513          	addi	a0,a5,8
    3c7e:	6121                	addi	sp,sp,64
    3c80:	8082                	ret
    3c82:	475c                	lw	a5,12(a4)
    3c84:	0889                	addi	a7,a7,2
    3c86:	d6f70de3          	beq	a4,a5,3a00 <_malloc_r+0xd4>
    3c8a:	b9d9                	j	3960 <_malloc_r+0x34>
    3c8c:	00955713          	srli	a4,a0,0x9
    3c90:	4611                	li	a2,4
    3c92:	0ee67c63          	bgeu	a2,a4,3d8a <_malloc_r+0x45e>
    3c96:	4651                	li	a2,20
    3c98:	1ce66363          	bltu	a2,a4,3e5e <_malloc_r+0x532>
    3c9c:	05c70593          	addi	a1,a4,92
    3ca0:	058e                	slli	a1,a1,0x3
    3ca2:	05b70613          	addi	a2,a4,91
    3ca6:	95c2                	add	a1,a1,a6
    3ca8:	4198                	lw	a4,0(a1)
    3caa:	15e1                	addi	a1,a1,-8
    3cac:	00e59663          	bne	a1,a4,3cb8 <_malloc_r+0x38c>
    3cb0:	aab1                	j	3e0c <_malloc_r+0x4e0>
    3cb2:	4718                	lw	a4,8(a4)
    3cb4:	00e58663          	beq	a1,a4,3cc0 <_malloc_r+0x394>
    3cb8:	4350                	lw	a2,4(a4)
    3cba:	9a71                	andi	a2,a2,-4
    3cbc:	fec56be3          	bltu	a0,a2,3cb2 <_malloc_r+0x386>
    3cc0:	474c                	lw	a1,12(a4)
    3cc2:	c7cc                	sw	a1,12(a5)
    3cc4:	c798                	sw	a4,8(a5)
    3cc6:	c59c                	sw	a5,8(a1)
    3cc8:	c75c                	sw	a5,12(a4)
    3cca:	bb49                	j	3a5c <_malloc_r+0x130>
    3ccc:	47d1                	li	a5,20
    3cce:	0f17f263          	bgeu	a5,a7,3db2 <_malloc_r+0x486>
    3cd2:	05400793          	li	a5,84
    3cd6:	1b17e063          	bltu	a5,a7,3e76 <_malloc_r+0x54a>
    3cda:	00c6d893          	srli	a7,a3,0xc
    3cde:	06f88e13          	addi	t3,a7,111
    3ce2:	003e1513          	slli	a0,t3,0x3
    3ce6:	06e88893          	addi	a7,a7,110
    3cea:	b1e5                	j	39d2 <_malloc_r+0xa6>
    3cec:	0f85                	addi	t6,t6,1
    3cee:	003ff793          	andi	a5,t6,3
    3cf2:	0321                	addi	t1,t1,8
    3cf4:	cbf9                	beqz	a5,3dca <_malloc_r+0x49e>
    3cf6:	00c32703          	lw	a4,12(t1)
    3cfa:	bb79                	j	3a98 <_malloc_r+0x16c>
    3cfc:	4788                	lw	a0,8(a5)
    3cfe:	0016e893          	ori	a7,a3,1
    3d02:	0117a223          	sw	a7,4(a5)
    3d06:	c558                	sw	a4,12(a0)
    3d08:	c708                	sw	a0,8(a4)
    3d0a:	96be                	add	a3,a3,a5
    3d0c:	00d82a23          	sw	a3,20(a6)
    3d10:	00d82823          	sw	a3,16(a6)
    3d14:	0015e713          	ori	a4,a1,1
    3d18:	963e                	add	a2,a2,a5
    3d1a:	01c6a623          	sw	t3,12(a3) # 1000c <_data_load_start+0xae48>
    3d1e:	01c6a423          	sw	t3,8(a3)
    3d22:	c2d8                	sw	a4,4(a3)
    3d24:	8522                	mv	a0,s0
    3d26:	c20c                	sw	a1,0(a2)
    3d28:	c63e                	sw	a5,12(sp)
    3d2a:	2c01                	jal	3f3a <__malloc_unlock>
    3d2c:	47b2                	lw	a5,12(sp)
    3d2e:	00878513          	addi	a0,a5,8
    3d32:	b9b9                	j	3990 <_malloc_r+0x64>
    3d34:	0036d893          	srli	a7,a3,0x3
    3d38:	00868713          	addi	a4,a3,8
    3d3c:	b901                	j	394c <_malloc_r+0x20>
    3d3e:	00a786b3          	add	a3,a5,a0
    3d42:	42d8                	lw	a4,4(a3)
    3d44:	c63e                	sw	a5,12(sp)
    3d46:	8522                	mv	a0,s0
    3d48:	00176713          	ori	a4,a4,1
    3d4c:	c2d8                	sw	a4,4(a3)
    3d4e:	22f5                	jal	3f3a <__malloc_unlock>
    3d50:	47b2                	lw	a5,12(sp)
    3d52:	00878513          	addi	a0,a5,8
    3d56:	b92d                	j	3990 <_malloc_r+0x64>
    3d58:	0016e613          	ori	a2,a3,1
    3d5c:	c3d0                	sw	a2,4(a5)
    3d5e:	96be                	add	a3,a3,a5
    3d60:	00d82a23          	sw	a3,20(a6)
    3d64:	00d82823          	sw	a3,16(a6)
    3d68:	00176593          	ori	a1,a4,1
    3d6c:	00a78633          	add	a2,a5,a0
    3d70:	01c6a623          	sw	t3,12(a3)
    3d74:	01c6a423          	sw	t3,8(a3)
    3d78:	c2cc                	sw	a1,4(a3)
    3d7a:	8522                	mv	a0,s0
    3d7c:	c218                	sw	a4,0(a2)
    3d7e:	c63e                	sw	a5,12(sp)
    3d80:	2a6d                	jal	3f3a <__malloc_unlock>
    3d82:	47b2                	lw	a5,12(sp)
    3d84:	00878513          	addi	a0,a5,8
    3d88:	b121                	j	3990 <_malloc_r+0x64>
    3d8a:	00655713          	srli	a4,a0,0x6
    3d8e:	03970593          	addi	a1,a4,57
    3d92:	058e                	slli	a1,a1,0x3
    3d94:	03870613          	addi	a2,a4,56
    3d98:	b739                	j	3ca6 <_malloc_r+0x37a>
    3d9a:	e7079de3          	bne	a5,a6,3c14 <_malloc_r+0x2e8>
    3d9e:	10007e37          	lui	t3,0x10007
    3da2:	950e0e13          	addi	t3,t3,-1712 # 10006950 <__malloc_current_mallinfo>
    3da6:	000e2583          	lw	a1,0(t3)
    3daa:	95b2                	add	a1,a1,a2
    3dac:	00be2023          	sw	a1,0(t3)
    3db0:	b36d                	j	3b5a <_malloc_r+0x22e>
    3db2:	05c88e13          	addi	t3,a7,92
    3db6:	003e1513          	slli	a0,t3,0x3
    3dba:	05b88893          	addi	a7,a7,91
    3dbe:	b911                	j	39d2 <_malloc_r+0xa6>
    3dc0:	008f2783          	lw	a5,8(t5)
    3dc4:	18fd                	addi	a7,a7,-1
    3dc6:	17e79663          	bne	a5,t5,3f32 <_malloc_r+0x606>
    3dca:	0038f793          	andi	a5,a7,3
    3dce:	1f61                	addi	t5,t5,-8
    3dd0:	fbe5                	bnez	a5,3dc0 <_malloc_r+0x494>
    3dd2:	00482703          	lw	a4,4(a6)
    3dd6:	fff54793          	not	a5,a0
    3dda:	8ff9                	and	a5,a5,a4
    3ddc:	00f82223          	sw	a5,4(a6)
    3de0:	0506                	slli	a0,a0,0x1
    3de2:	cea7ede3          	bltu	a5,a0,3adc <_malloc_r+0x1b0>
    3de6:	ce050be3          	beqz	a0,3adc <_malloc_r+0x1b0>
    3dea:	00f57733          	and	a4,a0,a5
    3dee:	e711                	bnez	a4,3dfa <_malloc_r+0x4ce>
    3df0:	0506                	slli	a0,a0,0x1
    3df2:	00f57733          	and	a4,a0,a5
    3df6:	0f91                	addi	t6,t6,4
    3df8:	df65                	beqz	a4,3df0 <_malloc_r+0x4c4>
    3dfa:	88fe                	mv	a7,t6
    3dfc:	b179                	j	3a8a <_malloc_r+0x15e>
    3dfe:	4785                	li	a5,1
    3e00:	c35c                	sw	a5,4(a4)
    3e02:	8522                	mv	a0,s0
    3e04:	2a1d                	jal	3f3a <__malloc_unlock>
    3e06:	b661                	j	398e <_malloc_r+0x62>
    3e08:	0641                	addi	a2,a2,16
    3e0a:	b331                	j	3b16 <_malloc_r+0x1ea>
    3e0c:	8609                	srai	a2,a2,0x2
    3e0e:	4505                	li	a0,1
    3e10:	00c51633          	sll	a2,a0,a2
    3e14:	00c36333          	or	t1,t1,a2
    3e18:	00682223          	sw	t1,4(a6)
    3e1c:	b55d                	j	3cc2 <_malloc_r+0x396>
    3e1e:	00c705b3          	add	a1,a4,a2
    3e22:	40b005b3          	neg	a1,a1
    3e26:	05d2                	slli	a1,a1,0x14
    3e28:	81d1                	srli	a1,a1,0x14
    3e2a:	8522                	mv	a0,s0
    3e2c:	d242                	sw	a6,36(sp)
    3e2e:	d072                	sw	t3,32(sp)
    3e30:	ce36                	sw	a3,28(sp)
    3e32:	cc3e                	sw	a5,24(sp)
    3e34:	ca46                	sw	a7,20(sp)
    3e36:	c832                	sw	a2,16(sp)
    3e38:	c63a                	sw	a4,12(sp)
    3e3a:	d42e                	sw	a1,40(sp)
    3e3c:	2a35                	jal	3f78 <_sbrk_r>
    3e3e:	537d                	li	t1,-1
    3e40:	4732                	lw	a4,12(sp)
    3e42:	4642                	lw	a2,16(sp)
    3e44:	48d2                	lw	a7,20(sp)
    3e46:	47e2                	lw	a5,24(sp)
    3e48:	46f2                	lw	a3,28(sp)
    3e4a:	5e02                	lw	t3,32(sp)
    3e4c:	5812                	lw	a6,36(sp)
    3e4e:	4581                	li	a1,0
    3e50:	d66507e3          	beq	a0,t1,3bbe <_malloc_r+0x292>
    3e54:	55a2                	lw	a1,40(sp)
    3e56:	8d19                	sub	a0,a0,a4
    3e58:	00b50633          	add	a2,a0,a1
    3e5c:	b38d                	j	3bbe <_malloc_r+0x292>
    3e5e:	05400613          	li	a2,84
    3e62:	04e66663          	bltu	a2,a4,3eae <_malloc_r+0x582>
    3e66:	00c55713          	srli	a4,a0,0xc
    3e6a:	06f70593          	addi	a1,a4,111
    3e6e:	058e                	slli	a1,a1,0x3
    3e70:	06e70613          	addi	a2,a4,110
    3e74:	bd0d                	j	3ca6 <_malloc_r+0x37a>
    3e76:	15400793          	li	a5,340
    3e7a:	0517e663          	bltu	a5,a7,3ec6 <_malloc_r+0x59a>
    3e7e:	00f6d893          	srli	a7,a3,0xf
    3e82:	07888e13          	addi	t3,a7,120
    3e86:	003e1513          	slli	a0,t3,0x3
    3e8a:	07788893          	addi	a7,a7,119
    3e8e:	b691                	j	39d2 <_malloc_r+0xa6>
    3e90:	01451e93          	slli	t4,a0,0x14
    3e94:	cc0e93e3          	bnez	t4,3b5a <_malloc_r+0x22e>
    3e98:	00882703          	lw	a4,8(a6)
    3e9c:	00c887b3          	add	a5,a7,a2
    3ea0:	0017e793          	ori	a5,a5,1
    3ea4:	c35c                	sw	a5,4(a4)
    3ea6:	bb99                	j	3bfc <_malloc_r+0x2d0>
    3ea8:	56e32a23          	sw	a4,1396(t1)
    3eac:	b1c9                	j	3b6e <_malloc_r+0x242>
    3eae:	15400613          	li	a2,340
    3eb2:	04e66963          	bltu	a2,a4,3f04 <_malloc_r+0x5d8>
    3eb6:	00f55713          	srli	a4,a0,0xf
    3eba:	07870593          	addi	a1,a4,120
    3ebe:	058e                	slli	a1,a1,0x3
    3ec0:	07770613          	addi	a2,a4,119
    3ec4:	b3cd                	j	3ca6 <_malloc_r+0x37a>
    3ec6:	55400793          	li	a5,1364
    3eca:	0517ed63          	bltu	a5,a7,3f24 <_malloc_r+0x5f8>
    3ece:	0126d893          	srli	a7,a3,0x12
    3ed2:	07d88e13          	addi	t3,a7,125
    3ed6:	003e1513          	slli	a0,t3,0x3
    3eda:	07c88893          	addi	a7,a7,124
    3ede:	bcd5                	j	39d2 <_malloc_r+0xa6>
    3ee0:	00878593          	addi	a1,a5,8
    3ee4:	8522                	mv	a0,s0
    3ee6:	ca42                	sw	a6,20(sp)
    3ee8:	c872                	sw	t3,16(sp)
    3eea:	c636                	sw	a3,12(sp)
    3eec:	2141                	jal	436c <_free_r>
    3eee:	4e42                	lw	t3,16(sp)
    3ef0:	4852                	lw	a6,20(sp)
    3ef2:	46b2                	lw	a3,12(sp)
    3ef4:	000e2583          	lw	a1,0(t3)
    3ef8:	b311                	j	3bfc <_malloc_r+0x2d0>
    3efa:	1361                	addi	t1,t1,-8
    3efc:	961a                	add	a2,a2,t1
    3efe:	8e19                	sub	a2,a2,a4
    3f00:	4581                	li	a1,0
    3f02:	b975                	j	3bbe <_malloc_r+0x292>
    3f04:	55400e93          	li	t4,1364
    3f08:	3f800593          	li	a1,1016
    3f0c:	07e00613          	li	a2,126
    3f10:	d8eeebe3          	bltu	t4,a4,3ca6 <_malloc_r+0x37a>
    3f14:	01255713          	srli	a4,a0,0x12
    3f18:	07d70593          	addi	a1,a4,125
    3f1c:	058e                	slli	a1,a1,0x3
    3f1e:	07c70613          	addi	a2,a4,124
    3f22:	b351                	j	3ca6 <_malloc_r+0x37a>
    3f24:	3f800513          	li	a0,1016
    3f28:	07f00e13          	li	t3,127
    3f2c:	07e00893          	li	a7,126
    3f30:	b44d                	j	39d2 <_malloc_r+0xa6>
    3f32:	00482783          	lw	a5,4(a6)
    3f36:	b56d                	j	3de0 <_malloc_r+0x4b4>

00003f38 <__malloc_lock>:
    3f38:	8082                	ret

00003f3a <__malloc_unlock>:
    3f3a:	8082                	ret

00003f3c <memcmp>:
    3f3c:	468d                	li	a3,3
    3f3e:	00c6fb63          	bgeu	a3,a2,3f54 <memcmp+0x18>
    3f42:	4118                	lw	a4,0(a0)
    3f44:	419c                	lw	a5,0(a1)
    3f46:	00f71863          	bne	a4,a5,3f56 <memcmp+0x1a>
    3f4a:	1671                	addi	a2,a2,-4
    3f4c:	0511                	addi	a0,a0,4
    3f4e:	0591                	addi	a1,a1,4
    3f50:	fec6e9e3          	bltu	a3,a2,3f42 <memcmp+0x6>
    3f54:	c205                	beqz	a2,3f74 <memcmp+0x38>
    3f56:	962a                	add	a2,a2,a0
    3f58:	a019                	j	3f5e <memcmp+0x22>
    3f5a:	00c50d63          	beq	a0,a2,3f74 <memcmp+0x38>
    3f5e:	00054783          	lbu	a5,0(a0)
    3f62:	0005c703          	lbu	a4,0(a1)
    3f66:	0505                	addi	a0,a0,1
    3f68:	0585                	addi	a1,a1,1
    3f6a:	fee788e3          	beq	a5,a4,3f5a <memcmp+0x1e>
    3f6e:	40e78533          	sub	a0,a5,a4
    3f72:	8082                	ret
    3f74:	4501                	li	a0,0
    3f76:	8082                	ret

00003f78 <_sbrk_r>:
    3f78:	1141                	addi	sp,sp,-16
    3f7a:	c422                	sw	s0,8(sp)
    3f7c:	c226                	sw	s1,4(sp)
    3f7e:	84aa                	mv	s1,a0
    3f80:	852e                	mv	a0,a1
    3f82:	c606                	sw	ra,12(sp)
    3f84:	8601a023          	sw	zero,-1952(gp) # 100005d4 <errno>
    3f88:	6af000ef          	jal	4e36 <_sbrk>
    3f8c:	57fd                	li	a5,-1
    3f8e:	00f50763          	beq	a0,a5,3f9c <_sbrk_r+0x24>
    3f92:	40b2                	lw	ra,12(sp)
    3f94:	4422                	lw	s0,8(sp)
    3f96:	4492                	lw	s1,4(sp)
    3f98:	0141                	addi	sp,sp,16
    3f9a:	8082                	ret
    3f9c:	8601a783          	lw	a5,-1952(gp) # 100005d4 <errno>
    3fa0:	dbed                	beqz	a5,3f92 <_sbrk_r+0x1a>
    3fa2:	40b2                	lw	ra,12(sp)
    3fa4:	4422                	lw	s0,8(sp)
    3fa6:	c09c                	sw	a5,0(s1)
    3fa8:	4492                	lw	s1,4(sp)
    3faa:	0141                	addi	sp,sp,16
    3fac:	8082                	ret
	...

00003fb0 <memset>:
    3fb0:	47fd                	li	a5,31
    3fb2:	86aa                	mv	a3,a0
    3fb4:	0ec7fa63          	bgeu	a5,a2,40a8 <memset+0xf8>
    3fb8:	0036f713          	andi	a4,a3,3
    3fbc:	cf19                	beqz	a4,3fda <memset+0x2a>
    3fbe:	00000297          	auipc	t0,0x0
    3fc2:	00271313          	slli	t1,a4,0x2
    3fc6:	929a                	add	t0,t0,t1
    3fc8:	8306                	mv	t1,ra
    3fca:	166280e7          	jalr	358(t0) # 4124 <memset+0x174>
    3fce:	809a                	mv	ra,t1
    3fd0:	1771                	addi	a4,a4,-4
    3fd2:	963a                	add	a2,a2,a4
    3fd4:	8e99                	sub	a3,a3,a4
    3fd6:	0cc7f963          	bgeu	a5,a2,40a8 <memset+0xf8>
    3fda:	e199                	bnez	a1,3fe0 <memset+0x30>
    3fdc:	a821                	j	3ff4 <memset+0x44>
    3fde:	0001                	nop
    3fe0:	0ff5f593          	zext.b	a1,a1
    3fe4:	00859293          	slli	t0,a1,0x8
    3fe8:	0055e5b3          	or	a1,a1,t0
    3fec:	01059293          	slli	t0,a1,0x10
    3ff0:	0055e5b3          	or	a1,a1,t0
    3ff4:	ffc67293          	andi	t0,a2,-4
    3ff8:	00568333          	add	t1,a3,t0
    3ffc:	07c2f293          	andi	t0,t0,124
    4000:	00028e63          	beqz	t0,401c <memset+0x6c>
    4004:	405002b3          	neg	t0,t0
    4008:	08028293          	addi	t0,t0,128
    400c:	405686b3          	sub	a3,a3,t0
    4010:	00000397          	auipc	t2,0x0
    4014:	9396                	add	t2,t2,t0
    4016:	00c38067          	jr	12(t2) # 401c <memset+0x6c>
    401a:	0001                	nop
    401c:	00b6a023          	sw	a1,0(a3)
    4020:	00b6a223          	sw	a1,4(a3)
    4024:	00b6a423          	sw	a1,8(a3)
    4028:	00b6a623          	sw	a1,12(a3)
    402c:	00b6a823          	sw	a1,16(a3)
    4030:	00b6aa23          	sw	a1,20(a3)
    4034:	00b6ac23          	sw	a1,24(a3)
    4038:	00b6ae23          	sw	a1,28(a3)
    403c:	02b6a023          	sw	a1,32(a3)
    4040:	02b6a223          	sw	a1,36(a3)
    4044:	02b6a423          	sw	a1,40(a3)
    4048:	02b6a623          	sw	a1,44(a3)
    404c:	02b6a823          	sw	a1,48(a3)
    4050:	02b6aa23          	sw	a1,52(a3)
    4054:	02b6ac23          	sw	a1,56(a3)
    4058:	02b6ae23          	sw	a1,60(a3)
    405c:	04b6a023          	sw	a1,64(a3)
    4060:	04b6a223          	sw	a1,68(a3)
    4064:	04b6a423          	sw	a1,72(a3)
    4068:	04b6a623          	sw	a1,76(a3)
    406c:	04b6a823          	sw	a1,80(a3)
    4070:	04b6aa23          	sw	a1,84(a3)
    4074:	04b6ac23          	sw	a1,88(a3)
    4078:	04b6ae23          	sw	a1,92(a3)
    407c:	06b6a023          	sw	a1,96(a3)
    4080:	06b6a223          	sw	a1,100(a3)
    4084:	06b6a423          	sw	a1,104(a3)
    4088:	06b6a623          	sw	a1,108(a3)
    408c:	06b6a823          	sw	a1,112(a3)
    4090:	06b6aa23          	sw	a1,116(a3)
    4094:	06b6ac23          	sw	a1,120(a3)
    4098:	06b6ae23          	sw	a1,124(a3)
    409c:	08068693          	addi	a3,a3,128
    40a0:	f666eee3          	bltu	a3,t1,401c <memset+0x6c>
    40a4:	8a0d                	andi	a2,a2,3
    40a6:	c659                	beqz	a2,4134 <memset+0x184>
    40a8:	00000297          	auipc	t0,0x0
    40ac:	40c78633          	sub	a2,a5,a2
    40b0:	060a                	slli	a2,a2,0x2
    40b2:	92b2                	add	t0,t0,a2
    40b4:	01028067          	jr	16(t0) # 40b8 <memset+0x108>
    40b8:	00b68f23          	sb	a1,30(a3)
    40bc:	00b68ea3          	sb	a1,29(a3)
    40c0:	00b68e23          	sb	a1,28(a3)
    40c4:	00b68da3          	sb	a1,27(a3)
    40c8:	00b68d23          	sb	a1,26(a3)
    40cc:	00b68ca3          	sb	a1,25(a3)
    40d0:	00b68c23          	sb	a1,24(a3)
    40d4:	00b68ba3          	sb	a1,23(a3)
    40d8:	00b68b23          	sb	a1,22(a3)
    40dc:	00b68aa3          	sb	a1,21(a3)
    40e0:	00b68a23          	sb	a1,20(a3)
    40e4:	00b689a3          	sb	a1,19(a3)
    40e8:	00b68923          	sb	a1,18(a3)
    40ec:	00b688a3          	sb	a1,17(a3)
    40f0:	00b68823          	sb	a1,16(a3)
    40f4:	00b687a3          	sb	a1,15(a3)
    40f8:	00b68723          	sb	a1,14(a3)
    40fc:	00b686a3          	sb	a1,13(a3)
    4100:	00b68623          	sb	a1,12(a3)
    4104:	00b685a3          	sb	a1,11(a3)
    4108:	00b68523          	sb	a1,10(a3)
    410c:	00b684a3          	sb	a1,9(a3)
    4110:	00b68423          	sb	a1,8(a3)
    4114:	00b683a3          	sb	a1,7(a3)
    4118:	00b68323          	sb	a1,6(a3)
    411c:	00b682a3          	sb	a1,5(a3)
    4120:	00b68223          	sb	a1,4(a3)
    4124:	00b681a3          	sb	a1,3(a3)
    4128:	00b68123          	sb	a1,2(a3)
    412c:	00b680a3          	sb	a1,1(a3)
    4130:	00b68023          	sb	a1,0(a3)
    4134:	8082                	ret

00004136 <memcpy>:
    4136:	478d                	li	a5,3
    4138:	00c50733          	add	a4,a0,a2
    413c:	08c7f363          	bgeu	a5,a2,41c2 <memcpy+0x8c>
    4140:	00a5c7b3          	xor	a5,a1,a0
    4144:	8b8d                	andi	a5,a5,3
    4146:	e7d5                	bnez	a5,41f2 <memcpy+0xbc>
    4148:	00357693          	andi	a3,a0,3
    414c:	87aa                	mv	a5,a0
    414e:	12069863          	bnez	a3,427e <memcpy+0x148>
    4152:	ffc77613          	andi	a2,a4,-4
    4156:	40f60833          	sub	a6,a2,a5
    415a:	02000693          	li	a3,32
    415e:	0106c563          	blt	a3,a6,4168 <memcpy+0x32>
    4162:	06e7ed63          	bltu	a5,a4,41dc <memcpy+0xa6>
    4166:	8082                	ret
    4168:	0005a803          	lw	a6,0(a1)
    416c:	0045a283          	lw	t0,4(a1)
    4170:	0085af83          	lw	t6,8(a1)
    4174:	00c5af03          	lw	t5,12(a1)
    4178:	0105ae83          	lw	t4,16(a1)
    417c:	0145ae03          	lw	t3,20(a1)
    4180:	0185a303          	lw	t1,24(a1)
    4184:	01c5a883          	lw	a7,28(a1)
    4188:	02458593          	addi	a1,a1,36
    418c:	0107a023          	sw	a6,0(a5)
    4190:	ffc5a803          	lw	a6,-4(a1)
    4194:	0057a223          	sw	t0,4(a5)
    4198:	01f7a423          	sw	t6,8(a5)
    419c:	01e7a623          	sw	t5,12(a5)
    41a0:	01d7a823          	sw	t4,16(a5)
    41a4:	01c7aa23          	sw	t3,20(a5)
    41a8:	0067ac23          	sw	t1,24(a5)
    41ac:	0117ae23          	sw	a7,28(a5)
    41b0:	02478793          	addi	a5,a5,36
    41b4:	ff07ae23          	sw	a6,-4(a5)
    41b8:	40f60833          	sub	a6,a2,a5
    41bc:	fb06c6e3          	blt	a3,a6,4168 <memcpy+0x32>
    41c0:	b74d                	j	4162 <memcpy+0x2c>
    41c2:	fae572e3          	bgeu	a0,a4,4166 <memcpy+0x30>
    41c6:	962e                	add	a2,a2,a1
    41c8:	87aa                	mv	a5,a0
    41ca:	0005c703          	lbu	a4,0(a1)
    41ce:	0585                	addi	a1,a1,1
    41d0:	0785                	addi	a5,a5,1
    41d2:	fee78fa3          	sb	a4,-1(a5)
    41d6:	fec59ae3          	bne	a1,a2,41ca <memcpy+0x94>
    41da:	8082                	ret
    41dc:	8f1d                	sub	a4,a4,a5
    41de:	972e                	add	a4,a4,a1
    41e0:	0005c683          	lbu	a3,0(a1)
    41e4:	0585                	addi	a1,a1,1
    41e6:	0785                	addi	a5,a5,1
    41e8:	fed78fa3          	sb	a3,-1(a5)
    41ec:	feb71ae3          	bne	a4,a1,41e0 <memcpy+0xaa>
    41f0:	8082                	ret
    41f2:	40a008b3          	neg	a7,a0
    41f6:	0038f893          	andi	a7,a7,3
    41fa:	01150eb3          	add	t4,a0,a7
    41fe:	87aa                	mv	a5,a0
    4200:	98ae                	add	a7,a7,a1
    4202:	01d57a63          	bgeu	a0,t4,4216 <memcpy+0xe0>
    4206:	0005c683          	lbu	a3,0(a1)
    420a:	0585                	addi	a1,a1,1
    420c:	0785                	addi	a5,a5,1
    420e:	fed78fa3          	sb	a3,-1(a5)
    4212:	feb89ae3          	bne	a7,a1,4206 <memcpy+0xd0>
    4216:	ffc77313          	andi	t1,a4,-4
    421a:	86c6                	mv	a3,a7
    421c:	046ef363          	bgeu	t4,t1,4262 <memcpy+0x12c>
    4220:	87c6                	mv	a5,a7
    4222:	8876                	mv	a6,t4
    4224:	0017c583          	lbu	a1,1(a5)
    4228:	0007ce03          	lbu	t3,0(a5)
    422c:	0027c603          	lbu	a2,2(a5)
    4230:	0037c683          	lbu	a3,3(a5)
    4234:	05a2                	slli	a1,a1,0x8
    4236:	01c5e5b3          	or	a1,a1,t3
    423a:	0642                	slli	a2,a2,0x10
    423c:	8e4d                	or	a2,a2,a1
    423e:	06e2                	slli	a3,a3,0x18
    4240:	0811                	addi	a6,a6,4
    4242:	8ed1                	or	a3,a3,a2
    4244:	fed82e23          	sw	a3,-4(a6)
    4248:	0791                	addi	a5,a5,4
    424a:	fc686de3          	bltu	a6,t1,4224 <memcpy+0xee>
    424e:	fff30793          	addi	a5,t1,-1
    4252:	41d787b3          	sub	a5,a5,t4
    4256:	9bf1                	andi	a5,a5,-4
    4258:	0891                	addi	a7,a7,4
    425a:	0e91                	addi	t4,t4,4
    425c:	00f886b3          	add	a3,a7,a5
    4260:	9ebe                	add	t4,t4,a5
    4262:	f0eef2e3          	bgeu	t4,a4,4166 <memcpy+0x30>
    4266:	41d70733          	sub	a4,a4,t4
    426a:	9736                	add	a4,a4,a3
    426c:	0006c783          	lbu	a5,0(a3)
    4270:	0685                	addi	a3,a3,1
    4272:	0e85                	addi	t4,t4,1
    4274:	fefe8fa3          	sb	a5,-1(t4)
    4278:	fee69ae3          	bne	a3,a4,426c <memcpy+0x136>
    427c:	8082                	ret
    427e:	4811                	li	a6,4
    4280:	40d80833          	sub	a6,a6,a3
    4284:	010507b3          	add	a5,a0,a6
    4288:	86aa                	mv	a3,a0
    428a:	982e                	add	a6,a6,a1
    428c:	00f57a63          	bgeu	a0,a5,42a0 <memcpy+0x16a>
    4290:	0005c603          	lbu	a2,0(a1)
    4294:	0585                	addi	a1,a1,1
    4296:	0685                	addi	a3,a3,1
    4298:	fec68fa3          	sb	a2,-1(a3)
    429c:	feb81ae3          	bne	a6,a1,4290 <memcpy+0x15a>
    42a0:	85c2                	mv	a1,a6
    42a2:	bd45                	j	4152 <memcpy+0x1c>

000042a4 <_malloc_trim_r>:
    42a4:	1101                	addi	sp,sp,-32
    42a6:	c84a                	sw	s2,16(sp)
    42a8:	10000937          	lui	s2,0x10000
    42ac:	cc22                	sw	s0,24(sp)
    42ae:	ca26                	sw	s1,20(sp)
    42b0:	c64e                	sw	s3,12(sp)
    42b2:	842e                	mv	s0,a1
    42b4:	ce06                	sw	ra,28(sp)
    42b6:	89aa                	mv	s3,a0
    42b8:	04090913          	addi	s2,s2,64 # 10000040 <__malloc_av_>
    42bc:	39b5                	jal	3f38 <__malloc_lock>
    42be:	00892783          	lw	a5,8(s2)
    42c2:	6705                	lui	a4,0x1
    42c4:	43c4                	lw	s1,4(a5)
    42c6:	98f1                	andi	s1,s1,-4
    42c8:	7f048793          	addi	a5,s1,2032
    42cc:	7ff78793          	addi	a5,a5,2047
    42d0:	40878433          	sub	s0,a5,s0
    42d4:	8031                	srli	s0,s0,0xc
    42d6:	147d                	addi	s0,s0,-1
    42d8:	0432                	slli	s0,s0,0xc
    42da:	00e44a63          	blt	s0,a4,42ee <_malloc_trim_r+0x4a>
    42de:	4581                	li	a1,0
    42e0:	854e                	mv	a0,s3
    42e2:	3959                	jal	3f78 <_sbrk_r>
    42e4:	00892783          	lw	a5,8(s2)
    42e8:	97a6                	add	a5,a5,s1
    42ea:	00f50c63          	beq	a0,a5,4302 <_malloc_trim_r+0x5e>
    42ee:	854e                	mv	a0,s3
    42f0:	31a9                	jal	3f3a <__malloc_unlock>
    42f2:	40f2                	lw	ra,28(sp)
    42f4:	4462                	lw	s0,24(sp)
    42f6:	44d2                	lw	s1,20(sp)
    42f8:	4942                	lw	s2,16(sp)
    42fa:	49b2                	lw	s3,12(sp)
    42fc:	4501                	li	a0,0
    42fe:	6105                	addi	sp,sp,32
    4300:	8082                	ret
    4302:	408005b3          	neg	a1,s0
    4306:	854e                	mv	a0,s3
    4308:	3985                	jal	3f78 <_sbrk_r>
    430a:	57fd                	li	a5,-1
    430c:	02f50963          	beq	a0,a5,433e <_malloc_trim_r+0x9a>
    4310:	10007737          	lui	a4,0x10007
    4314:	00892683          	lw	a3,8(s2)
    4318:	95072783          	lw	a5,-1712(a4) # 10006950 <__malloc_current_mallinfo>
    431c:	8c81                	sub	s1,s1,s0
    431e:	0014e493          	ori	s1,s1,1
    4322:	854e                	mv	a0,s3
    4324:	8f81                	sub	a5,a5,s0
    4326:	c2c4                	sw	s1,4(a3)
    4328:	94f72823          	sw	a5,-1712(a4)
    432c:	3139                	jal	3f3a <__malloc_unlock>
    432e:	40f2                	lw	ra,28(sp)
    4330:	4462                	lw	s0,24(sp)
    4332:	44d2                	lw	s1,20(sp)
    4334:	4942                	lw	s2,16(sp)
    4336:	49b2                	lw	s3,12(sp)
    4338:	4505                	li	a0,1
    433a:	6105                	addi	sp,sp,32
    433c:	8082                	ret
    433e:	4581                	li	a1,0
    4340:	854e                	mv	a0,s3
    4342:	391d                	jal	3f78 <_sbrk_r>
    4344:	00892703          	lw	a4,8(s2)
    4348:	46bd                	li	a3,15
    434a:	40e507b3          	sub	a5,a0,a4
    434e:	faf6d0e3          	bge	a3,a5,42ee <_malloc_trim_r+0x4a>
    4352:	100006b7          	lui	a3,0x10000
    4356:	5746a603          	lw	a2,1396(a3) # 10000574 <__malloc_sbrk_base>
    435a:	0017e793          	ori	a5,a5,1
    435e:	100076b7          	lui	a3,0x10007
    4362:	8d11                	sub	a0,a0,a2
    4364:	c35c                	sw	a5,4(a4)
    4366:	94a6a823          	sw	a0,-1712(a3) # 10006950 <__malloc_current_mallinfo>
    436a:	b751                	j	42ee <_malloc_trim_r+0x4a>

0000436c <_free_r>:
    436c:	c1e5                	beqz	a1,444c <_free_r+0xe0>
    436e:	1101                	addi	sp,sp,-32
    4370:	cc22                	sw	s0,24(sp)
    4372:	c62e                	sw	a1,12(sp)
    4374:	842a                	mv	s0,a0
    4376:	ce06                	sw	ra,28(sp)
    4378:	36c1                	jal	3f38 <__malloc_lock>
    437a:	45b2                	lw	a1,12(sp)
    437c:	10000837          	lui	a6,0x10000
    4380:	04080813          	addi	a6,a6,64 # 10000040 <__malloc_av_>
    4384:	ffc5a503          	lw	a0,-4(a1)
    4388:	ff858713          	addi	a4,a1,-8
    438c:	00882883          	lw	a7,8(a6)
    4390:	ffe57793          	andi	a5,a0,-2
    4394:	00f70633          	add	a2,a4,a5
    4398:	4254                	lw	a3,4(a2)
    439a:	00157313          	andi	t1,a0,1
    439e:	9af1                	andi	a3,a3,-4
    43a0:	12c88063          	beq	a7,a2,44c0 <_free_r+0x154>
    43a4:	c254                	sw	a3,4(a2)
    43a6:	00d608b3          	add	a7,a2,a3
    43aa:	0048a883          	lw	a7,4(a7)
    43ae:	0018f893          	andi	a7,a7,1
    43b2:	06031863          	bnez	t1,4422 <_free_r+0xb6>
    43b6:	ff85a303          	lw	t1,-8(a1)
    43ba:	100005b7          	lui	a1,0x10000
    43be:	04858593          	addi	a1,a1,72 # 10000048 <__malloc_av_+0x8>
    43c2:	40670733          	sub	a4,a4,t1
    43c6:	4708                	lw	a0,8(a4)
    43c8:	979a                	add	a5,a5,t1
    43ca:	0cb50e63          	beq	a0,a1,44a6 <_free_r+0x13a>
    43ce:	00c72303          	lw	t1,12(a4)
    43d2:	00652623          	sw	t1,12(a0)
    43d6:	00a32423          	sw	a0,8(t1)
    43da:	10088e63          	beqz	a7,44f6 <_free_r+0x18a>
    43de:	0017e693          	ori	a3,a5,1
    43e2:	c354                	sw	a3,4(a4)
    43e4:	c21c                	sw	a5,0(a2)
    43e6:	1ff00693          	li	a3,511
    43ea:	06f6eb63          	bltu	a3,a5,4460 <_free_r+0xf4>
    43ee:	ff87f693          	andi	a3,a5,-8
    43f2:	06a1                	addi	a3,a3,8
    43f4:	00482583          	lw	a1,4(a6)
    43f8:	96c2                	add	a3,a3,a6
    43fa:	4290                	lw	a2,0(a3)
    43fc:	0057d513          	srli	a0,a5,0x5
    4400:	4785                	li	a5,1
    4402:	00a797b3          	sll	a5,a5,a0
    4406:	8fcd                	or	a5,a5,a1
    4408:	ff868593          	addi	a1,a3,-8
    440c:	c710                	sw	a2,8(a4)
    440e:	c74c                	sw	a1,12(a4)
    4410:	00f82223          	sw	a5,4(a6)
    4414:	c298                	sw	a4,0(a3)
    4416:	c658                	sw	a4,12(a2)
    4418:	8522                	mv	a0,s0
    441a:	4462                	lw	s0,24(sp)
    441c:	40f2                	lw	ra,28(sp)
    441e:	6105                	addi	sp,sp,32
    4420:	be29                	j	3f3a <__malloc_unlock>
    4422:	02089663          	bnez	a7,444e <_free_r+0xe2>
    4426:	100005b7          	lui	a1,0x10000
    442a:	97b6                	add	a5,a5,a3
    442c:	04858593          	addi	a1,a1,72 # 10000048 <__malloc_av_+0x8>
    4430:	4614                	lw	a3,8(a2)
    4432:	0017e893          	ori	a7,a5,1
    4436:	00f70533          	add	a0,a4,a5
    443a:	0eb68a63          	beq	a3,a1,452e <_free_r+0x1c2>
    443e:	4650                	lw	a2,12(a2)
    4440:	c6d0                	sw	a2,12(a3)
    4442:	c614                	sw	a3,8(a2)
    4444:	01172223          	sw	a7,4(a4)
    4448:	c11c                	sw	a5,0(a0)
    444a:	bf71                	j	43e6 <_free_r+0x7a>
    444c:	8082                	ret
    444e:	00156513          	ori	a0,a0,1
    4452:	fea5ae23          	sw	a0,-4(a1)
    4456:	c21c                	sw	a5,0(a2)
    4458:	1ff00693          	li	a3,511
    445c:	f8f6f9e3          	bgeu	a3,a5,43ee <_free_r+0x82>
    4460:	0097d693          	srli	a3,a5,0x9
    4464:	4611                	li	a2,4
    4466:	08d66a63          	bltu	a2,a3,44fa <_free_r+0x18e>
    446a:	0067d693          	srli	a3,a5,0x6
    446e:	03968593          	addi	a1,a3,57
    4472:	058e                	slli	a1,a1,0x3
    4474:	03868613          	addi	a2,a3,56
    4478:	95c2                	add	a1,a1,a6
    447a:	4194                	lw	a3,0(a1)
    447c:	15e1                	addi	a1,a1,-8
    447e:	00d59663          	bne	a1,a3,448a <_free_r+0x11e>
    4482:	a0c1                	j	4542 <_free_r+0x1d6>
    4484:	4694                	lw	a3,8(a3)
    4486:	00d58663          	beq	a1,a3,4492 <_free_r+0x126>
    448a:	42d0                	lw	a2,4(a3)
    448c:	9a71                	andi	a2,a2,-4
    448e:	fec7ebe3          	bltu	a5,a2,4484 <_free_r+0x118>
    4492:	46cc                	lw	a1,12(a3)
    4494:	c74c                	sw	a1,12(a4)
    4496:	c714                	sw	a3,8(a4)
    4498:	8522                	mv	a0,s0
    449a:	4462                	lw	s0,24(sp)
    449c:	40f2                	lw	ra,28(sp)
    449e:	c598                	sw	a4,8(a1)
    44a0:	c6d8                	sw	a4,12(a3)
    44a2:	6105                	addi	sp,sp,32
    44a4:	bc59                	j	3f3a <__malloc_unlock>
    44a6:	06089963          	bnez	a7,4518 <_free_r+0x1ac>
    44aa:	464c                	lw	a1,12(a2)
    44ac:	4610                	lw	a2,8(a2)
    44ae:	96be                	add	a3,a3,a5
    44b0:	0016e793          	ori	a5,a3,1
    44b4:	c64c                	sw	a1,12(a2)
    44b6:	c590                	sw	a2,8(a1)
    44b8:	c35c                	sw	a5,4(a4)
    44ba:	9736                	add	a4,a4,a3
    44bc:	c314                	sw	a3,0(a4)
    44be:	bfa9                	j	4418 <_free_r+0xac>
    44c0:	96be                	add	a3,a3,a5
    44c2:	00031a63          	bnez	t1,44d6 <_free_r+0x16a>
    44c6:	ff85a783          	lw	a5,-8(a1)
    44ca:	8f1d                	sub	a4,a4,a5
    44cc:	4710                	lw	a2,8(a4)
    44ce:	96be                	add	a3,a3,a5
    44d0:	475c                	lw	a5,12(a4)
    44d2:	c65c                	sw	a5,12(a2)
    44d4:	c790                	sw	a2,8(a5)
    44d6:	100007b7          	lui	a5,0x10000
    44da:	0016e613          	ori	a2,a3,1
    44de:	5787a783          	lw	a5,1400(a5) # 10000578 <__malloc_trim_threshold>
    44e2:	c350                	sw	a2,4(a4)
    44e4:	00e82423          	sw	a4,8(a6)
    44e8:	f2f6e8e3          	bltu	a3,a5,4418 <_free_r+0xac>
    44ec:	8581a583          	lw	a1,-1960(gp) # 100005cc <__malloc_top_pad>
    44f0:	8522                	mv	a0,s0
    44f2:	3b4d                	jal	42a4 <_malloc_trim_r>
    44f4:	b715                	j	4418 <_free_r+0xac>
    44f6:	97b6                	add	a5,a5,a3
    44f8:	bf25                	j	4430 <_free_r+0xc4>
    44fa:	4651                	li	a2,20
    44fc:	02d67363          	bgeu	a2,a3,4522 <_free_r+0x1b6>
    4500:	05400613          	li	a2,84
    4504:	04d66963          	bltu	a2,a3,4556 <_free_r+0x1ea>
    4508:	00c7d693          	srli	a3,a5,0xc
    450c:	06f68593          	addi	a1,a3,111
    4510:	058e                	slli	a1,a1,0x3
    4512:	06e68613          	addi	a2,a3,110
    4516:	b78d                	j	4478 <_free_r+0x10c>
    4518:	0017e693          	ori	a3,a5,1
    451c:	c354                	sw	a3,4(a4)
    451e:	c21c                	sw	a5,0(a2)
    4520:	bde5                	j	4418 <_free_r+0xac>
    4522:	05c68593          	addi	a1,a3,92
    4526:	058e                	slli	a1,a1,0x3
    4528:	05b68613          	addi	a2,a3,91
    452c:	b7b1                	j	4478 <_free_r+0x10c>
    452e:	00e82a23          	sw	a4,20(a6)
    4532:	00e82823          	sw	a4,16(a6)
    4536:	c74c                	sw	a1,12(a4)
    4538:	c70c                	sw	a1,8(a4)
    453a:	01172223          	sw	a7,4(a4)
    453e:	c11c                	sw	a5,0(a0)
    4540:	bde1                	j	4418 <_free_r+0xac>
    4542:	00482503          	lw	a0,4(a6)
    4546:	8609                	srai	a2,a2,0x2
    4548:	4785                	li	a5,1
    454a:	00c797b3          	sll	a5,a5,a2
    454e:	8fc9                	or	a5,a5,a0
    4550:	00f82223          	sw	a5,4(a6)
    4554:	b781                	j	4494 <_free_r+0x128>
    4556:	15400613          	li	a2,340
    455a:	00d66a63          	bltu	a2,a3,456e <_free_r+0x202>
    455e:	00f7d693          	srli	a3,a5,0xf
    4562:	07868593          	addi	a1,a3,120
    4566:	058e                	slli	a1,a1,0x3
    4568:	07768613          	addi	a2,a3,119
    456c:	b731                	j	4478 <_free_r+0x10c>
    456e:	55400513          	li	a0,1364
    4572:	3f800593          	li	a1,1016
    4576:	07e00613          	li	a2,126
    457a:	eed56fe3          	bltu	a0,a3,4478 <_free_r+0x10c>
    457e:	0127d693          	srli	a3,a5,0x12
    4582:	07d68593          	addi	a1,a3,125
    4586:	058e                	slli	a1,a1,0x3
    4588:	07c68613          	addi	a2,a3,124
    458c:	b5f5                	j	4478 <_free_r+0x10c>

0000458e <__fp_lock>:
    458e:	4501                	li	a0,0
    4590:	8082                	ret

00004592 <stdio_exit_handler>:
    4592:	10000637          	lui	a2,0x10000
    4596:	6595                	lui	a1,0x5
    4598:	10000537          	lui	a0,0x10000
    459c:	56860613          	addi	a2,a2,1384 # 10000568 <__sglue>
    45a0:	ac858593          	addi	a1,a1,-1336 # 4ac8 <_fclose_r>
    45a4:	44850513          	addi	a0,a0,1096 # 10000448 <_impure_data>
    45a8:	a441                	j	4828 <_fwalk_sglue>

000045aa <cleanup_stdio>:
    45aa:	414c                	lw	a1,4(a0)
    45ac:	1141                	addi	sp,sp,-16
    45ae:	100077b7          	lui	a5,0x10007
    45b2:	c422                	sw	s0,8(sp)
    45b4:	c606                	sw	ra,12(sp)
    45b6:	97878793          	addi	a5,a5,-1672 # 10006978 <__sf>
    45ba:	842a                	mv	s0,a0
    45bc:	00f58363          	beq	a1,a5,45c2 <cleanup_stdio+0x18>
    45c0:	2321                	jal	4ac8 <_fclose_r>
    45c2:	440c                	lw	a1,8(s0)
    45c4:	100077b7          	lui	a5,0x10007
    45c8:	9e078793          	addi	a5,a5,-1568 # 100069e0 <__sf+0x68>
    45cc:	00f58463          	beq	a1,a5,45d4 <cleanup_stdio+0x2a>
    45d0:	8522                	mv	a0,s0
    45d2:	29dd                	jal	4ac8 <_fclose_r>
    45d4:	444c                	lw	a1,12(s0)
    45d6:	100077b7          	lui	a5,0x10007
    45da:	a4878793          	addi	a5,a5,-1464 # 10006a48 <__sf+0xd0>
    45de:	00f58763          	beq	a1,a5,45ec <cleanup_stdio+0x42>
    45e2:	8522                	mv	a0,s0
    45e4:	4422                	lw	s0,8(sp)
    45e6:	40b2                	lw	ra,12(sp)
    45e8:	0141                	addi	sp,sp,16
    45ea:	a9f9                	j	4ac8 <_fclose_r>
    45ec:	40b2                	lw	ra,12(sp)
    45ee:	4422                	lw	s0,8(sp)
    45f0:	0141                	addi	sp,sp,16
    45f2:	8082                	ret

000045f4 <__fp_unlock>:
    45f4:	4501                	li	a0,0
    45f6:	8082                	ret

000045f8 <global_stdio_init.part.0>:
    45f8:	1101                	addi	sp,sp,-32
    45fa:	6791                	lui	a5,0x4
    45fc:	cc22                	sw	s0,24(sp)
    45fe:	59278793          	addi	a5,a5,1426 # 4592 <stdio_exit_handler>
    4602:	10007437          	lui	s0,0x10007
    4606:	10007537          	lui	a0,0x10007
    460a:	97840413          	addi	s0,s0,-1672 # 10006978 <__sf>
    460e:	ce06                	sw	ra,28(sp)
    4610:	ca26                	sw	s1,20(sp)
    4612:	c84a                	sw	s2,16(sp)
    4614:	c64e                	sw	s3,12(sp)
    4616:	c452                	sw	s4,8(sp)
    4618:	84f1ae23          	sw	a5,-1956(gp) # 100005d0 <__stdio_exit_handler>
    461c:	4621                	li	a2,8
    461e:	4791                	li	a5,4
    4620:	4581                	li	a1,0
    4622:	9d450513          	addi	a0,a0,-1580 # 100069d4 <__sf+0x5c>
    4626:	c45c                	sw	a5,12(s0)
    4628:	00042023          	sw	zero,0(s0)
    462c:	00042223          	sw	zero,4(s0)
    4630:	00042423          	sw	zero,8(s0)
    4634:	06042223          	sw	zero,100(s0)
    4638:	00042823          	sw	zero,16(s0)
    463c:	00042a23          	sw	zero,20(s0)
    4640:	00042c23          	sw	zero,24(s0)
    4644:	32b5                	jal	3fb0 <memset>
    4646:	6a15                	lui	s4,0x5
    4648:	6995                	lui	s3,0x5
    464a:	6915                	lui	s2,0x5
    464c:	6495                	lui	s1,0x5
    464e:	10007537          	lui	a0,0x10007
    4652:	67c1                	lui	a5,0x10
    4654:	89aa0a13          	addi	s4,s4,-1894 # 489a <__sread>
    4658:	8d498993          	addi	s3,s3,-1836 # 48d4 <__swrite>
    465c:	92490913          	addi	s2,s2,-1756 # 4924 <__sseek>
    4660:	96048493          	addi	s1,s1,-1696 # 4960 <__sclose>
    4664:	07a5                	addi	a5,a5,9 # 10009 <_data_load_start+0xae45>
    4666:	4621                	li	a2,8
    4668:	4581                	li	a1,0
    466a:	a3c50513          	addi	a0,a0,-1476 # 10006a3c <__sf+0xc4>
    466e:	d87c                	sw	a5,116(s0)
    4670:	03442023          	sw	s4,32(s0)
    4674:	03342223          	sw	s3,36(s0)
    4678:	03242423          	sw	s2,40(s0)
    467c:	d444                	sw	s1,44(s0)
    467e:	cc40                	sw	s0,28(s0)
    4680:	06042423          	sw	zero,104(s0)
    4684:	06042623          	sw	zero,108(s0)
    4688:	06042823          	sw	zero,112(s0)
    468c:	0c042623          	sw	zero,204(s0)
    4690:	06042c23          	sw	zero,120(s0)
    4694:	06042e23          	sw	zero,124(s0)
    4698:	08042023          	sw	zero,128(s0)
    469c:	3a11                	jal	3fb0 <memset>
    469e:	10007737          	lui	a4,0x10007
    46a2:	10007537          	lui	a0,0x10007
    46a6:	000207b7          	lui	a5,0x20
    46aa:	07c9                	addi	a5,a5,18 # 20012 <_data_load_start+0x1ae4e>
    46ac:	9e070713          	addi	a4,a4,-1568 # 100069e0 <__sf+0x68>
    46b0:	aa450513          	addi	a0,a0,-1372 # 10006aa4 <__sf+0x12c>
    46b4:	4621                	li	a2,8
    46b6:	4581                	li	a1,0
    46b8:	09442423          	sw	s4,136(s0)
    46bc:	09342623          	sw	s3,140(s0)
    46c0:	09242823          	sw	s2,144(s0)
    46c4:	08942a23          	sw	s1,148(s0)
    46c8:	0cf42e23          	sw	a5,220(s0)
    46cc:	0c042823          	sw	zero,208(s0)
    46d0:	0c042a23          	sw	zero,212(s0)
    46d4:	0c042c23          	sw	zero,216(s0)
    46d8:	12042a23          	sw	zero,308(s0)
    46dc:	0e042023          	sw	zero,224(s0)
    46e0:	0e042223          	sw	zero,228(s0)
    46e4:	0e042423          	sw	zero,232(s0)
    46e8:	08e42223          	sw	a4,132(s0)
    46ec:	30d1                	jal	3fb0 <memset>
    46ee:	100077b7          	lui	a5,0x10007
    46f2:	a4878793          	addi	a5,a5,-1464 # 10006a48 <__sf+0xd0>
    46f6:	0f442823          	sw	s4,240(s0)
    46fa:	0f342a23          	sw	s3,244(s0)
    46fe:	0f242c23          	sw	s2,248(s0)
    4702:	0e942e23          	sw	s1,252(s0)
    4706:	40f2                	lw	ra,28(sp)
    4708:	0ef42623          	sw	a5,236(s0)
    470c:	4462                	lw	s0,24(sp)
    470e:	44d2                	lw	s1,20(sp)
    4710:	4942                	lw	s2,16(sp)
    4712:	49b2                	lw	s3,12(sp)
    4714:	4a22                	lw	s4,8(sp)
    4716:	6105                	addi	sp,sp,32
    4718:	8082                	ret

0000471a <__sfp>:
    471a:	85c1a783          	lw	a5,-1956(gp) # 100005d0 <__stdio_exit_handler>
    471e:	1101                	addi	sp,sp,-32
    4720:	ca26                	sw	s1,20(sp)
    4722:	ce06                	sw	ra,28(sp)
    4724:	cc22                	sw	s0,24(sp)
    4726:	84aa                	mv	s1,a0
    4728:	cbd5                	beqz	a5,47dc <__sfp+0xc2>
    472a:	10000837          	lui	a6,0x10000
    472e:	56880813          	addi	a6,a6,1384 # 10000568 <__sglue>
    4732:	56fd                	li	a3,-1
    4734:	00482783          	lw	a5,4(a6)
    4738:	17fd                	addi	a5,a5,-1
    473a:	0607c163          	bltz	a5,479c <__sfp+0x82>
    473e:	00882403          	lw	s0,8(a6)
    4742:	a029                	j	474c <__sfp+0x32>
    4744:	06840413          	addi	s0,s0,104
    4748:	04d78a63          	beq	a5,a3,479c <__sfp+0x82>
    474c:	00c41703          	lh	a4,12(s0)
    4750:	17fd                	addi	a5,a5,-1
    4752:	fb6d                	bnez	a4,4744 <__sfp+0x2a>
    4754:	77c1                	lui	a5,0xffff0
    4756:	0785                	addi	a5,a5,1 # ffff0001 <_stack_top+0xeffe0001>
    4758:	c45c                	sw	a5,12(s0)
    475a:	06042223          	sw	zero,100(s0)
    475e:	00042023          	sw	zero,0(s0)
    4762:	00042423          	sw	zero,8(s0)
    4766:	00042223          	sw	zero,4(s0)
    476a:	00042823          	sw	zero,16(s0)
    476e:	00042a23          	sw	zero,20(s0)
    4772:	00042c23          	sw	zero,24(s0)
    4776:	4621                	li	a2,8
    4778:	4581                	li	a1,0
    477a:	05c40513          	addi	a0,s0,92
    477e:	380d                	jal	3fb0 <memset>
    4780:	02042823          	sw	zero,48(s0)
    4784:	02042a23          	sw	zero,52(s0)
    4788:	04042223          	sw	zero,68(s0)
    478c:	04042423          	sw	zero,72(s0)
    4790:	40f2                	lw	ra,28(sp)
    4792:	8522                	mv	a0,s0
    4794:	4462                	lw	s0,24(sp)
    4796:	44d2                	lw	s1,20(sp)
    4798:	6105                	addi	sp,sp,32
    479a:	8082                	ret
    479c:	00082403          	lw	s0,0(a6)
    47a0:	c019                	beqz	s0,47a6 <__sfp+0x8c>
    47a2:	8822                	mv	a6,s0
    47a4:	bf41                	j	4734 <__sfp+0x1a>
    47a6:	1ac00593          	li	a1,428
    47aa:	8526                	mv	a0,s1
    47ac:	c642                	sw	a6,12(sp)
    47ae:	97eff0ef          	jal	392c <_malloc_r>
    47b2:	4832                	lw	a6,12(sp)
    47b4:	842a                	mv	s0,a0
    47b6:	c50d                	beqz	a0,47e0 <__sfp+0xc6>
    47b8:	4791                	li	a5,4
    47ba:	c15c                	sw	a5,4(a0)
    47bc:	0531                	addi	a0,a0,12
    47be:	00042023          	sw	zero,0(s0)
    47c2:	c408                	sw	a0,8(s0)
    47c4:	1a000613          	li	a2,416
    47c8:	4581                	li	a1,0
    47ca:	c642                	sw	a6,12(sp)
    47cc:	fe4ff0ef          	jal	3fb0 <memset>
    47d0:	4832                	lw	a6,12(sp)
    47d2:	56fd                	li	a3,-1
    47d4:	00882023          	sw	s0,0(a6)
    47d8:	8822                	mv	a6,s0
    47da:	bfa9                	j	4734 <__sfp+0x1a>
    47dc:	3d31                	jal	45f8 <global_stdio_init.part.0>
    47de:	b7b1                	j	472a <__sfp+0x10>
    47e0:	00082023          	sw	zero,0(a6)
    47e4:	47b1                	li	a5,12
    47e6:	c09c                	sw	a5,0(s1)
    47e8:	b765                	j	4790 <__sfp+0x76>

000047ea <__sinit>:
    47ea:	595c                	lw	a5,52(a0)
    47ec:	c391                	beqz	a5,47f0 <__sinit+0x6>
    47ee:	8082                	ret
    47f0:	6791                	lui	a5,0x4
    47f2:	85c1a703          	lw	a4,-1956(gp) # 100005d0 <__stdio_exit_handler>
    47f6:	5aa78793          	addi	a5,a5,1450 # 45aa <cleanup_stdio>
    47fa:	d95c                	sw	a5,52(a0)
    47fc:	fb6d                	bnez	a4,47ee <__sinit+0x4>
    47fe:	bbed                	j	45f8 <global_stdio_init.part.0>

00004800 <__sfp_lock_acquire>:
    4800:	8082                	ret

00004802 <__sfp_lock_release>:
    4802:	8082                	ret

00004804 <__fp_lock_all>:
    4804:	10000637          	lui	a2,0x10000
    4808:	6591                	lui	a1,0x4
    480a:	56860613          	addi	a2,a2,1384 # 10000568 <__sglue>
    480e:	58e58593          	addi	a1,a1,1422 # 458e <__fp_lock>
    4812:	4501                	li	a0,0
    4814:	a811                	j	4828 <_fwalk_sglue>

00004816 <__fp_unlock_all>:
    4816:	10000637          	lui	a2,0x10000
    481a:	6591                	lui	a1,0x4
    481c:	56860613          	addi	a2,a2,1384 # 10000568 <__sglue>
    4820:	5f458593          	addi	a1,a1,1524 # 45f4 <__fp_unlock>
    4824:	4501                	li	a0,0
    4826:	a009                	j	4828 <_fwalk_sglue>

00004828 <_fwalk_sglue>:
    4828:	7179                	addi	sp,sp,-48
    482a:	d04a                	sw	s2,32(sp)
    482c:	ce4e                	sw	s3,28(sp)
    482e:	cc52                	sw	s4,24(sp)
    4830:	ca56                	sw	s5,20(sp)
    4832:	c85a                	sw	s6,16(sp)
    4834:	c65e                	sw	s7,12(sp)
    4836:	d606                	sw	ra,44(sp)
    4838:	d422                	sw	s0,40(sp)
    483a:	d226                	sw	s1,36(sp)
    483c:	8ab2                	mv	s5,a2
    483e:	8b2a                	mv	s6,a0
    4840:	8bae                	mv	s7,a1
    4842:	4a01                	li	s4,0
    4844:	4985                	li	s3,1
    4846:	597d                	li	s2,-1
    4848:	004aa483          	lw	s1,4(s5)
    484c:	14fd                	addi	s1,s1,-1
    484e:	0204c663          	bltz	s1,487a <_fwalk_sglue+0x52>
    4852:	008aa403          	lw	s0,8(s5)
    4856:	00c45783          	lhu	a5,12(s0)
    485a:	00f9fb63          	bgeu	s3,a5,4870 <_fwalk_sglue+0x48>
    485e:	00e41783          	lh	a5,14(s0)
    4862:	85a2                	mv	a1,s0
    4864:	855a                	mv	a0,s6
    4866:	01278563          	beq	a5,s2,4870 <_fwalk_sglue+0x48>
    486a:	9b82                	jalr	s7
    486c:	00aa6a33          	or	s4,s4,a0
    4870:	14fd                	addi	s1,s1,-1
    4872:	06840413          	addi	s0,s0,104
    4876:	ff2490e3          	bne	s1,s2,4856 <_fwalk_sglue+0x2e>
    487a:	000aaa83          	lw	s5,0(s5)
    487e:	fc0a95e3          	bnez	s5,4848 <_fwalk_sglue+0x20>
    4882:	50b2                	lw	ra,44(sp)
    4884:	5422                	lw	s0,40(sp)
    4886:	5492                	lw	s1,36(sp)
    4888:	5902                	lw	s2,32(sp)
    488a:	49f2                	lw	s3,28(sp)
    488c:	4ad2                	lw	s5,20(sp)
    488e:	4b42                	lw	s6,16(sp)
    4890:	4bb2                	lw	s7,12(sp)
    4892:	8552                	mv	a0,s4
    4894:	4a62                	lw	s4,24(sp)
    4896:	6145                	addi	sp,sp,48
    4898:	8082                	ret

0000489a <__sread>:
    489a:	1141                	addi	sp,sp,-16
    489c:	c422                	sw	s0,8(sp)
    489e:	842e                	mv	s0,a1
    48a0:	00e59583          	lh	a1,14(a1)
    48a4:	c606                	sw	ra,12(sp)
    48a6:	227d                	jal	4a54 <_read_r>
    48a8:	00054963          	bltz	a0,48ba <__sread+0x20>
    48ac:	483c                	lw	a5,80(s0)
    48ae:	40b2                	lw	ra,12(sp)
    48b0:	97aa                	add	a5,a5,a0
    48b2:	c83c                	sw	a5,80(s0)
    48b4:	4422                	lw	s0,8(sp)
    48b6:	0141                	addi	sp,sp,16
    48b8:	8082                	ret
    48ba:	00c45783          	lhu	a5,12(s0)
    48be:	777d                	lui	a4,0xfffff
    48c0:	177d                	addi	a4,a4,-1 # ffffefff <_stack_top+0xeffeefff>
    48c2:	8ff9                	and	a5,a5,a4
    48c4:	40b2                	lw	ra,12(sp)
    48c6:	00f41623          	sh	a5,12(s0)
    48ca:	4422                	lw	s0,8(sp)
    48cc:	0141                	addi	sp,sp,16
    48ce:	8082                	ret

000048d0 <__seofread>:
    48d0:	4501                	li	a0,0
    48d2:	8082                	ret

000048d4 <__swrite>:
    48d4:	00c59783          	lh	a5,12(a1)
    48d8:	1101                	addi	sp,sp,-32
    48da:	8336                	mv	t1,a3
    48dc:	ce06                	sw	ra,28(sp)
    48de:	1007f693          	andi	a3,a5,256
    48e2:	872e                	mv	a4,a1
    48e4:	88b2                	mv	a7,a2
    48e6:	882a                	mv	a6,a0
    48e8:	ee91                	bnez	a3,4904 <__swrite+0x30>
    48ea:	76fd                	lui	a3,0xfffff
    48ec:	16fd                	addi	a3,a3,-1 # ffffefff <_stack_top+0xeffeefff>
    48ee:	40f2                	lw	ra,28(sp)
    48f0:	8ff5                	and	a5,a5,a3
    48f2:	00e71583          	lh	a1,14(a4)
    48f6:	00f71623          	sh	a5,12(a4)
    48fa:	869a                	mv	a3,t1
    48fc:	8646                	mv	a2,a7
    48fe:	8542                	mv	a0,a6
    4900:	6105                	addi	sp,sp,32
    4902:	a271                	j	4a8e <_write_r>
    4904:	00e59583          	lh	a1,14(a1)
    4908:	c432                	sw	a2,8(sp)
    490a:	4689                	li	a3,2
    490c:	4601                	li	a2,0
    490e:	c61a                	sw	t1,12(sp)
    4910:	c03a                	sw	a4,0(sp)
    4912:	c22a                	sw	a0,4(sp)
    4914:	2219                	jal	4a1a <_lseek_r>
    4916:	4702                	lw	a4,0(sp)
    4918:	4332                	lw	t1,12(sp)
    491a:	48a2                	lw	a7,8(sp)
    491c:	00c71783          	lh	a5,12(a4)
    4920:	4812                	lw	a6,4(sp)
    4922:	b7e1                	j	48ea <__swrite+0x16>

00004924 <__sseek>:
    4924:	1141                	addi	sp,sp,-16
    4926:	c422                	sw	s0,8(sp)
    4928:	842e                	mv	s0,a1
    492a:	00e59583          	lh	a1,14(a1)
    492e:	c606                	sw	ra,12(sp)
    4930:	20ed                	jal	4a1a <_lseek_r>
    4932:	577d                	li	a4,-1
    4934:	00c41783          	lh	a5,12(s0)
    4938:	00e50b63          	beq	a0,a4,494e <__sseek+0x2a>
    493c:	6705                	lui	a4,0x1
    493e:	8fd9                	or	a5,a5,a4
    4940:	40b2                	lw	ra,12(sp)
    4942:	c828                	sw	a0,80(s0)
    4944:	00f41623          	sh	a5,12(s0)
    4948:	4422                	lw	s0,8(sp)
    494a:	0141                	addi	sp,sp,16
    494c:	8082                	ret
    494e:	777d                	lui	a4,0xfffff
    4950:	972a                	add	a4,a4,a0
    4952:	8ff9                	and	a5,a5,a4
    4954:	40b2                	lw	ra,12(sp)
    4956:	00f41623          	sh	a5,12(s0)
    495a:	4422                	lw	s0,8(sp)
    495c:	0141                	addi	sp,sp,16
    495e:	8082                	ret

00004960 <__sclose>:
    4960:	00e59583          	lh	a1,14(a1)
    4964:	a009                	j	4966 <_close_r>

00004966 <_close_r>:
    4966:	1141                	addi	sp,sp,-16
    4968:	c422                	sw	s0,8(sp)
    496a:	c226                	sw	s1,4(sp)
    496c:	84aa                	mv	s1,a0
    496e:	852e                	mv	a0,a1
    4970:	c606                	sw	ra,12(sp)
    4972:	8601a023          	sw	zero,-1952(gp) # 100005d4 <errno>
    4976:	21a1                	jal	4dbe <_close>
    4978:	57fd                	li	a5,-1
    497a:	00f50763          	beq	a0,a5,4988 <_close_r+0x22>
    497e:	40b2                	lw	ra,12(sp)
    4980:	4422                	lw	s0,8(sp)
    4982:	4492                	lw	s1,4(sp)
    4984:	0141                	addi	sp,sp,16
    4986:	8082                	ret
    4988:	8601a783          	lw	a5,-1952(gp) # 100005d4 <errno>
    498c:	dbed                	beqz	a5,497e <_close_r+0x18>
    498e:	40b2                	lw	ra,12(sp)
    4990:	4422                	lw	s0,8(sp)
    4992:	c09c                	sw	a5,0(s1)
    4994:	4492                	lw	s1,4(sp)
    4996:	0141                	addi	sp,sp,16
    4998:	8082                	ret

0000499a <_reclaim_reent>:
    499a:	100007b7          	lui	a5,0x10000
    499e:	57c7a783          	lw	a5,1404(a5) # 1000057c <_impure_ptr>
    49a2:	06a78b63          	beq	a5,a0,4a18 <_reclaim_reent+0x7e>
    49a6:	416c                	lw	a1,68(a0)
    49a8:	1101                	addi	sp,sp,-32
    49aa:	ca26                	sw	s1,20(sp)
    49ac:	ce06                	sw	ra,28(sp)
    49ae:	cc22                	sw	s0,24(sp)
    49b0:	84aa                	mv	s1,a0
    49b2:	c59d                	beqz	a1,49e0 <_reclaim_reent+0x46>
    49b4:	c84a                	sw	s2,16(sp)
    49b6:	c64e                	sw	s3,12(sp)
    49b8:	4901                	li	s2,0
    49ba:	08000993          	li	s3,128
    49be:	012587b3          	add	a5,a1,s2
    49c2:	4380                	lw	s0,0(a5)
    49c4:	c419                	beqz	s0,49d2 <_reclaim_reent+0x38>
    49c6:	85a2                	mv	a1,s0
    49c8:	4000                	lw	s0,0(s0)
    49ca:	8526                	mv	a0,s1
    49cc:	3245                	jal	436c <_free_r>
    49ce:	fc65                	bnez	s0,49c6 <_reclaim_reent+0x2c>
    49d0:	40ec                	lw	a1,68(s1)
    49d2:	0911                	addi	s2,s2,4
    49d4:	ff3915e3          	bne	s2,s3,49be <_reclaim_reent+0x24>
    49d8:	8526                	mv	a0,s1
    49da:	3a49                	jal	436c <_free_r>
    49dc:	4942                	lw	s2,16(sp)
    49de:	49b2                	lw	s3,12(sp)
    49e0:	5c8c                	lw	a1,56(s1)
    49e2:	c199                	beqz	a1,49e8 <_reclaim_reent+0x4e>
    49e4:	8526                	mv	a0,s1
    49e6:	3259                	jal	436c <_free_r>
    49e8:	40a0                	lw	s0,64(s1)
    49ea:	c411                	beqz	s0,49f6 <_reclaim_reent+0x5c>
    49ec:	85a2                	mv	a1,s0
    49ee:	4000                	lw	s0,0(s0)
    49f0:	8526                	mv	a0,s1
    49f2:	3aad                	jal	436c <_free_r>
    49f4:	fc65                	bnez	s0,49ec <_reclaim_reent+0x52>
    49f6:	44ec                	lw	a1,76(s1)
    49f8:	c199                	beqz	a1,49fe <_reclaim_reent+0x64>
    49fa:	8526                	mv	a0,s1
    49fc:	3a85                	jal	436c <_free_r>
    49fe:	58dc                	lw	a5,52(s1)
    4a00:	c799                	beqz	a5,4a0e <_reclaim_reent+0x74>
    4a02:	4462                	lw	s0,24(sp)
    4a04:	40f2                	lw	ra,28(sp)
    4a06:	8526                	mv	a0,s1
    4a08:	44d2                	lw	s1,20(sp)
    4a0a:	6105                	addi	sp,sp,32
    4a0c:	8782                	jr	a5
    4a0e:	40f2                	lw	ra,28(sp)
    4a10:	4462                	lw	s0,24(sp)
    4a12:	44d2                	lw	s1,20(sp)
    4a14:	6105                	addi	sp,sp,32
    4a16:	8082                	ret
    4a18:	8082                	ret

00004a1a <_lseek_r>:
    4a1a:	1141                	addi	sp,sp,-16
    4a1c:	87ae                	mv	a5,a1
    4a1e:	c422                	sw	s0,8(sp)
    4a20:	c226                	sw	s1,4(sp)
    4a22:	85b2                	mv	a1,a2
    4a24:	84aa                	mv	s1,a0
    4a26:	8636                	mv	a2,a3
    4a28:	853e                	mv	a0,a5
    4a2a:	c606                	sw	ra,12(sp)
    4a2c:	8601a023          	sw	zero,-1952(gp) # 100005d4 <errno>
    4a30:	2e5d                	jal	4de6 <_lseek>
    4a32:	57fd                	li	a5,-1
    4a34:	00f50763          	beq	a0,a5,4a42 <_lseek_r+0x28>
    4a38:	40b2                	lw	ra,12(sp)
    4a3a:	4422                	lw	s0,8(sp)
    4a3c:	4492                	lw	s1,4(sp)
    4a3e:	0141                	addi	sp,sp,16
    4a40:	8082                	ret
    4a42:	8601a783          	lw	a5,-1952(gp) # 100005d4 <errno>
    4a46:	dbed                	beqz	a5,4a38 <_lseek_r+0x1e>
    4a48:	40b2                	lw	ra,12(sp)
    4a4a:	4422                	lw	s0,8(sp)
    4a4c:	c09c                	sw	a5,0(s1)
    4a4e:	4492                	lw	s1,4(sp)
    4a50:	0141                	addi	sp,sp,16
    4a52:	8082                	ret

00004a54 <_read_r>:
    4a54:	1141                	addi	sp,sp,-16
    4a56:	87ae                	mv	a5,a1
    4a58:	c422                	sw	s0,8(sp)
    4a5a:	c226                	sw	s1,4(sp)
    4a5c:	85b2                	mv	a1,a2
    4a5e:	84aa                	mv	s1,a0
    4a60:	8636                	mv	a2,a3
    4a62:	853e                	mv	a0,a5
    4a64:	c606                	sw	ra,12(sp)
    4a66:	8601a023          	sw	zero,-1952(gp) # 100005d4 <errno>
    4a6a:	2655                	jal	4e0e <_read>
    4a6c:	57fd                	li	a5,-1
    4a6e:	00f50763          	beq	a0,a5,4a7c <_read_r+0x28>
    4a72:	40b2                	lw	ra,12(sp)
    4a74:	4422                	lw	s0,8(sp)
    4a76:	4492                	lw	s1,4(sp)
    4a78:	0141                	addi	sp,sp,16
    4a7a:	8082                	ret
    4a7c:	8601a783          	lw	a5,-1952(gp) # 100005d4 <errno>
    4a80:	dbed                	beqz	a5,4a72 <_read_r+0x1e>
    4a82:	40b2                	lw	ra,12(sp)
    4a84:	4422                	lw	s0,8(sp)
    4a86:	c09c                	sw	a5,0(s1)
    4a88:	4492                	lw	s1,4(sp)
    4a8a:	0141                	addi	sp,sp,16
    4a8c:	8082                	ret

00004a8e <_write_r>:
    4a8e:	1141                	addi	sp,sp,-16
    4a90:	87ae                	mv	a5,a1
    4a92:	c422                	sw	s0,8(sp)
    4a94:	c226                	sw	s1,4(sp)
    4a96:	85b2                	mv	a1,a2
    4a98:	84aa                	mv	s1,a0
    4a9a:	8636                	mv	a2,a3
    4a9c:	853e                	mv	a0,a5
    4a9e:	c606                	sw	ra,12(sp)
    4aa0:	8601a023          	sw	zero,-1952(gp) # 100005d4 <errno>
    4aa4:	26d5                	jal	4e88 <_write>
    4aa6:	57fd                	li	a5,-1
    4aa8:	00f50763          	beq	a0,a5,4ab6 <_write_r+0x28>
    4aac:	40b2                	lw	ra,12(sp)
    4aae:	4422                	lw	s0,8(sp)
    4ab0:	4492                	lw	s1,4(sp)
    4ab2:	0141                	addi	sp,sp,16
    4ab4:	8082                	ret
    4ab6:	8601a783          	lw	a5,-1952(gp) # 100005d4 <errno>
    4aba:	dbed                	beqz	a5,4aac <_write_r+0x1e>
    4abc:	40b2                	lw	ra,12(sp)
    4abe:	4422                	lw	s0,8(sp)
    4ac0:	c09c                	sw	a5,0(s1)
    4ac2:	4492                	lw	s1,4(sp)
    4ac4:	0141                	addi	sp,sp,16
    4ac6:	8082                	ret

00004ac8 <_fclose_r>:
    4ac8:	1141                	addi	sp,sp,-16
    4aca:	c606                	sw	ra,12(sp)
    4acc:	c04a                	sw	s2,0(sp)
    4ace:	c9ad                	beqz	a1,4b40 <_fclose_r+0x78>
    4ad0:	c422                	sw	s0,8(sp)
    4ad2:	c226                	sw	s1,4(sp)
    4ad4:	842e                	mv	s0,a1
    4ad6:	84aa                	mv	s1,a0
    4ad8:	c119                	beqz	a0,4ade <_fclose_r+0x16>
    4ada:	595c                	lw	a5,52(a0)
    4adc:	c7c9                	beqz	a5,4b66 <_fclose_r+0x9e>
    4ade:	330d                	jal	4800 <__sfp_lock_acquire>
    4ae0:	00c41783          	lh	a5,12(s0)
    4ae4:	cbb9                	beqz	a5,4b3a <_fclose_r+0x72>
    4ae6:	85a2                	mv	a1,s0
    4ae8:	8526                	mv	a0,s1
    4aea:	2071                	jal	4b76 <__sflush_r>
    4aec:	545c                	lw	a5,44(s0)
    4aee:	892a                	mv	s2,a0
    4af0:	c791                	beqz	a5,4afc <_fclose_r+0x34>
    4af2:	4c4c                	lw	a1,28(s0)
    4af4:	8526                	mv	a0,s1
    4af6:	9782                	jalr	a5
    4af8:	06054063          	bltz	a0,4b58 <_fclose_r+0x90>
    4afc:	00c45783          	lhu	a5,12(s0)
    4b00:	0807f793          	andi	a5,a5,128
    4b04:	e7a1                	bnez	a5,4b4c <_fclose_r+0x84>
    4b06:	580c                	lw	a1,48(s0)
    4b08:	c989                	beqz	a1,4b1a <_fclose_r+0x52>
    4b0a:	04040793          	addi	a5,s0,64
    4b0e:	00f58463          	beq	a1,a5,4b16 <_fclose_r+0x4e>
    4b12:	8526                	mv	a0,s1
    4b14:	38a1                	jal	436c <_free_r>
    4b16:	02042823          	sw	zero,48(s0)
    4b1a:	406c                	lw	a1,68(s0)
    4b1c:	c589                	beqz	a1,4b26 <_fclose_r+0x5e>
    4b1e:	8526                	mv	a0,s1
    4b20:	30b1                	jal	436c <_free_r>
    4b22:	04042223          	sw	zero,68(s0)
    4b26:	00041623          	sh	zero,12(s0)
    4b2a:	39e1                	jal	4802 <__sfp_lock_release>
    4b2c:	40b2                	lw	ra,12(sp)
    4b2e:	4422                	lw	s0,8(sp)
    4b30:	4492                	lw	s1,4(sp)
    4b32:	854a                	mv	a0,s2
    4b34:	4902                	lw	s2,0(sp)
    4b36:	0141                	addi	sp,sp,16
    4b38:	8082                	ret
    4b3a:	31e1                	jal	4802 <__sfp_lock_release>
    4b3c:	4422                	lw	s0,8(sp)
    4b3e:	4492                	lw	s1,4(sp)
    4b40:	40b2                	lw	ra,12(sp)
    4b42:	4901                	li	s2,0
    4b44:	854a                	mv	a0,s2
    4b46:	4902                	lw	s2,0(sp)
    4b48:	0141                	addi	sp,sp,16
    4b4a:	8082                	ret
    4b4c:	480c                	lw	a1,16(s0)
    4b4e:	8526                	mv	a0,s1
    4b50:	3831                	jal	436c <_free_r>
    4b52:	580c                	lw	a1,48(s0)
    4b54:	f9dd                	bnez	a1,4b0a <_fclose_r+0x42>
    4b56:	b7d1                	j	4b1a <_fclose_r+0x52>
    4b58:	00c45783          	lhu	a5,12(s0)
    4b5c:	597d                	li	s2,-1
    4b5e:	0807f793          	andi	a5,a5,128
    4b62:	d3d5                	beqz	a5,4b06 <_fclose_r+0x3e>
    4b64:	b7e5                	j	4b4c <_fclose_r+0x84>
    4b66:	3151                	jal	47ea <__sinit>
    4b68:	bf9d                	j	4ade <_fclose_r+0x16>

00004b6a <fclose>:
    4b6a:	100007b7          	lui	a5,0x10000
    4b6e:	85aa                	mv	a1,a0
    4b70:	57c7a503          	lw	a0,1404(a5) # 1000057c <_impure_ptr>
    4b74:	bf91                	j	4ac8 <_fclose_r>

00004b76 <__sflush_r>:
    4b76:	00c59703          	lh	a4,12(a1)
    4b7a:	1101                	addi	sp,sp,-32
    4b7c:	cc22                	sw	s0,24(sp)
    4b7e:	c64e                	sw	s3,12(sp)
    4b80:	ce06                	sw	ra,28(sp)
    4b82:	00877793          	andi	a5,a4,8
    4b86:	842e                	mv	s0,a1
    4b88:	89aa                	mv	s3,a0
    4b8a:	e7f9                	bnez	a5,4c58 <__sflush_r+0xe2>
    4b8c:	6785                	lui	a5,0x1
    4b8e:	80078793          	addi	a5,a5,-2048 # 800 <cancel_alpha_beta+0x14>
    4b92:	41d4                	lw	a3,4(a1)
    4b94:	8fd9                	or	a5,a5,a4
    4b96:	00f59623          	sh	a5,12(a1)
    4b9a:	10d05c63          	blez	a3,4cb2 <__sflush_r+0x13c>
    4b9e:	02842803          	lw	a6,40(s0)
    4ba2:	0a080563          	beqz	a6,4c4c <__sflush_r+0xd6>
    4ba6:	ca26                	sw	s1,20(sp)
    4ba8:	01371693          	slli	a3,a4,0x13
    4bac:	0009a483          	lw	s1,0(s3)
    4bb0:	0009a023          	sw	zero,0(s3)
    4bb4:	1006c663          	bltz	a3,4cc0 <__sflush_r+0x14a>
    4bb8:	4c4c                	lw	a1,28(s0)
    4bba:	4685                	li	a3,1
    4bbc:	4601                	li	a2,0
    4bbe:	854e                	mv	a0,s3
    4bc0:	9802                	jalr	a6
    4bc2:	57fd                	li	a5,-1
    4bc4:	12f50563          	beq	a0,a5,4cee <__sflush_r+0x178>
    4bc8:	00c41783          	lh	a5,12(s0)
    4bcc:	02842803          	lw	a6,40(s0)
    4bd0:	8b91                	andi	a5,a5,4
    4bd2:	c799                	beqz	a5,4be0 <__sflush_r+0x6a>
    4bd4:	4058                	lw	a4,4(s0)
    4bd6:	581c                	lw	a5,48(s0)
    4bd8:	8d19                	sub	a0,a0,a4
    4bda:	c399                	beqz	a5,4be0 <__sflush_r+0x6a>
    4bdc:	5c5c                	lw	a5,60(s0)
    4bde:	8d1d                	sub	a0,a0,a5
    4be0:	4c4c                	lw	a1,28(s0)
    4be2:	862a                	mv	a2,a0
    4be4:	4681                	li	a3,0
    4be6:	854e                	mv	a0,s3
    4be8:	9802                	jalr	a6
    4bea:	57fd                	li	a5,-1
    4bec:	00c41703          	lh	a4,12(s0)
    4bf0:	0cf51a63          	bne	a0,a5,4cc4 <__sflush_r+0x14e>
    4bf4:	0009a683          	lw	a3,0(s3)
    4bf8:	47f5                	li	a5,29
    4bfa:	12d7e363          	bltu	a5,a3,4d20 <__sflush_r+0x1aa>
    4bfe:	204007b7          	lui	a5,0x20400
    4c02:	0785                	addi	a5,a5,1 # 20400001 <_stack_top+0x103f0001>
    4c04:	00d7d7b3          	srl	a5,a5,a3
    4c08:	8b85                	andi	a5,a5,1
    4c0a:	10078b63          	beqz	a5,4d20 <__sflush_r+0x1aa>
    4c0e:	4814                	lw	a3,16(s0)
    4c10:	77fd                	lui	a5,0xfffff
    4c12:	7ff78793          	addi	a5,a5,2047 # fffff7ff <_stack_top+0xeffef7ff>
    4c16:	8ff9                	and	a5,a5,a4
    4c18:	00f41623          	sh	a5,12(s0)
    4c1c:	00042223          	sw	zero,4(s0)
    4c20:	c014                	sw	a3,0(s0)
    4c22:	01371793          	slli	a5,a4,0x13
    4c26:	0007d563          	bgez	a5,4c30 <__sflush_r+0xba>
    4c2a:	0009a783          	lw	a5,0(s3)
    4c2e:	cbcd                	beqz	a5,4ce0 <__sflush_r+0x16a>
    4c30:	580c                	lw	a1,48(s0)
    4c32:	0099a023          	sw	s1,0(s3)
    4c36:	c9d5                	beqz	a1,4cea <__sflush_r+0x174>
    4c38:	04040793          	addi	a5,s0,64
    4c3c:	00f58563          	beq	a1,a5,4c46 <__sflush_r+0xd0>
    4c40:	854e                	mv	a0,s3
    4c42:	f2aff0ef          	jal	436c <_free_r>
    4c46:	44d2                	lw	s1,20(sp)
    4c48:	02042823          	sw	zero,48(s0)
    4c4c:	4501                	li	a0,0
    4c4e:	40f2                	lw	ra,28(sp)
    4c50:	4462                	lw	s0,24(sp)
    4c52:	49b2                	lw	s3,12(sp)
    4c54:	6105                	addi	sp,sp,32
    4c56:	8082                	ret
    4c58:	c84a                	sw	s2,16(sp)
    4c5a:	0105a903          	lw	s2,16(a1)
    4c5e:	04090f63          	beqz	s2,4cbc <__sflush_r+0x146>
    4c62:	ca26                	sw	s1,20(sp)
    4c64:	4184                	lw	s1,0(a1)
    4c66:	8b0d                	andi	a4,a4,3
    4c68:	0125a023          	sw	s2,0(a1)
    4c6c:	412484b3          	sub	s1,s1,s2
    4c70:	4781                	li	a5,0
    4c72:	e311                	bnez	a4,4c76 <__sflush_r+0x100>
    4c74:	49dc                	lw	a5,20(a1)
    4c76:	c41c                	sw	a5,8(s0)
    4c78:	00904663          	bgtz	s1,4c84 <__sflush_r+0x10e>
    4c7c:	a83d                	j	4cba <__sflush_r+0x144>
    4c7e:	992a                	add	s2,s2,a0
    4c80:	02905d63          	blez	s1,4cba <__sflush_r+0x144>
    4c84:	505c                	lw	a5,36(s0)
    4c86:	4c4c                	lw	a1,28(s0)
    4c88:	86a6                	mv	a3,s1
    4c8a:	864a                	mv	a2,s2
    4c8c:	854e                	mv	a0,s3
    4c8e:	9782                	jalr	a5
    4c90:	8c89                	sub	s1,s1,a0
    4c92:	fea046e3          	bgtz	a0,4c7e <__sflush_r+0x108>
    4c96:	00c45783          	lhu	a5,12(s0)
    4c9a:	40f2                	lw	ra,28(sp)
    4c9c:	44d2                	lw	s1,20(sp)
    4c9e:	0407e793          	ori	a5,a5,64
    4ca2:	00f41623          	sh	a5,12(s0)
    4ca6:	4462                	lw	s0,24(sp)
    4ca8:	4942                	lw	s2,16(sp)
    4caa:	49b2                	lw	s3,12(sp)
    4cac:	557d                	li	a0,-1
    4cae:	6105                	addi	sp,sp,32
    4cb0:	8082                	ret
    4cb2:	5dd4                	lw	a3,60(a1)
    4cb4:	eed045e3          	bgtz	a3,4b9e <__sflush_r+0x28>
    4cb8:	bf51                	j	4c4c <__sflush_r+0xd6>
    4cba:	44d2                	lw	s1,20(sp)
    4cbc:	4942                	lw	s2,16(sp)
    4cbe:	b779                	j	4c4c <__sflush_r+0xd6>
    4cc0:	4828                	lw	a0,80(s0)
    4cc2:	b739                	j	4bd0 <__sflush_r+0x5a>
    4cc4:	4814                	lw	a3,16(s0)
    4cc6:	77fd                	lui	a5,0xfffff
    4cc8:	7ff78793          	addi	a5,a5,2047 # fffff7ff <_stack_top+0xeffef7ff>
    4ccc:	8ff9                	and	a5,a5,a4
    4cce:	00f41623          	sh	a5,12(s0)
    4cd2:	00042223          	sw	zero,4(s0)
    4cd6:	c014                	sw	a3,0(s0)
    4cd8:	01371793          	slli	a5,a4,0x13
    4cdc:	f407dae3          	bgez	a5,4c30 <__sflush_r+0xba>
    4ce0:	580c                	lw	a1,48(s0)
    4ce2:	c828                	sw	a0,80(s0)
    4ce4:	0099a023          	sw	s1,0(s3)
    4ce8:	f9a1                	bnez	a1,4c38 <__sflush_r+0xc2>
    4cea:	44d2                	lw	s1,20(sp)
    4cec:	b785                	j	4c4c <__sflush_r+0xd6>
    4cee:	0009a783          	lw	a5,0(s3)
    4cf2:	ec078be3          	beqz	a5,4bc8 <__sflush_r+0x52>
    4cf6:	fe378713          	addi	a4,a5,-29
    4cfa:	17a9                	addi	a5,a5,-22
    4cfc:	00173713          	seqz	a4,a4
    4d00:	0017b793          	seqz	a5,a5
    4d04:	8fd9                	or	a5,a5,a4
    4d06:	c789                	beqz	a5,4d10 <__sflush_r+0x19a>
    4d08:	0099a023          	sw	s1,0(s3)
    4d0c:	44d2                	lw	s1,20(sp)
    4d0e:	bf3d                	j	4c4c <__sflush_r+0xd6>
    4d10:	00c45783          	lhu	a5,12(s0)
    4d14:	44d2                	lw	s1,20(sp)
    4d16:	0407e793          	ori	a5,a5,64
    4d1a:	00f41623          	sh	a5,12(s0)
    4d1e:	bf05                	j	4c4e <__sflush_r+0xd8>
    4d20:	04076713          	ori	a4,a4,64
    4d24:	44d2                	lw	s1,20(sp)
    4d26:	00e41623          	sh	a4,12(s0)
    4d2a:	b715                	j	4c4e <__sflush_r+0xd8>

00004d2c <_fflush_r>:
    4d2c:	87aa                	mv	a5,a0
    4d2e:	c119                	beqz	a0,4d34 <_fflush_r+0x8>
    4d30:	5958                	lw	a4,52(a0)
    4d32:	cb01                	beqz	a4,4d42 <_fflush_r+0x16>
    4d34:	00c59703          	lh	a4,12(a1)
    4d38:	e319                	bnez	a4,4d3e <_fflush_r+0x12>
    4d3a:	4501                	li	a0,0
    4d3c:	8082                	ret
    4d3e:	853e                	mv	a0,a5
    4d40:	bd1d                	j	4b76 <__sflush_r>
    4d42:	1101                	addi	sp,sp,-32
    4d44:	c62e                	sw	a1,12(sp)
    4d46:	ce06                	sw	ra,28(sp)
    4d48:	c42a                	sw	a0,8(sp)
    4d4a:	3445                	jal	47ea <__sinit>
    4d4c:	45b2                	lw	a1,12(sp)
    4d4e:	47a2                	lw	a5,8(sp)
    4d50:	00c59703          	lh	a4,12(a1)
    4d54:	c709                	beqz	a4,4d5e <_fflush_r+0x32>
    4d56:	40f2                	lw	ra,28(sp)
    4d58:	853e                	mv	a0,a5
    4d5a:	6105                	addi	sp,sp,32
    4d5c:	bd29                	j	4b76 <__sflush_r>
    4d5e:	40f2                	lw	ra,28(sp)
    4d60:	4501                	li	a0,0
    4d62:	6105                	addi	sp,sp,32
    4d64:	8082                	ret

00004d66 <fflush>:
    4d66:	cd05                	beqz	a0,4d9e <fflush+0x38>
    4d68:	100007b7          	lui	a5,0x10000
    4d6c:	85aa                	mv	a1,a0
    4d6e:	57c7a503          	lw	a0,1404(a5) # 1000057c <_impure_ptr>
    4d72:	c119                	beqz	a0,4d78 <fflush+0x12>
    4d74:	595c                	lw	a5,52(a0)
    4d76:	c799                	beqz	a5,4d84 <fflush+0x1e>
    4d78:	00c59783          	lh	a5,12(a1)
    4d7c:	e399                	bnez	a5,4d82 <fflush+0x1c>
    4d7e:	4501                	li	a0,0
    4d80:	8082                	ret
    4d82:	bbd5                	j	4b76 <__sflush_r>
    4d84:	1101                	addi	sp,sp,-32
    4d86:	c62e                	sw	a1,12(sp)
    4d88:	c42a                	sw	a0,8(sp)
    4d8a:	ce06                	sw	ra,28(sp)
    4d8c:	3cb9                	jal	47ea <__sinit>
    4d8e:	45b2                	lw	a1,12(sp)
    4d90:	4522                	lw	a0,8(sp)
    4d92:	00c59783          	lh	a5,12(a1)
    4d96:	c385                	beqz	a5,4db6 <fflush+0x50>
    4d98:	40f2                	lw	ra,28(sp)
    4d9a:	6105                	addi	sp,sp,32
    4d9c:	bbe9                	j	4b76 <__sflush_r>
    4d9e:	10000637          	lui	a2,0x10000
    4da2:	6595                	lui	a1,0x5
    4da4:	10000537          	lui	a0,0x10000
    4da8:	56860613          	addi	a2,a2,1384 # 10000568 <__sglue>
    4dac:	d2c58593          	addi	a1,a1,-724 # 4d2c <_fflush_r>
    4db0:	44850513          	addi	a0,a0,1096 # 10000448 <_impure_data>
    4db4:	bc95                	j	4828 <_fwalk_sglue>
    4db6:	40f2                	lw	ra,28(sp)
    4db8:	4501                	li	a0,0
    4dba:	6105                	addi	sp,sp,32
    4dbc:	8082                	ret

00004dbe <_close>:
    4dbe:	03900893          	li	a7,57
    4dc2:	00000073          	ecall
    4dc6:	00054363          	bltz	a0,4dcc <_close+0xe>
    4dca:	8082                	ret
    4dcc:	1101                	addi	sp,sp,-32
    4dce:	ce06                	sw	ra,28(sp)
    4dd0:	c62a                	sw	a0,12(sp)
    4dd2:	28f9                	jal	4eb0 <__errno>
    4dd4:	47b2                	lw	a5,12(sp)
    4dd6:	40f2                	lw	ra,28(sp)
    4dd8:	40f007b3          	neg	a5,a5
    4ddc:	c11c                	sw	a5,0(a0)
    4dde:	57fd                	li	a5,-1
    4de0:	853e                	mv	a0,a5
    4de2:	6105                	addi	sp,sp,32
    4de4:	8082                	ret

00004de6 <_lseek>:
    4de6:	03e00893          	li	a7,62
    4dea:	00000073          	ecall
    4dee:	00054363          	bltz	a0,4df4 <_lseek+0xe>
    4df2:	8082                	ret
    4df4:	1101                	addi	sp,sp,-32
    4df6:	ce06                	sw	ra,28(sp)
    4df8:	c62a                	sw	a0,12(sp)
    4dfa:	285d                	jal	4eb0 <__errno>
    4dfc:	47b2                	lw	a5,12(sp)
    4dfe:	40f2                	lw	ra,28(sp)
    4e00:	40f007b3          	neg	a5,a5
    4e04:	c11c                	sw	a5,0(a0)
    4e06:	57fd                	li	a5,-1
    4e08:	853e                	mv	a0,a5
    4e0a:	6105                	addi	sp,sp,32
    4e0c:	8082                	ret

00004e0e <_read>:
    4e0e:	03f00893          	li	a7,63
    4e12:	00000073          	ecall
    4e16:	00054363          	bltz	a0,4e1c <_read+0xe>
    4e1a:	8082                	ret
    4e1c:	1101                	addi	sp,sp,-32
    4e1e:	ce06                	sw	ra,28(sp)
    4e20:	c62a                	sw	a0,12(sp)
    4e22:	2079                	jal	4eb0 <__errno>
    4e24:	47b2                	lw	a5,12(sp)
    4e26:	40f2                	lw	ra,28(sp)
    4e28:	40f007b3          	neg	a5,a5
    4e2c:	c11c                	sw	a5,0(a0)
    4e2e:	57fd                	li	a5,-1
    4e30:	853e                	mv	a0,a5
    4e32:	6105                	addi	sp,sp,32
    4e34:	8082                	ret

00004e36 <_sbrk>:
    4e36:	8641a783          	lw	a5,-1948(gp) # 100005d8 <heap_end.0>
    4e3a:	1141                	addi	sp,sp,-16
    4e3c:	c606                	sw	ra,12(sp)
    4e3e:	872a                	mv	a4,a0
    4e40:	ef81                	bnez	a5,4e58 <_sbrk+0x22>
    4e42:	0d600893          	li	a7,214
    4e46:	4501                	li	a0,0
    4e48:	00000073          	ecall
    4e4c:	57fd                	li	a5,-1
    4e4e:	02f50663          	beq	a0,a5,4e7a <_sbrk+0x44>
    4e52:	87aa                	mv	a5,a0
    4e54:	86a1a223          	sw	a0,-1948(gp) # 100005d8 <heap_end.0>
    4e58:	00f70533          	add	a0,a4,a5
    4e5c:	0d600893          	li	a7,214
    4e60:	00000073          	ecall
    4e64:	8641a783          	lw	a5,-1948(gp) # 100005d8 <heap_end.0>
    4e68:	973e                	add	a4,a4,a5
    4e6a:	00e51863          	bne	a0,a4,4e7a <_sbrk+0x44>
    4e6e:	40b2                	lw	ra,12(sp)
    4e70:	86a1a223          	sw	a0,-1948(gp) # 100005d8 <heap_end.0>
    4e74:	853e                	mv	a0,a5
    4e76:	0141                	addi	sp,sp,16
    4e78:	8082                	ret
    4e7a:	281d                	jal	4eb0 <__errno>
    4e7c:	40b2                	lw	ra,12(sp)
    4e7e:	47b1                	li	a5,12
    4e80:	c11c                	sw	a5,0(a0)
    4e82:	557d                	li	a0,-1
    4e84:	0141                	addi	sp,sp,16
    4e86:	8082                	ret

00004e88 <_write>:
    4e88:	04000893          	li	a7,64
    4e8c:	00000073          	ecall
    4e90:	00054363          	bltz	a0,4e96 <_write+0xe>
    4e94:	8082                	ret
    4e96:	1101                	addi	sp,sp,-32
    4e98:	ce06                	sw	ra,28(sp)
    4e9a:	c62a                	sw	a0,12(sp)
    4e9c:	2811                	jal	4eb0 <__errno>
    4e9e:	47b2                	lw	a5,12(sp)
    4ea0:	40f2                	lw	ra,28(sp)
    4ea2:	40f007b3          	neg	a5,a5
    4ea6:	c11c                	sw	a5,0(a0)
    4ea8:	57fd                	li	a5,-1
    4eaa:	853e                	mv	a0,a5
    4eac:	6105                	addi	sp,sp,32
    4eae:	8082                	ret

00004eb0 <__errno>:
    4eb0:	100007b7          	lui	a5,0x10000
    4eb4:	57c7a503          	lw	a0,1404(a5) # 1000057c <_impure_ptr>
    4eb8:	8082                	ret
