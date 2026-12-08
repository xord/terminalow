$:.unshift File.expand_path('lib', __dir__)

require 'terminalow'

Terminalow::App.new.start
