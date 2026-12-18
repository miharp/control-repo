source 'https://rubygems.org'

# Control-repo-wide testing. Onceover compiles every role against representative
# node factsets (see spec/onceover.yaml), complementing the per-module
# rspec-puppet suite in site-modules/profile.
#
# Run from the control-repo root:
#   bundle install
#   bundle exec onceover run spec
group :test do
  # Pin OpenVox to the same major the profile module targets (>= 8 < 9). Do not
  # add the 'puppet' gem: it also ships lib/puppet and would shadow OpenVox.
  gem 'openvox', ENV.fetch('OPENVOX_GEM_VERSION', '~> 8.0'), require: false

  gem 'onceover', '~> 6.0', require: false

  # Shows what a pull request changes in the compiled catalogs (the catalog_diff
  # job in CI). Catalog Diff is a module, not a published gem, so Bundler loads
  # it from Git and needs the version.
  gem 'onceover-catalog_diff', git: 'https://github.com/miharp/onceover-catalog_diff', tag: 'v0.2.0'
  gem 'puppet-catalog_diff', '5.0.0', git: 'https://github.com/voxpupuli/puppet-catalog_diff', tag: 'v5.0.0', require: false

  # hiera.yaml uses the eyaml backend; rspec-puppet loads the encryptor during
  # compilation. Throwaway keys are generated at test time (see spec/spec_helper.rb).
  gem 'hiera-eyaml', require: false
end
