# frozen_string_literal: true

require 'base_test'

# Round-trip a variable-length BLOB byte buffer: source pushes a known buffer,
# filter reads it back and re-emits, the default text sink pretty-prints it.
class TestBlobDynamic < Test::Unit::TestCase
  include GenericTest
  extend VariableAccessor
  include VariableClassAccessor

  def self.startup
    @btx_components = [
      {
        btx_component_type: 'SOURCE',
        btx_component_downstream_model: './test/data_types/cases_blob_dynamic/1.btx_model.yaml',
        btx_file_usr_callbacks: './test/data_types/cases_blob_dynamic/1.source_callbacks.c',
      },
      {
        btx_component_type: 'FILTER',
        btx_component_upstream_model: './test/data_types/cases_blob_dynamic/1.btx_model.yaml',
        btx_component_downstream_model: './test/data_types/cases_blob_dynamic/1.btx_model.yaml',
        btx_file_usr_callbacks: './test/data_types/cases_blob_dynamic/1.filter_callbacks.c',
      },
    ]

    @btx_output_validation = './test/data_types/cases_blob_dynamic/1.btx_log.txt'
    @btx_ctf_roundtrip_bug = CTF_ROUNDTRIP_BUG_BLOB
  end
end
