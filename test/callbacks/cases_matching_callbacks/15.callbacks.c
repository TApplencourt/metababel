#include <metababel/metababel.h>
#include <assert.h>
#include <string.h>

// event_1 and event_2 have the same signature but different param names: both must match.
static void event_set_callback(void *btx_handle, void *usr_data, const char *event_class_name,
                               const char *param) {
  if (strcmp(event_class_name, "event_1") == 0)
    assert(strcmp(param, "value_1") == 0);
  else if (strcmp(event_class_name, "event_2") == 0)
    assert(strcmp(param, "value_2") == 0);
  else
    assert(0);
}

void btx_register_usr_callbacks(void *btx_handle) {
  btx_register_callbacks_event_set(btx_handle, &event_set_callback);
}
