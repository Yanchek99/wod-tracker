# The weekly retrospective runs on the first PM tick after Monday 06:00 local
# time, once a week, even when the Mac slept through Monday (#2065 addendum).
# A failed attempt waits a day before retrying, so a broken retro can't re-run
# (and spend) on every 30-minute tick or crowd out the normal ticks.
module RetroSchedule
  DAY = 86_400

  def self.due?(now:, last_run:, last_attempt: nil)
    return false if last_attempt && now - last_attempt < DAY

    last_run.nil? || last_run < boundary(now)
  end

  # The most recent Monday 06:00 at or before now, in now's UTC offset.
  def self.boundary(now)
    six_today = Time.new(now.year, now.month, now.day, 6, 0, 0, now.utc_offset)
    monday = six_today - (((now.wday - 1) % 7) * DAY)
    monday > now ? monday - (7 * DAY) : monday
  end
  private_class_method :boundary
end
