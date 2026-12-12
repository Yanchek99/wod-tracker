require 'test_helper'
require 'open3'
require 'tmpdir'

# The designer, tester and knowledge agents copy files only through these
# scripts, so their allow rules can't be stretched with extra paths or `..`.
class FileScriptsTest < ActiveSupport::TestCase
  AGENTS = Rails.root.join('script/agents').to_s

  setup do
    @dir = Dir.mktmpdir
    @fc = File.join(@dir, 'fc')
    @shots = File.join(@dir, 'playwright')
    @work = File.join(@dir, 'work')
    FileUtils.mkdir_p([File.join(@fc, 'Archive'), File.join(@fc, 'exports/issue-12'), @shots, @work])
    File.write(File.join(@fc, 'wod-tracker-new-look.figcraft'), 'design')
  end

  teardown { FileUtils.rm_rf(@dir) }

  test 'backup_design copies the design file without overwriting an earlier backup' do
    assert run_script('backup_design', '12').last.success?
    assert run_script('backup_design', '12').last.success?

    assert_equal 'design', File.read(File.join(@fc, 'Archive/wod-tracker-before-issue-12.figcraft'))
    assert_path_exists File.join(@fc, 'Archive/wod-tracker-before-issue-12-2.figcraft')
  end

  test 'backup_design refuses anything but an issue number' do
    ['12/../../x', '', 'abc', '12 13'].each do |arg|
      assert_not run_script('backup_design', *arg.split(' ')).last.success?, arg
    end
    assert_empty Dir.children(File.join(@fc, 'Archive'))
  end

  test 'copy_screenshots copies only PNGs from the issue exports into screenshots/' do
    File.write(File.join(@fc, 'exports/issue-12/log-phone-light.png'), 'png')
    File.write(File.join(@fc, 'exports/issue-12/notes.txt'), 'txt')

    assert run_script('copy_screenshots', 'design', '12').last.success?
    assert_equal ['log-phone-light.png'], Dir.children(File.join(@work, 'screenshots'))
  end

  test 'copy_screenshots copies the tester output' do
    File.write(File.join(@shots, '1-phone.png'), 'png')

    assert run_script('copy_screenshots', 'qa').last.success?
    assert_equal ['1-phone.png'], Dir.children(File.join(@work, 'screenshots'))
  end

  test 'copy_screenshots refuses other sources' do
    [%w[design ../x], %w[other], %w[design 12 extra], []].each do |args|
      assert_not run_script('copy_screenshots', *args).last.success?, args.inspect
    end
  end

  test 'extract_guide refuses anything but l1 or l2' do
    ['../x', 'l3', ''].each { |arg| assert_not run_script('extract_guide', arg).last.success?, arg }
  end

  private

  def run_script(name, *)
    env = { 'FIGCRAFT_DIR' => @fc, 'PLAYWRIGHT_OUT' => @shots, 'WOD_GUIDES_DIR' => @dir }
    Open3.capture2e(env, File.join(AGENTS, name), *, chdir: @work)
  end
end
