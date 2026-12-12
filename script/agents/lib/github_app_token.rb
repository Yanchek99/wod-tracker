require 'fileutils'
require 'json'
require 'net/http'
require 'openssl'
require 'time'

# Mints a GitHub App installation token for unattended agent runs, caching it so
# repeated `gh` calls reuse one token and refreshing it before its 1-hour expiry.
# Stdlib only (no Rails, no gems): the `gh` shim runs it with `ruby --disable-gems`.
class GithubAppToken
  class Error < StandardError; end

  REFRESH_MARGIN = 600
  API = 'https://api.github.com'.freeze

  def self.jwt(app_id:, private_key:, now:)
    header = encode({ alg: 'RS256', typ: 'JWT' })
    payload = encode({ iat: now.to_i - 60, exp: now.to_i + 540, iss: app_id })
    signature = private_key.sign(OpenSSL::Digest.new('SHA256'), "#{header}.#{payload}")
    "#{header}.#{payload}.#{base64url(signature)}"
  end

  def self.encode(hash)
    base64url(hash.to_json)
  end

  # base64 is a bundled gem since Ruby 3.4, so pack instead of requiring it.
  def self.base64url(bytes)
    [bytes].pack('m0').tr('+/', '-_').delete('=')
  end
  private_class_method :encode, :base64url

  def initialize(app_id:, installation_id:, private_key_pem:, cache_path:, clock: -> { Time.now.utc })
    @app_id = app_id
    @installation_id = installation_id
    @private_key_pem = private_key_pem
    @cache_path = cache_path
    @clock = clock
  end

  def token
    cached = read_cache
    return cached['token'] if cached && Time.iso8601(cached['expires_at']) - @clock.call > REFRESH_MARGIN

    fresh = request_token
    write_cache(fresh)
    fresh['token']
  end

  private

  def read_cache
    JSON.parse(File.read(@cache_path))
  rescue Errno::ENOENT, JSON::ParserError
    nil
  end

  def write_cache(data)
    FileUtils.mkdir_p(File.dirname(@cache_path))
    tmp = "#{@cache_path}.#{Process.pid}.tmp"
    File.open(tmp, File::WRONLY | File::CREAT | File::TRUNC, 0o600) { |f| f.write(data.slice('token', 'expires_at').to_json) }
    File.rename(tmp, @cache_path)
  end

  def request_token
    uri = URI("#{API}/app/installations/#{@installation_id}/access_tokens")
    request = Net::HTTP::Post.new(uri)
    request['Authorization'] = "Bearer #{self.class.jwt(app_id: @app_id, private_key: OpenSSL::PKey::RSA.new(@private_key_pem), now: @clock.call)}"
    request['Accept'] = 'application/vnd.github+json'
    response = Net::HTTP.start(uri.host, uri.port, use_ssl: true) { |http| http.request(request) }
    raise Error, "GitHub App token request failed with HTTP #{response.code}" unless response.code == '201'

    JSON.parse(response.body)
  end
end
