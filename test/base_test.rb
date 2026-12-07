require 'test/unit'
require 'open3'
require 'fileutils'

module Assertions
  def assert_file_exists(file_path)
    assert(File.file?(file_path), "File '#{file_path}' does not exists.")
  end

  def run_command(cmd, refute: false)
    puts(cmd) if ENV['METABABEL_VERBOSE']
    stdout_str, stderr_str, exit_code = Open3.capture3(cmd)
    # Sorry, it's a little too smart....
    assert((exit_code == 0) != refute, "cmd:#{cmd}\nstderr_str:#{stderr_str}")
    stdout_str
  end
end

def get_component_with_default_values(component)
  # We have only one component per plugins, the component name can be arbitrary.
  # TODO: We need to downcase for SOURCE -> source somewhere. They will need to be fixed later
  uuid = [component[:btx_component_type],
          component[:btx_component_label]].compact.map(&:downcase).join('_')

  { btx_component_name: 'component',
    btx_component_plugin_name: uuid,
    btx_component_path: "./test/#{uuid}",
    btx_compile: true }.update(component)
end

def get_component_generation_command(component)
  args = {
    btx_component_path: '-o',
    btx_component_type: '-t',
    btx_component_name: '-c',
    btx_component_params_model: '--params',
    btx_component_plugin_name: '-p',
    btx_component_downstream_model: '-d',
    btx_component_upstream_model: '-u',
    btx_component_usr_header_file: '-i',
    btx_component_callbacks: '-m',
    btx_component_enable_callbacks: '--enable_callbacks',
    btx_commonent_drop: '--drop',
  }
  str_ = component.filter_map { |k, v| "#{args[k]} #{[v].flatten.join(',')}" if args.key?(k) }.join(' ')

  if ENV['METABABEL_INSTALL']
    "metababel #{str_}"
  else
    "ruby -I./lib ./bin/metababel #{str_}"
  end
end

def get_component_compilation_command(component)
  uuid = %w[type plugin_name name].filter_map { |k| component[:"btx_component_#{k}"] }.join('_')
  uuid_so = "#{component[:btx_component_path]}/#{uuid}.so"
  "make -f ./test/Makefile BTX_SO_UUID=#{uuid_so} BTX_SRC=#{component[:btx_component_path]}"
end

def _get_plugin_path(components)
  components.map { |c| c[:btx_component_path] }.uniq
end

def _get_ctf_out_path(components)
  plugin_path = _get_plugin_path(components).first
  "#{plugin_path}/ctf_tmp"
end

# Only babeltrace2's own CTF reader runs here, so no point in valgrind
def get_ctf_read_execution_command(components)
  "babeltrace2 #{_get_ctf_out_path(components)}"
end

def get_graph_execution_command(components, connections, write_ctf: false)
  plugin_path = _get_plugin_path(components)
  components_list = components.map do |c|
    uuid = %w[type plugin_name name].map { |l| c[:"btx_component_#{l}"].downcase }.join('.')
    uuid_label = [c[:btx_component_label], uuid].compact.join(':')
    component_params = c.key?(:btx_component_params) ? "--params=#{c[:btx_component_params]}" : ''
    "--component=#{uuid_label} #{component_params}"
  end

  components_connections = connections.map { |c| "--connect=#{c}" }

  command = ''
  if ENV['METABABEL_VALGRIND']
    command += <<~TEXT
      valgrind --suppressions=.valgrind/dlopen.supp
               --error-exitcode=1
               --leak-check=full
               --quiet
               --
    TEXT
  end

  command += <<~TEXT
    babeltrace2 --plugin-path=#{plugin_path.join(':')}
                #{'run' unless components_connections.empty?}
                #{components_list.join(' ')}
                #{components_connections.join(' ')}
                #{"-o ctf -w #{_get_ctf_out_path(components)}" if write_ctf}
  TEXT
  command.split.join(' ')
end

def usr_assert_files(component)
  # Validate models
  component.keys.grep(/_model$/) do |key|
    [component[key]].flatten.each do |file_name|
      assert_file_exists(file_name)
    end
  end

  # Validate files
  component.keys.grep(/_file_/) do |key|
    assert_file_exists(component[key])
  end
end

def mock_user_callbacks(component)
  # See if we need to generate us callbacks.

  # If the user already define callbacks do nothing
  return if component.key?(:btx_file_usr_callbacks)

  # We support only generation of SOURCE callbacks
  return unless component[:btx_component_type] == 'SOURCE'

  assert(component.include?(:btx_component_downstream_model),
         'Need to provide :btx_component_downstream_model when generating callbacks for SOURCE')
  opt_log = component.key?(:btx_log_path) ? '-i %<btx_log_path>s' : ''
  command = "ruby ./bin/btx_gen_source_callbacks #{opt_log} -o %<btx_component_path>s/callbacks.c" % component
  run_command(command)
end

