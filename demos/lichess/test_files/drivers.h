#ifndef CHESS_HOST_DRIVERS_H
#define CHESS_HOST_DRIVERS_H

#include <stdint.h>

uint64_t read_time(void);
#define TIMER_TO_MS(ticks) (ticks)

#endif
