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
      assert_not run_script('backup_design', *arg.split).last.success?, arg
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

  test 'clear_qa_output empties the tester output and nothing else' do
    File.write(File.join(@shots, '1-phone.png'), 'png')
    FileUtils.mkdir_p(File.join(@shots, 'traces'))
    File.write(File.join(@shots, 'traces/page.yml'), 'yml')
    File.write(File.join(@work, 'keep.png'), 'png')

    assert run_script('clear_qa_output').last.success?
    assert_empty Dir.children(@shots)
    assert_path_exists File.join(@work, 'keep.png')
  end

  test 'clear_qa_output takes no arguments and succeeds when there is no output yet' do
    assert_not run_script('clear_qa_output', '/').last.success?
    FileUtils.rm_rf(@shots)
    assert run_script('clear_qa_output').last.success?
  end

  test 'extract_guide refuses anything but l1 or l2' do
    ['../x', 'l3', ''].each { |arg| assert_not run_script('extract_guide', arg).last.success?, arg }
  end

  test 'extract_guide downloads a missing guide from its fixed URL' do
    output, status = run_guide('l1')

    assert status.success?, output
    assert_equal ['https://library.crossfit.com/free/pdf/CFJ_English_Level1_TrainingGuide.pdf'], stub_log('curl')
    assert File.read(File.join(@dir, 'CFJ_English_Level1_TrainingGuide.pdf')).start_with?('%PDF-')
    assert_equal 1, stub_log('pdftotext').size
  end

  test 'extract_guide uses a guide that is already saved' do
    File.write(File.join(@dir, 'CFJ_English_L2_TrainingGuide.pdf'), '%PDF-1.7 saved')

    assert run_guide('l2').last.success?
    assert_empty stub_log('curl')
  end

  test 'extract_guide keeps nothing that is not a PDF' do
    output, status = run_guide('l1', body: '<html>not found</html>')

    assert_not status.success?, output
    assert_empty Dir.glob(File.join(@dir, 'CFJ_*'))
    assert_empty stub_log('pdftotext')
  end

  private

  def run_script(name, *, env: {})
    env = { 'FIGCRAFT_DIR' => @fc, 'PLAYWRIGHT_OUT' => @shots, 'WOD_GUIDES_DIR' => @dir }.merge(env)
    Open3.capture2e(env, File.join(AGENTS, name), *, chdir: @work)
  end

  # Stub curl and pdftotext record their calls; curl saves `body` as the download.
  def run_guide(guide, body: '%PDF-1.7 guide')
    stubs = File.join(@dir, 'stubs')
    FileUtils.mkdir_p(stubs)
    write_stub(stubs, 'curl', <<~SH)
      while (( $# )); do case "$1" in -o) out="$2"; shift ;; https://*) url="$1" ;; esac; shift; done
      echo "$url" >> "#{stubs}/curl.log"
      printf '%s' "$STUB_BODY" > "$out"
    SH
    write_stub(stubs, 'pdftotext', %(echo "$@" >> "#{stubs}/pdftotext.log"))
    run_script('extract_guide', guide, env: { 'PATH' => "#{stubs}:/usr/bin:/bin", 'STUB_BODY' => body })
  end

  def write_stub(dir, name, body)
    File.write(File.join(dir, name), "#!/bin/bash\n#{body}")
    File.chmod(0o755, File.join(dir, name))
  end

  def stub_log(name)
    path = File.join(@dir, 'stubs', "#{name}.log")
    File.exist?(path) ? File.readlines(path, chomp: true) : []
  end
end
