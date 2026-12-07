/* Minimal babeltrace2 plugin, linked by test/Makefile to detect which linker flags
 * a plugin needs on this platform. */
#include <babeltrace2/babeltrace.h>

static bt_message_iterator_class_next_method_status
next(bt_self_message_iterator *self_message_iterator,
     bt_message_array_const messages, uint64_t capacity, uint64_t *count) {
  return BT_MESSAGE_ITERATOR_CLASS_NEXT_METHOD_STATUS_END;
}

BT_PLUGIN_MODULE();
BT_PLUGIN(probe);
BT_PLUGIN_SOURCE_COMPONENT_CLASS(probe, next);
