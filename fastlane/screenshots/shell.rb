require "open3"

module Shell
  # Runs a command without printing it, and raises with its output if it fails.
  def self.run(*command, **options)
    output, status = Open3.capture2e(*command, **options)
    raise "#{command.join(' ')} failed:\n#{output}" unless status.success?

    output
  end
end
