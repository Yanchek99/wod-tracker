require 'test_helper'
require_relative '../../../script/agents/lib/run_metrics'

class RunMetricsTest < ActiveSupport::TestCase
  test 'sums tokens, turns and cost, keeping cache reads apart from new input' do
    result = RunMetrics.from_lines([assistant('m1', input: 2, read: 100, create: 50, output: 10),
                                    assistant('m2', input: 1, read: 200, create: 0, output: 5),
                                    cost_state(0.5, 246_000)])

    assert_equal 53, result.tokens_new
    assert_equal 300, result.tokens_cached
    assert_equal 15, result.tokens_out
    assert_equal 2, result.turns
    assert_in_delta 0.5, result.cost_usd
  end

  test 'dedupes records by message id' do
    record = assistant('m1', input: 2, read: 100, create: 50, output: 10)
    result = RunMetrics.from_lines([record, record])

    assert_equal 52, result.tokens_new
    assert_equal 1, result.turns
  end

  test 'collects permission denials only' do
    result = RunMetrics.from_lines([tool_result('Permission to use Bash with command git stash list has been denied.'),
                                    tool_result('Exit code 1: no such file')])

    assert_equal ['Bash: git stash list'], result.denied
  end

  test 'reads denials whose content is a list of text parts' do
    record = { type: 'user', message: { content: [{ type: 'tool_result', is_error: true,
                                                    content: [{ type: 'text', text: 'Permission to use Edit with command x has been denied.' }] }] } }

    assert_equal ['Edit: x'], RunMetrics.from_lines([record.to_json]).denied
  end

  test 'uses the latest cost state' do
    result = RunMetrics.from_lines([cost_state(0.1, 1000), cost_state(0.3, 5000)])

    assert_in_delta 0.3, result.cost_usd
  end

  # Claude Code writes cost-state only when the session's process exits, and a
  # background session stays open and idle after its work.
  test 'cost is pending while the session is still open' do
    result = RunMetrics.from_lines([assistant('m1', input: 1, read: 0, create: 0, output: 1)])

    assert_nil result.cost_usd
  end

  # cost-state's totalDuration counts the idle time after the work too.
  test 'duration runs from the first to the last message' do
    result = RunMetrics.from_lines([assistant('m1', input: 1, read: 0, create: 0, output: 1, at: '2026-12-12T22:59:18Z'),
                                    tool_result('Exit code 1', at: '2026-12-12T23:00:00Z'),
                                    assistant('m2', input: 1, read: 0, create: 0, output: 1, at: '2026-12-12T23:02:42Z'),
                                    cost_state(1.31, 3_862_482)])

    assert_equal 204, result.duration_s
  end

  test 'skips unparseable lines' do
    result = RunMetrics.from_lines(['not json', '', assistant('m1', input: 1, read: 0, create: 0, output: 1)])

    assert_equal 1, result.turns
  end

  test 'to_line formats the summary' do
    result = RunMetrics.from_lines([assistant('m1', input: 2, read: 100, create: 50, output: 10, at: '2026-12-01T10:00:00Z'),
                                    assistant('m2', input: 1, read: 200, create: 0, output: 5, at: '2026-12-01T10:04:06Z'),
                                    cost_state(0.5, 9_999_000)])

    assert_equal '`agent-metrics` tokens 53 new / 300 cached in / 15 out · 2 turns · 4m 6s · $0.50 · denied: 0', result.to_line
  end

  test 'to_line shows a pending cost, lists denials and groups thousands' do
    result = RunMetrics.from_lines([assistant('m1', input: 44_307, read: 1_988_284, create: 0, output: 1250),
                                    tool_result('Permission to use Bash with command git stash list has been denied.')])

    assert_equal '`agent-metrics` tokens 44,307 new / 1,988,284 cached in / 1,250 out · 1 turns · 0m 0s · cost pending · ' \
                 'denied: 1 (Bash: git stash list)', result.to_line
  end

  private

  def assistant(id, at: nil, **tokens)
    usage = { input_tokens: tokens.fetch(:input), cache_read_input_tokens: tokens.fetch(:read),
              cache_creation_input_tokens: tokens.fetch(:create), output_tokens: tokens.fetch(:output) }
    { type: 'assistant', timestamp: at, message: { id: id, usage: usage } }.compact.to_json
  end

  def cost_state(cost, duration_ms)
    { type: 'cost-state', totalCostUSD: cost, totalDuration: duration_ms }.to_json
  end

  def tool_result(text, at: nil)
    { type: 'user', timestamp: at, message: { content: [{ type: 'tool_result', content: text, is_error: true }] } }.compact.to_json
  end
end
