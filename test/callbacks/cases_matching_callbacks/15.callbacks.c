#include <assert.h>
#include <metababel/metababel.h>
#include <stdlib.h>
#include <string.h>

// event_1 and event_2 have the same signature but different param names: both must match.
struct data_s {
  uint64_t event_1_count;
  uint64_t event_2_count;
};

typedef struct data_s data_t;

static void btx_initialize_usr_data(void **usr_data) {
  *usr_data = calloc(1, sizeof(data_t));
}

static void btx_finalize_usr_data(void *usr_data) {
  data_t *data = (data_t *)usr_data;
  assert(data->event_1_count == 1);
  assert(data->event_2_count == 1);
  free(data);
}

static void event_set_callback(void *btx_handle, void *usr_data, const char *event_class_name,
                               const char *param) {
  data_t *data = (data_t *)usr_data;
  if (strcmp(event_class_name, "event_1") == 0) {
    assert(strcmp(param, "value_1") == 0);
    data->event_1_count += 1;
  } else if (strcmp(event_class_name, "event_2") == 0) {
    assert(strcmp(param, "value_2") == 0);
    data->event_2_count += 1;
  } else {
    assert(0);
  }
}

void btx_register_usr_callbacks(void *btx_handle) {
  btx_register_callbacks_initialize_component(btx_handle, &btx_initialize_usr_data);
  btx_register_callbacks_finalize_component(btx_handle, &btx_finalize_usr_data);
  btx_register_callbacks_event_set(btx_handle, &event_set_callback);
}
