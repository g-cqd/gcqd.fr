# frozen_string_literal: true
#
# Build-time font thinning, run automatically as part of `jekyll build`.
#
# Why a plugin (and not a separate build script):
#   - Cloudflare Pages auto-builds with `bundle exec jekyll build`. There
#     is no config file in the repo that overrides that command — it's a
#     dashboard setting. Putting the thinning step inside a Jekyll plugin
#     means the default Cloudflare build *is* a thinning build, with no
#     manual dashboard fiddling.
#   - Same goes for GitHub Actions, local `bundle exec jekyll serve`,
#     and any other consumer: one command, full pipeline.
#
# What it does, in order:
#   1. After Jekyll writes _site/ (Hooks `:site, :post_write`), check
#      that Python 3 is present. If not, fail loudly.
#   2. Ensure fontTools + brotli are installed (pip --user against
#      requirements.txt). On Cloudflare Pages the pip cache lives across
#      builds for the same project, so this is fast after the first run.
#   3. Shell out to bin/subset-fonts.py to thin SF Pro + JetBrains Mono
#      into _site/assets/font-files/.
#
# Disable per environment via JEKYLL_SKIP_FONT_THINNING=1 (useful while
# iterating on layout locally — saves the ~18s subset step).

require "open3"
require "shellwords"

module GcqdFontThinner
  PYTHON = ENV.fetch("GCQD_PYTHON", "python3")
  PLUGIN_TAG = "[font-thinner]"

  module_function

  def skip?
    return true if ENV["JEKYLL_SKIP_FONT_THINNING"] == "1"
    return true if ENV["JEKYLL_DISABLE_PLUGINS"] == "1"
    false
  end

  def run(site)
    return if skip?

    source = site.source
    dest   = site.dest
    script = File.join(source, "bin", "subset-fonts.py")
    reqs   = File.join(source, "requirements.txt")

    unless File.exist?(script)
      Jekyll.logger.warn(PLUGIN_TAG, "bin/subset-fonts.py missing; skipping font thinning")
      return
    end

    unless python_available?
      raise Jekyll::Errors::FatalException,
            "#{PLUGIN_TAG} python3 not found on PATH — the font-thinning step needs Python 3.10+."
    end

    install_deps(reqs) if File.exist?(reqs)
    invoke_subsetter(script, dest)
  end

  def python_available?
    _stdout, _stderr, status = Open3.capture3(PYTHON, "--version")
    status.success?
  rescue Errno::ENOENT
    false
  end

  def install_deps(requirements_path)
    Jekyll.logger.info(PLUGIN_TAG, "installing fontTools + brotli (pip --user, cached on subsequent runs)")
    out, status = Open3.capture2e(
      PYTHON, "-m", "pip", "install", "--user", "--quiet",
      "--disable-pip-version-check", "-r", requirements_path
    )
    return if status.success?

    raise Jekyll::Errors::FatalException,
          "#{PLUGIN_TAG} pip install failed (exit #{status.exitstatus}):\n#{out}"
  end

  def invoke_subsetter(script, dest)
    Jekyll.logger.info(PLUGIN_TAG, "thinning SF Pro + JetBrains Mono into #{dest}/assets/font-files/")
    cmd = [PYTHON, script, "--site", dest, "--quiet"]
    Jekyll.logger.debug(PLUGIN_TAG, cmd.shelljoin)

    out, status = Open3.capture2e(*cmd)
    out.each_line { |line| Jekyll.logger.info(PLUGIN_TAG, line.rstrip) unless line.strip.empty? }
    return if status.success?

    raise Jekyll::Errors::FatalException,
          "#{PLUGIN_TAG} subset-fonts.py failed (exit #{status.exitstatus})"
  end
end

# Hook into the *final* write of the site so we operate on the actual
# files that will be uploaded. Using :post_write (not :post_render)
# guarantees _site/assets/main.css already exists when we resolve
# @font-face URLs against it.
Jekyll::Hooks.register :site, :post_write, priority: :low do |site|
  GcqdFontThinner.run(site)
end
