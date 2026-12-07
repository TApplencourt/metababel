# frozen_string_literal: true

require 'base_test'

# The harness must see a failing command as a failure: otherwise failing tests pass silently.
class TestHarnessRunCommand < Test::Unit::TestCase
  include Assertions

  # Killed by a signal, like a C test whose assert fails (SIGABRT) or that segfaults.
  KILLED_BY_SIGNAL = %(ruby -e "Process.kill('ABRT', Process.pid)")

  def test_exit_status
    run_command('true')
    run_command('false', refute: true)
    assert_raise(Test::Unit::AssertionFailedError) { run_command('false') }
  end

  def test_killed_by_signal
    run_command(KILLED_BY_SIGNAL, refute: true)
    assert_raise(Test::Unit::AssertionFailedError) { run_command(KILLED_BY_SIGNAL) }
  end
end
