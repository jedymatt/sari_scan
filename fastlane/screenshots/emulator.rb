require "cgi"
require "fileutils"
require "timeout"
require_relative "shell"

# A temporary Android emulator that is created for one run and then deleted.
class Emulator
  SDK = ENV["ANDROID_HOME"] || File.expand_path("~/Library/Android/sdk")
  ADB = "#{SDK}/platform-tools/adb"
  AVD_MANAGER = "#{SDK}/cmdline-tools/latest/bin/avdmanager"
  SYSTEM_IMAGE = "system-images;android-36;google_apis_playstore;arm64-v8a"
  AVD_HOME = ENV["ANDROID_AVD_HOME"] || File.expand_path("~/.android/avd")

  BOOT_TIMEOUT = 240
  LABEL_TIMEOUT = 60
  SETTLE_SECONDS = 1

  def self.ensure_system_image
    return if Dir.exist?(File.join(SDK, *SYSTEM_IMAGE.split(";")))

    raise "Install the Android image first: sdkmanager \"#{SYSTEM_IMAGE}\""
  end

  def initialize(device, port:)
    @device = device
    @avd = "sari_scan_screenshots_#{device.name}"
    @port = port
  end

  # Boots the emulator for the block, and deletes it even if the block fails.
  def use
    create
    boot
    yield self
  ensure
    delete
  end

  def install(apk, package:)
    adb("install", "-r", apk)
    shell("pm", "grant", package, "android.permission.CAMERA")
  end

  def launch(package)
    shell("am", "start", "-W", "-n", "#{package}/.MainActivity")
    # Android ignores this while it is still starting up.
    tidy_status_bar
  end

  def tap(label)
    x, y = wait_for(label)
    shell("input", "tap", x.to_s, y.to_s)
    sleep SETTLE_SECONDS
  end

  # Returns the middle of what is labelled +label+ on screen. Rows read out as
  # several lines, so one of those lines will do if nothing matches in full.
  def wait_for(label)
    deadline = now + LABEL_TIMEOUT
    until (center = find(label))
      raise "\"#{label}\" never appeared on #{@device.name}" if now > deadline
    end
    center
  end

  def go_back
    shell("input", "keyevent", "BACK")
    sleep SETTLE_SECONDS
  end

  def use_dark_mode(value)
    shell("cmd", "uimode", "night", value ? "yes" : "no")
    sleep 2 * SETTLE_SECONDS
  end

  # Hangs a picture on the wall of the room that the camera sees.
  def show_to_camera(picture)
    control("virtualscene-image", "wall", picture)
  end

  def walk_to_picture
    control("automation", "play", "#{SDK}/emulator/resources/macros/Walk_to_image_room")
  end

  def capture(path)
    sleep SETTLE_SECONDS
    png, status = Open3.capture2(ADB, "-s", serial, "exec-out", "screencap", "-p", binmode: true)
    raise "Could not capture #{path}" unless status.success?

    File.binwrite(path, png)
  end

  private

  def serial = "emulator-#{@port}"

  def adb(*arguments) = Shell.run(ADB, "-s", serial, *arguments)

  def shell(*arguments) = adb("shell", *arguments)

  # Sends a command to the emulator itself, which reports a failure only as text.
  def control(*command)
    reply = adb("emu", *command)
    raise "#{command.join(' ')} failed: #{reply}" if reply.include?("KO")
  end

  def now = Process.clock_gettime(Process::CLOCK_MONOTONIC)

  def find(label)
    shell("uiautomator", "dump", "/sdcard/screen.xml")
    nodes = shell("cat", "/sdcard/screen.xml").scan(/<node [^>]*>/)
    match = nodes.find { |node| labels_of(node).include?(label) } ||
            nodes.find { |node| labels_of(node).any? { |text| text.lines(chomp: true).include?(label) } }
    match && center_of(match)
  rescue RuntimeError
    # The dump fails while the screen is still moving.
    nil
  end

  def labels_of(node)
    node.scan(/ (?:text|content-desc)="([^"]*)"/).flatten.map { |text| CGI.unescapeHTML(text) }
  end

  def center_of(node)
    left, top, right, bottom = node[/bounds="([^"]*)"/, 1].scan(/\d+/).map(&:to_i)
    [(left + right) / 2, (top + bottom) / 2]
  end

  def create
    Shell.run(AVD_MANAGER, "create", "avd", "--force", "--name", @avd, "--package", SYSTEM_IMAGE,
              "--device", "pixel_7", stdin_data: "no\n")
    config = "#{AVD_HOME}/#{@avd}.avd/config.ini"
    overrides = {
      "hw.lcd.width" => @device.width,
      "hw.lcd.height" => @device.height,
      "hw.lcd.density" => @device.density,
      "hw.gpu.enabled" => "yes",
      "hw.camera.back" => "virtualscene",
      "hw.keyboard" => "no",
      "showDeviceFrame" => "no"
    }
    kept = File.readlines(config, chomp: true).reject { |line| overrides.key?(line.split("=").first.strip) }
    File.write(config, (kept + overrides.map { |key, value| "#{key}=#{value}" }).join("\n") + "\n")
  end

  def boot
    @process = spawn("#{SDK}/emulator/emulator", "-avd", @avd, "-port", @port.to_s, *window_options, "-no-audio",
                     "-no-boot-anim", "-no-snapshot", "-gpu", "host", "-cores", "2", "-memory", "2048",
                     %i[out err] => "#{@device.folder}/emulator.log")
    Timeout.timeout(BOOT_TIMEOUT, nil, "The #{@device.name} emulator did not start") do
      sleep 1 until booted?
    end
    turn_off_distractions
  end

  # Hidden by default, so that the emulators do not cover the screen.
  def window_options = ENV["SHOW_EMULATORS"] ? [] : ["-no-window"]

  def booted?
    shell("getprop", "sys.boot_completed").strip == "1"
  rescue RuntimeError
    false
  end

  def turn_off_distractions
    %w[window_animation_scale transition_animation_scale animator_duration_scale].each do |scale|
      shell("settings", "put", "global", scale, "0")
    end
    shell("settings", "put", "global", "hide_error_dialogs", "1")
  end

  def tidy_status_bar
    shell("settings", "put", "global", "sysui_demo_allowed", "1")
    sleep SETTLE_SECONDS
    show_in_status_bar("enter")
    show_in_status_bar("clock", "hhmm" => "1430")
    show_in_status_bar("battery", "level" => "100", "plugged" => "false")
    show_in_status_bar("network", "wifi" => "show", "level" => "4", "fully" => "true")
    show_in_status_bar("network", "mobile" => "hide")
    show_in_status_bar("notifications", "visible" => "false")
  end

  def show_in_status_bar(command, extras = {})
    shell("am", "broadcast", "-a", "com.android.systemui.demo", "-e", "command", command,
          *extras.flat_map { |key, value| ["-e", key, value] })
  end

  def delete
    if @process
      Process.kill("TERM", @process)
      Process.wait(@process)
    end
    FileUtils.rm_rf(["#{AVD_HOME}/#{@avd}.avd", "#{AVD_HOME}/#{@avd}.ini"])
  end
end
