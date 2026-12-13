require 'json'
require 'time'

# Measures one agent run from its Claude Code session transcript
# (~/.claude/projects/*/<session>.jsonl), so agents never self-report numbers.
module RunMetrics
  DENIAL = /\APermission to use (\S+) with command (.+?) has been denied\.?\z/

  # tokens_new counts fresh input and cache writes; tokens_cached counts cache
  # reads, which cost about a tenth as much. cost_usd is nil until the session
  # exits: Claude Code writes cost-state only then, and a background session
  # stays open and idle after its work.
  Result = Data.define(:tokens_new, :tokens_cached, :tokens_out, :turns, :duration_s, :cost_usd, :denied) do
    def to_line
      denials = denied.empty? ? '' : " (#{denied.join(', ')})"
      cost = cost_usd ? "$#{format('%.2f', cost_usd)}" : 'cost pending'
      "`agent-metrics` #{tokens} · #{turns} turns · #{duration_s / 60}m #{duration_s % 60}s · #{cost} · denied: #{denied.size}#{denials}"
    end

    private

    def tokens
      "tokens #{group(tokens_new)} new / #{group(tokens_cached)} cached in / #{group(tokens_out)} out"
    end

    def group(number)
      number.to_s.reverse.scan(/\d{1,3}/).join(',').reverse
    end
  end

  def self.from_lines(lines)
    parsed = lines.filter_map { |line| parse(line) }
    records = parsed.group_by { |r| r['type'] }
    build(usages(records.fetch('assistant', [])), records.fetch('cost-state', []).last,
          records.fetch('user', []).flat_map { |r| denials(r) }, span_s(parsed))
  end

  # One usage per message id: a streamed message can span several records.
  def self.usages(assistant_records)
    assistant_records.filter_map { |r| r['message'] }.select { |m| m['usage'] }.to_h { |m| [m['id'], m['usage']] }.values
  end

  # Working time: cost-state's totalDuration also counts the idle time after the work.
  def self.span_s(records)
    times = records.filter_map { |r| Time.iso8601(r['timestamp']) if r['timestamp'].is_a?(String) }
    times.empty? ? 0 : (times.max - times.min).to_i
  end

  def self.parse(line)
    JSON.parse(line)
  rescue JSON::ParserError
    nil
  end

  def self.denials(record)
    content = record.dig('message', 'content')
    return [] unless content.is_a?(Array)

    content.filter_map do |item|
      next unless item.is_a?(Hash) && item['type'] == 'tool_result' && item['is_error']

      match = DENIAL.match(text_of(item['content']))
      "#{match[1]}: #{match[2]}" if match
    end
  end

  def self.text_of(content)
    return content.to_s unless content.is_a?(Array)

    content.filter_map { |part| part['text'] if part.is_a?(Hash) }.join
  end

  def self.build(usages, cost_state, denied, duration_s)
    Result.new(
      tokens_new: usages.sum { |u| u.values_at('input_tokens', 'cache_creation_input_tokens').sum(&:to_i) },
      tokens_cached: usages.sum { |u| u['cache_read_input_tokens'].to_i },
      tokens_out: usages.sum { |u| u['output_tokens'].to_i },
      turns: usages.size,
      duration_s: duration_s,
      cost_usd: cost_state&.fetch('totalCostUSD', nil)&.to_f,
      denied: denied
    )
  end
  private_class_method :usages, :span_s, :parse, :denials, :text_of, :build
end
