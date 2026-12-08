# -*- mode: ruby -*-

# the libraries of the xord/all monorepo next to this repository, as the
# app takes them (see lib/terminalow.rb), for rake without bundler too
%w[xot rucy rays reflex reflex-terminal reflex-packager]
  .map  {|s| File.expand_path "../#{s}/lib", __dir__}
  .each {|s| $:.unshift s if !$:.include?(s) && File.directory?(s)}

require 'xot/rake'
require 'reflex/packager/rake'


# rake package, archive, release, clean and clobber
package_application

# rake changelog:update, then a commit of ChangeLog.md raises VERSION, and
# a tag of the version, made on CI, releases the app
automate_release

# rake test, running test/**/test_*.rb
test_application


task :default => :run

task :run do
  sh 'ruby main.rb'
end
