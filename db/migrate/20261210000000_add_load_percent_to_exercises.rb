# A load prescribed relative to the athlete (Linda's 1 1/2 body weight deadlift, a heavy day at 80%
# of 1RM) instead of fixed pounds. `load` keeps meaning canonical pounds; see #70.
class AddLoadPercentToExercises < ActiveRecord::Migration[8.1]
  def change
    change_table :exercises, bulk: true do |t|
      t.integer :load_percent
      t.integer :load_percent_of
    end
  end
end
