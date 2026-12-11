require 'test_helper'
require_relative '../../../script/agents/lib/tick_totals'

class TickTotalsTest < ActiveSupport::TestCase
  test 'sums ticks since a time' do
    lines = [tick('2026-12-07T00:00:00Z', 100, 10, 0.25, 60_000),
             tick('2026-12-14T07:00:00Z', 200, 20, 0.5, 120_000),
             tick('2026-12-15T07:00:00Z', 300, 30, 1.0, 30_000)]

    totals = TickTotals.summarize(lines, since: Time.iso8601('2026-12-14T06:00:00Z'))

    assert_equal({ ticks: 2, tokens_in: 500, tokens_out: 50, duration_s: 150 }, totals.except(:cost_usd))
    assert_in_delta 1.5, totals[:cost_usd]
  end

  test 'ignores bad lines' do
    totals = TickTotals.summarize(['nope', '{"at":"bad"}', tick('2026-12-15T07:00:00Z', 1, 1, 0.01, 1000)],
                                  since: Time.iso8601('2026-12-14T06:00:00Z'))

    assert_equal 1, totals[:ticks]
  end

  private

  def tick(at, input, output, cost, duration_ms)
    { at: at, kind: 'tick', total_cost_usd: cost, duration_ms: duration_ms,
      usage: { input_tokens: input, cache_read_input_tokens: 0, cache_creation_input_tokens: 0, output_tokens: output } }.to_json
  end
end
