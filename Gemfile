source 'https://rubygems.org'

# The gems come from the xord/all monorepo next to this repository, so that
# the packager bundles them; the released gems are the standalone fallback.
all      = File.expand_path '..', __dir__
monorepo = File.file? File.join(all, 'reflex', 'reflex.gemspec')

if monorepo
  %i[xot rucy rays reflex reflex-terminal].each do |dir|
    name = {reflex: :reflexion}[dir] || dir
    # relative, as Gemfile.lock keeps it, to be the same on CI
    gem name.to_s, path: "../#{dir}"
  end
else
  gem 'reflexion'
  gem 'reflex-terminal'
end

group :development do
  gem 'rake'
  gem 'test-unit'

  # for the tasks to package and release the app, see the Rakefile; not in
  # the default group, whose gems the packager puts in the app
  monorepo ? gem('reflex-packager', path: '../reflex-packager') : gem('reflex-packager')
end
