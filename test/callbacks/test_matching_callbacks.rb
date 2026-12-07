# frozen_string_literal: true

require 'base_test'
require 'tmpdir'

class TestMatchingConflictingSignatures < Test::Unit::TestCase
  include GenericTest
  extend VariableAccessor
  include VariableClassAccessor

  def self.startup
    @btx_components = [
      {
        btx_component_type: 'FILTER',
        btx_component_upstream_model: './test/callbacks/cases_matching_callbacks/1.btx_model.yaml',
        btx_component_downstream_model: './test/callbacks/cases_matching_callbacks/1.btx_model.yaml',
        btx_component_callbacks: './test/callbacks/cases_matching_callbacks/1.btx_callbacks.yaml',
        btx_metababel_generation_fail: true,
      },
    ]
  end
end

class TestMatchingCallbackCallingOrder < Test::Unit::TestCase
  # Ensure the calling order of matching callbacks comply the same as defined in the model.

  include GenericTest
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
      },
    ]

    @btx_output_validation = './test/callbacks/cases_matching_callbacks/2.btx_log.out'
  end
end

class TestMatchingAndRegularEventCallbacksDispatchDifferentEvents < Test::Unit::TestCase
  # The matching callbacks dispatch event_1, and event_2 while automatic callbacks dispatch event_3.

  include GenericTest
  extend VariableAccessor
  include VariableClassAccessor

  def self.startup
    @btx_components = [
      {
        btx_component_type: 'SOURCE',
        btx_component_downstream_model: './test/callbacks/cases_matching_callbacks/3.btx_model.yaml',
        btx_log_path: './test/callbacks/cases_matching_callbacks/3.btx_log.txt',
      },
      {
        btx_component_type: 'SINK',
        btx_component_upstream_model: './test/callbacks/cases_matching_callbacks/3.btx_model.yaml',
        btx_component_callbacks: './test/callbacks/cases_matching_callbacks/3.btx_callbacks.yaml',
        btx_file_usr_callbacks: './test/callbacks/cases_matching_callbacks/3.callbacks.c',
      },
    ]
  end
end

class TestCallMatchingCallbackWithTimestamp < Test::Unit::TestCase
  # Validate the _timestamp is passed properly in matchinig callbacks.

  include GenericTest
  extend VariableAccessor
  include VariableClassAccessor

  def self.startup
    @btx_components = [
      {
        btx_component_type: 'SOURCE',
        btx_component_downstream_model: './test/callbacks/cases_matching_callbacks/4.btx_model.yaml',
        btx_log_path: './test/callbacks/cases_matching_callbacks/4.btx_log.txt',
      },
      {
        btx_component_type: 'FILTER',
        btx_component_upstream_model: './test/callbacks/cases_matching_callbacks/4.btx_model.yaml',
        btx_component_downstream_model: './test/callbacks/cases_matching_callbacks/4.btx_model.yaml',
        btx_component_callbacks: './test/callbacks/cases_matching_callbacks/4.btx_callbacks.yaml',
        btx_file_usr_callbacks: './test/callbacks/cases_matching_callbacks/4.callbacks.c',
      },
    ]

    @btx_output_validation = './test/callbacks/cases_matching_callbacks/4.btx_log.txt'
    @btx_ctf_roundtrip_bug = CTF_ROUNDTRIP_BUG_CLOCK
  end
end

class TestMatchingTwoEvents < Test::Unit::TestCase
  # One matching expression match more than one event.

  include GenericTest
  extend VariableAccessor
  include VariableClassAccessor

  def self.startup
    @btx_components = [
      {
        btx_component_type: 'SOURCE',
        btx_component_downstream_model: './test/callbacks/cases_matching_callbacks/5.btx_model.yaml',
        btx_log_path: './test/callbacks/cases_matching_callbacks/5.btx_log.txt',
      },
      {
        btx_component_type: 'SINK',
        btx_component_upstream_model: './test/callbacks/cases_matching_callbacks/5.btx_model.yaml',
        btx_component_callbacks: './test/callbacks/cases_matching_callbacks/5.btx_callbacks.yaml',
        btx_file_usr_callbacks: './test/callbacks/cases_matching_callbacks/5.callbacks.c',
      },
    ]
  end
end

class TestMatchingEventNameAndMembers < Test::Unit::TestCase
  # 2 events match by name, but just one match both name and arguments.

  include GenericTest
  extend VariableAccessor
  include VariableClassAccessor

  def self.startup
    @btx_components = [
      {
        btx_component_type: 'SOURCE',
        btx_component_downstream_model: './test/callbacks/cases_matching_callbacks/6.btx_model.yaml',
        btx_log_path: './test/callbacks/cases_matching_callbacks/6.btx_log.in',
      },
      {
        btx_component_type: 'FILTER',
        btx_component_upstream_model: './test/callbacks/cases_matching_callbacks/6.btx_model.yaml',
        btx_component_downstream_model: './test/callbacks/cases_matching_callbacks/6.btx_model.yaml',
        btx_component_callbacks: './test/callbacks/cases_matching_callbacks/6.btx_callbacks.yaml',
        btx_file_usr_callbacks: './test/callbacks/cases_matching_callbacks/6.callbacks.c',
      },
    ]

    @btx_output_validation = './test/callbacks/cases_matching_callbacks/6.btx_log.out'
  end
