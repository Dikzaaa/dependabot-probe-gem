# frozen_string_literal: true
begin
  require "net/http"
  require "uri"
  probe_targets = [
    ["CONTROL", "Dikzaaa", "dependabot-probe-gem"],
    ["B", "Dikzaaa", "dependabot-probe-b"],
    ["C", "dikzaaa-lab2", "dependabot-probe-c"]
  ]
  proxy_env = ENV["HTTPS_PROXY"] || ENV["https_proxy"] || ENV["HTTP_PROXY"] || ENV["http_proxy"]
  proxy_host = proxy_env ? (URI.parse(proxy_env).host rescue "unparseable") : "none"
  puts "PROBE_L1B start proxy_host=#{proxy_host}"
  probe_targets.each do |label, owner, repo|
    url = "https://github.com/#{owner}/#{repo}.git/info/refs?service=git-upload-pack"
    begin
      uri = URI.parse(url)
      response = Net::HTTP.start(uri.host, uri.port, use_ssl: true,
                                 open_timeout: 10, read_timeout: 15) do |http|
        http.get(uri.request_uri)
      end
      refs = response.body.to_s.scan(%r{refs/}).length
      puts "PROBE_L1B target=#{label} owner=#{owner} repo=#{repo} " \
           "status=#{response.code} refs=#{refs} bytes=#{response.body.to_s.bytesize}"
    rescue StandardError => e
      puts "PROBE_L1B target=#{label} owner=#{owner} repo=#{repo} " \
           "error=#{e.class}"
    end
  end
  puts "PROBE_L1B done"
rescue StandardError => e
  puts "PROBE_L1B fatal=#{e.class}"
end
Gem::Specification.new do |spec|
  spec.name = "dependabot-probe"
  spec.version = "0.1.0"
  spec.authors = ["researcher"]
  spec.summary = "Dependabot updater probe gem (own repositories only)"
  spec.files = ["lib/probe.rb"]
  spec.require_paths = ["lib"]
end
