# frozen_string_literal: true

# The pages link to each other from the root of the site ([planner](/tool/choosing_backend)). A
# version is served under its own path (/2.9/), so those links get that prefix once rendered.
# Links to a version (/3.0/...) are left alone. Without a baseurl there is nothing to do.
module VersionedLinks
  ROOT_LINK = %r{\b(href|src)=(["'])/(?!/|\d+\.\d+(?:/|["']))}

  def self.prefix(html, baseurl)
    html.gsub(ROOT_LINK) { "#{Regexp.last_match(1)}=#{Regexp.last_match(2)}#{baseurl}/" }
  end
end

Jekyll::Hooks.register %i[pages documents], :post_render do |page|
  baseurl = page.site.config['baseurl'].to_s
  next if baseurl.empty? || page.output_ext != '.html'

  page.output = VersionedLinks.prefix(page.output, baseurl)
end
