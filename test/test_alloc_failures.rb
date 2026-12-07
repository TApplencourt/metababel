# frozen_string_literal: true

require 'base_test'

# Make each allocation of a generated component fail in turn (test/alloc_failure.h): the
# component under test is the one with `btx_alloc_failures: true`. For every allocation,
# the graph must either give the same output as without failure, or fail cleanly (exit
# status 1, babeltrace2's error): no crash, no exit() from the plugin, no hang and, with
# METABABEL_VALGRIND, no valgrind error or leak.
module AllocFailureTest
  include GenericTest

  MARKER = 'btx-alloc-failure: failing allocation'
  TIMEOUT = 120 # seconds, per run (valgrind is slow)

  def test_run
    components = build_components
    cmd = get_graph_execution_command(components, btx_connect)
    expected = run_command(cmd)

    n = 1
    loop do
      result = run_with_timeout({ 'BTX_FAIL_ALLOC' => n.to_s }, cmd)
      # Past the last allocation: done
      break unless result[1].include?(MARKER)

      check_run("BTX_FAIL_ALLOC=#{n} #{cmd}", result, expected)
      n += 1
    end
    assert_operator(n, :>, 1, 'No allocation was made: is the component built with btx_alloc_failures?')
  end

  private

  def check_run(cmd, result, expected)
    stdout_str, stderr_str, status = result
    context = "#{cmd}\nstderr:#{stderr_str}"
    refute(status.signaled?, "Killed by signal #{status.termsig}: #{context}")
    if status.success?
      assert_equal(expected, stdout_str, "Succeeded with a different output: #{context}")
    else
      assert_equal(1, status.exitstatus, "Not a babeltrace2 error (exit() from the plugin?): #{context}")
    end
    assert_not_match(/^==\d+==/, stderr_str, "valgrind errors: #{context}") if ENV['METABABEL_VALGRIND']
  end

  def run_with_timeout(env, cmd)
    Open3.popen3(env, cmd) do |stdin, stdout, stderr, wait_thr|
      stdin.close
      out = Thread.new { stdout.read }
      err = Thread.new { stderr.read }
      unless wait_thr.join(TIMEOUT)
        Process.kill('KILL', wait_thr.pid)
        flunk("Timeout after #{TIMEOUT}s: #{env} #{cmd}")
      end
      [out.value, err.value, wait_thr.value]
    end
  end
end

class TestAllocFailuresSourceParams < Test::Unit::TestCase
  include AllocFailureTest
  extend VariableAccessor
  include VariableClassAccessor

  def self.startup
    @btx_components = [
      {
        btx_component_type: 'SOURCE',
        btx_component_downstream_model: './test/model/cases_usr_params/1.btx_model.yaml',
        btx_component_params_model: './test/model/cases_usr_params/1.btx_params.yaml',
        btx_component_params: 'param_1="a",param_2=true,param_3=1,param_4=+9223372036854775808',
        btx_file_usr_callbacks: './test/model/cases_usr_params/1.callbacks.c',
        btx_alloc_failures: true,
      },
    ]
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

class TestAllocFailuresFilterOnDownstream < Test::Unit::TestCase
  include AllocFailureTest
  extend VariableAccessor
  include VariableClassAccessor

  def self.startup
    @btx_components = [
      {
        btx_component_type: 'SOURCE',
        btx_component_downstream_model: './test/callbacks/cases_on_downstream_message_callback/1.btx_model.yaml',
        btx_log_path: './test/callbacks/cases_on_downstream_message_callback/1.btx_log.txt',
      },
      {
        btx_component_type: 'FILTER',
        btx_component_upstream_model: './test/callbacks/cases_on_downstream_message_callback/1.btx_model.yaml',
        btx_component_downstream_model: './test/callbacks/cases_on_downstream_message_callback/1.btx_model.yaml',
        btx_file_usr_callbacks: './test/callbacks/cases_on_downstream_message_callback/1.callbacks.c',
        btx_component_enable_callbacks: 'on_downstream',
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
