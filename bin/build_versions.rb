#!/usr/bin/env ruby
# frozen_string_literal: true

# Builds every version of the documentation listed in versions.json into one site:
#
#   /3.0/, /2.9/ ...   one copy of the site per version, built from its branch or tag
#   /tool/cmd/ ...     the addresses without a version redirect to the stable version
#
# Usage: bundle exec ruby bin/build_versions.rb [--out DIR] [--ref VERSION=REF] [--head-for BRANCH]
#
#   --out DIR          where to write the site (default: _site)
#   --ref VERSION=REF  build VERSION from another git ref (repeatable)
#   --head-for BRANCH  build the version that comes from BRANCH from HEAD instead; a branch that is
#                      not in versions.json stands for the stable one (for the CI)
#
# versions.json lists the versions from newest to oldest: the ones before `stable` are in
# development, the ones after it are old. The pages come from each branch or tag; the files in SHARED
# always come from this checkout, so the selector works the same in every version and old versions
# need no maintenance. Only committed changes are built.
require 'fileutils'
require 'json'
require 'open3'
require 'optparse'
require 'tmpdir'

ROOT = File.expand_path('..', __dir__)
SITE_URL = 'https://docs.flamapy.org'
SHARED = %w[
  _plugins/versioned_links.rb
  _includes/header_custom.html
  _includes/version_banner.html
  _layouts/default.html
].freeze

def git(*args)
  out, status = Open3.capture2('git', '-C', ROOT, *args)
  status.success? ? out.strip : nil
end

# A local branch or tag if there is one, else the branch on origin (a CI checkout has only its own).
def resolve(ref)
  [ref, "origin/#{ref}"].each do |name|
    commit = git('rev-parse', '--verify', '--quiet', "#{name}^{commit}")
    return commit if commit
  end
  abort "build_versions: no branch, tag or commit '#{ref}' here or on origin"
end

def redirect_page(target)
  <<~HTML
    <!DOCTYPE html>
    <html lang="en-US">
    <head>
      <meta charset="UTF-8">
      <title>flamapy docs</title>
      <link rel="canonical" href="#{SITE_URL}#{target}">
      <script>location.replace("#{target}" + location.search + location.hash);</script>
      <noscript><meta http-equiv="refresh" content="0; url=#{target}"></noscript>
    </head>
    <body><a href="#{target}">This page has moved</a></body>
    </html>
  HTML
end

def build(version, commit, config, out)
  Dir.mktmpdir('flamapy-docs') do |source|
    system("git -C '#{ROOT}' archive #{commit} | tar -x -C '#{source}'", exception: true)
    SHARED.each do |file|
      FileUtils.mkdir_p(File.dirname(File.join(source, file)))
      FileUtils.cp(File.join(ROOT, file), File.join(source, file))
    end
    FileUtils.mkdir_p(File.join(source, '_data'))
    File.write(File.join(source, '_data', 'versions.json'), JSON.generate(config))
    # JSON is YAML, so this is a valid Jekyll configuration file.
    override = File.join(source, '_version_config.yml')
    File.write(override, JSON.generate('baseurl' => "/#{version}", 'url' => SITE_URL,
                                       'docs_version' => version,
                                       'docs_status' => config['status'][version]))
    system({ 'JEKYLL_ENV' => 'production' }, 'bundle', 'exec', 'jekyll', 'build', '--quiet',
           '--source', source, '--destination', File.join(out, version),
           '--config', "#{File.join(source, '_config.yml')},#{override}",
           chdir: ROOT, exception: true)
  end
end

options = { out: File.join(ROOT, '_site'), refs: {} }
OptionParser.new do |parser|
  parser.on('--out DIR') { |dir| options[:out] = File.expand_path(dir) }
  parser.on('--ref PAIR') { |pair| options[:refs].store(*pair.split('=', 2)) }
  parser.on('--head-for BRANCH') { |branch| options[:head_for] = branch }
end.parse!

config = JSON.parse(File.read(File.join(ROOT, 'versions.json')))
names = config['versions'].map { |entry| entry['version'] }
stable = config['stable']
abort "build_versions: stable version #{stable} is not in the list" unless names.include?(stable)
unknown = options[:refs].keys - names
abort "build_versions: unknown version #{unknown.join(', ')}" unless unknown.empty?
config['status'] = names.each_with_index.to_h do |name, index|
  [name, %w[development stable old][(index <=> names.index(stable)) + 1]]
end
if options[:head_for]
  entry = config['versions'].find { |version| version['ref'] == options[:head_for] }
  options[:refs][entry ? entry['version'] : stable] ||= 'HEAD'
end

out = options[:out]
marker = File.join(out, '.built-by-build_versions')
if Dir.exist?(out) && !Dir.empty?(out)
  known = File.exist?(marker) || out == File.join(ROOT, '_site')
  abort "build_versions: #{out} is not empty and was not made by this script" unless known
  FileUtils.rm_rf(out)
end
FileUtils.mkdir_p(out)
FileUtils.touch(marker)

config['versions'].each do |entry|
  version = entry['version']
  commit = resolve(options[:refs][version] || entry['ref'])
  puts "#{version} (#{config['status'][version]}) from #{commit[0, 7]}"
  build(version, commit, config, out)
end

stable_root = File.join(out, stable)
pages = Dir.glob('**/*.html', base: stable_root) - ['404.html']
pages.each do |page|
  target = "/#{stable}/#{page.delete_suffix('index.html').delete_suffix('.html')}"
  file = File.join(out, page)
  FileUtils.mkdir_p(File.dirname(file))
  File.write(file, redirect_page(target))
end
# GitHub Pages only serves the 404 page of the root.
FileUtils.cp(File.join(stable_root, '404.html'), out)
puts "#{pages.size} addresses without a version redirect to #{stable}"
