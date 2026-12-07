# frozen_string_literal: true

require 'base_test'

# Make each allocation of a generated component fail in turn (test/alloc_failure.h); the
# component under test has `btx_alloc_failures: true`. Each run must give the same output as
# without failure, or fail cleanly: exit status 1 (babeltrace2's error, not a signal or an
# exit() from the plugin) and, with METABABEL_VALGRIND, no valgrind error.
module AllocFailureTest
  include GenericTest

  def test_run
    cmd = get_graph_execution_command(build_components, btx_connect)
    expected = run_command(cmd)
    (1..).each do |n|
      stdout_str, stderr_str, status = Open3.capture3({ 'BTX_FAIL_ALLOC' => n.to_s }, cmd)
      # Past the last allocation
      break unless stderr_str.include?('btx-alloc-failure')

      context = "BTX_FAIL_ALLOC=#{n} #{cmd}\nstderr:#{stderr_str}"
      if status.success?
        assert_equal(expected, stdout_str, context)
      else
        assert_equal(1, status.exitstatus, context)
      end
      assert_not_match(/^==\d+==/, stderr_str, context) if ENV['METABABEL_VALGRIND']
    end
  end
end

class TestAllocFailuresSourcePackets < Test::Unit::TestCase
  include AllocFailureTest
  extend VariableAccessor
  include VariableClassAccessor

  def self.startup
    @btx_components = [
      {
        btx_component_type: 'SOURCE',
        btx_component_downstream_model: './test/model/cases_model_constructs/9.btx_model.yaml',
        btx_log_path: './test/model/cases_model_constructs/9.btx_log.txt',
        btx_alloc_failures: true,
      },
    ]
  end
end

class TestAllocFailuresFilterMatching < Test::Unit::TestCase
  include AllocFailureTest
  extend VariableAccessor
  include VariableClassAccessor

  def self.startup
    @btx_components = [
      {
        btx_component_type: 'SOURCE',
        btx_component_downstream_model: './test/callbacks/cases_matching_callbacks/2.btx_model.yaml',
        btx_log_path: './test/callbacks/cases_matching_callbacks/2.btx_log.in',
      },
      {
        btx_component_type: 'FILTER',
        btx_component_upstream_model: './test/callbacks/cases_matching_callbacks/2.btx_model.yaml',
        btx_component_downstream_model: './test/callbacks/cases_matching_callbacks/2.btx_model.yaml',
        btx_component_callbacks: './test/callbacks/cases_matching_callbacks/2.btx_callbacks.yaml',
        btx_file_usr_callbacks: './test/callbacks/cases_matching_callbacks/2.callbacks.c',
        btx_alloc_failures: true,
      },
    ]
  end
end

class TestAllocFailuresSink < Test::Unit::TestCase
  include AllocFailureTest
  extend VariableAccessor
  include VariableClassAccessor

  def self.startup
    @btx_components = [
      {
        btx_component_type: 'SOURCE',
        btx_component_downstream_model: './test/state_machine/cases_no_missing_messages/1.btx_model.yaml',
        btx_log_path: './test/state_machine/cases_no_missing_messages/1.btx_log.txt',
      },
      {
        btx_component_type: 'FILTER',
        btx_component_upstream_model: './test/state_machine/cases_no_missing_messages/1.btx_model.yaml',
        btx_component_downstream_model: './test/state_machine/cases_no_missing_messages/1.btx_model.yaml',
        btx_file_usr_callbacks: './test/state_machine/cases_no_missing_messages/3.filter_callbacks.c',
      },
      {
        btx_component_type: 'SINK',
        btx_component_upstream_model: './test/state_machine/cases_no_missing_messages/1.btx_model.yaml',
        btx_file_usr_callbacks: './test/state_machine/cases_no_missing_messages/1.sink_callbacks.c',
        btx_alloc_failures: true,
      },
    ]
  end
end