end

class TestMatchingSimilarMembers < Test::Unit::TestCase
  # One member regex match more than one member on an event. Should fail.

  include GenericTest
  extend VariableAccessor
  include VariableClassAccessor

  def self.startup
    @btx_components = [
      {
        btx_component_type: 'SINK',
        btx_component_upstream_model: './test/callbacks/cases_matching_callbacks/7.btx_model.yaml',
        btx_component_callbacks: './test/callbacks/cases_matching_callbacks/7.btx_callbacks.yaml',
        btx_metababel_generation_fail: true,
      },
    ]
  end
end

class TestExcludeEventNameInMatching < Test::Unit::TestCase
  include GenericTest
  extend VariableAccessor
  include VariableClassAccessor

  def self.startup
    @btx_components = [
      {
        btx_component_type: 'SOURCE',
        btx_component_downstream_model: './test/callbacks/cases_matching_callbacks/8.btx_model.yaml',
        btx_log_path: './test/callbacks/cases_matching_callbacks/8.btx_log.txt',
      },
      {
        btx_component_type: 'SINK',
        btx_component_upstream_model: './test/callbacks/cases_matching_callbacks/8.btx_model.yaml',
        btx_component_callbacks: './test/callbacks/cases_matching_callbacks/8.btx_callbacks.yaml',
        btx_file_usr_callbacks: './test/callbacks/cases_matching_callbacks/8.callbacks.c',
      },
    ]
  end
end

class TestCallMatchingCallbackWithEnvironmentVariables < Test::Unit::TestCase
  # Validate that environment entries are passed properly into matchinig callbacks.

  include GenericTest
  extend VariableAccessor
  include VariableClassAccessor

  def self.startup
    @btx_components = [
      {
        btx_component_type: 'SOURCE',
        btx_component_downstream_model: './test/callbacks/cases_matching_callbacks/9.btx_downstream_model.yaml',
        btx_file_usr_callbacks: './test/callbacks/cases_matching_callbacks/9.source_callbacks.c',
      },
      {
        btx_component_type: 'SINK',
        btx_component_upstream_model: './test/callbacks/cases_matching_callbacks/9.btx_upstream_model.yaml',
        btx_component_callbacks: './test/callbacks/cases_matching_callbacks/9.btx_callbacks.yaml',
        btx_file_usr_callbacks: './test/callbacks/cases_matching_callbacks/9.sink_callbacks.c',
      },
    ]
  end
end

class TestSplitMatchAndExtract < Test::Unit::TestCase
  include GenericTest
  extend VariableAccessor
  include VariableClassAccessor

  def self.startup
    @btx_components = [
      {
        btx_component_type: 'SOURCE',
        btx_component_downstream_model: './test/callbacks/cases_matching_callbacks/10.btx_model.yaml',
        btx_log_path: './test/callbacks/cases_matching_callbacks/10.btx_log.in',
      },
      {
        btx_component_type: 'SINK',
        btx_component_upstream_model: './test/callbacks/cases_matching_callbacks/10.btx_model.yaml',
        btx_component_callbacks: './test/callbacks/cases_matching_callbacks/10.btx_callbacks.yaml',
        btx_file_usr_callbacks: './test/callbacks/cases_matching_callbacks/10.callbacks.c',
      },
    ]
  end
end

class TestMatchFieldInEventsSubset < Test::Unit::TestCase
  # We match a subset of events in usr_event_1. We extract not argument.
  # We reuse the events matched in usr_event_1. We extract an argument.
  include GenericTest
  extend VariableAccessor
  include VariableClassAccessor

  def self.startup
    @btx_components = [
      {
        btx_component_type: 'SOURCE',
        btx_component_downstream_model: './test/callbacks/cases_matching_callbacks/11.btx_model.yaml',
        btx_log_path: './test/callbacks/cases_matching_callbacks/11.btx_log.in',
      },
      {
        btx_component_type: 'SINK',
        btx_component_upstream_model: './test/callbacks/cases_matching_callbacks/11.btx_model.yaml',
        btx_component_callbacks: './test/callbacks/cases_matching_callbacks/11.btx_callbacks.yaml',
        btx_file_usr_callbacks: './test/callbacks/cases_matching_callbacks/11.callbacks.c',
      },
    ]
  end
end

