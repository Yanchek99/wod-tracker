# A load prescribed relative to the athlete (Linda's 1 1/2 body weight deadlift, a heavy day at 80%
# of 1RM) instead of fixed pounds. `load` keeps meaning canonical pounds; see #70.
class AddLoadPercentToExercises < ActiveRecord::Migration[8.1]
  def change
    add_column :exercises, :load_percent, :integer
    add_column :exercises, :load_percent_of, :integer
  end
end
