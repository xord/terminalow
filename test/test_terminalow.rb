require 'test/unit'
require 'terminalow'

class TestTerminalow < Test::Unit::TestCase
  def test_version()
    assert_match(/\A\d+(\.\d+)*\z/, Terminalow.version)
  end
end