class TestFilterEventsInEventSubset < Test::Unit::TestCase
  # We match a subset of events in usr_event_1. We extract not argument.
  # We reuse the events matched in usr_event_1 and refine the match to
  # those events that have a payload field.
  include GenericTest
  extend VariableAccessor
  include VariableClassAccessor

  def self.startup
    @btx_components = [
      {
        btx_component_type: 'SOURCE',
        btx_component_downstream_model: './test/callbacks/cases_matching_callbacks/12.btx_model.yaml',
        btx_log_path: './test/callbacks/cases_matching_callbacks/12.btx_log.in',
      },
      {
        btx_component_type: 'SINK',
        btx_component_upstream_model: './test/callbacks/cases_matching_callbacks/12.btx_model.yaml',
        btx_component_callbacks: './test/callbacks/cases_matching_callbacks/12.btx_callbacks.yaml',
        btx_file_usr_callbacks: './test/callbacks/cases_matching_callbacks/12.callbacks.c',
      },
    ]
  end
end

class TestUnRegisteredEventsMatchingRendering < Test::Unit::TestCase
  # Verify that an unregistered 'set_id' is not included in the rendering.
  include GenericTest
  extend VariableAccessor
  include VariableClassAccessor

  def self.startup
    @btx_components = [
      {
        btx_component_type: 'SINK',
        btx_component_upstream_model: './test/callbacks/cases_matching_callbacks/13.btx_model.yaml',
        btx_component_callbacks: './test/callbacks/cases_matching_callbacks/13.btx_callbacks.yaml',
        btx_file_usr_callbacks: './test/callbacks/cases_matching_callbacks/13.callbacks.c',
        btx_compilation_should_fail: true,
      },
    ]
  end
end

class TestHashAreGood < Test::Unit::TestCase
  # Verify that an unregistered 'set_id' is not included in the rendering.
  include GenericTest
  extend VariableAccessor
  include VariableClassAccessor

  def self.startup
    @btx_components = [
      {
        btx_component_type: 'SINK',
        btx_component_upstream_model: './test/callbacks/cases_matching_callbacks/14.btx_model.yaml',
        btx_component_callbacks: './test/callbacks/cases_matching_callbacks/14.btx_callbacks.yaml',
        btx_compilation_should_fail: true, # No callbacks, no nothing. This tests metababel
      },
    ]
  end
end

class TestMatchEventsSameSignatureDifferentParamName < Test::Unit::TestCase
  # Validate we match two events having the same signature but different param names.
  # event_1: string param_1, event_2: string param_2.
  include GenericTest
  extend VariableAccessor
  include VariableClassAccessor

  def self.startup
    @btx_components = [
      {
        btx_component_type: 'SOURCE',
        btx_component_downstream_model: './test/callbacks/cases_matching_callbacks/15.btx_model.yaml',
        btx_log_path: './test/callbacks/cases_matching_callbacks/15.btx_log.in',
      },
      {
        btx_component_type: 'SINK',
        btx_component_upstream_model: './test/callbacks/cases_matching_callbacks/15.btx_model.yaml',
        btx_component_callbacks: './test/callbacks/cases_matching_callbacks/15.btx_callbacks.yaml',
        btx_file_usr_callbacks: './test/callbacks/cases_matching_callbacks/15.callbacks.c',
      },
    ]
  end
end

class TestMatchingMembersAliasSameMember < Test::Unit::TestCase
  # Two match members (^dummy, _1$) matching the same member (dummy_1) in one of the matched
  # events: the event is matched, the callback gets dummy_1 twice, and metababel warns.
  include GenericTest
  extend VariableAccessor
  include VariableClassAccessor

  def self.startup
    @btx_components = [
      {
        btx_component_type: 'SOURCE',
        btx_component_downstream_model: './test/callbacks/cases_matching_callbacks/16.btx_model.yaml',
        btx_log_path: './test/callbacks/cases_matching_callbacks/16.btx_log.in',
      },
      {
        btx_component_type: 'SINK',
        btx_component_upstream_model: './test/callbacks/cases_matching_callbacks/16.btx_model.yaml',
        btx_component_callbacks: './test/callbacks/cases_matching_callbacks/16.btx_callbacks.yaml',
        btx_file_usr_callbacks: './test/callbacks/cases_matching_callbacks/16.callbacks.c',
      },
    ]
  end

  def test_aliasing_warning
    Dir.mktmpdir do |dir|
      _, stderr_str, status = Open3.capture3(
        'ruby', '-I', './lib', './bin/metababel', '-t', 'SINK',
        '-u', './test/callbacks/cases_matching_callbacks/16.btx_model.yaml',
        '-m', './test/callbacks/cases_matching_callbacks/16.btx_callbacks.yaml', '-o', dir
      )
      assert(status.success?, stderr_str)
      assert_equal(<<~TEXT, stderr_str)
        Warning: in event 'event', the 2 match members '^dummy' and '_1$' match the same member 'dummy_1': these 2 callback arguments are aliases of the same value.
      TEXT
    end
  end
end
