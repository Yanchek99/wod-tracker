require 'json'

# Measures one agent run from its Claude Code session transcript
# (~/.claude/projects/*/<session>.jsonl), so agents never self-report numbers.
module RunMetrics
  DENIAL = /\APermission to use (\S+) with command (.+?) has been denied\.?\z/

  Result = Data.define(:tokens_in, :tokens_out, :turns, :duration_s, :cost_usd, :denied) do
    def to_line
      denials = denied.empty? ? '' : " (#{denied.join(', ')})"
      "`agent-metrics` tokens #{group(tokens_in)} in / #{group(tokens_out)} out · #{turns} turns · " \
        "#{duration_s / 60}m #{duration_s % 60}s · $#{format('%.2f', cost_usd)} · denied: #{denied.size}#{denials}"
    end

    private

    def group(number)
      number.to_s.reverse.scan(/\d{1,3}/).join(',').reverse
    end
  end

  def self.from_lines(lines)
    records = lines.filter_map { |line| parse(line) }.group_by { |r| r['type'] }
    build(usages(records.fetch('assistant', [])), records.fetch('cost-state', []).last,
          records.fetch('user', []).flat_map { |r| denials(r) })
  end

  # One usage per message id: a streamed message can span several records.
  def self.usages(assistant_records)
    assistant_records.filter_map { |r| r['message'] }.select { |m| m['usage'] }.to_h { |m| [m['id'], m['usage']] }.values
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

  def self.build(usages, cost_state, denied)
    Result.new(
      tokens_in: usages.sum { |u| u.values_at('input_tokens', 'cache_read_input_tokens', 'cache_creation_input_tokens').sum(&:to_i) },
      tokens_out: usages.sum { |u| u['output_tokens'].to_i },
      turns: usages.size,
      duration_s: (cost_state&.fetch('totalDuration', 0).to_i / 1000),
      cost_usd: cost_state&.fetch('totalCostUSD', 0).to_f,
      denied: denied
    )
  end
  private_class_method :parse, :usages, :denials, :text_of, :build
end
