/* Allocation-failure injection, for test/test_alloc_failures.rb.
 *
 * test/Makefile force-includes this header in the generated files (not the
 * user callbacks) when built with BTX_ALLOC_FAILURES=1. With BTX_FAIL_ALLOC=N,
 * the N-th allocation of the plugin returns NULL and prints a marker on stderr.
 */
#pragma once
/* Declare the real functions before the macros below wrap them */
#include <stdio.h>
#include <stdlib.h>

/* One counter per plugin (hidden: each .so gets its own), shared by its files */
__attribute__((weak, visibility("hidden"))) unsigned long btx_alloc_count;

static inline int btx_alloc_fails(void) {
  const char *n = getenv("BTX_FAIL_ALLOC");
  if (!n || ++btx_alloc_count != strtoul(n, NULL, 10))
    return 0;
  fprintf(stderr, "btx-alloc-failure: failing allocation %lu\n",
          btx_alloc_count);
  return 1;
}

#define malloc(size) (btx_alloc_fails() ? NULL : malloc(size))
#define calloc(n, size) (btx_alloc_fails() ? NULL : calloc(n, size))
#define realloc(p, size) (btx_alloc_fails() ? NULL : realloc(p, size))
