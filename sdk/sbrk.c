#include <errno.h>
#include <stddef.h>
#include <stdint.h>

extern unsigned char _heap_start[];
extern unsigned char _heap_limit[];

/* Newlib uses this to grow or trim the heap. The linker reserves the stack. */
void *_sbrk(ptrdiff_t increment) {
  static uintptr_t heap_end;
  const uintptr_t start = (uintptr_t)_heap_start;
  const uintptr_t limit = (uintptr_t)_heap_limit;
  const uintptr_t previous = heap_end == 0 ? start : heap_end;

  if (increment < 0) {
    /* Unsigned subtraction handles PTRDIFF_MIN without signed overflow. */
    const uintptr_t shrink = 0u - (uintptr_t)increment;
    if (shrink <= previous - start) {
      heap_end = previous - shrink;
      return (void *)previous;
    }
  } else if ((uintptr_t)increment <= limit - previous) {
    heap_end = previous + (uintptr_t)increment;
    return (void *)previous;
  }

  errno = ENOMEM;
  return (void *)-1;
}