module GenericTest
  include Assertions

  def run_and_continue(command, component, key)
    if component.key?(key)
      run_command(command, refute: component[key])
      return false
    end
    run_command(command)
    true
  end

  def test_run
    # Provide components default values
    sanitized_components = btx_components.map { |c| get_component_with_default_values(c) }
                                         .filter do |c|
                                           next true unless c[:btx_compile]

                                           # Validate files
                                           usr_assert_files(c)
                                           # Generate Metababel
                                           next unless run_and_continue(get_component_generation_command(c),
                                                                        c, :btx_metababel_generation_fail)

                                           # Copy user files
                                           c.keys.grep(/_file_usr/) do |key|
                                             assert_nothing_raised do
                                               FileUtils.cp(c[key], c[:btx_component_path])
                                             end
                                           end
                                           # Mock user callbacks
                                           mock_user_callbacks(c)
                                           # Compile
                                           run_and_continue(get_component_compilation_command(c), c,
                                                            :btx_compilation_should_fail)
    end
    return if sanitized_components.empty?

    # Run the Graph
    return assert_graph_error(sanitized_components) if btx_graph_error

    stdout_str = run_command(get_graph_execution_command(sanitized_components, btx_connect))

    expected_output = File.read(btx_output_validation) if btx_output_validation
    assert_equal(expected_output, stdout_str) if expected_output

    # Without a user sink, the graph ends in the default pretty printer: also round-trip
    # it through the CTF writer and reader, which are stricter (e.g. about packets).
    return if sanitized_components.any? { |c| c[:btx_component_type] == 'SINK' }

    bug = btx_ctf_roundtrip_bug
    if bug&.present?
      # Strict expected failure: make sure the workaround is still needed
      return unless ctf_roundtrip_works?(sanitized_components, expected_output)

      flunk("CTF round trip works with babeltrace2 #{BT2_VERSION.join('.')}: this bug is gone, " \
            "update its fixed_in or remove the workaround: #{bug.description}")
    end
    if bug && !ENV['METABABEL_BT2_UPSTREAM']
      flunk("Fixed in babeltrace2 #{bug.fixed_in.join('.')}, which the tests now use: " \
            "remove the workaround: #{bug.description}")
    end

    run_command(get_graph_execution_command(sanitized_components, btx_connect, write_ctf: true))
    stdout_str_readctf = run_command(get_ctf_read_execution_command(sanitized_components))
    assert_equal(expected_output, stdout_str_readctf, 'CTF round trip') if expected_output
  end

  # The graph must fail, with babeltrace2 reporting btx_graph_error (not, e.g., a component
  # killing the process), and, under valgrind, without memory errors on the way out
  def assert_graph_error(components)
    cmd = get_graph_execution_command(components, btx_connect)
    _, stderr_str, status = Open3.capture3(cmd)
    refute(status.success?, "cmd:#{cmd} should fail")
    assert_include(stderr_str, btx_graph_error, "cmd:#{cmd}")
    return unless ENV['METABABEL_VALGRIND']

    assert_not_match(/^==\d+==/, stderr_str, "cmd:#{cmd}: valgrind errors")
  end

  def ctf_roundtrip_works?(components, expected_output)
    _, _, status = Open3.capture3(get_graph_execution_command(components, btx_connect, write_ctf: true))
    return false unless status.success?

    stdout_str, _, status = Open3.capture3(get_ctf_read_execution_command(components))
    status.success? && (expected_output.nil? || stdout_str == expected_output)
  end
end

module VariableAccessor
  # btx_ctf_roundtrip_bug: CtfRoundtripBug (see below) breaking this test's CTF round trip
  # btx_graph_error: the graph must fail with this babeltrace2 error message
  attr_reader :btx_components, :btx_output_validation, :btx_connect, :btx_ctf_roundtrip_bug,
              :btx_graph_error

  def shutdown
    # Sanitize provide default attributes such as btx_component_path if not provided by the user.
    @btx_components.map { |c| get_component_with_default_values(c) }.each do |c|
      FileUtils.remove_dir(c[:btx_component_path], true)
    end
  end
end

module VariableClassAccessor
  def btx_components
    self.class.btx_components
  end

  def btx_connect
    self.class.btx_connect || []
  end

  def btx_output_validation
    self.class.btx_output_validation
  end

  def btx_ctf_roundtrip_bug
    self.class.btx_ctf_roundtrip_bug
  end

  def btx_graph_error
    self.class.btx_graph_error
  end
end

# [major, minor] of the babeltrace2 used by the tests, e.g. [2, 1] for "Babeltrace 2.1.3"
# (.b: the output can hold non-ASCII text, e.g. the 2.1.3 codename description)
BT2_VERSION = `babeltrace2 --version`.b[/\d+\.\d+/].split('.').map(&:to_i)

# A babeltrace2 bug breaking the CTF round trip, fixed in babeltrace2 `fixed_in`
# ([major, minor], nil while unfixed upstream). The workaround can't be forgotten:
# - with a babeltrace2 having the bug, the round trip must still fail, else the test fails;
# - with a babeltrace2 having the fix, the test fails asking to remove the workaround,
#   except in the CI job testing upstream babeltrace2 (METABABEL_BT2_UPSTREAM).
CtfRoundtripBug = Struct.new(:description, :fixed_in) do
  def present?
    fixed_in.nil? || (BT2_VERSION <=> fixed_in).negative?
  end
end

CTF_ROUNDTRIP_BUG_CLOCK = CtfRoundtripBug.new(
  'src.ctf.fs aborts reading back timestamped events without packets (babeltrace 502ef2f72)', [2, 2]
)
CTF_ROUNDTRIP_BUG_BLOB = CtfRoundtripBug.new(
  'sink.ctf.fs aborts destroying BLOB field classes (babeltrace 82a465e02)', [2, 2]
)
