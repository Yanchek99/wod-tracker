require 'open3'

namespace :worktrees do
  desc 'List databases left behind by removed worktrees (DROP=1 permanently deletes them)'
  task prune_databases: :environment do
    abort 'Only for local development' unless Rails.env.development?

    list, status = Open3.capture2('git', 'worktree', 'list', '--porcelain', chdir: Rails.root.to_s)
    abort 'Could not list the git worktrees' unless status.success?

    connection = ActiveRecord::Base.connection
    orphans = WorktreeDatabase.orphans(connection.select_values('SELECT datname FROM pg_database ORDER BY datname'), list.scan(/^worktree (.+)$/).flatten)

    puts 'No leftover databases' if orphans.empty?
    orphans.each do |name|
      connection.drop_database(name) if ENV['DROP'] == '1'
      puts "#{ENV['DROP'] == '1' ? 'Dropped' : 'Would drop'} #{name}"
    end
  end
end
