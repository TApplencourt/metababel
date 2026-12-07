#include <assert.h>
#include <metababel/metababel.h>
#include <stdlib.h>
#include <string.h>

// In `event`, both match members (^dummy, _1$) match dummy_1: the callback gets its value twice.
// In `event_2`, they match two different members.
struct data_s {
  uint64_t event_count;
  uint64_t event_2_count;
};

typedef struct data_s data_t;

static void btx_initialize_usr_data(void **usr_data) {
  *usr_data = calloc(1, sizeof(data_t));
}

static void btx_finalize_usr_data(void *usr_data) {
  data_t *data = (data_t *)usr_data;
  assert(data->event_count == 1);
  assert(data->event_2_count == 1);
  free(data);
}

static void usr_event_callback(void *btx_handle, void *usr_data, const char *event_class_name,
                               uint64_t dummy, uint64_t ends_with_1) {
  data_t *data = (data_t *)usr_data;
  if (strcmp(event_class_name, "event") == 0) {
    assert(dummy == 1 && ends_with_1 == 1);
    data->event_count += 1;
  } else if (strcmp(event_class_name, "event_2") == 0) {
    assert(dummy == 2 && ends_with_1 == 3);
    data->event_2_count += 1;
  } else {
    assert(0);
  }
}

void btx_register_usr_callbacks(void *btx_handle) {
  btx_register_callbacks_initialize_component(btx_handle, &btx_initialize_usr_data);
  btx_register_callbacks_finalize_component(btx_handle, &btx_finalize_usr_data);
  btx_register_callbacks_usr_event(btx_handle, &usr_event_callback);
}
