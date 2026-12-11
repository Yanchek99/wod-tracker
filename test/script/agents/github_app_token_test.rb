require 'test_helper'
require_relative '../../../script/agents/lib/github_app_token'

class GithubAppTokenTest < ActiveSupport::TestCase
  APP_ID = '12345'.freeze
  INSTALLATION_ID = '67890'.freeze
  TOKEN_URL = "https://api.github.com/app/installations/#{INSTALLATION_ID}/access_tokens".freeze

  setup do
    @key = OpenSSL::PKey::RSA.new(2048)
    @dir = Dir.mktmpdir
    @cache_path = File.join(@dir, 'token.json')
    @now = Time.utc(2026, 12, 11, 12, 0, 0)
  end

  teardown { FileUtils.remove_entry(@dir) }

  test 'jwt carries the app id and a short lifetime, signed RS256' do
    jwt = GithubAppToken.jwt(app_id: APP_ID, private_key: @key, now: @now)
    header_b64, payload_b64, signature_b64 = jwt.split('.')

    header = JSON.parse(Base64.urlsafe_decode64(header_b64))
    payload = JSON.parse(Base64.urlsafe_decode64(payload_b64))

    assert_equal 'RS256', header['alg']
    assert_equal APP_ID, payload['iss']
    assert_equal @now.to_i - 60, payload['iat']
    assert_equal @now.to_i + 540, payload['exp']
    assert @key.public_key.verify(OpenSSL::Digest.new('SHA256'), Base64.urlsafe_decode64(signature_b64), "#{header_b64}.#{payload_b64}")
  end

  test 'mints a token once and serves it from the cache' do
    stub_token_request('tok1', @now + 1.hour)

    assert_equal 'tok1', minter.token
    assert_equal 'tok1', minter.token
    assert_requested :post, TOKEN_URL, times: 1
  end

  test 'refreshes when the cached token is within 10 minutes of expiry' do
    write_cache('old', @now + 9.minutes)
    stub_token_request('tok2', @now + 1.hour)

    assert_equal 'tok2', minter.token
    assert_requested :post, TOKEN_URL, times: 1
  end

  test 'writes the cache file with mode 600' do
    stub_token_request('tok1', @now + 1.hour)
    minter.token

    assert_equal '600', format('%o', File.stat(@cache_path).mode & 0o777)
  end

  test 'raises with the status and no token on a non-201 response' do
    stub_request(:post, TOKEN_URL).to_return(status: 401, body: { token: 'leaked' }.to_json)

    error = assert_raises(GithubAppToken::Error) { minter.token }
    assert_includes error.message, '401'
    assert_not_includes error.message, 'leaked'
  end

  private

  def minter
    GithubAppToken.new(app_id: APP_ID, installation_id: INSTALLATION_ID, private_key_pem: @key.to_pem,
                       cache_path: @cache_path, clock: -> { @now })
  end

  def stub_token_request(token, expires_at)
    stub_request(:post, TOKEN_URL)
      .with(headers: { 'Authorization' => /\ABearer [\w-]+\.[\w-]+\.[\w-]+\z/ })
      .to_return(status: 201, body: { token: token, expires_at: expires_at.iso8601 }.to_json)
  end

  def write_cache(token, expires_at)
    File.write(@cache_path, { token: token, expires_at: expires_at.iso8601 }.to_json)
  end
end
