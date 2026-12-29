require "erb"
require "fileutils"
require_relative "emulator"
require_relative "shell"

# Makes the framed Google Play screenshots from the running app.
class StoreScreenshots
  # +framed_width+, +bezel+ and +corner_radius+ are how the device is drawn on
  # the finished image.
  Device = Struct.new(:name, :width, :height, :density, :framed_width, :bezel, :corner_radius, keyword_init: true) do
    def folder = File.join(BUILD, name)
  end
  Shot = Struct.new(:name, :caption, :theme, keyword_init: true)

  HERE = __dir__
  PROJECT = File.expand_path("../..", HERE)
  BUILD = File.join(PROJECT, "build", "store_screenshots")
  IMAGES = File.join(PROJECT, "fastlane/metadata/android/en-GB/images")
  PACKAGE = "dev.jedymatt.sari_scan"
  CHROME = ENV["CHROME"] || "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"

  # The names are the folders that Google Play uploads read from.
  DEVICES = [
    Device.new(name: "phoneScreenshots", width: 1080, height: 2400, density: 420,
               framed_width: 860, bezel: 16, corner_radius: 60),
    Device.new(name: "sevenInchScreenshots", width: 1200, height: 1920, density: 320,
               framed_width: 1160, bezel: 22, corner_radius: 34),
    Device.new(name: "tenInchScreenshots", width: 1600, height: 2560, density: 320,
               framed_width: 1160, bezel: 22, corner_radius: 34)
  ].freeze
  # Away from 5554, where an emulator that is already open would be.
  FIRST_PORT = 5580
  # How long Android may show its green "camera in use" badge.
  CAMERA_BADGE_SECONDS = 10

  SHOTS = [
    Shot.new(name: "1-scan", caption: "Scan it.\nSee the price.", theme: :light),
    Shot.new(name: "2-running-total", caption: "Add it up\nas you scan", theme: :light),
    Shot.new(name: "3-products", caption: "All your prices\nin one place", theme: :light),
    Shot.new(name: "4-debts", caption: "Know who\nowes you", theme: :light),
    Shot.new(name: "5-ledger", caption: "Every debt and\npayment, listed", theme: :light),
    Shot.new(name: "6-payment", caption: "Settle up\nin seconds", theme: :light),
    Shot.new(name: "7-dark-mode", caption: "Easy on the eyes\nat night", theme: :dark)
  ].freeze

  WIDTH = 1440
  HEIGHT = 2560
  COLORS = {
    light: { band: "#5A3020", background: "#F3B95F", text: "#FFF6E8", device: "#1D120C" },
    dark: { band: "#3F2519", background: "#1A1411", text: "#F2E6DA", device: "#5A4436" }
  }.freeze

  def make
    Emulator.ensure_system_image
    raise "Google Chrome is needed to draw the frames" unless File.exist?(CHROME)

    prepare_folders
    in_parallel([method(:build_app), method(:draw_packs)], &:call)
    in_parallel(DEVICES.each_with_index.to_a) { |device, index| photograph(device, FIRST_PORT + 2 * index) }
    in_parallel(DEVICES) { |device| SHOTS.each { |shot| frame(device, shot) } }
    replace_store_images
  end

  private

  def prepare_folders
    FileUtils.rm_rf(BUILD)
    DEVICES.each { |device| FileUtils.mkdir_p("#{device.folder}/framed") }
  end

  def in_parallel(items, &work)
    threads = items.map do |item|
      Thread.new do
        Thread.current.report_on_exception = false
        work.call(item)
      end
    end
    # Every thread must finish before one failure is raised, or the other
    # emulators would be left running.
    errors = threads.filter_map do |thread|
      thread.join
      nil
    rescue StandardError => error
      error
    end
    raise errors.first if errors.any?
  end

  def build_app
    Shell.run("flutter", "build", "apk", "--debug", "--target-platform", "android-arm64",
              "--target", "fastlane/screenshots/demo_app.dart", chdir: PROJECT)
    # Moved, so that the demo is never installed by mistake as the real app.
    FileUtils.mv("#{PROJECT}/build/app/outputs/flutter-apk/app-debug.apk", apk)
  end

  def apk = "#{BUILD}/demo.apk"

  def draw_packs
    Dir["#{HERE}/packs/*.svg"].each { |svg| render(svg, pack(File.basename(svg, ".svg")), size: [1000, 1000]) }
  end

  def pack(name) = "#{BUILD}/#{name}.png"

  def photograph(device, port)
    Emulator.new(device, port: port).use do |emulator|
      emulator.install(apk, package: PACKAGE)
      emulator.show_to_camera(pack("banana-chips"))
      emulator.launch(PACKAGE)
      photograph_lists(emulator, device)
      photograph_ledger(emulator, device)
      photograph_scanning(emulator, device)
    end
  end

  def photograph_lists(emulator, device)
    emulator.wait_for("Banana Chips 100g")
    emulator.capture(raw(device, "3-products"))
    emulator.tap("Debts")
    emulator.wait_for("Aling Rosa")
    emulator.capture(raw(device, "4-debts"))
    emulator.use_dark_mode(true)
    emulator.capture(raw(device, "7-dark-mode"))
    emulator.use_dark_mode(false)
  end

  def photograph_ledger(emulator, device)
    emulator.tap("Aling Rosa")
    emulator.wait_for("Sardines, noodles")
    emulator.capture(raw(device, "5-ledger"))
    emulator.tap("Payment")
    emulator.wait_for("Payment: Aling Rosa")
    emulator.capture(raw(device, "6-payment"))
    # Closes the keyboard, the form and then the ledger.
    3.times { emulator.go_back }
  end

  def photograph_scanning(emulator, device)
    emulator.tap("Scan")
    emulator.walk_to_picture
    emulator.wait_for("Banana Chips 100g")
    sleep CAMERA_BADGE_SECONDS
    emulator.capture(raw(device, "1-scan"))
    emulator.tap("Add one Banana Chips 100g")

    emulator.show_to_camera(pack("instant-coffee"))
    emulator.wait_for("Instant Coffee 3-in-1")
    2.times { emulator.tap("Add one Instant Coffee 3-in-1") }

    emulator.show_to_camera(pack("instant-noodles"))
    emulator.wait_for("Instant Noodles, Chicken")
    emulator.tap("Add one Instant Noodles, Chicken")
    emulator.wait_for("4 items")
    emulator.capture(raw(device, "2-running-total"))
  end

  def raw(device, shot_name) = "#{device.folder}/#{shot_name}.png"

  def frame(device, shot)
    page = "#{device.folder}/framed/#{shot.name}.html"
    template = ERB.new(File.read("#{HERE}/frame.html.erb"))
    File.write(page, template.result_with_hash(
                       device: device, shot: shot, colors: COLORS.fetch(shot.theme),
                       width: WIDTH, height: HEIGHT, crimped_band: crimped_band,
                       screenshot: raw(device, shot.name)
                     ))
    render(page, "#{device.folder}/framed/#{shot.name}.png", size: [WIDTH, HEIGHT])
  end

  # The same soft zigzag as the app's own headers, as an SVG path.
  def crimped_band
    teeth = 18
    base = 880
    depth = 30
    softness = 0.32
    points = (0..2 * teeth).map { |i| [WIDTH * i / (2.0 * teeth), base + (i.odd? ? depth : 0)] }
    curves = points.each_cons(3).map do |before, corner, after|
      from = toward(corner, before, softness)
      to = toward(corner, after, softness)
      "L#{from.join(' ')}Q#{corner.join(' ')} #{to.join(' ')}"
    end
    "M0 0V#{base}#{curves.join}L#{WIDTH} #{base}V0Z"
  end

  def toward(start, target, share)
    start.zip(target).map { |from, to| (from + (to - from) * share).round(1) }
  end

  def render(page, png, size:)
    Shell.run(CHROME, "--headless", "--disable-gpu", "--hide-scrollbars", "--allow-file-access-from-files",
              "--user-data-dir=#{png}.chrome", "--window-size=#{size.join(',')}", "--screenshot=#{png}",
              "file://#{page}")
    raise "Chrome did not draw #{png}" unless File.exist?(png)
  ensure
    FileUtils.rm_rf("#{png}.chrome")
  end

  # Only runs once every image is ready, so a failure leaves the old set whole.
  def replace_store_images
    DEVICES.each do |device|
      folder = "#{IMAGES}/#{device.name}"
      FileUtils.rm_f(Dir["#{folder}/*.png"])
      FileUtils.cp(Dir["#{device.folder}/framed/*.png"], folder)
    end
  end
end
