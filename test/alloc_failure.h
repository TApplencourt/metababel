/* Allocation-failure injection, for test/test_alloc_failures.rb.
 *
 * test/Makefile force-includes this header in the generated files (not the
 * user callbacks) when built with BTX_ALLOC_FAILURES=1. With the environment
 * variable BTX_FAIL_ALLOC=N, the N-th allocation of the plugin returns NULL
 * (only that one), and a marker line is printed on stderr so the test knows a
 * failure was injected. Without BTX_FAIL_ALLOC, allocations are unchanged.
 */
#pragma once
/* Declare the real functions before the macros below rename them */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

/* One counter per plugin (hidden: each .so gets its own), shared by its files */
__attribute__((weak, visibility("hidden"))) unsigned long btx_alloc_count;

static inline int btx_alloc_should_fail(void) {
  static long fail_at = -1;
  if (fail_at == -1) {
    const char *s = getenv("BTX_FAIL_ALLOC");
    fail_at = s ? atol(s) : 0;
  }
  if (++btx_alloc_count != (unsigned long)fail_at)
    return 0;
  fprintf(stderr, "btx-alloc-failure: failing allocation %lu\n",
          btx_alloc_count);
  return 1;
}

static inline void *btx_test_malloc(size_t size) {
  return btx_alloc_should_fail() ? NULL : malloc(size);
}

static inline void *btx_test_calloc(size_t n, size_t size) {
  return btx_alloc_should_fail() ? NULL : calloc(n, size);
}

static inline void *btx_test_realloc(void *p, size_t size) {
  return btx_alloc_should_fail() ? NULL : realloc(p, size);
}

static inline char *btx_test_strdup(const char *s) {
  return btx_alloc_should_fail() ? NULL : strdup(s);
}

#define malloc(size) btx_test_malloc(size)
#define calloc(n, size) btx_test_calloc(n, size)
#define realloc(p, size) btx_test_realloc(p, size)
#undef strdup
#define strdup(s) btx_test_strdup(s)
