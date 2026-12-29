require "erb"
require "fileutils"
require_relative "emulator"
require_relative "shell"

# Makes the framed Google Play screenshots from the running app.
class StoreScreenshots
  # +style+ picks the layout of the finished images, and which shots to make.
  Device = Struct.new(:name, :width, :height, :density, :style, keyword_init: true) do
    def folder = File.join(BUILD, name)
  end
  # +placement+ is which edge of the image a phone runs off, so the part of the
  # screen that the caption is about stays in view.
  Shot = Struct.new(:screen, :caption, :colors, :placement, keyword_init: true)
  Style = Struct.new(:width, :height, :template, :shots, keyword_init: true)

  HERE = __dir__
  PROJECT = File.expand_path("../..", HERE)
  BUILD = File.join(PROJECT, "build", "store_screenshots")
  IMAGES = File.join(PROJECT, "fastlane/metadata/android/en-GB/images")
  PACKAGE = "dev.jedymatt.sari_scan"
  CHROME = ENV["CHROME"] || "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"

  # The names are the folders that Google Play uploads read from.
  DEVICES = [
    Device.new(name: "phoneScreenshots", width: 1080, height: 2400, density: 420, style: :phone),
    Device.new(name: "sevenInchScreenshots", width: 1920, height: 1200, density: 320, style: :tablet),
    Device.new(name: "tenInchScreenshots", width: 2560, height: 1600, density: 320, style: :tablet)
  ].freeze
  # Away from 5554, where an emulator that is already open would be.
  FIRST_PORT = 5580
  # How long Android may show its green "camera in use" badge.
  CAMERA_BADGE_SECONDS = 10

  # +edge+ is the crimped part: the band on a phone image, the counter that a
  # tablet stands on.
  COLORS = {
    coffee: { background: "#5A3020", edge: "#F3B95F", text: "#FFF6E8", device: "#1D120C" },
    gold: { background: "#F3B95F", edge: "#5A3020", text: "#3A1D12", device: "#1D120C" },
    cream: { background: "#F2E3CB", edge: "#5A3020", text: "#5A3020", device: "#1D120C" },
    brick: { background: "#A33527", edge: "#F2E3CB", text: "#FFF6E8", device: "#1D120C" },
    blue: { background: "#31627F", edge: "#F2E3CB", text: "#FFF6E8", device: "#1D120C" },
    night: { background: "#1A1411", edge: "#3F2519", text: "#F2E6DA", device: "#5A4436" }
  }.freeze

  PHONE_SHOTS = [
    Shot.new(screen: "scan", caption: "Scan it.\nSee the price.", colors: :coffee, placement: :bottom),
    Shot.new(screen: "running-total", caption: "Add it up\nas you scan", colors: :gold, placement: :top),
    Shot.new(screen: "products", caption: "All your prices\nin one place", colors: :cream, placement: :bottom),
    Shot.new(screen: "debts", caption: "Know who\nowes you", colors: :brick, placement: :top),
    Shot.new(screen: "ledger", caption: "Every debt and\npayment, listed", colors: :coffee, placement: :bottom),
    Shot.new(screen: "payment", caption: "Full balance,\nalready filled in", colors: :blue, placement: :bottom),
    Shot.new(screen: "dark-mode", caption: "Easy on the\neyes at night", colors: :night, placement: :bottom)
  ].freeze
  TABLET_SHOTS = [
    Shot.new(screen: "ledger", caption: "Customers\nand their\ndebts, side\nby side", colors: :coffee),
    Shot.new(screen: "products", caption: "Twice the\nprices on\none screen", colors: :cream),
    Shot.new(screen: "running-total", caption: "Scan and\nadd up at\nthe counter", colors: :gold),
    Shot.new(screen: "payment", caption: "Settle up\nwithout\nleaving\nthe list", colors: :blue),
    Shot.new(screen: "dark-mode", caption: "Easy on\nthe eyes\nat night", colors: :night)
  ].freeze
  STYLES = {
    phone: Style.new(width: 1440, height: 2560, template: "phone.html.erb", shots: PHONE_SHOTS),
    tablet: Style.new(width: 2560, height: 1440, template: "tablet.html.erb", shots: TABLET_SHOTS)
  }.freeze

  def make
    Emulator.ensure_system_image
    raise "Google Chrome is needed to draw the frames" unless File.exist?(CHROME)

    prepare_folders
    in_parallel([method(:build_app), method(:draw_packs)], &:call)
    in_parallel(DEVICES.each_with_index.to_a) { |device, index| photograph(device, FIRST_PORT + 2 * index) }
    in_parallel(DEVICES) { |device| frame_all(device) }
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
    emulator.capture(raw(device, "products"))
    emulator.tap("Debts")
    emulator.wait_for("Aling Rosa")
    emulator.capture(raw(device, "debts"))
  end

  def photograph_ledger(emulator, device)
    emulator.tap("Aling Rosa")
    emulator.wait_for("Sardines, noodles")
    emulator.capture(raw(device, "ledger"))
    emulator.use_dark_mode(true)
    emulator.capture(raw(device, "dark-mode"))
    emulator.use_dark_mode(false)
    emulator.tap("Payment")
    emulator.wait_for("Payment: Aling Rosa")
    emulator.capture(raw(device, "payment"))
    # Closes the keyboard, the form and then the ledger. A tablet, where the
    # ledger is beside the list, goes back to Products instead.
    3.times { emulator.go_back }
  end

  def photograph_scanning(emulator, device)
    emulator.tap("Scan")
    emulator.walk_to_picture
    emulator.wait_for("Banana Chips 100g")
    sleep CAMERA_BADGE_SECONDS
    emulator.capture(raw(device, "scan"))
    emulator.tap("Add one Banana Chips 100g")

    emulator.show_to_camera(pack("instant-coffee"))
    emulator.wait_for("Instant Coffee 3-in-1")
    2.times { emulator.tap("Add one Instant Coffee 3-in-1") }

    emulator.show_to_camera(pack("instant-noodles"))
    emulator.wait_for("Instant Noodles, Chicken")
    emulator.tap("Add one Instant Noodles, Chicken")
    emulator.wait_for("4 items")
    emulator.capture(raw(device, "running-total"))
  end

  def raw(device, screen) = "#{device.folder}/#{screen}.png"

  # Numbered, because Google Play shows them in the order of their names.
  def frame_all(device)
    style = STYLES.fetch(device.style)
    style.shots.each.with_index(1) do |shot, position|
      png = "#{device.folder}/framed/#{position}-#{shot.screen}.png"
      page = png.sub(/png\z/, "html")
      File.write(page, fill_template(style, shot, raw(device, shot.screen)))
      render(page, png, size: [style.width, style.height])
    end
  end

  def fill_template(style, shot, screenshot)
    ERB.new(File.read("#{HERE}/#{style.template}")).result_with_hash(
      width: style.width, height: style.height, shot: shot, screenshot: screenshot,
      colors: COLORS.fetch(shot.colors), crimped_line: method(:crimped_line)
    )
  end

  # The same soft zigzag as the app's own headers, as the start of an SVG path.
  def crimped_line(width, base)
    tooth_width = 90.0
    depth = 34
    softness = 0.32
    corner_count = 2 * (width / tooth_width).round
    points = (0..corner_count).map { |i| [width * i / corner_count.to_f, base - (i.odd? ? depth : 0)] }
    curves = points.each_cons(3).map do |before, corner, after|
      from = toward(corner, before, softness)
      to = toward(corner, after, softness)
      "L#{from.join(' ')}Q#{corner.join(' ')} #{to.join(' ')}"
    end
    "M0 #{base}#{curves.join}L#{width} #{base}"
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
