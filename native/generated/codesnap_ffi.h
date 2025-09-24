#ifndef CODESNAP_FFI_H
#define CODESNAP_FFI_H

#include <stdarg.h>
#include <stdbool.h>
#include <stdint.h>
#include <stdlib.h>
#include <stdint.h>

typedef struct CodesnapBuffer {
  uint8_t *data;
  uintptr_t len;
} CodesnapBuffer;

typedef struct CodesnapResult {
  int32_t code;
  struct CodesnapBuffer data;
  char *error;
} CodesnapResult;

struct CodesnapResult codesnap_generate_png(const char *config_json);

void codesnap_free_buffer(struct CodesnapBuffer buffer);

void codesnap_free_string(char *ptr);

void codesnap_free_result(struct CodesnapResult result);

#endif  /* CODESNAP_FFI_H */
