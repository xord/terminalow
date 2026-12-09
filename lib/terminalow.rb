%w[xot rucy rays reflex reflex-terminal]
  .map  {|s| File.expand_path "../../#{s}/lib", __dir__}
  .each {|s| $:.unshift s if !$:.include?(s) && File.directory?(s)}

require 'reflex-terminal'

require 'terminalow/version'
require 'terminalow/settings'
require 'terminalow/window'
require 'terminalow/app'
