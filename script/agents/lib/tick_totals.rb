require 'json'
require 'time'

# Totals the PM's own runs from the ticks.jsonl that pm_tick appends, one line
# per `claude -p --output-format json` result stamped with `at`.
module TickTotals
  SUMMED = %i[tokens_in tokens_out cost_usd duration_ms].freeze

  def self.summarize(lines, since:)
    ticks = lines.filter_map { |line| parse(line) }.select { |t| t[:at] >= since }
    # Stdlib only (run with --disable-gems), so no ActiveSupport index_with.
    totals = ticks.each_with_object(Hash.new(0)) { |t, sums| SUMMED.each { |k| sums[k] += t[k] } }
    { ticks: ticks.size, tokens_in: totals[:tokens_in], tokens_out: totals[:tokens_out], cost_usd: totals[:cost_usd],
      duration_s: totals[:duration_ms] / 1000 }
  end

  def self.parse(line)
    record = JSON.parse(line)
    usage = record['usage'] || {}
    { at: Time.iso8601(record.fetch('at')), cost_usd: record['total_cost_usd'].to_f, duration_ms: record['duration_ms'].to_i,
      tokens_in: usage.values_at('input_tokens', 'cache_read_input_tokens', 'cache_creation_input_tokens').sum(&:to_i),
      tokens_out: usage['output_tokens'].to_i }
  rescue JSON::ParserError, KeyError, ArgumentError, TypeError
    nil
  end
  private_class_method :parse
end
