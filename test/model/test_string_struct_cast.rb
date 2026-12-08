# frozen_string_literal: true

require 'test/unit'
require 'metababel'

# A struct can't go in a string field (its bytes contain null bytes): the model must use a blob_static.
class TestStringStructCast < Test::Unit::TestCase
  def test_raises
    model = {
      stream_classes: [{
        name: 'sc',
        event_classes: [{
          name: 'event',
          payload_field_class: {
            type: 'structure',
            members: [{
              name: 'pf_1',
              field_class: { type: 'string', cast_type: 'usr_struct_t', cast_type_is_struct: true },
            }],
          },
        }],
      }],
    }
    error = assert_raise(RuntimeError) { Babeltrace2Gen::BTTraceClass.from_h(nil, model) }
    assert_match(/blob_static/, error.message)
  end
end
